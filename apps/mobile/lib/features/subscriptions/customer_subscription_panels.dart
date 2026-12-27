import 'package:flutter/material.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/customer_reference.dart';

class CustomerSubscriptionTabs extends StatelessWidget {
  const CustomerSubscriptionTabs(
      {required this.quantity,
      required this.onManage,
      required this.onQuantity,
      this.skip = false,
      this.onSkip,
      this.onPause,
      this.onResume,
      super.key});
  final bool quantity;
  final bool skip;
  final VoidCallback onManage, onQuantity;
  final VoidCallback? onSkip, onPause, onResume;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget tile(String label, IconData icon, VoidCallback? callback,
            bool selected) =>
        Material(
            elevation: 2,
            shadowColor: const Color(0x14000000),
            color: selected ? customerReferenceOrange : Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                    color: selected
                        ? customerReferenceOrange
                        : const Color(0xFFE8E5E9))),
            child: InkWell(
                onTap: callback,
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 6,
                        children: [
                          Icon(icon,
                              color: selected
                                  ? Colors.white
                                  : customerReferenceOrange,
                              size: 26),
                          Text(label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : customerReferenceInk,
                                  fontSize: 11,
                                  letterSpacing: 0,
                                  fontWeight: FontWeight.w800))
                        ]))));
    final items = [
      tile(l.customerRefManage, Icons.calendar_today_outlined, onManage,
          !quantity && !skip),
      tile(l.customerRefSkipDays, Icons.event_busy_outlined, onSkip, skip),
      tile(l.customerRefChangeQuantity, Icons.swap_vert, onQuantity, quantity),
      PopupMenuButton<String>(
          tooltip: l.customerRefPauseResume,
          onSelected: (v) => (v == 'PAUSE' ? onPause : onResume)?.call(),
          itemBuilder: (_) => [
                PopupMenuItem(
                    value: 'PAUSE',
                    enabled: onPause != null,
                    child: Text(l.customerRefPause)),
                PopupMenuItem(
                    value: 'RESUME',
                    enabled: onResume != null,
                    child: Text(l.customerRefResume))
              ],
          child: tile(l.customerRefPauseResume, Icons.pause_circle_outline,
              null, false))
    ];
    return LayoutBuilder(builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final width = scale > 1.5 ? 150.0 : (box.maxWidth - 24) / 4;
      final strip = IntrinsicHeight(
          child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
            for (final item in items) SizedBox(width: width, child: item)
          ]));
      return scale > 1.5
          ? SingleChildScrollView(
              scrollDirection: Axis.horizontal, child: strip)
          : strip;
    });
  }
}

class CustomerSubscriptionBillingNotes extends StatelessWidget {
  const CustomerSubscriptionBillingNotes({required this.children, super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => ExpansionTile(
          maintainState: true,
          tilePadding: const EdgeInsets.symmetric(horizontal: 4),
          title: Text(context.l10n.customerRefBillingDetails,
              style: Theme.of(context).textTheme.labelLarge),
          childrenPadding: const EdgeInsets.all(10),
          children: [
            Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: children)
          ]);
}

class CustomerSubscriptionAmountSummary extends StatelessWidget {
  const CustomerSubscriptionAmountSummary({required this.rows, super.key});
  final List<(String, String)> rows;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: const Color(0xFFFFF1E4),
          borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const Divider(height: 15),
          LayoutBuilder(builder: (context, box) {
            final label = Text(rows[i].$1,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600));
            final value = Text(rows[i].$2,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color:
                        i == rows.length - 1 ? customerReferenceOrange : null,
                    fontWeight: FontWeight.w900));
            return MediaQuery.textScalerOf(context).scale(14) > 21
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 5,
                    children: [label, value])
                : Row(children: [
                    Expanded(child: label),
                    const SizedBox(width: 8),
                    Flexible(child: value)
                  ]);
          })
        ],
      ]));
}

class CustomerFrequencyOptions extends StatelessWidget {
  const CustomerFrequencyOptions(
      {required this.daily,
      required this.weekly,
      required this.custom,
      required this.onDaily,
      required this.onWeekly,
      required this.onCustom,
      super.key});
  final bool daily, weekly, custom;
  final VoidCallback onDaily, onWeekly, onCustom;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final labels = [
          l.customerRefDaily,
          l.customerRefWeekly,
          l.customerRefCustom
        ],
        selected = [daily, weekly, custom],
        callbacks = [onDaily, onWeekly, onCustom];
    return LayoutBuilder(builder: (context, box) {
      final large = MediaQuery.textScalerOf(context).scale(14) > 21;
      final width = large ? 180.0 : (box.maxWidth - 8) / 3;
      final strip = IntrinsicHeight(
          child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
            for (var i = 0; i < 3; i++)
              SizedBox(
                  width: width,
                  child: Semantics(
                      selected: selected[i],
                      button: true,
                      child: Material(
                          color: selected[i]
                              ? const Color(0xFFFFEFE1)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          child: InkWell(
                              onTap: callbacks[i],
                              borderRadius: BorderRadius.circular(24),
                              child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(minHeight: 48),
                                  child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 5, vertical: 6),
                                      child: Row(children: [
                                        Icon(
                                            selected[i]
                                                ? Icons.radio_button_checked
                                                : Icons.radio_button_off,
                                            color: selected[i]
                                                ? customerReferenceOrange
                                                : Colors.grey,
                                            size: 20),
                                        const SizedBox(width: 4),
                                        Expanded(
                                            child: Text(labels[i],
                                                style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight:
                                                        FontWeight.w700)))
                                      ])))))))
          ]));
      return large
          ? SingleChildScrollView(
              scrollDirection: Axis.horizontal, child: strip)
          : strip;
    });
  }
}

class CustomerDeliveryTimeOptions extends StatelessWidget {
  const CustomerDeliveryTimeOptions(
      {required this.values,
      required this.value,
      required this.onChanged,
      super.key});
  final List<String> values;
  final String? value;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14,
            columns = values.length.clamp(1, 3);
        final width =
            scale > 1.5 ? 160.0 : (box.maxWidth - (columns - 1) * 8) / columns;
        final options = [
          for (final slot in values)
            SizedBox(
                width: width,
                child: Semantics(
                    selected: slot == value,
                    button: true,
                    child: Material(
                        color: slot == value
                            ? const Color(0xFFFFF0E3)
                            : Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                                color: slot == value
                                    ? customerReferenceOrange
                                    : const Color(0xFFE3E0E5))),
                        child: InkWell(
                            onTap: () => onChanged(slot),
                            borderRadius: BorderRadius.circular(14),
                            child: Padding(
                                padding: const EdgeInsets.all(9),
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    spacing: 5,
                                    children: [
                                      Icon(
                                          slot.toLowerCase().contains('am') ||
                                                  slot
                                                      .toLowerCase()
                                                      .contains('morning')
                                              ? Icons.wb_sunny_outlined
                                              : slot
                                                      .toLowerCase()
                                                      .contains('evening')
                                                  ? Icons.dark_mode_outlined
                                                  : Icons.schedule_outlined,
                                          color: customerReferenceOrange,
                                          size: 26),
                                      Text(slot,
                                          textAlign: TextAlign.center,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall),
                                      Icon(
                                          slot == value
                                              ? Icons.check_box
                                              : Icons.check_box_outline_blank,
                                          size: 20,
                                          color: slot == value
                                              ? customerReferenceOrange
                                              : Colors.grey)
                                    ]))))))
        ];
        return scale > 1.5
            ? SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(spacing: 8, children: options))
            : Wrap(spacing: 8, runSpacing: 8, children: options);
      });
}
