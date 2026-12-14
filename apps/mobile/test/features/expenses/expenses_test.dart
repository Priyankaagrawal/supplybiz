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
    await first.submit('CREATE', expenseInput());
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
    final router =
        createAppRouter(routing, initialLocation: '/customer/orders/expenses');
    addTearDown(router.dispose);
    addTearDown(routing.dispose);
    await tester.pumpWidget(ProviderScope(
        overrides: [customerExpensesProvider.overrideWith((ref) => m)],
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
    await reveal(tester, find.widgetWithText(FilterChip, 'App orders'));
    await tester.tap(find.widgetWithText(FilterChip, 'App orders'));
    await tester.pumpAndSettle();
    await reveal(tester, find.text('View order'));
    await tester.tap(find.text('View order'));
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.last.matchedLocation,
        '/customer/orders/$expenseOrderId');
    expect(tester.takeException(), isNull);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byType(CustomerExpensesPage), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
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
      await reveal(tester, find.text('Add outside expense'));
      await tester.tap(find.text('Add outside expense'));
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
      expect(fixture.writes.single.headers['Idempotency-Key'], isNotEmpty);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
