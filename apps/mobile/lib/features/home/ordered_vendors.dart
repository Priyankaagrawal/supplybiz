// T-193 / FR-200: deduplicated vendors from owned order history, independent
// of the Orders tab filter. No discovery/favorites entries imply an order.
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/app_failure.dart';
import '../../core/router/routes.dart';
import '../auth/session_controller.dart';
import '../notifications/order_notices.dart';
import 'home_controller.dart';

final orderedVendorsProvider =
    ChangeNotifierProvider.autoDispose<OrderedVendors>((ref) {
  final identity = ref.watch(
      sessionProvider.select((s) => (s.user?.id, s.user?.activeRole?.value)));
  final client = homeClient(ref);
  ref.onDispose(client.close);
  final model = OrderedVendors(CustomerOrdersApi(client.dio));
  if (identity.$1 != null && identity.$2 == 'CUSTOMER') {
    Future.microtask(model.load);
  }
  listenForOrderNotices(ref, identity.$1, 'CUSTOMER', model.load);
  return model;
});

class OrderedVendors extends ChangeNotifier {
  OrderedVendors(this.api);
  final CustomerOrdersApi api;
  final orders = <String, OrderResult>{};
  final names = <String, String>{};
  AppFailure? failure;
  bool busy = false, ready = false, _disposed = false;
  int offset = 0, total = 0;
  bool get hasMore => offset < total;
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load({bool more = false}) async {
    if (busy || _disposed) return;
    busy = true;
    failure = null;
    notifyListeners();
    try {
      final page = (await api.customerOrdersControllerList(
              tab: 'ALL', limit: 20, offset: more ? offset : 0))
          .data!;
      if (_disposed) return;
      if (!more) {
        orders.clear();
      }
      // API returns newest first. Retain one relevant order for each vendor;
      // canceled/rejected/failed attempts alone do not advertise a relationship.
      for (final order in page.items) {
        if (!{'CANCELLED', 'REJECTED', 'FAILED'}.contains(order.status)) {
          orders.putIfAbsent(order.vendorId, () => order);
        }
      }
      names.removeWhere((id, _) => !orders.containsKey(id));
      offset = (more ? offset : 0) + page.items.length;
      total = page.items.isEmpty ? offset : page.total;
      ready = true;
      // Obtain names through the owned order detail, even if a vendor is no
      // longer discoverable. Bound concurrent readers without changing APIs.
      final missing =
          orders.values.where((o) => !names.containsKey(o.vendorId)).toList();
      for (var i = 0; i < missing.length && !_disposed; i += 4) {
        await Future.wait(missing.skip(i).take(4).map((order) async {
          try {
            final detail =
                (await api.customerOrdersControllerDetail(id: order.id)).data!;
            if (!_disposed && detail.vendorName?.trim().isNotEmpty == true) {
              names[order.vendorId] = detail.vendorName!;
            }
          } on DioException catch (e) {
            final mapped = mapDioFailure(e);
            if (mapped is UnauthorizedFailure || mapped is ForbiddenFailure) {
              rethrow;
            }
            // Keep the associated order accessible when its display name is unavailable.
          }
        }));
      }
    } catch (e) {
      if (_disposed) return;
      failure = e is DioException ? mapDioFailure(e) : const UnknownFailure();
      if (failure is UnauthorizedFailure || failure is ForbiddenFailure) {
        orders.clear();
        names.clear();
        ready = false;
        offset = 0;
        total = 0;
      }
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }
}

class OrderedVendorsPanel extends ConsumerWidget {
  const OrderedVendorsPanel({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(orderedVendorsProvider), l = context.l10n;
    return SbPanel(padding: SbSpacing.card, gap: 4, children: [
      Semantics(
          header: true,
          child: Text(l.homeMyVendors,
              style: Theme.of(context).textTheme.titleLarge)),
      Text(l.homeVendorsHelp),
      if (m.busy) const LinearProgressIndicator(),
      if (m.failure != null) ...[
        Semantics(liveRegion: true, child: Text(m.failure!.toMessage(l))),
        SbButton(
            label: l.authRetry,
            variant: SbButtonVariant.tertiary,
            onPressed: m.busy ? null : () => m.load()),
      ],
      if (m.ready && !m.busy && m.failure == null && m.orders.isEmpty)
        Text(l.homeNoVendors),
      for (final order in m.orders.values)
        SbCompactCard(
            content: Text(m.names[order.vendorId] ?? l.homeVendor,
                style: Theme.of(context).textTheme.titleMedium),
            actions: SbActionGroup(children: [
              SbButton(
                  label: l.homeVendor,
                  variant: SbButtonVariant.tertiary,
                  onPressed: () =>
                      CustomerVendorRoute(order.vendorId).push<void>(context)),
              SbButton(
                  label: l.homeOrder(order.orderNo),
                  variant: SbButtonVariant.tertiary,
                  onPressed: () => CustomerOrderRoute(order.id).go(context)),
            ])),
      if (m.hasMore)
        SbButton(
            label: l.homeMoreVendors,
            variant: SbButtonVariant.tertiary,
            onPressed: m.busy ? null : () => m.load(more: true)),
    ]);
  }
}
