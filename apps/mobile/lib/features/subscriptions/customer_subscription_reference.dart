import 'customer_subscription_calendar.dart';
import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:intl/intl.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/customer_reference.dart';
import 'vendor_subscriptions_pages.dart'
    show subscriptionMoney, subscriptionStatus, subscriptionDays;

class CustomerSubscriptionHero extends StatelessWidget {
  const CustomerSubscriptionHero({required this.row, super.key});
  final SubscriptionRecord row;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Card(
        elevation: 1,
        shadowColor: const Color(0x16000000),
        child: Padding(
            padding: const EdgeInsets.all(10),
            child: LayoutBuilder(builder: (context, box) {
              final large = MediaQuery.textScalerOf(context).scale(14) > 21;
              final details = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 7,
                  children: [
                    Flex(
                        direction: large ? Axis.vertical : Axis.horizontal,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (large)
                            Text(row.productName,
                                style: Theme.of(context).textTheme.titleLarge)
                          else
                            Expanded(
                                child: Text(row.productName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge)),
                          const SizedBox(width: 4),
                          Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 5),
                              decoration: BoxDecoration(
                                  color: row.status == 'ACTIVE'
                                      ? const Color(0xFF078A15)
                                      : const Color(0xFFFFEFE3),
                                  borderRadius: BorderRadius.circular(22)),
                              child: Text(subscriptionStatus(l, row.status),
                                  style: TextStyle(
                                      color: row.status == 'ACTIVE'
                                          ? Colors.white
                                          : customerReferenceInk,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800)))
                        ]),
                    Text(l.customerRefSubscription,
                        style: Theme.of(context).textTheme.bodyMedium),
                    Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.event_available_outlined,
                              size: 19, color: customerReferenceOrange),
                          const SizedBox(width: 5),
                          Expanded(
                              child: Text(
                                  '${row.weekdays.length == 7 ? l.customerRefDaily : [
                                      for (final d in row.weekdays)
                                        subscriptionDays(l)[d.toInt() - 1]
                                    ].join(', ')}  |  ${l.subQuantityValue(row.qty, row.timeSlot)}'))
                        ]),
                    Wrap(spacing: 6, runSpacing: 4, children: [
                      Text(
                          l.subDaily(subscriptionMoney(
                              l, BigInt.parse(row.dailyAmountPaise))),
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text(
                          l.subMonthly(
                              subscriptionMoney(
                                  l, BigInt.parse(row.monthlyEstimatePaise)),
                              row.estimateMonth),
                          style: const TextStyle(
                              color: customerReferenceOrange,
                              fontWeight: FontWeight.w800))
                    ]),
                  ]);
              final art =
                  CustomerReferenceArt(label: row.productName, size: 82);
              return large
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 10,
                      children: [art, details])
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                          art,
                          const SizedBox(width: 10),
                          Expanded(child: details)
                        ]);
            })));
  }
}

class CustomerSubscriptionSection extends StatelessWidget {
  const CustomerSubscriptionSection(
      {required this.title, required this.child, super.key});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Card(
      margin: EdgeInsets.zero,
      child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [CustomerReferenceSection(title: title), child])));
}

/// Groups existing action widgets without replacing callbacks or state guards.
class CustomerSubscriptionActions extends StatelessWidget {
  const CustomerSubscriptionActions({required this.children, super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final large = MediaQuery.textScalerOf(context).scale(14) > 21;
        final count = large
            ? 1
            : box.maxWidth < 300
                ? 2
                : 4;
        final l = context.l10n;
        Widget? pauseResume;
        if (children.length == 6) {
          final pause = children[1] as SbButton,
              resume = children[2] as SbButton;
          pauseResume = PopupMenuButton<String>(
              tooltip: l.customerRefPauseResume,
              enabled: pause.onPressed != null || resume.onPressed != null,
              onSelected: (v) =>
                  (v == 'PAUSE' ? pause.onPressed : resume.onPressed)?.call(),
              itemBuilder: (_) => [
                    PopupMenuItem(
                        value: 'PAUSE',
                        enabled: pause.onPressed != null,
                        child: Text(l.customerRefPause)),
                    PopupMenuItem(
                        value: 'RESUME',
                        enabled: resume.onPressed != null,
                        child: Text(l.customerRefResume))
                  ],
              child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE8E5E9))),
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        const Icon(Icons.pause_circle_outline,
                            color: customerReferenceOrange, size: 28),
                        Text(l.customerRefPauseResume,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w800))
                      ])));
        }
        final tiles = children.length == 6
            ? [children[0], children[3], children[5], pauseResume!]
            : children.length == 5
                ? [children[0], children[3], children[1], children[2]]
                : children;
        return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final child in tiles)
                  SizedBox(
                      width: (box.maxWidth - (count - 1) * 8) / count,
                      child: Card(
                          margin: EdgeInsets.zero,
                          child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 6),
                              child: child)))
              ]),
              if (children.length >= 5)
                Align(alignment: Alignment.centerRight, child: children[4])
            ]);
      });
}

class CustomerSubscriptionCalendar extends StatelessWidget {
  const CustomerSubscriptionCalendar(
      {required this.row, required this.month, super.key});
  final SubscriptionRecord row;
  final DateTime month;
  @override
  Widget build(BuildContext context) => CustomerSubscriptionSection(
      title: context.l10n.customerSubCalendar,
      child: CustomerSkipCalendar(month: month, saved: row.skips.toSet()));
}

class CustomerSavedSkipSummary extends StatelessWidget {
  const CustomerSavedSkipSummary({required this.row, super.key});
  final SubscriptionRecord row;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final dates = row.skips.map((s) {
      final date = DateTime.tryParse(s);
      return date == null ? s : DateFormat('d MMM', 'en').format(date);
    }).join(', ');
    return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: const Color(0xFFFFF0E2),
            borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          const Icon(Icons.event_available_outlined,
              size: 32, color: customerReferenceOrange),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 5,
                  children: [
                Text('${l.customerRefSavedSkip}: ${row.skips.length}',
                    style: Theme.of(context).textTheme.titleSmall),
                if (dates.isNotEmpty) Text(dates)
              ]))
        ]));
  }
}
