import 'package:flutter/material.dart';
import '../tokens/sb_tokens.dart';

/// Local vector glyphs only: category presentation never changes eligibility.
abstract final class SbCategoryVisual {
  static (IconData, Color) forName(String name) {
    final value = name.toLowerCase();
    if (value.contains('milk') || value.contains('dairy')) {
      return (Icons.local_drink_outlined, SbColors.primaryContainer);
    }
    if (value.contains('water')) {
      return (Icons.water_drop_outlined, SbColors.infoContainer);
    }
    if (value.contains('tiffin') || value.contains('meal')) {
      return (Icons.takeout_dining_outlined, SbColors.warningContainer);
    }
    if (value.contains('laundry')) {
      return (Icons.local_laundry_service_outlined, SbColors.neutralContainer);
    }
    if (value.contains('vegetable') ||
        value.contains('fruit') ||
        value.contains('grocery')) {
      return (Icons.shopping_basket_outlined, SbColors.successContainer);
    }
    if (value.contains('food') || value.contains('restaurant')) {
      return (Icons.restaurant_outlined, SbColors.warningContainer);
    }
    if (value.contains('home') || value.contains('clean')) {
      return (Icons.home_repair_service_outlined, SbColors.successContainer);
    }
    return (Icons.storefront_outlined, SbColors.primaryContainer);
  }
}

/// Lightweight welcome panel; localized copy and role imagery belong to callers.
class SbWelcomeBanner extends StatelessWidget {
  const SbWelcomeBanner(
      {required this.title,
      required this.description,
      required this.icon,
      super.key});
  final String title, description;
  final IconData icon;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, size) {
        final showArt = size.maxWidth >= 300 &&
            MediaQuery.textScalerOf(context).scale(16) <= 22;
        return Container(
            padding: const EdgeInsets.all(SbSpacing.card),
            decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [
                  SbColors.primaryContainer,
                  SbColors.surface,
                  SbColors.successContainer
                ]),
                border: Border.all(color: SbColors.surface),
                borderRadius: BorderRadius.circular(24)),
            child: Row(children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(description,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: SbColors.onSurfaceVariant))
                  ])),
              if (showArt) ...[
                const SizedBox(width: 12),
                ExcludeSemantics(
                    child: SizedBox(
                        width: 72,
                        height: 56,
                        child: Stack(children: [
                          Positioned(
                              top: 4,
                              right: 0,
                              child: Container(
                                  width: 60,
                                  height: 48,
                                  decoration: const BoxDecoration(
                                      color: SbColors.surface,
                                      shape: BoxShape.circle),
                                  child: Icon(icon,
                                      size: 32,
                                      color: SbColors.primaryStrong))),
                          Positioned(
                              bottom: 0,
                              left: 0,
                              child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                      color: SbColors.successContainer,
                                      border: Border.all(
                                          color: SbColors.surface, width: 3),
                                      borderRadius: BorderRadius.circular(15)),
                                  child: const Icon(
                                      Icons.local_shipping_outlined,
                                      size: 22,
                                      color: SbColors.success))),
                        ])))
              ],
            ]));
      });
}

/// A search entry action, not an editable field; keeps the existing destination.
class SbSearchEntry extends StatelessWidget {
  const SbSearchEntry(
      {required this.label, required this.onPressed, super.key});
  final String label;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Material(
      color: SbColors.surface,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: SbColors.outline)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
          onTap: onPressed,
          child: Semantics(
              button: true,
              child: Padding(
                  padding: const EdgeInsets.all(SbSpacing.screen),
                  child: Row(children: [
                    const ExcludeSemantics(
                        child: Icon(Icons.search_rounded,
                            color: SbColors.primaryStrong)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(label,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: SbColors.onSurfaceVariant))),
                    const SizedBox(width: 8),
                    const ExcludeSemantics(
                        child: Icon(Icons.arrow_forward_rounded,
                            size: 20, color: SbColors.onSurfaceVariant)),
                  ])))));
}
