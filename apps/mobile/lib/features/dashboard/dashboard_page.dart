// T-031 / S-V-05/S-V-19. Existing five-branch shell retains each navigation stack.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import '../../core/router/routes.dart';
import '../../core/router/guards.dart';
import '../subscriptions/vendor_subscriptions_pages.dart'
    show subscriptionMoney, subscriptionAmount;
import '../subscriptions/vendor_subscriptions_controller.dart'
    show subscriptionParseDate;
import 'dashboard_controller.dart';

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
    return SbScaffold(
        appBar: SbAppBar(
            height: 124,
            title: v == null
                ? Text(l.navHome)
                : Row(children: [
                    Semantics(
                        image: true,
                        label: l.dashShopPhoto,
                        child: CircleAvatar(
                            radius: 30,
                            backgroundColor: SbColors.peach,
                            child: ClipOval(
                                child: m.hasPhoto
                                    ? Image.memory(m.photo!,
                                        width: 60,
                                        height: 60,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(Icons.storefront,
                                                size: 32))
                                    : const Icon(Icons.storefront,
                                        size: 32,
                                        color: SbColors.primaryStrong)))),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(v.shopName ?? l.dashShopMissing,
                              maxLines: 2,
                              softWrap: true,
                              overflow: TextOverflow.visible,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w800)),
                          Text(v.city ?? l.dashCityMissing,
                              style: const TextStyle(fontSize: 12)),
                          if (v.verified)
                            Text(l.onboardingVerified,
                                style: const TextStyle(fontSize: 12)),
                        ])),
                  ]),
            actions: [
              SbIconButton(
                  icon: Icons.notifications_outlined,
                  semanticLabel: l.routeNotifications,
                  onPressed: () => const CommonRoute(CommonPage.notifications)
                      .push<void>(context)),
              SbIconButton(
                  icon: Icons.settings_outlined,
                  semanticLabel: l.routeSettings,
                  onPressed: () => const CommonRoute(CommonPage.settings)
                      .push<void>(context)),
            ]),
        body: SafeArea(
            child: RefreshIndicator(
                onRefresh: m.load,
                child: SbListView(
                    spacing: 8,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (v == null ||
                          m.failure != null ||
                          m.stale ||
                          m.cacheUnavailable)
                        DashboardFeedback(model: m),
                      if (v != null) ...[
                        SbWelcomeBanner(
                            title: l.vendorWelcomeTitle,
                            description: l.vendorWelcomeDescription,
                            icon: Icons.storefront_outlined),
                        SbHeroMetric(
                            label: l.dashSales,
                            value: money(v.todaySalesPaise),
                            caption: l.dashSelectedDate(m.selectedDate ?? ''),
                            onTap: () => open(
                                m, '/vendor/reports?date=${m.selectedDate}')),
                        const SizedBox(height: 12),
                        DashboardBanners(model: m),
                        LayoutBuilder(builder: (ctx, c) {
                          final count = c.maxWidth >= 320 &&
                                      MediaQuery.textScalerOf(ctx).scale(14) <=
                                          20
                                  ? 2
                                  : 1,
                              width = (c.maxWidth - (count - 1) * 12) / count;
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
                          return Wrap(spacing: 12, runSpacing: 12, children: [
                            tile(l.dashOrders, '${v.todayOrders}',
                                Icons.receipt_long_outlined,
                                tap: () => orders(m, 'ALL')),
                            tile(l.dashPending, '${v.pendingOrders}',
                                Icons.pending_actions,
                                tap: () => orders(m, 'PENDING')),
                            tile(l.dashCompleted, '${v.completedOrders}',
                                Icons.check_circle_outline,
                                tap: () => orders(m, 'DELIVERED')),
                            tile(l.dashLifetime, money(v.totalEarningsPaise),
                                Icons.bar_chart,
                                tap: () => open(m, '/vendor/reports'),
                                hint: l.reportsRangeHelp),
                            tile(
                                l.dashMilk,
                                l.dashLitres(
                                    dashboardLitres(v.milkStockLitres)),
                                Icons.inventory_2_outlined,
                                tap: () => open(m, '/vendor/dashboard-milk')),
                            tile(l.dashCustomers, '${v.activeCustomers}',
                                Icons.people_outline,
                                tap: () =>
                                    open(m, '/vendor/dashboard-customers')),
                          ]);
                        }),
                        Text(l.dashActions,
                            style: Theme.of(context).textTheme.titleLarge),
                        LayoutBuilder(builder: (context, constraints) {
                          final actions = <SbQuickAction>[
                            SbQuickAction(
                                icon: Icons.add_circle_outline,
                                label: l.productsAdd,
                                onPressed: () =>
                                    open(m, '/vendor/products/new')),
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
                              actions: actions, maxColumns: 6);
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
                                            final valid = subscriptionParseDate(
                                                    date.text) !=
                                                null;
                                            setState(() => error = valid
                                                ? null
                                                : l.ordersInvalidDate);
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
                                              setState(() => date.text =
                                                  m.selectedDate ?? '');
                                            }
                                          }),
                              ]),
                            ]),
                        Text(l.dashScheduledInfo),
                        Text(l.dashGrossInfo),
                        if (m.failure == null &&
                            !m.stale &&
                            !m.cacheUnavailable)
                          DashboardFeedback(model: m),
                        Text(l.dashCurrentInfo),
                        if (v.milkStockUnmeasuredProducts > 0)
                          Text(
                              l.dashUnknownMilk(v.milkStockUnmeasuredProducts)),
                      ] else if (!m.busy)
                        Text(l.dashNoCache),
                    ]))));
  }
}

class DashboardFeedback extends StatelessWidget {
  const DashboardFeedback({required this.model, super.key});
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
          if (m.metrics != null)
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
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (m.metrics?.verified == false) ...[
            Text(l.dashVerification),
            SbButton(
                label: l.onboardingRefresh,
                onPressed: () =>
                    const OnboardingRoute(OnboardingStep.status).go(context)),
          ],
          if (m.planUnavailable) Text(l.dashPlanUnavailable),
          if (status != null && status != 'ACTIVE') ...[
            Text(switch (status) {
              'EXPIRED' => l.dashPlanExpired,
              'SCHEDULED' => l.dashPlanScheduled,
              'UNASSIGNED' => l.dashPlanUnassigned,
              _ => l.dashPlanUnavailable
            }),
            Text(l.dashPlanSupport),
            SbButton(
                label: l.plansView,
                onPressed: () => context.push('/vendor/plans')),
          ]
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
  Widget build(BuildContext context) => Semantics(
      label: '$label: $value',
      hint: hint,
      button: onTap != null,
      onTap: onTap,
      child: ExcludeSemantics(
          child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(SbRadius.card),
                  side: const BorderSide(color: SbColors.surface)),
              color: switch (icon) {
                Icons.receipt_long_outlined ||
                Icons.bar_chart =>
                  SbColors.metricTints[0],
                Icons.check_circle_outline ||
                Icons.people_outline =>
                  SbColors.metricTints[1],
                Icons.pending_actions ||
                Icons.point_of_sale =>
                  SbColors.metricTints[2],
                _ => SbColors.metricTints[3],
              },
              child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(SbRadius.card),
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 88),
                      child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 6,
                              children: [
                                Row(children: [
                                  Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                          color: SbColors.surface
                                              .withValues(alpha: .8),
                                          borderRadius:
                                              BorderRadius.circular(13)),
                                      child: Icon(icon,
                                          size: 23,
                                          color: SbColors.primaryStrong)),
                                  const Spacer(),
                                  if (onTap != null)
                                    const Icon(Icons.arrow_outward_rounded,
                                        size: 17,
                                        color: SbColors.onSurfaceVariant)
                                ]),
                                FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: AlignmentDirectional.centerStart,
                                    child: Text(value,
                                        maxLines: 1,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge)),
                                Text(label,
                                    style:
                                        Theme.of(context).textTheme.bodySmall),
                              ])))))));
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
                        : Icons.grid_view_rounded,
        onTap: path == null
            ? null
            : () async {
                await context.push(path);
                await m.load();
              });
    return SbScaffold(
        appBar: SbAppBar(title: Text(l.navMore)),
        body: SafeArea(
            child: RefreshIndicator(
                onRefresh: m.load,
                child: SbListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      DashboardFeedback(model: m),
                      DashboardBanners(model: m),
                      row(l.khataTitle, '/vendor/khata'),
                      row(l.khataPayments, '/vendor/payments'),
                      row(l.salesTitle, '/vendor/sales'),
                      row(l.dashSubscriptions, '/vendor/subscriptions'),
                      row(l.dashDeliveries, '/vendor/deliveries'),
                      row(l.availabilityTitle, '/vendor/availability'),
                      row(l.areaTitle, const ServiceAreaRoute().location),
                      row(l.dashReports, '/vendor/reports'),
                      row(l.dashPlans, '/vendor/plans'),
                      row(l.dashVendorSettings, '/vendor/settings'),
                      row(l.dashHelp, '/account/help'),
                      row(l.routeNotifications,
                          const CommonRoute(CommonPage.notifications).location),
                      row(l.dashAccountSettings,
                          const CommonRoute(CommonPage.settings).location),
                    ]))));
  }
}
