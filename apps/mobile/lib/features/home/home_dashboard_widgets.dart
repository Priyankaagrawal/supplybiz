// S-C-01 / T-198. Screenshot-specific visuals; business callbacks are supplied.
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/widgets/reference_presentation.dart';

const dashboardOrange = SbColors.primaryStrong;
const dashboardPeach = SbColors.primaryContainer;
const dashboardInk = SbColors.onSurface;
double dashboardUnit(BuildContext context) =>
    (MediaQuery.sizeOf(context).width.clamp(0, 760) - 24).clamp(320, 736) / 366;
TextStyle dashboardType(double size,
        {FontWeight weight = FontWeight.w500,
        Color color = dashboardInk,
        bool italic = false}) =>
    TextStyle(
        inherit: false,
        fontFamily: 'NotoSans',
        package: 'ui_kit',
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: 1.12,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal);

class SupplyBrand extends StatelessWidget {
  const SupplyBrand(
      {required this.supply,
      required this.biz,
      required this.tagline,
      this.reference = false,
      this.white = false,
      super.key});
  final String supply, biz, tagline;
  final bool reference, white;
  @override
  Widget build(BuildContext context) => Row(children: [
        ExcludeSemantics(
            child: SizedBox(
                width: 42,
                height: 40,
                child: CustomPaint(painter: _BagMark(white: white)))),
        const SizedBox(width: 3),
        Expanded(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text.rich(
                  TextSpan(children: [
                    TextSpan(text: supply),
                    TextSpan(
                        text: biz,
                        style: TextStyle(color: white ? Colors.white : reference ? const Color(0xFFFF5A00) : dashboardOrange))
                  ]),
                  maxLines: reference ? 1 : null,
                  overflow: reference ? TextOverflow.ellipsis : TextOverflow.clip,
                  style: reference ? TextStyle(fontFamily: 'Manrope', package: 'ui_kit',
                      fontSize: white ? 25 : 23, letterSpacing: -1.15, height: 1.1,
                      fontWeight: FontWeight.w800, color: white ? Colors.white : const Color(0xFF111324))
                      : dashboardType(21, weight: FontWeight.w900).copyWith(letterSpacing: -.9)),
              Text(tagline, maxLines: reference ? 2 : null,
                  overflow: reference ? TextOverflow.ellipsis : TextOverflow.clip,
                  style: reference ? TextStyle(fontFamily: 'Manrope', package: 'ui_kit',
                  fontSize: white ? 12 : 10, height: 1.5, fontWeight: FontWeight.w700,
                  color: white ? Colors.white : const Color(0xFF111324)) : dashboardType(10), softWrap: true),
            ])),
      ]);
}

class _BagMark extends CustomPainter {
  const _BagMark({this.white = false});
  final bool white;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 48);
    final p = Paint()
      ..color = white ? Colors.white : const Color(0xFFF47513)
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
        Path()
          ..moveTo(20, 15)
          ..lineTo(40, 15)
          ..lineTo(44, 43)
          ..lineTo(15, 43)
          ..close(),
        p);
    canvas.drawPath(
        Path()
          ..moveTo(25, 15)
          ..lineTo(25, 9)
          ..cubicTo(25, 1, 35, 1, 35, 9)
          ..lineTo(35, 15),
        p);
    canvas.drawLine(const Offset(8, 20), const Offset(22, 20), p);
    canvas.drawLine(const Offset(3, 27), const Offset(18, 27), p);
    canvas.drawLine(const Offset(8, 34), const Offset(20, 34), p);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BagMark oldDelegate) => white != oldDelegate.white;
}

/// One packaged atlas, cropped at paint time; no generic icon substitutions.
class ReferenceArt extends StatelessWidget {
  const ReferenceArt(this.index,
      {this.width = 48, this.height = 44, super.key});
  final int index;
  final double width, height;
  static Future<ui.Image>? _decoded;

  /// Warm the packaged atlas before taking a page capture or showing a gallery.
  static Future<ui.Image> precache() => _decoded ??= _load();
  static Future<ui.Image> _load() async {
    final bytes = await rootBundle.load('assets/dashboard/products.png');
    final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    codec.dispose();
    return frame.image;
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
      child: SizedBox(
          width: width,
          height: height,
          child: FutureBuilder<ui.Image>(
              future: _decoded ??= _load(),
              builder: (context, snapshot) => snapshot.hasData
                  ? CustomPaint(painter: _ArtPainter(snapshot.data!, index))
                  : const SizedBox.shrink())));
}

class _ArtPainter extends CustomPainter {
  const _ArtPainter(this.image, this.index);
  final ui.Image image;
  final int index;
  static const bounds = [
    Rect.fromLTWH(63, 113, 267, 347),
    Rect.fromLTWH(413, 159, 323, 268),
    Rect.fromLTWH(846, 113, 226, 343),
    Rect.fromLTWH(1209, 114, 265, 337),
    Rect.fromLTWH(73, 613, 245, 286),
    Rect.fromLTWH(399, 622, 344, 275),
    Rect.fromLTWH(790, 621, 337, 275),
    Rect.fromLTWH(1167, 611, 334, 291)
  ];
  @override
  void paint(Canvas canvas, Size size) {
    final source = bounds[index];
    final fitted = applyBoxFit(BoxFit.contain, source.size, size);
    final destination =
        Alignment.center.inscribe(fitted.destination, Offset.zero & size);
    canvas.drawImageRect(image, source, destination,
        Paint()..filterQuality = FilterQuality.high);
  }

  @override
  bool shouldRepaint(covariant _ArtPainter old) =>
      old.image != image || old.index != index;
}

class DashboardGreeting extends StatelessWidget {
  const DashboardGreeting(
      {required this.greeting,
      required this.name,
      required this.subtitle,
      required this.brand,
      super.key});
  final String greeting, name, subtitle, brand;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final unit = math.min(box.maxWidth / 366, 1.35),
            large = MediaQuery.textScalerOf(context).scale(12) > 18;
        final text = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(greeting, style: dashboardType(12 * unit)),
              const SizedBox(height: 2),
              Row(children: [
                Flexible(
                    child: Text(name,
                        style: dashboardType(18 * unit,
                            weight: FontWeight.w900,
                            color: const Color(0xFF5A1C0E)))),
                SizedBox(width: 4 * unit),
                Icon(Icons.waving_hand,
                    color: const Color(0xFFFFC52E), size: 18 * unit),
              ]),
              const SizedBox(height: 2),
              Text(subtitle, style: dashboardType(11 * unit)),
            ]);
        final art = SizedBox(
            width: 112 * unit,
            height: 56 * unit,
            child: Stack(children: [
              ReferenceArt(7, width: 112 * unit, height: 56 * unit),
              Positioned(
                  bottom: 8 * unit,
                  left: 16 * unit,
                  right: 9 * unit,
                  child: Text(brand,
                      textAlign: TextAlign.center,
                      style: dashboardType(10.5 * unit,
                          weight: FontWeight.w800,
                          color: const Color(0xFF55200B)))),
            ]));
        return ClipRRect(
            borderRadius: BorderRadius.circular(15 * unit),
            child: CustomPaint(
                painter: const _GreetingWaves(),
                child: Padding(
                    padding: EdgeInsets.fromLTRB(
                        16 * unit, 4 * unit, 12 * unit, 4 * unit),
                    child: large
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                                text,
                                Align(
                                    alignment: Alignment.centerRight,
                                    child: art)
                              ])
                        : Row(children: [
                            Expanded(child: text),
                            const SizedBox(width: 4),
                            art
                          ]))));
      });
}

class _GreetingWaves extends CustomPainter {
  const _GreetingWaves();
  @override
  void paint(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFFFEBDC));
    c.drawPath(
        Path()
          ..moveTo(0, s.height * .58)
          ..cubicTo(s.width * .15, s.height * 1.4, s.width * .35,
              s.height * .37, s.width * .53, s.height * .73)
          ..cubicTo(s.width * .7, s.height * 1.3, s.width * .9, s.height * .9,
              s.width, s.height * .3)
          ..lineTo(s.width, s.height)
          ..lineTo(0, s.height)
          ..close(),
        Paint()..color = const Color(0xFFFFCEAA));
    c.drawPath(
        Path()
          ..moveTo(0, s.height * .8)
          ..cubicTo(s.width * .22, s.height * 1.35, s.width * .42,
              s.height * .58, s.width * .6, s.height * .88)
          ..cubicTo(s.width * .82, s.height * 1.25, s.width * .95,
              s.height * .88, s.width, s.height * .68)
          ..lineTo(s.width, s.height)
          ..lineTo(0, s.height)
          ..close(),
        Paint()..color = const Color(0xFFFFB97F));
  }

  @override
  bool shouldRepaint(covariant _GreetingWaves old) => false;
}

class ReferenceGrid extends StatelessWidget {
  const ReferenceGrid(
      {required this.children, this.normalColumns = 4, super.key});
  final List<Widget> children;
  final int normalColumns;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final columns =
            MediaQuery.textScalerOf(context).scale(12) > 18 ? 2 : normalColumns;
        final gap = 8.0, width = (box.maxWidth - gap * (columns - 1)) / columns;
        return Column(spacing: gap, children: [
          for (var start = 0; start < children.length; start += columns)
            IntrinsicHeight(
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: gap,
                    children: [
                  for (var i = start;
                      i < math.min(start + columns, children.length);
                      i++)
                    SizedBox(width: width, child: children[i])
                ]))
        ]);
      });
}

class DashboardCategoryTile extends StatelessWidget {
  const DashboardCategoryTile(
      {required this.label,
      required this.art,
      required this.onPressed,
      required this.available,
      required this.semanticLabel,
      super.key});
  final String label, semanticLabel;
  final int art;
  final VoidCallback onPressed;
  final bool available;
  @override
  Widget build(BuildContext context) {
    final u = math.min(dashboardUnit(context), 1.35);
    return Semantics(
        button: true,
        label: semanticLabel,
        excludeSemantics: true,
        child: Material(
            color: dashboardPeach,
            borderRadius: BorderRadius.circular(13 * u),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
                onTap: onPressed,
                child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: 4 * u, vertical: 5 * u),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (art == 2)
                            SizedBox(
                                width: 54 * u,
                                height: 34 * u,
                                child: const ReferenceWaterArt(single: true))
                          else if (art < 7)
                            ReferenceArt(art, width: 54 * u, height: 34 * u)
                          else
                            Icon(Icons.grid_view_rounded,
                                size: 35 * u, color: dashboardOrange),
                          SizedBox(height: 2 * u),
                          ConstrainedBox(
                              constraints: BoxConstraints(minHeight: 23 * u),
                              child: Center(
                                  child: Text(
                                      art == 3 || art == 7
                                          ? label.replaceFirst(' ', '\n')
                                          : label,
                                      textAlign: TextAlign.center,
                                      style: dashboardType(11.5 * u,
                                          weight: FontWeight.w700)))),
                        ])))));
  }
}

class ReferencePromo extends StatelessWidget {
  const ReferencePromo(
      {required this.daily,
      required this.essentials,
      required this.oneApp,
      required this.steps,
      required this.action,
      required this.benefits,
      required this.onPressed,
      super.key});
  final String daily, essentials, oneApp, action;
  final List<String> benefits, steps;
  Widget _steps(double u) => Wrap(spacing: 5 * u, children: [
        for (final text in steps)
          Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.check, size: 9 * u, color: dashboardOrange),
            Text(text, style: dashboardType(8.4 * u)),
          ]),
      ]);
  final VoidCallback onPressed;
  Widget _title(double u) => Text.rich(
      TextSpan(children: [
        TextSpan(text: '$daily\n$essentials '),
        TextSpan(text: oneApp, style: const TextStyle(color: dashboardOrange))
      ]),
      style: dashboardType(16.5 * u,
          weight: FontWeight.w900,
          color: const Color(0xFF681D0E),
          italic: true));
  Widget _checks(double u) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6 * u,
          children: [
            for (final text in benefits)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.check_circle,
                    size: 11 * u, color: const Color(0xFFFA7025)),
                SizedBox(width: 3 * u),
                Expanded(child: Text(text, style: dashboardType(9 * u)))
              ])
          ]);
  double _checksHeight(BuildContext context, double u, double width) {
    var height = math.max(0, benefits.length - 1) * 6 * u;
    for (final value in benefits) {
      final p = TextPainter(
          text: TextSpan(text: value, style: dashboardType(9 * u)),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context))
        ..layout(maxWidth: math.max(1, width));
      height += math.max(11 * u, p.height);
      p.dispose();
    }
    return height;
  }

  Widget _button(double u) => Semantics(
      button: true,
      child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(24),
          child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 12 * u, vertical: 6 * u),
                      decoration: BoxDecoration(
                          color: const Color(0xFFE64800),
                          borderRadius: BorderRadius.circular(24)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Flexible(
                            child: Text(action,
                                style: dashboardType(11.5 * u,
                                    color: Colors.white))),
                        SizedBox(width: 4 * u),
                        Icon(Icons.arrow_forward_rounded,
                            size: 14 * u, color: Colors.white)
                      ]))))));
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final u = math.min(box.maxWidth / 366, 1.35),
            large = box.maxWidth < 340 ||
                MediaQuery.textScalerOf(context).scale(12) > 18 ||
                _checksHeight(context, u, box.maxWidth * .26 - 23 * u) > 73 * u;
        return ClipRRect(
            borderRadius: BorderRadius.circular(14 * u),
            child: ColoredBox(
                color: const Color(0xFFFFEEE3),
                child: large
                    ? Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _title(1),
                              const SizedBox(height: 6),
                              _steps(1),
                              Row(children: [
                                Expanded(child: _button(1)),
                                const SizedBox(width: 10),
                                Expanded(child: _checks(1))
                              ]),
                              Center(
                                  child: Image.asset(
                                      'assets/dashboard/shopper.png',
                                      height: 140,
                                      fit: BoxFit.contain,
                                      excludeFromSemantics: true)),
                            ]))
                    : SizedBox(
                        height: 99 * u,
                        child: Stack(children: [
                          Positioned(
                              left: 13 * u,
                              top: 8 * u,
                              width: box.maxWidth * .55,
                              child: _title(u)),
                          Positioned(
                              left: 13 * u,
                              top: 55 * u,
                              width: box.maxWidth * .49,
                              child: _steps(u)),
                          Positioned(
                              left: box.maxWidth * .44,
                              top: 0,
                              bottom: -5 * u,
                              width: box.maxWidth * .34,
                              child: Image.asset('assets/dashboard/shopper.png',
                                  fit: BoxFit.contain,
                                  alignment: Alignment.bottomCenter,
                                  excludeFromSemantics: true)),
                          Positioned(
                              left: 12 * u,
                              bottom: 4 * u,
                              width: 143 * u,
                              child: _button(u)),
                          Positioned(
                              left: box.maxWidth * .74,
                              right: 9 * u,
                              top: 17 * u,
                              bottom: 9 * u,
                              child: _checks(u)),
                        ]))));
      });
}

class ReferenceMetric extends StatelessWidget {
  const ReferenceMetric(
      {required this.icon,
      required this.label,
      required this.value,
      required this.tint,
      required this.iconColor,
      required this.onPressed,
      super.key});
  final IconData icon;
  final String label, value;
  final Color tint, iconColor;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final u = math.min(dashboardUnit(context), 1.35);
    return Material(
        color: tint,
        borderRadius: BorderRadius.circular(11 * u),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
            onTap: onPressed,
            child: Padding(
                padding: EdgeInsets.all(5 * u),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                          width: 22 * u,
                          height: 22 * u,
                          decoration: BoxDecoration(
                              color: iconColor,
                              borderRadius: BorderRadius.circular(8 * u)),
                          child: Icon(icon, color: Colors.white, size: 18 * u)),
                      SizedBox(height: 3 * u),
                      Text(value,
                          style:
                              dashboardType(15 * u, weight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                                child:
                                    Text(label, style: dashboardType(10 * u))),
                            Icon(Icons.chevron_right, size: 12 * u)
                          ]),
                    ]))));
  }
}

class ReferenceQuickAction extends StatelessWidget {
  const ReferenceQuickAction(
      {required this.icon,
      required this.label,
      required this.tint,
      required this.onPressed,
      super.key});
  final IconData icon;
  final String label;
  final Color tint;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final u = math.min(dashboardUnit(context), 1.35);
    return Material(
        color: tint,
        borderRadius: BorderRadius.circular(11 * u),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
            onTap: onPressed,
            child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: 4 * u, vertical: 5 * u),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon,
                              size: 25 * u, color: const Color(0xFFF06B20)),
                          SizedBox(height: 2 * u),
                          Text(label,
                              textAlign: TextAlign.center,
                              style: dashboardType(10.5 * u)),
                        ])))));
  }
}

class ReferenceSectionHeading extends StatelessWidget {
  const ReferenceSectionHeading(
      {required this.title,
      required this.action,
      required this.onPressed,
      super.key});
  final String title, action;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
            child: Semantics(
                header: true,
                child: Text(title,
                    style: dashboardType(14.5, weight: FontWeight.w800)))),
        TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
                minimumSize: const Size(48, 48), padding: EdgeInsets.zero),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(action, style: dashboardType(11, color: dashboardOrange)),
              const Icon(Icons.chevron_right, size: 17, color: dashboardOrange)
            ]))
      ]);
}
