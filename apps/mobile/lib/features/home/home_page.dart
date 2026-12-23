// S-C-01 / T-043
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import '../../core/router/routes.dart';
import '../auth/session_controller.dart';
import '../notifications/notifications_controller.dart';
import '../customers/customer_links_controller.dart';
import '../customers/customer_links_prompt.dart';
import 'home_controller.dart';
import 'ordered_vendors.dart';
import 'dashboard_spending.dart';
import '../orders/customer_orders_controller.dart';
import '../discovery/discovery_controller.dart';
import '../subscriptions/vendor_subscriptions_pages.dart'
    show subscriptionMoney;
import 'home_dashboard_widgets.dart';
import '../../core/router/role_menu_drawer.dart';
import '../../core/router/guards.dart';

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
  final scaffold = GlobalKey<ScaffoldState>();
  bool? wasVisible;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible =
        TickerMode.of(context) && ModalRoute.isCurrentOf(context) != false;
    if (wasVisible == false && visible) {
      Future.microtask(() {
        if (mounted &&
            ref.read(sessionProvider).user?.activeRole?.value == 'CUSTOMER') {
          unawaited(refresh());
        }
      });
    }
    wasVisible = visible;
  }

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
    if (state == AppLifecycleState.resumed &&
        mounted &&
        ref.read(sessionProvider).user?.activeRole?.value == 'CUSTOMER') {
      unawaited(refresh());
    }
  }

  Future<void> refresh() => Future.wait([
        ref.read(homeProvider).load(),
        ref.read(orderedVendorsProvider).load(),
        ref.read(notificationsProvider).load('CUSTOMER'),
        ref.read(customerLinksProvider).load(),
        ref.read(dashboardSpendingProvider).load(),
      ]).then((_) {});
  void orders(String tab) {
    unawaited(ref.read(customerOrdersProvider).load(filter: tab));
    context.go('/customer/orders?tab=$tab');
  }

  Future<void> unavailable(String name) async {
    final l = context.l10n;
    await showDialog<void>(
        context: context,
        builder: (dialog) => AlertDialog(
                title: Text(name),
                content: Text(l.homeComingSoon(name)),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(dialog),
                      child: Text(l.refClose)),
                  TextButton(
                      onPressed: () {
                        Navigator.pop(dialog);
                        const CustomerServicesRoute().go(context);
                      },
                      child: Text(l.dashboardExplore)),
                ]));
  }

  HomeCategory? category(List<HomeCategory> categories, List<String> words) =>
      categories
          .where((c) => words.any(
              (word) => '${c.code} ${c.name}'.toLowerCase().contains(word)))
          .firstOrNull;
  void openCategory(HomeCategory? row, String name) {
    if (row != null && row.available && !ref.read(homeProvider).stale) {
      CustomerSearchRoute(category: row.id).push<void>(context);
    } else {
      unavailable(name);
    }
  }

  Widget header(HomeController home, int unread) {
    final l = context.l10n;
    final location = home.location,
        full = location == null
            ? l.homeChooseLocation
            : l.homeLocation(location.address, location.city, location.pincode);
    Widget bell() => SizedBox(
        width: 48,
        height: 48,
        child: Stack(children: [
          IconButton(
              tooltip: unread > 0 ? l.homeUnread(unread) : l.routeNotifications,
              onPressed: () async {
                await const CommonRoute(CommonPage.notifications)
                    .push<void>(context);
                if (mounted) {
                  unawaited(ref.read(notificationsProvider).load('CUSTOMER'));
                }
              },
              icon: const Icon(Icons.notifications,
                  color: Color(0xFFCE360B), size: 26)),
          if (unread > 0)
            const Positioned(
                right: 6,
                top: 5,
                child: ExcludeSemantics(
                    child: CircleAvatar(
                        radius: 4, backgroundColor: Color(0xFFE60024))))
        ]));
    Widget place() => Tooltip(
        message: full,
        child: TextButton.icon(
            onPressed: home.busy
                ? null
                : () => const CustomerLocationRoute().push<void>(context),
            style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 7),
                foregroundColor: dashboardOrange),
            icon: const Icon(Icons.location_on, size: 18),
            label: Row(mainAxisSize: MainAxisSize.min, children: [
              Flexible(
                  child: Text(location?.city ?? l.homeChooseLocation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: dashboardType(12.5))),
              const SizedBox(width: 5),
              const Icon(Icons.keyboard_arrow_down,
                  size: 18, color: dashboardOrange)
            ])));
    final brand = SupplyBrand(
        supply: l.refSupply, biz: l.refBiz, tagline: l.dashboardTagline);
    final menu = IconButton(
        tooltip: l.refMenu,
        onPressed: () => scaffold.currentState!.openDrawer(),
        icon: const Icon(Icons.menu, color: dashboardOrange, size: 24));
    return LayoutBuilder(builder: (context, box) {
      if (box.maxWidth < 340 ||
          MediaQuery.textScalerOf(context).scale(12) > 18) {
        return Column(children: [
          Row(children: [menu, Expanded(child: brand), bell()]),
          Align(
              alignment: Alignment.centerRight,
              child: DecoratedBox(
                  decoration: BoxDecoration(
                      color: const Color(0xFFFFFAF7),
                      borderRadius: BorderRadius.circular(24)),
                  child: place()))
        ]);
      }
      return Row(children: [
        SizedBox(width: 40, child: menu),
        Expanded(child: brand),
        const SizedBox(width: 5),
        ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 105),
            child: DecoratedBox(
                decoration: BoxDecoration(
                    color: const Color(0xFFFFFAF7),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFF7EDE6))),
                child: place())),
        bell()
      ]);
    });
  }

  Widget drawer() => RoleMenuDrawer(
      role: AppRole.customer,
      onRefresh: () => unawaited(refresh()),
      footer: const OrderedVendorsPanel());

  @override
  Widget build(BuildContext context) {
    final l = context.l10n,
        home = ref.watch(homeProvider),
        inbox = ref.watch(notificationsProvider),
        links = ref.watch(customerLinksProvider),
        spending = ref.watch(dashboardSpendingProvider);
    final data = home.home,
        stats = spending.data?.summary,
        name = ref.watch(sessionProvider).user?.name?.trim();
    final hour = data?.serverTime
        .toUtc()
        .add(const Duration(hours: 5, minutes: 30))
        .hour;
    final greeting = hour == null
        ? l.dashboardHello
        : hour < 12
            ? l.refMorning
            : hour < 17
                ? l.refAfternoon
                : l.refEvening;
    final categories = data?.categories ?? <HomeCategory>[];
    final milk = category(categories, ['milk', 'dairy']),
        dairy =
            category(categories, ['dairy product', 'dairy_product']) ?? milk;
    final entries = [
      (l.refMilk, 0, milk),
      (l.refDairy, 1, dairy),
      (l.refWater, 2, category(categories, ['water'])),
      (l.refTiffin, 3, category(categories, ['tiffin', 'meal'])),
      (l.refLaundry, 4, category(categories, ['laundry'])),
      (
        l.refGroceries,
        5,
        category(categories, ['grocer', 'vegetable', 'fruit'])
      ),
      (l.refFood, 6, category(categories, ['restaurant', 'food']))
    ];
    String amount(String? value) => value == null
        ? l.refUnavailable
        : subscriptionMoney(l, BigInt.parse(value))
            .replaceFirst(RegExp(r'\.00$'), '');
    final unread =
        inbox.role == 'CUSTOMER' && inbox.failure == null ? inbox.unread : 0;
    return Scaffold(
        key: scaffold,
        backgroundColor: Colors.white,
        drawer: drawer(),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: RefreshIndicator(
                        onRefresh: refresh,
                        child: SbListView(
                            spacing: 6,
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                            children: [
                              header(home, unread),
                              DashboardGreeting(
                                  greeting: greeting,
                                  name: name == null || name.isEmpty
                                      ? l.refWelcome
                                      : name,
                                  subtitle: l.dashboardMakeToday,
                                  brand: l.appName),
                              Material(
                                  color: Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(22),
                                      side: const BorderSide(
                                          color: Color(0xFFF1E5DE))),
                                  elevation: 2,
                                  shadowColor: const Color(0x205C2C0B),
                                  clipBehavior: Clip.antiAlias,
                                  child: Row(children: [
                                    Expanded(
                                        child: InkWell(
                                            onTap: () =>
                                                const CustomerSearchRoute()
                                                    .push<void>(context),
                                            child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 12),
                                                child: Row(children: [
                                                  const Icon(Icons.search,
                                                      color: Color(0xFFC6320C),
                                                      size: 23),
                                                  const SizedBox(width: 9),
                                                  Expanded(
                                                      child: Text(l.refSearch,
                                                          style: dashboardType(
                                                              11.5,
                                                              color: const Color(
                                                                  0xFF54515A)),
                                                          maxLines: 2))
                                                ])))),
                                    IconButton(
                                        tooltip: l.discoveryFavorites,
                                        onPressed: () =>
                                            const CustomerFavoritesRoute()
                                                .push<void>(context),
                                        icon: const Icon(Icons.favorite_border,
                                            color: dashboardOrange, size: 23))
                                  ])),
                              if (links.requests.isNotEmpty ||
                                  links.pending != null)
                                const CustomerLinksPrompt(),
                              if (home.busy && data == null)
                                const SbSkeleton(lines: 2),
                              if (home.failure != null)
                                Text(home.failure!.toMessage(l)),
                              if (home.stale) Text(l.homeStale),
                              ReferenceGrid(children: [
                                for (final entry in entries)
                                  DashboardCategoryTile(
                                      key:
                                          ValueKey('home-category:${entry.$2}'),
                                      label: entry.$1,
                                      art: entry.$2,
                                      available: entry.$3?.available == true,
                                      semanticLabel: entry.$3?.available == true
                                          ? entry.$1
                                          : l.homeComingSoon(entry.$1),
                                      onPressed: () =>
                                          openCategory(entry.$3, entry.$1)),
                                DashboardCategoryTile(
                                    label: l.dashboardMoreServices,
                                    art: 7,
                                    available: true,
                                    semanticLabel: l.dashboardMoreServices,
                                    onPressed: () =>
                                        const CustomerServicesRoute()
                                            .go(context))
                              ]),
                              ReferencePromo(
                                  daily: l.refDaily,
                                  essentials: l.refEssentials,
                                  oneApp: l.refOneApp,
                                  steps: [
                                    l.refOrder,
                                    l.refManage,
                                    l.refPay,
                                    l.refRelax
                                  ],
                                  action: l.dashboardExplore,
                                  benefits: [
                                    l.refFresh,
                                    l.refReliable,
                                    l.refOnTime,
                                    l.refTrusted
                                  ],
                                  onPressed: () => const CustomerServicesRoute()
                                      .go(context)),
                              ReferenceGrid(children: [
                                ReferenceMetric(
                                    icon: Icons.account_balance_wallet,
                                    label: l.refTotalSpend,
                                    value: amount(stats?.allTimeTotalPaise),
                                    tint: const Color(0xFFE8FBF1),
                                    iconColor: const Color(0xFFFF8A0B),
                                    onPressed: () =>
                                        const CustomerExpensesRoute()
                                            .go(context)),
                                ReferenceMetric(
                                    icon: Icons.calendar_month,
                                    label: l.refThisMonth,
                                    value: amount(stats?.totalPaise),
                                    tint: const Color(0xFFFFEEF1),
                                    iconColor: const Color(0xFFFE3658),
                                    onPressed: () =>
                                        const CustomerExpensesRoute()
                                            .go(context)),
                                ReferenceMetric(
                                    icon: Icons.account_balance_wallet_outlined,
                                    label: l.expensesOther,
                                    value: amount(stats?.manualPaise),
                                    tint: const Color(0xFFEAF7FF),
                                    iconColor: const Color(0xFF008FF4),
                                    onPressed: () =>
                                        const CustomerExpensesRoute()
                                            .go(context)),
                                ReferenceMetric(
                                    icon: Icons.receipt_long,
                                    label: l.expensesUpcoming,
                                    value:
                                        stats?.allUpcomingCount?.toString() ??
                                            l.refUnavailable,
                                    tint: const Color(0xFFFFF7E6),
                                    iconColor: const Color(0xFFF6AC00),
                                    onPressed: () => orders('ONGOING')),
                              ]),
                              if (spending.stale)
                                TextButton(
                                    onPressed:
                                        spending.busy ? null : spending.load,
                                    child: Text(l.refSpendRetry)),
                              ReferenceSectionHeading(
                                  title: l.dashboardQuickActions,
                                  action: l.refSeeAll,
                                  onPressed: () =>
                                      scaffold.currentState!.openDrawer()),
                              ReferenceGrid(children: [
                                ReferenceQuickAction(
                                    icon: Icons.person_add_alt_1,
                                    label: l.refAddVendor,
                                    tint: const Color(0xFFFFF3E9),
                                    onPressed: () =>
                                        const CustomerDiscoveryRoute()
                                            .push<void>(context)),
                                ReferenceQuickAction(
                                    icon: Icons.add,
                                    label: l.dashboardPlaceOrder,
                                    tint: const Color(0xFFFFF0F2),
                                    onPressed: () =>
                                        const CustomerDiscoveryRoute()
                                            .push<void>(context)),
                                ReferenceQuickAction(
                                    icon: Icons.autorenew,
                                    label: l.refRepeatOrder,
                                    tint: const Color(0xFFFFF0F0),
                                    onPressed: () => orders('DELIVERED')),
                                ReferenceQuickAction(
                                    icon: Icons.event_repeat,
                                    label: l.refAddSubscription,
                                    tint: const Color(0xFFF0F3FF),
                                    onPressed: () =>
                                        const CustomerDiscoveryRoute(
                                                subscription: true)
                                            .push<void>(context)),
                              ]),
                              ReferenceSectionHeading(
                                  title: l.homeToday,
                                  action: l.refSeeAll,
                                  onPressed: () => orders('ALL')),
                              if (data != null && data.deliveries.isNotEmpty)
                                ReferenceGrid(normalColumns: 3, children: [
                                  for (final row in data.deliveries)
                                    _DeliveryCard(row: row)
                                ])
                              else if (!home.busy)
                                SbEmpty(
                                    message: l.homeNoDeliveries,
                                    icon: Icons.local_shipping_outlined),
                              if (data?.nextCursor != null)
                                TextButton(
                                    onPressed: home.busy || home.stale
                                        ? null
                                        : home.more,
                                    child: Text(l.homeMoreDeliveries)),
                            ]))))));
  }
}

int deliveryArt(String name) {
  final text = name.toLowerCase();
  if (text.contains('water')) return 2;
  if (text.contains('tiffin') || text.contains('meal')) return 3;
  if (['curd', 'paneer', 'cheese', 'ghee', 'dahi'].any(text.contains)) return 1;
  if (text.contains('milk') || text.contains('dairy')) return 0;
  return 5;
}

class _DeliveryCard extends ConsumerWidget {
  const _DeliveryCard({required this.row});
  final HomeDelivery row;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n, item = row.items.firstOrNull;
    final status = row.status.value,
        color = status == 'DELIVERED'
            ? const Color(0xFF15913E)
            : status == 'OUT_FOR_DELIVERY'
                ? const Color(0xFFDB6B14)
                : ['REJECTED', 'CANCELLED', 'FAILED'].contains(status)
                    ? const Color(0xFFBB2525)
                    : const Color(0xFF176BD2);
    final label = status == 'OUT_FOR_DELIVERY'
        ? l.refOnTheWay
        : status == 'ACCEPTED'
            ? l.refScheduled
            : homeStatus(l, status);
    final icon = status == 'DELIVERED'
        ? Icons.check_circle
        : status == 'OUT_FOR_DELIVERY'
            ? Icons.local_shipping
            : Icons.schedule;
    final quantity = item == null
        ? row.timeSlot
        : item.unitValue != null && item.unitType != null
            ? '${item.qty == 1 ? '' : '${item.qty} x '}${item.unitValue} ${item.unitType}'
            : l.refPacks(item.qty);
    Widget art =
        ReferenceArt(deliveryArt(item?.name ?? ''), width: 26, height: 28);
    if (item?.imageMediaId != null) {
      final model = ref.watch(vendorProvider(row.vendorId));
      final fallback = art;
      art = FutureBuilder(
          future: model.image(item!.imageMediaId!),
          builder: (context, snapshot) => snapshot.hasData
              ? Image.memory(snapshot.data!,
                  width: 26,
                  height: 28,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => fallback)
              : fallback);
    }
    return Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        elevation: 1,
        shadowColor: const Color(0x181C2230),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
            onTap: () => CustomerOrderRoute(row.id).go(context),
            child: Padding(
                padding: const EdgeInsets.all(5),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            art,
                            const SizedBox(width: 4),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(
                                      item?.name ??
                                          row.vendorName ??
                                          l.homeVendor,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: dashboardType(10.5,
                                          weight: FontWeight.w700)),
                                  Text(quantity,
                                      style: dashboardType(10,
                                          color: const Color(0xFF51515A))),
                                  if (row.items.length > 1)
                                    Text(
                                        l.refMoreProducts(row.items.length - 1),
                                        style: dashboardType(9.5)),
                                ]))
                          ]),
                      const SizedBox(height: 3),
                      Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 2),
                          decoration: BoxDecoration(
                              color: color.withValues(alpha: .06),
                              borderRadius: BorderRadius.circular(8)),
                          child: Row(children: [
                            Icon(icon, color: color, size: 16),
                            const SizedBox(width: 4),
                            Expanded(
                                child: Text(label,
                                    style: dashboardType(10.5,
                                        weight: FontWeight.w700, color: color)))
                          ])),
                    ]))));
  }
}
