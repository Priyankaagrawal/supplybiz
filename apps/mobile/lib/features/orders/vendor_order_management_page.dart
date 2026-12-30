// S-V-08 / T-196: one Vendor Orders branch for orders and subscriptions.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/vendor_reference.dart';
import '../../core/widgets/remaining_reference.dart';
import '../../core/router/role_menu_drawer.dart';
import '../../core/router/guards.dart';
import '../../core/router/routes.dart';
import '../subscriptions/vendor_subscriptions_controller.dart';
import '../subscriptions/vendor_subscriptions_pages.dart';
import 'orders_controller.dart';
import 'orders_pages.dart';

final vendorOrderCountsProvider =
    ChangeNotifierProvider.autoDispose<VendorOrderCounts>((ref) {
  // Account/role-scoped just like the order controller; never persist counts.
  final orders = ref.watch(vendorOrdersProvider.notifier);
  return VendorOrderCounts(orders.api, orders);
});

class VendorOrderCounts extends ChangeNotifier {
  VendorOrderCounts(this.api, this.orders);
  final VendorOrdersApi api;
  final VendorOrdersController orders;
  Map<String, int> values = {};
  bool failed = false, busy = false, _disposed = false, _again = false;
  String? _query;
  DateTime? _date;
  bool get current =>
      !failed && _query == orders.search && _date == orders.date;
  Future<void> load() async {
    if (_disposed) return;
    if (busy) {
      _again = true;
      return;
    }
    busy = true;
    final query = orders.search, date = orders.date;
    try {
      const statuses = [
        'ALL',
        'PENDING',
        'NEW',
        'ACCEPTED',
        'PREPARING',
        'OUT_FOR_DELIVERY',
        'DELIVERED',
        'CANCELLED',
        'FAILED'
      ];
      final pages = await Future.wait([
        for (final status in statuses)
          api.vendorOrdersControllerList(
              status: status == 'PENDING' ? 'ALL' : status,
              tab: status == 'PENDING' ? 'ONGOING' : null,
              q: query,
              date: date,
              limit: 1,
              offset: 0),
      ]);
      if (_disposed) return;
      if (query != orders.search || date != orders.date) return;
      final next = <String, int>{
        for (var i = 0; i < statuses.length; i++)
          statuses[i]: pages[i].data!.total,
      };
      values = next;
      _query = query;
      _date = date;
      failed = false;
    } catch (error) {
      if (!_disposed) {
        failed = true;
        if (error is DioException &&
            [401, 403].contains(error.response?.statusCode)) {
          values = {};
        }
      }
    } finally {
      busy = false;
      if (!_disposed) {
        notifyListeners();
        if (_again || query != orders.search || date != orders.date) {
          _again = false;
          unawaited(load());
        }
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class VendorOrderManagementPage extends ConsumerStatefulWidget {
  const VendorOrderManagementPage(
      {this.initialSubscriptions = false, super.key});
  final bool initialSubscriptions;
  @override
  ConsumerState<VendorOrderManagementPage> createState() => _ManagementState();
}

class _ManagementState extends ConsumerState<VendorOrderManagementPage>
    with SingleTickerProviderStateMixin {
  late final TabController tabs;
  @override
  void initState() {
    super.initState();
    tabs = TabController(
        length: 2,
        vsync: this,
        initialIndex: widget.initialSubscriptions ? 1 : 0);
    tabs.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant VendorOrderManagementPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.initialSubscriptions && widget.initialSubscriptions) {
      tabs.index = 1;
    }
  }

  @override
  void dispose() {
    tabs.removeListener(_changed);
    tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n,
        counts = ref.watch(vendorOrderCountsProvider),
        subscriptions = ref.watch(vendorSubscriptionsProvider);
    ref.listen(vendorOrdersProvider, (_, model) {
      if (!model.busy && model.ready) unawaited(counts.load());
    });
    final valid = counts.current;
    return VendorReferenceFrame(
        drawer: const RoleMenuDrawer(role: AppRole.vendor),
        title: l.navOrders,
        subtitle: l.remainingVendorSubscriptionListSubtitle,
        headerGradient: remainingGradient,
        actionBesideTitle: true,
        compactTitleBanner: true,
        singleLineAction: true,
        headerIcon: Icons.shopping_cart_outlined,
        action: VendorAction(
            label: l.vendorNewOrder,
            icon: Icons.add,
            inline: true,
            outline: true,
            onPressed: () => const VendorCustomersRoute().go(context)),
        appBarActions: [
          SbIconButton(
              icon:
                  tabs.index == 0 ? Icons.local_shipping_outlined : Icons.tune,
              semanticLabel: tabs.index == 0 ? l.deliveryTitle : l.subSettings,
              onPressed: () => context.push(tabs.index == 0
                  ? '/vendor/deliveries'
                  : '/vendor/subscription-settings')),
        ],
        body: Column(children: [
          TabBar(controller: tabs, tabs: [
            Tab(
                height:
                    MediaQuery.textScalerOf(context).scale(14) > 21 ? 112 : 56,
                key: const ValueKey('vendor-orders-tab'),
                child: Text(
                    valid && counts.values['ALL'] != null
                        ? l.vendorManagementCount(
                            l.navOrders, counts.values['ALL']!)
                        : l.navOrders,
                    textAlign: TextAlign.center)),
            Tab(
                height:
                    MediaQuery.textScalerOf(context).scale(14) > 21 ? 112 : 56,
                key: const ValueKey('vendor-subscriptions-tab'),
                child: Text(
                    subscriptions.ready
                        ? l.vendorManagementCount(
                            l.subTitle, subscriptions.rows.length)
                        : l.subTitle,
                    textAlign: TextAlign.center)),
          ]),
          if (counts.failed && tabs.index == 0)
            Padding(
                padding: const EdgeInsets.all(8),
                child: Text(counts.values.isEmpty
                    ? l.vendorCountsUnavailable
                    : l.vendorCountsStale)),
          Expanded(
              child: IndexedStack(index: tabs.index, children: [
            Offstage(
                offstage: tabs.index != 0,
                child: VendorOrdersPage(
                    embedded: true,
                    statusCounts: valid ? counts.values : const {})),
            Offstage(
                offstage: tabs.index != 1,
                child: const VendorSubscriptionsPage(embedded: true)),
          ])),
        ]));
  }
}
