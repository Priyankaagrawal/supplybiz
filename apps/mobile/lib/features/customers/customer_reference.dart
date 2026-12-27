import 'package:flutter/material.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';

import '../../core/l10n/l10n.dart';
import '../../core/widgets/vendor_reference.dart';
import '../subscriptions/vendor_subscriptions_pages.dart'
    show subscriptionMoney;

/// Initial avatars and outlined contact details shared by Vendor customer views.
class VendorCustomerCard extends StatelessWidget {
  const VendorCustomerCard({
    required this.customer,
    required this.subscribed,
    required this.statusLabel,
    required this.onOpen,
    this.orderAction,
    this.callAction,
    this.selectable = false,
    this.fullAddress = false,
    this.referenceList = false,
    this.duePaise,
    super.key,
  });
  final CustomerResponse customer;
  final bool subscribed;
  final String statusLabel;
  final VoidCallback? onOpen;
  final Widget? orderAction, callAction;
  final bool selectable;
  final bool fullAddress;
  final bool referenceList;
  final String? duePaise;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final words = customer.name.trim().split(RegExp(r'\s+'));
    final initials = words
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w.characters.first)
        .join()
        .toUpperCase();
    const tints = [
      Color(0xFFDDF1FF),
      Color(0xFFFFE9D7),
      Color(0xFFF0E0FA),
      Color(0xFFD9F8EB)
    ];
    const inks = [
      Color(0xFF0060AC),
      Color(0xFFA43D00),
      Color(0xFF74249A),
      Color(0xFF08774A)
    ];
    final color = customer.name.runes.fold(0, (a, b) => a + b) % tints.length;
    final active = customer.status.value == 'ACTIVE';
    final details = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 5,
        children: [
          Semantics(
              header: true,
              child: Text(customer.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800, color: vendorInk))),
          _ContactLine(Icons.phone_outlined, customer.mobile,
              selectable: selectable),
          if (customer.address.isNotEmpty)
            _ContactLine(Icons.location_on_outlined, customer.address,
                maxLines: fullAddress ? null : 1),
          if (!referenceList)
            Wrap(spacing: 6, runSpacing: 4, children: [
              _CustomerBadge(
                  label: statusLabel,
                  icon: active ? Icons.circle : Icons.person_off_outlined,
                  color: active
                      ? const Color(0xFF18752A)
                      : const Color(0xFFB3261E),
                  background: active
                      ? const Color(0xFFEAF8DE)
                      : const Color(0xFFFFECEA)),
              if (subscribed)
                _CustomerBadge(
                    label: l.customersSubscribed,
                    icon: Icons.calendar_month_outlined,
                    color: const Color(0xFFA53B00),
                    background: const Color(0xFFFFEEDC)),
            ]),
          Text(
              customer.userId == null
                  ? l.customersOfflineAccount
                  : l.customersLinked,
              style: Theme.of(context).textTheme.labelSmall),
        ]);
    if (referenceList) {
      final due = duePaise == null ? null : BigInt.tryParse(duePaise!);
      return Card(
          margin: EdgeInsets.zero,
          color: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: Color(0xFFE8E6E9))),
          child: Padding(
              padding: const EdgeInsets.all(10),
              child: LayoutBuilder(builder: (context, box) {
                final badges = Wrap(spacing: 4, runSpacing: 4, children: [
                  _CustomerBadge(
                      label: subscribed ? l.customersSubscribed : statusLabel,
                      icon: subscribed
                          ? Icons.calendar_month_outlined
                          : active
                              ? Icons.circle
                              : Icons.person_off_outlined,
                      color: subscribed
                          ? const Color(0xFFAD4500)
                          : active
                              ? const Color(0xFF167B32)
                              : const Color(0xFFB3261E),
                      background: subscribed
                          ? const Color(0xFFFFEEDC)
                          : active
                              ? const Color(0xFFEAF8DE)
                              : const Color(0xFFFFECEA)),
                ]);
                final actions = Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 4,
                    children: [
                      badges,
                      if (due != null)
                        Text(
                            '${due < BigInt.zero ? l.vendorKhataAdvanceBadge : l.vendorKhataDueBadge}: ${subscriptionMoney(l, due.abs())}',
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    color: due > BigInt.zero
                                        ? const Color(0xFFD92323)
                                        : const Color(0xFF16852C))),
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        if (orderAction != null) orderAction!,
                        if (onOpen != null)
                          IconButton(
                              tooltip: l.customersView,
                              onPressed: onOpen,
                              icon: const Icon(Icons.chevron_right))
                      ]),
                    ]);
                final identity = Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExcludeSemantics(
                          child: CircleAvatar(
                              radius: 22,
                              backgroundColor: tints[color],
                              foregroundColor: inks[color],
                              child: Text(initials,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900)))),
                      const SizedBox(width: 10),
                      Expanded(child: details),
                    ]);
                if (box.maxWidth < 300 ||
                    MediaQuery.textScalerOf(context).scale(14) > 21) {
                  return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8,
                      children: [identity, actions]);
                }
                return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: identity),
                      const SizedBox(width: 6),
                      ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 116),
                          child: actions)
                    ]);
              })));
    }
    return Card(
        margin: EdgeInsets.zero,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ExcludeSemantics(
                  child: CircleAvatar(
                      radius: 23,
                      backgroundColor: tints[color],
                      foregroundColor: inks[color],
                      child: Text(initials,
                          style:
                              const TextStyle(fontWeight: FontWeight.w800)))),
              const SizedBox(width: 12),
              Expanded(child: details),
              if (onOpen != null || callAction != null || orderAction != null)
                Column(mainAxisSize: MainAxisSize.min, spacing: 8, children: [
                  if (onOpen != null)
                    IconButton(
                        onPressed: onOpen,
                        tooltip: l.customersView,
                        constraints:
                            const BoxConstraints(minWidth: 48, minHeight: 48),
                        icon:
                            const Icon(Icons.chevron_right, color: vendorInk)),
                  if (callAction != null) callAction!,
                  if (orderAction != null) orderAction!,
                ]),
            ])));
  }
}

/// Compact visible icon with the existing action label and a full 48dp target.
class VendorCustomerIconAction extends StatelessWidget {
  const VendorCustomerIconAction(
      {required this.label,
      required this.icon,
      required this.onPressed,
      super.key});
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => IconButton.filled(
      tooltip: label,
      onPressed: onPressed,
      style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          maximumSize: const Size(48, 48),
          backgroundColor: vendorOrange,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFE5DED8),
          disabledForegroundColor: const Color(0xFF776C65),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      icon: Icon(icon, size: 23));
}

class _ContactLine extends StatelessWidget {
  const _ContactLine(this.icon, this.text,
      {this.selectable = false, this.maxLines});
  final IconData icon;
  final String text;
  final bool selectable;
  final int? maxLines;
  @override
  Widget build(BuildContext context) =>
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ExcludeSemantics(child: Icon(icon, color: vendorOrange, size: 18)),
        const SizedBox(width: 5),
        Expanded(
            child: selectable
                ? SelectableText(text,
                    style: Theme.of(context).textTheme.bodySmall)
                : Text(text,
                    maxLines: maxLines,
                    overflow: maxLines == null
                        ? TextOverflow.clip
                        : TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall)),
      ]);
}

class _CustomerBadge extends StatelessWidget {
  const _CustomerBadge(
      {required this.label,
      required this.icon,
      required this.color,
      required this.background});
  final String label;
  final IconData icon;
  final Color color, background;
  @override
  Widget build(BuildContext context) => DecoratedBox(
      decoration: BoxDecoration(
          color: background, borderRadius: BorderRadius.circular(24)),
      child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Flexible(
                child: Text(label,
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: color, fontWeight: FontWeight.w700))),
          ])));
}

/// Flat orange people illustration matching the supplied Add Customer artwork.
class VendorCustomerIntroduction extends StatelessWidget {
  const VendorCustomerIntroduction({required this.editing, super.key});
  final bool editing;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFFFFF6F0), Color(0xFFFFE4D4)]),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x0DE95600),
                  blurRadius: 12,
                  offset: Offset(0, 4))
            ]),
        child: Row(children: [
          const ExcludeSemantics(
              child:
                  Icon(Icons.person_add_alt_1, size: 36, color: vendorOrange)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                Text(editing ? l.customersEdit : l.customersAdd,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(color: const Color(0xFF9A230D))),
                Text(
                    editing
                        ? l.vendorCustomerEditIntro
                        : l.vendorCustomerAddIntro,
                    style: Theme.of(context).textTheme.bodySmall),
              ])),
          if (MediaQuery.sizeOf(context).width >= 360 &&
              MediaQuery.textScalerOf(context).scale(14) <= 21)
            const ExcludeSemantics(
                child: Padding(
                    padding: EdgeInsets.only(left: 10),
                    child:
                        Icon(Icons.group_add, size: 64, color: vendorOrange))),
        ]));
  }
}
