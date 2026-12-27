import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import '../l10n/l10n.dart';
import '../router/role_menu_drawer.dart';
import '../router/guards.dart';
import 'vendor_reference.dart' show VendorSummaryGrid;
import '../../features/home/home_dashboard_widgets.dart' show ReferenceArt;

const customerReferenceOrange = Color(0xFFFF5900);
const customerReferenceInk = Color(0xFF111322);

/// Compact card action with the original localized label and a 48dp target.
class CustomerCardAction extends StatelessWidget {
  const CustomerCardAction(
      {required this.label,
      required this.icon,
      required this.onPressed,
      this.primary = false,
      this.loading = false,
      super.key});
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool primary, loading;
  @override
  Widget build(BuildContext context) => SizedBox.square(
      dimension: 48,
      child: IconButton(
          tooltip: label,
          onPressed: loading ? null : onPressed,
          style: IconButton.styleFrom(
              minimumSize: const Size(48, 48),
              backgroundColor:
                  primary ? customerReferenceOrange : const Color(0xFFFFF3EB),
              foregroundColor: primary ? Colors.white : customerReferenceOrange,
              disabledBackgroundColor: const Color(0xFFF1EFF1),
              disabledForegroundColor: const Color(0xFF8A8790),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
          icon: loading
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(icon, size: 23)));
}

class CustomerReferenceVendorCard extends StatelessWidget {
  const CustomerReferenceVendorCard(
      {required this.name,
      required this.image,
      required this.metadata,
      required this.actions,
      this.coverage,
      super.key});
  final String name;
  final Widget image, metadata, actions;
  final Widget? coverage;
  @override
  Widget build(BuildContext context) => Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
          padding: const EdgeInsets.all(10),
          child: LayoutBuilder(builder: (context, box) {
            final narrow = box.maxWidth < 300 ||
                MediaQuery.textScalerOf(context).scale(14) > 21;
            return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6,
                children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SizedBox.square(dimension: narrow ? 40 : 58, child: image),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 5,
                            children: [
                          Semantics(
                              header: true,
                              child: Text(name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w900))),
                          metadata,
                        ])),
                    const SizedBox(width: 6),
                    SizedBox(width: narrow ? 48 : 98, child: actions),
                  ]),
                  if (coverage != null) coverage!,
                ]);
          })));
}

class CustomerReferenceMetricRow extends StatelessWidget {
  const CustomerReferenceMetricRow({required this.children, super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) =>
      VendorSummaryGrid(singleRow: true, children: children);
}

/// Reference presentation only: the supplied app bar keeps every original action.
class CustomerReferenceFrame extends StatelessWidget {
  const CustomerReferenceFrame(
      {required this.body, required this.appBar, super.key});
  final Widget body;
  final SbAppBar appBar;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context);
    return Theme(
        data: theme.copyWith(
            textTheme: theme.textTheme.copyWith(
                labelMedium: theme.textTheme.labelMedium
                    ?.copyWith(fontSize: 13, fontWeight: FontWeight.w800)),
            cardTheme: CardThemeData(
                color: Colors.white,
                surfaceTintColor: Colors.transparent,
                margin: EdgeInsets.zero,
                elevation: 1.5,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: const BorderSide(color: Color(0xFFE8E6E9)))),
            inputDecorationTheme: theme.inputDecorationTheme.copyWith(
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFD6D4DC))),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFD6D4DC))))),
        child: Scaffold(
            backgroundColor: Colors.white,
            drawer: Navigator.of(context).canPop()
                ? null
                : const RoleMenuDrawer(role: AppRole.customer),
            appBar: AppBar(
                leading: appBar.leading,
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                surfaceTintColor: Colors.transparent,
                toolbarHeight:
                    MediaQuery.textScalerOf(context).scale(14) > 21 ? 120 : 76,
                flexibleSpace: const SizedBox.expand(
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                            gradient: LinearGradient(
                                colors: [Color(0xFFFF9200), Color(0xFFEE3300)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight)))),
                titleSpacing: 0,
                title: Row(children: [
                  const ExcludeSemantics(
                      child: Icon(Icons.shopping_bag_rounded,
                          size: 36, color: Colors.white)),
                  const SizedBox(width: 6),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                        Text('${l.refSupply} ${l.refBiz}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: Colors.white)),
                        DefaultTextStyle(
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontFamily: 'Manrope',
                                package: 'ui_kit',
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.w700),
                            child: appBar.title),
                      ])),
                ]),
                actions: appBar.actions),
            body: SafeArea(
                child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1100),
                        child: body)))));
  }
}

class CustomerReferenceMetric extends StatelessWidget {
  const CustomerReferenceMetric(
      {required this.label,
      required this.value,
      required this.index,
      super.key});
  final String label, value;
  final int index;
  @override
  Widget build(BuildContext context) {
    final color = [
      const Color(0xFF00812E),
      const Color(0xFFBD163D),
      customerReferenceOrange
    ][index % 3];
    return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: [
              const Color(0xFFE2FBE8),
              const Color(0xFFFCE7ED),
              const Color(0xFFFFF4D9)
            ][index % 3],
            borderRadius: BorderRadius.circular(16)),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 5,
            children: [
              Icon(
                  [
                    Icons.account_balance_wallet_outlined,
                    Icons.receipt_long_outlined,
                    Icons.currency_rupee
                  ][index % 3],
                  color: color,
                  size: 26),
              SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Text(value,
                      softWrap: false,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: color))),
              Text(label, style: Theme.of(context).textTheme.labelMedium),
            ]));
  }
}

class CustomerReferenceSection extends StatelessWidget {
  const CustomerReferenceSection({required this.title, super.key});
  final String title;
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
            width: 5,
            height: 21,
            decoration: BoxDecoration(
                color: customerReferenceOrange,
                borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 8),
        Expanded(
            child: Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w900))),
      ]);
}

/// Uses the existing supplied category atlas; no external stock or emoji assets.
class CustomerReferenceArt extends StatelessWidget {
  const CustomerReferenceArt({required this.label, this.size = 58, super.key});
  final String label;
  final double size;
  @override
  Widget build(BuildContext context) {
    final s = label.toLowerCase();
    final index = s.contains('water')
        ? 2
        : s.contains('tiffin') || s.contains('lunch')
            ? 3
            : s.contains('laundry') || s.contains('wash')
                ? 4
                : s.contains('groc') || s.contains('veget')
                    ? 5
                    : s.contains('paneer') ||
                            s.contains('curd') ||
                            s.contains('cheese')
                        ? 1
                        : s.contains('milk') || s.contains('dairy')
                            ? 0
                            : -1;
    return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ColoredBox(
            color: const Color(0xFFFFF3E9),
            child: index < 0
                ? SizedBox.square(
                    dimension: size,
                    child: const Icon(Icons.storefront_outlined,
                        color: customerReferenceOrange, size: 32))
                : ReferenceArt(index, width: size, height: size)));
  }
}

class CustomerReferenceOrderCard extends StatelessWidget {
  const CustomerReferenceOrderCard(
      {required this.number,
      required this.status,
      required this.statusLabel,
      required this.date,
      required this.amount,
      required this.openLabel,
      required this.onOpen,
      super.key});
  final String number, status, statusLabel, date, amount, openLabel;
  final VoidCallback? onOpen;
  @override
  Widget build(BuildContext context) {
    final delivered = status == 'DELIVERED';
    final color = delivered
        ? const Color(0xFF167B32)
        : status == 'OUT_FOR_DELIVERY'
            ? const Color(0xFFB66600)
            : const Color(0xFF1466AD);
    final details = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(number,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900)),
          Text(date, style: Theme.of(context).textTheme.bodySmall),
        ]);
    final actions = Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 4,
        children: [
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(20)),
              child: Text(statusLabel,
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(fontWeight: FontWeight.w800, color: color))),
          Text(amount,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900)),
          TextButton(
              onPressed: onOpen,
              style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: customerReferenceOrange),
              child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  children: [
                    Text(openLabel),
                    const Icon(Icons.chevron_right, size: 18)
                  ])),
        ]);
    return Card(
        child: Padding(
            padding: const EdgeInsets.all(10),
            child: LayoutBuilder(builder: (context, box) {
              if (box.maxWidth < 330 ||
                  MediaQuery.textScalerOf(context).scale(14) > 21) {
                return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      Row(children: [
                        CustomerReferenceArt(label: date, size: 52),
                        const SizedBox(width: 10),
                        Expanded(child: details)
                      ]),
                      actions
                    ]);
              }
              return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomerReferenceArt(label: date),
                    const SizedBox(width: 10),
                    Expanded(child: details),
                    const SizedBox(width: 6),
                    SizedBox(width: 114, child: actions)
                  ]);
            })));
  }
}

class CustomerReferenceProductCard extends StatelessWidget {
  const CustomerReferenceProductCard(
      {required this.title,
      required this.description,
      required this.price,
      required this.quantity,
      required this.controls,
      this.actions,
      this.headerActions,
      this.image,
      super.key});
  final String title, description, price, quantity;
  final Widget controls;
  final Widget? actions, headerActions;
  final Widget? image;
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                LayoutBuilder(
                    builder: (context, box) => Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox.square(
                                  dimension: 54,
                                  child: image ??
                                      CustomerReferenceArt(
                                          label: title, size: 54)),
                              const SizedBox(width: 10),
                              Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      spacing: 3,
                                      children: [
                                    Text(title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                                fontWeight: FontWeight.w900)),
                                    Text('$price · $description',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall),
                                  ])),
                              if (headerActions != null) ...[
                                const SizedBox(width: 6),
                                SizedBox(
                                    width: box.maxWidth < 300 ||
                                            MediaQuery.textScalerOf(context)
                                                    .scale(14) >
                                                21
                                        ? 48
                                        : 98,
                                    child: headerActions!)
                              ],
                            ])),
                Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      Text(quantity,
                          style: Theme.of(context).textTheme.labelLarge),
                      controls
                    ]),
                if (actions != null) actions!,
              ])));
}

/// The existing modal editor stays a modal and retains all original callbacks.
class CustomerReferenceDialog extends StatelessWidget {
  const CustomerReferenceDialog(
      {required this.title,
      required this.content,
      required this.actions,
      this.scrollable = false,
      super.key});
  final Widget title, content;
  final List<Widget> actions;
  final bool scrollable;
  @override
  Widget build(BuildContext context) => Dialog(
      insetPadding: MediaQuery.sizeOf(context).width < 600
          ? EdgeInsets.zero
          : const EdgeInsets.all(24),
      child: CustomerReferenceFrame(
          appBar: SbAppBar(title: title),
          body: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Flexible(
                        fit: FlexFit.loose,
                        child: Card(
                            child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: scrollable
                                    ? SingleChildScrollView(child: content)
                                    : content))),
                    for (var i = 0; i < actions.length; i++)
                      if (actions[i] is TextButton)
                        TextButton(
                            onPressed: (actions[i] as TextButton).onPressed,
                            style: TextButton.styleFrom(
                                minimumSize: const Size(48, 48),
                                foregroundColor: i == actions.length - 1
                                    ? Colors.white
                                    : customerReferenceOrange,
                                backgroundColor: i == actions.length - 1
                                    ? customerReferenceOrange
                                    : Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(28))),
                            child: (actions[i] as TextButton).child!)
                      else
                        actions[i],
                  ]))));
}
