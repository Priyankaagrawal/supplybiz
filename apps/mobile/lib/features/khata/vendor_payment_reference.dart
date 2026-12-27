import 'package:flutter/material.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/vendor_finance_reference.dart';
import '../subscriptions/vendor_subscriptions_pages.dart'
    show subscriptionMoney;

/// Reuses the original dialog content and callbacks; no route or payment changes.
class VendorKhataFormPresentation extends StatelessWidget {
  const VendorKhataFormPresentation(
      {required this.payment,
      required this.title,
      required this.content,
      required this.actions,
      this.account,
      super.key});
  final bool payment;
  final String title;
  final Widget content;
  final List<Widget> actions;
  final VendorKhataAccount? account;
  @override
  Widget build(BuildContext context) {
    if (!payment) {
      return AlertDialog(
          title: Text(title), content: content, actions: actions);
    }
    final l = context.l10n;
    final a = account;
    return Dialog(
        insetPadding: MediaQuery.sizeOf(context).width < 600
            ? EdgeInsets.zero
            : const EdgeInsets.all(24),
        child: VendorFinanceFrame(
            body: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(spacing: 10, children: [
                  VendorFinanceHeading(
                      title: l.refReceivePayment,
                      subtitle: l.refReceivePaymentSubtitle,
                      icon: Icons.account_balance_wallet,
                      wave: true),
                  if (a != null)
                    VendorFinanceCard(
                        child: LayoutBuilder(builder: (context, box) {
                      final due = BigInt.parse(a.duePaise);
                      final identity = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            Text(a.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w900)),
                            Text(a.mobile,
                                style: Theme.of(context).textTheme.bodySmall),
                          ]);
                      final balance = Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(due < BigInt.zero
                                ? l.vendorKhataAdvanceBadge
                                : l.vendorKhataDueBadge),
                            Text(subscriptionMoney(l, due.abs()),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                        fontWeight: FontWeight.w900,
                                        color: due > BigInt.zero
                                            ? const Color(0xFFD92323)
                                            : const Color(0xFF16852C))),
                          ]);
                      return VendorFinancePair(
                          first: identity, second: balance);
                    })),
                  Flexible(
                      fit: FlexFit.loose,
                      child: VendorFinanceCard(child: content)),
                  SbActionGroup(children: actions),
                ]))));
  }
}
