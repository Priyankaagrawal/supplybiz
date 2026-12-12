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
    final hasLinkNotice = links.requests.isNotEmpty ||
        links.pending != null ||
        links.failure != null ||
        links.busy;
    final unread =
        inbox.role == 'CUSTOMER' && inbox.failure == null ? inbox.unread : 0;
    return SbScaffold(
        appBar: SbAppBar(
            height: 112,
            title: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.appName),
                  TextButton.icon(
                      style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.transparent,
                          padding: EdgeInsets.zero,
                          textStyle: Theme.of(context).textTheme.labelSmall),
                      onPressed: model.busy
                          ? null
                          : () =>
                              const CustomerLocationRoute().push<void>(context),
                      icon: const Icon(Icons.location_on_outlined, size: 18),
                      label: Text(
                          location == null
                              ? l.homeChooseLocation
                              : l.homeLocation(location.address, location.city,
                                  location.pincode),
                          maxLines: 2,
                          softWrap: true)),
                ]),
            actions: [
              Stack(children: [
                SbIconButton(
                    icon: Icons.notifications_outlined,
                    semanticLabel: unread > 0
                        ? l.homeUnread(unread)
                        : l.routeNotifications,
                    onPressed: () async {
                      await const CommonRoute(CommonPage.notifications)
                          .push<void>(context);
                      if (mounted) {
                        unawaited(
                            ref.read(notificationsProvider).load('CUSTOMER'));
                      }
                    }),
                if (unread > 0)
                  Positioned(
                      right: 8,
                      top: 8,
                      child: ExcludeSemantics(
                          child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.error,
                                  shape: BoxShape.circle))))
              ]),
              SbIconButton(
                  icon: Icons.manage_accounts_outlined,
                  semanticLabel: l.routeSettings,
                  onPressed: () => const CommonRoute(CommonPage.settings)
                      .push<void>(context)),
            ]),
        body: SafeArea(
            child: RefreshIndicator(
                onRefresh: refresh,
                child: SbListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      SbButton(
                          label: l.homeSearchTitle,
                          icon: Icons.search,
                          variant: SbButtonVariant.secondary,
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
                        LayoutBuilder(builder: (context, constraints) {
                          final largeText =
                              MediaQuery.textScalerOf(context).scale(16) >= 24;
                          final columns = largeText ? 2 : 4;
                          final width =
                              (constraints.maxWidth - 8 * (columns - 1)) /
                                  columns;
                          return Wrap(spacing: 8, runSpacing: 8, children: [
                            for (final category in data.categories)
                              SizedBox(
                                  width: width,
                                  child: SbQuickAction(
                                      icon: category.name
                                              .toLowerCase()
                                              .contains('water')
                                          ? Icons.water_drop_outlined
                                          : category.name
                                                      .toLowerCase()
                                                      .contains('milk') ||
                                                  category.name
                                                      .toLowerCase()
                                                      .contains('dairy')
                                              ? Icons.local_drink_outlined
                                              : Icons.storefront_outlined,
                                      label: category.available
                                          ? category.name
                                          : l.homeComingSoon(category.name),
                                      onPressed:
                                          category.available && !model.stale
                                              ? () => CustomerSearchRoute(
                                                      category: category.id)
                                                  .push<void>(context)
                                              : null)),
                          ]);
                        }),
                        SbButton(
                            label: l.discoveryVendors,
                            onPressed: () => const CustomerDiscoveryRoute()
                                .push<void>(context)),
                        const SizedBox(height: 20),
                        Semantics(
                            header: true,
                            child: Text(l.homeToday,
                                style: Theme.of(context).textTheme.titleLarge)),
                        Text(DateFormat.yMMMd('en').format(data.businessDate)),
                        if (data.deliveries.isEmpty)
                          SbEmpty(message: l.homeNoDeliveries),
                        for (final row in data.deliveries)
                          SbPanel(children: [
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
                      if (!hasLinkNotice)
                        ExpansionTile(
                            title: Text(l.linkTitle),
                            children: const [CustomerLinksPrompt()]),
                      SbButton(
                          label: l.homeRefresh,
                          variant: SbButtonVariant.secondary,
                          onPressed: model.busy ? null : refresh),
                    ]))));
  }
}
