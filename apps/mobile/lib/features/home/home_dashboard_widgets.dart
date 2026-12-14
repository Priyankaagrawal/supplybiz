// S-C-01: Customer reference design, with live features and adaptive text.
import 'package:flutter/material.dart';

const dashboardOrange = Color(0xFFD84309);
const dashboardPeach = Color(0xFFFFF0E6);

class DashboardBrand extends StatelessWidget {
  const DashboardBrand({required this.title, required this.tagline, super.key});
  final String title, tagline;
  @override
  Widget build(BuildContext context) => Row(children: [
        const ExcludeSemantics(
            child: Icon(Icons.shopping_bag_outlined,
                size: 36, color: dashboardOrange)),
        const SizedBox(width: 6),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.7)),
          Text(tagline, style: Theme.of(context).textTheme.labelSmall),
        ])),
      ]);
}

class DashboardBanner extends StatelessWidget {
  const DashboardBanner(
      {required this.title,
      required this.subtitle,
      required this.icon,
      this.eyebrow,
      this.action,
      this.onPressed,
      super.key});
  final String title, subtitle;
  final String? eyebrow, action;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final showArt = box.maxWidth >= 340 &&
            MediaQuery.textScalerOf(context).scale(16) <= 24;
        return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFFF2E8), Color(0xFFFFD5AF)])),
            child: Row(children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    if (eyebrow != null) ...[
                      Text(eyebrow!),
                      const SizedBox(height: 4),
                    ],
                    Text(title,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF622308))),
                    const SizedBox(height: 6),
                    Text(subtitle),
                    if (action != null) ...[
                      const SizedBox(height: 12),
                      FilledButton(
                          style: FilledButton.styleFrom(
                              backgroundColor: dashboardOrange,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(48, 48)),
                          onPressed: onPressed,
                          child: Text(action!)),
                    ],
                  ])),
              if (showArt) ...[
                const SizedBox(width: 12),
                ExcludeSemantics(
                    child: SizedBox(
                        width: 96,
                        height: 114,
                        child: Stack(alignment: Alignment.center, children: [
                          Container(
                              width: 92,
                              height: 92,
                              decoration: const BoxDecoration(
                                  color: Color(0xFFFFE9C3),
                                  shape: BoxShape.circle)),
                          Positioned(
                              top: 0,
                              right: 0,
                              child: Icon(Icons.eco_rounded,
                                  size: 40, color: Colors.green.shade700)),
                          Positioned(
                              top: 2,
                              left: 0,
                              child: Icon(Icons.local_drink_rounded,
                                  size: 42, color: Colors.lightBlue.shade700)),
                          Positioned(
                              bottom: 6,
                              child:
                                  Icon(icon, size: 80, color: dashboardOrange)),
                        ]))),
              ],
            ]));
      });
}

/// Intrinsic-height rows avoid clipped category names at 200% text scale.
class DashboardTileGrid extends StatelessWidget {
  const DashboardTileGrid({required this.children, super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final large = MediaQuery.textScalerOf(context).scale(14) > 21;
        final columns = large
            ? 2
            : box.maxWidth >= 340
                ? 4
                : 3;
        final width = (box.maxWidth - (columns - 1) * 10) / columns;
        return Column(spacing: 10, children: [
          for (var start = 0; start < children.length; start += columns)
            IntrinsicHeight(
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10,
                    children: [
                  for (var i = start;
                      i < start + columns && i < children.length;
                      i++)
                    SizedBox(width: width, child: children[i]),
                ])),
        ]);
      });
}

class DashboardTile extends StatelessWidget {
  const DashboardTile(
      {required this.icon,
      required this.label,
      this.onPressed,
      this.tint = dashboardPeach,
      super.key});
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color tint;
  @override
  Widget build(BuildContext context) => Material(
      color: onPressed == null ? const Color(0xFFF4F3F1) : tint,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
          onTap: onPressed,
          child: Semantics(
              button: true,
              enabled: onPressed != null,
              child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ExcludeSemantics(
                            child: Icon(icon,
                                size: 38,
                                color: onPressed == null
                                    ? Colors.grey
                                    : dashboardOrange)),
                        const SizedBox(height: 10),
                        Text(label,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(fontWeight: FontWeight.w700)),
                      ])))));
}

class DashboardSectionTitle extends StatelessWidget {
  const DashboardSectionTitle({required this.title, super.key});
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Semantics(
          header: true,
          child: Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800))));
}
