// T-031 / S-V-05/S-V-19. Existing five-branch shell retains each navigation stack.
import 'package:flutter/material.dart';
import '../../core/widgets/remaining_reference.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/compact_sections.dart';
import '../../core/widgets/reference_presentation.dart';
import '../../core/widgets/vendor_reference.dart';
import '../../core/router/routes.dart';
import '../../core/router/guards.dart';
import '../subscriptions/vendor_subscriptions_pages.dart'
    show subscriptionMoney, subscriptionAmount;
import '../subscriptions/vendor_subscriptions_controller.dart'
    show subscriptionParseDate;
import 'dashboard_controller.dart';
import 'category_banner_artwork.dart';
import '../onboarding/vendor_registration_page.dart';
import '../../core/router/role_menu_drawer.dart';

String dashboardLitres(String value) {
  final parts = value.split('.'),
      fraction =
          parts.length < 2 ? '' : parts[1].replaceFirst(RegExp(r'0+$'), '');
  final whole = subscriptionAmount(BigInt.parse(parts[0]) * BigInt.from(100))
      .split('.')
      .first;
  return '$whole${fraction.isEmpty ? '' : '.$fraction'}';
}

String dashboardUpdated(DateTime value) => DateFormat('MMM d, y HH:mm', 'en')
    .format(value.toUtc().add(const Duration(hours: 5, minutes: 30)));

class VendorDashboardPage extends ConsumerStatefulWidget {
  const VendorDashboardPage({super.key});
  @override
  ConsumerState<VendorDashboardPage> createState() => _DashboardState();
}

class _DashboardState extends ConsumerState<VendorDashboardPage>
    with WidgetsBindingObserver {
  DashboardController? initialized;
  final date = TextEditingController();
  String? error, syncedDate;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    date.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) ref.read(dashboardProvider).load();
  }

  Future<void> open(DashboardController m, String route) async {
    await context.push(route);
    await m.load();
  }

  void orders(DashboardController m, String filter) {
    final day = m.selectedDate;
    if (day == null) return;
    open(
        m,
        Uri(
            path: '/vendor/dashboard-orders',
            queryParameters: {'date': day, 'filter': filter}).toString());
  }

  @override
  Widget build(BuildContext context) {
    final m = ref.watch(dashboardProvider), l = context.l10n, v = m.metrics;
    if (initialized != m) {
      initialized = m;
      date.clear();
      Future.microtask(m.load);
    }
    if (syncedDate != m.selectedDate) {
      syncedDate = m.selectedDate;
      date.text = m.selectedDate ?? '';
    }
    String money(String value) => subscriptionMoney(l, BigInt.parse(value));
    final water = (v?.shopName ?? '').toLowerCase().contains('water');
    final welcomeBanner = m.categoryBanners?.banners
        .where((b) => b.slot.value == 'WELCOME')
        .firstOrNull;
    final promotionBanner = m.categoryBanners?.banners
        .where((b) => b.slot.value == 'PROMOTION')
        .firstOrNull;
    final welcomeImage = m.bannerBytes(welcomeBanner);
    final promotionImage = m.bannerBytes(promotionBanner);
    final hour =
        v?.serverTime.toUtc().add(const Duration(hours: 5, minutes: 30)).hour ??
            9;
    return VendorReferenceFrame(
        drawer: RoleMenuDrawer(
            role: AppRole.vendor,
            onRefresh: () {
              m.load();
            }),
        body: RefreshIndicator(
            onRefresh: m.load,
            child: SbListView(
                spacing: 10,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: SbInsets.screen,
                children: [
                  const VendorProfileCompletionCard(),
                  if (v == null ||
                      m.failure != null ||
                      m.stale ||
                      m.cacheUnavailable)
                    DashboardFeedback(model: m, showUpdated: false),
                  if (v != null) ...[
                    VendorBusinessHero(
                        name: v.shopName ?? l.dashShopMissing,
                        city: v.city ?? l.dashCityMissing,
                        greeting: hour < 12
                            ? l.refMorning
                            : hour < 17
                                ? l.vendorAfternoon
                                : l.vendorEvening,
                        supplier: m.categoryBanners?.categoryName ??
                            (water
                                ? l.vendorWaterSupplier
                                : l.vendorSupplyPartner),
                        verifiedLabel: v.verified ? l.onboardingVerified : '',
                        subtitle: l.refVendorWelcome,
                        onProfile: () => open(m, '/vendor/settings'),
                        photo: welcomeImage == null && m.hasPhoto
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: Image.memory(m.photo!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                        Icons.storefront_outlined,
                                        color: vendorOrange)))
                            : null,
                        art: welcomeBanner?.active == false
                            ? const SizedBox.shrink()
                            : welcomeImage != null
                                ? CategoryBannerArtwork(
                                    image: welcomeBanner!.image!,
                                    bytes: welcomeImage)
                                : water
                                    ? const ReferenceWaterArt()
                                    : const Icon(Icons.storefront_outlined,
                                        size: 60, color: vendorOrange)),
                    Wrap(spacing: 12, runSpacing: 4, children: [
                      Text(l.dashSelectedDate(m.selectedDate ?? ''),
                          style: Theme.of(context).textTheme.bodySmall),
                      Text(l.dashUpdated(dashboardUpdated(v.serverTime)),
                          style: Theme.of(context).textTheme.bodySmall),
                    ]),
                    VendorSummaryGrid(children: [
                      _Metric(
                          label: l.dashOrders,
                          value: '${v.todayOrders}',
                          icon: Icons.receipt_long_outlined,
                          onTap: () => orders(m, 'ALL')),
                      _Metric(
                          label: l.dashCompleted,
                          value: '${v.completedOrders}',
                          icon: Icons.check_circle_outline,
                          onTap: () => orders(m, 'DELIVERED')),
                      _Metric(
                          label: l.dashPending,
                          value: '${v.pendingOrders}',
                          icon: Icons.pending_actions,
                          onTap: () => orders(m, 'PENDING')),
                      _Metric(
                          label: l.dashSales,
                          value: money(v.todaySalesPaise),
                          icon: Icons.currency_rupee,
                          onTap: () => open(
                              m, '/vendor/reports?date=${m.selectedDate}')),
                    ]),
                    const SizedBox(height: 8),
                    DashboardBanners(model: m),
                    if (promotionBanner?.active != false)
                      if (promotionImage != null)
                        CategoryPromotionBanner(
                            image: promotionBanner!.image!,
                            bytes: promotionImage)
                      else
                        VendorPromotion(
                            title: water
                                ? l.vendorWaterPromoTitle
                                : l.vendorPromoTitle,
                            description: l.vendorPromoDescription,
                            art: water
                                ? const ReferenceWaterArt()
                                : const Icon(Icons.storefront_outlined,
                                    size: 70, color: vendorOrange)),
                    Text(l.dashActions,
                        style: Theme.of(context).textTheme.titleLarge),
                    LayoutBuilder(builder: (context, constraints) {
                      final actions = <SbQuickAction>[
                        SbQuickAction(
                            icon: Icons.add_circle_outline,
                            label: l.productsAdd,
                            onPressed: () => open(m, '/vendor/products/new')),
                        SbQuickAction(
                            icon: Icons.receipt_long_outlined,
                            tint: SbColors.infoContainer,
                            label: l.navOrders,
                            onPressed: () => orders(m, 'ALL')),
                        SbQuickAction(
                            icon: Icons.people_outline,
                            tint: SbColors.successContainer,
                            label: l.navCustomers,
                            onPressed: () =>
                                const VendorCustomersRoute().go(context)),
                        SbQuickAction(
                            icon: Icons.payments_outlined,
                            tint: SbColors.warningContainer,
                            label: l.dashPaymentsShort,
                            onPressed: () => open(m, '/vendor/payments')),
                        SbQuickAction(
                            icon: Icons.point_of_sale,
                            tint: SbColors.peach,
                            label: l.salesTitle,
                            onPressed: () => open(m, '/vendor/sales')),
                        SbQuickAction(
                            icon: Icons.bar_chart,
                            tint: SbColors.neutralContainer,
                            label: l.dashReports,
                            onPressed: () => open(m, '/vendor/reports')),
                      ];
                      return SbQuickActionGrid(
                          actions: actions, maxColumns: 6, labelLines: 2);
                    }),
                    Card(
                        child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: SbAdaptiveRow(
                                content: Text(l.dashOrders,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium),
                                trailing: VendorAction(
                                    label: l.vendorViewOrders,
                                    outline: true,
                                    icon: Icons.arrow_forward,
                                    onPressed: () => orders(m, 'ALL'))))),
                    Text(l.vendorBusinessSummary,
                        style: Theme.of(context).textTheme.titleLarge),
                    LayoutBuilder(builder: (ctx, c) {
                      final count = c.maxWidth >= 700 &&
                                  MediaQuery.textScalerOf(ctx).scale(14) <= 20
                              ? 3
                              : c.maxWidth >= 320 &&
                                      MediaQuery.textScalerOf(ctx).scale(14) <=
                                          20
                                  ? 2
                                  : 1,
                          width = (c.maxWidth - (count - 1) * 8) / count;
                      Widget tile(String label, String value, IconData icon,
                              {VoidCallback? tap, String? hint}) =>
                          SizedBox(
                              width: value.length > 13 ? c.maxWidth : width,
                              child: _Metric(
                                  label: label,
                                  value: value,
                                  icon: icon,
                                  onTap: tap,
                                  hint: hint));
                      return Wrap(spacing: 8, runSpacing: 8, children: [
                        tile(l.dashLifetime, money(v.totalEarningsPaise),
                            Icons.bar_chart,
                            tap: () => open(m, '/vendor/reports'),
                            hint: l.reportsRangeHelp),
                        tile(
                            l.dashMilk,
                            l.dashLitres(dashboardLitres(v.milkStockLitres)),
                            Icons.inventory_2_outlined,
                            tap: () => open(m, '/vendor/dashboard-milk')),
                        tile(l.dashCustomers, '${v.activeCustomers}',
                            Icons.people_outline,
                            tap: () => open(m, '/vendor/dashboard-customers')),
                      ]);
                    }),
                    ExpansionTile(
                        title: Text(l.ordersDate),
                        childrenPadding: const EdgeInsets.only(bottom: 12),
                        children: [
                          Text(l.dashSelectedDate(m.selectedDate ?? '')),
                          SbFieldLabel(
                              label: l.ordersDate,
                              child: TextField(
                                  controller: date,
                                  enabled: !m.busy,
                                  decoration:
                                      InputDecoration(errorText: error))),
                          Wrap(spacing: 8, runSpacing: 8, children: [
                            SbButton(
                                label: l.dashApplyDate,
                                onPressed: m.busy
                                    ? null
                                    : () async {
                                        final valid =
                                            subscriptionParseDate(date.text) !=
                                                null;
                                        setState(() => error =
                                            valid ? null : l.ordersInvalidDate);
                                        if (valid) {
                                          await m.load(date: date.text);
                                        }
                                      }),
                            SbButton(
                                label: l.dashToday,
                                onPressed: m.busy
                                    ? null
                                    : () async {
                                        await m.load(today: true);
                                        if (mounted) {
                                          setState(() =>
                                              date.text = m.selectedDate ?? '');
                                        }
                                      }),
                          ]),
                        ]),
                    CompactSection(title: l.uiOverview, details: [
                      Text(l.dashScheduledInfo),
                      Text(l.dashGrossInfo),
                      Text(l.dashCurrentInfo),
                    ], children: const []),
                    if (m.failure == null && !m.stale && !m.cacheUnavailable)
                      DashboardFeedback(model: m, showUpdated: false),
                    if (v.milkStockUnmeasuredProducts > 0)
                      Text(l.dashUnknownMilk(v.milkStockUnmeasuredProducts)),
                  ] else if (!m.busy)
                    Text(l.dashNoCache),
                ])));
  }
}

class DashboardFeedback extends StatelessWidget {
  const DashboardFeedback(
      {required this.model, this.showUpdated = true, super.key});
  final bool showUpdated;
  final DashboardController model;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n, m = model;
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (m.busy) const SbSkeleton(lines: 2),
          if (m.failure != null)
            Semantics(liveRegion: true, child: Text(m.failure!.toMessage(l))),
          if (showUpdated && m.metrics != null)
            Text(l.dashUpdated(dashboardUpdated(m.metrics!.serverTime))),
          if (m.stale && m.metrics != null) Text(l.dashOffline),
          if (m.cacheUnavailable) Text(l.dashCacheUnavailable),
          if (!m.busy && (m.failure != null || m.stale))
            SbButton(label: l.authRetry, onPressed: m.load),
        ]);
  }
}

class DashboardBanners extends StatelessWidget {
  const DashboardBanners({required this.model, super.key});
  final DashboardController model;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n, m = model, status = m.plan?.status.value;
    if (m.metrics?.verified != false &&
        !m.planUnavailable &&
        (status == null || status == 'ACTIVE')) {
      return const SizedBox.shrink();
    }
    return CompactSection(children: [
      if (m.metrics?.verified == false)
        CompactControlPair(
            first: Text(l.dashVerification),
            second: SbButton(
                variant: SbButtonVariant.tertiary,
                label: l.onboardingRefresh,
                onPressed: () =>
                    const OnboardingRoute(OnboardingStep.status).go(context))),
      if (m.planUnavailable) Text(l.dashPlanUnavailable),
      if (status != null && status != 'ACTIVE')
        CompactControlPair(
            first: Text(switch (status) {
              'EXPIRED' => l.dashPlanExpired,
              'SCHEDULED' => l.dashPlanScheduled,
              'UNASSIGNED' => l.dashPlanUnassigned,
              _ => l.dashPlanUnavailable,
            }),
            second: SbButton(
                variant: SbButtonVariant.tertiary,
                label: l.plansView,
                onPressed: () => context.push('/vendor/plans'))),
    ]);
  }
}

class _Metric extends StatelessWidget {
  const _Metric(
      {required this.label,
      required this.value,
      required this.icon,
      this.onTap,
      this.hint});
  final String label, value;
  final IconData icon;
  final VoidCallback? onTap;
  final String? hint;
  @override
  Widget build(BuildContext context) => VendorStatistic(
      label: label, value: value, icon: icon, onTap: onTap, hint: hint);
}

class VendorMorePage extends ConsumerStatefulWidget {
  const VendorMorePage({super.key});
  @override
  ConsumerState<VendorMorePage> createState() => _MoreState();
}

class _MoreState extends ConsumerState<VendorMorePage> {
  DashboardController? initialized;
  @override
  Widget build(BuildContext context) {
    final m = ref.watch(dashboardProvider), l = context.l10n;
    if (initialized != m) {
      initialized = m;
      if (m.metrics == null) Future.microtask(m.load);
    }
    Widget row(String text, String? path, {String? subtitle}) => SbMenuRow(
        title: text,
        subtitle: subtitle,
        icon: path?.contains('khata') == true
            ? Icons.menu_book_outlined
            : path?.contains('subscription') == true
                ? Icons.event_repeat
                : path?.contains('delivery') == true ||
                        path?.contains('deliveries') == true
                    ? Icons.local_shipping_outlined
                    : path?.contains('settings') == true
                        ? Icons.settings_outlined
                        : path?.contains('payment') == true ? Icons.account_balance_wallet_outlined : path?.contains('sale') == true ? Icons.point_of_sale_outlined : path?.contains('availability') == true ? Icons.event_available_outlined : path?.contains('service-area') == true ? Icons.near_me_outlined : path?.contains('report') == true ? Icons.bar_chart : path?.contains('plan') == true ? Icons.workspace_premium_outlined : path?.contains('help') == true ? Icons.help_outline : path?.contains('notification') == true ? Icons.notifications_none_outlined : Icons.grid_view_rounded,
        onTap: path == null
            ? null
            : () async {
                await context.push(path);
                await m.load();
              });
    return RemainingReferencePage(
 title: l.remainingVendorMoreTitle, subtitle: l.remainingVendorMoreSubtitle,
        icon: Icons.grid_view_outlined,
        appBar: SbAppBar(title: Text(l.navMore)),
        body: SafeArea(
            child: RefreshIndicator(
                onRefresh: m.load,
                child: SbListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: SbInsets.screen,
                    children: [
                      DashboardFeedback(model: m),
                      DashboardBanners(model: m),
                      RemainingMenu(children: [
                        row(l.khataTitle, '/vendor/khata'),
                        row(l.khataPayments, '/vendor/payments'),
                        row(l.salesTitle, '/vendor/sales'),
                      ]),
                      RemainingMenu(children: [
                        row(l.dashSubscriptions, '/vendor/subscriptions'),
                        row(l.dashDeliveries, '/vendor/deliveries'),
                        row(l.availabilityTitle, '/vendor/availability'),
                        row(l.areaTitle, const ServiceAreaRoute().location),
                      ]),
                      RemainingMenu(children: [
                        row(l.dashReports, '/vendor/reports'),
                        row(l.dashPlans, '/vendor/plans'),
                        row(l.dashVendorSettings, '/vendor/settings'),
                        row(l.dashHelp, '/account/help'),
                        row(
                            l.routeNotifications,
                            const CommonRoute(CommonPage.notifications)
                                .location),
                        row(l.dashAccountSettings,
                            const CommonRoute(CommonPage.settings).location),
                      ]),
                    ]))));
  }
}
