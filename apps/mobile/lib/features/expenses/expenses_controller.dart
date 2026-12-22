// T-197: owned spending snapshots and durable external-expense mutations.
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:uuid/uuid.dart';
import '../../core/network/app_failure.dart';
import '../auth/session_controller.dart';
import '../home/home_controller.dart' show homeClient;
import '../onboarding/onboarding_controller.dart';

final customerExpensesProvider =
    ChangeNotifierProvider.autoDispose<ExpensesController>((ref) {
  final identity = ref.watch(
      sessionProvider.select((s) => (s.user?.id, s.user?.activeRole?.value)));
  final client = homeClient(ref);
  ref.onDispose(client.close);
  return ExpensesController(
      CustomerExpensesApi(client.dio),
      ref.read(onboardingDraftsProvider),
      '${ref.read(authConfigProvider).baseUrl}:${identity.$1}:${identity.$2}:expenses');
});

class ExpensesController extends ChangeNotifier {
  ExpensesController(this.api, this.store, this.owner);
  final CustomerExpensesApi api;
  final OnboardingDrafts store;
  final String owner;
  ExpenseList? data;
  List<ExpenseRecord> rows = [];
  String? month, savedId;
  String source = 'ALL', view = 'EXPENSES';
  Map<String, dynamic>? pending;
  AppFailure? failure;
  bool busy = false, stale = false, _restored = false, _disposed = false;
  bool get canWrite =>
      data != null && !busy && !stale && pending == null && !_disposed;
  bool get hasMore => data != null && rows.length < data!.total;
  Future<void> _persist() =>
      store.write(owner, {if (pending != null) 'pending': jsonEncode(pending)});
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> _run(Future<void> Function() work) async {
    if (busy || _disposed) return;
    busy = true;
    failure = null;
    notifyListeners();
    try {
      if (!_restored) {
        final saved = await store.read(owner);
        if (_disposed) return;
        if (saved['pending'] != null) {
          pending =
              Map<String, dynamic>.from(jsonDecode(saved['pending']!) as Map);
        }
        _restored = true;
      }
      await work();
    } catch (error) {
      if (_disposed) return;
      failure = error is DioException
          ? mapDioFailure(error)
          : error is AppFailure
              ? error
              : const UnknownFailure();
      stale = true;
      if (failure is UnauthorizedFailure || failure is ForbiddenFailure) {
        data = null;
        rows = [];
        pending = null;
        savedId = null;
        month = null;
        try {
          await _persist();
        } catch (_) {
          failure = const UnknownFailure(code: 'CACHE_CLEAR_FAILED');
        }
      }
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> _fetch({bool more = false}) async {
    final page = (await api.customerExpensesControllerList(
            kind: 'ALL',
            month: month,
            source_: source,
            view: view,
            offset: more ? rows.length : 0,
            limit: 20))
        .data!;
    if (_disposed) return;
    if (more) {
      final ids = rows.map((r) => '${r.source_.value}:${r.id}').toSet();
      if (page.items.isEmpty && rows.length < page.total) {
        throw const ServerFailure(code: 'EXPENSES_CHANGED');
      }
      rows = [
        ...rows,
        ...page.items.where((r) => ids.add('${r.source_.value}:${r.id}'))
      ];
    } else {
      rows = page.items;
    }
    data = page;
    month = page.month;
    stale = false;
  }

  Future<void> load(
          {String? selectedMonth,
          String? selectedSource,
          String? selectedView,
          bool more = false}) =>
      _run(() async {
        if (!more) {
          final changed = selectedMonth != null && selectedMonth != month ||
              selectedSource != null && selectedSource != source ||
              selectedView != null && selectedView != view;
          month = selectedMonth ?? month;
          source = selectedSource ?? source;
          view = selectedView ?? view;
          if (changed) {
            data = null;
            rows = [];
          }
        }
        await _fetch(more: more);
      });
  Future<void> submit(String action, Map<String, dynamic> body, {String? id}) =>
      _run(() async {
        if (pending != null || data == null || stale) return;
        savedId = null;
        pending = {
          'action': action,
          'body': jsonDecode(jsonEncode(body)),
          'id': id,
          'key': const Uuid().v4()
        };
        await _persist();
        if (!_disposed) await _send();
      });
  Future<void> retry() => _run(_send);
  Future<void> _send() async {
    final request = pending;
    if (request == null || _disposed) return;
    final body = Map<String, dynamic>.from(request['body'] as Map),
        key = request['key'] as String;
    ExpenseMutation ack;
    try {
      ack = switch (request['action']) {
        'CREATE' => (await api.customerExpensesControllerCreate(
                idempotencyKey: key, expenseInput: ExpenseInput.fromJson(body)))
            .data!,
        'EDIT' => (await api.customerExpensesControllerPatch(
                idempotencyKey: key,
                id: request['id'] as String,
                expensePatch: ExpensePatch.fromJson(body)))
            .data!,
        'DELETE' => (await api.customerExpensesControllerDelete(
                idempotencyKey: key,
                id: request['id'] as String,
                expenseVersion: ExpenseVersion.fromJson(body)))
            .data!,
        _ => throw const UnknownFailure(code: 'INVALID_SAVED_REQUEST'),
      };
    } on DioException catch (error) {
      final problem = mapDioFailure(error);
      if (problem is ValidationFailure ||
          problem is ConflictFailure ||
          problem is NotFoundFailure ||
          problem is BusinessRuleFailure && problem.code != 'RATE_LIMITED') {
        pending = null;
        await _persist();
      }
      rethrow;
    }
    if (_disposed) return;
    // Acknowledgement is separate from refresh; a refresh failure must not offer
    // a fresh CREATE for the expense that has already committed.
    savedId = ack.id;
    await store.write(owner, {});
    if (_disposed) return;
    pending = null;
    if (request['action'] == 'CREATE' || request['action'] == 'EDIT') {
      view = 'EXPENSES';
      source = 'MANUAL';
      month = (body['date'] as String).substring(0, 7);
    }
    data = null;
    rows = [];
    await _fetch();
  }
}
