import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:go_router/go_router.dart';
import '../l10n/l10n.dart';
import '../router/routes.dart';
import '../../features/home/home_dashboard_widgets.dart' show SupplyBrand;
import 'vendor_reference.dart';

const financeOrange = Color(0xFFFF5800);

class VendorUpiMark extends StatelessWidget {
  const VendorUpiMark({super.key});
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
      child: SizedBox.square(
          dimension: 22, child: CustomPaint(painter: _UpiPainter())));
}

class _UpiPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 22, s.height / 22);
    c.drawPath(
        Path()
          ..moveTo(7, 1)
          ..lineTo(14, 11)
          ..lineTo(1, 21)
          ..close(),
        Paint()..color = const Color(0xFFFF7A00));
    c.drawPath(
        Path()
          ..moveTo(14, 1)
          ..lineTo(21, 11)
          ..lineTo(8, 21)
          ..close(),
        Paint()..color = const Color(0xFF15863B));
  }

  @override
  bool shouldRepaint(_UpiPainter old) => false;
}

class VendorFinancePopup extends StatelessWidget {
  const VendorFinancePopup(
      {required this.label,
      required this.value,
      required this.options,
      required this.onChanged,
      super.key});
  final String label, value;
  final Map<String, String> options;
  final ValueChanged<String?> onChanged;
  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
      tooltip: label,
      initialValue: value,
      icon: const Icon(Icons.filter_alt_outlined, color: financeOrange),
      onSelected: (v) => onChanged(v),
      itemBuilder: (_) => [
            for (final option in options.entries)
              CheckedPopupMenuItem(
                  value: option.key,
                  checked: value == option.key,
                  height: 48,
                  child: Text(option.value))
          ]);
}

class VendorFinanceStep extends StatelessWidget {
  const VendorFinanceStep(
      {required this.icon,
      required this.label,
      required this.onPressed,
      super.key});
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => SizedBox(
      width: 48,
      height: 48,
      child: IconButton(
          tooltip: label,
          onPressed: onPressed,
          style: IconButton.styleFrom(
              foregroundColor: financeOrange, padding: const EdgeInsets.all(5)),
          icon: Container(
              width: 34,
              height: 27,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: onPressed == null
                          ? const Color(0xFFD8D8DC)
                          : financeOrange,
                      width: 1.5)),
              child: Icon(icon, size: 22))));
}

class VendorFinanceFrame extends StatelessWidget {
  const VendorFinanceFrame(
      {required this.body, this.drawer, this.actions = const [], super.key});
  final Widget body;
  final Widget? drawer;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
        backgroundColor: Colors.white,
        drawer: drawer,
        appBar: AppBar(
            backgroundColor: Colors.white,
            foregroundColor: vendorInk,
            surfaceTintColor: Colors.transparent,
            toolbarHeight: 64,
            title: SupplyBrand(
                supply: l.refSupply,
                biz: l.refBiz,
                tagline: l.refVendorPartner),
            actions: [
              ...actions,
              IconButton(
                  tooltip: l.routeNotifications,
                  icon: const Icon(Icons.notifications_none_outlined),
                  onPressed: () => const CommonRoute(CommonPage.notifications)
                      .push<void>(context)),
              if (MediaQuery.sizeOf(context).width >= 360 &&
                  MediaQuery.textScalerOf(context).scale(14) <= 21)
                IconButton(
                    tooltip: l.dashHelp,
                    icon: const Icon(Icons.headset_mic_outlined),
                    onPressed: () => context.push('/account/help')),
            ]),
        body: SafeArea(
            child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1040),
                    child: body))));
  }
}

class VendorFinanceButton extends StatelessWidget {
  const VendorFinanceButton(
      {required this.label,
      required this.onPressed,
      this.icon,
      this.leading,
      this.outline = false,
      this.inline = false,
      super.key});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Widget? leading;
  final bool outline;
  final bool inline;
  @override
  Widget build(BuildContext context) {
    final button = TextButton(
        style: TextButton.styleFrom(
            foregroundColor: outline ? financeOrange : Colors.white,
            disabledForegroundColor: const Color(0xFF717680),
            minimumSize: const Size(48, 48),
            padding: EdgeInsets.symmetric(
                horizontal: inline ? 10 : 14, vertical: 10),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: inline ? 12 : null, fontWeight: FontWeight.w800)),
        onPressed: onPressed,
        child: inline
            ? Row(mainAxisSize: MainAxisSize.min, children: [
                if (icon != null) ...[
                  Icon(icon, size: 22),
                  const SizedBox(width: 6)
                ],
                Text(label, softWrap: false),
              ])
            : Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                children: [
                    if (leading != null)
                      leading!
                    else if (icon != null)
                      Icon(icon, size: 22),
                    Text(label)
                  ]));
    return DecoratedBox(
        decoration: BoxDecoration(
            gradient: outline || onPressed == null
                ? null
                : const LinearGradient(
                    colors: [Color(0xFFFF8100), Color(0xFFFF4A00)]),
            color: outline
                ? Colors.white
                : onPressed == null
                    ? const Color(0xFFF1F1F1)
                    : null,
            border: outline ? Border.all(color: financeOrange) : null,
            borderRadius: BorderRadius.circular(14)),
        child: button);
  }
}

/// The same three payment values, presented as the reference's visible buttons.
class VendorFinanceSelect extends StatelessWidget {
  const VendorFinanceSelect(
      {required this.label,
      required this.value,
      required this.options,
      required this.onChanged,
      super.key});
  final String label, value;
  final Map<String, String> options;
  final ValueChanged<String?>? onChanged;
  @override
  Widget build(BuildContext context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(label,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800)),
            SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(spacing: 8, children: [
                  for (final option in options.entries)
                    VendorFinanceButton(
                        label: option.value,
                        leading:
                            option.key == 'UPI' ? const VendorUpiMark() : null,
                        icon: switch (option.key) {
                          'CASH' => Icons.payments_outlined,
                          'UPI' => Icons.account_balance_outlined,
                          'BANK' => Icons.account_balance_outlined,
                          'WALLET' => Icons.account_balance_wallet_outlined,
                          _ => Icons.more_horiz
                        },
                        outline: value != option.key,
                        onPressed: onChanged == null
                            ? null
                            : () => onChanged!(option.key)),
                ])),
          ]);
}

class VendorFinanceStrip extends StatelessWidget {
  const VendorFinanceStrip({required this.children, super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) =>
      VendorFinanceCard(child: LayoutBuilder(builder: (context, box) {
        final large = MediaQuery.textScalerOf(context).scale(14) > 21;
        final width = large ? 170.0 : box.maxWidth / children.length;
        final row =
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var i = 0; i < children.length; i++)
            Container(
                width: width,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                    border: i == 0
                        ? null
                        : const Border(
                            left: BorderSide(color: Color(0xFFE3E1E5)))),
                child: children[i]),
        ]);
        return large
            ? SingleChildScrollView(
                scrollDirection: Axis.horizontal, child: row)
            : row;
      }));
}

class VendorFinanceFilters extends StatelessWidget {
  const VendorFinanceFilters(
      {required this.label,
      required this.value,
      required this.options,
      required this.onChanged,
      super.key});
  final String label, value;
  final List<SbFilterOption<String>> options;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => Semantics(
      label: label,
      child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(spacing: 8, children: [
            for (final option in options)
              ChoiceChip(
                  label: Text(option.label),
                  selected: value == option.value,
                  showCheckmark: false,
                  selectedColor: vendorOrange,
                  backgroundColor: Colors.white,
                  labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: value == option.value ? Colors.white : vendorInk),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Color(0xFFE3DFDA))),
                  onSelected: (_) => onChanged(option.value))
          ])));
}

/// Presentation only: payment and ledger rules stay in their existing pages.
class VendorFinanceHeading extends StatelessWidget {
  const VendorFinanceHeading(
      {required this.title,
      required this.subtitle,
      required this.icon,
      this.wave = false,
      super.key});
  final String title, subtitle;
  final IconData icon;
  final bool wave;
  @override
  Widget build(BuildContext context) => CustomPaint(
      painter: _FinanceWave(wave || icon == Icons.menu_book_outlined),
      child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(children: [
            Container(
                width: 46,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: icon != Icons.shopping_cart_outlined
                        ? const Color(0xFFFFF0E2)
                        : financeOrange,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: const Color(0xFFFFDFC2))),
                child: icon == Icons.shopping_cart_outlined
                    ? const VendorMilkMark(color: Colors.white, size: 34)
                    : Icon(icon, size: 34, color: financeOrange)),
            const SizedBox(width: 10),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(title,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(
                              fontSize: 25,
                              color: vendorInk,
                              fontWeight: FontWeight.w900)),
                  Text(subtitle,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: const Color(0xFF555A68))),
                ])),
          ])));
}

class _FinanceWave extends CustomPainter {
  _FinanceWave(this.visible);
  final bool visible;
  @override
  void paint(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFFAFAFA));
    if (!visible) return;
    c.drawPath(
        Path()
          ..moveTo(s.width * .58, s.height)
          ..cubicTo(s.width * .83, s.height, s.width * .85, s.height * .3,
              s.width, s.height * .14)
          ..lineTo(s.width, s.height)
          ..close(),
        Paint()..color = const Color(0xFFFFCBAA));
    c.drawPath(
        Path()
          ..moveTo(s.width * .7, s.height)
          ..cubicTo(s.width * .85, s.height, s.width * .9, s.height * .55,
              s.width, s.height * .42)
          ..lineTo(s.width, s.height)
          ..close(),
        Paint()..color = const Color(0xFFFF9D55));
  }

  @override
  bool shouldRepaint(_FinanceWave old) => old.visible != visible;
}

class VendorMilkMark extends StatelessWidget {
  const VendorMilkMark({this.color = financeOrange, this.size = 24, super.key});
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
      child: SizedBox.square(
          dimension: size, child: CustomPaint(painter: _MilkPainter(color))));
}

class _MilkPainter extends CustomPainter {
  _MilkPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeJoin = StrokeJoin.round;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(8, 1, 8, 3), const Radius.circular(.5)),
        paint);
    canvas.drawPath(
        Path()
          ..moveTo(9, 4)
          ..lineTo(9, 7)
          ..lineTo(6, 11)
          ..lineTo(6, 21)
          ..quadraticBezierTo(6, 23, 8, 23)
          ..lineTo(16, 23)
          ..quadraticBezierTo(18, 23, 18, 21)
          ..lineTo(18, 11)
          ..lineTo(15, 7)
          ..lineTo(15, 4),
        paint);
    canvas.drawLine(const Offset(8, 12), const Offset(16, 12), paint);
    canvas.drawLine(const Offset(8, 19), const Offset(16, 19), paint);
  }

  @override
  bool shouldRepaint(_MilkPainter old) => old.color != color;
}

class VendorFinanceCard extends StatelessWidget {
  const VendorFinanceCard(
      {required this.child,
      this.padding = const EdgeInsets.all(10),
      super.key});
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Container(
      padding: padding,
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE9E5E1)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x0C10131C), blurRadius: 8, offset: Offset(0, 3))
          ]),
      child: child);
}

/// Keeps related fields together without restricting large-text input height.
class VendorFinancePair extends StatelessWidget {
  const VendorFinancePair(
      {required this.first, required this.second, super.key});
  final Widget first, second;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        if (box.maxWidth < 300 ||
            MediaQuery.textScalerOf(context).scale(14) > 21) {
          return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [first, second]);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: first),
          const SizedBox(width: 12),
          Expanded(child: second)
        ]);
      });
}

class VendorFinanceSearchRow extends StatelessWidget {
  const VendorFinanceSearchRow(
      {required this.first, required this.second, super.key});
  final Widget first, second;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        if (box.maxWidth < 310 ||
            MediaQuery.textScalerOf(context).scale(14) > 21) {
          return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [first, second]);
        }
        return Row(children: [
          Expanded(child: first),
          const SizedBox(width: 8),
          SizedBox(width: 152, child: second)
        ]);
      });
}

class VendorFinanceMetric extends StatelessWidget {
  const VendorFinanceMetric(
      {required this.label,
      required this.value,
      required this.icon,
      this.color = vendorOrange,
      super.key});
  final String label, value;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: 4,
          children: [
            Icon(icon, color: color, size: 26),
            Text(label,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(fontSize: 11)),
            SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Text(value,
                    softWrap: false,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: color))),
          ]);
}
