// S-C-01 / T-043
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import '../../core/router/routes.dart';
import '../auth/session_controller.dart';
import '../notifications/notifications_controller.dart';
import '../customers/customer_links_controller.dart';
import '../customers/customer_links_prompt.dart';
import 'home_controller.dart';
import 'ordered_vendors.dart';
import 'home_dashboard_widgets.dart';

String homeStatus(AppLocalizations l, String status) => switch (status) {
      'NEW' => l.homeStatusNew,
      'ACCEPTED' => l.homeStatusAccepted,
      'PREPARING' => l.homeStatusPreparing,
      'OUT_FOR_DELIVERY' => l.homeStatusOut,
      'DELIVERED' => l.homeStatusDelivered,
      'REJECTED' => l.homeStatusRejected,
      'CANCELLED' => l.homeStatusCancelled,
      'FAILED' => l.homeStatusFailed,
      _ => l.homeStatusUnknown,
    };

class CustomerHomePage extends ConsumerStatefulWidget {
  const CustomerHomePage({super.key});
  @override
  ConsumerState<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends ConsumerState<CustomerHomePage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(() {
      if (mounted) unawaited(ref.read(notificationsProvider).load('CUSTOMER'));
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The link prompt may be collapsed/unmounted when its initial list is empty.
    // Home must refresh independently when another device adds a matching contact.
    if (state == AppLifecycleState.resumed &&
        mounted &&
        ref.read(sessionProvider).user?.activeRole?.value == 'CUSTOMER') {
      unawaited(refresh());
    }
  }

  Future<void> refresh() async {
    await Future.wait([
      ref.read(homeProvider).load(),
      ref.read(orderedVendorsProvider).load(),
      ref.read(notificationsProvider).load('CUSTOMER'),
      ref.read(customerLinksProvider).load()
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final model = ref.watch(homeProvider),
        inbox = ref.watch(notificationsProvider),
        l = context.l10n;
    final data = model.home, location = model.location;
    final links = ref.watch(customerLinksProvider);
    final hasLinkNotice = links.requests.isNotEmpty || links.pending != null;
    final unread =
        inbox.role == 'CUSTOMER' && inbox.failure == null ? inbox.unread : 0;
    final name = ref.watch(sessionProvider).user?.name?.trim();
    return SbScaffold(
        backgroundColor: const Color(0xFFFFFDFC),
        body: SafeArea(
            child: RefreshIndicator(
                onRefresh: refresh,
                child: SbListView(
                    spacing: 8,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      Row(children: [
                        IconButton(
                            tooltip: l.routeSettings,
                            color: dashboardOrange,
                            onPressed: () =>
                                const CommonRoute(CommonPage.settings)
                                    .push<void>(context),
                            icon: const Icon(Icons.menu_rounded)),
                        Expanded(
                            child: DashboardBrand(
                                title: l.appName, tagline: l.dashboardTagline)),
                      ]),
                      Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                                child: TextButton.icon(
                                    style: TextButton.styleFrom(
                                        backgroundColor: dashboardPeach,
                                        foregroundColor: dashboardOrange),
                                    onPressed: model.busy
                                        ? null
                                        : () => const CustomerLocationRoute()
                                            .push<void>(context),
                                    icon:
                                        const Icon(Icons.location_on_outlined),
                                    label: Text(location == null
                                        ? l.homeChooseLocation
                                        : l.homeLocation(location.address,
                                            location.city, location.pincode)))),
                            SbIconButton(
                                icon: Icons.favorite_outline,
                                semanticLabel: l.discoveryFavorites,
                                onPressed: () => const CustomerFavoritesRoute()
                                    .push<void>(context)),
                            Badge(
                                isLabelVisible: unread > 0,
                                child: SbIconButton(
                                    icon: Icons.notifications_outlined,
                                    semanticLabel: unread > 0
                                        ? l.homeUnread(unread)
                                        : l.routeNotifications,
                                    onPressed: () async {
                                      await const CommonRoute(
                                              CommonPage.notifications)
                                          .push<void>(context);
                                      if (mounted) {
                                        unawaited(ref
                                            .read(notificationsProvider)
                                            .load('CUSTOMER'));
                                      }
                                    })),
                          ]),
                      DashboardBanner(
                          eyebrow: l.dashboardHello,
                          title: name == null || name.isEmpty
                              ? l.customerWelcomeTitle
                              : name,
                          subtitle: l.dashboardMakeToday,
                          icon: Icons.shopping_basket_rounded),
                      SbSearchEntry(
                          label: l.homeSearchTitle,
                          onPressed: () =>
                              const CustomerSearchRoute().push<void>(context)),
                      if (hasLinkNotice) const CustomerLinksPrompt(),
                      if (model.busy) const SbSkeleton(lines: 2),
                      if (model.failure != null)
                        Semantics(
                            liveRegion: true,
                            child: Text(model.failure!.toMessage(l))),
                      if (model.stale) Text(l.homeStale),
                      if (data != null) ...[
                        Semantics(
                            header: true,
                            child: Text(l.homeCategories,
                                style: Theme.of(context).textTheme.titleLarge)),
                        if (data.categories.isEmpty)
                          SbEmpty(message: l.homeNoCategories),
                        DashboardTileGrid(children: [
                          for (final category in data.categories)
                            DashboardTile(
                                icon:
                                    SbCategoryVisual.forName(category.name).$1,
                                label: category.available
                                    ? category.name
                                    : l.homeComingSoon(category.name),
                                onPressed: category.available && !model.stale
                                    ? () => CustomerSearchRoute(
                                            category: category.id)
                                        .push<void>(context)
                                    : null),
                          DashboardTile(
                              icon: Icons.grid_view_rounded,
                              label: l.dashboardMoreServices,
                              onPressed: () =>
                                  const CustomerServicesRoute().go(context)),
                        ]),
                        DashboardBanner(
                            title: l.dashboardEssentials,
                            subtitle: l.dashboardOrderManage,
                            icon: Icons.delivery_dining_rounded,
                            action: l.dashboardExplore,
                            onPressed: () =>
                                const CustomerServicesRoute().go(context)),
                        DashboardSectionTitle(title: l.dashboardQuickActions),
                        DashboardTileGrid(children: [
                          DashboardTile(
                              icon: Icons.add_shopping_cart_rounded,
                              label: l.dashboardPlaceOrder,
                              onPressed: () => const CustomerDiscoveryRoute()
                                  .push<void>(context)),
                          DashboardTile(
                              icon: Icons.receipt_long_outlined,
                              label: l.dashboardMyOrders,
                              tint: const Color(0xFFFFEFF0),
                              onPressed: () =>
                                  const CustomerOrdersRoute().go(context)),
                          DashboardTile(
                              icon: Icons.favorite_outline,
                              label: l.discoveryFavorites,
                              tint: const Color(0xFFEDF7FF),
                              onPressed: () => const CustomerFavoritesRoute()
                                  .push<void>(context)),
                          DashboardTile(
                              icon: Icons.location_on_outlined,
                              label: l.dashboardAddresses,
                              tint: const Color(0xFFF3F0FF),
                              onPressed: () => const CustomerAddressesRoute()
                                  .push<void>(context)),
                        ]),
                        SbMenuRow(
                            title: l.expensesTitle,
                            subtitle: l.expensesHomeHelp,
                            icon: Icons.pie_chart_outline,
                            onTap: () => const CustomerExpensesRoute()
                                .push<void>(context)),
                        const OrderedVendorsPanel(),
                        const SizedBox(height: 20),
                        Semantics(
                            header: true,
                            child: Text(l.homeToday,
                                style: Theme.of(context).textTheme.titleLarge)),
                        Text(DateFormat.yMMMd('en').format(data.businessDate)),
                        if (data.deliveries.isEmpty)
                          SbEmpty(
                              message: l.homeNoDeliveries,
                              icon: Icons.local_shipping_outlined),
                        for (final row in data.deliveries)
                          SbPanel(padding: 12, gap: 6, children: [
                            Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                          color: SbColors.successContainer,
                                          borderRadius:
                                              BorderRadius.circular(13)),
                                      child: const Icon(
                                          Icons.local_shipping_outlined)),
                                  const SizedBox(width: 11),
                                  Expanded(
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          spacing: 4,
                                          children: [
                                        Text(row.vendorName ?? l.homeVendor,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall),
                                        Text(l.homeOrder(row.orderNo),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall),
                                        Text(row.timeSlot),
                                        for (final item in row.items)
                                          Text(l.homeProduct(
                                              item.name, item.qty)),
                                      ])),
                                ]),
                            Semantics(
                                liveRegion: true,
                                child: SbStatusPill(
                                    label: homeStatus(l, row.status.value),
                                    status: row.status.value)),
                          ]),
                        if (data.nextCursor != null)
                          SbButton(
                              label: l.homeMoreDeliveries,
                              onPressed: model.busy || model.stale
                                  ? null
                                  : model.more),
                      ],
                      SbButton(
                          label: l.homeRefresh,
                          variant: SbButtonVariant.secondary,
                          onPressed: model.busy ? null : refresh),
                    ]))));
  }
}
