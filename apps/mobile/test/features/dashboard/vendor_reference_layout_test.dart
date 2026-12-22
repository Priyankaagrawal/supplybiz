import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/features/khata/vendor_khata_page.dart';
import 'package:supplybiz_mobile/features/reports/reports_controller.dart';
import 'package:supplybiz_mobile/features/reports/reports_page.dart';
import '../onboarding/onboarding_test.dart' show MemoryDrafts;
import 'dashboard_test.dart' as dashboard;
import '../plans/plans_test.dart' as plans;
import '../availability/availability_test.dart' as availability;
import '../availability/availability_fixture.dart';
import '../khata/vendor_khata_test.dart' as payments;
import '../khata/vendor_khata_fixture.dart';
import '../notifications/notifications_test.dart' as inbox;
import '../notifications/notification_fixture.dart';
import '../reports/reports_test.dart' as reports;
import '../products/products_test.dart' as products;
import '../products/catalog_fixture.dart';
import '../home/home_test.dart' as customer;
import '../home/home_fixture.dart';
import 'package:supplybiz_mobile/features/home/search_page.dart';
import 'package:supplybiz_mobile/features/home/home_dashboard_widgets.dart'
    show ReferenceArt;
import 'package:supplybiz_mobile/features/products/products_page.dart';

class WaterDashboardFixture extends dashboard.DashboardFixture {
  @override
  Map<String, dynamic> metrics(String day) =>
      super.metrics(day)..['shopName'] = 'Synthetic Water Supply';
}

Future<Widget> screen(WidgetTester t, String name, double scale) async {
  final drafts = MemoryDrafts();
  switch (name) {
    case 'customer':
    case 'customer-search':
      final fixture = HomeFixture(),
          m = customer.homeModel(HomeFixture(), drafts);
      await t.runAsync(m.load);
      m.location = customer.manualLocation;
      if (name == 'customer-search') {
        final search =
            customer.searchModel(fixture, drafts, location: m.location);
        return customer.homeApp(m, fixture,
            scale: scale, search: search, home: const CustomerSearchPage());
      }
      return customer.homeApp(m, fixture, scale: scale);
    case 'home':
      final m = dashboard.model(WaterDashboardFixture(), drafts);
      addTearDown(m.client.close);
      await t.runAsync(m.load);
      return dashboard.app(m, scale: scale);
    case 'products':
    case 'editor':
    case 'create':
      final fixture = CatalogFixture()..entries.clear();
      for (var i = 1; i <= 4; i++) {
        fixture.entries.add(productJson(
            id: '${i.toString().padLeft(8, '0')}-1111-4111-8111-111111111111',
            name:
                i == 4 ? 'Water bottle 1 L' : 'Water can ${i == 2 ? 10 : 20} L')
          ..['productType'] = 'OTHER'
          ..['milkType'] = null
          ..['unitValue'] = i == 4
              ? 1
              : i == 2
                  ? 10
                  : 20
          ..['subscriptionPricePaise'] = 3500
          ..['sellingPricePaise'] = 4000
          ..['stockQty'] = 100);
      }
      final m = products.productModel(fixture, drafts);
      await t.runAsync(m.load);
      return products.productApp(m,
          scale: scale,
          child: name == 'create'
              ? ProductEditor(owner: m.owner)
              : name == 'editor'
                  ? ProductEditor(product: m.products.first, owner: m.owner)
                  : const ProductsPage());
    case 'plans':
      final m = plans.model(plans.PlansFixture(), drafts);
      addTearDown(m.client.close);
      await t.runAsync(m.load);
      return plans.app(m, scale: scale);
    case 'payments':
      final m = payments.vendorKhataModel(VendorKhataFixture(), drafts);
      addTearDown(m.client.close);
      await t.runAsync(m.load);
      return payments.vendorKhataApp(m,
          scale: scale, page: const VendorKhataPage(paymentsOnly: true));
    case 'notifications':
      final f = NotificationFixture()..rows.clear();
      final m = inbox.notificationModel(f);
      await t.runAsync(() => m.load('VENDOR'));
      final push = FakePushGateway();
      return inbox.notificationApp(
          m, push, NotificationSession()..role = 'VENDOR',
          scale: scale);
    case 'availability':
      final m = availability.availabilityModel(AvailabilityFixture(), drafts);
      addTearDown(m.client.close);
      await t.runAsync(m.load);
      return availability.availabilityApp(m, scale: scale);
    default:
      final pair = reports.model(reports.Fixture(), drafts), m = pair.$1;
      addTearDown(pair.$2.close);
      await t.runAsync(m.load);
      return ProviderScope(
          overrides: [reportsProvider.overrideWith((ref) => m)],
          child: MaterialApp(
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
              home: const ReportsPage()));
  }
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await ReferenceArt.precache();
    final font = FontLoader('packages/ui_kit/Manrope');
    for (final weight in [
      'Regular',
      'Medium',
      'SemiBold',
      'Bold',
      'ExtraBold'
    ]) {
      font.addFont(
          rootBundle.load('packages/ui_kit/assets/fonts/Manrope-$weight.ttf'));
    }
    await font.load();
    final brand = FontLoader('packages/ui_kit/NotoSans');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      brand.addFont(
          File('../../packages/ui_kit/assets/fonts/NotoSans-$weight.ttf')
              .readAsBytes()
              .then(ByteData.sublistView));
    }
    await brand.load();
    await (FontLoader('MaterialIcons')
          ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
        .load();
  });
  for (final name in [
    'customer',
    'customer-search',
    'home',
    'products',
    'editor',
    'create',
    'plans',
    'payments',
    'notifications',
    'availability',
    'reports'
  ]) {
    for (final config in [
      (320.0, 2.0),
      (390.0, 1.0),
      (840.0, 2.0),
      (1280.0, 1.0)
    ]) {
      if (Platform.environment['T210_RENDER'] == '1' &&
          !['home', 'products', 'editor', 'create'].contains(name)) {
        continue;
      }
      testWidgets('T-204 $name fits and scrolls at ${config.$1}/${config.$2}',
          (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(config.$1, 1000);
        addTearDown(t.view.resetDevicePixelRatio);
        addTearDown(t.view.resetPhysicalSize);
        final key = GlobalKey();
        await t.pumpWidget(
            RepaintBoundary(key: key, child: await screen(t, name, config.$2)));
        await t.pumpAndSettle();
        if (config.$1 == 390) {
          await t.runAsync(() async {
            for (final asset in [
              'assets/reference/water-cans.png',
              'assets/reference/water-can.png',
              'assets/reference/water-bottles.png'
            ]) {
              await precacheImage(AssetImage(asset), key.currentContext!);
            }
          });
          await t.pumpAndSettle();
        }
        expect(t.takeException(), isNull);
        if ((Platform.environment['T204_RENDER'] == '1' ||
                Platform.environment['T208_RENDER'] == '1' ||
                Platform.environment['T210_RENDER'] == '1') &&
            config.$1 == 390) {
          await t.runAsync(() async {
            final image = await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
            final data = await image.toByteData(format: ui.ImageByteFormat.png);
            final folder = Platform.environment['T210_RENDER'] == '1'
                ? 't210-vendor-exact'
                : Platform.environment['T208_RENDER'] == '1'
                    ? 't208-reference-design'
                    : 't204-reference-review';
            await File('../../build/$folder/$name.png')
                .writeAsBytes(data!.buffer.asUint8List());
            image.dispose();
          });
        }
        for (var i = 0; i < 6; i++) {
          await t.drag(find.byType(Scrollable).first, const Offset(0, -500));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        }
        await t.pumpWidget(const SizedBox());
      });
    }
  }
}
