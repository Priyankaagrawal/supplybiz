import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/features/orders/orders_controller.dart';
import 'package:supplybiz_mobile/features/orders/orders_pages.dart';
import 'package:supplybiz_mobile/features/orders/vendor_order_management_page.dart';
import 'package:supplybiz_mobile/features/settings/vendor_settings_controller.dart';
import 'package:supplybiz_mobile/features/settings/vendor_settings_page.dart';
import 'package:supplybiz_mobile/features/dashboard/dashboard_controller.dart';
import 'package:supplybiz_mobile/features/profile/profile_controller.dart';
import 'package:supplybiz_mobile/features/subscriptions/vendor_subscriptions_controller.dart';
import '../onboarding/onboarding_test.dart' show MemoryDrafts;
import '../subscriptions/subscription_fixture.dart';
import '../subscriptions/vendor_subscriptions_test.dart' show subscriptionModel;
import '../dashboard/dashboard_test.dart' as dashboard;
import '../profile/profile_test.dart' as account;
import '../settings/vendor_settings_test.dart' as settings;
import 'orders_test.dart' as orders;

Future<Widget> referenceApp(WidgetTester t, String screen, double scale,
    {GoRouter? router}) async {
  final drafts = MemoryDrafts();
  final f = orders.OrdersFixture()..rows.removeRange(4, 25);
  for (var i = 0; i < f.rows.length; i++) {
    f.rows[i]['customerDisplayName'] = [
      'Synthetic Aarav',
      'Synthetic Meera',
      'Synthetic Nisha',
      'Synthetic Ravi'
    ][i];
    f.rows[i]['customerDisplayMobile'] = '+919000000000';
    f.rows[i]['status'] =
        ['DELIVERED', 'OUT_FOR_DELIVERY', 'PREPARING', 'NEW'][i];
  }
  final network = orders.ordersClient(f);
  addTearDown(network.close);
  final orderModel = VendorOrdersController(
      VendorOrdersApi(network.dio), drafts, 'synthetic:VENDOR:orders');
  final sub = subscriptionModel(SubscriptionFixture(), drafts);
  addTearDown(sub.client.close);
  final sf = settings.Fixture();
  final sn = settings.client(sf);
  addTearDown(sn.close);
  final business =
      VendorSettingsController(sn, drafts, 'synthetic:VENDOR:settings');
  final pf = account.Fixture();
  pf.profile['email'] = 'office@example.invalid';
  final pn = account.client(pf);
  addTearDown(pn.close);
  final personal = ProfileController(pn, drafts, 'synthetic:VENDOR:profile');
  final dash = dashboard.model(dashboard.DashboardFixture(), drafts);
  addTearDown(dash.client.close);
  await t.runAsync(() async {
    await Future.wait([
      orderModel.load(),
      sub.load(),
      business.load(),
      personal.load(),
      dash.load()
    ]);
  });
  final page = switch (screen) {
    'profile' => const VendorSettingsPage(),
    'business' => const VendorSettingsPage(section: 'business'),
    'delivery' => const VendorSettingsPage(section: 'delivery'),
    'detail' => const VendorOrderPage(id: orders.orderId),
    _ => const VendorOrderManagementPage(),
  };
  Widget builder(BuildContext c, Widget? child) => MediaQuery(
      data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
      child: child!);
  return ProviderScope(
      overrides: [
        vendorOrdersProvider.overrideWith((ref) => orderModel),
        vendorSubscriptionsProvider.overrideWith((ref) => sub),
        vendorSettingsProvider.overrideWith((ref) => business),
        profileProvider.overrideWith((ref) => personal),
        dashboardProvider.overrideWith((ref) => dash),
      ],
      child: router != null
          ? MaterialApp.router(
              routerConfig: router,
              debugShowCheckedModeBanner: false,
              theme: sbLightTheme(const Locale('en')),
              builder: builder,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...SbLocalizations.delegates
              ],
              supportedLocales: AppLocalizations.supportedLocales)
          : MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: sbLightTheme(const Locale('en')),
              builder: builder,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...SbLocalizations.delegates
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: page));
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    for (final family in ['Manrope', 'NotoSans']) {
      final loader = FontLoader('packages/ui_kit/$family');
      for (final weight in [
        'Regular',
        'Medium',
        'SemiBold',
        'Bold',
        if (family == 'Manrope') 'ExtraBold'
      ]) {
        loader.addFont(
            File('../../packages/ui_kit/assets/fonts/$family-$weight.ttf')
                .readAsBytes()
                .then(ByteData.sublistView));
      }
      await loader.load();
    }
    await (FontLoader('MaterialIcons')
          ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
        .load();
  });

  testWidgets(
      'T-215 approved New Order shortcut enters existing customer selection',
      (t) async {
    final router = GoRouter(initialLocation: '/vendor/orders', routes: [
      GoRoute(
          path: '/vendor/orders',
          builder: (_, state) => const VendorOrderManagementPage()),
      GoRoute(
          path: '/vendor/customers',
          builder: (_, state) =>
              const Scaffold(body: Text('existing-customer-selection'))),
    ]);
    addTearDown(router.dispose);
    await t.pumpWidget(await referenceApp(t, 'orders', 1, router: router));
    await t.pumpAndSettle();
    await t.tap(find.text('New Order'));
    await t.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/vendor/customers');
    expect(find.text('existing-customer-selection'), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });

  for (final screen in [
    'orders',
    'profile',
    'business',
    'delivery',
    'detail'
  ]) {
    for (final config in [
      (320.0, 2.0),
      (390.0, 1.0),
      (840.0, 2.0),
      (1280.0, 1.0)
    ]) {
      testWidgets('T-215 $screen fits and scrolls ${config.$1}/${config.$2}',
          (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(config.$1, 1000);
        addTearDown(t.view.resetDevicePixelRatio);
        addTearDown(t.view.resetPhysicalSize);
        final key = GlobalKey();
        await t.pumpWidget(RepaintBoundary(
            key: key, child: await referenceApp(t, screen, config.$2)));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        if (screen == 'profile') {
          expect(find.text('Synthetic name'), findsOneWidget);
        }
        if (Platform.environment['T215_RENDER'] == '1' && config.$1 == 390) {
          await t.runAsync(() async {
            final image = await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
            final bytes =
                await image.toByteData(format: ui.ImageByteFormat.png);
            await File('../../build/t215-vendor-orders-profile/$screen.png')
                .writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
        for (var i = 0; i < 7; i++) {
          await t.drag(
              find
                  .byWidgetPredicate((w) =>
                      w is Scrollable &&
                      axisDirectionToAxis(w.axisDirection) == Axis.vertical)
                  .first,
              const Offset(0, -450));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        }
        await t.pumpWidget(const SizedBox());
      });
    }
  }
}
