import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supplybiz_mobile/core/config/app_environment.dart';
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/core/router/app_router.dart';
import 'package:supplybiz_mobile/core/router/guards.dart';
import 'package:supplybiz_mobile/core/router/routing_controller.dart';
import 'package:supplybiz_mobile/core/router/route_widgets.dart';
import 'package:supplybiz_mobile/features/subscriptions/customer_subscriptions_controller.dart';
import 'package:ui_kit/ui_kit.dart';
import '../onboarding/onboarding_test.dart' show MemoryDrafts;
import '../products/catalog_fixture.dart' show syntheticProductId;
import '../addresses/addresses_test.dart' show reveal;
import 'customer_subscription_fixture.dart';
import '../discovery/discovery_fixture.dart';
import '../discovery/discovery_test.dart' show discoveryClient;
import '../home/home_test.dart' show manualLocation;
import 'package:supplybiz_api_client/supplybiz_api_client.dart'
    show DiscoveryApi;
import 'package:supplybiz_mobile/features/discovery/cart_controller.dart';
import 'package:supplybiz_mobile/features/discovery/favorites_controller.dart';
import 'package:supplybiz_mobile/features/discovery/discovery_controller.dart';
import 'customer_subscriptions_test.dart' show customerSubscriptionModel;

const secondProduct = '44444444-4444-4444-8444-444444444444';

class BasketFixture extends CustomerSubscriptionFixture {
  @override
  Map<String, dynamic> get plans {
    final data = super.plans;
    (data['items'] as List).add({
      'productId': secondProduct,
      'productName': 'Synthetic Curd',
      'kind': 'CUSTOM',
      'qty': 2,
      'dailyAmountPaise': '2400',
      'monthlyEstimatePaise': '31200',
      'mostPopular': null
    });
    return data;
  }
}

void main() {
  testWidgets(
      'T-194 successful subscription save navigates through real shell without duplicate keys',
      (tester) async {
    final fixture = BasketFixture();
    final m = customerSubscriptionModel(fixture, MemoryDrafts());
    await tester.runAsync(() async {
      await m.load();
      await m.prepare(syntheticProductId);
    });
    final client = discoveryClient(DiscoveryFixture());
    addTearDown(client.close);
    final drafts = MemoryDrafts(),
        cart = CartController(MemoryDrafts(), 'nav-cart');
    final favorite = FavoritesController(
        DiscoveryApi(client.dio), drafts, 'nav-fav', manualLocation);
    final vendor =
        VendorController(DiscoveryApi(client.dio), manualLocation, vendorId);
    await cart.load();
    await favorite.load();
    final routing = RoutingController()
      ..update(const RouteAccess(signedIn: true, activeRole: AppRole.customer));
    final router = createAppRouter(routing, initialLocation: '/customer/home');
    addTearDown(router.dispose);
    addTearDown(routing.dispose);
    addTearDown(m.client.close);
    await tester.pumpWidget(ProviderScope(
        overrides: [
          customerSubscriptionsProvider.overrideWith((ref) => m),
          vendorProvider(vendorId).overrideWith((ref) => vendor),
          cartProvider.overrideWith((ref) => cart),
          favoritesProvider.overrideWith((ref) => favorite)
        ],
        child: AppRoutingScope(
            controller: routing,
            environment: AppEnvironment.dev,
            child: MaterialApp.router(
                theme: sbLightTheme(const Locale('en')),
                routerConfig: router,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  ...SbLocalizations.delegates
                ],
                supportedLocales: AppLocalizations.supportedLocales))));
    await tester.pumpAndSettle();
    router.push<void>('/customer/vendors/$vendorId/subscription-plans');
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      for (var i = 0; i < 100 && (m.busy || vendor.busy); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pumpAndSettle();
    await reveal(
        tester, find.widgetWithText(CheckboxListTile, 'Synthetic Curd'));
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Synthetic Curd'));
    await tester.pumpAndSettle();
    await reveal(tester, find.text('Remove Synthetic Curd'));
    await tester.tap(find.text('Remove Synthetic Curd'));
    await tester.pumpAndSettle();
    expect(
        tester
            .widget<CheckboxListTile>(
                find.widgetWithText(CheckboxListTile, 'Synthetic Curd'))
            .value,
        isFalse);
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Synthetic Curd'));
    await tester.pumpAndSettle();
    final more = find.descendant(
        of: find
            .byKey(const ValueKey('subscription-product:$syntheticProductId')),
        matching: find.byTooltip('Increase quantity'));
    await reveal(tester, more);
    await tester.tap(more);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('flow-order-tab')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('flow-subscription-tab')));
    await tester.pumpAndSettle();
    await reveal(tester, find.widgetWithText(SbButton, 'Review subscription'));
    await tester.tap(find.widgetWithText(SbButton, 'Review subscription'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester
          .tap(find.widgetWithText(FilledButton, 'Confirm subscription'));
      for (var i = 0; i < 100 && m.busy; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    await tester.pumpAndSettle();
    expect(fixture.commits, 1);
    final payload = jsonDecode(fixture.writes.single.data as String)
        as Map<String, dynamic>;
    expect(payload['items'], [
      {'productId': syntheticProductId, 'qty': 2},
      {'productId': secondProduct, 'qty': 2}
    ]);
    expect(m.failure, isNull);
    expect(
        m.rows
            .firstWhere((row) => row.id == m.savedCreationId)
            .items!
            .map((i) => i.qty),
        [2, 2]);
    expect(tester.takeException(), isNull);
    expect(router.routerDelegate.currentConfiguration.uri.path,
        contains('/customer/orders/subscriptions/'));
    await tester.pumpWidget(const SizedBox());
  });
}
