// T-107 / FR-133/134/296. Read-only English CMS; contacts intentionally unpublished.
import 'package:flutter/material.dart';
import '../../core/widgets/remaining_reference.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import 'help_controller.dart';
import '../../core/widgets/vendor_utility_reference.dart';

String helpTopic(AppLocalizations l, String topic) => switch (topic) {
      'orders' => l.helpOrders,
      'payments' => l.helpPayments,
      'delivery' => l.helpDelivery,
      'account' => l.helpAccount,
      'kyc' => l.helpKyc,
      'general' => l.helpGeneral,
      _ => topic.replaceAll('-', ' '),
    };

class HelpPage extends ConsumerStatefulWidget {
  const HelpPage({super.key, this.vendor = false});
  final bool vendor;
  @override
  ConsumerState<HelpPage> createState() => _HelpState();
}

class _HelpState extends ConsumerState<HelpPage> {
  HelpController? initialized;
  @override
  Widget build(BuildContext context) {
    final m = ref.watch(helpProvider), l = context.l10n, v = m.value;
    if (initialized != m) {
      initialized = m;
      if (v == null || m.stale) Future.microtask(m.load);
    }
    final topicControls = SbFilterBar(filters: [
      SbFilterMenu<String>(
          key: const ValueKey('help-topic-filter'),
          label: l.helpTopics,
          value: m.topic ?? '',
          options: [
            SbFilterOption('', l.helpAll),
            for (final slug in {if (m.topic != null) m.topic!, ...m.topics})
              SbFilterOption(slug, helpTopic(l, slug)),
          ],
          onChanged: m.busy
              ? null
              : (slug) => m.load(
                  topic: slug.isEmpty ? null : slug,
                  offset: 0,
                  all: slug.isEmpty)),
    ]);
    IconData topicIcon(String slug) => switch (slug) {
          'general' => Icons.help_outline,
          'orders' => Icons.inventory_2_outlined,
          'payments' => Icons.account_balance_wallet_outlined,
          'delivery' => Icons.local_shipping_outlined,
          'account' => Icons.settings_outlined,
          'kyc' => Icons.verified_user_outlined,
          'plans' => Icons.workspace_premium_outlined,
          'customers' => Icons.groups_outlined,
          _ => Icons.help_outline,
        };
    Widget frame({required Widget body}) => widget.vendor
        ? VendorUtilityFrame(
            title: l.helpTitle,
            subtitle: l.refUtilityHelpSubtitle,
            icon: Icons.headset_mic_outlined,
            orange: true,
            body: body)
        : RemainingReferencePage(
            role: RemainingRole.customer,
            icon: Icons.headset_mic_outlined,
            appBar: SbAppBar(title: Text(l.helpTitle)),
            body: body);
    return frame(
        body: SafeArea(
            child: RefreshIndicator(
                onRefresh: m.load,
                child: SbListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: SbInsets.screen,
                    children: [
                      if (m.busy) const SbSkeleton(lines: 3),
                      if (m.failure != null)
                        Semantics(
                            liveRegion: true, child: Text(l.helpUnavailable)),
                      if (m.stale && v != null) Text(l.helpOffline),
                      if (m.cacheUnavailable) Text(l.helpCacheUnavailable),
                      if (m.downloadedAt != null) const SizedBox.shrink(),
                      if (!m.busy && (m.failure != null || m.stale))
                        SbButton(
                            label: l.authRetry,
                            onPressed: m.busy ? null : m.load),
                      LayoutBuilder(builder: (context, box) {
                        final title = Tooltip(
                            message: m.downloadedAt == null
                                ? l.helpTopics
                                : l.helpDownloaded(m.downloadedAt!
                                    .toUtc()
                                    .toIso8601String()
                                    .replaceFirst('T', ' ')
                                    .substring(0, 16)),
                            child: Text(l.helpTopics,
                                style: Theme.of(context).textTheme.titleLarge));
                        return MediaQuery.textScalerOf(context).scale(14) > 21
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 8,
                                children: [title, topicControls])
                            : Row(children: [
                                Expanded(child: title),
                                Flexible(child: topicControls)
                              ]);
                      }),
                      VendorTopicGrid(
                          compact: !widget.vendor,
                          items: [
                            for (final slug in m.topics)
                              (slug, helpTopic(l, slug), topicIcon(slug))
                          ],
                          selected: m.topic,
                          onSelect: m.busy
                              ? null
                              : (slug) => m.load(topic: slug, offset: 0)),
                      Text(l.helpFaqs,
                          style: Theme.of(context).textTheme.titleLarge),
                      if (v != null) ...[
                        if (v.items.isEmpty) Text(l.helpEmpty),
                        Card(
                            margin: EdgeInsets.zero,
                            child: Column(children: [
                              for (final row in v.items) ...[
                                ExpansionTile(
                                    key: ValueKey(
                                        '${m.topic}:${m.offset}:${row.id}:${row.updatedAt}'),
                                    title: Text(row.question),
                                    subtitle: Text(helpTopic(l, row.topic)),
                                    childrenPadding: const EdgeInsets.all(16),
                                    expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [SelectableText(row.answer)]),
                                if (row != v.items.last)
                                  const Divider(
                                      height: 1, indent: 14, endIndent: 14)
                              ]
                            ])),
                        Text(l.helpCount(
                            (m.offset + v.items.length)
                                .clamp(0, v.total)
                                .toInt(),
                            v.total)),
                        SbActionGroup(children: [
                          SbButton(
                              label: l.reportsPrevious,
                              onPressed: m.busy || m.offset == 0
                                  ? null
                                  : () => m.load(
                                      offset: (m.offset - 20)
                                          .clamp(0, 100000)
                                          .toInt())),
                          SbButton(
                              label: l.reportsNext,
                              onPressed: m.busy ||
                                      m.offset + 20 >= v.total ||
                                      m.offset + 20 > 100000
                                  ? null
                                  : () => m.load(offset: m.offset + 20)),
                        ]),
                      ],
                      const SizedBox(height: 16),
                      if (widget.vendor)
                        Text(l.helpContact,
                            style: Theme.of(context).textTheme.titleLarge),
                      widget.vendor
                          ? VendorUtilityContactCard(
                              call:
                                  SbButton(label: l.helpCall, onPressed: null),
                              email: SbButton(
                                  variant: SbButtonVariant.tertiary,
                                  label: l.helpEmail,
                                  onPressed: null),
                              hours: l.refUtilitySupportHours,
                              unavailable: l.helpContactsUnavailable)
                          : RemainingSection(
                              title: l.helpContact,
                              icon: Icons.headset_mic_outlined,
                              children: [
                                  Text(l.helpContactsUnavailable,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall),
                                  RemainingActions(children: [
                                    SbButton(
                                        label: l.helpCall, onPressed: null),
                                    SbButton(
                                        variant: SbButtonVariant.tertiary,
                                        label: l.helpEmail,
                                        onPressed: null)
                                  ])
                                ]),
                      Text(l.helpLegal,
                          style: Theme.of(context).textTheme.titleLarge),
                      VendorUtilityActions(children: [
                        Card(
                            margin: EdgeInsets.zero,
                            child: SbButton(
                                variant: SbButtonVariant.tertiary,
                                label: l.authTerms,
                                onPressed: () =>
                                    context.push('/account/legal/TERMS'))),
                        Card(
                            margin: EdgeInsets.zero,
                            child: SbButton(
                                variant: SbButtonVariant.tertiary,
                                label: l.authPrivacy,
                                onPressed: () =>
                                    context.push('/account/legal/PRIVACY')))
                      ]),
                    ]))));
  }
}
