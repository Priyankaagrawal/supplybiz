// T-228 / ADR-051. Presentation-only components for the approved remaining views.
import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import '../l10n/l10n.dart';
import 'package:go_router/go_router.dart';
import '../router/routes.dart';
import '../router/guards.dart';
import '../router/role_menu_drawer.dart';
import '../../features/home/home_dashboard_widgets.dart' show SupplyBrand;
import 'reference_presentation.dart' show ReferenceWaterArt;
import 'compact_sections.dart' show CompactDetailsHeader;
import '../../features/home/home_dashboard_widgets.dart' show ReferenceArt;
import '../../features/home/home_page.dart' show deliveryArt;

enum RemainingRole { vendor, customer, account }

const remainingOrange = Color(0xFFFF5900);
const remainingBorder = Color(0xFFE8E6EC);
const remainingPeach = Color(0xFFFFF3E9);
const remainingGradient = LinearGradient(
    colors: [Color(0xFFFF8500), Color(0xFFFF4A00)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight);

/// Keeps the caller's actions, footer, body and navigator; only the frame changes.
class RemainingReferencePage extends StatelessWidget {
  const RemainingReferencePage(
      {required this.body,
      this.appBar,
      this.icon = Icons.settings_outlined,
      this.role = RemainingRole.vendor,
      this.bottomNavigationBar,
      this.headerAction,
      this.title,
      this.subtitle,
      super.key});
  final Widget body;
  final SbAppBar? appBar;
  final IconData icon;
  final RemainingRole role;
  final Widget? bottomNavigationBar;
  final Widget? headerAction;
  final String? title, subtitle;

  @override
  Widget build(BuildContext context) {
    final content = bottomNavigationBar == null
        ? body
        : Column(children: [Expanded(child: body), bottomNavigationBar!]);
    final bar = appBar;
    final barTitle = bar?.title;
    final heading = title ?? (barTitle is Text ? barTitle.data : null) ?? '';
    final customer = role == RemainingRole.customer;
    final l = context.l10n;
    final frame = bar == null
        ? SbScaffold(backgroundColor: const Color(0xFFFFFDFB), body: content)
        : Scaffold(
            drawer: customer && !Navigator.of(context).canPop()
                ? const RoleMenuDrawer(role: AppRole.customer)
                : null,
            backgroundColor: const Color(0xFFFFFDFB),
            appBar: AppBar(
                leading: bar.leading,
                automaticallyImplyLeading: true,
                titleSpacing: Navigator.of(context).canPop() ? 0 : 14,
                toolbarHeight: MediaQuery.textScalerOf(context).scale(14) > 21
                    ? (customer ? 144 : 128)
                    : customer
                        ? 91
                        : 69,
                backgroundColor: customer ? Colors.transparent : Colors.white,
                foregroundColor: customer ? Colors.white : remainingOrange,
                surfaceTintColor: Colors.transparent,
                shape: customer
                    ? const RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.vertical(bottom: Radius.circular(23)))
                    : null,
                flexibleSpace: customer
                    ? const SizedBox.expand(
                        child: DecoratedBox(
                            decoration: BoxDecoration(
                                gradient: remainingGradient,
                                borderRadius: BorderRadius.vertical(
                                    bottom: Radius.circular(23)))))
                    : null,
                title: SupplyBrand(
                    supply: l.refSupply,
                    biz: l.refBiz,
                    tagline: customer
                        ? heading
                        : role == RemainingRole.account
                            ? l.remainingYourAccount
                            : l.refVendorPartner,
                    reference: true,
                    white: customer),
                actions: [
                  ...?bar.actions,
                  if (!(bar.actions ?? []).any((a) =>
                      a is IconButton && a.tooltip == l.routeNotifications))
                    IconButton(
                        tooltip: l.routeNotifications,
                        onPressed: () => context.push(
                            const CommonRoute(CommonPage.notifications)
                                .location),
                        icon: const Icon(Icons.notifications_none_outlined)),
                  if (!customer &&
                      MediaQuery.sizeOf(context).width >= 360 &&
                      MediaQuery.textScalerOf(context).scale(14) <= 21)
                    IconButton(
                        tooltip: l.dashHelp,
                        onPressed: () => context.push('/account/help'),
                        icon: const Icon(Icons.headset_mic_outlined)),
                  const SizedBox(width: 6),
                ]),
            body: Column(children: [
              if (!customer)
                Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 88),
                    padding: const EdgeInsets.fromLTRB(16, 17, 16, 18),
                    decoration: const BoxDecoration(
                        gradient: remainingGradient,
                        borderRadius:
                            BorderRadius.vertical(bottom: Radius.circular(23))),
                    child: Row(children: [
                      if (MediaQuery.textScalerOf(context).scale(14) <= 21) ...[
                        Icon(icon, color: Colors.white, size: 34),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              spacing: 5,
                              children: [
                            Semantics(
                                header: true,
                                child: Text(heading,
                                    style: const TextStyle(
                                        fontSize: 24,
                                        height: 1.15,
                                        letterSpacing: -.7,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white))),
                            if (subtitle != null)
                              Text(subtitle!,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      height: 1.4,
                                      color: Color(0xFFFFF9F1))),
                          ])),
                      if (headerAction != null) ...[
                        const SizedBox(width: 10),
                        Flexible(child: headerAction!)
                      ],
                    ])),
              Expanded(
                  child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 900),
                          child: content))),
            ]));
    return RemainingReferenceTheme(child: frame);
  }
}

class RemainingReferenceTheme extends StatelessWidget {
  const RemainingReferenceTheme({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), text = theme.textTheme;
    return Theme(
        data: theme.copyWith(
            scaffoldBackgroundColor: Colors.white,
            textTheme: text.copyWith(
                titleLarge: text.titleLarge?.copyWith(
                    letterSpacing: 0,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    height: 1.2),
                titleMedium: text.titleMedium?.copyWith(
                    letterSpacing: 0,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    height: 1.25),
                titleSmall: text.titleSmall?.copyWith(
                    letterSpacing: 0,
                    fontSize: 13,
                    fontWeight: FontWeight.w800),
                bodyLarge: text.bodyLarge
                    ?.copyWith(letterSpacing: 0, fontSize: 12, height: 1.4),
                bodyMedium: text.bodyMedium
                    ?.copyWith(letterSpacing: 0, fontSize: 12, height: 1.45),
                bodySmall: text.bodySmall
                    ?.copyWith(letterSpacing: 0, fontSize: 11, height: 1.45),
                labelMedium: text.labelMedium?.copyWith(
                    letterSpacing: 0,
                    fontSize: 11,
                    fontWeight: FontWeight.w800),
                labelLarge: text.labelLarge?.copyWith(
                    letterSpacing: 0,
                    fontSize: 12,
                    fontWeight: FontWeight.w800)),
            switchTheme: SwitchThemeData(
                thumbColor: const WidgetStatePropertyAll(Colors.white),
                trackOutlineColor:
                    const WidgetStatePropertyAll(Colors.transparent),
                trackColor: WidgetStateProperty.resolveWith((states) =>
                    states.contains(WidgetState.selected)
                        ? remainingOrange
                        : const Color(0xFFDBDCE2))),
            chipTheme:
                theme.chipTheme.copyWith(backgroundColor: Colors.white, selectedColor: remainingOrange, labelStyle: const TextStyle(fontFamily: 'Manrope', package: 'ui_kit', fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF393A49)), secondaryLabelStyle: const TextStyle(fontFamily: 'Manrope', package: 'ui_kit', fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white), showCheckmark: false, side: const BorderSide(color: remainingBorder), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22))),
            cardTheme: CardThemeData(color: Colors.white, surfaceTintColor: Colors.transparent, margin: EdgeInsets.zero, elevation: .6, shadowColor: const Color(0x16000000), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17), side: const BorderSide(color: remainingBorder))),
            inputDecorationTheme: theme.inputDecorationTheme.copyWith(filled: true, fillColor: Colors.white, prefixIconColor: remainingOrange, isDense: true, prefixIconConstraints: const BoxConstraints(minWidth: 36, minHeight: 46), suffixIconConstraints: const BoxConstraints(minWidth: 36, minHeight: 46), contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 13), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: remainingBorder)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: remainingBorder)))),
        child: SbButtonAppearance(gradient: remainingGradient, radius: 12, textSize: 13, accent: remainingOrange, child: child));
  }
}

class RemainingSection extends StatelessWidget {
  const RemainingSection(
      {required this.children,
      this.title,
      this.icon,
      this.details,
      this.trailing,
      this.tint = false,
      this.gap = 10,
      super.key});
  final List<Widget> children;
  final String? title;
  final IconData? icon;
  final List<Widget>? details;
  final Widget? trailing;
  final bool tint;
  final double gap;
  @override
  Widget build(BuildContext context) => Card(
      color: tint ? remainingPeach : Colors.white,
      child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: [
                if (title != null)
                  if (details != null)
                    CompactDetailsHeader(title: title!, details: details!)
                  else
                    RemainingHeading(
                        title: title!, icon: icon, trailing: trailing),
                ...children,
              ])));
}

class RemainingHeading extends StatelessWidget {
  const RemainingHeading(
      {required this.title, this.icon, this.trailing, super.key});
  final String title;
  final IconData? icon;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    final stack =
        trailing != null && MediaQuery.textScalerOf(context).scale(14) > 21;
    final heading = Row(children: [
      if (icon != null) ...[
        ExcludeSemantics(child: Icon(icon, color: remainingOrange, size: 23)),
        const SizedBox(width: 8),
      ],
      Expanded(
          child: Semantics(
              header: true,
              child:
                  Text(title, style: Theme.of(context).textTheme.titleMedium))),
      if (trailing != null && !stack) trailing!,
    ]);
    return stack
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [heading, trailing!])
        : heading;
  }
}

class RemainingFooter extends StatelessWidget {
  const RemainingFooter({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final action = child;
    final fullWidth = action is SbButton
        ? SbButton(
            key: action.key,
            label: action.label,
            onPressed: action.onPressed,
            variant: action.variant,
            size: SbButtonSize.large,
            loading: action.loading,
            icon: action.icon ?? Icons.check,
            tile: action.tile,
            tileHorizontal: action.tileHorizontal,
            tint: action.tint)
        : action is FilledButton && action.child is Text
            ? SbButton(
                label: (action.child as Text).data ?? '',
                onPressed: action.onPressed,
                icon: Icons.check,
                size: SbButtonSize.large)
            : action;
    return ColoredBox(
        color: Colors.white,
        child: SafeArea(
            top: false,
            child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                child: SizedBox(width: double.infinity, child: fullWidth))));
  }
}

/// Compact labelled metadata without changing or truncating the supplied value.
class RemainingFact extends StatelessWidget {
  const RemainingFact({required this.icon, required this.child, super.key});
  final IconData icon;
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ExcludeSemantics(child: Icon(icon, size: 19, color: remainingOrange)),
        const SizedBox(width: 8),
        Expanded(child: child),
      ]);
}

/// Preserves original localized names as tooltips and accessibility labels.
class RemainingIconAction extends StatelessWidget {
  const RemainingIconAction(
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
  Widget build(BuildContext context) => SizedBox.square(
      dimension: 48,
      child: IconButton(
          tooltip: label,
          onPressed: onPressed,
          style: IconButton.styleFrom(
              foregroundColor: danger ? SbColors.error : remainingOrange),
          icon: Icon(icon, size: 22)));
}

class RemainingMenu extends StatelessWidget {
  const RemainingMenu({required this.children, super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => RemainingSection(gap: 0, children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const Divider(height: 1, color: remainingBorder),
          if (children[i] case final SbMenuRow row)
            ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                leading: ExcludeSemantics(
                    child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                            color: remainingPeach,
                            borderRadius: BorderRadius.circular(11)),
                        child:
                            Icon(row.icon, size: 23, color: remainingOrange))),
                title: Text(row.title,
                    style: Theme.of(context).textTheme.titleSmall),
                subtitle: row.subtitle == null ? null : Text(row.subtitle!),
                iconColor: const Color(0xFF272635),
                trailing: row.trailing ??
                    (row.onTap == null
                        ? null
                        : const Icon(Icons.chevron_right)),
                onTap: row.onTap)
          else
            children[i],
        ]
      ]);
}

/// Visual pairing only; the original keyed controls own validation and state.
class RemainingFields extends StatelessWidget {
  const RemainingFields(
      {required this.fields,
      this.pairs = const [
        ['city', 'state'],
        ['city', 'pincode'],
        ['latitude', 'longitude'],
        ['charge', 'minimum'],
        ['maximumOrders', 'maximumMilk'],
        ['windowStart', 'windowEnd'],
      ],
      super.key});
  final Map<String, Widget> fields;
  final List<List<String>> pairs;
  @override
  Widget build(BuildContext context) {
    final used = <String>{};
    final rows = <Widget>[];
    for (final key in fields.keys) {
      if (!used.add(key)) continue;
      final pair = pairs
          .where((p) => p.first == key && fields.containsKey(p.last))
          .firstOrNull;
      if (pair == null) {
        rows.add(fields[key]!);
        continue;
      }
      used.add(pair.last);
      final paired = LayoutBuilder(
          builder: (context, box) => box.maxWidth >= 280 &&
                  MediaQuery.textScalerOf(context).scale(12) <= 18
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 10,
                  children: [
                      Expanded(child: fields[key]!),
                      Expanded(child: fields[pair.last]!)
                    ])
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [fields[key]!, fields[pair.last]!]));
      rows.add(key == 'latitude'
          ? _RemainingCoordinates(
              fields: [fields[key]!, fields[pair.last]!], child: paired)
          : paired);
    }
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: rows);
  }
}

class _RemainingCoordinates extends StatefulWidget {
  const _RemainingCoordinates({required this.fields, required this.child});
  final List<Widget> fields;
  final Widget child;
  @override
  State<_RemainingCoordinates> createState() => _RemainingCoordinatesState();
}

class _RemainingCoordinatesState extends State<_RemainingCoordinates> {
  bool open = false;
  TextEditingController? controller(Widget w) => switch (w) {
        Padding(:final child) when child != null => controller(child),
        SbFieldLabel(:final child) => controller(child),
        TextFormField(:final controller) => controller,
        _ => null,
      };
  @override
  Widget build(BuildContext context) {
    final controllers = widget.fields
        .map(controller)
        .whereType<TextEditingController>()
        .toList();
    return ListenableBuilder(
        listenable: Listenable.merge(controllers),
        builder: (context, _) {
          final values =
              controllers.map((c) => double.tryParse(c.text.trim())).toList();
          final invalid = values.length != 2 ||
              values[0] == null ||
              values[1] == null ||
              !values[0]!.isFinite ||
              !values[1]!.isFinite ||
              values[0]!.abs() > 90 ||
              values[1]!.abs() > 180;
          return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextButton(
                    onPressed: () => setState(() => open = !open),
                    style: TextButton.styleFrom(
                        alignment: Alignment.centerLeft,
                        padding: EdgeInsets.zero),
                    child: Row(children: [
                      Expanded(
                          child: Text(context.l10n.remainingLocationDetails,
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: remainingOrange,
                                  fontWeight: FontWeight.w800,
                                  decoration: TextDecoration.underline))),
                      Icon(open || invalid ? Icons.remove : Icons.add, size: 17)
                    ])),
                Visibility(
                    visible: open || invalid,
                    maintainState: true,
                    child: widget.child),
              ]);
        });
  }
}

class RemainingFilterChips<T extends Object> extends StatelessWidget {
  const RemainingFilterChips(
      {required this.label,
      required this.value,
      required this.options,
      required this.onChanged,
      super.key});
  final String label;
  final T value;
  final List<SbFilterOption<T>> options;
  final ValueChanged<T>? onChanged;
  @override
  Widget build(BuildContext context) => Semantics(
      label: label,
      child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(spacing: 7, children: [
            for (final option in options)
              ChoiceChip(
                  label: Text(option.label),
                  selected: value == option.value,
                  labelStyle: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: value == option.value
                          ? Colors.white
                          : const Color(0xFF393A49)),
                  onSelected: onChanged == null
                      ? null
                      : (_) => onChanged!(option.value))
          ])));
}

class RemainingNotice extends StatelessWidget {
  const RemainingNotice(this.text,
      {this.danger = false, this.blue = false, super.key});
  final String text;
  final bool danger, blue;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
          color: danger
              ? const Color(0xFFFFF0F2)
              : blue
                  ? const Color(0xFFEDF7FF)
                  : remainingPeach,
          borderRadius: BorderRadius.circular(12)),
      child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            ExcludeSemantics(
                child: Icon(
                    danger ? Icons.warning_amber_rounded : Icons.info_outline,
                    size: 19,
                    color: danger
                        ? const Color(0xFFCF354D)
                        : blue
                            ? const Color(0xFF1974C5)
                            : remainingOrange)),
            Expanded(
                child: Text(text,
                    style: TextStyle(
                        fontSize: 10,
                        height: 1.5,
                        color: danger
                            ? const Color(0xFF963745)
                            : blue
                                ? const Color(0xFF44667C)
                                : const Color(0xFF805432)))),
          ]));
}

class RemainingCount extends StatelessWidget {
  const RemainingCount(
      {required this.label,
      required this.value,
      required this.icon,
      this.green = false,
      this.blue = false,
      super.key});
  final String label;
  final Object value;
  final IconData icon;
  final bool green, blue;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 7),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: green
              ? const Color(0xFFE9F9EC)
              : blue
                  ? const Color(0xFFEAF4FF)
                  : remainingPeach),
      child: Column(spacing: 4, children: [
        Icon(icon,
            size: 22,
            color: green
                ? const Color(0xFF087D2B)
                : blue
                    ? const Color(0xFF1974C5)
                    : remainingOrange),
        Text('$value',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        Text(label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
      ]));
}

/// Keeps explanatory text available through the preview's same-line Details link.
class RemainingDetails extends StatelessWidget {
  const RemainingDetails(
      {required this.title, required this.children, super.key});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
            child: Text(title,
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: remainingOrange))),
        TextButton(
            onPressed: () => showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                        scrollable: true,
                        title: Text(title),
                        content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 12,
                            children: children),
                        actions: [
                          TextButton(
                              onPressed: () =>
                                  Navigator.of(dialogContext).pop(),
                              child: Text(context.l10n.onboardingClose))
                        ])),
            child: Text(context.l10n.uiDetails,
                style: const TextStyle(
                    fontSize: 11,
                    color: remainingOrange,
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.underline))),
      ]);
}

class RemainingSummary extends StatelessWidget {
  const RemainingSummary({required this.rows, super.key});
  final List<(String, String)> rows;
  @override
  Widget build(BuildContext context) =>
      RemainingSection(tint: true, gap: 0, children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const Divider(height: 1, color: Color(0xFFEEE2D9)),
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 10,
                  children: [
                    Expanded(
                        child: Text(rows[i].$1,
                            style: const TextStyle(fontSize: 11))),
                    Flexible(
                        child: Text(rows[i].$2,
                            textAlign: TextAlign.end,
                            style: TextStyle(
                                fontSize: i == rows.length - 1 ? 17 : 12,
                                fontWeight: FontWeight.w800,
                                color: i == rows.length - 1
                                    ? remainingOrange
                                    : const Color(0xFF111324)))),
                  ])),
        ]
      ]);
}

class RemainingActions extends StatelessWidget {
  const RemainingActions({required this.children, super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final columns = box.maxWidth >= 280 &&
                MediaQuery.textScalerOf(context).scale(12) <= 18
            ? 2
            : 1;
        return Wrap(spacing: 8, runSpacing: 8, children: [
          for (final child in children)
            SizedBox(
                width: (box.maxWidth - (columns - 1) * 8) / columns,
                child: child is SbButton
                    ? SbButton(
                        key: child.key,
                        label: child.label,
                        onPressed: child.onPressed,
                        variant: child.variant,
                        size: SbButtonSize.large,
                        loading: child.loading,
                        icon: child.icon,
                        tile: child.tile,
                        tileHorizontal: child.tileHorizontal,
                        tint: child.tint)
                    : child),
        ]);
      });
}

class RemainingRolePanel extends StatelessWidget {
  const RemainingRolePanel(
      {required this.children,
      this.name,
      this.mobile,
      this.activeRole,
      super.key});
  final List<Widget> children;
  final String? name, mobile, activeRole;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final buttons = children.whereType<SbButton>().toList();
    final roles = buttons
        .where((b) => b.label == l.authCustomer || b.label == l.authVendor)
        .toList();
    final sessions = buttons
        .where((b) => b.label == l.authLogout || b.label == l.authLogoutAll)
        .toList();
    final rest = buttons
        .where((b) => !roles.contains(b) && !sessions.contains(b))
        .toList();
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          RemainingSection(children: [
            if (name != null || mobile != null)
              RemainingIdentity(
                  title: name ?? mobile ?? '',
                  subtitle: mobile == null ? null : Text(mobile!)),
            RemainingFields(pairs: const [
              ['customer', 'vendor']
            ], fields: {
              for (final b in roles)
                (b.label == l.authVendor ? 'vendor' : 'customer'): Semantics(
                    button: true,
                    label: b.label,
                    selected: activeRole ==
                        (b.label == l.authVendor ? 'VENDOR' : 'CUSTOMER'),
                    child: Material(
                        color: activeRole ==
                                (b.label == l.authVendor
                                    ? 'VENDOR'
                                    : 'CUSTOMER')
                            ? remainingPeach
                            : Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                                color: activeRole ==
                                        (b.label == l.authVendor
                                            ? 'VENDOR'
                                            : 'CUSTOMER')
                                    ? remainingOrange
                                    : remainingBorder)),
                        child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: b.loading ? null : b.onPressed,
                            child: Padding(
                                padding: const EdgeInsets.all(15),
                                child: Column(spacing: 7, children: [
                                  Icon(
                                      b.label == l.authVendor
                                          ? Icons.storefront_outlined
                                          : Icons.shopping_bag_outlined,
                                      size: 30,
                                      color: b.label == l.authVendor
                                          ? remainingOrange
                                          : const Color(0xFF111324)),
                                  Text(b.label,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800)),
                                ])))))
            }),
          ]),
          if (sessions.isNotEmpty)
            RemainingMenu(children: [
              for (final b in sessions)
                SbMenuRow(
                    title: b.label,
                    icon: b.label == l.authLogoutAll
                        ? Icons.devices_outlined
                        : Icons.logout,
                    onTap: b.loading ? null : b.onPressed)
            ]),
          for (final b in rest)
            if (b.label == l.settingsDelete)
              RemainingMenu(children: [
                SbMenuRow(
                    title: b.label,
                    icon: Icons.person_remove_outlined,
                    onTap: b.loading ? null : b.onPressed)
              ])
            else
              b,
        ]);
  }
}

class RemainingSwitchTile extends StatelessWidget {
  const RemainingSwitchTile(
      {required this.title,
      required this.value,
      required this.onChanged,
      this.subtitle,
      this.contentPadding,
      this.secondary,
      this.materialTapTargetSize,
      super.key});
  final Widget title;
  final Widget? subtitle, secondary;
  final EdgeInsetsGeometry? contentPadding;
  final bool value;
  final MaterialTapTargetSize? materialTapTargetSize;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) => SwitchListTile(
      contentPadding: contentPadding ?? EdgeInsets.zero,
      secondary: secondary,
      dense: true,
      title: DefaultTextStyle.merge(
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          child: title),
      subtitle: subtitle == null
          ? null
          : DefaultTextStyle.merge(
              style: const TextStyle(fontSize: 10, color: Color(0xFF646977)),
              child: subtitle!),
      value: value,
      onChanged: onChanged,
      materialTapTargetSize: materialTapTargetSize);
}

class RemainingIdentity extends StatelessWidget {
  const RemainingIdentity(
      {required this.title, this.subtitle, this.trailing, super.key});
  final String title;
  final Widget? subtitle, trailing;
  @override
  Widget build(BuildContext context) {
    final words = title.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty);
    final initials = words.take(2).map((s) => s.characters.first).join();
    final stack = MediaQuery.textScalerOf(context).scale(14) > 21;
    final row = Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ExcludeSemantics(
          child: CircleAvatar(
              radius: 22,
              backgroundColor: remainingPeach,
              foregroundColor: remainingOrange,
              child: Text(initials,
                  style: const TextStyle(fontWeight: FontWeight.w800)))),
      const SizedBox(width: 10),
      Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            if (subtitle != null) subtitle!,
          ])),
      if (trailing != null && !stack) ...[const SizedBox(width: 8), trailing!],
    ]);
    return stack && trailing != null
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [row, trailing!])
        : row;
  }
}

class RemainingProductThumb extends StatelessWidget {
  const RemainingProductThumb(
      {required this.name, this.vendor = false, super.key});
  final String name;
  final bool vendor;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
      child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox.square(
              dimension: 52,
              child: name.toLowerCase().contains('water')
                  ? const ReferenceWaterArt()
                  : name.toLowerCase().contains('laundry')
                      ? const ReferenceArt(4, width: 52, height: 52)
                      : vendor &&
                              ![
                                'milk',
                                'dairy',
                                'curd',
                                'paneer',
                                'cheese',
                                'ghee',
                                'dahi',
                                'tiffin',
                                'meal',
                                'grocery',
                                'groceries'
                              ].any(name.toLowerCase().contains)
                          ? const ColoredBox(
                              color: remainingPeach,
                              child: Icon(Icons.storefront_outlined,
                                  color: remainingOrange, size: 30))
                          : ReferenceArt(deliveryArt(name),
                              width: 52, height: 52))));
}

IconData remainingFieldIcon(String name) => switch (name) {
      'name' || 'holderName' || 'ownerName' => Icons.person_outline,
      'email' => Icons.mail_outline,
      'businessName' => Icons.storefront_outlined,
      'pincode' || 'pincodes' => Icons.pin_drop_outlined,
      'city' => Icons.location_city_outlined,
      'state' => Icons.map_outlined,
      'latitude' || 'longitude' || 'radius' => Icons.explore_outlined,
      'label' => Icons.label_outline,
      'line1' ||
      'line2' ||
      'address' ||
      'addressLine' ||
      'landmark' =>
        Icons.place_outlined,
      'pan' || 'gstin' => Icons.badge_outlined,
      'bankName' ||
      'accountNumber' ||
      'accountNumberConfirmation' ||
      'ifsc' =>
        Icons.account_balance_outlined,
      'upiId' || 'charge' || 'minimum' => Icons.currency_rupee,
      'slots' || 'cutoff' => Icons.schedule,
      _ => Icons.edit_outlined,
    };
