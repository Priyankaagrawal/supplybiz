// S-V-18 / S-C-26 / S-COM-09: role inbox, preferences and permission explanation.
import 'package:flutter/material.dart';
import '../../core/widgets/remaining_reference.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../core/l10n/l10n.dart';
import '../../core/widgets/compact_sections.dart';
import '../auth/session_controller.dart';
import '../onboarding/onboarding_controller.dart';
import 'notification_navigation.dart';
import 'notifications_controller.dart';
import 'push_gateway.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});
  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  String? _loadedRole;
  bool _permissionBusy = false;
  String? _permissionMessage;
  Future<void> _enable() async {
    final gateway = ref.read(pushGatewayProvider);
    if (!gateway.available || _permissionBusy) return;
    final uid = ref.read(sessionProvider).user?.id;
    if (uid == null ||
        !await confirmNotificationAction(
            context, context.l10n.notificationsPermissionBody)) {
      return;
    }
    if (!mounted || ref.read(sessionProvider).user?.id != uid) return;
    setState(() => _permissionBusy = true);
    try {
      final allowed = await gateway.permitted(request: true);
      if (!mounted || ref.read(sessionProvider).user?.id != uid) return;
      final key = '${ref.read(authConfigProvider).baseUrl}:$uid:push-consent';
      await ref.read(onboardingDraftsProvider).write(key, {'enabled': 'true'});
      if (!mounted || ref.read(sessionProvider).user?.id != uid) return;
      ref.read(pushRefreshProvider.notifier).state++;
      setState(() => _permissionMessage = allowed
          ? context.l10n.notificationsPermissionAllowed
          : context.l10n.notificationsPermissionDenied);
    } catch (_) {
      if (mounted) {
        setState(
            () => _permissionMessage = context.l10n.notificationsOpenFailed);
      }
    } finally {
      if (mounted) setState(() => _permissionBusy = false);
    }
  }

  String _label(String category) => switch (category) {
        'ORDERS' => context.l10n.navOrders,
        'PAYMENTS' => context.l10n.notificationsPayments,
        'DELIVERY' => context.l10n.notificationsDelivery,
        'SYSTEM' => context.l10n.notificationsSystem,
        _ => context.l10n.notificationsAll,
      };
  String _age(DateTime timestamp) {
    final age = DateTime.now().toUtc().difference(timestamp.toUtc());
    if (age.inMinutes < 1) return context.l10n.notificationsNow;
    if (age.inHours < 1) {
      return context.l10n.notificationsMinutes(age.inMinutes);
    }
    if (age.inDays < 1) return context.l10n.notificationsHours(age.inHours);
    return context.l10n.notificationsDays(age.inDays);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = ref.watch(sessionProvider).user;
    final model = ref.watch(notificationsProvider);
    final role = user?.activeRole?.value;
    if (role != _loadedRole && role != null && !model.busy) {
      _loadedRole = role;
      Future.microtask(() => model.load(role));
    }
    final enabled =
        !model.busy && !model.hasPending && user != null && model.role == role;
    final prefs = model.preferences;
    Widget preference(String name, bool value, void Function(bool) change) =>
        RemainingSwitchTile(
            secondary: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: remainingPeach,
                    borderRadius: BorderRadius.circular(11)),
                child: Icon(
                    name == _label('ORDERS')
                        ? Icons.shopping_cart_outlined
                        : name == _label('PAYMENTS')
                            ? Icons.account_balance_wallet_outlined
                            : name == _label('DELIVERY')
                                ? Icons.local_shipping_outlined
                                : Icons.settings_outlined,
                    color: remainingOrange,
                    size: 22)),
            title: Text(name),
            value: value,
            onChanged: enabled ? change : null,
            contentPadding: EdgeInsets.zero,
            materialTapTargetSize: MaterialTapTargetSize.padded);
    void save({bool? orders, bool? payments, bool? delivery, bool? system}) {
      if (prefs == null) return;
      model.save(NotificationPreferences(
          orders: orders ?? prefs.orders,
          payments: payments ?? prefs.payments,
          delivery: delivery ?? prefs.delivery,
          system: system ?? prefs.system));
    }

    return RemainingReferencePage(
      title: l10n.remainingSharedNotificationsTitle,
      subtitle: l10n.remainingSharedNotificationsSubtitle,
      icon: Icons.notifications_outlined,
      role: RemainingRole.account,
      appBar: SbAppBar(title: Text(l10n.routeNotifications)),
      body: SafeArea(
          child: RefreshIndicator(
        onRefresh: () async {
          if (role != null) await model.load(role, model.category);
        },
        child: SbListView(padding: const EdgeInsets.all(14), children: [
          if (user == null) Text(l10n.notificationsSignIn),
          if (model.busy) const LinearProgressIndicator(),
          if (model.failure != null) ...[
            Text(model.failure!.toMessage(l10n),
                semanticsLabel: model.failure!.toMessage(l10n)),
            SbButton(
                label: model.hasPending
                    ? l10n.notificationsRetrySaved
                    : l10n.notificationsRefresh,
                onPressed: model.busy
                    ? null
                    : () => model.hasPending
                        ? model.retry()
                        : model.load(role ?? 'CUSTOMER', model.category)),
          ],
          Row(children: [
            Expanded(
                child: Text(l10n.notificationsUnread(model.unread),
                    style: Theme.of(context).textTheme.titleMedium)),
            Row(mainAxisSize: MainAxisSize.min, children: [
              RemainingIconAction(
                  icon: Icons.done_all,
                  label: l10n.notificationsReadAll,
                  onPressed: enabled && model.unread > 0
                      ? () => model.read(role!)
                      : null),
              RemainingIconAction(
                  icon: Icons.delete_outline,
                  danger: true,
                  label: l10n.notificationsClear,
                  onPressed: enabled
                      ? () async {
                          if (await confirmNotificationAction(
                                  context, l10n.notificationsClearConfirm) &&
                              mounted &&
                              model.alive) {
                            await model.clear();
                          }
                        }
                      : null)
            ])
          ]),
          SbFilterBar(filters: [
            RemainingFilterChips<String>(
                key: const ValueKey('notifications-category-filter'),
                label: l10n.filterCategory,
                value: model.category,
                options: [
                  for (final category in [
                    'ALL',
                    'ORDERS',
                    'PAYMENTS',
                    if (role == 'VENDOR') 'DELIVERY',
                    'SYSTEM'
                  ])
                    SbFilterOption(category, _label(category))
                ],
                onChanged:
                    enabled ? (category) => model.load(role!, category) : null)
          ]),
          if (model.ready && model.items.isEmpty)
            CompactEmpty(
                message: l10n.notificationsEmpty,
                icon: Icons.notifications_none_outlined),
          for (final item in model.items)
            Card(
                child: Semantics(
                    button: true,
                    label: item.readAt == null
                        ? l10n.notificationsUnreadItem
                        : l10n.notificationsReadItem,
                    child: ListTile(
                      minVerticalPadding: 4,
                      leading: Icon(item.readAt == null
                          ? Icons.mark_email_unread_outlined
                          : Icons.drafts_outlined),
                      title: Text(item.title),
                      subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            Text(item.body),
                            Semantics(
                                label: DateFormat.yMMMd('en')
                                    .add_jm()
                                    .format(item.createdAt.toLocal()),
                                child: Text(_age(item.createdAt))),
                          ]),
                      onTap: enabled
                          ? () => openNotification(context, ref,
                              GoRouter.of(context), item.id, item.role.value)
                          : null,
                    ))),
          RemainingSection(title: l10n.notificationsPreferences, children: [
            Text(l10n.notificationsMandatory,
                style: Theme.of(context).textTheme.bodySmall),
            if (prefs != null) ...[
              preference(
                  _label('ORDERS'), prefs.orders, (v) => save(orders: v)),
              preference(
                  _label('PAYMENTS'), prefs.payments, (v) => save(payments: v)),
              if (role == 'VENDOR')
                preference(_label('DELIVERY'), prefs.delivery,
                    (v) => save(delivery: v)),
              preference(
                  _label('SYSTEM'), prefs.system, (v) => save(system: v)),
            ],
          ]),
          RemainingSection(title: l10n.uiPushAlerts, details: [
            Text(l10n.notificationsPermissionBody)
          ], children: [
            if (!ref.read(pushGatewayProvider).available)
              Text(l10n.notificationsUnavailable),
            if (_permissionMessage != null) Text(_permissionMessage!),
            SbButton(
                label: l10n.notificationsEnable,
                variant: SbButtonVariant.secondary,
                size: SbButtonSize.large,
                loading: _permissionBusy,
                onPressed: enabled && ref.read(pushGatewayProvider).available
                    ? _enable
                    : null),
          ]),
        ]),
      )),
    );
  }
}
