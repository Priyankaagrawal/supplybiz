import 'package:supplybiz_mobile/features/auth/auth_pages.dart'
    show authEnabledProvider;
import 'package:supplybiz_mobile/features/orders/customer_orders_controller.dart';
import 'package:supplybiz_mobile/features/discovery/cart_controller.dart';
import 'package:supplybiz_mobile/features/auth/session_controller.dart';
import '../auth/auth_fixture.dart' show testAuthConfig;
import '../notifications/notification_fixture.dart' show NotificationSession;
import '../orders/customer_orders_test.dart' show CustomerOrdersFixture;
import '../orders/orders_test.dart' show ordersClient;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/core/network/network_client.dart';
import 'package:supplybiz_mobile/features/expenses/expenses_controller.dart';
import 'package:supplybiz_mobile/features/expenses/expenses_page.dart';
import 'package:ui_kit/ui_kit.dart';
import '../onboarding/onboarding_test.dart' show MemoryDrafts, TestSession;
import '../addresses/addresses_test.dart' show reveal;
import 'expense_fixture.dart';
import 'package:supplybiz_mobile/core/config/app_environment.dart';
import 'package:supplybiz_mobile/core/router/app_router.dart';
import 'package:supplybiz_mobile/core/router/guards.dart';
import 'package:supplybiz_mobile/core/router/route_widgets.dart';
import 'package:supplybiz_mobile/core/router/routing_controller.dart';

ExpensesController expenseModel(ExpenseFixture fixture, MemoryDrafts drafts,
    {String owner = 'synthetic:customer:expenses'}) {
  final client = NetworkClient(
      baseUrl: 'https://api.example.test',
      session: TestSession(),
      adapter: fixture,
      delay: (_) async {});
  addTearDown(client.close);
  return ExpensesController(CustomerExpensesApi(client.dio), drafts, owner);
}

Map<String, dynamic> expenseInput() => {
      'amountPaise': '12345',
      'date': '2026-12-14',
      'category': 'Groceries',
      'note': 'Synthetic groceries'
    };
Widget expenseApp(ExpensesController model, {double scale = 1}) =>
    ProviderScope(
        overrides: [customerExpensesProvider.overrideWith((ref) => model)],
        child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: sbLightTheme(const Locale('en')),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...SbLocalizations.delegates
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!),
            home: const CustomerExpensesPage()));
void main() {
  test(
      'delivered/manual totals stay separate from upcoming; filters/month and all pages load',
      () async {
    final fixture = ExpenseFixture();
    final m = expenseModel(fixture, MemoryDrafts());
    addTearDown(m.dispose);
    await m.load();
    expect(m.data!.summary.totalPaise, '3300');
    expect(m.data!.summary.upcomingPaise, '3000');
    expect(m.rows, hasLength(3));
    await m.load(selectedSource: 'SUBSCRIPTION');
    expect(m.rows.single.amountPaise, '1800');
    await m.load(selectedView: 'UPCOMING', selectedSource: 'ALL');
    expect(m.rows.single.amountPaise, '3000');
    await m.load(selectedMonth: '2026-11');
    expect(m.rows, isEmpty);
    expect(m.data!.summary.totalPaise, '0');
    for (var i = 0; i < 30; i++) {
      fixture.rows.add(expenseJson(
          id: '55555555-5555-4555-8555-${i.toString().padLeft(12, '0')}'));
    }
    await m.load(selectedMonth: '2026-12', selectedView: 'EXPENSES');
    expect(m.rows, hasLength(20));
    await m.load(more: true);
    expect(m.rows, hasLength(33));
    expect(m.hasMore, isFalse);
    expect(m.data!.summary.totalPaise, '18300');
  });
  test(
      'lost response retries identical key/body after recreation without duplicate expense',
      () async {
    final fixture = ExpenseFixture()..loseResponse = true,
        drafts = MemoryDrafts();
    final first = expenseModel(fixture, drafts);
    await first.load();
    await first.submit('CREATE', {...expenseInput(), 'kind': 'EARNING'});
    expect(fixture.commits, 1);
    expect(first.pending, isNotNull);
    final key = fixture.writes.last.headers['Idempotency-Key'];
    final body = fixture.writes.last.data;
    first.dispose();
    final restored = expenseModel(fixture, drafts);
    addTearDown(restored.dispose);
    await restored.load();
    expect(restored.canWrite, isFalse);
    await restored.retry();
    expect(fixture.commits, 1);
    expect(restored.pending, isNull);
    expect(restored.savedId, isNotNull);
    expect(fixture.writes.last.headers['Idempotency-Key'], key);
    expect(fixture.writes.last.data, body);
    expect(
        restored.rows.singleWhere((r) => r.id == restored.savedId).kind?.value,
        'EARNING');
    expect(restored.data!.summary.earningPaise, '12345');
    expect(restored.data!.summary.manualPaise, '500');
  });
  test(
      'saved acknowledgement survives refresh failure; edit/delete and authorization denial are safe',
      () async {
    final fixture = ExpenseFixture();
    final model = expenseModel(fixture, MemoryDrafts());
    addTearDown(model.dispose);
    await model.load();
    await model.submit('EDIT', {...expenseInput(), 'version': 1},
        id: externalId);
    expect(fixture.commits, 1);
    expect(model.failure, isNull);
    expect(model.rows.where((r) => r.id == externalId).single.amountPaise,
        '12345');
    await model.submit('DELETE', {'version': 2}, id: externalId);
    expect(model.rows.where((r) => r.id == externalId), isEmpty);
    fixture.failRefresh = true;
    await model.submit('CREATE', expenseInput());
    expect(model.savedId, isNotNull);
    expect(model.pending, isNull);
    expect(model.stale, isTrue);
    expect(model.canWrite, isFalse);
    fixture.denial = 403;
    await model.load();
    expect(model.rows, isEmpty);
    expect(model.data, isNull);
    expect(model.pending, isNull);
  });
  testWidgets(
      'Customer expense order link stays in one shell and returns to Expenses',
      (tester) async {
    final fixture = ExpenseFixture();
    final m = expenseModel(fixture, MemoryDrafts());
    await tester.runAsync(m.load);
    final routing = RoutingController()
      ..update(const RouteAccess(signedIn: true, activeRole: AppRole.customer));
    final ordersFixture = CustomerOrdersFixture();
    ordersFixture.rows.first['id'] = expenseOrderId;
    final ordersNetwork = ordersClient(ordersFixture);
    addTearDown(ordersNetwork.close);
    final ordersModel = CustomerOrdersController(
        CustomerOrdersApi(ordersNetwork.dio), MemoryDrafts(), 'expense-orders');
    final router =
        createAppRouter(routing, initialLocation: '/customer/orders/expenses');
    addTearDown(router.dispose);
    addTearDown(routing.dispose);
    await tester.pumpWidget(ProviderScope(
        overrides: [
          authEnabledProvider.overrideWithValue(true),
          authConfigProvider.overrideWithValue(testAuthConfig),
          authAdapterProvider.overrideWithValue(fixture),
          sessionProvider.overrideWith(() => NotificationSession()),
          cartProvider.overrideWith(
              (ref) => CartController(MemoryDrafts(), 'expense-cart')),
          customerOrdersProvider.overrideWith((ref) => ordersModel),
          customerExpensesProvider.overrideWith((ref) => m)
        ],
        child: AppRoutingScope(
            controller: routing,
            environment: AppEnvironment.dev,
            child: MaterialApp.router(
                routerConfig: router,
                theme: sbLightTheme(const Locale('en')),
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  ...SbLocalizations.delegates
                ],
                supportedLocales: AppLocalizations.supportedLocales))));
    await tester.pumpAndSettle();
    final sourceFilter = find.byKey(const ValueKey('expenses-source-filter'));
    await reveal(tester, sourceFilter);
    await tester.tap(sourceFilter);
    await tester.pumpAndSettle();
    await tester.tap(
        find.widgetWithText(CheckedPopupMenuItem<String>, 'App orders').last);
    await tester.pumpAndSettle();
    await reveal(tester, find.text('View order'));
    await tester.tap(find.text('View order'));
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.last.matchedLocation,
        '/customer/expenses/orders/$expenseOrderId');
    expect(find.byType(SbBottomNav), findsOneWidget);
    expect(ordersModel.details.containsKey(expenseOrderId), isTrue);
    expect(tester.takeException(), isNull);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byType(CustomerExpensesPage), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
      'T-201 View and Source menus retain independent filters and upcoming count',
      (tester) async {
    final fixture = ExpenseFixture();
    final current = expenseModel(fixture, MemoryDrafts());
    await tester.runAsync(current.load);
    await tester.pumpWidget(expenseApp(current));
    await tester.pumpAndSettle();
    Future<void> choose(String key, String label) async {
      final control = find.byKey(ValueKey(key));
      await reveal(tester, control);
      await tester.tap(control);
      await tester.pumpAndSettle();
      await tester
          .tap(find.widgetWithText(CheckedPopupMenuItem<String>, label).last);
      await tester.pumpAndSettle();
    }

    final bar = find.byType(SbFilterBar);
    await reveal(tester, bar);
    expect(tester.getSize(bar).height, 48);
    await choose('expenses-view-filter', 'Upcoming orders (1)');
    expect(current.view, 'UPCOMING');
    expect(current.rows.single.upcoming, isTrue);
    await choose('expenses-source-filter', 'Outside entries');
    expect(current.source, 'MANUAL');
    expect(current.view, 'UPCOMING');
    expect(current.rows, isEmpty);
    await choose('expenses-view-filter', 'Entries');
    expect(current.rows.single.id, externalId);
    expect(
        fixture.reads.last.queryParameters, containsPair('source', 'MANUAL'));
    expect(
        fixture.reads.last.queryParameters, containsPair('view', 'EXPENSES'));
    await choose('expenses-source-filter', 'All sources');
    expect(current.rows, hasLength(3));
    expect(fixture.writes, isEmpty);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'T-199 editing an earning restores its toggle and can convert it to an expense',
      (tester) async {
    final fixture = ExpenseFixture();
    fixture.rows.first['kind'] = 'EARNING';
    final model = expenseModel(fixture, MemoryDrafts());
    await tester.runAsync(model.load);
    await tester.pumpWidget(expenseApp(model));
    await tester.pumpAndSettle();
    final badge = find.byKey(const ValueKey('expense-kind:$externalId'));
    await reveal(tester, badge);
    expect(find.descendant(of: badge, matching: find.text('Earning')),
        findsOneWidget);
    final edit = find.widgetWithText(TextButton, 'Edit entry');
    await reveal(tester, edit);
    await tester.tap(edit);
    await tester.pumpAndSettle();
    expect(
        tester
            .widget<ChoiceChip>(
                find.byKey(const ValueKey('expense-editor-kind:EARNING')))
            .selected,
        isTrue);
    await tester.tap(find.byKey(const ValueKey('expense-editor-kind:EXPENSE')));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(TextButton, 'Save'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(model.failure, isNull);
    expect(model.rows.single.kind?.value, 'EXPENSE');
    expect(model.data!.summary.earningPaise, '0');
    expect(model.data!.summary.balancePaise, '-3300');
    await reveal(tester, badge);
    expect(find.descendant(of: badge, matching: find.text('Expense')),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  for (final width in [320.0, 840.0]) {
    testWidgets(
        'expense form and page fit $width at 200%, validate exact amount and persist one create',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 1000);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final fixture = ExpenseFixture(),
          m = expenseModel(fixture, MemoryDrafts());
      await tester.runAsync(m.load);
      await tester.pumpWidget(expenseApp(m, scale: 2));
      await tester.pumpAndSettle();
      for (final label in [
        'Monthly earnings',
        'Monthly expenses',
        'Monthly balance'
      ]) {
        await reveal(tester, find.text(label));
      }
      await reveal(tester, find.text('Add entry'));
      await tester.tap(find.text('Add entry'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Save'));
      await tester.pumpAndSettle();
      expect(fixture.writes, isEmpty);
      Future<void> fill(String key, String value) async {
        final field = find.byKey(ValueKey(key));
        await tester.ensureVisible(field);
        await tester.enterText(field, value);
        await tester.pumpAndSettle();
      }

      if (width == 320) {
        final toggle =
            find.byKey(const ValueKey('expense-editor-kind:EARNING'));
        await tester.ensureVisible(toggle);
        expect(tester.getSize(toggle).height, greaterThanOrEqualTo(48));
        await tester.tap(toggle);
        await tester.pumpAndSettle();
      }
      await fill('expense-amount', '123.45');
      await fill('expense-category', 'Groceries');
      await fill('expense-note', 'Synthetic groceries');
      await fill('expense-date', '0000-01-01');
      await tester.tap(find.widgetWithText(TextButton, 'Save'));
      await tester.pumpAndSettle();
      expect(fixture.writes, isEmpty);
      await fill('expense-date', '2026-12-14');
      await tester.runAsync(() async {
        await tester.tap(find.widgetWithText(TextButton, 'Save'));
        for (var i = 0; i < 100 && (fixture.commits == 0 || m.busy); i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
      });
      await tester.pumpAndSettle();
      expect(fixture.commits, 1);
      expect(m.failure, isNull);
      final body = jsonDecode(fixture.writes.single.data as String) as Map;
      expect(body['amountPaise'], '12345');
      expect(body['category'], 'Groceries');
      expect(body['kind'], width == 320 ? 'EARNING' : 'EXPENSE');
      final badge = find.byKey(
          const ValueKey('expense-kind:44444444-4444-4444-8444-444444444444'));
      await reveal(tester, badge);
      expect(
          find.descendant(
              of: badge,
              matching: find.text(width == 320 ? 'Earning' : 'Expense')),
          findsOneWidget);
      expect(fixture.writes.single.headers['Idempotency-Key'], isNotEmpty);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
