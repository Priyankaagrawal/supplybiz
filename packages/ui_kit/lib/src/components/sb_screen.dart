import 'package:flutter/material.dart';
import '../tokens/sb_tokens.dart';
import 'sb_controls.dart';

/// Common mobile frame and creation-action placement. Feature widgets own state.
class SbScaffold extends StatelessWidget {
  const SbScaffold(
      {this.appBar,
      this.body,
      this.backgroundColor,
      this.bottomNavigationBar,
      super.key});
  final PreferredSizeWidget? appBar;
  final Widget? body;
  final Color? backgroundColor;
  final Widget? bottomNavigationBar;
  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: backgroundColor,
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      body: body == null
          ? null
          : Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: SizedBox.expand(child: body))));
}

/// The mobile auth reference's circular illustration and centered introduction.
class SbEntryHero extends StatelessWidget {
  const SbEntryHero(
      {required this.icon,
      required this.title,
      required this.subtitle,
      super.key});
  final IconData icon;
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(children: [
        ExcludeSemantics(
            child: Container(
                width: 150,
                height: 150,
                decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                        colors: [SbColors.peach, SbColors.primaryContainer])),
                child: Icon(icon, size: 76, color: SbColors.onSurface))),
        const SizedBox(height: 16),
        Semantics(
            header: true,
            child: Text(title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium)),
        const SizedBox(height: 6),
        Text(subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: SbColors.onSurfaceVariant)),
      ]));
}

/// A finite form keeps fields mounted while scrolling, preserving validation.
class SbFormView extends StatelessWidget {
  const SbFormView(
      {required this.children,
      this.padding = const EdgeInsets.all(18),
      super.key});
  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
      padding: padding,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: children));
}

/// Mockup metric pairs expand to a single column at large text sizes.
class SbMetricGrid extends StatelessWidget {
  const SbMetricGrid({required this.children, super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final columns = MediaQuery.textScalerOf(context).scale(14) >= 24
            ? 1
            : box.maxWidth >= 700
                ? 4
                : 2;
        return Wrap(spacing: 10, runSpacing: 10, children: [
          for (final child in children)
            SizedBox(
                width: (box.maxWidth - 10 * (columns - 1)) / columns,
                child: child)
        ]);
      });
}

/// White, compact navigable rows used by both mockups' menus and directories.
class SbMenuRow extends StatelessWidget {
  const SbMenuRow(
      {required this.title,
      this.subtitle,
      this.icon = Icons.chevron_right,
      this.onTap,
      this.trailing,
      super.key});
  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback? onTap;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Card(
      child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
          leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: SbColors.peach,
                  borderRadius: BorderRadius.circular(13)),
              child: Icon(icon, size: 21, color: SbColors.onSurface)),
          title: Text(title, style: Theme.of(context).textTheme.titleSmall),
          subtitle: subtitle == null ? null : Text(subtitle!),
          trailing: trailing ??
              (onTap == null
                  ? null
                  : const Icon(Icons.chevron_right,
                      color: SbColors.primaryStrong)),
          onTap: onTap));
}

/// Spaced screen content; state widgets and callbacks are owned by the feature.
class SbListView extends StatelessWidget {
  const SbListView(
      {required this.children,
      this.physics,
      this.padding,
      this.controller,
      this.shrinkWrap = false,
      this.primary,
      this.scrollDirection = Axis.vertical,
      super.key});
  final List<Widget> children;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;
  final ScrollController? controller;
  final bool shrinkWrap;
  final bool? primary;
  final Axis scrollDirection;
  @override
  Widget build(BuildContext context) =>
      Form.maybeOf(context) != null && scrollDirection == Axis.vertical
          ? SingleChildScrollView(
              controller: controller,
              physics: physics,
              padding: padding,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: children))
          : ListView.separated(
              physics: physics,
              padding: padding,
              controller: controller,
              shrinkWrap: shrinkWrap,
              primary: primary,
              scrollDirection: scrollDirection,
              itemCount: children.length,
              separatorBuilder: (_, index) =>
                  children[index] is SizedBox || children[index + 1] is SizedBox
                      ? const SizedBox.shrink()
                      : SizedBox(
                          height: scrollDirection == Axis.vertical ? 12 : 0,
                          width: scrollDirection == Axis.horizontal ? 12 : 0),
              itemBuilder: (_, index) => children[index]);
}

/// The mockups' rounded coral header, with decorative circles kept out of semantics.
class SbAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SbAppBar(
      {required this.title,
      this.actions,
      this.leading,
      this.height = 80,
      super.key});
  final Widget title;
  final List<Widget>? actions;
  final Widget? leading;
  final double height;
  @override
  Size get preferredSize => Size.fromHeight(height);
  @override
  Widget build(BuildContext context) => AppBar(
        title: title,
        actions: actions,
        leading: leading,
        toolbarHeight: height,
        titleSpacing: 18,
        foregroundColor: SbColors.surface,
        backgroundColor: Colors.transparent,
        titleTextStyle: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: SbColors.surface, fontSize: 21, fontWeight: FontWeight.w800),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(30))),
        flexibleSpace: ClipRRect(
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(30)),
            child: Stack(fit: StackFit.expand, children: [
              const DecoratedBox(
                  decoration: BoxDecoration(gradient: SbColors.headerGradient)),
              Positioned(right: -40, top: -50, child: _circle(170, 0.06)),
              Positioned(left: -30, bottom: -60, child: _circle(120, 0.06)),
            ])),
      );
  Widget _circle(double size, double opacity) => ExcludeSemantics(
      child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: SbColors.surface.withValues(alpha: opacity))));
}

/// Explicit content grouping matching the mockups' white text/summary cards.
class SbPanel extends StatelessWidget {
  const SbPanel(
      {required this.children,
      this.title,
      this.color = SbColors.surface,
      this.padding = 14,
      this.gap = 8,
      super.key});
  final List<Widget> children;
  final String? title;
  final Color color;
  final double padding, gap;
  @override
  Widget build(BuildContext context) => Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(SbRadius.card),
          boxShadow: [
            BoxShadow(
                color: SbColors.onSurface.withValues(alpha: .06),
                blurRadius: 14,
                offset: const Offset(0, 4))
          ]),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            if (title != null)
              Semantics(
                  header: true,
                  child: Text(title!,
                      style: Theme.of(context).textTheme.titleMedium)),
            ...children,
          ]));
}

class SbHeroMetric extends StatelessWidget {
  const SbHeroMetric(
      {required this.label,
      required this.value,
      this.caption,
      this.onTap,
      super.key});
  final String label, value;
  final String? caption;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Material(
      color: SbColors.onSurface,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
          onTap: onTap,
          child: Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      colors: [SbColors.onSurface, Color(0xFF38505F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Text(label,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: SbColors.background,
                            fontWeight: FontWeight.w600)),
                    Text(value,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                                color: SbColors.surface,
                                fontSize: 32,
                                fontWeight: FontWeight.w700)),
                    if (caption != null)
                      Text(caption!,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: SbColors.background)),
                  ]))));
}

class SbQuickAction extends StatelessWidget {
  const SbQuickAction(
      {required this.label,
      required this.icon,
      required this.onPressed,
      this.tint = SbColors.primaryContainer,
      super.key});
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color tint;
  @override
  Widget build(BuildContext context) => SbButton(
      label: label,
      onPressed: onPressed,
      icon: icon,
      tint: tint,
      tile: true,
      size: SbButtonSize.medium);
}

class SbStatusPill extends StatelessWidget {
  const SbStatusPill({required this.label, required this.status, super.key});
  final String label, status;
  @override
  Widget build(BuildContext context) {
    final (foreground, background) = switch (status) {
      'DELIVERED' || 'ACTIVE' || 'VERIFIED' || 'PAID' || 'SETTLED' => (
          SbColors.success,
          SbColors.successContainer
        ),
      'CANCELLED' || 'REJECTED' || 'FAILED' || 'INACTIVE' => (
          SbColors.error,
          SbColors.errorContainer
        ),
      _ => (SbColors.primaryStrong, SbColors.metricTints[0]),
    };
    return Align(
        alignment: Alignment.centerLeft,
        child: DecoratedBox(
            decoration: BoxDecoration(
                color: background, borderRadius: BorderRadius.circular(10)),
            child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                child: Text(label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: foreground, fontWeight: FontWeight.w700)))));
  }
}

/// Product/customer summary row: pastel icon, wrapping copy and optional amount.
class SbSummaryRow extends StatelessWidget {
  const SbSummaryRow(
      {required this.title,
      this.subtitle,
      this.trailing,
      this.icon = Icons.receipt_long_outlined,
      this.tint = SbColors.neutralContainer,
      super.key});
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final IconData icon;
  final Color tint;
  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final inline = constraints.maxWidth >= 280 &&
            MediaQuery.textScalerOf(context).scale(14) <= 20;
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ExcludeSemantics(
              child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      color: tint, borderRadius: BorderRadius.circular(14)),
                  child: Icon(icon, color: SbColors.onSurface, size: 22))),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                if (subtitle != null)
                  Text(subtitle!,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: SbColors.onSurfaceVariant)),
                if (trailing != null && !inline)
                  Padding(
                      padding: const EdgeInsets.only(top: 6), child: trailing!),
              ])),
          if (trailing != null && inline)
            Padding(
                padding: const EdgeInsets.only(left: 8),
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 90),
                    child: trailing!)),
        ]);
      });
}

/// Consistent list spacing without forcing long lists to materialize their rows.
class SbOrderCard extends StatelessWidget {
  const SbOrderCard(
      {required this.number,
      required this.status,
      required this.statusLabel,
      required this.date,
      required this.amount,
      required this.openLabel,
      required this.onOpen,
      super.key});
  final String number, status, statusLabel, date, amount, openLabel;
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context) {
    final progress = switch (status) {
      'NEW' => .12,
      'ACCEPTED' => .35,
      'PREPARING' => .5,
      'OUT_FOR_DELIVERY' => .75,
      'DELIVERED' => 1.0,
      _ => 0.0,
    };
    return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: SbPanel(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: SbStatusPill(label: statusLabel, status: status)),
            const ExcludeSemantics(
                child:
                    Icon(Icons.delivery_dining, color: SbColors.primaryStrong)),
          ]),
          Text(number, style: Theme.of(context).textTheme.titleMedium),
          Text(date,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: SbColors.onSurfaceVariant)),
          Align(
              alignment: AlignmentDirectional.centerStart,
              child: DecoratedBox(
                  decoration: BoxDecoration(
                      color: SbColors.primaryContainer,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      child: Text(amount,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const [
                                FontFeature.tabularFigures()
                              ]))))),
          ExcludeSemantics(
              child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 7,
                      backgroundColor: SbColors.neutralContainer,
                      color: status == 'DELIVERED'
                          ? SbColors.success
                          : SbColors.primary))),
          Align(
              alignment: Alignment.centerRight,
              child: SbButton(
                  label: openLabel,
                  onPressed: onOpen,
                  size: SbButtonSize.medium,
                  variant: SbButtonVariant.secondary)),
        ]));
  }
}
