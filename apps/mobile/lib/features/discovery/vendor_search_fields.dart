import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';

/// Same controls in dashboard search and vendor/favourites lists.
class VendorSearchFields extends StatelessWidget {
  const VendorSearchFields(
      {required this.query,
      required this.city,
      required this.onSearch,
      required this.busy,
      this.compact = false,
      this.reference = false,
      super.key});
  final TextEditingController query, city;
  final VoidCallback onSearch;
  final bool busy;
  final bool compact;
  final bool reference;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget field(TextEditingController controller, String label, int length, IconData icon) => SbFieldLabel(
        label: label,
        showLabel: !compact || reference,
        controller: controller,
        maxLength: compact ? null : length,
        child: Semantics(
            label: compact ? label : null,
            child: TextField(
                key:
                    ValueKey(controller == city ? 'vendor-city' : 'home-query'),
                controller: controller,
                enabled: !busy,
                maxLength: length,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                    prefixIcon: compact && !reference
                        ? ExcludeSemantics(
                            child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                    start: 12, end: 8),
                                child: Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    widthFactor: 1,
                                    heightFactor: 1,
                                    child: Text(controller == city ? l.vendorSearchCity : l.searchFind,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                                color: SbColors.onSurfaceVariant)))))
                        : Icon(icon),
                    prefixIconConstraints: compact ? const BoxConstraints(minWidth: 56, minHeight: 48) : null,
                    counterText: compact ? '' : SbFieldLabel.counterText(controller),
                    hintText: controller == city ? l.vendorSearchAllCities : null),
                onSubmitted: (_) => onSearch())));
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          LayoutBuilder(builder: (context, box) {
            final fields = [
              field(query, l.vendorSearchQuery, 120, Icons.search),
              field(city, l.vendorSearchCity, 100, Icons.location_city_outlined)
            ];
            return box.maxWidth >= 560 &&
                    MediaQuery.textScalerOf(context).scale(14) <= 21
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                        for (final item in fields) Expanded(child: item)
                      ])
                : Column(spacing: 6, children: fields);
          }),
          if (!compact)
            Text(l.vendorSearchAreaHelp,
                style: Theme.of(context).textTheme.bodySmall),
          SbButton(
              label: l.homeSearchAction,
              size: compact ? SbButtonSize.large : SbButtonSize.medium,
              icon: compact && !reference ? null : Icons.search,
              onPressed: busy ? null : onSearch),
        ]);
  }
}
