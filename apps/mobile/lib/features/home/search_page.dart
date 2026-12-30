// S-C-03 / T-043: serviceable vendor/product-name search via the generated client.
import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/widgets/remaining_reference.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import '../../core/router/routes.dart';
import 'home_controller.dart';
import '../discovery/vendor_search_fields.dart';
import '../discovery/vendor_status.dart';

class CustomerSearchPage extends ConsumerStatefulWidget {
  const CustomerSearchPage({this.category, super.key});
  final String? category;
  @override
  ConsumerState<CustomerSearchPage> createState() => _CustomerSearchPageState();
}

class _CustomerSearchPageState extends ConsumerState<CustomerSearchPage> {
  final query = TextEditingController(), city = TextEditingController();
  HomeSearchController? initialized;
  String? owner;
  @override
  void dispose() {
    query.dispose();
    city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final home = ref.watch(homeProvider),
        model = ref.watch(homeSearchProvider(widget.category)),
        l = context.l10n;
    if (owner != home.owner) {
      owner = home.owner;
      query.clear();
    }
    if (initialized != model) {
      initialized = model;
      city.text = model.city;
      final initialQuery = query.text;
      Future.microtask(() => model.search(initialQuery, city: city.text));
    }
    final browse = SbButton(
        label: l.searchBrowseAll,
        variant: SbButtonVariant.tertiary,
        onPressed: () => CustomerDiscoveryRoute(category: widget.category)
            .push<void>(context));
    return RemainingReferencePage(
        icon: Icons.search,
        role: RemainingRole.customer,
        appBar: SbAppBar(title: Text(l.homeSearchTitle)),
        body: SafeArea(
            child: SbListView(
                spacing: 8,
                padding: const EdgeInsets.all(14),
                children: [
              if (model.location == null) ...[
                Text(l.homeLocationRequired),
                SbButton(
                    label: l.homeChooseLocation,
                    onPressed: () =>
                        const CustomerLocationRoute().push<void>(context)),
                browse,
              ] else ...[
                RemainingSection(children: [
                  VendorSearchFields(
                      reference: true,
                      compact: true,
                      query: query,
                      city: city,
                      busy: model.busy,
                      onSearch: () =>
                          unawaited(model.search(query.text, city: city.text))),
                ]),
                Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      SbButton(
                          label: l.homeChooseLocation,
                          variant: SbButtonVariant.tertiary,
                          onPressed: () => const CustomerLocationRoute()
                              .push<void>(context)),
                      browse,
                    ]),
                if (model.busy) const SbSkeleton(),
                if (model.term.isEmpty && model.recent.isNotEmpty) ...[
                  Semantics(header: true, child: Text(l.homeRecentSearches)),
                  Wrap(spacing: 8, runSpacing: 4, children: [
                    for (final term in model.recent)
                      SbButton(
                          label: term,
                          variant: SbButtonVariant.tertiary,
                          onPressed: model.busy
                              ? null
                              : () {
                                  query.text = term;
                                  unawaited(
                                      model.search(term, city: city.text));
                                }),
                  ]),
                ],
                if (model.failure != null) ...[
                  Semantics(
                      liveRegion: true,
                      child: Text(model.failure!.toMessage(l))),
                  SbButton(
                      label: l.authRetry,
                      onPressed: model.busy
                          ? null
                          : () => model.search(query.text, city: city.text))
                ],
                if (model.ready && model.items.isEmpty)
                  SbEmpty(message: l.homeSearchEmpty),
                if (model.ready && model.items.isNotEmpty)
                  Semantics(
                      header: true,
                      child: Text(l.searchVendorCount(model.items.length),
                          style: Theme.of(context).textTheme.titleMedium)),
                for (final row in model.items)
                  RemainingSection(children: [
                    Row(children: [
                      RemainingProductThumb(
                          vendor: true,
                          name: (home.home?.categories ?? [])
                                  .where((c) => c.id == row.categoryId)
                                  .firstOrNull
                                  ?.name ??
                              row.businessName),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 4,
                              children: [
                            Semantics(
                                header: true,
                                child: Text(row.businessName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium)),
                            VendorBadges(badges: row.badges),
                            Text(
                                l.homeDistance((row.distanceMeters / 1000)
                                    .toStringAsFixed(1)),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        color: SbColors.onSurfaceVariant)),
                            if (row.serviceable == false)
                              const VendorCoverageNotice()
                          ])),
                      RemainingIconAction(
                          icon: Icons.chevron_right,
                          label: l.discoveryOpenVendor,
                          onPressed: () =>
                              CustomerVendorRoute(row.id).push<void>(context)),
                    ])
                  ]),
                if (model.hasMore)
                  SbButton(
                      label: l.homeMoreVendors,
                      onPressed: model.busy
                          ? null
                          : () => model.search(model.term, more: true)),
                Text(l.searchCityHint,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: SbColors.onSurfaceVariant)),
              ],
            ])));
  }
}
