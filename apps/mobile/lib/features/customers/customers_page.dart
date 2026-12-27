// S-V-12 / S-V-14 / T-029
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../core/l10n/l10n.dart';
import '../../core/widgets/vendor_reference.dart';
import '../../core/router/role_menu_drawer.dart';
import '../../core/router/guards.dart';
import 'customer_reference.dart';
import 'customer_reference_accounts.dart';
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

class CustomersPage extends ConsumerStatefulWidget {
  const CustomersPage({super.key});
  @override
  ConsumerState<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends ConsumerState<CustomersPage> {
  final search = TextEditingController();
  CustomersController? source;
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = ref.watch(customersProvider), l = context.l10n;
    if (!identical(source, model)) {
      source = model;
      search.text = model.search;
    }
    final accounts = ref.watch(customerReferenceAccountsProvider).asData?.value;
    final visible = model.visible;
    final searching = model.search.isNotEmpty;
    return VendorReferenceFrame(
        contentMaxWidth: 1040,
        singleLineAction: true,
        actionBesideTitle: true,
        drawer: const RoleMenuDrawer(role: AppRole.vendor),
        title: searching ? l.vendorCustomerSearchTitle : l.navCustomers,
        subtitle: searching ? l.customersSearch : l.vendorCustomersSubtitle,
        headerIcon: searching ? Icons.search : Icons.people_outline,
        action: VendorAction(
            label: l.customersAdd,
            icon: Icons.add,
            outline: true,
            inline: true,
            onPressed: model.canEdit
                ? () => const VendorCustomerNewRoute().push<void>(context)
                : null),
        body: RefreshIndicator(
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
                    spacing: 10,
                    padding: const EdgeInsets.all(12),
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      CustomerFeedback(model: model),
                      if (model.failure != null)
                        SbButton(
                            label: l.authRetry,
                            variant: SbButtonVariant.secondary,
                            onPressed: model.busy ? null : model.load),
                      if (model.ready && !searching)
                        VendorSummaryGrid(singleRow: true, children: [
                          for (final stat in [
                            (
                              l.vendorCustomersTotal,
                              model.customers.length,
                              Icons.people_outline,
                              const Color(0xFF007AC2),
                              'ALL'
                            ),
                            (
                              l.customersActive,
                              model.activeCount,
                              Icons.event_available_outlined,
                              const Color(0xFF188329),
                              'ACTIVE'
                            ),
                            (
                              l.vendorCustomersSubscribed,
                              model.customers
                                  .where(
                                      (c) => model.subscriptions.contains(c.id))
                                  .length,
                              Icons.calendar_month_outlined,
                              vendorOrange,
                              'SUBSCRIPTION'
                            ),
                            (
                              l.customersInactive,
                              model.customers.length - model.activeCount,
                              Icons.person_off_outlined,
                              const Color(0xFFB3261E),
                              'INACTIVE'
                            ),
                          ])
                            VendorStatistic(
                                fitValue: true,
                                label: stat.$1,
                                value: '${stat.$2}',
                                icon: stat.$3,
                                iconColor: stat.$4,
                                onTap: () =>
                                    model.query(model.search, stat.$5)),
                        ]),
                      if (model.ready && model.customerLimit != null)
                        Text(
                            l.customersCapacity(
                                model.activeCount, model.customerLimit!),
                            style: Theme.of(context).textTheme.labelSmall),
                      Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                                child: SbFieldLabel(
                                    label: l.customersSearch,
                                    showLabel: false,
                                    child: TextField(
                                        key: const ValueKey('customer-search'),
                                        controller: search,
                                        decoration: InputDecoration(
                                            hintText: l.customersSearch,
                                            prefixIcon:
                                                const Icon(Icons.search),
                                            counterText: '',
                                            suffixIcon: searching
                                                ? IconButton(
                                                    tooltip: l
                                                        .vendorCustomerClearSearch,
                                                    onPressed: () {
                                                      search.clear();
                                                      model.query(
                                                          '', model.filter);
                                                    },
                                                    icon: const Icon(
                                                        Icons.cancel))
                                                : null),
                                        maxLength: 120,
                                        onChanged: (value) =>
                                            model.query(value, model.filter)))),
                            const SizedBox(width: 8),
                            PopupMenuButton<String>(
                                key: const ValueKey('customer-filter'),
                                tooltip:
                                    '${l.customersFilter}: ${customerFilter(l, model.filter)}',
                                initialValue: model.filter,
                                icon: Icon(Icons.filter_alt_outlined,
                                    color: model.filter == 'ALL'
                                        ? vendorOrange
                                        : vendorInk),
                                style: IconButton.styleFrom(
                                    minimumSize: const Size(48, 48),
                                    backgroundColor: const Color(0xFFFFEEE0),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14))),
                                itemBuilder: (_) => [
                                      for (final value in [
                                        'ALL',
                                        'ACTIVE',
                                        'SUBSCRIPTION',
                                        'INACTIVE'
                                      ])
                                        CheckedPopupMenuItem(
                                            value: value,
                                            checked: model.filter == value,
                                            child:
                                                Text(customerFilter(l, value))),
                                    ],
                                onSelected: (value) =>
                                    model.query(model.search, value)),
                          ]),
                      SbAdaptiveRow(
                          content: Semantics(
                              header: true,
                              child: Text(
                                  l.vendorCustomerResults(
                                      model.filtered.length),
                                  style:
                                      Theme.of(context).textTheme.titleSmall)),
                          trailing: TextButton.icon(
                              onPressed: () =>
                                  context.push('/vendor/subscriptions'),
                              icon: const Icon(Icons.event_repeat, size: 18),
                              label: Text(l.subTitle))),
                      if (model.filter != 'ALL')
                        Align(
                            alignment: Alignment.centerLeft,
                            child: InputChip(
                                label: Text(customerFilter(l, model.filter)),
                                onDeleted: () =>
                                    model.query(model.search, 'ALL'),
                                deleteButtonTooltipMessage:
                                    l.vendorCustomerClearFilter,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded)),
                      if (!model.ready && !model.busy && model.failure == null)
                        const SbSkeleton(),
                      if (model.ready && visible.isEmpty)
                        SbEmpty(message: l.customersEmpty),
                      for (final customer in visible)
                        VendorCustomerCard(
                            key: ValueKey(customer.id),
                            referenceList: true,
                            duePaise: accounts?[customer.id]?.duePaise ??
                                model.activityData[customer.id]?.duePaise,
                            customer: customer,
                            subscribed:
                                model.subscriptions.contains(customer.id),
                            statusLabel:
                                customerFilter(l, customer.status.value),
                            onOpen: () => VendorCustomerRoute(customer.id)
                                .push<void>(context),
                            orderAction: searching
                                ? Tooltip(
                                    message: customer.status.value == 'ACTIVE'
                                        ? l.vendorOrderAddressInfo
                                        : l.checkoutInactive,
                                    child: VendorCustomerIconAction(
                                        label: l.customersAddOrder,
                                        icon: Icons.add_shopping_cart,
                                        onPressed: model.canEdit &&
                                                customer.status.value ==
                                                    'ACTIVE'
                                            ? () async {
                                                await context.push<void>(
                                                    '/vendor/customers/${Uri.encodeComponent(customer.id)}/order/new');
                                                if (context.mounted &&
                                                    identical(
                                                        model,
                                                        ref.read(
                                                            customersProvider))) {
                                                  await model.loadActivity(
                                                      customer.id);
                                                }
                                              }
                                            : null))
                                : null),
                      if (visible.length < model.filtered.length)
                        SbButton(label: l.customersMore, onPressed: model.more),
                    ]))));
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
    return VendorReferenceFrame(
        contentMaxWidth: 960,
        title: l.customersDetail,
        headerIcon: Icons.person_outline,
        body: SbListView(padding: const EdgeInsets.all(12), children: [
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
            VendorCustomerCard(
                customer: customer,
                subscribed: model.subscriptions.contains(customer.id),
                statusLabel: customerFilter(l, customer.status.value),
                onOpen: null,
                selectable: true,
                fullAddress: true,
                callAction: VendorCustomerIconAction(
                    label: l.customersCall,
                    icon: Icons.phone_outlined,
                    onPressed: () async {
                      final ok =
                          await const CustomerDevice().dial(customer.mobile);
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(l.customersDialUnavailable)));
                      }
                    }),
                orderAction: Tooltip(
                    message: customer.status.value == 'ACTIVE'
                        ? l.vendorOrderAddressInfo
                        : l.checkoutInactive,
                    child: VendorCustomerIconAction(
                        label: l.customersAddOrder,
                        icon: Icons.add_shopping_cart,
                        onPressed: model.canEdit &&
                                customer.status.value == 'ACTIVE'
                            ? () async {
                                await context.push<void>(
                                    '/vendor/customers/${Uri.encodeComponent(id)}/order/new');
                                if (context.mounted &&
                                    identical(
                                        model, ref.read(customersProvider))) {
                                  await model.loadActivity(id);
                                }
                              }
                            : null))),
            if (customer.address.isEmpty) Text(l.customersNoAddress),
            if (customer.email != null) Text(customer.email!),
            Text(
                '${l.customersPayment}: ${customerPayment(l, customer.preferredPayment.value)}'),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  child: SbButton(
                      label: l.customersEdit,
                      size: SbButtonSize.large,
                      variant: SbButtonVariant.secondary,
                      onPressed: model.canEdit
                          ? () =>
                              VendorCustomerEditRoute(id).push<void>(context)
                          : null)),
              const SizedBox(width: 12),
              Expanded(
                  child: SbButton(
                      size: SbButtonSize.large,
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
                                                onPressed: () => Navigator.pop(
                                                    dialog, false),
                                                child: Text(l.productsCancel)),
                                            TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(dialog, true),
                                                child: Text(l.customersConfirm))
                                          ]));
                              if (confirmed == true &&
                                  context.mounted &&
                                  model.canEdit &&
                                  identical(
                                      model, ref.read(customersProvider))) {
                                await model.save({
                                  'status': customer.status.value == 'ACTIVE'
                                      ? 'INACTIVE'
                                      : 'ACTIVE'
                                }, id: id);
                              }
                            }
                          : null)),
            ]),
            CustomerActivity(id),
          ],
        ]));
  }
}
