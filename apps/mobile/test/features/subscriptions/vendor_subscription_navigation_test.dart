import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supplybiz_mobile/core/config/app_environment.dart';
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/core/router/app_router.dart';
import 'package:supplybiz_mobile/core/router/guards.dart';
import 'package:supplybiz_mobile/core/router/route_widgets.dart';
import 'package:supplybiz_mobile/core/router/routing_controller.dart';
import 'package:supplybiz_mobile/features/auth/auth_pages.dart'
    show authEnabledProvider;
import 'package:supplybiz_mobile/features/subscriptions/vendor_subscriptions_controller.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart'
    show VendorOrdersApi;
import '../onboarding/onboarding_test.dart' show MemoryDrafts;
import 'vendor_subscriptions_test.dart'
    show subscriptionModel, revealSubscription;
import 'subscription_fixture.dart';
import '../orders/orders_test.dart' show OrdersFixture, ordersClient;
import 'package:supplybiz_mobile/features/orders/orders_controller.dart';
import '../dashboard/dashboard_test.dart' as dashboard;
import 'package:supplybiz_mobile/features/dashboard/dashboard_controller.dart';

class ApprovalFixture extends SubscriptionFixture {
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? stream,
      Future<void>? cancel) async {
    final response = await super.fetch(options, stream, cancel);
    if (options.method == 'POST' &&
        response.statusCode >= 200 &&
        response.statusCode < 300 &&
        (options.uri.path.endsWith('/approve') ||
            options.uri.path.endsWith('/reject'))) {
      final status =
          options.uri.path.endsWith('/approve') ? 'ACTIVE' : 'REJECTED';
      rows.single['status'] = status;
      rows.single['version'] = 2;
      final key = options.headers['Idempotency-Key'] as String;
      final ack = {...replay[key]!, 'status': status};
      replay[key] = ack;
      return ResponseBody.fromString(jsonEncode(ack), 200, headers: {
        Headers.contentTypeHeader: ['application/json']
      });
    }
    return response;
  }
}

void main() {
  for (final config in [
    (action: 'Approve', width: 390.0, scale: 1.0, direct: false),
    (action: 'Reject', width: 320.0, scale: 2.0, direct: false),
    (action: 'Approve', width: 840.0, scale: 2.0, direct: true)
  ]) {
    testWidgets(
        'Vendor ${config.action} through real router at ${config.width}/${config.scale}',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(config.width, 950);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final fixture = ApprovalFixture();
      fixture.rows[0]['status'] = 'PENDING_APPROVAL';
      fixture.rows.single['items'] = [
        {
          'productId': fixture.rows.single['productId'],
          'productName': 'Synthetic Cow Milk',
          'qty': 1,
          'unitPricePaise': '5500',
          'moq': 1
        },
        {
          'productId': '44444444-4444-4444-8444-444444444444',
          'productName': 'Synthetic Curd',
          'qty': 2,
          'unitPricePaise': '1200',
          'moq': 2
        },
      ];
      final model = subscriptionModel(fixture, MemoryDrafts());
      addTearDown(model.client.close);
      await tester.runAsync(model.load);
      final dash =
          dashboard.model(dashboard.DashboardFixture(), MemoryDrafts());
      addTearDown(dash.client.close);
      await tester.runAsync(dash.load);
      final orderClient = ordersClient(OrdersFixture());
      addTearDown(orderClient.close);
      final orders = VendorOrdersController(
          VendorOrdersApi(orderClient.dio), MemoryDrafts(), 'nav-orders');
      final routing = RoutingController()
        ..update(const RouteAccess(
            signedIn: true,
            activeRole: AppRole.vendor,
            onboardingComplete: true));
      final router = createAppRouter(routing, initialLocation: '/vendor/more');
      addTearDown(router.dispose);
      addTearDown(routing.dispose);
      await tester.pumpWidget(ProviderScope(
          overrides: [
            authEnabledProvider.overrideWithValue(true),
            dashboardProvider.overrideWith((ref) => dash),
            vendorOrdersProvider.overrideWith((ref) => orders),
            vendorSubscriptionsProvider.overrideWith((ref) => model),
          ],
          child: AppRoutingScope(
              controller: routing,
              environment: AppEnvironment.dev,
              child: MaterialApp.router(
                  theme: sbLightTheme(const Locale('en')),
                  routerConfig: router,
                  builder: (context, child) => MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                          textScaler: TextScaler.linear(config.scale)),
                      child: child!),
                  localizationsDelegates: const [
                    AppLocalizations.delegate,
                    ...SbLocalizations.delegates
                  ],
                  supportedLocales: AppLocalizations.supportedLocales))));
      await tester.pumpAndSettle();
      if (config.direct) {
        router.go('/vendor/customers/subscriptions/$subscriptionId');
      } else {
        router.push<void>('/vendor/subscriptions');
        await tester.pumpAndSettle();
        await revealSubscription(tester, find.byTooltip('View order'));
        await tester.tap(find.byTooltip('View order'));
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Synthetic Cow Milk'), findsWidgets);
      expect(find.byType(ErrorWidget), findsNothing);
      expect(tester.widget<SbBottomNav>(find.byType(SbBottomNav)).selectedIndex,
          1);
      expect(router.routeInformationProvider.value.uri.path,
          '/vendor/orders/subscriptions/$subscriptionId');
      await revealSubscription(tester, find.textContaining('Synthetic Curd'));
      expect(find.textContaining('Synthetic Curd'), findsWidgets);
      await revealSubscription(
          tester, find.widgetWithText(SbButton, config.action));
      await tester.tap(find.widgetWithText(SbButton, config.action));
      await tester.pumpAndSettle();
      if (config.action == 'Reject') {
        await tester.tap(find.widgetWithText(TextButton, 'Confirm'));
        await tester.pumpAndSettle();
        expect(fixture.commits, 0);
        await tester.enterText(
            find.descendant(
                of: find.byType(AlertDialog),
                matching: find.byType(TextFormField)),
            'Synthetic reason');
      }
      await tester.runAsync(() async {
        await tester.tap(find.widgetWithText(TextButton, 'Confirm'));
        for (var i = 0; i < 100 && (model.busy || fixture.commits == 0); i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
      });
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(fixture.commits, 1);
      expect(model.failure, isNull);
      expect(model.pending, isNull);
      final request = fixture.writes.single;
      expect(
          request.uri.path
              .endsWith(config.action == 'Approve' ? '/approve' : '/reject'),
          isTrue);
      expect(request.headers['Idempotency-Key'], isNotEmpty);
      expect((jsonDecode(request.data as String) as Map)['version'], 1);
      if (config.action == 'Reject') {
        expect((jsonDecode(request.data as String) as Map)['reason'],
            'Synthetic reason');
      }
      expect(model.rows.single.status,
          config.action == 'Approve' ? 'ACTIVE' : 'REJECTED');
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('vendor-subscriptions-tab')),
          findsOneWidget);
      expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 1);
      await revealSubscription(tester, find.text('Pending approval (0)'));
      expect(find.text('Pending approval (0)'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
