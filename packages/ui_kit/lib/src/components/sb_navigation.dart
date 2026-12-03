import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../tokens/sb_tokens.dart';

/// Always-labelled bottom navigation, with at most five destinations.
class SbBottomNav extends StatelessWidget {
  const SbBottomNav({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  }) : assert(items.length >= 2 && items.length <= 5);
  final List<NavigationDestination> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Material(
        elevation: 3,
        color: SbColors.surface,
        borderRadius: BorderRadius.circular(26),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = 0; index < items.length; index++)
                Expanded(
                  child: Semantics(
                    selected: index == selectedIndex,
                    button: true,
                    child: InkWell(
                      onTap: () => onSelected(index),
                      borderRadius: BorderRadius.circular(SbRadius.chip),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconTheme(
                                data: IconThemeData(
                                  color: index == selectedIndex
                                      ? SbColors.primaryStrong
                                      : SbColors.onSurfaceVariant,
                                ),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: index == selectedIndex
                                        ? SbColors.primaryContainer
                                        : Colors.transparent,
                                    borderRadius:
                                        BorderRadius.circular(SbRadius.chip),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    child: index == selectedIndex
                                        ? (items[index].selectedIcon ??
                                            items[index].icon)
                                        : items[index].icon,
                                  ),
                                ),
                              ),
                              Text(
                                items[index].label,
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: index == selectedIndex
                                          ? SbColors.primaryStrong
                                          : SbColors.onSurface,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ));
}

/// Ordered steps; vertical layout allows labels to wrap at large text scales.
class SbStepper extends StatelessWidget {
  const SbStepper({
    required this.steps,
    required this.currentStep,
    this.horizontal = false,
    super.key,
  });
  const SbStepper.horizontal({
    required this.steps,
    required this.currentStep,
    super.key,
  }) : horizontal = true;
  final List<String> steps;
  final int currentStep;
  final bool horizontal;
  @override
  Widget build(BuildContext context) {
    if (horizontal) {
      return LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                  width: math.max(
                      constraints.hasBoundedWidth ? constraints.maxWidth : 0,
                      steps.length *
                          88 *
                          MediaQuery.textScalerOf(context).scale(14) /
                          14),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < steps.length; i++)
                          Expanded(
                              child: Semantics(
                                  selected: i == currentStep,
                                  child: Column(children: [
                                    Row(children: [
                                      Expanded(
                                          child: Divider(
                                              color: i == 0
                                                  ? Colors.transparent
                                                  : i <= currentStep
                                                      ? SbColors.success
                                                      : SbColors
                                                          .neutralContainer,
                                              thickness: 2)),
                                      ExcludeSemantics(
                                          child: Container(
                                              width: 28,
                                              height: 28,
                                              decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: i < currentStep
                                                      ? SbColors.success
                                                      : i == currentStep
                                                          ? SbColors
                                                              .primaryStrong
                                                          : SbColors
                                                              .neutralContainer),
                                              child: Center(
                                                  child: i < currentStep
                                                      ? const Icon(Icons.check,
                                                          size: 18,
                                                          color: SbColors
                                                              .surface)
                                                      : Text(
                                                          '${i + 1}',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              color: i ==
                                                                      currentStep
                                                                  ? SbColors
                                                                      .surface
                                                                  : SbColors
                                                                      .onSurfaceVariant))))),
                                      Expanded(
                                          child: Divider(
                                              color: i == steps.length - 1
                                                  ? Colors.transparent
                                                  : i < currentStep
                                                      ? SbColors.success
                                                      : SbColors
                                                          .neutralContainer,
                                              thickness: 2)),
                                    ]),
                                    const SizedBox(height: 6),
                                    Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 2),
                                        child: Text(steps[i],
                                            textAlign: TextAlign.center,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        SbColors.onSurface))),
                                  ]))),
                      ]))));
    }
    final children = <Widget>[
      for (var i = 0; i < steps.length; i++)
        Semantics(
          selected: i == currentStep,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Wrap(
              spacing: 8,
              children: [
                Icon(
                  i < currentStep
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_checked_rounded,
                  color: SbColors.primaryStrong,
                ),
                Text(steps[i],
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
    ];
    return horizontal
        ? Wrap(children: children)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          );
  }
}
