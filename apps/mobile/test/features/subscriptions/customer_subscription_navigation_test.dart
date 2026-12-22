import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:supplybiz_mobile/core/config/app_environment.dart';
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/core/router/app_router.dart';
import 'package:supplybiz_mobile/core/router/guards.dart';
import 'package:supplybiz_mobile/core/router/route_widgets.dart';
import 'package:supplybiz_mobile/core/router/routing_controller.dart';
import 'package:supplybiz_mobile/features/auth/auth_pages.dart'
    show authEnabledProvider;
import 'package:supplybiz_mobile/features/auth/session_controller.dart';
import 'package:supplybiz_mobile/features/discovery/cart_controller.dart';
import 'package:supplybiz_mobile/features/orders/customer_orders_controller.dart';
import 'package:supplybiz_mobile/features/subscriptions/customer_subscriptions_controller.dart';
import 'package:supplybiz_mobile/features/subscriptions/customer_subscriptions_pages.dart';
import 'package:ui_kit/ui_kit.dart';
import '../auth/auth_fixture.dart' show testAuthConfig;
import '../notifications/notification_fixture.dart' show NotificationSession;
import '../onboarding/onboarding_test.dart' show MemoryDrafts;
import '../addresses/addresses_test.dart' show reveal;
import '../orders/orders_test.dart' show ordersClient;
import '../orders/customer_orders_test.dart' show CustomerOrdersFixture;
import 'customer_subscriptions_test.dart' show customerSubscriptionModel;
import 'customer_subscription_fixture.dart';
import 'subscription_fixture.dart' show subscriptionId;

void main() {
  for (final config in [
    (width: 390.0, scale: 1.0, entry: 'orders'),
    (width: 320.0, scale: 2.0, entry: 'legacy'),
    (width: 840.0, scale: 2.0, entry: 'detail')
  ]) {
    testWidgets(
        'T-202 Customer subscription ${config.entry} at ${config.width}/${config.scale}',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = Size(config.width, 1000);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      final fixture = CustomerSubscriptionFixture(), store = MemoryDrafts();
      final subscriptions = customerSubscriptionModel(fixture, store);
      addTearDown(subscriptions.client.close);
      if (config.entry != 'detail') await t.runAsync(subscriptions.load);
      final http = ordersClient(CustomerOrdersFixture());
      addTearDown(http.close);
      final orders = CustomerOrdersController(
          CustomerOrdersApi(http.dio), store, 'navigation-orders');
      final routing = RoutingController()
        ..update(
            const RouteAccess(signedIn: true, activeRole: AppRole.customer));
      final router = createAppRouter(routing,
          initialLocation: config.entry == 'orders'
              ? '/customer/orders'
              : config.entry == 'legacy'
                  ? '/customer/subscriptions'
                  : '/customer/orders/subscriptions/$subscriptionId');
      addTearDown(router.dispose);
      addTearDown(routing.dispose);
      await t.pumpWidget(ProviderScope(
          overrides: [
            authEnabledProvider.overrideWithValue(true),
            authConfigProvider.overrideWithValue(testAuthConfig),
            authAdapterProvider.overrideWithValue(fixture),
            sessionProvider.overrideWith(() => NotificationSession()),
            customerOrdersProvider.overrideWith((ref) => orders),
            customerSubscriptionsProvider.overrideWith((ref) => subscriptions),
            cartProvider.overrideWith(
                (ref) => CartController(store, 'navigation-cart')),
          ],
          child: AppRoutingScope(
              controller: routing,
              environment: AppEnvironment.dev,
              child: MaterialApp.router(
                  routerConfig: router,
                  builder: (context, child) => MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                          textScaler: TextScaler.linear(config.scale)),
                      child: child!),
                  theme: sbLightTheme(const Locale('en')),
                  localizationsDelegates: const [
                    AppLocalizations.delegate,
                    ...SbLocalizations.delegates
                  ],
                  supportedLocales: AppLocalizations.supportedLocales))));
      await t.pumpAndSettle();
      if (config.entry == 'orders') {
        final list = find.widgetWithText(SbButton, 'My subscriptions');
        await reveal(t, list);
        await t.tap(list);
        await t.pumpAndSettle();
      }
      if (config.entry != 'detail') {
        final card = find.widgetWithText(ListTile, 'Synthetic Cow Milk');
        await reveal(t, card);
        await t.tap(card);
        await t.pumpAndSettle();
      }
      expect(t.takeException(), isNull);
      expect(router.routerDelegate.currentConfiguration.last.matchedLocation,
          '/customer/orders/subscriptions/$subscriptionId');
      expect(
          find.byWidgetPredicate(
              (w) => w is CustomerSubscriptionsPage && w.id == subscriptionId),
          findsOneWidget);
      expect(find.byType(SbBottomNav), findsOneWidget);
      expect(subscriptions.failure, isNull);
      expect(subscriptions.selectedId, subscriptionId);
      expect(
          fixture.calls.any((r) =>
              r.method == 'GET' &&
              r.uri.path == '/api/v1/customer/subscriptions/$subscriptionId'),
          isTrue);
      router.pop();
      await t.pumpAndSettle();
      expect(
          find.byWidgetPredicate(
              (w) => w is CustomerSubscriptionsPage && w.id == null),
          findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }
}
