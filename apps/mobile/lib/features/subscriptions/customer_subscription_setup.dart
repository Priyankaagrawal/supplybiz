// T-194 / S-C-09/10: one vendor basket, one schedule, atomic server creation.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import '../../core/router/routes.dart';
import 'customer_subscriptions_controller.dart';
import 'customer_subscriptions_pages.dart' show CustomerSubscriptionFeedback;
import 'vendor_subscriptions_controller.dart'
    show subscriptionDate, subscriptionParseDate, subscriptionEstimate;
import 'vendor_subscriptions_pages.dart'
    show subscriptionDays, subscriptionMoney;

class CustomerSubscriptionSetup extends ConsumerStatefulWidget {
  const CustomerSubscriptionSetup({required this.vendorId, super.key});
  final String vendorId;
  @override
  ConsumerState<CustomerSubscriptionSetup> createState() => _SetupState();
}

class _SetupState extends ConsumerState<CustomerSubscriptionSetup> {
  CustomerSubscriptionsController? initialized;
  final form = GlobalKey<FormState>();
  final start = TextEditingController(), end = TextEditingController();
  final selected = <String, int>{};
  Set<int> days = {1, 2, 3, 4, 5, 6, 7};
  String? slot;
  String payment = 'CASH';
  bool confirming = false;
  @override
  void dispose() {
    start.dispose();
    end.dispose();
    super.dispose();
  }

  Future<void> prepare(CustomerSubscriptionsController m) async {
    await m.load();
    if (!mounted || !identical(m, ref.read(customerSubscriptionsProvider))) {
      return;
    }
    await m.prepare(widget.vendorId);
  }

  @override
  Widget build(BuildContext context) {
    final m = ref.watch(customerSubscriptionsProvider), l = context.l10n;
    if (initialized != m) {
      initialized = m;
      selected.clear();
      start.clear();
      end.clear();
      slot = null;
      Future.microtask(() => prepare(m));
    } else if (ModalRoute.isCurrentOf(context) != false &&
        m.vendorId != widget.vendorId &&
        !m.busy) {
      // A different vendor may have used the shared account reader while this
      // route was underneath it. Restore this vendor before enabling its draft.
      Future.microtask(() => prepare(m));
    }
    final plans = m.vendorId == widget.vendorId ? m.plans : null;
    final products = {
      for (final p in plans?.items ?? <SubscriptionPlan>[])
        if (p.kind == 'CUSTOM') p.productId: p
    };
    if (start.text.isEmpty && plans != null) {
      start.text = subscriptionDate(plans.earliestStartDate);
    }
    slot ??= plans?.timeSlots.firstOrNull;
    final enabled = m.canCreate && m.vendorId == widget.vendorId && !confirming;
    final date = subscriptionParseDate(start.text),
        until = end.text.isEmpty ? null : subscriptionParseDate(end.text);
    BigInt daily = BigInt.zero;
    bool validSelection = selected.isNotEmpty && selected.length <= 50;
    for (final entry in selected.entries) {
      final p = products[entry.key];
      if (p == null || entry.value < p.qty) {
        validSelection = false;
        continue;
      }
      // CUSTOM plan daily amount is MOQ packs, not a per-pack rate.
      daily += (BigInt.parse(p.dailyAmountPaise) ~/ BigInt.from(p.qty)) *
          BigInt.from(entry.value);
    }
    final estimate = date == null
        ? null
        : subscriptionEstimate(daily, 1, days, date, until, date);
    // Keep schedule FormFields registered even when reviewing a long basket.
    return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              CustomerSubscriptionFeedback(m),
              if (m.result != null && m.result!.id == m.savedCreationId) ...[
                Text(l.subBasketSaved),
                SbButton(
                    label: l.routeSubscription,
                    onPressed: () =>
                        CustomerSubscriptionRoute(m.result!.id).go(context)),
              ],
              if (!m.busy && (m.failure != null || m.stale))
                SbButton(
                    label: l.authRetry,
                    variant: SbButtonVariant.tertiary,
                    onPressed: () => prepare(m)),
              Text(l.subBasketHelp),
              if (m.addresses.isNotEmpty)
                SbFieldLabel(
                    label: l.customerSubAddress,
                    child: DropdownButtonFormField<String>(
                        key: ValueKey(m.addressId),
                        initialValue: m.addressId,
                        isExpanded: true,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        items: [
                          for (final a in m.addresses)
                            DropdownMenuItem(
                                value: a.id,
                                child: Text('${a.label}: ${a.line1}',
                                    overflow: TextOverflow.ellipsis))
                        ],
                        onChanged: enabled
                            ? (id) => m.prepare(widget.vendorId, address: id)
                            : null)),
              SbButton(
                  label: l.addressAdd,
                  variant: SbButtonVariant.tertiary,
                  onPressed: m.busy || confirming || m.pending != null
                      ? null
                      : () async {
                          await const CustomerAddressNewRoute()
                              .push<void>(context);
                          if (mounted &&
                              identical(
                                  m, ref.read(customerSubscriptionsProvider))) {
                            await m.prepare(widget.vendorId);
                          }
                        }),
              if (plans != null) ...[
                if (plans.freeDelivery) Text(l.customerSubFree),
                if (products.isEmpty) SbEmpty(message: l.discoveryNoProducts),
                for (final p in products.values)
                  SbPanel(
                      key: ValueKey('subscription-product:${p.productId}'),
                      padding: 12,
                      gap: 4,
                      children: [
                        CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(p.productName),
                            subtitle: Text(l.subBasketUnit(subscriptionMoney(
                                l,
                                BigInt.parse(p.dailyAmountPaise) ~/
                                    BigInt.from(p.qty)))),
                            value: selected.containsKey(p.productId),
                            onChanged: enabled
                                ? (value) => setState(() {
                                      if (value == true &&
                                          selected.length < 50) {
                                        selected[p.productId] = p.qty;
                                      } else if (value != true) {
                                        selected.remove(p.productId);
                                      }
                                    })
                                : null),
                        if (selected[p.productId] case final quantity?) ...[
                          SbActionGroup(children: [
                            SbQuantityStepper(
                                value: quantity,
                                min: quantity < p.qty ? quantity : p.qty,
                                max: 2147483647,
                                onChanged: enabled
                                    ? (n) => setState(() =>
                                        selected[p.productId] =
                                            n < p.qty ? p.qty : n)
                                    : null),
                            SbButton(
                                label: l.subBasketRemove(p.productName),
                                variant: SbButtonVariant.tertiary,
                                onPressed: enabled
                                    ? () => setState(
                                        () => selected.remove(p.productId))
                                    : null),
                          ]),
                          if (quantity < p.qty)
                            Text(l.subBasketMoq(p.qty, p.productName)),
                        ],
                      ]),
                if (selected.length >= 50) Text(l.subBasketLimit),
                if (selected.isEmpty) Text(l.subBasketEmpty),
                if (selected.isNotEmpty) ...[
                  Text(l.subBasketCount(selected.length)),
                  Form(
                      key: form,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 8,
                          children: [
                            Text(l.subBasketSchedule,
                                style: Theme.of(context).textTheme.titleMedium),
                            Wrap(spacing: 4, children: [
                              for (var d = 1; d <= 7; d++)
                                ConstrainedBox(
                                    constraints: const BoxConstraints(
                                        minWidth: 48, minHeight: 48),
                                    child: FilterChip(
                                        label: Text(subscriptionDays(l)[d - 1]),
                                        selected: days.contains(d),
                                        onSelected: enabled
                                            ? (on) => setState(() {
                                                  on
                                                      ? days.add(d)
                                                      : days.remove(d);
                                                })
                                            : null))
                            ]),
                            SbFieldLabel(
                                label: l.subStart,
                                child: TextFormField(
                                    key: const ValueKey('basket-start'),
                                    controller: start,
                                    enabled: enabled,
                                    decoration: const InputDecoration(),
                                    onChanged: (_) => setState(() {}),
                                    validator: (v) {
                                      final value =
                                          subscriptionParseDate(v ?? '');
                                      return value == null ||
                                              value.isBefore(
                                                  plans.earliestStartDate)
                                          ? l.subInvalid
                                          : null;
                                    })),
                            SbFieldLabel(
                                label: l.subEnd,
                                child: TextFormField(
                                    key: const ValueKey('basket-end'),
                                    controller: end,
                                    enabled: enabled,
                                    decoration: const InputDecoration(),
                                    onChanged: (_) => setState(() {}),
                                    validator: (v) => v == null || v.isEmpty
                                        ? null
                                        : until == null ||
                                                date == null ||
                                                until.isBefore(date)
                                            ? l.subInvalid
                                            : null)),
                            SbFieldLabel(
                                label: l.subSlot,
                                child: DropdownButtonFormField<String>(
                                    key: ValueKey(
                                        'slot:$slot:${plans.timeSlots.join()}'),
                                    initialValue: plans.timeSlots.contains(slot)
                                        ? slot
                                        : null,
                                    isExpanded: true,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4),
                                    items: [
                                      for (final value in plans.timeSlots)
                                        DropdownMenuItem(
                                            value: value, child: Text(value))
                                    ],
                                    onChanged: enabled
                                        ? (value) =>
                                            setState(() => slot = value)
                                        : null,
                                    validator: (_) => slot == null ||
                                            !plans.timeSlots.contains(slot)
                                        ? l.subInvalid
                                        : null)),
                            if (!m.upiAvailable) Text(l.customerSubCashOnly),
                            if (m.settlementUnavailable)
                              Text(l.subPaymentOptionsUnavailable),
                            SbFieldLabel(
                                label: l.subPayment,
                                child: DropdownButtonFormField<String>(
                                    key: ValueKey(
                                        'payment:$payment:${m.upiAvailable}'),
                                    initialValue: payment,
                                    isExpanded: true,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4),
                                    items: [
                                      DropdownMenuItem(
                                          value: 'CASH',
                                          child: Text(l.checkoutCash)),
                                      if (m.upiAvailable || payment == 'UPI')
                                        DropdownMenuItem(
                                            value: 'UPI',
                                            child: Text(l.checkoutUpi))
                                    ],
                                    onChanged: enabled
                                        ? (value) => setState(
                                            () => payment = value ?? 'CASH')
                                        : null,
                                    validator: (_) =>
                                        payment == 'UPI' && !m.upiAvailable
                                            ? l.subInvalid
                                            : null)),
                          ])),
                  SbPanel(padding: SbSpacing.card, gap: 4, children: [
                    Text(l.subBasketSummary,
                        style: Theme.of(context).textTheme.titleMedium),
                    for (final entry in selected.entries)
                      Text(l.subBasketQuantity(
                          products[entry.key]?.productName ?? l.subProduct,
                          entry.value)),
                    Text(l.subDaily(subscriptionMoney(l, daily))),
                    if (estimate != null)
                      Text(l.subMonthly(subscriptionMoney(l, estimate.monthly),
                          subscriptionDate(date!).substring(0, 7))),
                    Text(l.subPostpaid),
                    Text(l.subCutoff),
                  ]),
                  if (days.isEmpty) Text(l.subInvalid),
                  SbButton(
                      label: l.subBasketReview,
                      loading: m.busy,
                      onPressed: enabled && validSelection && days.isNotEmpty
                          ? () => submit(m, products, daily)
                          : null),
                ],
              ],
            ]));
  }

  Future<void> submit(CustomerSubscriptionsController m,
      Map<String, SubscriptionPlan> products, BigInt daily) async {
    if (confirming ||
        !m.canCreate ||
        m.vendorId != widget.vendorId ||
        form.currentState?.validate() != true) {
      return;
    }
    final l = context.l10n;
    setState(() => confirming = true);
    final body = <String, dynamic>{
      'vendorId': widget.vendorId,
      'addressId': m.addressId,
      'items': [
        for (final entry in selected.entries)
          {'productId': entry.key, 'qty': entry.value}
      ],
      'weekdays': days.toList()..sort(),
      'startDate': start.text.trim(),
      if (end.text.trim().isNotEmpty) 'endDate': end.text.trim(),
      'timeSlot': slot,
      'paymentMethod': payment
    };
    try {
      final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
                  scrollable: true,
                  title: Text(l.subBasketReview),
                  content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final entry in selected.entries)
                          Text(l.subBasketQuantity(
                              products[entry.key]!.productName, entry.value)),
                        Text(l.subDates(
                            start.text.trim(),
                            end.text.trim().isEmpty
                                ? l.subNoEnd
                                : end.text.trim())),
                        Text(slot ?? ''),
                        Text([
                          for (final day in (days.toList()..sort()))
                            subscriptionDays(l)[day - 1]
                        ].join(', ')),
                        for (final address
                            in m.addresses.where((a) => a.id == m.addressId))
                          Text(
                              '${address.label}: ${address.line1}, ${address.line2}, ${address.city}, ${address.pincode}'),
                        Text(
                            '${l.subPayment}: ${payment == 'CASH' ? l.checkoutCash : l.checkoutUpi}'),
                        Text(l.subDaily(subscriptionMoney(l, daily))),
                        Text(l.subPostpaid)
                      ]),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: Text(l.productsCancel)),
                    FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(l.customerSubConfirm))
                  ]));
      if (ok != true ||
          !mounted ||
          !identical(m, ref.read(customerSubscriptionsProvider)) ||
          !m.canCreate ||
          m.vendorId != widget.vendorId) {
        return;
      }
      await m.submit('CREATE', body);
      final id = m.savedCreationId;
      if (mounted && id != null) {
        CustomerSubscriptionRoute(id).go(context);
      }
    } finally {
      if (mounted) setState(() => confirming = false);
    }
  }
}
