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
      this.referenceCustomer = false,
      super.key})
      : assert(items.length >= 2 && items.length <= 5);
  final List<NavigationDestination> items;
  final int selectedIndex;
  final int? raisedIndex;
  final bool referenceCustomer;
  final ValueChanged<int> onSelected;
  @override
  Widget build(BuildContext context) => referenceCustomer
      ? _ReferenceCustomerNav(
          items: items, selectedIndex: selectedIndex, onSelected: onSelected)
      : SafeArea(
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
                  child: LayoutBuilder(builder: (context, box) {
                    final style = Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(fontSize: 12, fontWeight: FontWeight.w700);
                    var minimum = 56.0;
                    for (final item in items) {
                      final painter = TextPainter(
                          text: TextSpan(text: item.label, style: style),
                          textDirection: Directionality.of(context),
                          textScaler: MediaQuery.textScalerOf(context),
                          maxLines: 1)
                        ..layout();
                      minimum = math.max(minimum, painter.width + 1);
                      painter.dispose();
                    }
                    var columns =
                        (box.maxWidth / minimum).floor().clamp(1, items.length);
                    if (columns > 2 &&
                        columns < items.length &&
                        items.length % columns == 1) {
                      columns--;
                    }
                    final width = box.maxWidth / columns;
                    return Wrap(alignment: WrapAlignment.center, children: [
                      for (var index = 0; index < items.length; index++)
                        SizedBox(
                            width: width,
                            child: Semantics(
                                label:
                                    items[index].tooltip ?? items[index].label,
                                selected: index == selectedIndex,
                                button: true,
                                onTap: () => onSelected(index),
                                excludeSemantics: true,
                                child: Tooltip(
                                    message: items[index].tooltip ??
                                        items[index].label,
                                    child: InkWell(
                                        borderRadius: BorderRadius.circular(20),
                                        onTap: () => onSelected(index),
                                        child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 0, vertical: 8),
                                            child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  SizedBox(
                                                      height: 56,
                                                      child: Center(
                                                          child: Transform.translate(
                                                              offset: Offset(0, raisedIndex == index ? -10 : 0),
                                                              child: Container(
                                                                  width: raisedIndex == index ? 56 : 48,
                                                                  height: raisedIndex == index ? 56 : 32,
                                                                  decoration: BoxDecoration(
                                                                      gradient: raisedIndex == index ? SbColors.buttonGradient : null,
                                                                      color: raisedIndex == index
                                                                          ? null
                                                                          : index == selectedIndex
                                                                              ? SbColors.primaryContainer
                                                                              : Colors.transparent,
                                                                      borderRadius: BorderRadius.circular(raisedIndex == index ? 28 : 16)),
                                                                  child: IconTheme(
                                                                      data: IconThemeData(
                                                                          size: 22,
                                                                          color: raisedIndex == index
                                                                              ? SbColors.onSurface
                                                                              : index == selectedIndex
                                                                                  ? SbColors.primaryStrong
                                                                                  : SbColors.onSurfaceVariant),
                                                                      child: index == selectedIndex ? items[index].selectedIcon ?? items[index].icon : items[index].icon))))),
                                                  const SizedBox(height: 6),
                                                  Padding(
                                                      padding: EdgeInsets.zero,
                                                      child: Text(
                                                          items[index].label,
                                                          textAlign:
                                                              TextAlign.center,
                                                          maxLines: 1,
                                                          softWrap: false,
                                                          style: style?.copyWith(
                                                              color: index ==
                                                                      selectedIndex
                                                                  ? SbColors
                                                                      .primaryStrong
                                                                  : SbColors
                                                                      .onSurfaceVariant))),
                                                  const SizedBox(height: 5),
                                                  Container(
                                                      width: 18,
                                                      height: 3,
                                                      decoration: BoxDecoration(
                                                          color: index ==
                                                                  selectedIndex
                                                              ? SbColors
                                                                  .primaryStrong
                                                              : Colors
                                                                  .transparent,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      2))),
                                                ])))))),
                    ]);
                  }))));
}

/// Customer reference navigation; the Vendor bar keeps its existing treatment.
class _ReferenceCustomerNav extends StatelessWidget {
  const _ReferenceCustomerNav(
      {required this.items,
      required this.selectedIndex,
      required this.onSelected});
  final List<NavigationDestination> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  @override
  Widget build(BuildContext context) => DecoratedBox(
      decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          boxShadow: [
            BoxShadow(
                color: Color(0x151C1721), blurRadius: 20, offset: Offset(0, -3))
          ]),
      child: SafeArea(
          top: false,
          child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: LayoutBuilder(builder: (context, box) {
                final style = TextStyle(
                    inherit: false,
                    fontFamily: 'NotoSans',
                    package: 'ui_kit',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    height: 1.15);
                var minimum = 48.0;
                for (final item in items) {
                  final painter = TextPainter(
                      text: TextSpan(text: item.label, style: style),
                      textDirection: Directionality.of(context),
                      textScaler: MediaQuery.textScalerOf(context),
                      maxLines: 1)
                    ..layout();
                  minimum = math.max(minimum, painter.width + 8);
                  painter.dispose();
                }
                var columns =
                    (box.maxWidth / minimum).floor().clamp(1, items.length);
                if (columns > 2 &&
                    columns < items.length &&
                    items.length % columns == 1) columns--;
                return Wrap(alignment: WrapAlignment.center, children: [
                  for (var index = 0; index < items.length; index++)
                    SizedBox(
                        width: box.maxWidth / columns,
                        child: Semantics(
                            label: items[index].tooltip ?? items[index].label,
                            button: true,
                            selected: index == selectedIndex,
                            onTap: () => onSelected(index),
                            excludeSemantics: true,
                            child: Tooltip(
                                message:
                                    items[index].tooltip ?? items[index].label,
                                child: InkWell(
                                    onTap: () => onSelected(index),
                                    borderRadius: BorderRadius.circular(20),
                                    child: ConstrainedBox(
                                        constraints:
                                            const BoxConstraints(minHeight: 48),
                                        child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 4),
                                            child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Container(
                                                      width: 52,
                                                      height: 30,
                                                      decoration: BoxDecoration(
                                                          color: index ==
                                                                  selectedIndex
                                                              ? const Color(
                                                                  0xFFFFEFE4)
                                                              : Colors
                                                                  .transparent,
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                  20)),
                                                      child: IconTheme(
                                                          data: IconThemeData(
                                                              size: 25,
                                                              color: index ==
                                                                      selectedIndex
                                                                  ? const Color(
                                                                      0xFFE55D14)
                                                                  : const Color(
                                                                      0xFF404556)),
                                                          child: index ==
                                                                  selectedIndex
                                                              ? items[index]
                                                                      .selectedIcon ??
                                                                  items[index]
                                                                      .icon
                                                              : items[index]
                                                                  .icon)),
                                                  const SizedBox(height: 3),
                                                  Text(items[index].label,
                                                      maxLines: 1,
                                                      softWrap: false,
                                                      style: style.copyWith(
                                                          color: index ==
                                                                  selectedIndex
                                                              ? const Color(
                                                                  0xFFBF320B)
                                                              : const Color(
                                                                  0xFF20242E))),
                                                ])))))))
                ]);
              }))));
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
