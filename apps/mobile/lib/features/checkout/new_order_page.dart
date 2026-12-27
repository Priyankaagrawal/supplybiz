import '../products/product_inventory.dart';
// S-C-12 / T-046: one-time Milk & Dairy / Water Can products from a chosen vendor.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/customer_reference.dart';
import '../../core/router/routes.dart';
import '../discovery/cart_controller.dart';
import '../discovery/discovery_controller.dart';
import '../discovery/discovery_widgets.dart';
import '../discovery/favorites_controller.dart';
import '../discovery/vendor_status.dart';
import '../subscriptions/customer_subscription_setup.dart';

class NewOrderPage extends ConsumerStatefulWidget {
  const NewOrderPage(
      {required this.id,
      this.initialSubscription = false,
      this.showVendorDetails = false,
      super.key});
  final bool initialSubscription, showVendorDetails;
  final String id;
  @override
  ConsumerState<NewOrderPage> createState() => _NewOrderPageState();
}

class _NewOrderPageState extends ConsumerState<NewOrderPage> {
  VendorController? initialized;
  String productFilter = 'ALL';
  late int selectedTab;
  late bool visitedSubscription;
  @override
  void initState() {
    super.initState();
    selectedTab = widget.initialSubscription ? 1 : 0;
    visitedSubscription = widget.initialSubscription;
  }

  final quantities = <String, int>{};
  @override
  Widget build(BuildContext context) {
    final m = ref.watch(vendorProvider(widget.id)),
        cart = ref.watch(cartProvider),
        l = context.l10n;
    if (initialized != m) {
      initialized = m;
      Future.microtask(m.load);
    }
    final favorites =
        widget.showVendorDetails ? ref.watch(favoritesProvider) : null;
    if (widget.showVendorDetails) {
      ref.listen(
          favoritesProvider.select((m) => m.revision), (_, __) => m.load());
    }
    final vendor = m.about;
    final products = m.products
        .where((p) =>
            productFilter == 'ALL' ||
            (productFilter == 'WATER'
                ? p.productType == 'WATER_CAN'
                : ['MILK', 'CURD', 'PANEER', 'GHEE', 'BUTTER']
                    .contains(p.productType)))
        .toList();
    return DefaultTabController(
        length: 2,
        initialIndex: selectedTab,
        child: CustomerReferenceFrame(
            appBar: SbAppBar(
                title: Text(widget.showVendorDetails
                    ? vendor?.businessName ?? l.homeVendor
                    : l.checkoutNew),
                actions: [
                  if (widget.showVendorDetails)
                    SbIconButton(
                        icon: vendor?.favorite == true
                            ? Icons.favorite
                            : Icons.favorite_border,
                        semanticLabel: vendor?.favorite == true
                            ? l.discoveryUnfavorite
                            : l.discoveryFavorite,
                        onPressed: vendor != null &&
                                favorites?.canEdit == true &&
                                !m.busy
                            ? () => favorites!.set(vendor.id, !vendor.favorite)
                            : null),
                  const CartButton(),
                ]),
            body: SafeArea(
                child: Column(children: [
              if (vendor?.serviceable == false)
                const Padding(
                    padding: EdgeInsets.all(12), child: VendorCoverageNotice()),
              TabBar(
                  onTap: (index) => setState(() {
                        selectedTab = index;
                        visitedSubscription |= index == 1;
                      }),
                  tabs: [
                    Tab(
                        key: const ValueKey('flow-order-tab'),
                        height: MediaQuery.textScalerOf(context).scale(14) > 21
                            ? 96
                            : 52,
                        child: Text(l.flowOrder, textAlign: TextAlign.center)),
                    Tab(
                        key: const ValueKey('flow-subscription-tab'),
                        height: MediaQuery.textScalerOf(context).scale(14) > 21
                            ? 96
                            : 52,
                        child: Text(l.flowSubscription,
                            textAlign: TextAlign.center)),
                  ]),
              Expanded(
                  child: IndexedStack(index: selectedTab, children: [
                SbListView(spacing: 8, padding: SbInsets.screen, children: [
                  if (widget.showVendorDetails) ...[
                    const FavoriteFeedback(),
                    if (vendor != null)
                      ExpansionTile(title: Text(l.subVendorAbout), children: [
                        VendorImage(
                            key: ValueKey(
                                '${identityHashCode(m)}:${vendor.shopPhotoMediaId}'),
                            model: m,
                            mediaId: vendor.shopPhotoMediaId),
                        Text([
                          vendor.address,
                          vendor.city,
                          vendor.state,
                          vendor.pincode
                        ]
                            .whereType<String>()
                            .where((s) => s.isNotEmpty)
                            .join(', ')),
                        Text(l.homeDistance(
                            (vendor.distanceMeters / 1000).toStringAsFixed(1))),
                        VendorBadges(badges: vendor.badges),
                        Text(l.discoveryDeliveryCharge(
                            formatInr(vendor.deliveryChargePaise))),
                        Text(l.discoveryMinimumOrder(
                            formatInr(vendor.minOrderPaise))),
                        Text(l.discoveryHoursUnavailable),
                        Text(l.discoveryHolidays),
                        if (vendor.holidays.isEmpty)
                          Text(l.discoveryNoHolidays),
                        for (final h in vendor.holidays)
                          Text(
                              '${h.date?.toIso8601String().substring(0, 10) ?? ''}: ${h.reason ?? ''}'),
                      ]),
                  ],
                  if (vendor != null)
                    Card(
                        child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox.square(
                                      dimension: 58,
                                      child: vendor.shopPhotoMediaId == null
                                          ? CustomerReferenceArt(
                                              label: vendor.businessName)
                                          : VendorImage(
                                              model: m,
                                              mediaId:
                                                  vendor.shopPhotoMediaId)),
                                  const SizedBox(width: 10),
                                  Expanded(
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          spacing: 4,
                                          children: [
                                        Text(vendor.businessName,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(
                                                    fontWeight:
                                                        FontWeight.w900)),
                                        Text(
                                            [
                                              vendor.address,
                                              vendor.city,
                                              vendor.state,
                                              vendor.pincode
                                            ]
                                                .whereType<String>()
                                                .where((s) => s.isNotEmpty)
                                                .join(', '),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall),
                                      ])),
                                ]))),
                  Wrap(spacing: 8, children: [
                    for (final entry in {
                      'ALL': l.flowAllProducts,
                      'MILK': l.checkoutMilk,
                      'WATER': l.checkoutWater
                    }.entries)
                      ChoiceChip(
                          label: Text(entry.value),
                          selected: productFilter == entry.key,
                          onSelected: (_) =>
                              setState(() => productFilter = entry.key))
                  ]),
                  if (m.busy) const SbSkeleton(),
                  if (m.failure != null) Text(m.failure!.toMessage(l)),
                  if (!m.busy && products.isEmpty)
                    SbEmpty(message: l.discoveryNoProducts),
                  if (m.failure != null)
                    SbButton(
                        label: l.authRetry,
                        variant: SbButtonVariant.secondary,
                        onPressed: m.busy ? null : m.load),
                  for (final p in products)
                    CustomerReferenceProductCard(
                        title: p.name,
                        description:
                            l.discoveryPack('${p.unitValue}', p.unitType.value),
                        price: formatInr(p.sellingPricePaise),
                        quantity: l.checkoutQuantity(quantities[p.id] ?? p.moq),
                        image: p.imageMediaId == null
                            ? null
                            : VendorImage(model: m, mediaId: p.imageMediaId),
                        controls: Wrap(children: [
                          SbIconButton(
                              icon: Icons.remove,
                              semanticLabel: l.checkoutLess,
                              onPressed: (quantities[p.id] ?? p.moq) > p.moq
                                  ? () => setState(() => quantities[p.id] =
                                      (quantities[p.id] ?? p.moq) - 1)
                                  : null),
                          SbIconButton(
                              icon: Icons.add,
                              semanticLabel: l.checkoutMore,
                              onPressed:
                                  (quantities[p.id] ?? p.moq) < p.quantityLimit
                                      ? () => setState(() => quantities[p.id] =
                                          (quantities[p.id] ?? p.moq) + 1)
                                      : null),
                        ]),
                        headerActions: Wrap(
                            alignment: WrapAlignment.end,
                            spacing: 2,
                            runSpacing: 2,
                            children: [
                              if (widget.showVendorDetails)
                                CustomerCardAction(
                                    icon: Icons.visibility_outlined,
                                    label: l.discoveryOpenProduct,
                                    onPressed: () =>
                                        CustomerProductRoute(widget.id, p.id)
                                            .push<void>(context)),
                              CustomerCardAction(
                                  primary: true,
                                  icon: Icons.add_shopping_cart,
                                  label: l.discoveryAddCart,
                                  onPressed: vendor?.serviceable != false &&
                                          cart.canEdit &&
                                          !m.busy &&
                                          p.quantityLimit >= p.moq
                                      ? () async {
                                          final fresh = await m.fresh(p.id);
                                          if (fresh == null ||
                                              !context.mounted) {
                                            return;
                                          }
                                          var changed = await cart.add(
                                              widget.id,
                                              m.about?.businessName ??
                                                  l.homeVendor,
                                              fresh,
                                              quantities[p.id] ?? p.moq);
                                          if (changed ==
                                                  CartChange.replaceVendor &&
                                              context.mounted &&
                                              await discoveryConfirm(context,
                                                  l.discoveryReplaceCart)) {
                                            changed = await cart.add(
                                                widget.id,
                                                m.about?.businessName ??
                                                    l.homeVendor,
                                                fresh,
                                                quantities[p.id] ?? p.moq,
                                                replace: true);
                                          }
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(SnackBar(
                                                    content: Text(changed ==
                                                            CartChange.saved
                                                        ? l.discoveryAdded
                                                        : l.checkoutStock)));
                                          }
                                        }
                                      : null)
                            ])),
                  SbButton(
                      label: l.checkoutTitle,
                      onPressed: cart.lines.isEmpty
                          ? null
                          : () =>
                              const CustomerCartRoute().push<void>(context)),
                ]),
                if (visitedSubscription && vendor?.serviceable != false)
                  CustomerSubscriptionSetup(
                      key: ValueKey('subscription:${widget.id}'),
                      vendorId: widget.id)
                else if (vendor?.serviceable == false)
                  const Padding(
                      padding: EdgeInsets.all(16),
                      child: VendorCoverageNotice())
                else
                  const SizedBox.shrink(),
              ])),
            ]))));
  }
}
