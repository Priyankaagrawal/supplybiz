// T-107 / FR-133/134/296. Read-only English CMS; contacts intentionally unpublished.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import 'help_controller.dart';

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
  const HelpPage({super.key});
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
    return SbScaffold(
        appBar: SbAppBar(title: Text(l.helpTitle)),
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
                      if (m.downloadedAt != null)
                        Text(l.helpDownloaded(m.downloadedAt!
                            .toUtc()
                            .toIso8601String()
                            .replaceFirst('T', ' ')
                            .substring(0, 16))),
                      if (!m.busy && (m.failure != null || m.stale))
                        SbButton(
                            label: l.authRetry,
                            onPressed: m.busy ? null : m.load),
                      Text(l.helpTopics,
                          style: Theme.of(context).textTheme.titleLarge),
                      SbFilterBar(filters: [
                        SbFilterMenu<String>(
                            key: const ValueKey('help-topic-filter'),
                            label: l.helpTopics,
                            value: m.topic ?? '',
                            options: [
                              SbFilterOption('', l.helpAll),
                              for (final slug in {
                                if (m.topic != null) m.topic!,
                                ...m.topics
                              })
                                SbFilterOption(slug, helpTopic(l, slug)),
                            ],
                            onChanged: m.busy
                                ? null
                                : (slug) => m.load(
                                    topic: slug.isEmpty ? null : slug,
                                    offset: 0,
                                    all: slug.isEmpty)),
                      ]),
                      Text(l.helpFaqs,
                          style: Theme.of(context).textTheme.titleLarge),
                      if (v != null) ...[
                        if (v.items.isEmpty) Text(l.helpEmpty),
                        for (final row in v.items)
                          Card(
                              child: ExpansionTile(
                                  key: ValueKey(
                                      '${m.topic}:${m.offset}:${row.id}:${row.updatedAt}'),
                                  title: Text(row.question),
                                  subtitle: Text(helpTopic(l, row.topic)),
                                  childrenPadding: const EdgeInsets.all(16),
                                  expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [SelectableText(row.answer)])),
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
                      Text(l.helpContact,
                          style: Theme.of(context).textTheme.titleLarge),
                      Text(l.helpContactsUnavailable),
                      // TODO(Q-30): publish verified phone/email/hours before wiring contact intents.
                      // User explicitly requested TBD; never use fabricated numbers or email addresses.
                      SbActionGroup(children: [
                        SbButton(label: l.helpCall, onPressed: null),
                        SbButton(
              variant: SbButtonVariant.tertiary,label: l.helpEmail, onPressed: null)
                      ]),
                      Text(l.helpLegal,
                          style: Theme.of(context).textTheme.titleLarge),
                      SbButton(
              variant: SbButtonVariant.tertiary,
                          label: l.authTerms,
                          onPressed: () =>
                              context.push('/account/legal/TERMS')),
                      SbButton(
              variant: SbButtonVariant.tertiary,
                          label: l.authPrivacy,
                          onPressed: () =>
                              context.push('/account/legal/PRIVACY')),
                    ]))));
  }
}
