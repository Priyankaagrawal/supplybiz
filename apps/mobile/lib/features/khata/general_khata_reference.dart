import 'package:flutter/material.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/customer_reference.dart';
import '../subscriptions/vendor_subscriptions_controller.dart'
    show subscriptionDate;
import 'customer_khata_history_controller.dart';
import '../subscriptions/vendor_subscriptions_pages.dart'
    show subscriptionMoney;

/// Existing signed values, presented from the customer's perspective.
class GeneralKhataSummary extends StatelessWidget {
  const GeneralKhataSummary({required this.summary, super.key});
  final KhataSummary summary;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n, net = BigInt.parse(summary.netBalancePaise);
    final metrics = <Widget>[
      _GeneralMetric(
          label: l.khataReceivable,
          amount: summary.totalReceivablePaise,
          icon: Icons.south,
          tint: const Color(0xFFE2F8E5),
          color: const Color(0xFF14832E)),
      _GeneralMetric(
          label: l.customerKhataPayable,
          amount: summary.totalPayablePaise,
          icon: Icons.north,
          tint: const Color(0xFFFDE7EB),
          color: const Color(0xFFD9233B)),
      _GeneralMetric(
          label: net > BigInt.zero
              ? l.generalKhataNetReceivable
              : net < BigInt.zero
                  ? l.generalKhataNetPayable
                  : l.customerKhataNet,
          amount: summary.netBalancePaise,
          icon: Icons.balance,
          tint: const Color(0xFFFFF3DF),
          color: net < BigInt.zero
              ? const Color(0xFFD9233B)
              : const Color(0xFF14832E)),
    ];
    if (MediaQuery.textScalerOf(context).scale(14) > 21) {
      return LayoutBuilder(builder: (context, box) {
        final width = ((box.maxWidth - 16) / 3).clamp(220.0, double.infinity);
        return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: IntrinsicHeight(
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                  for (final metric in metrics)
                    SizedBox(width: width, child: metric)
                ])));
      });
    }
    return CustomerReferenceMetricRow(children: metrics);
  }
}

class _GeneralMetric extends StatelessWidget {
  const _GeneralMetric(
      {required this.label,
      required this.amount,
      required this.icon,
      required this.tint,
      required this.color});
  final String label, amount;
  final IconData icon;
  final Color tint, color;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration:
          BoxDecoration(color: tint, borderRadius: BorderRadius.circular(16)),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: 6,
          children: [
            CircleAvatar(
                radius: 17,
                backgroundColor:
                    icon == Icons.balance ? const Color(0xFFE99800) : color,
                child: Icon(icon, color: Colors.white, size: 23)),
            SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Text(
                    subscriptionMoney(context.l10n, BigInt.parse(amount).abs()),
                    softWrap: false,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: color))),
            Text(label,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(fontSize: 12, fontWeight: FontWeight.w700)),
          ]));
}

/// Reusable count pills; account-type filtering remains in the search control.
class GeneralKhataTabs extends StatelessWidget {
  const GeneralKhataTabs(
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
                  selected: value == entry.key,
                  showCheckmark: false,
                  selectedColor: customerReferenceOrange,
                  backgroundColor: Colors.white,
                  labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: value == entry.key
                          ? Colors.white
                          : customerReferenceInk),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                      side: const BorderSide(color: Color(0xFFE1DFE5))),
                  onSelected: (_) => onChanged(entry.key)),
          ])));
}

class GeneralKhataAccountCard extends StatelessWidget {
  const GeneralKhataAccountCard(
      {required this.account,
      required this.balanceLabel,
      required this.onTap,
      super.key});
  final KhataAccount account;
  final String balanceLabel;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n, amount = BigInt.parse(account.balancePaise);
    final color = amount > BigInt.zero
        ? const Color(0xFF167C2E)
        : amount < BigInt.zero
            ? const Color(0xFFD9232F)
            : const Color(0xFF636878);
    final letter = account.name.trim().characters.firstOrNull ?? '';
    final index = account.name.runes.fold<int>(0, (a, b) => a + b) % 5;
    const tints = [
      Color(0xFFDDF1FF),
      Color(0xFFFFE8D5),
      Color(0xFFECE2FF),
      Color(0xFFDBF7EB),
      Color(0xFFFFDFE5)
    ];
    const inks = [
      Color(0xFF006AAC),
      Color(0xFFAC4500),
      Color(0xFF6632A2),
      Color(0xFF087154),
      Color(0xFFA32534)
    ];
    final identity = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 3,
        children: [
          Text(account.name,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900)),
          Text(
              account.kind.value == 'VENDOR'
                  ? l.generalKhataVendor
                  : l.generalKhataPersonal,
              style: Theme.of(context).textTheme.bodySmall),
        ]);
    final balance = Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 3,
        children: [
          SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(subscriptionMoney(l, amount.abs()),
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w900, color: color))),
          Tooltip(
              message: balanceLabel,
              child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                      color: color.withValues(alpha: .11),
                      borderRadius: BorderRadius.circular(20)),
                  child: Text(
                      amount > BigInt.zero
                          ? l.generalKhataReceivable
                          : amount < BigInt.zero
                              ? l.generalKhataPayable
                              : l.generalKhataSettled,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: color, fontWeight: FontWeight.w800)))),
        ]);
    return Card(
        elevation: 1,
        shadowColor: const Color(0x16000000),
        margin: EdgeInsets.zero,
        child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: LayoutBuilder(builder: (context, box) {
                  final large = MediaQuery.textScalerOf(context).scale(14) > 21;
                  return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ExcludeSemantics(
                            child: CircleAvatar(
                                radius: 22,
                                backgroundColor: tints[index],
                                foregroundColor: inks[index],
                                child: Text(letter.toUpperCase(),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 22)))),
                        const SizedBox(width: 10),
                        Expanded(
                            child: large
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    spacing: 8,
                                    children: [identity, balance])
                                : Row(children: [
                                    Expanded(child: identity),
                                    const SizedBox(width: 8),
                                    Expanded(child: balance)
                                  ])),
                        const SizedBox(width: 6),
                        const Icon(Icons.chevron_right,
                            color: customerReferenceInk),
                      ]);
                }))));
  }
}

class GeneralKhataHistorySection extends StatelessWidget {
  const GeneralKhataHistorySection(
      {required this.model, required this.onOpen, super.key});
  final CustomerKhataHistoryController model;
  final ValueChanged<CustomerKhataTransaction> onOpen;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: model,
      builder: (context, _) {
        final l = context.l10n;
        return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Row(children: [
                Expanded(
                    child:
                        CustomerReferenceSection(title: l.generalKhataRecent)),
                if (!model.expanded && model.items.length > 3)
                  TextButton(
                      onPressed: model.expand,
                      child: Text(l.generalKhataViewAll)),
              ]),
              if (model.busy) const LinearProgressIndicator(),
              if (model.failure != null) ...[
                Text(model.failure!.toMessage(l)),
                if (model.items.isNotEmpty) Text(l.generalKhataHistoryOld),
                Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                        onPressed: model.busy ? null : () => model.load(),
                        child: Text(l.subRetry))),
              ],
              if (model.loaded && model.items.isEmpty && model.failure == null)
                Text(l.generalKhataNoHistory),
              for (final row in model.visible)
                GeneralKhataTransactionCard(row: row, onTap: () => onOpen(row)),
              if (model.expanded && model.hasMore)
                Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                        onPressed:
                            model.busy ? null : () => model.load(more: true),
                        child: Text(l.customerSubMore))),
            ]);
      });
}

class GeneralKhataTransactionCard extends StatelessWidget {
  const GeneralKhataTransactionCard(
      {required this.row, required this.onTap, super.key});
  final CustomerKhataTransaction row;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n, personal = row.kind.value == 'PERSONAL';
    final incoming = row.direction.value == 'GOT',
        credit = row.direction.value == 'CREDIT';
    final color = personal
        ? incoming
            ? const Color(0xFF167C2E)
            : const Color(0xFFD9232F)
        : customerReferenceOrange;
    final label = row.isReversal
        ? l.generalKhataReversal
        : switch (row.direction.value) {
            'GOT' => l.generalKhataReceived,
            'GAVE' => l.generalKhataGiven,
            'CREDIT' => l.generalKhataLedgerCredit,
            _ => l.generalKhataLedgerDebit,
          };
    final amount =
        '${personal ? incoming ? '+' : '-' : ''}${subscriptionMoney(l, BigInt.parse(row.amountPaise))}';
    final details = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Text(row.accountName,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w900)),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          if (row.note.isNotEmpty)
            Text(row.note,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall),
        ]);
    final value = Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 3,
        children: [
          SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(amount,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w900, color: color))),
          Text(subscriptionDate(row.entryDate),
              style: Theme.of(context).textTheme.bodySmall),
        ]);
    return Card(
        margin: EdgeInsets.zero,
        elevation: 1,
        shadowColor: const Color(0x16000000),
        child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Row(children: [
                  ExcludeSemantics(
                      child: CircleAvatar(
                          radius: 21,
                          backgroundColor: color.withValues(alpha: .12),
                          child: Icon(
                              personal
                                  ? incoming
                                      ? Icons.south
                                      : Icons.north
                                  : credit
                                      ? Icons.receipt_long_outlined
                                      : Icons.shopping_cart_outlined,
                              color: color))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: MediaQuery.textScalerOf(context).scale(14) > 21
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 6,
                              children: [details, value])
                          : Row(children: [
                              Expanded(child: details),
                              const SizedBox(width: 6),
                              Expanded(child: value)
                            ])),
                ]))));
  }
}
