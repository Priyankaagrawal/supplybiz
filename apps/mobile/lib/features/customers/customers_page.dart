// S-V-12 / S-V-14 / T-029
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../core/l10n/l10n.dart';
import '../../core/network/app_failure.dart';
import '../../core/router/routes.dart';
import '../../core/storage/customer_device.dart';
import 'customers_controller.dart';
import 'customer_activity.dart';
import 'package:go_router/go_router.dart';

String customerFailure(AppLocalizations l, AppFailure f) => switch (f.code) {
      'DUPLICATE' => l.customersDuplicate,
      'PLAN_CUSTOMER_LIMIT' => l.customersLimitReached,
      'LINKED_MOBILE_IMMUTABLE' => l.customersLinkedMobile,
      _ => f.toMessage(l),
    };
String customerFilter(AppLocalizations l, String value) => switch (value) {
      'ACTIVE' => l.customersActive,
      'INACTIVE' => l.customersInactive,
      'SUBSCRIPTION' => l.customersSubscribed,
      _ => l.customersAll,
    };
String customerPayment(AppLocalizations l, String value) => switch (value) {
      'UPI' => l.customersUpi,
      'BANK' => l.customersBank,
      'WALLET' => l.customersWallet,
      _ => l.customersCash,
    };

class CustomerFeedback extends StatelessWidget {
  const CustomerFeedback({required this.model, this.onRetrySaved, super.key});
  final CustomersController model;
  final Future<void> Function()? onRetrySaved;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (model.busy) const SbSkeleton(lines: 2),
          if (model.failure != null)
            Semantics(
                liveRegion: true,
                child: Text(customerFailure(l, model.failure!))),
          if (model.cached) Text(l.customersOffline),
          if (model.pending != null) ...[
            Text(l.customersPending),
            SbButton(
                label: l.customersRetrySaved,
                onPressed:
                    model.busy ? null : onRetrySaved ?? model.retryPending),
          ],
        ]);
  }
}

class CustomersPage extends ConsumerWidget {
  const CustomersPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final model = ref.watch(customersProvider), l = context.l10n;
    final visible = model.visible;
    return SbScaffold(
        appBar: SbAppBar(title: Text(l.navCustomers), actions: [
          SbIconButton(
              icon: Icons.event_repeat,
              semanticLabel: l.subTitle,
              onPressed: () => context.push('/vendor/subscriptions'))
        ]),
        bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                child: SbButton(
                    label: l.customersAdd,
                    onPressed: model.canEdit
                        ? () =>
                            const VendorCustomerNewRoute().push<void>(context)
                        : null))),
        body: SafeArea(
          child: RefreshIndicator(
              onRefresh: model.load,
              child: NotificationListener<ScrollNotification>(
                  onNotification: (notice) {
                    if (notice.metrics.extentAfter < 120 &&
                        visible.length < model.filtered.length) {
                      model.more();
                    }
                    return false;
                  },
                  child: SbListView(
                      spacing: 8,
                      padding: const EdgeInsets.all(16),
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        CustomerFeedback(model: model),
                        if (model.failure != null)
                          SbButton(
                              label: l.authRetry,
                              variant: SbButtonVariant.secondary,
                              onPressed: model.busy ? null : model.load),
                        if (model.ready && model.customerLimit != null)
                          Text(l.customersCapacity(
                              model.activeCount, model.customerLimit!)),
                        SbFieldLabel(
                            label: l.customersSearch,
                            showLabel: false,
                            child: TextField(
                                decoration: InputDecoration(
                                  hintText: l.customersSearch,
                                ),
                                maxLength: 120,
                                onChanged: (value) =>
                                    model.query(value, model.filter))),
                        SbFieldLabel(
                            label: l.customersFilter,
                            child: DropdownButtonFormField<String>(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                style: SbFieldLabel.valueStyle(context),
                                iconSize: 20,
                                initialValue: model.filter,
                                isExpanded: true,
                                decoration: const InputDecoration(),
                                items: [
                                  for (final value in [
                                    'ALL',
                                    'ACTIVE',
                                    'SUBSCRIPTION',
                                    'INACTIVE'
                                  ])
                                    DropdownMenuItem(
                                        value: value,
                                        child: Text(customerFilter(l, value)))
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    model.query(model.search, value);
                                  }
                                })),
                        const SizedBox(height: 12),
                        if (!model.ready &&
                            !model.busy &&
                            model.failure == null)
                          const SbSkeleton(),
                        if (model.ready && visible.isEmpty)
                          SbEmpty(message: l.customersEmpty),
                        for (final customer in visible)
                          SbPanel(key: ValueKey(customer.id), children: [
                            Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                      backgroundColor: SbColors.peach,
                                      foregroundColor: SbColors.primaryStrong,
                                      child: Text(customer.name.isEmpty
                                          ? '?'
                                          : customer.name
                                              .substring(0, 1)
                                              .toUpperCase())),
                                  const SizedBox(width: 11),
                                  Expanded(
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          spacing: 4,
                                          children: [
                                        Semantics(
                                            header: true,
                                            child: Text(customer.name,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium)),
                                        Text(customer.mobile,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall),
                                        if (customer.address.isNotEmpty)
                                          Text(customer.address,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall),
                                      ])),
                                ]),
                            SbAdaptiveRow(
                                content: Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      SbStatusPill(
                                          label: customerFilter(
                                              l, customer.status.value),
                                          status: customer.status.value),
                                      Text(
                                          customer.userId == null
                                              ? l.customersOfflineAccount
                                              : l.customersLinked,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall),
                                    ]),
                                trailing: TextButton(
                                    style: TextButton.styleFrom(
                                        minimumSize: const Size(48, 48),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        textStyle: Theme.of(context)
                                            .textTheme
                                            .labelMedium),
                                    onPressed: () =>
                                        VendorCustomerRoute(customer.id)
                                            .push<void>(context),
                                    child: Text(l.customersView))),
                          ]),
                        if (visible.length < model.filtered.length)
                          SbButton(
                              label: l.customersMore, onPressed: model.more),
                      ]))),
        ));
  }
}

class CustomerDetailPage extends ConsumerWidget {
  const CustomerDetailPage({required this.id, super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final model = ref.watch(customersProvider),
        l = context.l10n,
        customer = model.find(id);
    return SbScaffold(
        appBar: SbAppBar(title: Text(l.customersDetail)),
        body: SafeArea(
            child: SbListView(padding: const EdgeInsets.all(16), children: [
          CustomerFeedback(model: model),
          if (model.failure != null)
            SbButton(
                label: l.authRetry,
                variant: SbButtonVariant.secondary,
                onPressed: model.busy ? null : model.load),
          if (customer == null) ...[
            if (!model.ready && model.failure == null) const SbSkeleton(),
            if (model.ready) Text(l.customersNotFound),
          ] else ...[
            Semantics(
                header: true,
                child: Text(customer.name,
                    style: Theme.of(context).textTheme.headlineSmall)),
            SelectableText(customer.mobile),
            Text(customerFilter(l, customer.status.value)),
            Text(customer.userId == null
                ? l.customersOfflineAccount
                : l.customersLinked),
            Text(customer.address.isEmpty
                ? l.customersNoAddress
                : customer.address),
            if (customer.email != null) Text(customer.email!),
            Text(
                '${l.customersPayment}: ${customerPayment(l, customer.preferredPayment.value)}'),
            SbActionGroup(children: [
              SbButton(
                  label: l.customersCall,
                  onPressed: () async {
                    final ok =
                        await const CustomerDevice().dial(customer.mobile);
                    if (!ok && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l.customersDialUnavailable)));
                    }
                  }),
              SbButton(
                  label: l.customersEdit,
                  variant: SbButtonVariant.secondary,
                  onPressed: model.canEdit
                      ? () => VendorCustomerEditRoute(id).push<void>(context)
                      : null),
              SbButton(
                  label: customer.status.value == 'ACTIVE'
                      ? l.customersDeactivate
                      : l.customersReactivate,
                  variant: SbButtonVariant.secondary,
                  onPressed: model.canEdit
                      ? () async {
                          final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (dialog) => AlertDialog(
                                      title: Text(l.customersStatusConfirm(
                                          customer.name)),
                                      content: Text(
                                          customer.status.value == 'ACTIVE'
                                              ? l.customersKeepHistory
                                              : l.customersCheckCapacity),
                                      actions: [
                                        TextButton(
                                            onPressed: () =>
                                                Navigator.pop(dialog, false),
                                            child: Text(l.productsCancel)),
                                        TextButton(
                                            onPressed: () =>
                                                Navigator.pop(dialog, true),
                                            child: Text(l.customersConfirm))
                                      ]));
                          if (confirmed == true &&
                              context.mounted &&
                              model.canEdit &&
                              identical(model, ref.read(customersProvider))) {
                            await model.save({
                              'status': customer.status.value == 'ACTIVE'
                                  ? 'INACTIVE'
                                  : 'ACTIVE'
                            }, id: id);
                          }
                        }
                      : null),
            ]),
            const SizedBox(height: 8),
            Tooltip(
                message: customer.status.value == 'ACTIVE'
                    ? l.vendorOrderAddressInfo
                    : l.checkoutInactive,
                child: SbButton(
                    label: l.customersAddOrder,
                    onPressed: model.canEdit &&
                            customer.status.value == 'ACTIVE'
                        ? () async {
                            await context.push<void>(
                                '/vendor/customers/${Uri.encodeComponent(id)}/order/new');
                            if (context.mounted &&
                                identical(model, ref.read(customersProvider))) {
                              await model.loadActivity(id);
                            }
                          }
                        : null)),
            CustomerActivity(id),
          ],
        ])));
  }
}
