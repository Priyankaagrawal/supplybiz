// S-C-Expenses / T-197. Purchase costs, not payments or Khata balances.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/customer_reference.dart';
import '../../core/router/routes.dart';
import '../sales/sales_controller.dart' show saleRupees, saleDecimal;
import '../subscriptions/vendor_subscriptions_controller.dart'
    show subscriptionParseDate;
import '../subscriptions/vendor_subscriptions_pages.dart'
    show subscriptionMoney;
import 'expenses_controller.dart';

String expenseSource(AppLocalizations l, String source) => switch (source) {
      'ORDER' => l.expensesOrders,
      'SUBSCRIPTION' => l.expensesSubscriptions,
      'MANUAL' => l.expensesOutsideEntries,
      _ => l.customersAll,
    };

class CustomerExpensesPage extends ConsumerStatefulWidget {
  const CustomerExpensesPage({super.key});
  @override
  ConsumerState<CustomerExpensesPage> createState() => _ExpensesState();
}

class _ExpensesState extends ConsumerState<CustomerExpensesPage>
    with WidgetsBindingObserver {
  final month = TextEditingController();
  ExpensesController? initialized;
  String? monthError, displayedMonth;
  bool editing = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    month.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      ref.read(customerExpensesProvider).load();
    }
  }

  Future<void> edit(ExpensesController model, {ExpenseRecord? row}) async {
    if (editing || !model.canWrite) return;
    editing = true;
    final result = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (_) => ExpenseEditor(
            model: model, row: row, businessDate: model.data!.businessDate));
    editing = false;
    if (!mounted ||
        result == null ||
        !identical(model, ref.read(customerExpensesProvider)) ||
        !model.canWrite) {
      return;
    }
    await model.submit(row == null ? 'CREATE' : 'EDIT', result, id: row?.id);
  }

  Future<void> remove(ExpensesController model, ExpenseRecord row) async {
    final l = context.l10n;
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
                title: Text(l.expensesDelete),
                content: Text(l.expensesDeleteConfirm),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(dialog, false),
                      child: Text(l.productsCancel)),
                  TextButton(
                      onPressed: () => Navigator.pop(dialog, true),
                      child: Text(l.customersConfirm))
                ]));
    if (!mounted ||
        confirmed != true ||
        !identical(model, ref.read(customerExpensesProvider)) ||
        !model.canWrite) {
      return;
    }
    await model.submit('DELETE', {'version': row.version}, id: row.id);
  }

  @override
  Widget build(BuildContext context) {
    final m = ref.watch(customerExpensesProvider), l = context.l10n;
    if (initialized != m) {
      initialized = m;
      month.clear();
      displayedMonth = null;
      Future.microtask(m.load);
    }
    if (m.month != null && m.month != displayedMonth) {
      month.text = m.month!;
      displayedMonth = m.month;
    }
    String money(String value) => subscriptionMoney(l, BigInt.parse(value));
    var metricIndex = 0;
    Widget metric(String label, String value) => CustomerReferenceMetric(
        label: label, value: money(value), index: metricIndex++);
    return CustomerReferenceFrame(
        appBar: SbAppBar(title: Text(l.expensesTitle)),
        body: SafeArea(
            child: RefreshIndicator(
                onRefresh: m.load,
                child: SbListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: SbInsets.screen,
                    children: [
                      Text(l.expensesBasis),
                      SbAdaptiveRow(
                          content: SbFieldLabel(
                              label: l.expensesMonth,
                              child: TextField(
                                  key: const ValueKey('expenses-month'),
                                  controller: month,
                                  enabled: !m.busy,
                                  decoration: InputDecoration(
                                      hintText: l.expensesMonthHint,
                                      errorText: monthError))),
                          trailing: TextButton(
                              onPressed: m.busy
                                  ? null
                                  : () {
                                      final value = month.text.trim();
                                      if (!RegExp(r'^[0-9]{4}-(0[1-9]|1[0-2])$')
                                              .hasMatch(value) ||
                                          int.parse(value.substring(0, 4)) <
                                              1) {
                                        setState(
                                            () => monthError = l.subInvalid);
                                        return;
                                      }
                                      setState(() => monthError = null);
                                      m.load(selectedMonth: value);
                                    },
                              child: Text(l.expensesApply))),
                      if (m.busy) const SbSkeleton(lines: 2),
                      if (m.savedId != null)
                        Semantics(
                            liveRegion: true, child: Text(l.expensesSaved)),
                      if (m.failure != null)
                        Semantics(
                            liveRegion: true,
                            child: Text(m.failure!.toMessage(l))),
                      if (m.stale) Text(l.expensesStale),
                      if (m.pending != null) ...[
                        Text(l.expensesPending),
                        SbButton(
                            label: l.subRetry,
                            onPressed: m.busy ? null : m.retry),
                      ],
                      if (m.failure != null || m.stale)
                        TextButton(
                            onPressed: m.busy ? null : m.load,
                            child: Text(l.authRetry)),
                      if (m.data != null) ...[
                        CustomerReferenceMetricRow(children: [
                          metric(l.expensesMonthlyEarnings,
                              m.data!.summary.earningPaise ?? '0'),
                          metric(l.expensesMonthlyExpenses,
                              m.data!.summary.totalPaise),
                          metric(
                              l.expensesMonthlyBalance,
                              m.data!.summary.balancePaise ??
                                  (-BigInt.parse(m.data!.summary.totalPaise))
                                      .toString()),
                        ]),
                        Text(l.expensesBalanceHelp),
                        SbMetricGrid(children: [
                          metric(l.expensesOrders, m.data!.summary.orderPaise),
                          metric(l.expensesSubscriptions,
                              m.data!.summary.subscriptionPaise),
                          metric(l.expensesOther, m.data!.summary.manualPaise),
                          metric(
                              l.expensesUpcoming, m.data!.summary.upcomingPaise)
                        ]),
                      ],
                      SbButton(
                          label: l.expensesAdd,
                          onPressed: m.canWrite ? () => edit(m) : null,
                          icon: Icons.add),
                      SbFilterBar(filters: [
                        SbFilterMenu<String>(
                            key: const ValueKey('expenses-view-filter'),
                            label: l.filterView,
                            value: m.view,
                            options: [
                              SbFilterOption('EXPENSES', l.expensesEntries),
                              SbFilterOption(
                                  'UPCOMING',
                                  m.data == null
                                      ? l.expensesUpcoming
                                      : l.vendorManagementCount(
                                          l.expensesUpcoming,
                                          m.data!.summary.upcomingCount)),
                            ],
                            onChanged: m.busy
                                ? null
                                : (value) => m.load(selectedView: value)),
                        SbFilterMenu<String>(
                            key: const ValueKey('expenses-source-filter'),
                            label: l.filterSource,
                            value: m.source,
                            options: [
                              for (final source in [
                                'ALL',
                                'ORDER',
                                'SUBSCRIPTION',
                                'MANUAL'
                              ])
                                SbFilterOption(
                                    source,
                                    source == 'ALL'
                                        ? l.filterAllSources
                                        : expenseSource(l, source))
                            ],
                            onChanged: m.busy
                                ? null
                                : (value) => m.load(selectedSource: value)),
                      ]),
                      if (m.view == 'UPCOMING') Text(l.expensesUpcomingHelp),
                      if (!m.busy && m.failure == null && m.rows.isEmpty)
                        SbEmpty(message: l.expensesEmpty),
                      for (final row in m.rows)
                        SbPanel(padding: SbSpacing.card, gap: 4, children: [
                          if (row.source_.value == 'MANUAL')
                            _ExpenseCardHeader(
                              key: ValueKey('expense-header:${row.id}'),
                              title: row.category,
                              amount: money(row.amountPaise),
                              onEdit:
                                  m.canWrite ? () => edit(m, row: row) : null,
                              onDelete:
                                  m.canWrite ? () => remove(m, row) : null,
                            )
                          else
                            SbAdaptiveRow(
                                content: Text(
                                    row.source_.value == 'MANUAL'
                                        ? row.category
                                        : row.vendorName ?? l.homeVendor,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium),
                                trailing: Text(money(row.amountPaise),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium)),
                          SbMetadata(children: [
                            Chip(
                              key: ValueKey('expense-kind:${row.id}'),
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.compact,
                              avatar: Icon(
                                  row.kind?.value == 'EARNING'
                                      ? Icons.south_west
                                      : Icons.north_east,
                                  size: 18,
                                  color: row.kind?.value == 'EARNING'
                                      ? const Color(0xFF16743B)
                                      : const Color(0xFFAC3D0B)),
                              backgroundColor: row.kind?.value == 'EARNING'
                                  ? const Color(0xFFE8F7ED)
                                  : const Color(0xFFFFEFE4),
                              label: Text(row.kind?.value == 'EARNING'
                                  ? l.expensesEarning
                                  : l.expensesExpense),
                            ),
                            Text(
                                '${row.date} - ${expenseSource(l, row.source_.value)}'),
                            if (row.orderNo != null)
                              Text(l.homeOrder(row.orderNo!)),
                          ]),
                          if (row.note.isNotEmpty) Text(row.note),
                          if (row.source_.value != 'MANUAL')
                            Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: TextButton(
                                    onPressed: row.orderId == null
                                        ? null
                                        : () => CustomerExpenseOrderRoute(
                                                row.orderId!)
                                            .push<void>(context),
                                    child: Text(l.ordersOpen))),
                        ]),
                      if (m.hasMore)
                        SbButton(
                            label: l.expensesMore,
                            onPressed:
                                m.busy ? null : () => m.load(more: true)),
                    ]))));
  }
}

class _ExpenseCardHeader extends StatelessWidget {
  const _ExpenseCardHeader(
      {required this.title,
      required this.amount,
      required this.onEdit,
      required this.onDelete,
      super.key});
  final String title, amount;
  final VoidCallback? onEdit, onDelete;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final style = Theme.of(context).textTheme.titleMedium;
        final titleWidget = Text(title, style: style);
        final amountWidget = SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Text(amount, style: style));
        final large = box.maxWidth < 300 ||
            MediaQuery.textScalerOf(context).scale(14) > 21;
        return Row(
            crossAxisAlignment:
                large ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              Expanded(
                  child: large
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [titleWidget, amountWidget])
                      : Row(children: [
                          Expanded(flex: 3, child: titleWidget),
                          const SizedBox(width: 8),
                          Flexible(flex: 2, child: amountWidget)
                        ])),
              const SizedBox(width: 4),
              IconButton(
                  tooltip: context.l10n.expensesEdit,
                  onPressed: onEdit,
                  style: IconButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: customerReferenceOrange),
                  icon: const Icon(Icons.edit_outlined, size: 22)),
              IconButton(
                  tooltip: context.l10n.expensesDelete,
                  onPressed: onDelete,
                  style: IconButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: Theme.of(context).colorScheme.error),
                  icon: const Icon(Icons.delete_outline, size: 22)),
            ]);
      });
}

class ExpenseEditor extends StatefulWidget {
  const ExpenseEditor(
      {required this.model, required this.businessDate, this.row, super.key});
  final ExpensesController model;
  final String businessDate;
  final ExpenseRecord? row;
  @override
  State<ExpenseEditor> createState() => _EditorState();
}

class _EditorState extends State<ExpenseEditor> {
  final form = GlobalKey<FormState>();
  late final TextEditingController amount, date, category, note;
  late String kind;
  @override
  void initState() {
    super.initState();
    final row = widget.row;
    kind = row?.kind?.value ?? 'EXPENSE';
    amount = TextEditingController(
        text: row == null ? '' : saleDecimal(BigInt.parse(row.amountPaise)));
    date = TextEditingController(text: row?.date ?? widget.businessDate);
    category = TextEditingController(text: row?.category ?? '');
    note = TextEditingController(text: row?.note ?? '');
  }

  @override
  void dispose() {
    amount.dispose();
    date.dispose();
    category.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: widget.model,
      builder: (context, _) {
        final l = context.l10n;
        return CustomerReferenceDialog(
            title: Text(
                widget.row == null ? l.refIncomeExpenseEntry : l.expensesEdit),
            content: SizedBox(
                width: 440,
                child: SingleChildScrollView(
                    child: Form(
                        key: form,
                        child: Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 8,
                            children: [
                              Wrap(spacing: 8, runSpacing: 8, children: [
                                for (final value in ['EXPENSE', 'EARNING'])
                                  ChoiceChip(
                                    key: ValueKey('expense-editor-kind:$value'),
                                    label: Text(value == 'EARNING'
                                        ? l.expensesEarning
                                        : l.expensesExpense),
                                    selected: kind == value,
                                    showCheckmark: false,
                                    selectedColor: customerReferenceOrange,
                                    labelStyle: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: kind == value
                                            ? Colors.white
                                            : customerReferenceInk),
                                    onSelected: widget.model.canWrite
                                        ? (_) => setState(() => kind = value)
                                        : null,
                                  ),
                              ]),
                              if (widget.model.busy)
                                const LinearProgressIndicator(),
                              if (widget.model.failure != null) ...[
                                Text(widget.model.failure!.toMessage(l)),
                                TextButton(
                                    onPressed: widget.model.busy
                                        ? null
                                        : widget.model.load,
                                    child: Text(l.authRetry)),
                              ],
                              SbFieldLabel(
                                  label: l.expensesAmount,
                                  child: TextFormField(
                                      key: const ValueKey('expense-amount'),
                                      controller: amount,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                              decimal: true),
                                      validator: (value) {
                                        final parsed =
                                            saleRupees(value?.trim() ?? '');
                                        return parsed == null ||
                                                parsed <= BigInt.zero
                                            ? l.subInvalid
                                            : null;
                                      })),
                              SbFieldLabel(
                                  label: l.expensesDate,
                                  child: TextFormField(
                                      key: const ValueKey('expense-date'),
                                      controller: date,
                                      validator: (value) {
                                        final parsed = subscriptionParseDate(
                                            value?.trim() ?? '');
                                        return parsed == null || parsed.year < 1
                                            ? l.subInvalid
                                            : null;
                                      })),
                              SbFieldLabel(
                                  label: l.expensesCategory,
                                  controller: category,
                                  maxLength: 60,
                                  child: TextFormField(
                                      key: const ValueKey('expense-category'),
                                      controller: category,
                                      maxLength: 60,
                                      decoration: InputDecoration(
                                          counterText: SbFieldLabel.counterText(
                                              category)),
                                      validator: (value) =>
                                          value == null || value.trim().isEmpty
                                              ? l.subInvalid
                                              : null)),
                              SbFieldLabel(
                                  label: l.expensesNote,
                                  controller: note,
                                  maxLength: 500,
                                  child: TextFormField(
                                      key: const ValueKey('expense-note'),
                                      controller: note,
                                      maxLength: 500,
                                      maxLines: 3,
                                      decoration: InputDecoration(
                                          counterText:
                                              SbFieldLabel.counterText(note)))),
                              Text(l.expensesExternalHelp),
                            ])))),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l.productsCancel)),
              TextButton(
                  onPressed: !widget.model.canWrite
                      ? null
                      : () {
                          if (form.currentState!.validate()) {
                            Navigator.pop(context, <String, dynamic>{
                              'kind': kind,
                              'amountPaise':
                                  saleRupees(amount.text.trim()).toString(),
                              'date': date.text.trim(),
                              'category': category.text.trim(),
                              'note': note.text.trim(),
                              if (widget.row != null)
                                'version': widget.row!.version
                            });
                          }
                        },
                  child: Text(l.subSave)),
            ]);
      });
}
