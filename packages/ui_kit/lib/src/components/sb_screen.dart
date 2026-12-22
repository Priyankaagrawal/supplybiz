import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../tokens/sb_tokens.dart';
import 'sb_controls.dart';

/// Common mobile frame and creation-action placement. Feature widgets own state.
class SbScaffold extends StatelessWidget {
  const SbScaffold(
      {this.appBar,
      this.drawer,
      this.body,
      this.backgroundColor,
      this.bottomNavigationBar,
      super.key});
  final PreferredSizeWidget? appBar;
  final Widget? drawer;
  final Widget? body;
  final Color? backgroundColor;
  final Widget? bottomNavigationBar;
  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: backgroundColor,
      appBar: appBar,
      drawer: drawer,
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
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(children: [
        ExcludeSemantics(
            child: Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                        colors: [SbColors.peach, SbColors.primaryContainer])),
                child: Icon(icon, size: 50, color: SbColors.onSurface))),
        const SizedBox(height: 8),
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
      this.padding = const EdgeInsets.all(SbSpacing.screen),
      super.key});
  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => DecoratedBox(
      decoration: BoxDecoration(
          color: SbColors.surface, borderRadius: BorderRadius.circular(24)),
      child: SingleChildScrollView(
          padding: padding,
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: SbSpacing.listGap,
              children: children)));
}

/// Mockup metric pairs expand to a single column at large text sizes.
class SbMetricGrid extends StatelessWidget {
  const SbMetricGrid({required this.children, super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        const gap = SbSpacing.listGap;
        final columns = ((box.maxWidth + gap) / (136 * scale + gap))
            .floor()
            .clamp(1, math.max(1, math.min(4, children.length)));
        return Wrap(spacing: gap, runSpacing: gap, children: [
          for (final child in children)
            SizedBox(
                width: (box.maxWidth - gap * (columns - 1)) / columns,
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
              const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          leading: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                  color: SbColors.primaryContainer,
                  borderRadius: BorderRadius.circular(13)),
              child: Icon(icon, size: 21, color: SbColors.primaryStrong)),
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
      this.spacing = SbSpacing.listGap,
      super.key});
  final List<Widget> children;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;
  final ScrollController? controller;
  final bool shrinkWrap;
  final bool? primary;
  final Axis scrollDirection;
  final double spacing;
  @override
  Widget build(BuildContext context) =>
      Form.maybeOf(context) != null && scrollDirection == Axis.vertical
          ? SingleChildScrollView(
              controller: controller,
              physics: physics,
              padding: padding,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: spacing,
                  children: children))
          : ListView.separated(
              physics: physics,
              padding: padding,
              controller: controller,
              shrinkWrap: shrinkWrap,
              primary: primary,
              scrollDirection: scrollDirection,
              itemCount: children.length,
              separatorBuilder: (_, index) => children[index] is SizedBox ||
                      children[index + 1] is SizedBox
                  ? const SizedBox.shrink()
                  : SizedBox(
                      height: scrollDirection == Axis.vertical ? spacing : 0,
                      width: scrollDirection == Axis.horizontal ? spacing : 0),
              itemBuilder: (_, index) => children[index]);
}

/// Shared orange section header; feature actions and navigation stay unchanged.
class SbAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SbAppBar(
      {required this.title,
      this.actions,
      this.leading,
      this.height = 64,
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
        titleSpacing: 12,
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
            ])),
      );
}

/// Explicit content grouping matching the mockups' white text/summary cards.
class SbPanel extends StatelessWidget {
  const SbPanel(
      {required this.children,
      this.title,
      this.color = SbColors.surface,
      this.padding = SbSpacing.card,
      this.gap = 4,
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
          border: Border.all(
              color: SbColors.outline.withValues(alpha: .65), width: .75),
          borderRadius: BorderRadius.circular(SbRadius.card),
          boxShadow: [
            BoxShadow(
                color: SbColors.onSurface.withValues(alpha: .06),
                blurRadius: 12,
                offset: const Offset(0, 3))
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
              padding: const EdgeInsets.all(SbSpacing.card),
              decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      colors: [SbColors.onSurface, Color(0xFF38505F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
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
                                fontSize: 28,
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
      tileHorizontal: _QuickActionLayout.maybeOf(context)?.horizontal ?? false,
      size: SbButtonSize.medium);
}

/// Choose columns from the actual labels and user's font scale, rather than
/// forcing words into four narrow cells. Multiword category labels may wrap;
/// each complete word still receives enough space.
class SbQuickActionGrid extends StatelessWidget {
  const SbQuickActionGrid(
      {required this.actions,
      this.maxColumns = 4,
      this.labelLines = 1,
      super.key})
      : assert(maxColumns > 0 && labelLines > 0);
  final List<SbQuickAction> actions;
  final int maxColumns, labelLines;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final style = Theme.of(context)
            .textTheme
            .labelMedium
            ?.copyWith(fontWeight: FontWeight.w700);
        double widthOf(String label) {
          final painter = TextPainter(
              text: TextSpan(text: label, style: style),
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
              maxLines: 1)
            ..layout();
          final width = painter.width;
          painter.dispose();
          return width;
        }

        var minimum = 88.0;
        for (final action in actions) {
          minimum = math.max(minimum, widthOf(action.label) / labelLines + 12);
          for (final word in action.label.split(RegExp(r'\s+|—'))) {
            minimum = math.max(minimum, widthOf(word) + 12);
          }
        }
        final columns =
            ((box.maxWidth + 8) / (minimum + 8)).floor().clamp(1, maxColumns);
        final width = (box.maxWidth - 8 * (columns - 1)) / columns;
        return _QuickActionLayout(
            horizontal: columns == 1,
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              for (final action in actions)
                SizedBox(width: width, child: action),
            ]));
      });
}

class _QuickActionLayout extends InheritedWidget {
  const _QuickActionLayout({required this.horizontal, required super.child});
  final bool horizontal;
  static _QuickActionLayout? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_QuickActionLayout>();
  @override
  bool updateShouldNotify(_QuickActionLayout oldWidget) =>
      horizontal != oldWidget.horizontal;
}

class SbStatusPill extends StatelessWidget {
  const SbStatusPill({required this.label, required this.status, super.key});
  final String label, status;
  @override
  Widget build(BuildContext context) {
    final (foreground, background, icon) = switch (status) {
      'DELIVERED' || 'ACTIVE' || 'VERIFIED' || 'PAID' || 'SETTLED' => (
          SbColors.success,
          SbColors.successContainer,
          Icons.check_circle_outline_rounded
        ),
      'CANCELLED' || 'REJECTED' || 'FAILED' || 'INACTIVE' => (
          SbColors.error,
          SbColors.errorContainer,
          Icons.cancel_outlined
        ),
      'OUT_FOR_DELIVERY' || 'SCHEDULED' => (
          SbColors.info,
          SbColors.infoContainer,
          Icons.local_shipping_outlined
        ),
      'ACCEPTED' => (
          SbColors.info,
          SbColors.infoContainer,
          Icons.task_alt_rounded
        ),
      'PREPARING' => (
          SbColors.info,
          SbColors.infoContainer,
          Icons.inventory_2_outlined
        ),
      'PAUSED' => (
          SbColors.onSurfaceVariant,
          SbColors.neutralContainer,
          Icons.pause_circle_outline
        ),
      _ => (
          SbColors.warning,
          SbColors.warningContainer,
          Icons.schedule_rounded
        ),
    };
    return Align(
        widthFactor: 1,
        alignment: Alignment.centerLeft,
        child: DecoratedBox(
            decoration: BoxDecoration(
                color: background, borderRadius: BorderRadius.circular(10)),
            child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: Wrap(
                    spacing: 5,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ExcludeSemantics(
                          child: Icon(icon, size: 17, color: foreground)),
                      Text(label,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                  color: foreground,
                                  fontWeight: FontWeight.w700))
                    ]))));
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
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                      color: tint, borderRadius: BorderRadius.circular(14)),
                  child: Icon(icon, color: SbColors.onSurface, size: 22))),
          const SizedBox(width: 8),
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
    return SbPanel(padding: SbSpacing.card, gap: 4, children: [
      SbAdaptiveRow(
          content:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(number, style: Theme.of(context).textTheme.titleMedium),
            Text(date,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: SbColors.onSurfaceVariant)),
          ]),
          trailing: SbStatusPill(label: statusLabel, status: status)),
      SbAdaptiveRow(
          content: Align(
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
          trailing: TextButton(
              style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  textStyle: Theme.of(context).textTheme.labelMedium),
              onPressed: onOpen,
              child: Text(openLabel))),
      ExcludeSemantics(
          child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 3,
                  backgroundColor: SbColors.neutralContainer,
                  color: status == 'DELIVERED'
                      ? SbColors.success
                      : SbColors.primary))),
    ]);
  }
}

/// Related information/action stays inline without clipping long text or money.
class SbAdaptiveRow extends StatelessWidget {
  const SbAdaptiveRow(
      {required this.content, required this.trailing, super.key});
  final Widget content, trailing;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        if (box.maxWidth < 300 ||
            MediaQuery.textScalerOf(context).scale(14) > 21) {
          return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [content, trailing]);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Expanded(child: content),
          const SizedBox(width: 8),
          ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth * .5),
              child: trailing),
        ]);
      });
}

/// Repeated list records need a compact surface, not a separate action section.
class SbCompactCard extends StatelessWidget {
  const SbCompactCard(
      {required this.content, required this.actions, super.key});
  final Widget content, actions;
  @override
  Widget build(BuildContext context) => SbPanel(
      padding: SbSpacing.card,
      gap: 4,
      children: [SbAdaptiveRow(content: content, trailing: actions)]);
}

/// Related noninteractive details wrap together without separate vertical rows.
class SbMetadata extends StatelessWidget {
  const SbMetadata({required this.children, super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Wrap(
      spacing: 8,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children);
}
