// S-V-15 / S-V-21 / T-076.
import 'package:flutter/material.dart';
import '../../core/widgets/remaining_reference.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import '../../core/router/routes.dart';
import 'vendor_subscriptions_controller.dart';

String subscriptionMoney(AppLocalizations l, BigInt amount) =>
    l.subMoney(subscriptionAmount(amount));

/// Indian grouping without converting integer paise through floating point.
String subscriptionAmount(BigInt amount) {
  final sign = amount.isNegative ? '-' : '';
  amount = amount.abs();
  var whole = (amount ~/ BigInt.from(100)).toString();
  final parts = <String>[];
  if (whole.length > 3) {
    parts.add(whole.substring(whole.length - 3));
    whole = whole.substring(0, whole.length - 3);
  }
  while (whole.length > 2 && parts.isNotEmpty) {
    parts.insert(0, whole.substring(whole.length - 2));
    whole = whole.substring(0, whole.length - 2);
  }
  parts.insert(0, whole);
  return '$sign${parts.join(',')}.${(amount % BigInt.from(100)).toString().padLeft(2, '0')}';
}

String subscriptionStatus(AppLocalizations l, String status) =>
    switch (status) {
      'ACTIVE' => l.subActive,
      'PAUSED' => l.subPaused,
      'PENDING_APPROVAL' => l.subPending,
      'CANCELLED' => l.subCancelled,
      'REJECTED' => l.subRejected,
      'COMPLETED' => l.subCompleted,
      _ => l.customersAll
    };
String subscriptionAction(AppLocalizations l, String action) =>
    switch (action) {
      'APPROVE' => l.subApprove,
      'REJECT' => l.subReject,
      'PAUSE' => l.subPause,
      'RESUME' => l.subResume,
      'SKIP' => l.subSkip,
      'CANCEL' => l.subCancel,
      _ => l.subSave
    };
List<String> subscriptionDays(AppLocalizations l) =>
    [l.subMon, l.subTue, l.subWed, l.subThu, l.subFri, l.subSat, l.subSun];

String subscriptionContents(AppLocalizations l, SubscriptionRecord row) =>
    (row.items?.length ?? 0) > 1
        ? row.items!
            .map((item) => l.subBasketQuantity(item.productName, item.qty))
            .join('\n')
        : l.subQuantityValue(row.qty, row.timeSlot);

class SubscriptionFeedback extends StatelessWidget {
  const SubscriptionFeedback(this.model, {super.key});
  final VendorSubscriptionsController model;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (model.busy) const SbSkeleton(lines: 2),
          if (model.failure != null)
            Semantics(
                liveRegion: true,
                child: Text(model.failure!.code == 'BELOW_MOQ'
                    ? l.subscriptionMoqError
                    : model.failure!.toMessage(l))),
          if (model.cached) Text(l.subOffline),
          if (model.settings != null && !model.settings!.canEditSubscriptions)
            Text(l.subPlanLocked),
          if (model.result != null)
            Semantics(
                liveRegion: true,
                child: Text(l.subEffective(
                    subscriptionDate(model.result!.effectiveFrom)))),
          if (model.pending != null) ...[
            Text(l.subSaved),
            SbButton(
                label: model.retryExpired ? l.subReviewExpired : l.subRetry,
                onPressed: model.busy
                    ? null
                    : model.retryExpired
                        ? model.discardExpired
                        : model.retry)
          ],
          if (model.failure != null)
            SbButton(
                label: l.authRetry,
                variant: SbButtonVariant.secondary,
                onPressed: model.busy ? null : model.load),
        ]);
  }
}

/// Refresh on foreground; cached snapshots never authorize a new mutation.
class VendorSubscriptionsPage extends ConsumerStatefulWidget {
  const VendorSubscriptionsPage({this.id, this.embedded = false, super.key});
  final bool embedded;
  final String? id;
  @override
  ConsumerState<VendorSubscriptionsPage> createState() =>
      _VendorSubscriptionsState();
}

class _VendorSubscriptionsState extends ConsumerState<VendorSubscriptionsPage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(vendorSubscriptionsProvider).load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = ref.watch(vendorSubscriptionsProvider),
        l = context.l10n,
        row = widget.id == null ? null : m.find(widget.id!);
    return RemainingReferencePage(
        title: row?.status == 'PENDING_APPROVAL'
            ? l.remainingVendorSubscriptionApprovalTitle
            : widget.id == null
                ? l.subTitle
                : l.remainingVendorSubscriptionDetailTitle,
        subtitle: row?.status == 'PENDING_APPROVAL'
            ? l.remainingVendorSubscriptionApprovalSubtitle
            : l.remainingVendorSubscriptionDetailSubtitle,
        icon: Icons.event_repeat_outlined,
        role: RemainingRole.vendor,
        appBar: widget.embedded
            ? null
            : SbAppBar(
                title:
                    Text(widget.id == null ? l.subTitle : l.routeSubscription),
                actions: [
                    SbIconButton(
                        icon: Icons.tune,
                        semanticLabel: l.subSettings,
                        onPressed: () =>
                            context.push('/vendor/subscription-settings'))
                  ]),
        bottomNavigationBar: widget.id == null && widget.embedded
            ? RemainingFooter(
                child: SbButton(
                    label: l.subCreate,
                    icon: Icons.add,
                    onPressed: m.canEdit ? () => _editor(context, m) : null))
            : row?.status == 'PENDING_APPROVAL'
                ? _approvalFooter(context, m, row!)
                : widget.id == null && !widget.embedded
                    ? SafeArea(
                        top: false,
                        child: Padding(
                            padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                            child: SbButton(
                                label: l.subCreate,
                                icon: Icons.add,
                                onPressed: m.canEdit
                                    ? () => _editor(context, m)
                                    : null)))
                    : null,
        body: SafeArea(
            child: RefreshIndicator(
                onRefresh: m.load,
                child: SbListView(
                    spacing: 8,
                    padding: const EdgeInsets.all(14),
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SubscriptionFeedback(m),
                      if (widget.id == null) ...[
                        if (widget.embedded) const SizedBox.shrink(),
                        SbFieldLabel(
                            label: l.customersSearch,
                            showLabel: false,
                            child: TextField(
                                decoration: InputDecoration(
                                  hintText: l.customersSearch,
                                ),
                                onChanged: (v) => m.query(v, m.filter))),
                        SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(children: [
                              for (final status in [
                                'ALL',
                                'PENDING_APPROVAL',
                                'ACTIVE',
                                'PAUSED',
                                'CANCELLED',
                                'REJECTED',
                                'COMPLETED'
                              ])
                                Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: FilterChip(
                                        label: Text(l.vendorManagementCount(
                                            subscriptionStatus(l, status),
                                            status == 'ALL'
                                                ? m.rows.length
                                                : m.rows
                                                    .where((r) =>
                                                        r.status == status)
                                                    .length)),
                                        selected: m.filter == status,
                                        labelStyle: TextStyle(
                                            color: m.filter == status
                                                ? Colors.white
                                                : const Color(0xFF393A49),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800),
                                        onSelected: (_) =>
                                            m.query(m.search, status))),
                            ])),
                        if (m.ready && m.visible.isEmpty)
                          SbEmpty(
                              message: l.subEmpty,
                              icon: Icons.event_repeat_outlined),
                        for (final s in m.visible)
                          RemainingSection(children: [
                            Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  RemainingProductThumb(name: s.productName),
                                  const SizedBox(width: 11),
                                  Expanded(
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          spacing: 4,
                                          children: [
                                        Text(m.customerName(s.vendorCustomerId),
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium),
                                        Text(s.productName,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall),
                                        Text(
                                            l.subDaily(subscriptionMoney(
                                                l,
                                                BigInt.parse(
                                                    s.dailyAmountPaise))),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall),
                                        Text(
                                            l.subMonthly(
                                                subscriptionMoney(
                                                    l,
                                                    BigInt.parse(s
                                                        .monthlyEstimatePaise)),
                                                s.estimateMonth),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall),
                                      ])),
                                  RemainingIconAction(
                                      label: l.ordersOpen,
                                      icon: Icons.chevron_right,
                                      onPressed: () =>
                                          VendorSubscriptionRoute(s.id)
                                              .go(context)),
                                ]),
                            Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  SbStatusPill(
                                      label: subscriptionStatus(l, s.status),
                                      status: s.status),
                                ]),
                          ]),
                        if (m.visible.length < m.filtered.length)
                          SbButton(label: l.customersMore, onPressed: m.more),
                      ] else if (row != null)
                        ..._detail(context, m, row)
                      else if (m.ready)
                        SbEmpty(message: l.networkNotFound),
                    ]))));
  }

  Widget _approvalFooter(BuildContext context, VendorSubscriptionsController m,
      SubscriptionRecord r) {
    final l = context.l10n;
    return RemainingFooter(
        child: RemainingActions(children: [
      for (final action in ['REJECT', 'APPROVE'])
        SbButtonAppearance(
            gradient: remainingGradient,
            radius: 12,
            textSize: 13,
            accent: action == 'REJECT' ? SbColors.error : remainingOrange,
            child: SbButton(
                label: subscriptionAction(l, action),
                size: SbButtonSize.large,
                icon: action == 'REJECT' ? Icons.close : Icons.check,
                variant: action == 'APPROVE'
                    ? SbButtonVariant.primary
                    : SbButtonVariant.secondary,
                onPressed: (['APPROVE', 'RESUME'].contains(action)
                        ? m.canEdit
                        : m.canReduce)
                    ? () => _action(context, m, r, action)
                    : null))
    ]));
  }

  Future<void> _editor(BuildContext context, VendorSubscriptionsController m,
      {SubscriptionRecord? row}) async {
    await Navigator.of(context).push<void>(MaterialPageRoute(
        builder: (_) => VendorSubscriptionEditor(model: m, row: row)));
  }

  List<Widget> _detail(BuildContext context, VendorSubscriptionsController m,
      SubscriptionRecord r) {
    final l = context.l10n, live = ['ACTIVE', 'PAUSED'].contains(r.status);
    return [
      RemainingSection(children: [
        if (r.status == 'PENDING_APPROVAL') ...[
          RemainingIdentity(
              title: m.customerName(r.vendorCustomerId),
              trailing: SbStatusPill(
                  label: subscriptionStatus(l, r.status), status: r.status)),
          const Divider(height: 1, color: remainingBorder),
        ],
        Row(children: [
          RemainingProductThumb(name: r.productName),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 5,
                  children: [
                Text(r.productName,
                    style: Theme.of(context).textTheme.titleMedium),
                if (r.status != 'PENDING_APPROVAL')
                  Text(m.customerName(r.vendorCustomerId)),
                Text(l.subQuantityValue(r.qty, r.timeSlot),
                    style: Theme.of(context).textTheme.bodySmall),
                if (r.status != 'PENDING_APPROVAL')
                  SbStatusPill(
                      label: subscriptionStatus(l, r.status), status: r.status),
                if ((r.items?.length ?? 0) > 1)
                  for (final item in r.items!)
                    Text(l.subBasketQuantity(item.productName, item.qty)),
              ])),
        ]),
        const Divider(height: 1, color: remainingBorder),
        RemainingFact(
            icon: Icons.event_available_outlined,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                      [
                        for (final day in r.weekdays)
                          subscriptionDays(l)[day.toInt() - 1]
                      ].join(', '),
                      style: Theme.of(context).textTheme.titleSmall),
                  Text(
                      l.subDates(
                          subscriptionDate(r.startDate),
                          r.endDate == null
                              ? l.subNoEnd
                              : subscriptionDate(r.endDate!)),
                      style: Theme.of(context).textTheme.bodySmall),
                ])),
      ]),
      RemainingSummary(rows: [
        (
          l.remainingPerDelivery,
          subscriptionMoney(l, BigInt.parse(r.dailyAmountPaise))
        ),
        (
          l.subEnd,
          r.endDate == null ? l.subNoEnd : subscriptionDate(r.endDate!)
        ),
        (
          r.estimateMonth,
          subscriptionMoney(l, BigInt.parse(r.monthlyEstimatePaise))
        ),
      ]),
      RemainingDetails(
          title: l.remainingChangeCutoff, children: [Text(l.subCutoff)]),
      if (live)
        RemainingSection(
            title: l.remainingSubscriptionControls,
            icon: Icons.tune,
            children: [
              RemainingActions(children: [
                if (live)
                  SbButton(
                      variant: SbButtonVariant.tertiary,
                      label: l.customersEdit,
                      onPressed:
                          m.canEdit ? () => _editor(context, m, row: r) : null),
                for (final action in [
                  if (live) ...['SKIP', 'PAUSE', 'RESUME', 'CANCEL']
                ])
                  SbButton(
                      label: subscriptionAction(l, action),
                      variant: action == 'APPROVE'
                          ? SbButtonVariant.primary
                          : action == 'REJECT'
                              ? SbButtonVariant.destructive
                              : ['SKIP', 'CANCEL'].contains(action)
                                  ? SbButtonVariant.tertiary
                                  : SbButtonVariant.secondary,
                      onPressed: (['APPROVE', 'RESUME'].contains(action)
                              ? m.canEdit
                              : m.canReduce)
                          ? () => _action(context, m, r, action)
                          : null),
              ]),
            ]),
      for (final p in r.pauses)
        Text(l.subPausedDates(subscriptionDate(p.fromDate),
            p.toDate == null ? l.subNoEnd : subscriptionDate(p.toDate!))),
      for (final day in r.skips) Text(l.subSkippedDate(day)),
    ];
  }

  Future<void> _action(BuildContext context, VendorSubscriptionsController m,
      SubscriptionRecord row, String action) async {
    final l = context.l10n,
        businessDay = m.settings!.businessDate,
        form = GlobalKey<FormState>(),
        start = TextEditingController(
            text: subscriptionDate(m.settings!.businessDate)),
        end = TextEditingController(),
        reason = TextEditingController();
    final route = DialogRoute<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
                title: Text(subscriptionAction(l, action)),
                content: SingleChildScrollView(
                    child: Form(
                        key: form,
                        child: Column(
                            spacing: 4,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(l.subCutoff),
                              if (action == 'CANCEL') Text(l.subCancelInfo),
                              if (action == 'SKIP' || action == 'PAUSE')
                                SbFieldLabel(
                                    label: l.subFrom,
                                    child: TextFormField(
                                        controller: start,
                                        decoration: const InputDecoration(),
                                        validator: (v) {
                                          final d =
                                              subscriptionParseDate(v ?? '');
                                          return d == null ||
                                                  d.isBefore(businessDay)
                                              ? l.subInvalid
                                              : null;
                                        })),
                              if (action == 'PAUSE')
                                SbFieldLabel(
                                    label: l.subEnd,
                                    child: TextFormField(
                                        controller: end,
                                        decoration: const InputDecoration(),
                                        validator: (v) {
                                          if (v == null || v.isEmpty) {
                                            return null;
                                          }
                                          final d = subscriptionParseDate(v),
                                              s = subscriptionParseDate(
                                                  start.text);
                                          return d == null ||
                                                  s == null ||
                                                  d.isBefore(s)
                                              ? l.subInvalid
                                              : null;
                                        })),
                              if (action == 'REJECT')
                                SbFieldLabel(
                                    label: l.subReason,
                                    controller: reason,
                                    maxLength: 100,
                                    child: TextFormField(
                                        controller: reason,
                                        maxLength: 100,
                                        decoration: InputDecoration(
                                          counterText:
                                              SbFieldLabel.counterText(reason),
                                        ),
                                        validator: (v) =>
                                            v == null || v.trim().isEmpty
                                                ? l.subInvalid
                                                : null))
                            ]))),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(dialog, false),
                      child: Text(l.productsCancel)),
                  TextButton(
                      onPressed: () {
                        if (form.currentState!.validate()) {
                          Navigator.pop(dialog, true);
                        }
                      },
                      child: Text(l.customersConfirm))
                ]));
    final confirmed =
        await Navigator.of(context, rootNavigator: true).push(route);
    final body = <String, dynamic>{
      'version': row.version,
      if (action == 'PAUSE') 'fromDate': start.text,
      if (action == 'PAUSE' && end.text.isNotEmpty) 'toDate': end.text,
      if (action == 'SKIP') 'date': start.text,
      if (action == 'REJECT') 'reason': reason.text.trim()
    };
    // pop resolves before the dialog's reverse transition finishes. Its fields
    // still listen to these controllers until the route is fully removed.
    await route.completed;
    start.dispose();
    end.dispose();
    reason.dispose();
    if (confirmed == true &&
        mounted &&
        identical(m, ref.read(vendorSubscriptionsProvider)) &&
        m.canWrite) {
      await m.submit(action, body, id: row.id);
    }
  }
}

class VendorSubscriptionEditor extends StatefulWidget {
  const VendorSubscriptionEditor({required this.model, this.row, super.key});
  final VendorSubscriptionsController model;
  final SubscriptionRecord? row;
  @override
  State<VendorSubscriptionEditor> createState() => _SubscriptionEditorState();
}

class _SubscriptionEditorState extends State<VendorSubscriptionEditor> {
  final form = GlobalKey<FormState>();
  late final TextEditingController qty, start, end;
  String? customer, product, slot;
  String customerQuery = '';
  String payment = 'CASH';
  Set<int> days = {1, 2, 3, 4, 5, 6, 7};
  bool submitted = false, invalid = false;
  @override
  void initState() {
    super.initState();
    final r = widget.row;
    qty = TextEditingController(text: '${r?.qty ?? 1}');
    start = TextEditingController(
        text: subscriptionDate(r?.startDate ?? widget.model.tomorrow!));
    end = TextEditingController(
        text: r?.endDate == null ? '' : subscriptionDate(r!.endDate!));
    customer = r?.vendorCustomerId;
    product = r?.productId;
    slot = r?.timeSlot;
    payment = r?.paymentMethod ?? 'CASH';
    if (r != null) days = r.weekdays.map((n) => n.toInt()).toSet();
  }

  @override
  void dispose() {
    qty.dispose();
    start.dispose();
    end.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: widget.model,
      builder: (context, _) {
        final m = widget.model,
            l = context.l10n,
            editing = widget.row != null,
            sku = m.products.where((p) => p.id == product).firstOrNull;
        final s = subscriptionParseDate(start.text),
            e = end.text.isEmpty ? null : subscriptionParseDate(end.text),
            quantity = int.tryParse(qty.text);
        final estimate =
            sku != null && s != null && quantity != null && quantity > 0
                ? subscriptionEstimate(
                    BigInt.from(
                        sku.subscriptionPricePaise ?? sku.sellingPricePaise),
                    quantity,
                    days,
                    s,
                    e,
                    s)
                : null;
        final primaryAction = SbButton(
            label: editing ? l.subSave : l.subCreate,
            icon: Icons.check,
            onPressed: m.canEdit
                ? () async {
                    setState(() => submitted = true);
                    if (!form.currentState!.validate() || days.isEmpty) {
                      setState(() => invalid = true);
                      return;
                    }
                    setState(() => invalid = false);
                    final body = <String, dynamic>{
                      'qty': int.parse(qty.text),
                      'weekdays': days.toList()..sort(),
                      'timeSlot': slot,
                      if (editing) 'version': widget.row!.version,
                      if (!editing) ...{
                        'vendorCustomerId': customer,
                        'productId': product,
                        'startDate': start.text,
                        if (end.text.isNotEmpty) 'endDate': end.text,
                        'paymentMethod': payment
                      }
                    };
                    await m.submit(editing ? 'EDIT' : 'CREATE', body,
                        id: widget.row?.id);
                    if (context.mounted &&
                        m.result != null &&
                        m.pending == null) {
                      Navigator.pop(context);
                    }
                  }
                : null);
        return RemainingReferencePage(
            title: editing
                ? l.remainingEditSubscriptionTitle
                : l.remainingVendorSubscriptionEditorTitle,
            subtitle: l.remainingVendorSubscriptionEditorSubtitle,
            bottomNavigationBar: RemainingFooter(child: primaryAction),
            icon: Icons.event_repeat_outlined,
            role: RemainingRole.vendor,
            appBar:
                SbAppBar(title: Text(editing ? l.customersEdit : l.subCreate)),
            body: SafeArea(
                child: Form(
                    key: form,
                    child: SingleChildScrollView(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 4,
                            children: [
                              SubscriptionFeedback(m),
                              if (!editing)
                                RemainingSection(
                                    trailing: SbButton(
                                        variant: SbButtonVariant.tertiary,
                                        label: l.customersAdd,
                                        onPressed: m.canEdit
                                            ? () async {
                                                await const VendorCustomerNewRoute()
                                                    .push<void>(context);
                                                await m.load();
                                                if (mounted) setState(() {});
                                              }
                                            : null),
                                    title: l.subCustomer,
                                    icon: Icons.person_outline,
                                    children: [
                                      SbFieldLabel(
                                          label: l.customersSearch,
                                          showLabel: false,
                                          child: TextField(
                                              decoration: InputDecoration(
                                                  hintText: l.customersSearch),
                                              onChanged: (v) => setState(() =>
                                                  customerQuery =
                                                      v.toLowerCase()))),
                                      SbFieldLabel(
                                          label: l.subCustomer,
                                          child: DropdownButtonFormField<
                                                  String>(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 4),
                                              style: SbFieldLabel.valueStyle(
                                                  context),
                                              iconSize: 20,
                                              initialValue: customer,
                                              isExpanded: true,
                                              decoration: const InputDecoration(
                                                  prefixIcon: Icon(
                                                      Icons.person_outline)),
                                              items: [
                                                for (final c in m.customers
                                                    .where((c) =>
                                                        c.status.value ==
                                                            'ACTIVE' &&
                                                        (c.id == customer ||
                                                            '${c.name} ${c.mobile}'
                                                                .toLowerCase()
                                                                .contains(
                                                                    customerQuery))))
                                                  DropdownMenuItem(
                                                      value: c.id,
                                                      child: Text(c.name))
                                              ],
                                              onChanged: (v) =>
                                                  setState(() => customer = v),
                                              validator: (v) => v == null
                                                  ? l.subInvalid
                                                  : null))
                                    ]),
                              RemainingSection(
                                  title: l.remainingProductQuantity,
                                  icon: Icons.inventory_2_outlined,
                                  children: [
                                    if (!editing)
                                      SbFieldLabel(
                                          label: l.subProduct,
                                          child: DropdownButtonFormField<
                                                  String>(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 4),
                                              style: SbFieldLabel.valueStyle(
                                                  context),
                                              iconSize: 20,
                                              initialValue: product,
                                              isExpanded: true,
                                              decoration: const InputDecoration(
                                                  prefixIcon: Icon(Icons
                                                      .inventory_2_outlined)),
                                              items: [
                                                for (final p in m.products
                                                    .where((p) => p.isActive))
                                                  DropdownMenuItem(
                                                      value: p.id,
                                                      child: Text(
                                                          '${p.name} (${p.unitValue} ${p.unitType.value}) · ${subscriptionMoney(l, BigInt.from(p.subscriptionPricePaise ?? p.sellingPricePaise))}',
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis))
                                              ],
                                              onChanged: (v) =>
                                                  setState(() => product = v),
                                              validator: (v) => v == null
                                                  ? l.subInvalid
                                                  : null))
                                    else
                                      Text(widget.row!.productName),
                                    Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Expanded(
                                              child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                Text(l.remainingQuantity,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .titleSmall),
                                                if (sku != null)
                                                  Text(
                                                      '${sku.unitValue} ${sku.unitType.value}',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodySmall),
                                              ])),
                                          SizedBox(
                                              width: 144,
                                              child: Container(
                                                  clipBehavior: Clip.antiAlias,
                                                  decoration: BoxDecoration(
                                                      color: remainingPeach,
                                                      border: Border.all(
                                                          color: const Color(
                                                              0xFFFFD4B2)),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              22)),
                                                  child: Row(children: [
                                                    IconButton(
                                                        tooltip: l.subLess,
                                                        constraints:
                                                            const BoxConstraints(
                                                                minWidth: 48,
                                                                minHeight: 48),
                                                        onPressed: m.canEdit &&
                                                                (int.tryParse(qty
                                                                            .text) ??
                                                                        0) >
                                                                    1
                                                            ? () => setState(
                                                                () => qty.text =
                                                                    '${int.parse(qty.text) - 1}')
                                                            : null,
                                                        icon: const Icon(
                                                            Icons.remove)),
                                                    Expanded(
                                                        child: SbFieldLabel(
                                                            label: (widget.row?.items?.length ?? 0) > 1
                                                                ? '${l.subQty} - ${widget.row!.items!.firstWhere((item) => item.productId == widget.row!.productId).productName}'
                                                                : l.subQty,
                                                            showLabel: false,
                                                            child:
                                                                TextFormField(
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                    controller:
                                                                        qty,
                                                                    keyboardType:
                                                                        TextInputType
                                                                            .number,
                                                                    decoration: const InputDecoration(
                                                                        contentPadding: EdgeInsets.symmetric(
                                                                            vertical:
                                                                                13),
                                                                        border: InputBorder
                                                                            .none,
                                                                        enabledBorder: InputBorder
                                                                            .none,
                                                                        focusedBorder: InputBorder
                                                                            .none),
                                                                    style: Theme.of(
                                                                            context)
                                                                        .textTheme
                                                                        .titleSmall,
                                                                    onChanged: (_) =>
                                                                        setState(
                                                                            () {}),
                                                                    validator:
                                                                        (v) {
                                                                      final n =
                                                                          int.tryParse(v ??
                                                                              '');
                                                                      return n == null ||
                                                                              n < 1 ||
                                                                              n > 2147483647
                                                                          ? l.subInvalid
                                                                          : null;
                                                                    }))),
                                                    IconButton(
                                                        tooltip: l.subMore,
                                                        constraints:
                                                            const BoxConstraints(
                                                                minWidth: 48,
                                                                minHeight: 48),
                                                        onPressed: m.canEdit &&
                                                                (int.tryParse(qty
                                                                            .text) ??
                                                                        2147483647) <
                                                                    2147483647
                                                            ? () => setState(
                                                                () => qty.text =
                                                                    '${int.parse(qty.text) + 1}')
                                                            : null,
                                                        icon: const Icon(
                                                            Icons.add))
                                                  ]))),
                                        ]),
                                  ]),
                              RemainingSection(
                                  trailing: SbButton(
                                      label: l.subDailyDays,
                                      variant: SbButtonVariant.tertiary,
                                      onPressed: () => setState(
                                          () => days = {1, 2, 3, 4, 5, 6, 7})),
                                  title: l.remainingDeliverySchedule,
                                  icon: Icons.calendar_today_outlined,
                                  children: [
                                    Wrap(spacing: 0, runSpacing: 0, children: [
                                      for (var d = 1; d <= 7; d++)
                                        ConstrainedBox(
                                            constraints: const BoxConstraints(
                                                minHeight: 48,
                                                minWidth: 48,
                                                maxWidth: 48),
                                            child: FilterChip(
                                                selectedColor: remainingPeach,
                                                backgroundColor: Colors.white,
                                                labelStyle: const TextStyle(
                                                    fontFamily: 'Manrope',
                                                    package: 'ui_kit',
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w800,
                                                    color: remainingOrange),
                                                shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            9)),
                                                tooltip:
                                                    subscriptionDays(l)[d - 1],
                                                label: Text(
                                                    subscriptionDays(l)[d - 1]
                                                        .substring(0, 1)),
                                                selected: days.contains(d),
                                                onSelected: (v) => setState(() {
                                                      v
                                                          ? days.add(d)
                                                          : days.remove(d);
                                                    })))
                                    ]),
                                    if (!editing) ...[
                                      RemainingFields(pairs: const [
                                        ['first', 'second']
                                      ], fields: {
                                        'first': SbFieldLabel(
                                            label: l.remainingStartDate,
                                            child: TextFormField(
                                                controller: start,
                                                decoration: const InputDecoration(
                                                    prefixIcon: Icon(Icons
                                                        .calendar_today_outlined)),
                                                onChanged: (_) =>
                                                    setState(() {}),
                                                validator: (v) {
                                                  final d =
                                                      subscriptionParseDate(
                                                          v ?? '');
                                                  return d == null ||
                                                          d.isBefore(
                                                              m.tomorrow!)
                                                      ? l.subInvalid
                                                      : null;
                                                })),
                                        'second': SbFieldLabel(
                                            label: l.remainingEndDate,
                                            child: TextFormField(
                                                controller: end,
                                                decoration: const InputDecoration(
                                                    prefixIcon: Icon(Icons
                                                        .calendar_today_outlined)),
                                                onChanged: (_) =>
                                                    setState(() {}),
                                                validator: (v) {
                                                  if (v == null || v.isEmpty) {
                                                    return null;
                                                  }
                                                  final d =
                                                          subscriptionParseDate(
                                                              v),
                                                      s = subscriptionParseDate(
                                                          start.text);
                                                  return d == null ||
                                                          s == null ||
                                                          d.isBefore(s)
                                                      ? l.subInvalid
                                                      : null;
                                                }))
                                      })
                                    ],
                                    SbFieldLabel(
                                        label: l.subSlot,
                                        child: DropdownButtonFormField<String>(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 4),
                                            style: SbFieldLabel.valueStyle(
                                                context),
                                            iconSize: 20,
                                            initialValue: m.slots.contains(slot)
                                                ? slot
                                                : null,
                                            isExpanded: true,
                                            decoration: const InputDecoration(
                                                prefixIcon:
                                                    Icon(Icons.schedule)),
                                            items: [
                                              for (final value in m.slots)
                                                DropdownMenuItem(
                                                    value: value,
                                                    child: Text(value))
                                            ],
                                            onChanged: (v) =>
                                                setState(() => slot = v),
                                            validator: (v) => v == null
                                                ? l.subInvalid
                                                : null)),
                                    if (!editing)
                                      SbFieldLabel(
                                          label: l.subPayment,
                                          child: DropdownButtonFormField<
                                                  String>(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 4),
                                              style: SbFieldLabel.valueStyle(
                                                  context),
                                              iconSize: 20,
                                              initialValue: payment,
                                              isExpanded: true,
                                              decoration: const InputDecoration(
                                                  prefixIcon: Icon(
                                                      Icons.payments_outlined)),
                                              items: [
                                                for (final value in [
                                                  'CASH',
                                                  'UPI',
                                                  'BANK',
                                                  'WALLET'
                                                ])
                                                  DropdownMenuItem(
                                                      value: value,
                                                      child:
                                                          Text(switch (value) {
                                                        'UPI' => l.customersUpi,
                                                        'BANK' =>
                                                          l.customersBank,
                                                        'WALLET' =>
                                                          l.customersWallet,
                                                        _ => l.customersCash
                                                      }))
                                              ],
                                              onChanged: (v) =>
                                                  setState(() => payment = v!)))
                                  ]),
                              if (estimate != null) ...[
                                Text(l.subDaily(
                                    subscriptionMoney(l, estimate.daily))),
                                Text(l.subMonthly(
                                    subscriptionMoney(l, estimate.monthly),
                                    subscriptionDate(s!).substring(0, 7)))
                              ],
                              Text(l.subCutoff),
                              Text(l.subPostpaid),
                              if (submitted && (days.isEmpty || invalid))
                                Semantics(
                                    liveRegion: true,
                                    child: Text(l.subInvalid)),
                            ])))));
      });
}

class VendorSubscriptionSettingsPage extends ConsumerWidget {
  const VendorSubscriptionSettingsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(vendorSubscriptionsProvider),
        l = context.l10n,
        s = m.settings;
    Future<void> toggle(String field, bool value) async {
      final ok = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
                  title: Text(l.subConfirmSettings),
                  content: Text(l.subSettingsEffect),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(dialog, false),
                        child: Text(l.productsCancel)),
                    TextButton(
                        onPressed: () => Navigator.pop(dialog, true),
                        child: Text(l.customersConfirm))
                  ]));
      if (ok == true &&
          context.mounted &&
          identical(m, ref.read(vendorSubscriptionsProvider)) &&
          m.canWrite) {
        await m.submit('SETTINGS', {'version': s!.version, field: value});
      }
    }

    return RemainingReferencePage(
        title: l.remainingVendorSubscriptionSettingsTitle,
        subtitle: l.remainingVendorSubscriptionSettingsSubtitle,
        icon: Icons.tune,
        role: RemainingRole.vendor,
        appBar: SbAppBar(title: Text(l.subSettings)),
        body: SafeArea(
            child: RefreshIndicator(
                onRefresh: m.load,
                child: SbListView(
                    padding: const EdgeInsets.all(14),
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SubscriptionFeedback(m),
                      if (s != null) ...[
                        Column(children: [
                          Row(spacing: 8, children: [
                            Expanded(
                                child: RemainingCount(
                                    label: l.remainingTotal,
                                    value: s.summary.totalSubscriptions,
                                    icon: Icons.event_note_outlined)),
                            Expanded(
                                child: RemainingCount(
                                    label: l.subActive,
                                    value: s.summary.active,
                                    icon: Icons.check_circle_outline,
                                    green: true)),
                            Expanded(
                                child: RemainingCount(
                                    label: l.subPaused,
                                    value: s.summary.paused,
                                    icon: Icons.pause_circle_outline,
                                    blue: true)),
                          ]),
                          RemainingDetails(title: l.subSettings, children: [
                            Text(l.subSummary(
                                s.summary.totalSubscriptions,
                                s.summary.active,
                                s.summary.paused,
                                s.summary.pendingApproval,
                                s.summary.subscriptionCustomers))
                          ]),
                        ]),
                        RemainingSection(
                            title: l.remainingSubscriptionControls,
                            icon: Icons.tune,
                            children: [
                              RemainingSwitchTile(
                                  title: Text(l.subAutoAccept),
                                  value: s.autoAcceptSubscriptions,
                                  onChanged: m.canWrite &&
                                          (s.canAutoAccept ||
                                              s.autoAcceptSubscriptions)
                                      ? (v) =>
                                          toggle('autoAcceptSubscriptions', v)
                                      : null),
                              Text(s.effectiveAutoAcceptSubscriptions
                                  ? l.subAutoEffective
                                  : l.subAutoInactive),
                              RemainingSwitchTile(
                                  title: Text(l.subAvailable),
                                  value: s.deliveryAvailable,
                                  onChanged: m.canWrite &&
                                          (s.canEditSubscriptions ||
                                              s.deliveryAvailable)
                                      ? (v) => toggle('deliveryAvailable', v)
                                      : null),
                              RemainingSwitchTile(
                                  title: Text(l.subPauseAll),
                                  value: s.pauseAllSubscriptions,
                                  onChanged: m.canWrite &&
                                          (s.canEditSubscriptions ||
                                              !s.pauseAllSubscriptions)
                                      ? (v) =>
                                          toggle('pauseAllSubscriptions', v)
                                      : null),
                            ]),
                        SubscriptionLimitsForm(
                            key: ValueKey(s.version), model: m),
                      ]
                    ]))));
  }
}

class SubscriptionLimitsForm extends StatefulWidget {
  const SubscriptionLimitsForm({required this.model, super.key});
  final VendorSubscriptionsController model;
  @override
  State<SubscriptionLimitsForm> createState() => _LimitsState();
}

class _LimitsState extends State<SubscriptionLimitsForm> {
  final form = GlobalKey<FormState>();
  late final TextEditingController orders, milk, start, end;
  @override
  void initState() {
    super.initState();
    final s = widget.model.settings!;
    orders = TextEditingController(text: s.maxDailyOrders?.toString() ?? '');
    milk = TextEditingController(text: s.dailyMilkCapacityLitres ?? '');
    start = TextEditingController(text: s.deliveryStartTime ?? '');
    end = TextEditingController(text: s.deliveryEndTime ?? '');
  }

  @override
  void dispose() {
    orders.dispose();
    milk.dispose();
    start.dispose();
    end.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.model, l = context.l10n;
    String? time(String? v) => v != null &&
            v.isNotEmpty &&
            !RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(v)
        ? l.subInvalid
        : null;
    return Form(
        key: form,
        child: RemainingSection(
            title: l.remainingDeliveryLimits,
            icon: Icons.inventory_2_outlined,
            children: [
              RemainingDetails(
                  title: l.remainingDeliveryLimits,
                  children: [Text(l.subLimitsInfo)]),
              RemainingFields(pairs: const [
                ['first', 'second']
              ], fields: {
                'first': SbFieldLabel(
                    label: l.subOrderCap,
                    child: TextFormField(
                        controller: orders,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(),
                        validator: (v) {
                          if (v == null || v.isEmpty) return null;
                          final n = int.tryParse(v);
                          return n == null || n <= 0 || n > 2147483647
                              ? l.subInvalid
                              : null;
                        })),
                'second': SbFieldLabel(
                    label: l.subMilkCap,
                    child: TextFormField(
                        controller: milk,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(),
                        validator: (v) {
                          if (v == null || v.isEmpty) return null;
                          if (!RegExp(r'^(0|[1-9]\d{0,6})(\.\d{1,3})?$')
                              .hasMatch(v)) {
                            return l.subInvalid;
                          }
                          final parts = v.split('.'),
                              ml = BigInt.parse(parts[0]) * BigInt.from(1000) +
                                  BigInt.parse(
                                      (parts.length == 1 ? '' : parts[1])
                                          .padRight(3, '0'));
                          return ml <= BigInt.zero ||
                                  ml > BigInt.from(2147483647)
                              ? l.subInvalid
                              : null;
                        }))
              }),
              RemainingFields(pairs: const [
                ['first', 'second']
              ], fields: {
                'first': SbFieldLabel(
                    label: l.subWindowStart,
                    child: TextFormField(
                        controller: start,
                        decoration: const InputDecoration(),
                        validator: time)),
                'second': SbFieldLabel(
                    label: l.subWindowEnd,
                    child: TextFormField(
                        controller: end,
                        decoration: const InputDecoration(),
                        validator: (v) =>
                            time(v) ??
                            (start.text.isEmpty != end.text.isEmpty ||
                                    start.text.isNotEmpty &&
                                        start.text == end.text
                                ? l.subInvalid
                                : null)))
              }),
              SbButton(
                  label: l.subSave,
                  onPressed: m.canEdit
                      ? () async {
                          if (!form.currentState!.validate()) return;
                          final s = m.settings!,
                              body = <String, dynamic>{'version': s.version};
                          if (orders.text !=
                              (s.maxDailyOrders?.toString() ?? '')) {
                            if (orders.text.isEmpty) {
                              body['clearMaxDailyOrders'] = true;
                            } else {
                              body['maxDailyOrders'] = int.parse(orders.text);
                            }
                          }
                          if (milk.text != (s.dailyMilkCapacityLitres ?? '')) {
                            if (milk.text.isEmpty) {
                              body['clearDailyMilkCapacity'] = true;
                            } else {
                              body['dailyMilkCapacityLitres'] = milk.text;
                            }
                          }
                          if (start.text != (s.deliveryStartTime ?? '') ||
                              end.text != (s.deliveryEndTime ?? '')) {
                            if (start.text.isEmpty) {
                              body['clearDeliveryWindow'] = true;
                            } else {
                              body['deliveryStartTime'] = start.text;
                              body['deliveryEndTime'] = end.text;
                            }
                          }
                          if (body.length > 1) await m.submit('SETTINGS', body);
                        }
                      : null),
            ]));
  }
}
