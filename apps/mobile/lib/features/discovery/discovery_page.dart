// S-C-05 / S-C-37 / T-044
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import '../../core/router/routes.dart';
import 'discovery_controller.dart';
import 'favorites_controller.dart';
import 'discovery_widgets.dart';
import 'vendor_search_fields.dart';

class DiscoveryPage extends ConsumerStatefulWidget {
  const DiscoveryPage(
      {this.category,
      this.favorites = false,
      this.subscription = false,
      super.key});
  final String? category;
  final bool favorites, subscription;
  @override
  ConsumerState<DiscoveryPage> createState() => _DiscoveryPageState();
}

class _DiscoveryPageState extends ConsumerState<DiscoveryPage> {
  DiscoveryController? initialized;
  final query = TextEditingController(), city = TextEditingController();
  @override
  void dispose() {
    query.dispose();
    city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = ref.watch(discoveryProvider(
            (category: widget.category, favorites: widget.favorites))),
        fav = ref.watch(favoritesProvider),
        l = context.l10n;
    if (initialized != m) {
      initialized = m;
      query.text = m.term;
      city.text = m.city;
      Future.microtask(m.load);
    }
    ref.listen(
        favoritesProvider.select((m) => m.revision), (_, __) => m.load());
    return SbScaffold(
        appBar: SbAppBar(
            title: Text(widget.favorites
                ? l.discoveryFavorites
                : widget.subscription
                    ? l.refChooseSubscriptionVendor
                    : l.discoveryVendors),
            actions: [
              const CartButton(),
              if (!widget.favorites)
                SbIconButton(
                    icon: Icons.favorite_outline,
                    semanticLabel: l.discoveryFavorites,
                    onPressed: () =>
                        const CustomerFavoritesRoute().push<void>(context))
            ]),
        body: SafeArea(
            child: RefreshIndicator(
                onRefresh: m.load,
                child: SbListView(
                    spacing: 8,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: SbInsets.screen,
                    children: [
                      const FavoriteFeedback(),
                      if (m.location == null)
                        SbButton(
                            label: l.homeChooseLocation,
                            onPressed: () => const CustomerLocationRoute()
                                .push<void>(context))
                      else ...[
                        VendorSearchFields(
                            query: query,
                            city: city,
                            busy: m.busy,
                            onSearch: () {
                              m.load(term: query.text, city: city.text);
                            }),
                        SbFieldLabel(
                            label: l.discoverySort,
                            child: DropdownButtonFormField<String>(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                style: SbFieldLabel.valueStyle(context),
                                iconSize: 20,
                                key: ValueKey(m),
                                initialValue: m.sort,
                                decoration: const InputDecoration(),
                                isExpanded: true,
                                items: [
                                  DropdownMenuItem(
                                      value: 'NEARBY',
                                      child: Text(l.discoveryNearby)),
                                  DropdownMenuItem(
                                      value: 'POPULAR',
                                      child: Text(l.discoveryPopular))
                                ],
                                onChanged: m.busy
                                    ? null
                                    : (value) {
                                        if (value != null) m.load(order: value);
                                      })),
                        if (m.busy) const SbSkeleton(),
                        if (m.failure != null)
                          Semantics(
                              liveRegion: true,
                              child: Text(m.failure!.toMessage(l))),
                        if (m.failure != null)
                          SbButton(
                              label: l.authRetry,
                              variant: SbButtonVariant.secondary,
                              onPressed: m.busy ? null : m.load),
                        if (m.ready && m.items.isEmpty)
                          SbEmpty(
                              message: widget.favorites
                                  ? l.discoveryNoFavorites
                                  : l.homeSearchEmpty),
                        for (final row in m.items)
                          Card(
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Padding(
                                        padding: const EdgeInsets.all(14),
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            spacing: 8,
                                            children: [
                                              Row(children: [
                                                const ExcludeSemantics(
                                                    child: CircleAvatar(
                                                        radius: 20,
                                                        backgroundColor: SbColors
                                                            .primaryContainer,
                                                        child: Icon(
                                                            Icons
                                                                .storefront_outlined,
                                                            color: SbColors
                                                                .primaryStrong))),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                    child: Semantics(
                                                        header: true,
                                                        child: Text(
                                                            row.businessName,
                                                            style: Theme.of(
                                                                    context)
                                                                .textTheme
                                                                .titleMedium))),
                                                SbIconButton(
                                                    icon: row.favorite
                                                        ? Icons.favorite
                                                        : Icons.favorite_border,
                                                    semanticLabel: row.favorite
                                                        ? l.discoveryUnfavorite
                                                        : l.discoveryFavorite,
                                                    onPressed:
                                                        fav.canEdit && !m.busy
                                                            ? () => fav.set(
                                                                row.id,
                                                                !row.favorite)
                                                            : null)
                                              ]),
                                              Text(
                                                  l.homeDistance(
                                                      (row.distanceMeters /
                                                              1000)
                                                          .toStringAsFixed(1)),
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall),
                                              Wrap(
                                                  spacing: 6,
                                                  runSpacing: 6,
                                                  children: [
                                                    for (final badge
                                                        in row.badges)
                                                      Chip(
                                                          label: Text(badge),
                                                          visualDensity:
                                                              VisualDensity
                                                                  .compact)
                                                  ]),
                                              SbActionGroup(children: [
                                                SbButton(
                                                    variant: SbButtonVariant
                                                        .tertiary,
                                                    label:
                                                        l.discoveryOpenVendor,
                                                    onPressed: () =>
                                                        CustomerVendorRoute(
                                                                row.id)
                                                            .push<void>(
                                                                context)),
                                                SbButton(
                                                    label: widget.subscription
                                                        ? l.flowSubscription
                                                        : l.flowOrder,
                                                    onPressed: () => widget
                                                            .subscription
                                                        ? context.push<void>(
                                                            '/customer/vendors/${row.id}/subscription-plans')
                                                        : CustomerNewOrderRoute(
                                                                row.id)
                                                            .push<void>(
                                                                context)),
                                              ]),
                                            ])),
                                  ])),
                        if (m.cursor != null)
                          SbButton(
                              label: l.homeMoreVendors,
                              onPressed:
                                  m.busy ? null : () => m.load(more: true)),
                      ]
                    ]))));
  }
}
