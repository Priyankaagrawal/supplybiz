// S-V-08â€“10 / T-048. Completion/payment collection belongs to T-049/T-050.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/vendor_reference.dart';
import 'vendor_order_reference.dart';
import '../../core/network/app_failure.dart';
import '../../core/router/routes.dart';
import '../../core/storage/customer_device.dart';
import '../home/home_page.dart' show homeStatus;
import 'orders_controller.dart';

String orderReason(AppLocalizations l, String reason) => switch (reason) {
      'CUSTOMER_UNAVAILABLE' => l.ordersCustomerUnavailable,
      'OUT_OF_STOCK' => l.ordersOutOfStock,
      'NOT_SERVICEABLE' => l.ordersNotServiceable,
      'CUSTOMER_REQUEST' => l.ordersCustomerRequest,
      'OTHER' => l.ordersOther,
      _ => reason,
    };
String orderFailure(AppFailure f, AppLocalizations l) => switch (f.code) {
      'INVALID_STATE_TRANSITION' ||
      'VERSION_CONFLICT' =>
        l.ordersNoLongerAvailable,
      'REJECT_REASON_REQUIRED' => l.ordersReasonHelp,
      _ => f.toMessage(l),
    };
DateTime? orderFilterDate(String value) {
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return null;
  final parsed = DateTime.tryParse(value);
  return parsed != null && DateFormat('yyyy-MM-dd').format(parsed) == value
      ? parsed
      : null;
}

class OrderFeedback extends StatelessWidget {
  const OrderFeedback(this.model, {super.key});
  final VendorOrdersController model;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (!model.busy &&
        model.failure == null &&
        model.pending == null &&
        !(model.stale && (model.ready || model.details.isNotEmpty))) {
      return const SizedBox.shrink();
    }
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (model.busy) const SbSkeleton(),
          if (model.failure != null)
            Semantics(
                liveRegion: true, child: Text(orderFailure(model.failure!, l))),
          if (model.stale && (model.ready || model.details.isNotEmpty))
            Text(l.ordersCached,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: SbColors.onSurfaceVariant,
                    fontStyle: FontStyle.italic)),
          if (model.pending != null) ...[
            Text(l.ordersPending),
            SbButton(
                label: l.ordersRetrySaved,
                onPressed: model.busy ? null : model.retry)
          ],
        ]);
  }
}

class VendorOrdersPage extends ConsumerStatefulWidget {
  const VendorOrdersPage(
      {this.initialFilter,
      this.initialDate,
      this.embedded = false,
      this.statusCounts = const {},
      super.key});
  final bool embedded;
  final Map<String, int> statusCounts;
  final String? initialFilter;
  final DateTime? initialDate;
  @override
  ConsumerState<VendorOrdersPage> createState() => _VendorOrdersPageState();
}

class _VendorOrdersPageState extends ConsumerState<VendorOrdersPage> {
  VendorOrdersController? initialized;
  @override
  Widget build(BuildContext context) {
    final m = ref.watch(vendorOrdersProvider), l = context.l10n;
    if (initialized != m) {
      initialized = m;
      Future.microtask(
          () => m.load(filter: widget.initialFilter, day: widget.initialDate));
    }
    final body = SafeArea(
        child: RefreshIndicator(
            onRefresh: m.load,
            child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                      padding: const EdgeInsets.all(12),
                      sliver: SliverMainAxisGroup(slivers: [
                        SliverToBoxAdapter(
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 12,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                              OrderFeedback(m),
                              if (m.failure != null)
                                SbButton(
                                    label: l.authRetry,
                                    variant: SbButtonVariant.secondary,
                                    onPressed: m.busy ? null : m.load),
                              SbFieldLabel(
                                  label: l.ordersSearch,
                                  showLabel: false,
                                  child: TextFormField(
                                      key: ValueKey('search:${m.search}'),
                                      initialValue: m.search,
                                      enabled: !m.busy,
                                      maxLength: 120,
                                      textInputAction: TextInputAction.search,
                                      decoration: InputDecoration(
                                          hintText: l.ordersSearch,
                                          counterText: '',
                                          prefixIcon:
                                              const Icon(Icons.search_rounded)),
                                      onFieldSubmitted: (q) =>
                                          m.load(query: q))),
                              ExpansionTile(
                                  title: Text(l.ordersFilters),
                                  children: [
                                    SbFieldLabel(
                                        label: l.ordersDate,
                                        child: TextFormField(
                                            key: ValueKey('day:${m.date}'),
                                            initialValue: m.date == null
                                                ? ''
                                                : DateFormat('yyyy-MM-dd')
                                                    .format(m.date!),
                                            enabled: !m.busy,
                                            decoration: const InputDecoration(),
                                            autovalidateMode: AutovalidateMode
                                                .onUserInteraction,
                                            validator: (v) => v == null ||
                                                    v.isEmpty ||
                                                    orderFilterDate(v) != null
                                                ? null
                                                : l.ordersInvalidDate,
                                            onFieldSubmitted: (v) {
                                              if (v.isEmpty) {
                                                m.load(clearDate: true);
                                              } else if (orderFilterDate(v) !=
                                                  null) {
                                                m.load(day: orderFilterDate(v));
                                              }
                                            })),
                                    if (m.date != null)
                                      SbButton(
                                          label: l.ordersAllDates,
                                          variant: SbButtonVariant.secondary,
                                          onPressed: m.busy
                                              ? null
                                              : () => m.load(clearDate: true)),
                                  ]),
                              LayoutBuilder(builder: (context, box) {
                                final scale =
                                    MediaQuery.textScalerOf(context).scale(14) /
                                        14;
                                final width = ((box.maxWidth - 24) / 4)
                                        .clamp(84.0, 180.0) *
                                    scale;
                                return SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(children: [
                                      for (final status in [
                                        'ALL',
                                        'NEW',
                                        'OUT_FOR_DELIVERY',
                                        'DELIVERED',
                                        'PENDING',
                                        'ACCEPTED',
                                        'PREPARING',
                                        'CANCELLED',
                                        'FAILED'
                                      ])
                                        Padding(
                                            padding:
                                                const EdgeInsets.only(right: 8),
                                            child: VendorOrderFilterTile(
                                                status: status,
                                                width: width,
                                                label: () {
                                                  final label = status == 'ALL'
                                                      ? l.customersAll
                                                      : status == 'PENDING'
                                                          ? l.dashPending
                                                          : homeStatus(
                                                              l, status);
                                                  final count = widget
                                                      .statusCounts[status];
                                                  return count == null
                                                      ? label
                                                      : l.vendorManagementCount(
                                                          label, count);
                                                }(),
                                                selected: m.status == status,
                                                onSelected: m.busy
                                                    ? null
                                                    : (_) => m.load(
                                                        filter: status))),
                                    ]));
                              }),
                              if (m.ready && m.items.isEmpty)
                                SbEmpty(
                                    message: l.ordersEmpty,
                                    icon: Icons.receipt_long_outlined),
                            ])),
                        SliverList.builder(
                            itemCount:
                                m.items.length + (m.offset < m.total ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index >= m.items.length) {
                                return SbButton(
                                    label: l.ordersMore,
                                    onPressed: m.busy
                                        ? null
                                        : () => m.load(more: true));
                              }
                              final row = m.items[index];
                              return VendorReferenceOrderCard(
                                  order: row,
                                  customerName: row.customerDisplayName ??
                                      m.details[row.id]?.customerName,
                                  customerMobile: row.customerDisplayMobile ??
                                      m.details[row.id]?.customerMobile,
                                  key: ValueKey('order:${row.id}'),
                                  statusLabel: homeStatus(l, row.status),
                                  date:
                                      '${DateFormat('yyyy-MM-dd').format(row.deliveryDate)} - ${row.timeSlot}',
                                  amount: formatInr(int.parse(row.totalPaise)),
                                  openLabel: l.ordersOpen,
                                  onOpen: () =>
                                      VendorOrderRoute(row.id).go(context));
                            }),
                        if (widget.statusCounts.isNotEmpty)
                          SliverToBoxAdapter(
                              child: Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: VendorSummaryGrid(children: [
                                    for (final metric in [
                                      (
                                        'ALL',
                                        l.vendorOrdersTotal,
                                        Icons.shopping_cart_outlined
                                      ),
                                      (
                                        'DELIVERED',
                                        homeStatus(l, 'DELIVERED'),
                                        Icons.check_circle_outline
                                      ),
                                      (
                                        'OUT_FOR_DELIVERY',
                                        homeStatus(l, 'OUT_FOR_DELIVERY'),
                                        Icons.local_shipping_outlined
                                      ),
                                      (
                                        'PENDING',
                                        l.dashPending,
                                        Icons.schedule
                                      ),
                                    ])
                                      if (widget.statusCounts[metric.$1] !=
                                          null)
                                        VendorStatistic(
                                            label: metric.$2,
                                            value:
                                                '${widget.statusCounts[metric.$1]}',
                                            icon: metric.$3),
                                  ]))),
                      ])),
                ])));
    return widget.embedded
        ? body
        : VendorReferenceFrame(
            title: l.navOrders,
            subtitle: l.vendorOrdersSubtitle,
            headerIcon: Icons.shopping_cart_outlined,
            appBarActions: [
              SbIconButton(
                  icon: Icons.local_shipping_outlined,
                  semanticLabel: l.deliveryTitle,
                  onPressed: () => context.push('/vendor/deliveries'))
            ],
            body: body);
  }
}

class VendorOrderPage extends ConsumerStatefulWidget {
  const VendorOrderPage({required this.id, super.key});
  final String id;
  @override
  ConsumerState<VendorOrderPage> createState() => _VendorOrderPageState();
}

class _VendorOrderPageState extends ConsumerState<VendorOrderPage> {
  String? initialized;
  @override
  Widget build(BuildContext context) {
    final m = ref.watch(vendorOrdersProvider), l = context.l10n;
    final key = '${identityHashCode(m)}:${widget.id}';
    if (initialized != key) {
      initialized = key;
      Future.microtask(() => m.open(widget.id));
    }
    final d = m.details[widget.id], can = m.canActOn(widget.id);
    return VendorReferenceFrame(
        title: l.ordersDetails,
        headerIcon: Icons.receipt_long_outlined,
        body: SbListView(
            spacing: 8,
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
            children: [
              OrderFeedback(m),
              if (m.failure != null)
                SbButton(
                    label: l.authRetry,
                    variant: SbButtonVariant.secondary,
                    onPressed: m.busy ? null : () => m.open(widget.id)),
              if (d == null && !m.busy && m.failure == null)
                SbEmpty(
                    message: l.ordersEmpty, icon: Icons.receipt_long_outlined),
              if (d != null) ...[
                SbPanel(children: [
                  Text(d.orderNo,
                      style: Theme.of(context).textTheme.titleMedium),
                  Semantics(
                      liveRegion: true,
                      child: SbStatusPill(
                          label: homeStatus(l, d.status), status: d.status)),
                  Text(
                      '${DateFormat('yyyy-MM-dd').format(d.deliveryDate)} - ${d.timeSlot}'),
                  SbSummaryRow(
                      title: d.customerName,
                      subtitle: [
                        d.customerMobile,
                        d.address.line1,
                        d.address.line2,
                        d.address.landmark,
                        d.address.city,
                        d.address.state,
                        d.address.pincode
                      ].where((v) => v.isNotEmpty).join(', '),
                      icon: Icons.person_outline,
                      tint: SbColors.metricTints[0])
                ]),
                const SizedBox(height: 12),
                SbButton(
                    label: l.customersCall,
                    variant: SbButtonVariant.secondary,
                    onPressed: () async {
                      final ok =
                          await const CustomerDevice().dial(d.customerMobile);
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(l.customersDialUnavailable)));
                      }
                    }),
                const SizedBox(height: 12),
                for (final i in d.items) ...[
                  SbPanel(children: [
                    SbSummaryRow(
                        title: '${i.name} (${i.unitValue} ${i.unitType})',
                        subtitle:
                            '${formatInr(int.parse(i.unitPricePaise))} \u00d7 ${i.qty}',
                        trailing: Text(formatInr(int.parse(i.lineTotalPaise)),
                            style: Theme.of(context).textTheme.titleMedium),
                        icon: Icons.inventory_2_outlined,
                        tint: SbColors.metricTints[0])
                  ]),
                  const SizedBox(height: 12),
                ],
                SbPanel(padding: SbSpacing.card, gap: 4, children: [
                  Wrap(spacing: 8, runSpacing: 4, children: [
                    Text(l.checkoutSubtotal(
                        formatInr(int.parse(d.subtotalPaise)))),
                    Text(l.checkoutDelivery(d.deliveryChargePaise == '0'
                        ? l.checkoutFree
                        : formatInr(int.parse(d.deliveryChargePaise)))),
                    Text(l
                        .ordersDiscount(formatInr(int.parse(d.discountPaise)))),
                  ]),
                  Text(l.checkoutTotal(formatInr(int.parse(d.totalPaise))),
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 12),
                SbPanel(padding: SbSpacing.card, gap: 4, children: [
                  Wrap(spacing: 12, runSpacing: 4, children: [
                    Text(d.paymentMode == 'POD_CASH'
                        ? l.checkoutCash
                        : d.paymentMode == 'POD_UPI'
                            ? l.checkoutUpi
                            : l.navKhata),
                    Text(d.paymentStatus == 'PAID'
                        ? l.ordersPaid
                        : l.ordersUnpaid),
                    Text(d.source_ == 'APP'
                        ? l.ordersApp
                        : d.source_ == 'SUBSCRIPTION'
                            ? l.discoverySubscription
                            : l.ordersVendor),
                  ]),
                  for (final reason in [
                    d.rejectReason,
                    d.cancelReason,
                    d.failReason
                  ].whereType<String>())
                    Text(orderReason(l, reason)),
                ]),
                const SizedBox(height: 12),
                SbPanel(title: l.ordersTimeline, children: [
                  if (!['CANCELLED', 'FAILED', 'REJECTED'].contains(d.status))
                    SbStepper.horizontal(
                        steps: [
                          for (final status in [
                            'NEW',
                            'ACCEPTED',
                            'PREPARING',
                            'OUT_FOR_DELIVERY',
                            'DELIVERED'
                          ])
                            homeStatus(l, status)
                        ],
                        currentStep: [
                          'NEW',
                          'ACCEPTED',
                          'PREPARING',
                          'OUT_FOR_DELIVERY',
                          'DELIVERED'
                        ].indexOf(d.status).clamp(0, 4)),
                  for (final e in d.timeline)
                    Text(
                        '${homeStatus(l, e.status)} Â· ${DateFormat('dd MMM yyyy, HH:mm').format(DateTime.parse(e.at).toUtc().add(const Duration(hours: 5, minutes: 30)))} ${l.ordersIst}${e.reason == null ? '' : '\n${orderReason(l, e.reason!)}'}'),
                ]),
                const SizedBox(height: 12),
                SbActionGroup(children: [
                  if (d.status == 'NEW') ...[
                    SbButton(
                        label: l.ordersAccept,
                        onPressed: can ? () => m.act(d.id, 'ACCEPTED') : null),
                    SbButton(
                        label: l.ordersReject,
                        variant: SbButtonVariant.destructive,
                        onPressed: can
                            ? () => showModalBottomSheet<void>(
                                context: context,
                                isScrollControlled: true,
                                builder: (_) =>
                                    RejectOrderSheet(model: m, id: d.id))
                            : null)
                  ],
                  if (d.status == 'ACCEPTED')
                    SbButton(
                        label: l.ordersPacked,
                        onPressed: can ? () => m.act(d.id, 'PREPARING') : null),
                  if (['ACCEPTED', 'PREPARING'].contains(d.status))
                    SbButton(
                        label: l.ordersStartDelivery,
                        onPressed:
                            can ? () => m.act(d.id, 'OUT_FOR_DELIVERY') : null),
                ]),
              ],
            ]));
  }
}

class RejectOrderSheet extends StatefulWidget {
  const RejectOrderSheet({required this.model, required this.id, super.key});
  final VendorOrdersController model;
  final String id;
  @override
  State<RejectOrderSheet> createState() => _RejectOrderSheetState();
}

class _RejectOrderSheetState extends State<RejectOrderSheet> {
  String? reason;
  String text = '';
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
        child: Padding(
            padding: EdgeInsets.fromLTRB(
                16, 16, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
            child: SingleChildScrollView(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                  Text(l.ordersReject,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  SbFieldLabel(
                      label: l.ordersReason,
                      child: DropdownButtonFormField<String>(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          style: SbFieldLabel.valueStyle(context),
                          iconSize: 20,
                          isExpanded: true,
                          decoration: const InputDecoration(),
                          items: [
                            'CUSTOMER_UNAVAILABLE',
                            'OUT_OF_STOCK',
                            'NOT_SERVICEABLE',
                            'CUSTOMER_REQUEST',
                            'OTHER'
                          ]
                              .map((r) => DropdownMenuItem(
                                  value: r,
                                  child: Text(orderReason(l, r),
                                      overflow: TextOverflow.ellipsis)))
                              .toList(),
                          onChanged: (v) => setState(() => reason = v))),
                  if (reason == 'OTHER')
                    SbFieldLabel(
                        label: l.ordersReasonHelp,
                        child: TextField(
                            maxLength: 200,
                            minLines: 2,
                            maxLines: 4,
                            decoration: const InputDecoration(),
                            onChanged: (v) => setState(() => text = v))),
                  SbButton(
                      label: l.ordersReject,
                      variant: SbButtonVariant.destructive,
                      onPressed: reason == null ||
                              reason == 'OTHER' && text.trim().length < 5
                          ? null
                          : () {
                              Navigator.pop(context);
                              widget.model.act(widget.id, 'REJECTED',
                                  reason: reason, text: text);
                            }),
                  SbButton(
                      label: l.productsCancel,
                      variant: SbButtonVariant.secondary,
                      onPressed: () => Navigator.pop(context)),
                ]))));
  }
}
