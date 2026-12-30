// T-224. Scoped presentation for existing Vendor Reports, Help and profile menus.
import 'package:flutter/material.dart';
import 'vendor_finance_reference.dart';
import 'vendor_reference.dart';

class VendorUtilityFrame extends StatelessWidget {
  const VendorUtilityFrame(
      {required this.title,
      required this.body,
      this.subtitle,
      this.icon = Icons.bar_chart_outlined,
      this.orange = false,
      super.key});
  final String title;
  final String? subtitle;
  final IconData icon;
  final Widget body;
  final bool orange;
  @override
  Widget build(BuildContext context) => VendorFinanceFrame(
          body: Column(children: [
        VendorUtilityHeading(
            title: title, subtitle: subtitle, icon: icon, orange: orange),
        Expanded(child: body)
      ]));
}

class VendorUtilityHeading extends StatelessWidget {
  const VendorUtilityHeading(
      {required this.title,
      this.subtitle,
      this.icon = Icons.bar_chart_outlined,
      this.orange = false,
      super.key});
  final String title;
  final String? subtitle;
  final IconData icon;
  final bool orange;
  @override
  Widget build(BuildContext context) => Container(
      width: double.infinity,
      decoration: BoxDecoration(
          gradient: orange
              ? const LinearGradient(
                  colors: [Color(0xFFFF8A00), Color(0xFFFF4B00)])
              : null,
          borderRadius: orange
              ? const BorderRadius.vertical(bottom: Radius.circular(22))
              : null),
      child: CustomPaint(
          painter: orange ? null : const VendorUtilityWave(),
          child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              child: Row(children: [
                if (orange) ...[
                  Icon(icon, size: 38, color: Colors.white),
                  const SizedBox(width: 14)
                ],
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 5,
                        children: [
                      Text(title,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  color: orange ? Colors.white : vendorInk)),
                      if (subtitle != null)
                        Text(subtitle!,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                    color: orange ? Colors.white : vendorInk))
                    ]))
              ]))));
}

class VendorUtilityWave extends CustomPainter {
  const VendorUtilityWave();
  @override
  void paint(Canvas c, Size s) {
    for (final item in [
      (0.25, 0.18, const Color(0xFFFFBC84)),
      (0.33, 0.35, const Color(0xFFFF7A00))
    ]) {
      c.drawPath(
          Path()
            ..moveTo(s.width * item.$1, s.height)
            ..cubicTo(s.width * .65, s.height, s.width * .67,
                s.height * item.$2, s.width, s.height * item.$2)
            ..lineTo(s.width, s.height)
            ..close(),
          Paint()..color = item.$3);
    }
  }

  @override
  bool shouldRepaint(VendorUtilityWave oldDelegate) => false;
}

class VendorUtilityMetric extends StatelessWidget {
  const VendorUtilityMetric(
      {required this.label,
      required this.value,
      required this.icon,
      this.highlight = false,
      super.key});
  final String label, value;
  final IconData icon;
  final bool highlight;
  @override
  Widget build(BuildContext context) => Card(
      margin: EdgeInsets.zero,
      color: highlight ? const Color(0xFFFFF1E5) : Colors.white,
      child: Padding(
          padding: const EdgeInsets.all(12),
          child: LayoutBuilder(builder: (context, box) {
            final large = MediaQuery.textScalerOf(context).scale(14) > 21 ||
                box.maxWidth < 140 ||
                value.length > 10;
            final glyph = Icon(icon, size: 30, color: financeOrange);
            final title = Text(label,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: vendorInk, fontWeight: FontWeight.w800));
            final amount = SelectableText(value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 20,
                    letterSpacing: 0,
                    color: vendorInk,
                    fontWeight: FontWeight.w900));
            return large
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 7,
                    children: [
                        Row(children: [
                          glyph,
                          const SizedBox(width: 8),
                          Expanded(child: title)
                        ]),
                        amount
                      ])
                : Row(children: [
                    glyph,
                    const SizedBox(width: 12),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 4,
                            children: [title, amount]))
                  ]);
          })));
}

class VendorUtilityNotice extends StatelessWidget {
  const VendorUtilityNotice(
      {required this.child, this.icon = Icons.info_outline, super.key});
  final Widget child;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: const Color(0xFFFFF2E8),
          borderRadius: BorderRadius.circular(16)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: financeOrange, size: 22),
        const SizedBox(width: 10),
        Expanded(child: child)
      ]));
}

class VendorUtilityActions extends StatelessWidget {
  const VendorUtilityActions({required this.children, super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final large = MediaQuery.textScalerOf(context).scale(14) > 21;
        return large
            ? Wrap(spacing: 8, runSpacing: 8, children: children)
            : Row(
                spacing: 8,
                children: [for (final item in children) Expanded(child: item)]);
      });
}

class VendorTopicGrid extends StatelessWidget {
  const VendorTopicGrid(
      {required this.items,
      required this.selected,
      required this.onSelect,
      this.compact = false,
      super.key});
  final List<(String, String, IconData)> items;
  final String? selected;
  final ValueChanged<String>? onSelect;
  final bool compact;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final large = MediaQuery.textScalerOf(context).scale(14) > 21;
        final columns = large
            ? 2
            : box.maxWidth >= 600
                ? 6
                : compact
                    ? 3
                    : 4;
        final width = (box.maxWidth - (columns - 1) * 8) / columns;
        return Wrap(spacing: 8, runSpacing: 8, children: [
          for (final item in items)
            SizedBox(
                width: width,
                child: Card(
                    margin: EdgeInsets.zero,
                    color: item.$1 == selected
                        ? const Color(0xFFFFF0E3)
                        : Colors.white,
                    child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap:
                            onSelect == null ? null : () => onSelect!(item.$1),
                        child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 12),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 6,
                                children: [
                                  Icon(item.$3, size: 28, color: financeOrange),
                                  Text(item.$2,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              color: vendorInk))
                                ])))))
        ]);
      });
}

class VendorUtilityContactCard extends StatelessWidget {
  const VendorUtilityContactCard(
      {required this.call,
      required this.email,
      required this.hours,
      required this.unavailable,
      super.key});
  final Widget call, email;
  final String hours, unavailable;
  @override
  Widget build(BuildContext context) => Card(
      margin: EdgeInsets.zero,
      child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                LayoutBuilder(builder: (context, box) {
                  final large = MediaQuery.textScalerOf(context).scale(14) > 21;
                  Widget item(IconData icon, Widget child) => Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: [Icon(icon, color: financeOrange), child]);
                  final children = [
                    item(Icons.phone_outlined, call),
                    item(Icons.mail_outline, email),
                    item(
                        Icons.schedule,
                        Text(hours,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontWeight: FontWeight.w800)))
                  ];
                  return large
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 8,
                          children: children)
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                              for (final child in children)
                                Expanded(child: child)
                            ]);
                }),
                Text(unavailable,
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center)
              ])));
}
