import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/features/orders/orders_controller.dart';
import 'package:supplybiz_mobile/features/orders/vendor_order_management_page.dart';
import 'package:supplybiz_mobile/features/subscriptions/vendor_subscriptions_controller.dart';
import 'package:ui_kit/ui_kit.dart';
import '../onboarding/onboarding_test.dart' show MemoryDrafts;
import '../subscriptions/subscription_fixture.dart';
import '../subscriptions/vendor_subscriptions_test.dart' show subscriptionModel;
import 'orders_test.dart' show OrdersFixture, ordersClient;

class CountFixture extends OrdersFixture {
  @override
  Future<ResponseBody> fetch(RequestOptions request, Stream<Uint8List>? stream,
      Future<void>? cancel) async {
    requests.add(request);
    if (offline) {
      throw DioException(
          requestOptions: request, type: DioExceptionType.connectionError);
    }
    final status = request.queryParameters['tab'] == 'ONGOING'
        ? 'PENDING'
        : request.queryParameters['status'];
    const totals = {
      'ALL': 53,
      'PENDING': 33,
      'NEW': 25,
      'ACCEPTED': 8,
      'PREPARING': 0,
      'OUT_FOR_DELIVERY': 0,
      'DELIVERED': 13,
      'CANCELLED': 5,
      'FAILED': 2
    };
    return ResponseBody.fromString(
        jsonEncode({'items': [], 'total': totals[status]}), 200,
        headers: {
          Headers.contentTypeHeader: ['application/json']
        });
  }
}

void main() {
  test(
      'Counts use exact server totals, grouped cancelled/pending, search and date; failures are stale',
      () async {
    final fixture = CountFixture();
    final network = ordersClient(fixture);
    addTearDown(network.close);
    final orders = VendorOrdersController(
        VendorOrdersApi(network.dio), MemoryDrafts(), 'counts');
    final counts = VendorOrderCounts(orders.api, orders);
    addTearDown(counts.dispose);
    addTearDown(orders.dispose);
    orders.search = 'synthetic query';
    orders.date = DateTime.utc(2026, 12, 14);
    await counts.load();
    expect(orders.items, isEmpty);
    expect(counts.values['ALL'], 53);
    expect(counts.values['PENDING'], 33);
    expect(counts.values['CANCELLED'], 5);
    expect(counts.current, isTrue);
    expect(fixture.requests, hasLength(9));
    for (final request in fixture.requests) {
      expect(request.queryParameters['limit'], 1);
      expect(request.queryParameters['q'], 'synthetic query');
      expect(request.queryParameters['date'], '2026-12-14');
    }
    fixture.offline = true;
    await counts.load();
    expect(counts.failed, isTrue);
    expect(counts.current, isFalse);
    fixture.offline = false;
    orders.search = 'new query';
    await counts.load();
    expect(counts.current, isTrue);
    expect(counts.failed, isFalse);
    expect(fixture.requests.last.queryParameters['q'], 'new query');
  });
  for (final width in [320.0, 840.0]) {
    testWidgets(
        'Orders/Subscriptions tabs retain filters and show status counts at $width / 200%',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 950);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final fixture = SubscriptionFixture();
      fixture.rows.single['status'] = 'PENDING_APPROVAL';
      final subscriptions = subscriptionModel(fixture, MemoryDrafts());
      final client = ordersClient(OrdersFixture());
      final orders = VendorOrdersController(
          VendorOrdersApi(client.dio), MemoryDrafts(), 'tabs');
      addTearDown(subscriptions.client.close);
      addTearDown(client.close);
      await tester.runAsync(subscriptions.load);
      await tester.pumpWidget(ProviderScope(
          overrides: [
            vendorSubscriptionsProvider.overrideWith((ref) => subscriptions),
            vendorOrdersProvider.overrideWith((ref) => orders),
          ],
          child: MaterialApp(
              theme: sbLightTheme(const Locale('en')),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...SbLocalizations.delegates
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: const TextScaler.linear(2)),
                  child: child!),
              home: const VendorOrderManagementPage())));
      await tester.pumpAndSettle();
      expect(find.text('Orders (25)'), findsOneWidget);
      expect(find.text('Subscriptions (1)'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('vendor-subscriptions-tab')));
      await tester.pumpAndSettle();
      subscriptions.query('Synthetic', 'PENDING_APPROVAL');
      await tester.pumpAndSettle();
      expect(find.text('Pending approval (1)'), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('vendor-orders-tab')));
      await tester.pumpAndSettle();
      expect(find.text('New (25)'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('vendor-subscriptions-tab')));
      await tester.pumpAndSettle();
      expect(subscriptions.search, 'Synthetic');
      expect(subscriptions.filter, 'PENDING_APPROVAL');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
