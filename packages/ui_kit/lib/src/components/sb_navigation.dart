import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../tokens/sb_tokens.dart';

/// Floating rounded navigation with the vendor mockup's raised product action.
class SbBottomNav extends StatelessWidget {
  const SbBottomNav(
      {required this.items,
      required this.selectedIndex,
      required this.onSelected,
      this.raisedIndex,
      super.key})
      : assert(items.length >= 2 && items.length <= 5);
  final List<NavigationDestination> items;
  final int selectedIndex;
  final int? raisedIndex;
  final ValueChanged<int> onSelected;
  @override
  Widget build(BuildContext context) => SafeArea(
      top: false,
      child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
          child: DecoratedBox(
              decoration: BoxDecoration(
                  color: SbColors.surface,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                        color: SbColors.onSurface.withValues(alpha: .14),
                        blurRadius: 24,
                        offset: const Offset(0, 8))
                  ]),
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var index = 0; index < items.length; index++)
                      Expanded(
                          child: Semantics(
                              selected: index == selectedIndex,
                              button: true,
                              child: Tooltip(
                                  message: items[index].label,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: () => onSelected(index),
                                    child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 2, vertical: 8),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Transform.translate(
                                                  offset: Offset(
                                                      0,
                                                      raisedIndex == index
                                                          ? -18
                                                          : 0),
                                                  child: Container(
                                                      width: raisedIndex == index
                                                          ? 56
                                                          : 48,
                                                      height: raisedIndex == index
                                                          ? 56
                                                          : 32,
                                                      decoration: BoxDecoration(
                                                          gradient:
                                                              raisedIndex == index
                                                                  ? SbColors
                                                                      .buttonGradient
                                                                  : null,
                                                          color: raisedIndex ==
                                                                  index
                                                              ? null
                                                              : index ==
                                                                      selectedIndex
                                                                  ? SbColors
                                                                      .primaryContainer
                                                                  : Colors
                                                                      .transparent,
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                  raisedIndex ==
                                                                          index
                                                                      ? 28
                                                                      : 16)),
                                                      child: IconTheme(
                                                          data: IconThemeData(
                                                              size: 22,
                                                              color: raisedIndex ==
                                                                      index
                                                                  ? SbColors
                                                                      .onSurface
                                                                  : index ==
                                                                          selectedIndex
                                                                      ? SbColors
                                                                          .primaryStrong
                                                                      : SbColors
                                                                          .onSurfaceVariant),
                                                          child: index ==
                                                                  selectedIndex
                                                              ? items[index]
                                                                      .selectedIcon ??
                                                                  items[index].icon
                                                              : items[index].icon))),
                                              const SizedBox(height: 6),
                                              Text(items[index].label,
                                                  textAlign: TextAlign.center,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: index ==
                                                                  selectedIndex
                                                              ? SbColors
                                                                  .primaryStrong
                                                              : SbColors
                                                                  .onSurfaceVariant)),
                                            ])),
                                  )))),
                  ]))));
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
