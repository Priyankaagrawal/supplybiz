import 'package:flutter/material.dart';
import '../../core/widgets/remaining_reference.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/location_assist.dart';
import '../../core/router/routes.dart';
import '../checkout/checkout_page.dart' show checkoutError;
import '../checkout/delivery_slots.dart';
import '../products/product_inventory.dart';
import '../subscriptions/vendor_subscriptions_pages.dart'
    show subscriptionMoney;
import 'vendor_order_controller.dart';

/// S-V-14 / T-187: existing normal order flow, operated by the authenticated Vendor.
class VendorCustomerOrderPage extends ConsumerStatefulWidget {
  const VendorCustomerOrderPage(this.customerId, {super.key});
  final String customerId;
  @override
  ConsumerState<VendorCustomerOrderPage> createState() =>
      _VendorCustomerOrderPageState();
}

class _VendorCustomerOrderPageState
    extends ConsumerState<VendorCustomerOrderPage> {
  final _addressForm = GlobalKey<FormState>(),
      _itemsForm = GlobalKey<FormState>();
  final fields = {
    for (final key in [
      'label',
      'line1',
      'line2',
      'landmark',
      'city',
      'state',
      'pincode',
      'latitude',
      'longitude'
    ])
      key: TextEditingController()
  };
  final quantities = <String, TextEditingController>{};
  String? date, slot;
  String payment = 'POD_CASH';
  bool locating = false;
  bool current(VendorOrderController model) =>
      mounted &&
      identical(model, ref.read(vendorOrderProvider(widget.customerId)));
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final model = ref.read(vendorOrderProvider(widget.customerId));
      await model.load();
      if (current(model) && model.ready) {
        _hydrate(model);
      }
    });
  }

  void _hydrate(VendorOrderController model) {
    final rawAddress = model.draft['address'];
    final address = rawAddress is Map ? rawAddress : {};
    for (final entry in fields.entries) {
      entry.value.text = '${address[entry.key] ?? ''}';
    }
    if (fields['label']!.text.isEmpty) {
      fields['label']!.text = context.l10n.vendorOrderAddressLabel;
    }
    if (fields['line1']!.text.isEmpty) {
      fields['line1']!.text = model.customer?.address ?? '';
    }
    for (final value in quantities.values) {
      value.dispose();
    }
    quantities.clear();
    final savedItems = model.draft['items'];
    for (final row in (savedItems is List ? savedItems : [])) {
      if (row is Map && row['productId'] is String) {
        quantities[row['productId'] as String] =
            TextEditingController(text: '${row['qty']}');
      }
    }
    date = model.draft['date'] is String ? model.draft['date'] as String : null;
    slot = model.draft['slot'] is String ? model.draft['slot'] as String : null;
    final saved = model.draft['paymentMode'];
    payment = saved == 'POD_UPI' ||
            saved == null && model.customer?.preferredPayment.value == 'UPI'
        ? 'POD_UPI'
        : 'POD_CASH';
    setState(() {});
  }

  Map<String, dynamic> snapshot() => {
        'address': {for (final e in fields.entries) e.key: e.value.text},
        'items': [
          for (final e in quantities.entries)
            {'productId': e.key, 'qty': e.value.text}
        ],
        'date': date,
        'slot': slot,
        'paymentMode': payment
      };
  void changed(VendorOrderController model, {bool address = false}) {
    if (address) {
      date = null;
      slot = null;
    }
    model.edit(snapshot(), addressChanged: address);
  }

  Map<String, dynamic> shipping() => {
        for (final e in fields.entries)
          e.key: e.key == 'latitude' || e.key == 'longitude'
              ? double.parse(e.value.text.trim())
              : e.value.text.trim()
      };
  Map<String, dynamic> body() => {
        'vendorCustomerId': widget.customerId,
        'address': shipping(),
        'deliveryDate': date,
        'timeSlot': slot,
        'paymentMode': payment,
        'items': [
          for (final e in quantities.entries)
            {'productId': e.key, 'qty': int.parse(e.value.text)}
        ]
      };
  String? addressError(String key, String text) {
    final l = context.l10n, v = text.trim();
    if (key == 'latitude' || key == 'longitude') {
      final n = double.tryParse(v), max = key == 'latitude' ? 90 : 180;
      return n == null || !n.isFinite || n < -max || n > max
          ? l.vendorOrderCoordinatesError
          : null;
    }
    if (key == 'pincode') {
      return RegExp(r'^[1-9]\d{5}$').hasMatch(v)
          ? null
          : l.vendorOrderAddressError;
    }
    final max = key == 'label'
        ? 50
        : key == 'city' || key == 'state'
            ? 100
            : 200;
    return (v.isEmpty && key != 'landmark') || v.length > max
        ? l.vendorOrderAddressError
        : null;
  }

  bool validAddress() {
    _addressForm.currentState?.validate();
    return fields.entries
        .every((e) => addressError(e.key, e.value.text) == null);
  }

  bool valid() {
    final model = ref.read(vendorOrderProvider(widget.customerId));
    _itemsForm.currentState?.validate();
    return validAddress() &&
        quantities.isNotEmpty &&
        date != null &&
        slot != null &&
        quantities.entries.every((e) {
          final p = model.products.where((p) => p.id == e.key).firstOrNull,
              n = int.tryParse(e.value.text);
          return p != null && n != null && n >= p.moq && n <= p.quantityLimit;
        });
  }

  @override
  void dispose() {
    for (final c in [...fields.values, ...quantities.values]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = ref.watch(vendorOrderProvider(widget.customerId)),
        l = context.l10n;
    final enabled = model.canEdit && !locating,
        options = model.options,
        quote = model.quote,
        receipt = model.result;
    if (options != null) {
      if (!options.availableDates.contains(date)) {
        date = options.availableDates.firstOrNull;
      }
      if (!deliverySlotsForDate(options, date).contains(slot)) {
        slot = deliverySlotsForDate(options, date).firstOrNull;
      }
    }
    final labels = {
      'label': l.addressLabel,
      'line1': l.addressHouse,
      'line2': l.addressArea,
      'landmark': l.addressLandmark,
      'city': l.onboardingCity,
      'state': l.onboardingState,
      'pincode': l.onboardingPincode,
      'latitude': l.onboardingLatitude,
      'longitude': l.onboardingLongitude
    };
    String money(String amount) => subscriptionMoney(l, BigInt.parse(amount));
    final reviewAction = SbButton(
        label: l.checkoutQuote,
        variant: SbButtonVariant.primary,
        onPressed: enabled && options != null
            ? () async {
                if (valid()) {
                  model.edit(snapshot());
                  await model.review(body());
                }
              }
            : null);
    return RemainingReferencePage(
        bottomNavigationBar:
            receipt == null && model.pending == null && model.ready
                ? RemainingFooter(child: reviewAction)
                : null,
        title: l.remainingVendorCreateOrderTitle,
        subtitle: l.remainingVendorCreateOrderSubtitle,
        icon: Icons.shopping_cart_outlined,
        role: RemainingRole.vendor,
        appBar: SbAppBar(title: Text(l.customersAddOrder)),
        body: SafeArea(
            child: SbListView(padding: const EdgeInsets.all(14), children: [
          if (model.customer != null)
            Text(model.customer!.name,
                style: Theme.of(context).textTheme.headlineSmall),
          if (model.busy) const SbSkeleton(),
          if (model.failure != null)
            Semantics(
                liveRegion: true,
                child: Text(model.failure!.code == 'PLAN_FEATURE_LOCKED'
                    ? l.vendorOrderPlanRequired
                    : checkoutError(model.failure!, l))),
          if (model.failure != null && model.pending == null)
            SbButton(
                label: l.authRetry,
                variant: SbButtonVariant.secondary,
                onPressed: model.busy
                    ? null
                    : () async {
                        await model.load();
                        if (current(model) && model.ready) {
                          _hydrate(model);
                        }
                      }),
          if (model.customer?.status.value == 'INACTIVE')
            Text(l.checkoutInactive),
          if (model.pending != null) ...[
            Text(l.checkoutPending),
            SbButton(
                label: l.checkoutRetry,
                onPressed: model.busy ? null : model.retry),
          ],
          if (receipt != null) ...[
            Semantics(
                liveRegion: true,
                child: Text(l.checkoutPlaced(receipt.orderNo))),
            Text(money(receipt.totalPaise)),
            SbActionGroup(children: [
              SbButton(
                  variant: SbButtonVariant.tertiary,
                  label: l.vendorOrderView,
                  // Re-enter the existing Orders shell; pushing it above the
                  // creation route duplicates the shell's navigator page keys.
                  onPressed: () => VendorOrderRoute(receipt.id).go(context)),
              SbButton(
                  label: l.vendorOrderAnother,
                  variant: SbButtonVariant.secondary,
                  onPressed: model.canStartAnother
                      ? () async {
                          await model.another();
                          if (current(model)) {
                            _hydrate(model);
                          }
                        }
                      : null),
            ]),
          ] else if (model.pending == null && model.ready) ...[
            Text(l.vendorOrderAddressInfo),
            Form(
                key: _addressForm,
                child: RemainingSection(
                    title: l.remainingAddressDetails,
                    icon: Icons.place_outlined,
                    children: [
                      RemainingFields(fields: {
                        for (final e in labels.entries)
                          e.key: Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: SbFieldLabel(
                                  label: e.value,
                                  child: TextFormField(
                                      controller: fields[e.key],
                                      enabled: enabled,
                                      decoration: InputDecoration(
                                          prefixIcon:
                                              Icon(remainingFieldIcon(e.key))),
                                      keyboardType: e.key == 'latitude' ||
                                              e.key == 'longitude'
                                          ? const TextInputType
                                              .numberWithOptions(
                                              decimal: true, signed: true)
                                          : e.key == 'pincode'
                                              ? TextInputType.number
                                              : TextInputType.streetAddress,
                                      validator: (text) =>
                                          addressError(e.key, text ?? ''),
                                      onChanged: (_) =>
                                          changed(model, address: true))))
                      })
                    ])),
            RemainingSection(
                title: l.remainingLocationAssistance,
                icon: Icons.my_location,
                children: [
                  LocationAssist(
                      compact: true,
                      query: () => [
                            'line1',
                            'line2',
                            'city',
                            'state',
                            'pincode'
                          ].map((key) => fields[key]!.text).join(', '),
                      latitude: fields['latitude']!,
                      longitude: fields['longitude']!,
                      enabled: model.canEdit,
                      onBusy: (value) => setState(() => locating = value),
                      onChanged: () => changed(model, address: true)),
                  SbButton(
                      label: l.vendorOrderCheckAddress,
                      variant: SbButtonVariant.secondary,
                      onPressed: enabled
                          ? () async {
                              if (validAddress()) {
                                model.edit(snapshot(), addressChanged: true);
                                await model.checkAddress(shipping());
                              }
                            }
                          : null),
                ]),
            if (options != null) ...[
              if (options.availableDates.isEmpty ||
                  deliverySlotsForDate(options, date).isEmpty)
                Text(l.checkoutTiming),
              RemainingSection(
                  title: l.remainingDeliveryTiming,
                  icon: Icons.local_shipping_outlined,
                  children: [
                    RemainingFields(pairs: const [
                      ['date', 'slot']
                    ], fields: {
                      'date': SbFieldLabel(
                          label: l.vendorOrderDate,
                          child: DropdownButtonFormField<String>(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              style: SbFieldLabel.valueStyle(context),
                              iconSize: 20,
                              initialValue: date,
                              isExpanded: true,
                              decoration: const InputDecoration(),
                              items: options.availableDates
                                  .map((d) => DropdownMenuItem(
                                      value: d, child: Text(d)))
                                  .toList(),
                              onChanged: enabled
                                  ? (v) {
                                      date = v;
                                      if (!deliverySlotsForDate(options, date)
                                          .contains(slot)) {
                                        slot =
                                            deliverySlotsForDate(options, date)
                                                .firstOrNull;
                                      }
                                      changed(model);
                                    }
                                  : null)),
                      'slot': SbFieldLabel(
                          label: l.vendorOrderSlot,
                          child: DropdownButtonFormField<String>(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              style: SbFieldLabel.valueStyle(context),
                              iconSize: 20,
                              key: ValueKey('delivery-slot:$date:$slot'),
                              initialValue: slot,
                              isExpanded: true,
                              decoration: const InputDecoration(),
                              items: deliverySlotsForDate(options, date)
                                  .map((s) => DropdownMenuItem(
                                      value: s, child: Text(s)))
                                  .toList(),
                              onChanged: enabled
                                  ? (v) {
                                      slot = v;
                                      changed(model);
                                    }
                                  : null))
                    })
                  ]),
              if (deliverySlotCutoff(options, slot) case final cutoff?)
                Text(l.checkoutCutoff(cutoff)),
            ],
            const SizedBox(height: 16),
            SbFieldLabel(
                label: l.vendorOrderAddProduct,
                child: DropdownButtonFormField<String>(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    style: SbFieldLabel.valueStyle(context),
                    iconSize: 20,
                    key: ValueKey(quantities.keys.join(',')),
                    isExpanded: true,
                    decoration: const InputDecoration(),
                    items: model.products
                        .where((p) => !quantities.containsKey(p.id))
                        .map((p) => DropdownMenuItem(
                            value: p.id,
                            child: Text(p.name,
                                maxLines: 1, overflow: TextOverflow.ellipsis)))
                        .toList(),
                    onChanged: enabled
                        ? (id) {
                            if (id == null) return;
                            final p =
                                model.products.firstWhere((p) => p.id == id);
                            quantities[id] =
                                TextEditingController(text: '${p.moq}');
                            changed(model);
                          }
                        : null)),
            Form(
                key: _itemsForm,
                child: Column(children: [
                  for (final entry in quantities.entries)
                    Builder(builder: (context) {
                      final p = model.products
                          .where((p) => p.id == entry.key)
                          .firstOrNull;
                      return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                              spacing: 4,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(p?.name ?? l.checkoutStock),
                                if (p != null)
                                  Text(p.tracksStock
                                      ? l.productsStockValue(p.stockQty)
                                      : l.stockNotTracked),
                                Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                          child: SbFieldLabel(
                                              label: l.subQty,
                                              child: TextFormField(
                                                  controller: entry.value,
                                                  enabled: enabled,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  inputFormatters: [
                                                    FilteringTextInputFormatter
                                                        .digitsOnly
                                                  ],
                                                  decoration:
                                                      const InputDecoration(),
                                                  validator: (v) {
                                                    final n =
                                                        int.tryParse(v ?? '');
                                                    return p == null ||
                                                            n == null ||
                                                            n < p.moq ||
                                                            n > p.quantityLimit
                                                        ? l.vendorOrderQuantityError
                                                        : null;
                                                  },
                                                  onChanged: (_) =>
                                                      changed(model)))),
                                      SbIconButton(
                                          icon: Icons.delete_outline,
                                          semanticLabel:
                                              l.vendorOrderRemoveProduct(
                                                  p?.name ??
                                                      l.vendorOrderAddProduct),
                                          onPressed: enabled
                                              ? () {
                                                  quantities
                                                      .remove(entry.key)
                                                      ?.dispose();
                                                  changed(model);
                                                }
                                              : null)
                                    ]),
                              ]));
                    })
                ])),
            if (quantities.isEmpty) Text(l.vendorOrderChooseProduct),
            SbFieldLabel(
                label: l.customersPayment,
                child: DropdownButtonFormField<String>(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    style: SbFieldLabel.valueStyle(context),
                    iconSize: 20,
                    initialValue: payment,
                    isExpanded: true,
                    decoration: const InputDecoration(),
                    items: [
                      DropdownMenuItem(
                          value: 'POD_CASH', child: Text(l.checkoutCash)),
                      DropdownMenuItem(
                          value: 'POD_UPI', child: Text(l.checkoutUpi))
                    ],
                    onChanged: enabled
                        ? (v) {
                            payment = v!;
                            changed(model);
                          }
                        : null)),
            const SizedBox(height: 16),
            if (quote != null) ...[
              for (final line in quote.items)
                Text(
                    '${line.name} × ${line.qty} — ${money(line.lineTotalPaise)}'),
              Text(l.checkoutSubtotal(money(quote.subtotalPaise))),
              Text(l.checkoutDelivery(money(quote.deliveryChargePaise))),
              Text(l.checkoutTotal(money(quote.totalPaise)),
                  style: Theme.of(context).textTheme.titleLarge),
              SbButton(
                  label: l.vendorOrderConfirm,
                  onPressed: enabled
                      ? () {
                          if (valid()) model.place(body());
                        }
                      : null),
            ],
          ],
        ])));
  }
}
