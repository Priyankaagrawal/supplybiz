import '../products/product_inventory.dart';
// S-V-11 / T-080: pending offline records are distinct from server receipts.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:uuid/uuid.dart';
import '../../core/l10n/l10n.dart';
import '../../core/router/role_menu_drawer.dart';
import '../../core/router/guards.dart';
import '../../core/widgets/vendor_finance_reference.dart';
import '../products/products_page.dart' show productTypeLabel;
import '../subscriptions/vendor_subscriptions_pages.dart'
    show subscriptionMoney;
import '../subscriptions/vendor_subscriptions_controller.dart'
    show subscriptionDate;
import 'sales_controller.dart';

class _SaleLine {
  _SaleLine(this.product)
      : rate = saleDecimal(BigInt.from(product.sellingPricePaise));
  final ProductResponse product;
  String quantity = '1', rate;
  int revision = 0;
  int? get qty {
    if (quantity.length > 10 || !RegExp(r'^[1-9]\d*$').hasMatch(quantity)) {
      return null;
    }
    final n = int.tryParse(quantity);
    return n != null && n <= 2147483647 ? n : null;
  }

  BigInt? get amount =>
      qty != null && qty! <= 2147483647 && saleRupees(rate) != null
          ? saleRupees(rate)! * BigInt.from(qty!)
          : null;
}

class SalesPage extends ConsumerStatefulWidget {
  const SalesPage({super.key});
  @override
  ConsumerState<SalesPage> createState() => _SalesState();
}

class _SalesState extends ConsumerState<SalesPage> with WidgetsBindingObserver {
  SalesController? initialized;
  String draftKey = const Uuid().v4(),
      query = '',
      customerQuery = '',
      type = 'ALL',
      method = 'CASH',
      paid = '0.00';
  String? customerId;
  bool customerMode = false, paidFull = true;
  final lines = <String, _SaleLine>{};
  int shown = 20;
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
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) ref.read(salesProvider).flush();
  }

  BigInt? get total {
    var n = BigInt.zero;
    for (final line in lines.values) {
      if (line.amount == null) return null;
      n += line.amount!;
      if (n > saleMax) return null;
    }
    return n;
  }

  @override
  Widget build(BuildContext context) {
    final m = ref.watch(salesProvider), l = context.l10n;
    if (initialized != m) {
      initialized = m;
      lines.clear();
      draftKey = const Uuid().v4();
      customerId = null;
      Future.microtask(m.load);
    }
    final amount = total,
        paidAmount = paidFull ? amount : saleRupees(paid),
        frozen = m.saved(draftKey),
        receipt = m.receipt(draftKey);
    final valid = lines.isNotEmpty &&
        amount != null &&
        paidAmount != null &&
        paidAmount <= amount &&
        (!customerMode ? paidAmount == amount : customerId != null) &&
        lines.values
            .every((v) => v.qty != null && v.qty! <= m.available(v.product.id));
    final catalog = m.products
        .where((p) =>
            p.isActive &&
            (type == 'ALL' || p.productType == type) &&
            p.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
    final error = switch (m.failure?.code) {
      'WALKIN_MUST_BE_PAID' => l.salesWalkinPaid,
      'INSUFFICIENT_STOCK' => l.productsInsufficient,
      'PLAN_FEATURE_LOCKED' => l.salesLocked,
      'CUSTOMER_NOT_FOUND' => l.salesCustomerMissing,
      _ => m.failure?.toMessage(l)
    };
    return VendorFinanceFrame(
        drawer: const RoleMenuDrawer(role: AppRole.vendor),
        body: SafeArea(
            child: SbListView(
                spacing: 8,
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
                children: [
              VendorFinanceHeading(
                  title: l.salesTitle,
                  subtitle: l.vendorSaleSubtitle,
                  icon: Icons.shopping_cart_outlined),
              if (m.busy) const SbSkeleton(lines: 2),
              if (error != null)
                Semantics(liveRegion: true, child: Text(error)),
              if (m.stale) Text(l.salesCached),
              if (receipt != null) ...[
                Text(l.salesConfirmed(receipt.saleNo)),
                SbButton(
                    label: l.salesReceipt, onPressed: () => _receipt(receipt))
              ] else if (frozen)
                Text(l.salesPending),
              if (frozen)
                SbButton(
                    label: l.salesNew,
                    onPressed: m.busy
                        ? null
                        : () => setState(() {
                              draftKey = const Uuid().v4();
                              lines.clear();
                              customerId = null;
                              paidFull = true;
                              paid = '0.00';
                            })),
              if (!frozen) ...[
                VendorFinanceCard(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                      SegmentedButton<bool>(
                          segments: [
                            ButtonSegment(
                                value: false, label: Text(l.salesWalkin)),
                            ButtonSegment(
                                value: true,
                                icon:
                                    const Icon(Icons.person_outline, size: 20),
                                label: Text(l.salesCustomer))
                          ],
                          selected: {
                            customerMode
                          },
                          onSelectionChanged: m.busy
                              ? null
                              : (v) => setState(() {
                                    customerMode = v.single;
                                    customerId = null;
                                  })),
                      if (customerMode) ...[
                        SbFieldLabel(
                            label: l.customersSearch,
                            showLabel: false,
                            child: TextField(
                                decoration: InputDecoration(
                                  hintText: l.customersSearch,
                                ),
                                onChanged: (v) =>
                                    setState(() => customerQuery = v))),
                        SbFieldLabel(
                            label: l.subCustomer,
                            child: DropdownButtonFormField<String>(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                style: SbFieldLabel.valueStyle(context),
                                iconSize: 20,
                                key: ValueKey(
                                    '$draftKey:$customerId:$customerQuery'),
                                initialValue: customerId,
                                isExpanded: true,
                                decoration: const InputDecoration(),
                                items: [
                                  for (final c in m.customers.where((c) =>
                                      c.status.value == 'ACTIVE' &&
                                      (c.id == customerId ||
                                          '${c.name} ${c.mobile}'
                                              .toLowerCase()
                                              .contains(customerQuery
                                                  .toLowerCase()))))
                                    DropdownMenuItem(
                                        value: c.id,
                                        child: Text('${c.name} Â· ${c.mobile}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis))
                                ],
                                onChanged: m.busy
                                    ? null
                                    : (v) => setState(() => customerId = v))),
                      ],
                    ])),
                SbFieldLabel(
                    label: l.salesSearch,
                    showLabel: false,
                    child: TextField(
                        decoration: InputDecoration(
                          hintText: l.salesSearch,
                          prefixIcon:
                              const Icon(Icons.search, color: financeOrange),
                          suffixIcon: IconButton(
                              tooltip: m.failure != null || m.stale
                                  ? l.authRetry
                                  : l.notificationsRefresh,
                              icon: const Icon(Icons.refresh),
                              onPressed: m.busy ? null : m.load),
                        ),
                        onChanged: (v) => setState(() {
                              query = v;
                              shown = 20;
                            }))),
                VendorFinanceFilters(
                    key: const ValueKey('sales-product-type-filter'),
                    label: l.filterProductType,
                    value: type,
                    options: [
                      for (final t in {
                        'ALL',
                        type,
                        ...m.products.map((p) => p.productType)
                      })
                        SbFilterOption(t, productTypeLabel(l, t))
                    ],
                    onChanged: (value) => setState(() {
                          type = value;
                          shown = 20;
                        })),
                if (catalog.isEmpty) SbEmpty(message: l.discoveryNoProducts),
                if (catalog.isNotEmpty || lines.isNotEmpty)
                  VendorFinanceCard(
                      child: Column(children: [
                    for (final p in catalog.take(shown)) _saleRow(p, m),
                    for (final line in lines.values.where((line) => !catalog
                        .take(shown)
                        .any((p) => p.id == line.product.id)))
                      _saleRow(line.product, m),
                  ])),
                if (catalog.length > shown)
                  SbButton(
                      label: l.customerSubMore,
                      onPressed: () => setState(() => shown += 20)),
                VendorFinanceCard(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                      Row(children: [
                        const Icon(Icons.shopping_cart_outlined,
                            color: financeOrange),
                        const SizedBox(width: 6),
                        Text(l.vendorSaleSummary,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w900))
                      ]),
                      VendorFinancePair(
                          first: Text(l.salesItemCount(lines.values
                              .fold<int>(0, (n, v) => n + (v.qty ?? 0)))),
                          second: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                  color: const Color(0xFFFFEBD8),
                                  borderRadius: BorderRadius.circular(10)),
                              child: Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  spacing: 12,
                                  runSpacing: 4,
                                  children: [
                                    Text(l.salesTotal,
                                        style: const TextStyle(
                                            color: financeOrange,
                                            fontWeight: FontWeight.w900)),
                                    Text(
                                        amount == null
                                            ? l.salesInvalid
                                            : subscriptionMoney(l, amount),
                                        style: const TextStyle(
                                            color: financeOrange,
                                            fontWeight: FontWeight.w900))
                                  ]))),
                    ])),
                SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.salesFullPaid),
                    value: paidFull,
                    onChanged:
                        m.busy ? null : (v) => setState(() => paidFull = v)),
                VendorFinanceSelect(
                    label: l.subPayment,
                    value: method,
                    options: {
                      'CASH': l.vendorSaleCash,
                      'UPI': l.vendorSaleUpi,
                      'OTHER': l.productsOther
                    },
                    onChanged:
                        m.busy ? null : (v) => setState(() => method = v!)),
                if (!paidFull)
                  SbFieldLabel(
                      label: l.salesPaid,
                      child: TextFormField(
                          key: ValueKey('$draftKey:paid'),
                          initialValue: paid,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(),
                          onChanged: (v) => setState(() => paid = v))),
                SbMetadata(children: [
                  Text(
                      '${l.salesPaid}: ${paidAmount == null ? l.salesInvalid : subscriptionMoney(l, paidAmount)}'),
                  Text(
                      '${l.salesBalance}: ${amount == null || paidAmount == null || paidAmount > amount ? l.salesInvalid : subscriptionMoney(l, amount - paidAmount)}'),
                ]),
                VendorFinanceButton(
                    label: l.vendorSaleSave,
                    icon: Icons.shopping_cart_checkout,
                    onPressed: m.canCreate && valid
                        ? () => _complete(m, paidAmount)
                        : null),
                if (!customerMode) Text(l.salesWalkinPaid),
                if (!valid && lines.isNotEmpty) Text(l.salesInvalid),
                Text(l.salesExternal),
              ],
              Text(l.salesQueue, style: Theme.of(context).textTheme.titleLarge),
              Text(l.salesQueueInfo),
              SbButton(
                  label: l.salesRetry,
                  onPressed: m.busy || m.queue.isEmpty
                      ? null
                      : () => m.flush(retry: true)),
              if (m.queue.isEmpty) Text(l.salesQueueEmpty),
              for (final a in m.queue)
                Card(
                    child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 8,
                            children: [
                              Text(a.rejected
                                  ? l.salesRejected
                                  : a.retryable
                                      ? l.salesNeedsRetry
                                      : l.salesPending),
                              Text(
                                  '${l.salesPaid}: ${subscriptionMoney(l, BigInt.parse(a.body['paidPaise'] as String))}'),
                              if (a.code == 'INSUFFICIENT_STOCK')
                                Text(l.productsInsufficient),
                              if (a.code == 'PLAN_FEATURE_LOCKED')
                                Text(l.salesLocked),
                              if (m.canDiscard(a))
                                SbButton(
                                    label: l.salesDiscard,
                                    onPressed:
                                        m.busy ? null : () => _discard(m, a))
                            ]))),
              Text(l.salesReceipts,
                  style: Theme.of(context).textTheme.titleLarge),
              for (final r in m.receipts.values.toList().reversed)
                ListTile(
                    minVerticalPadding: 16,
                    title: Text(r.saleNo),
                    subtitle:
                        Text(subscriptionMoney(l, BigInt.parse(r.totalPaise))),
                    onTap: () => _receipt(r)),
            ])));
  }

  Widget _saleRow(ProductResponse p, SalesController m) {
    final l = context.l10n, line = lines[p.id];
    final information = Tooltip(
        message: p.tracksStock
            ? l.salesAvailable(m.available(p.id))
            : l.stockNotTracked,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text('${p.name} (${p.unitValue} ${p.unitType.value})',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w900)),
              Text(subscriptionMoney(l, BigInt.from(p.sellingPricePaise)),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: financeOrange, fontWeight: FontWeight.w900)),
            ]));
    final controls = Row(mainAxisSize: MainAxisSize.min, children: [
      VendorFinanceStep(
          icon: Icons.remove,
          label: l.checkoutLess,
          onPressed:
              line == null || m.busy || line.qty == null || line.qty! <= 1
                  ? null
                  : () => setState(() {
                        line.quantity = '${line.qty! - 1}';
                        line.revision++;
                      })),
      SizedBox(
          width: 48,
          child: line == null
              ? const Center(
                  child:
                      Text('0', style: TextStyle(fontWeight: FontWeight.w900)))
              : SbFieldLabel(
                  label: l.salesQty,
                  showLabel: false,
                  child: TextFormField(
                      key: ValueKey(
                          '$draftKey:${line.product.id}:${line.revision}'),
                      initialValue: line.quantity,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(vertical: 8)),
                      onChanged: (v) => setState(() => line.quantity = v)))),
      VendorFinanceStep(
          icon: Icons.add,
          label: line == null ? l.salesAdd : l.checkoutMore,
          onPressed: line == null
              ? (m.canCreate &&
                      !lines.containsKey(p.id) &&
                      lines.length < 100 &&
                      m.available(p.id) > 0
                  ? () => setState(() => lines[p.id] = _SaleLine(p))
                  : null)
              : (m.busy ||
                      line.qty == null ||
                      line.qty! >= m.available(line.product.id) ||
                      line.qty! >= 2147483647
                  ? null
                  : () => setState(() {
                        line.quantity = '${line.qty! + 1}';
                        line.revision++;
                      }))),
    ]);
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 0,
            children: [
              LayoutBuilder(
                  builder: (context, box) => box.maxWidth < 300 ||
                          MediaQuery.textScalerOf(context).scale(14) > 21
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 6,
                          children: [information, controls])
                      : Row(children: [
                          Expanded(child: information),
                          const SizedBox(width: 6),
                          controls
                        ])),
              if (line != null)
                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  Expanded(
                      child: SbFieldLabel(
                          label: l.salesRate,
                          child: TextFormField(
                              key:
                                  ValueKey('$draftKey:${line.product.id}:rate'),
                              initialValue: line.rate,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              decoration: const InputDecoration(),
                              onChanged: (v) =>
                                  setState(() => line.rate = v)))),
                  const SizedBox(width: 8),
                  Flexible(
                      child: Text(
                          line.amount == null
                              ? l.salesInvalid
                              : subscriptionMoney(l, line.amount!),
                          style: const TextStyle(fontWeight: FontWeight.w800))),
                  IconButton(
                      tooltip: l.salesRemove(line.product.name),
                      icon: const Icon(Icons.delete_outline,
                          color: financeOrange),
                      onPressed: m.busy
                          ? null
                          : () =>
                              setState(() => lines.remove(line.product.id))),
                ]),
              if (line != null)
                Text(
                    p.tracksStock
                        ? l.salesAvailable(m.available(p.id))
                        : l.stockNotTracked,
                    style: Theme.of(context).textTheme.bodySmall),
              const Divider(height: 1, color: Color(0xFFE0DEE2)),
            ]));
  }

  Future<void> _complete(SalesController m, BigInt paidAmount) async {
    final l = context.l10n,
        body = [
          for (final line in lines.values)
            {
              'productId': line.product.id,
              'qty': line.qty!,
              'ratePaise': saleRupees(line.rate).toString()
            }
        ],
        key = draftKey,
        person = customerMode ? customerId : null,
        paymentMethod = method;
    final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                title: Text(l.salesComplete),
                content: Text(
                    '${l.salesExternal}\n${l.salesTotal}: ${subscriptionMoney(l, total!)}\n${l.salesPaid}: ${subscriptionMoney(l, paidAmount)}'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: Text(l.productsCancel)),
                  TextButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: Text(l.customersConfirm))
                ]));
    if (ok == true &&
        mounted &&
        identical(m, ref.read(salesProvider)) &&
        m.canCreate) {
      await m.enqueue(key, body,
          customerId: person,
          paidPaise: paidAmount.toString(),
          method: paymentMethod);
    }
  }

  Future<void> _discard(SalesController m, SaleAction a) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                title: Text(l.salesDiscard),
                content: Text(l.salesDiscardInfo),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: Text(l.productsCancel)),
                  TextButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: Text(l.customersConfirm))
                ]));
    if (ok == true && mounted && identical(m, ref.read(salesProvider))) {
      await m.discard(a.key);
    }
  }

  Future<void> _receipt(SaleResponse r) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (c) {
        final l = c.l10n;
        return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(r.saleNo, style: Theme.of(c).textTheme.titleLarge),
                  Text(subscriptionDate(r.businessDate)),
                  for (final i in r.items) ...[
                    Text('${i.name} Â· ${i.unitValue} ${i.unitType}'),
                    Text(
                        '${i.qty} Ã— ${subscriptionMoney(l, BigInt.parse(i.ratePaise))}'),
                    Text(subscriptionMoney(l, BigInt.parse(i.amountPaise)))
                  ],
                  Text(
                      '${l.salesTotal}: ${subscriptionMoney(l, BigInt.parse(r.totalPaise))}'),
                  Text(
                      '${l.salesPaid}: ${subscriptionMoney(l, BigInt.parse(r.paidPaise))}'),
                  Text(
                      '${l.salesBalance}: ${subscriptionMoney(l, BigInt.parse(r.balancePaise))}'),
                  Text(l.salesExternal)
                ]));
      });
}
