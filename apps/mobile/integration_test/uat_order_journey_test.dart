// T-178 pilot: real loopback API/PostgreSQL; no fake HTTP adapter.
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:integration_test/integration_test.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:supplybiz_mobile/core/network/network_client.dart';
import 'package:supplybiz_mobile/core/storage/app_storage.dart';
import 'package:supplybiz_mobile/core/storage/secure_store.dart';
import 'package:supplybiz_mobile/features/onboarding/onboarding_controller.dart';
import 'package:supplybiz_mobile/features/discovery/cart_controller.dart';
import 'package:supplybiz_mobile/features/checkout/checkout_controller.dart';
import 'package:supplybiz_mobile/features/orders/orders_controller.dart';
import 'package:supplybiz_mobile/features/orders/orders_pages.dart';
import 'package:supplybiz_mobile/features/deliveries/deliveries_controller.dart';
import 'package:supplybiz_mobile/features/khata/customer_khata_controller.dart';
import 'package:ui_kit/ui_kit.dart';
import '../test/features/checkout/checkout_test.dart' show checkoutApp;
import '../test/features/orders/orders_test.dart' show ordersApp;
import '../test/features/deliveries/deliveries_test.dart' show deliveriesApp;
import '../test/features/khata/customer_khata_test.dart' as khata;

class _UatSession implements NetworkSession {
  _UatSession(this.accessToken);
  @override
  String? accessToken;
  @override
  Future<void> clear() async {
    accessToken = null;
  }

  @override
  Future<void> refresh() async =>
      throw StateError('UAT session expired; no sign-in claim');
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
      'T-178 Android checkout/recreation/vendor delivery/Khata over real HTTP and SQL',
      (tester) async {
    expect(kDebugMode, isTrue,
        reason: 'Synthetic fixture entrypoint is debug-only');
    final fixtureFile = File(
        '${(await getApplicationSupportDirectory()).path}/t178-fixture.json');
    final outer =
        jsonDecode(await fixtureFile.readAsString()) as Map<String, dynamic>;
    await fixtureFile.delete();
    final fixture =
        jsonDecode(outer['T178_FIXTURE'] as String) as Map<String, dynamic>;
    final base = Uri.parse(fixture['baseUrl'] as String);
    expect(
        base.scheme == 'http' &&
            base.host == '127.0.0.1' &&
            base.port == 18780 &&
            base.path == '/api/v1',
        isTrue);
    final buyer = NetworkClient(
        baseUrl: base.origin,
        session: _UatSession(fixture['customerToken'] as String));
    final vendor = NetworkClient(
        baseUrl: base.origin,
        session: _UatSession(fixture['vendorToken'] as String));
    final control = Dio(BaseOptions(
        baseUrl: 'http://127.0.0.1:18780',
        followRedirects: false,
        headers: {'x-t178-key': fixture['capability']},
        receiveTimeout: const Duration(seconds: 15)));
    final dir = await Directory.systemTemp.createTemp('supplybiz-t178-');
    final storage = AppStorage(
        secrets: SecureStore(
            backend: FlutterSecureStorage(
                aOptions: AndroidOptions(
                    resetOnError: false,
                    storageNamespace: 't178-${fixture['productId']}'))),
        directory: () async => dir);
    addTearDown(() async {
      buyer.close();
      vendor.close();
      control.close(force: true);
      await storage.wipeOnLogout();
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    Future<void> until(bool Function() ready, String phase) async {
      for (var i = 0; i < 300 && !ready(); i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(ready(), isTrue, reason: phase);
      expect(tester.takeException(), isNull);
    }

    Future<void> tap(String label) async {
      final candidates = find.widgetWithText(SbButton, label);
      if (candidates.evaluate().isEmpty) {
        await tester.scrollUntilVisible(candidates, 200,
            scrollable: find.byType(Scrollable).first);
      }
      final button = candidates.last;
      await Scrollable.ensureVisible(tester.element(button), alignment: .5);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pump();
    }

    await storage.initialize();
    final drafts = EncryptedOnboardingDrafts(storage: storage);
    final product = ProductList.fromJson((await buyer.request<
                    Map<String, dynamic>>(
                'api/v1/customer/vendors/${fixture['vendorId']}/products/${fixture['productId']}',
                queryParameters: {
          'lat': 12.97,
          'lng': 77.59,
          'pincode': '560001'
        }))
            .data!)
        .items
        .single;
    var cart = CartController(drafts, 't178:buyer:cart');
    await cart.load();
    await cart.add(
        fixture['vendorId'] as String, 'Synthetic UAT shop', product, 2);
    var checkout = CheckoutController(checkoutOrdersApi(buyer.dio),
        CustomerAddressesApi(buyer.dio), cart, drafts, 't178:buyer:checkout');
    await checkout.load();
    expect(checkout.failure, isNull);
    checkout.choose(deliveryDate: fixture['date'] as String);
    await tester.pumpWidget(checkoutApp(checkout));
    await tester.pumpAndSettle();
    await tap('Review bill');
    await until(
        () => !checkout.busy && checkout.quote != null, 'real server quote');
    expect(checkout.quote!.totalPaise, '10500');
    await tap('Place Order');
    await until(() => !checkout.busy && checkout.result != null,
        'real order placement');
    expect(checkout.failure, isNull);
    final orderId = checkout.result!.id;
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    // Recreate encrypted storage and controllers; never submit a second order.
    await storage.close();
    await storage.initialize();
    cart = CartController(drafts, 't178:buyer:cart');
    await cart.load();
    checkout = CheckoutController(checkoutOrdersApi(buyer.dio),
        CustomerAddressesApi(buyer.dio), cart, drafts, 't178:buyer:checkout');
    await checkout.load();
    expect(checkout.result!.id, orderId);
    await tester.pumpWidget(checkoutApp(checkout));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(SbButton, 'Place Order'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    final orders = VendorOrdersController(
        VendorOrdersApi(vendor.dio), drafts, 't178:vendor:orders');
    await orders.open(orderId);
    await tester
        .pumpWidget(ordersApp(orders, child: VendorOrderPage(id: orderId)));
    await until(() => !orders.busy && orders.details[orderId] != null,
        'vendor order load');
    for (final step in [
      ('Accept order', 'ACCEPTED'),
      ('Mark packed', 'PREPARING'),
      ('Start delivery', 'OUT_FOR_DELIVERY')
    ]) {
      await tap(step.$1);
      await until(
          () => !orders.busy && orders.details[orderId]?.status == step.$2,
          'vendor ${step.$2}');
      expect(orders.failure, isNull);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    final deliveries =
        DeliveriesController(vendor.dio, drafts, 't178:vendor:deliveries');
    await deliveries.load(day: fixture['date'] as String);
    expect(deliveries.failure, isNull);
    await tester.pumpWidget(deliveriesApp(deliveries));
    await until(
        () => !deliveries.busy && deliveries.rows.isNotEmpty, 'delivery list');
    await tap('Mark delivered');
    await tester.pumpAndSettle();
    await tap('Confirm');
    await until(
        () =>
            !deliveries.busy &&
            deliveries.queue.isEmpty &&
            deliveries.rows
                .any((row) => row.id == orderId && row.status == 'DELIVERED'),
        'delivery posting');
    expect(deliveries.failure, isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    final statement = CustomerKhataController(
        buyer, drafts, 't178:buyer:khata', 'vendor:${fixture['vendorId']}');
    await statement.load();
    expect(statement.failure, isNull);
    expect(statement.entries!.duePaise, '10500');
    await tester.pumpWidget(khata.app(statement));
    await until(() => !statement.busy && statement.entries != null,
        'customer statement');
    final money = find.textContaining('₹105');
    await tester.scrollUntilVisible(money.first, 150,
        scrollable: find.byType(Scrollable).first);
    expect(money, findsWidgets);
    final state =
        (await control.get<Map<String, dynamic>>('/_uat/t178/state')).data!;
    expect(state['backendPilot'], 'PASS');
    binding.reportData = {
      't178': state
    }; // Numeric/aggregate state only, no fixture tokens/IDs.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  }, timeout: const Timeout(Duration(minutes: 3)));
}
