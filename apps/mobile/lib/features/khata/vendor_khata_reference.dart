import 'package:flutter/material.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/vendor_finance_reference.dart';
import '../../core/widgets/vendor_reference.dart';
import '../subscriptions/vendor_subscriptions_pages.dart'
    show subscriptionMoney;

class VendorKhataReferenceAccount extends StatelessWidget {
  const VendorKhataReferenceAccount(
      {required this.account, required this.onTap, super.key});
  final VendorKhataAccount account;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n, due = BigInt.parse(account.duePaise);
    final color =
        due > BigInt.zero ? const Color(0xFFD92323) : const Color(0xFF16852C);
    final initials = account.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s.characters.first)
        .join()
        .toUpperCase();
    final balance = Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 3,
        children: [
          Text(subscriptionMoney(l, due.abs()),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800, color: color)),
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(
                  color: color.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(20)),
              child: Text(
                  due > BigInt.zero
                      ? l.vendorKhataDueBadge
                      : due < BigInt.zero
                          ? l.vendorKhataAdvanceBadge
                          : l.khataSettled,
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: color, fontWeight: FontWeight.w700))),
        ]);
    return Material(
        color: Colors.transparent,
        child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: VendorFinanceCard(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 6,
                    children: [
                      LayoutBuilder(builder: (context, box) {
                        final identity = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 3,
                            children: [
                              Text(account.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800)),
                              Row(children: [
                                const Icon(Icons.phone_outlined, size: 14),
                                const SizedBox(width: 4),
                                Flexible(
                                    child: Text(account.mobile,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall))
                              ]),
                            ]);
                        final narrow = box.maxWidth < 290 ||
                            MediaQuery.textScalerOf(context).scale(14) > 21;
                        return Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              ExcludeSemantics(
                                  child: CircleAvatar(
                                      radius: 22,
                                      backgroundColor: const Color(0xFFFFE7D5),
                                      child: Text(initials,
                                          style: const TextStyle(
                                              color: vendorOrange,
                                              fontWeight: FontWeight.w800)))),
                              const SizedBox(width: 10),
                              Expanded(
                                  child: narrow
                                      ? Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          spacing: 6,
                                          children: [identity, balance])
                                      : Row(children: [
                                          Expanded(child: identity),
                                          const SizedBox(width: 8),
                                          ConstrainedBox(
                                              constraints: BoxConstraints(
                                                  maxWidth: box.maxWidth * .33),
                                              child: balance)
                                        ])),
                              const Icon(Icons.chevron_right, color: vendorInk),
                            ]);
                      }),
                      if (account.archived) Text(l.khataArchived),
                    ]))));
  }
}
