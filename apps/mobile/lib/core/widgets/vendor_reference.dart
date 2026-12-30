import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';
import '../l10n/l10n.dart';
import '../router/routes.dart';
import '../../features/home/home_dashboard_widgets.dart' show SupplyBrand;

const vendorOrange = Color(0xFFEA5700);
const vendorPaper = Color(0xFFFFFAF6);
const vendorInk = Color(0xFF10131C);

/// Vendor-only framing. No shared/customer theme or navigation is changed.
class VendorReferenceFrame extends StatelessWidget {
  const VendorReferenceFrame(
      {required this.body,
      this.drawer,
      this.title,
      this.subtitle,
      this.action,
      this.headerIcon,
      this.contentMaxWidth,
      this.brandTagline,
      this.headerGradient,
      this.leading,
      this.appBarActions = const [],
      this.singleLineAction = false,
      this.actionBesideTitle = false,
      this.compactTitleBanner = false,
      super.key});
  final Widget body;
  final Widget? leading;
  final Widget? drawer, action;
  final IconData? headerIcon;
  final double? contentMaxWidth;
  final List<Widget> appBarActions;
  final bool singleLineAction;
  final bool actionBesideTitle;
  final bool compactTitleBanner;
  final String? title, subtitle;
  final String? brandTagline;
  final LinearGradient? headerGradient;
  Widget _headingRow(BuildContext context, double width) {
    final style = Theme.of(context).textTheme.headlineSmall?.copyWith(
        fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white);
    final showIcon =
        width >= 360 && MediaQuery.textScalerOf(context).scale(14) <= 16;
    final fits = _measure(context, title!, style) +
            _actionWidth(context) +
            (showIcon ? 32 : 0) +
            8 <=
        width - 32;
    Widget heading() => Semantics(
        header: true,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              Text(title!, style: style, maxLines: 1, softWrap: false),
              if (compactTitleBanner && subtitle != null)
                Text(subtitle!,
                    style: const TextStyle(
                        fontSize: 11, height: 1.4, color: Colors.white)),
            ]));
    final row = Row(
        mainAxisSize: fits ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (showIcon) ...[
            if (headerIcon == null)
              const VendorParcelMark(color: Colors.white, size: 24)
            else
              Icon(headerIcon, color: Colors.white, size: 24),
            const SizedBox(width: 8),
          ],
          if (fits) Expanded(child: heading()) else heading(),
          if (action != null) ...[const SizedBox(width: 8), action!],
        ]);
    return fits
        ? row
        : SingleChildScrollView(scrollDirection: Axis.horizontal, child: row);
  }

  double _measure(BuildContext context, String text, TextStyle? style) {
    final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context))
      ..layout();
    final result = painter.width;
    painter.dispose();
    return result;
  }

  double _actionWidth(BuildContext context) {
    if (action is! VendorAction) return 0;
    final button = action! as VendorAction;
    return math.max(
        48,
        _measure(
                context,
                button.label,
                Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700)) +
            32 +
            (button.icon == null ? 0 : 28));
  }

  bool _separateAction(BuildContext context, double width) {
    if (MediaQuery.textScalerOf(context).scale(14) > 21) return true;
    if (!singleLineAction || action is! VendorAction || title == null) {
      return false;
    }
    final heading = _measure(
        context,
        title!,
        Theme.of(context)
            .textTheme
            .headlineSmall
            ?.copyWith(fontWeight: FontWeight.w800));
    return heading + 46 + 10 + _actionWidth(context) > width - 32;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 21;
    final pageBody = contentMaxWidth == null
        ? body
        : Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: contentMaxWidth!),
                child: body));
    final content = title == null
        ? pageBody
        : DecoratedBox(
            decoration: BoxDecoration(
                gradient: headerGradient ??
                    const LinearGradient(
                        colors: [Color(0xFFD43C00), Color(0xFFE75A00)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight)),
            child: LayoutBuilder(
                builder: (context, box) => Column(children: [
                      Padding(
                          padding: EdgeInsets.fromLTRB(
                              16,
                              box.maxHeight < 500 ? 8 : 16,
                              16,
                              box.maxHeight < 500 ? 12 : 20),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 6,
                              children: [
                                if (actionBesideTitle)
                                  _headingRow(context, box.maxWidth)
                                else
                                  Row(children: [
                                    if (MediaQuery.textScalerOf(context)
                                            .scale(14) <=
                                        21) ...[
                                      if (headerIcon == null)
                                        const VendorParcelMark(
                                            color: Colors.white, size: 34)
                                      else
                                        Icon(headerIcon,
                                            color: Colors.white, size: 34),
                                      const SizedBox(width: 12)
                                    ],
                                    Expanded(
                                        child: Semantics(
                                            header: true,
                                            child: Text(title!,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .headlineSmall
                                                    ?.copyWith(
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.w800)))),
                                    if (action != null &&
                                        !_separateAction(
                                            context, box.maxWidth)) ...[
                                      const SizedBox(width: 10),
                                      if (singleLineAction)
                                        action!
                                      else
                                        Flexible(child: action!)
                                    ],
                                  ]),
                                if (action != null &&
                                    !actionBesideTitle &&
                                    _separateAction(context, box.maxWidth))
                                  Align(
                                      alignment: Alignment.centerLeft,
                                      child: singleLineAction &&
                                              _actionWidth(context) >
                                                  box.maxWidth - 32
                                          ? SingleChildScrollView(
                                              scrollDirection: Axis.horizontal,
                                              child: action!)
                                          : action!),
                                if (!compactTitleBanner &&
                                    subtitle != null &&
                                    (!largeText || box.maxHeight >= 500) &&
                                    MediaQuery.viewInsetsOf(context).bottom ==
                                        0)
                                  Text(subtitle!,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(color: Colors.white)),
                              ])),
                      Expanded(
                          child: Container(
                              decoration: const BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(24))),
                              child: pageBody)),
                    ])));
    return Theme(
        data: Theme.of(context).copyWith(
            scaffoldBackgroundColor: vendorPaper,
            inputDecorationTheme: Theme.of(context)
                .inputDecorationTheme
                .copyWith(
                    prefixIconColor: vendorOrange, suffixIconColor: vendorInk),
            appBarTheme: Theme.of(context)
                .appBarTheme
                .copyWith(shape: const RoundedRectangleBorder())),
        child: SbScaffold(
            drawer: drawer,
            appBar: AppBar(
                leading: leading,
                toolbarHeight: 72,
                backgroundColor: Colors.white,
                foregroundColor: vendorOrange,
                title: SupplyBrand(
                    supply: l.refSupply,
                    biz: l.refBiz,
                    tagline: brandTagline ?? l.refVendorPartner),
                actions: [
                  ...appBarActions,
                  SbIconButton(
                      icon: Icons.notifications_none_outlined,
                      semanticLabel: l.routeNotifications,
                      onPressed: () =>
                          const CommonRoute(CommonPage.notifications)
                              .push<void>(context)),
                  if (MediaQuery.sizeOf(context).width >= 360 &&
                      MediaQuery.textScalerOf(context).scale(14) <= 21)
                    SbIconButton(
                        icon: Icons.headset_mic_outlined,
                        semanticLabel: l.dashHelp,
                        onPressed: () => context.push('/account/help')),
                ]),
            body: SafeArea(child: content)));
  }
}

/// Reference cube glyph, drawn locally in the existing outlined icon style.
class VendorParcelMark extends StatelessWidget {
  const VendorParcelMark(
      {this.color = vendorOrange, this.size = 24, super.key});
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
      child: SizedBox.square(
          dimension: size, child: CustomPaint(painter: _ParcelPainter(color))));
}

class _ParcelPainter extends CustomPainter {
  const _ParcelPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
        Path()
          ..moveTo(3, 6)
          ..lineTo(12, 1.5)
          ..lineTo(21, 6)
          ..lineTo(21, 17)
          ..lineTo(12, 22)
          ..lineTo(3, 17)
          ..close(),
        paint);
    canvas.drawPath(
        Path()
          ..moveTo(3, 6)
          ..lineTo(12, 11)
          ..lineTo(21, 6)
          ..moveTo(12, 11)
          ..lineTo(12, 22),
        paint);
  }

  @override
  bool shouldRepaint(_ParcelPainter old) => old.color != color;
}

class VendorAction extends StatelessWidget {
  const VendorAction(
      {required this.label,
      required this.onPressed,
      this.icon,
      this.outline = false,
      this.danger = false,
      this.inline = false,
      super.key});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool outline, danger, inline;
  @override
  Widget build(BuildContext context) {
    final color = danger ? SbColors.error : SbColors.primaryStrong;
    final style = ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 14, vertical: 10)),
        shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
        textStyle: WidgetStatePropertyAll(Theme.of(context)
            .textTheme
            .labelLarge
            ?.copyWith(fontWeight: FontWeight.w700)));
    final content = inline
        ? Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 8)
            ],
            Text(label, softWrap: false, maxLines: 1),
          ])
        : Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
                if (icon != null) Icon(icon, size: 20),
                Text(label, textAlign: TextAlign.center)
              ]);
    return outline
        ? OutlinedButton(
            onPressed: onPressed,
            style: style.copyWith(
                foregroundColor: WidgetStatePropertyAll(color),
                backgroundColor: const WidgetStatePropertyAll(Colors.white),
                side: WidgetStatePropertyAll(BorderSide(color: color))),
            child: content)
        : FilledButton(
            onPressed: onPressed,
            style: style.copyWith(
                backgroundColor: WidgetStateProperty.resolveWith((states) =>
                    states.contains(WidgetState.disabled) ? null : color),
                foregroundColor: const WidgetStatePropertyAll(Colors.white)),
            child: content);
  }
}

class VendorFilterTabs extends StatelessWidget {
  const VendorFilterTabs(
      {required this.label,
      required this.value,
      required this.options,
      required this.counts,
      required this.onChanged,
      super.key});
  final String label, value;
  final Map<String, String> options;
  final Map<String, int> counts;
  final ValueChanged<String?> onChanged;
  @override
  Widget build(BuildContext context) => Semantics(
      label: label,
      child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(spacing: 8, children: [
            for (final entry in options.entries)
              ChoiceChip(
                  label: Text('${entry.value} (${counts[entry.key] ?? 0})'),
                  selected: entry.key == value,
                  showCheckmark: false,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  selectedColor: SbColors.primaryStrong,
                  backgroundColor: Colors.white,
                  labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: entry.key == value ? Colors.white : vendorInk),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: SbColors.outline)),
                  onSelected: (_) => onChanged(entry.key)),
          ])));
}

class VendorSummaryGrid extends StatelessWidget {
  const VendorSummaryGrid(
      {required this.children, this.singleRow = false, super.key});
  final List<Widget> children;
  final bool singleRow;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        if (singleRow) {
          final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
          final width =
              (box.maxWidth - (children.length - 1) * 8) / children.length;
          final cardWidth = scale > 1.5 ? math.max(128.0, width) : width;
          final strip = IntrinsicHeight(
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                for (final child in children)
                  SizedBox(width: cardWidth, child: child)
              ]));
          return scale > 1.5
              ? NotificationListener<ScrollNotification>(
                  onNotification: (notice) =>
                      notice.metrics.axis == Axis.horizontal,
                  child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal, child: strip))
              : strip;
        }
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final columns =
            ((box.maxWidth + 8) / (82 * scale + 8)).floor().clamp(1, 4);
        return Wrap(spacing: 8, runSpacing: 8, children: [
          for (final child in children)
            SizedBox(
                width: (box.maxWidth - (columns - 1) * 8) / columns,
                child: child)
        ]);
      });
}

class VendorStatistic extends StatelessWidget {
  const VendorStatistic(
      {required this.label,
      required this.value,
      required this.icon,
      this.onTap,
      this.hint,
      this.iconColor = vendorOrange,
      this.fitValue = false,
      super.key});
  final String label, value;
  final IconData icon;
  final VoidCallback? onTap;
  final String? hint;
  final Color iconColor;
  final bool fitValue;
  @override
  Widget build(BuildContext context) => Semantics(
      label: '$label: $value',
      hint: hint,
      button: onTap != null,
      onTap: onTap,
      child: ExcludeSemantics(
          child: Card(
              margin: fitValue ? EdgeInsets.zero : null,
              child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: fitValue ? 2 : 6, vertical: 12),
                      child: Column(spacing: 5, children: [
                        Icon(icon, color: iconColor, size: fitValue ? 24 : 28),
                        if (fitValue)
                          FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(value,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(fontSize: 22)))
                        else
                          LayoutBuilder(
                              builder: (context, box) => Text(value,
                                  textAlign: TextAlign.center,
                                  softWrap: true,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                          fontSize: math.min(
                                              22,
                                              math.max(
                                                  12,
                                                  box.maxWidth *
                                                      1.5 /
                                                      value.length))))),
                        Text(label,
                            textAlign: TextAlign.center,
                            style: fitValue
                                ? Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600)
                                : Theme.of(context).textTheme.bodySmall),
                      ]))))));
}

class VendorCardAction extends StatelessWidget {
  const VendorCardAction(
      {required this.label,
      required this.icon,
      required this.onPressed,
      this.danger = false,
      super.key});
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool danger;
  @override
  Widget build(BuildContext context) => TextButton(
      style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(vertical: 4),
          foregroundColor: danger ? SbColors.error : vendorInk),
      onPressed: onPressed,
      child: SizedBox(
          width: math.min(
              120, 44 * MediaQuery.textScalerOf(context).scale(14) / 14),
          child: Column(mainAxisSize: MainAxisSize.min, spacing: 3, children: [
            ExcludeSemantics(child: Icon(icon, size: 23)),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11)),
          ])));
}

class VendorProductCard extends StatelessWidget {
  const VendorProductCard(
      {required this.photo,
      required this.title,
      required this.details,
      required this.price,
      required this.stock,
      required this.status,
      required this.actions,
      super.key});
  final Widget photo, title, details, price, stock, status;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        if (box.maxWidth >= 310 &&
            MediaQuery.textScalerOf(context).scale(14) <= 17) {
          return Row(children: [
            photo,
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 4,
                    children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 4,
                            children: [title, details])),
                    const SizedBox(width: 6),
                    status
                  ]),
                  Row(children: [
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 4,
                            children: [price, stock])),
                    SizedBox(
                        width: 144,
                        child: Wrap(
                            alignment: WrapAlignment.end, children: actions))
                  ]),
                ]))
          ]);
        }
        return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                photo,
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [title, details, price]))
              ]),
              stock,
              status,
              Wrap(alignment: WrapAlignment.end, children: actions),
            ]);
      });
}

class VendorPromotion extends StatelessWidget {
  const VendorPromotion(
      {required this.title,
      required this.description,
      required this.art,
      super.key});
  final String title, description;
  final Widget art;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(colors: [
            Color(0xFFFFE6D3),
            Color(0xFFFFF5EC),
            Color(0xFFFFC79E)
          ])),
      child: LayoutBuilder(
          builder: (context, box) => Row(children: [
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8,
                        children: [
                      Text(title,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontStyle: FontStyle.italic)),
                      Text(description,
                          style: Theme.of(context).textTheme.bodySmall),
                    ])),
                if (box.maxWidth >= 300 &&
                    MediaQuery.textScalerOf(context).scale(14) <= 21)
                  SizedBox(width: box.maxWidth * .38, height: 112, child: art),
              ])));
}

class VendorBusinessHero extends StatelessWidget {
  const VendorBusinessHero(
      {required this.name,
      required this.city,
      required this.greeting,
      required this.verifiedLabel,
      required this.art,
      required this.subtitle,
      required this.supplier,
      this.photo,
      required this.onProfile,
      super.key});
  final String name, city, greeting, verifiedLabel, subtitle, supplier;
  final Widget art;
  final Widget? photo;
  final VoidCallback onProfile;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
              colors: [Color(0xFFFFF4EB), Color(0xFFFFDDC4)])),
      child: LayoutBuilder(
          builder: (context, box) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [
                    Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          TextButton(
                              onPressed: onProfile,
                              style: TextButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: vendorInk,
                                  minimumSize: const Size(48, 48),
                                  shape: const StadiumBorder()),
                              child: Wrap(
                                  spacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    const VendorParcelMark(size: 22),
                                    Text(supplier),
                                    const Icon(Icons.expand_more, size: 18)
                                  ])),
                          if (verifiedLabel.isNotEmpty)
                            Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 7),
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20)),
                                child: Tooltip(
                                    message: verifiedLabel,
                                    child: Text(context.l10n.vendorVerified,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                                color: SbColors.success)))),
                        ]),
                    Row(children: [
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 4,
                              children: [
                            Text(greeting,
                                style: Theme.of(context).textTheme.bodyMedium),
                            Text(name,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(color: const Color(0xFF932700))),
                            Text(subtitle,
                                style: Theme.of(context).textTheme.bodySmall),
                            Text(city,
                                style: Theme.of(context).textTheme.bodySmall),
                          ])),
                      if (box.maxWidth >= 300 &&
                          MediaQuery.textScalerOf(context).scale(14) <= 21)
                        SizedBox(
                            width: box.maxWidth * .35,
                            height: 100,
                            child: photo ?? art),
                    ]),
                  ])));
}
