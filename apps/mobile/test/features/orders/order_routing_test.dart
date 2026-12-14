// Real application router with simulated HTTP; no production accounts are used.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/core/config/app_environment.dart';
import 'package:supplybiz_mobile/core/router/app_router.dart';
import 'package:supplybiz_mobile/core/router/guards.dart';
import 'package:supplybiz_mobile/core/router/route_widgets.dart';
import 'package:supplybiz_mobile/core/router/routes.dart';
import 'package:supplybiz_mobile/core/router/routing_controller.dart';
import 'package:supplybiz_mobile/features/auth/auth_pages.dart';
import 'package:supplybiz_mobile/features/orders/orders_controller.dart';
import 'package:supplybiz_mobile/features/orders/orders_pages.dart';
import '../onboarding/onboarding_test.dart' show MemoryDrafts;
import '../addresses/addresses_test.dart' show reveal;
import '../subscriptions/subscription_fixture.dart';
import '../subscriptions/vendor_subscriptions_test.dart' show subscriptionModel;
import 'package:supplybiz_mobile/features/subscriptions/vendor_subscriptions_controller.dart';
import 'orders_test.dart' show OrdersFixture, ordersClient, orderId;

void main() {
  for (final initial in ['/vendor/orders', '/vendor/dashboard-orders']) {
    testWidgets('real router opens and accepts an order from $initial',
        (t) async {
      final fixture = OrdersFixture();
      final network = ordersClient(fixture);
      final model = VendorOrdersController(VendorOrdersApi(network.dio),
          MemoryDrafts(), 'synthetic-routing-orders');
      final subscriptions =
          subscriptionModel(SubscriptionFixture(), MemoryDrafts());
      addTearDown(subscriptions.client.close);
      await t.runAsync(subscriptions.load);
      final access = RoutingController(
          access: const RouteAccess(
              signedIn: true,
              activeRole: AppRole.vendor,
              onboardingComplete: true));
      final router = createAppRouter(access, initialLocation: initial);
      addTearDown(() {
        router.dispose();
        access.dispose();
        network.close();
      });
      await t.pumpWidget(ProviderScope(
          overrides: [
            authEnabledProvider.overrideWithValue(true),
            vendorOrdersProvider.overrideWith((ref) => model),
            vendorSubscriptionsProvider.overrideWith((ref) => subscriptions),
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
      await t.pumpAndSettle();
      final context = t.element(find.byType(VendorOrdersPage));
      final l = context.l10n;
      const VendorOrderRoute(orderId).push<void>(context);
      await t.pumpAndSettle();
      expect(find.byType(VendorOrderPage), findsOneWidget);
      expect(t.takeException(), isNull);
      await reveal(t, find.text(l.ordersAccept));
      await t.tap(find.text(l.ordersAccept));
      await t.pumpAndSettle();
      expect(fixture.commits, 1);
      expect(model.details[orderId]!.status, 'ACCEPTED');
      expect(t.takeException(), isNull);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(VendorOrdersPage), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }
}
