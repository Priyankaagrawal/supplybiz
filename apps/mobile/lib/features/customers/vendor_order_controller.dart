import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:uuid/uuid.dart';
import '../../core/config/app_config.dart';
import '../../core/network/app_failure.dart';
import '../../core/network/network_client.dart';
import '../auth/session_controller.dart';
import '../checkout/checkout_controller.dart' show configureOrderDates;
import '../onboarding/onboarding_controller.dart';

final vendorOrderProvider = ChangeNotifierProvider.autoDispose
    .family<VendorOrderController, String>((ref, id) {
  final identity = ref.watch(
      sessionProvider.select((s) => (s.user?.id, s.user?.activeRole?.value)));
  final origin = ref.read(authConfigProvider).baseUrl;
  final client = NetworkClient(
      baseUrl: Uri.parse(origin).replace(path: '').toString(),
      session: ref.read(sessionProvider.notifier),
      adapter: ref.read(authAdapterProvider),
      appVersion: () => ref.read(configProvider).version);
  ref.onDispose(client.close);
  return VendorOrderController(client, ref.read(onboardingDraftsProvider),
      '$origin:${identity.$1}:VENDOR:on-behalf:$id', id);
});

class VendorOrderController extends ChangeNotifier {
  VendorOrderController(this.client, this.store, this.owner, this.customerId) {
    configureOrderDates(client.dio);
    api = VendorOrdersApi(client.dio);
  }
  final NetworkClient client;
  final OnboardingDrafts store;
  final String owner, customerId;
  late final VendorOrdersApi api;
  CustomerResponse? customer;
  List<ProductResponse> products = [];
  Map<String, dynamic> draft = {};
  Map<String, dynamic>? pending;
  CheckoutOptions? options;
  OrderQuote? quote;
  OrderResult? result;
  AppFailure? failure;
  bool busy = false, ready = false, _disposed = false, _storageFailed = false;
  Timer? _saveTimer;
  Future<void> _tail = Future.value();
  bool get canEdit =>
      ready &&
      customer?.status.value == 'ACTIVE' &&
      !busy &&
      !_disposed &&
      !_storageFailed &&
      pending == null &&
      result == null;
  bool get canStartAnother =>
      ready &&
      customer?.status.value == 'ACTIVE' &&
      !_disposed &&
      result != null &&
      pending == null &&
      !busy &&
      !_storageFailed;
  Future<void> _persist() {
    final snapshot = <String, String>{
      'draft': jsonEncode(draft),
      if (pending != null) 'pending': jsonEncode(pending),
      if (result != null) 'result': jsonEncode(result!.toJson())
    };
    final write = _tail.catchError((_) {}).then((_) async {
      if (!_disposed) await store.write(owner, snapshot);
    });
    _tail = write.catchError((_) {});
    return write.then<void>((_) {
      _storageFailed = false;
    }).catchError((Object error) {
      _storageFailed = true;
      throw error;
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    if (busy || _disposed) return;
    busy = true;
    failure = null;
    notifyListeners();
    try {
      await action();
    } catch (error) {
      if (!_disposed) {
        failure = error is DioException
            ? mapDioFailure(error)
            : error is AppFailure
                ? error
                : const UnknownFailure();
        if (failure is UnauthorizedFailure ||
            failure is NotFoundFailure ||
            failure is ForbiddenFailure &&
                failure!.code != 'PLAN_FEATURE_LOCKED') {
          ready = false;
          customer = null;
          products = [];
          result = null;
        }
      }
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> load() => _run(() async {
        if (ready) {
          _saveTimer?.cancel();
          await _persist();
        }
        ready = false;
        options = null;
        quote = null;
        final saved = await store.read(owner);
        if (_disposed) return;
        draft = Map<String, dynamic>.from(
            jsonDecode(saved['draft'] ?? '{}') as Map);
        pending = saved['pending'] == null
            ? null
            : Map<String, dynamic>.from(jsonDecode(saved['pending']!) as Map);
        result = saved['result'] == null
            ? null
            : OrderResult.fromJson(
                Map<String, dynamic>.from(jsonDecode(saved['result']!) as Map));
        if (pending != null &&
            (pending!['body'] is! Map ||
                (pending!['body'] as Map)['vendorCustomerId'] != customerId ||
                pending!['key'] is! String ||
                !RegExp(r'^[0-9a-fA-F-]{36}$')
                    .hasMatch(pending!['key'] as String))) {
          throw const UnknownFailure();
        }
        final loaded = (await VendorCustomersApi(client.dio)
                .customersControllerGet(id: customerId))
            .data!;
        final rows = <ProductResponse>[];
        while (true) {
          final page = (await CatalogApi(client.dio)
                  .catalogControllerList(limit: 100, offset: rows.length))
              .data!;
          rows.addAll(page.items);
          if (rows.length >= page.total || page.items.isEmpty) break;
        }
        if (_disposed) return;
        customer = loaded;
        products = rows.where((p) => p.isActive).toList();
        ready = true;
        _storageFailed = false;
      });
  void edit(Map<String, dynamic> next, {bool addressChanged = false}) {
    if (!canEdit) return;
    draft = next;
    quote = null;
    if (addressChanged) options = null;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 300), () {
      unawaited(_persist().catchError((Object error) {
        if (!_disposed) {
          failure = const UnknownFailure();
          notifyListeners();
        }
      }));
    });
    notifyListeners();
  }

  Future<void> checkAddress(Map<String, dynamic> address) => _run(() async {
        final response = await api.vendorOrdersControllerOptions(
            vendorOrderOptionsInput: VendorOrderOptionsInput.fromJson(
                {'vendorCustomerId': customerId, 'address': address}));
        if (!_disposed) {
          options = response.data;
          quote = null;
        }
      });
  Future<void> review(Map<String, dynamic> body) => _run(() async {
        final response = await api.vendorOrdersControllerQuote(
            vendorOrderQuoteInput: VendorOrderQuoteInput.fromJson(body));
        if (!_disposed) quote = response.data;
      });
  Future<void> place(Map<String, dynamic> body) => _run(() async {
        if (quote == null || pending != null || result != null || !ready) {
          return;
        }
        _saveTimer?.cancel();
        final prepared = Map<String, dynamic>.from(jsonDecode(
                jsonEncode({...body, 'expectedTotalPaise': quote!.totalPaise}))
            as Map);
        VendorOrderPlaceInput.fromJson(
            prepared); // Local serialization must succeed before creating a request.
        pending = {'key': const Uuid().v4(), 'body': prepared};
        await _persist();
        if (!_disposed) await _send(firstAttempt: true);
      });
  Future<void> retry() => _run(() async {
        if (pending == null) return;
        await _persist();
        if (!_disposed) await _send();
      });
  Future<void> _send({bool firstAttempt = false}) async {
    final saved = pending!;
    try {
      final accepted = (await api.vendorOrdersControllerCreate(
              idempotencyKey: saved['key'] as String,
              vendorOrderPlaceInput: VendorOrderPlaceInput.fromJson(
                  Map<String, dynamic>.from(saved['body'] as Map))))
          .data!;
      if (_disposed) return;
      result = accepted;
      pending = null;
      quote = null;
      try {
        await _persist();
      } catch (_) {
        pending = saved;
        rethrow;
      }
    } on DioException catch (error) {
      if (_disposed) rethrow;
      final code = mapDioFailure(error).code;
      // These checks execute after permanent replay lookup: their rejection proves no order was committed.
      const noCommit = {
        'PRICE_CHANGED',
        'BELOW_MOQ',
        'OUT_OF_STOCK',
        'PRODUCT_UNAVAILABLE',
        'NOT_SERVICEABLE',
        'INVALID_DELIVERY_DATE',
        'PAST_CUTOFF',
        'DELIVERY_PAUSED',
        'VENDOR_HOLIDAY',
        'INVALID_TIME_SLOT',
        'MIN_ORDER_NOT_MET',
        'CAPACITY_REACHED',
        'PLAN_FEATURE_LOCKED',
        'CUSTOMER_INACTIVE',
        'CUSTOMER_NOT_FOUND',
        'VENDOR_UNAVAILABLE',
        'SELF_ORDER_NOT_ALLOWED',
        'ORDER_TOTAL_TOO_LARGE',
        'INVALID_ORDER_ITEMS'
      };
      if (noCommit.contains(code) ||
          firstAttempt && error.response?.statusCode == 400) {
        pending = null;
        quote = null;
        try {
          await _persist();
        } catch (_) {
          pending = saved;
          rethrow;
        }
      }
      rethrow;
    }
  }

  Future<void> another() => _run(() async {
        if (result == null || pending != null) return;
        final previous = result;
        result = null;
        draft = {
          'address': draft['address'] ?? {},
          'paymentMode': draft['paymentMode'] ?? 'POD_CASH'
        };
        quote = null;
        options = null;
        try {
          await _persist();
        } catch (_) {
          result = previous;
          rethrow;
        }
      });
  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _saveTimer?.cancel();
    super.dispose();
  }
}
