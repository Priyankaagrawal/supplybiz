import '../../support/form_finders.dart';
import 'package:supplybiz_mobile/features/auth/session_controller.dart';
import '../auth/auth_fixture.dart' show testAuthConfig;
// Simulated HTTP/SDK only. Real four-tier/order/link/ledger evidence is in stock-policy.postgres.spec.ts.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:supplybiz_mobile/core/config/app_environment.dart';
import 'package:supplybiz_mobile/core/router/app_router.dart';
import 'package:supplybiz_mobile/core/router/guards.dart';
import 'package:supplybiz_mobile/core/router/route_widgets.dart';
import 'package:supplybiz_mobile/core/router/routing_controller.dart';
import 'package:supplybiz_mobile/features/auth/auth_pages.dart';
import 'package:supplybiz_mobile/features/orders/orders_controller.dart';
import 'package:supplybiz_mobile/features/orders/orders_pages.dart';
import 'package:supplybiz_mobile/features/orders/vendor_order_reference.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/core/network/network_client.dart';
import 'package:supplybiz_mobile/features/customers/vendor_order_controller.dart';
import 'package:supplybiz_mobile/features/customers/vendor_order_page.dart';
import '../onboarding/onboarding_test.dart' show MemoryDrafts, TestSession;
import '../products/catalog_fixture.dart' show productJson, syntheticProductId;
import '../addresses/addresses_test.dart' show reveal;
import 'customer_fixture.dart' show customerJson, syntheticCustomerId;
import '../orders/orders_test.dart' show OrdersFixture, ordersClient, orderId;

Map<String, dynamic> vendorBody() => {
      'vendorCustomerId': syntheticCustomerId,
      'address': {
        'label': 'Synthetic delivery',
        'line1': 'Synthetic address',
        'line2': 'Synthetic street',
        'landmark': '',
        'city': 'Synthetic',
        'state': 'Synthetic',
        'pincode': '560001',
        'latitude': 12.97,
        'longitude': 77.59
      },
      'deliveryDate': '2026-11-14',
      'timeSlot': 'AM',
      'paymentMode': 'POD_CASH',
      'items': [
        {'productId': syntheticProductId, 'qty': 2}
      ]
    };

class VendorOrderFixture implements HttpClientAdapter {
  final calls = <RequestOptions>[], receipts = <String, Map<String, dynamic>>{};
  bool loseResponse = false;
  Completer<void>? quoteGate, createGate;
  String? reject;
  int commits = 0;
  Map<String, dynamic> parsed(RequestOptions o) => Map<String, dynamic>.from(
      o.data is String ? jsonDecode(o.data as String) as Map : o.data as Map);
  ResponseBody reply(Object value, [int status = 200]) =>
      ResponseBody.fromString(jsonEncode(value), status, headers: {
        Headers.contentTypeHeader: ['application/json']
      });
  Map<String, dynamic> bill(Map<String, dynamic> body) {
    final lines = (body['items'] as List).map((raw) {
      final line = raw as Map;
      return {
        'productId': line['productId'],
        'name': 'Synthetic Cow Milk',
        'unitValue': '1',
        'unitType': 'L',
        'qty': line['qty'],
        'unitPricePaise': '6010',
        'lineTotalPaise': '${6010 * (line['qty'] as int)}'
      };
    }).toList();
    final total = lines.fold<int>(
        0, (sum, line) => sum + int.parse(line['lineTotalPaise'] as String));
    return {
      'serverTime': '2026-11-13T10:00:00Z',
      'businessDate': '2026-11-13',
      'sameDayCutoff': null,
      'items': lines,
      'subtotalPaise': '$total',
      'deliveryChargePaise': '0',
      'discountPaise': '0',
      'totalPaise': '$total'
    };
  }

  @override
  Future<ResponseBody> fetch(
      RequestOptions o, Stream<Uint8List>? stream, Future<void>? cancel) async {
    calls.add(o);
    final path = o.uri.path;
    if (o.method == 'GET' && path.endsWith('/products')) {
      return reply({
        'items': [
          productJson(),
          productJson(
              id: '88888888-8888-4888-8888-888888888888',
              name: 'Synthetic second product')
        ],
        'total': 2
      });
    }
    if (o.method == 'GET' && path.contains('/vendor/customers/')) {
      return reply(customerJson());
    }
    if (path.endsWith('/checkout-options')) {
      return reply({
        'serverTime': '2026-11-13T10:00:00Z',
        'businessDate': '2026-11-13',
        'sameDayCutoff': null,
        'availableDates': ['2026-11-14'],
        'timeSlots': ['AM']
      });
    }
    if (path.endsWith('/quote')) {
      await quoteGate?.future;
      return reply(bill(parsed(o)));
    }
    if (path.endsWith('/vendor/orders') && o.method == 'POST') {
      if (reject != null) {
        return reply(
            {'code': reject}, reject == 'VENDOR_SUSPENDED' ? 403 : 409);
      }
      await createGate?.future;
      final key = o.headers['Idempotency-Key'] as String;
      if (!receipts.containsKey(key)) {
        commits++;
        final body = parsed(o);
        receipts[key] = {
          'id': '77777777-7777-4777-8777-777777777777',
          'orderNo': 'ORD00000001',
          'vendorId': '22222222-2222-4222-8222-222222222222',
          'status': 'NEW',
          'version': 1,
          'deliveryDate': body['deliveryDate'],
          'timeSlot': body['timeSlot'],
          'totalPaise': body['expectedTotalPaise'],
          'paymentMode': body['paymentMode'],
          'paymentStatus': 'UNPAID',
          'source': 'APP',
          'createdAt': '2026-11-13T10:00:00Z'
        };
      }
      if (loseResponse) {
        loseResponse = false;
        throw DioException(
            requestOptions: o, type: DioExceptionType.connectionError);
      }
      return reply(receipts[key]!, 201);
    }
    return reply({'code': 'NOT_FOUND'}, 404);
  }

  @override
  void close({bool force = false}) {}
}

(VendorOrderController, VoidCallback) harness(
    VendorOrderFixture fixture, MemoryDrafts store) {
  final client = NetworkClient(
      baseUrl: 'https://api.example.test',
      session: TestSession(),
      adapter: fixture,
      delay: (_) async {});
  final model = VendorOrderController(client, store,
      'synthetic:VENDOR:on-behalf:$syntheticCustomerId', syntheticCustomerId);
  var closed = false;
  void close() {
    if (closed) return;
    closed = true;
    model.dispose();
    client.close();
  }

  addTearDown(close);
  return (model, close);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
      'T-187 response loss/restart repeats the same encrypted request, date and key exactly once',
      () async {
    final fixture = VendorOrderFixture()..loseResponse = true,
        store = MemoryDrafts();
    final (first, close) = harness(fixture, store);
    await first.load();
    final body = vendorBody();
    await first.review(body);
    await first.place(body);
    expect(first.pending, isNotNull);
    expect(fixture.commits, 1);
    (body['items'] as List).first['qty'] = 9;
    expect(((first.pending!['body'] as Map)['items'] as List).first['qty'], 2);
    final saved = jsonEncode(first.pending);
    close();
    final (second, _) = harness(fixture, store);
    await second.load();
    expect(jsonEncode(second.pending), saved);
    fixture.reject = 'VENDOR_SUSPENDED';
    await second.retry();
    expect(second.pending, isNotNull);
    fixture.reject = null;
    await second.retry();
    expect(second.result!.orderNo, 'ORD00000001');
    expect(second.pending, isNull);
    expect(fixture.commits, 1);
    final requests = fixture.calls
        .where((r) => r.uri.path.endsWith('/vendor/orders'))
        .toList();
    expect(requests.map((r) => r.headers['Idempotency-Key']).toSet(),
        hasLength(1));
    expect(fixture.parsed(requests.first)['deliveryDate'], '2026-11-14');
    expect(fixture.parsed(requests.first), fixture.parsed(requests.last));
  });
  test(
      'T-187 storage failure prevents HTTP commit and price rejection allows a reviewed correction',
      () async {
    final fixture = VendorOrderFixture(), store = MemoryDrafts();
    final (model, _) = harness(fixture, store);
    await model.load();
    await model.review(vendorBody());
    store.fail = true;
    await model.place(vendorBody());
    expect(fixture.commits, 0);
    expect(fixture.calls.where((r) => r.uri.path.endsWith('/vendor/orders')),
        isEmpty);
    store.fail = false;
    fixture.reject = 'PRICE_CHANGED';
    await model.retry();
    expect(model.pending, isNull);
    expect(model.quote, isNull);
    expect(fixture.commits, 0);
    fixture.reject = null;
    await model.review(vendorBody());
    await model.place(vendorBody());
    expect(fixture.commits, 1);
  });
  testWidgets(
      'T-213 dashboard order drill-down opens confirmation without duplicating the shell',
      (tester) async {
    final access = RoutingController(
        access: const RouteAccess(
            signedIn: true,
            activeRole: AppRole.vendor,
            onboardingComplete: true));
    final http = ordersClient(OrdersFixture()), store = MemoryDrafts();
    final orders = VendorOrdersController(
        VendorOrdersApi(http.dio), store, 'drilldown:orders');
    final router = createAppRouter(access, initialLocation: '/vendor/orders');
    addTearDown(access.dispose);
    addTearDown(http.close);
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
        overrides: [
          authEnabledProvider.overrideWithValue(true),
          authConfigProvider.overrideWithValue(testAuthConfig),
          vendorOrdersProvider.overrideWith((ref) => orders),
        ],
        child: AppRoutingScope(
            controller: access,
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
    unawaited(router.push<void>('/vendor/dashboard-orders?filter=PENDING'));
    await tester.pumpAndSettle();
    tester
        .widget<VendorReferenceOrderCard>(
            find.byType(VendorReferenceOrderCard).first)
        .onOpen();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(VendorOrderPage), findsOneWidget);
    final l = tester.element(find.byType(VendorOrderPage)).l10n;
    await reveal(tester, find.text(l.ordersAccept));
    await tester.tap(find.text(l.ordersAccept));
    await tester.pumpAndSettle();
    expect(orders.details[orderId]?.status, 'ACCEPTED');
    expect(tester.takeException(), isNull);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(VendorOrdersPage), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
      'T-187 Vendor reviews and confirms a multi-field order through generated APIs',
      (tester) async {
    final fixture = VendorOrderFixture(), store = MemoryDrafts();
    final (model, _) = harness(fixture, store);
    final access = RoutingController(
        access: const RouteAccess(
            signedIn: true,
            activeRole: AppRole.vendor,
            onboardingComplete: true));
    final orderNetwork = ordersClient(OrdersFixture());
    final orders = VendorOrdersController(
        VendorOrdersApi(orderNetwork.dio), store, 'synthetic:orders');
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 740);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final router =
        createAppRouter(access, initialLocation: '/vendor/customers');
    addTearDown(access.dispose);
    addTearDown(orderNetwork.close);
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
        overrides: [
          authEnabledProvider.overrideWithValue(true),
          authConfigProvider.overrideWithValue(testAuthConfig),
          authAdapterProvider.overrideWithValue(fixture),
          vendorOrdersProvider.overrideWith((ref) => orders),
          vendorOrderProvider(syntheticCustomerId).overrideWith((ref) => model)
        ],
        child: AppRoutingScope(
            controller: access,
            environment: AppEnvironment.dev,
            child: MaterialApp.router(
                routerConfig: router,
                builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(textScaler: const TextScaler.linear(2)),
                    child: child!),
                theme: sbLightTheme(const Locale('en')),
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  ...SbLocalizations.delegates
                ],
                supportedLocales: AppLocalizations.supportedLocales))));
    await tester.pumpAndSettle();
    router.push<void>('/vendor/customers/$syntheticCustomerId/order/new');
    await tester.pumpAndSettle();
    final l = tester.element(find.byType(VendorCustomerOrderPage)).l10n;
    for (final entry in {
      l.addressArea: 'Synthetic street',
      l.onboardingCity: 'Synthetic',
      l.onboardingState: 'Synthetic',
      l.onboardingPincode: '560001',
      l.onboardingLatitude: '12.97',
      l.onboardingLongitude: '77.59'
    }.entries) {
      final field = labeledControl(TextFormField, entry.key);
      await reveal(tester, field);
      await tester.enterText(field, entry.value);
    }
    await reveal(tester, find.text(l.vendorOrderCheckAddress));
    await tester.tap(find.text(l.vendorOrderCheckAddress));
    await tester.pumpAndSettle();
    final chooser = labeledControl(
        DropdownButtonFormField<String>, l.vendorOrderAddProduct);
    await reveal(tester, chooser);
    await tester.tap(chooser);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Synthetic Cow Milk').last);
    await tester.pumpAndSettle();
    await reveal(tester, chooser);
    await tester.tap(chooser);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Synthetic second product').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await reveal(tester, find.text(l.checkoutQuote));
    fixture.quoteGate = Completer<void>();
    await tester.tap(find.text(l.checkoutQuote));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.takeException(), isNull);
    fixture.quoteGate!.complete();
    await tester.pumpAndSettle();
    expect(model.quote, isNotNull);
    await reveal(tester, find.text(l.vendorOrderConfirm));
    fixture.createGate = Completer<void>();
    await tester.tap(find.text(l.vendorOrderConfirm));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.takeException(), isNull);
    fixture.createGate!.complete();
    await tester.pumpAndSettle();
    expect(fixture.commits, 1);
    expect(model.result, isNotNull);
    expect(tester.takeException(), isNull);
    await reveal(tester, find.text(l.vendorOrderView));
    await tester.tap(find.text(l.vendorOrderView));
    await tester.pumpAndSettle();
    expect(find.byType(VendorOrderPage), findsOneWidget);
    expect(tester.takeException(), isNull);
    await reveal(tester, find.text(l.ordersAccept));
    await tester.tap(find.text(l.ordersAccept));
    await tester.pumpAndSettle();
    expect(orders.details[model.result!.id]?.status, 'ACCEPTED');
    expect(tester.takeException(), isNull);
    expect(router.routeInformationProvider.value.uri.path,
        '/vendor/orders/${model.result!.id}');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(VendorOrdersPage), findsOneWidget);
    expect(find.byType(VendorCustomerOrderPage), findsNothing);
    expect(fixture.commits, 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
