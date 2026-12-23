import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import '../../core/router/routes.dart';
import '../subscriptions/vendor_subscriptions_controller.dart'
    show subscriptionDate;
import '../subscriptions/vendor_subscriptions_pages.dart'
    show subscriptionMoney, subscriptionStatus;
import 'customers_controller.dart';
import '../home/home_page.dart' show homeStatus;

/// S-V-14 / FR-062: authoritative owned activity; core contact/edit stays available on failure.
class CustomerActivity extends ConsumerStatefulWidget {
  const CustomerActivity(this.id, {super.key});
  final String id;
  @override
  ConsumerState<CustomerActivity> createState() => _CustomerActivityState();
}

class _CustomerActivityState extends ConsumerState<CustomerActivity> {
  void load() => Future.microtask(() {
        if (mounted) ref.read(customersProvider).loadActivity(widget.id);
      });
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void didUpdateWidget(CustomerActivity oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) load();
  }

  @override
  Widget build(BuildContext context) {
    final model = ref.watch(customersProvider),
        l = context.l10n,
        id = widget.id;
    final data = model.activityData[id], failure = model.activityFailures[id];
    final busy = model.activityLoading.contains(id);
    String money(String value) => subscriptionMoney(l, BigInt.parse(value));
    Widget pages(int section, bool more) => Wrap(spacing: 8, children: [
          if (model.activityOffset(id, section) > 0)
            SbButton(
                label: l.customersActivityPrevious,
                variant: SbButtonVariant.secondary,
                onPressed: busy
                    ? null
                    : () =>
                        model.loadActivity(id, section: section, delta: -20)),
          if (more)
            SbButton(
                label: l.customersActivityNext,
                variant: SbButtonVariant.secondary,
                onPressed: busy
                    ? null
                    : () => model.loadActivity(id, section: section, delta: 20))
        ]);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (data == null && failure == null) const SbSkeleton(),
      if (busy && data != null) const LinearProgressIndicator(),
      if (failure != null) ...[
        Semantics(liveRegion: true, child: Text(failure.toMessage(l))),
        if (data != null) Text(l.customersActivityStale),
        SbButton(
            label: l.authRetry,
            variant: SbButtonVariant.secondary,
            onPressed: busy ? null : () => model.loadActivity(id)),
      ],
      if (data != null) ...[
        Text(l.customersOrderCount(data.ordersTotal)),
        Text(l.customersPurchaseTotal(money(data.purchaseTotalPaise))),
        Text(l.customersBalanceDue(money(data.duePaise))),
        const SizedBox(height: 12),
        ExpansionTile(title: Text(l.customersOrders), children: [
          if (data.orders.isEmpty) Text(l.customersEmptyActivity),
          for (final row in data.orders)
            ListTile(
                title: Text(row.orderNo),
                subtitle: Wrap(spacing: 8, children: [
                  Text(subscriptionDate(row.deliveryDate)),
                  Text(homeStatus(l, row.status)),
                  Text(money(row.totalPaise))
                ]),
                onTap: () => VendorOrderRoute(row.id).go(context)),
          pages(0, data.ordersHasMore),
        ]),
        const SizedBox(height: 12),
        ExpansionTile(title: Text(l.customersSubscriptions), children: [
          if (data.subscriptions.isEmpty) Text(l.customersEmptyActivity),
          for (final row in data.subscriptions)
            ListTile(
                title: Text(row.productName),
                subtitle: Text(
                    '${subscriptionStatus(l, row.status)} • ${l.subQty}: ${row.qty}\n${l.subEffective(subscriptionDate(row.effectiveFrom))}'),
                onTap: () =>
                    VendorSubscriptionRoute(row.id).push<void>(context)),
          pages(2, data.subscriptionsHasMore),
        ]),
        const SizedBox(height: 12),
        ExpansionTile(title: Text(l.customersPayments), children: [
          if (data.payments.isEmpty) Text(l.customersEmptyActivity),
          for (final row in data.payments)
            ListTile(
                title: Text(money(row.amountPaise)),
                subtitle: Text(
                    '${subscriptionDate(row.receivedOn)} • ${row.method == 'CASH' ? l.customersCash : row.method == 'UPI' ? l.customersUpi : l.productsOther}')),
          pages(1, data.paymentsHasMore),
        ]),
      ],
    ]);
  }
}
