import 'package:flutter/material.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/customer_reference.dart';
import 'vendor_subscriptions_controller.dart' show subscriptionDate;
import 'vendor_subscriptions_pages.dart' show subscriptionDays;

/// Month navigation and an optional single-date input; saved skips are read-only.
class CustomerSkipCalendar extends StatefulWidget {
  const CustomerSkipCalendar(
      {required this.month, required this.saved, this.controller, super.key});
  final DateTime month;
  final Set<String> saved;
  final TextEditingController? controller;
  @override
  State<CustomerSkipCalendar> createState() => _CustomerSkipCalendarState();
}

class _CustomerSkipCalendarState extends State<CustomerSkipCalendar> {
  late DateTime month = DateTime(widget.month.year, widget.month.month);
  @override
  Widget build(BuildContext context) {
    final l = context.l10n,
        local = MaterialLocalizations.of(context),
        days = subscriptionDays(l);
    final first = DateTime(month.year, month.month),
        count = DateTime(month.year, month.month + 1, 0).day;
    final selected = widget.controller?.text;
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          DecoratedBox(
              decoration: BoxDecoration(
                  color: const Color(0xFFFFF0E3),
                  borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                IconButton(
                    tooltip: local.previousMonthTooltip,
                    onPressed: month.year == 1 && month.month == 1
                        ? null
                        : () => setState(() =>
                            month = DateTime(month.year, month.month - 1)),
                    icon: const Icon(Icons.chevron_left)),
                Expanded(
                    child: Text(local.formatMonthYear(month),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium)),
                IconButton(
                    tooltip: local.nextMonthTooltip,
                    onPressed: month.year == 9999 && month.month == 12
                        ? null
                        : () => setState(() =>
                            month = DateTime(month.year, month.month + 1)),
                    icon: const Icon(Icons.chevron_right)),
              ])),
          LayoutBuilder(builder: (context, box) {
            final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
            final width =
                (box.maxWidth > 342 * scale ? box.maxWidth : 342 * scale);
            final cell = (width - 6) / 7;
            final grid = SizedBox(
                width: width,
                child: Wrap(spacing: 1, runSpacing: 6, children: [
                  for (final day in [days.last, ...days.take(6)])
                    SizedBox(
                        width: cell,
                        child: Text(day,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(fontWeight: FontWeight.w800))),
                  for (var i = 0; i < first.weekday % 7; i++)
                    SizedBox(width: cell, height: 48),
                  for (var d = 1; d <= count; d++)
                    Builder(builder: (context) {
                      final date = subscriptionDate(
                              DateTime(month.year, month.month, d)),
                          saved = widget.saved.contains(date),
                          active = selected == date;
                      return Semantics(
                          label:
                              '$date${saved ? ' ${l.customerSubSkipped}' : ''}',
                          selected: active,
                          child: SizedBox(
                              key: ValueKey('customer-skip-date:$date'),
                              width: cell,
                              child: Material(
                                  color: active
                                      ? const Color(0xFFFFE8CD)
                                      : saved
                                          ? const Color(0xFFFFD9DD)
                                          : Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(9),
                                      side: BorderSide(
                                          color: active
                                              ? customerReferenceOrange
                                              : const Color(0xFFE3E0E5))),
                                  child: InkWell(
                                      borderRadius: BorderRadius.circular(9),
                                      onTap: widget.controller == null
                                          ? null
                                          : () => setState(() =>
                                              widget.controller!.text = date),
                                      child: ConstrainedBox(
                                          constraints: const BoxConstraints(
                                              minHeight: 48),
                                          child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                if (saved)
                                                  const Icon(
                                                      Icons
                                                          .local_shipping_outlined,
                                                      size: 15,
                                                      color: Color(0xFFCB2939)),
                                                Text('$d',
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .titleSmall
                                                        ?.copyWith(
                                                            color: saved
                                                                ? const Color(
                                                                    0xFFB32C36)
                                                                : customerReferenceInk))
                                              ]))))));
                    }),
                ]));
            return SingleChildScrollView(
                scrollDirection: Axis.horizontal, child: grid);
          }),
          Wrap(spacing: 18, runSpacing: 8, children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.check_box_outline_blank,
                  color: Color(0xFFB8B6BC)),
              const SizedBox(width: 6),
              Flexible(child: Text(l.customerRefCalendarDate))
            ]),
            Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.local_shipping_outlined,
                  color: Color(0xFFCE3544)),
              const SizedBox(width: 6),
              Flexible(child: Text(l.customerRefSavedSkip))
            ])
          ]),
        ]);
  }
}
