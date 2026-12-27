import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supplybiz_mobile/core/router/route_widgets.dart';
import 'package:supplybiz_mobile/core/router/guards.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supplybiz_mobile/features/khata/vendor_khata_page.dart';
import 'package:supplybiz_mobile/core/widgets/vendor_finance_reference.dart';
import '../onboarding/onboarding_test.dart' show MemoryDrafts;
import '../khata/vendor_khata_fixture.dart';
import '../khata/vendor_khata_test.dart' as khata;
import 'sales_fixture.dart';
import 'sales_test.dart' as sales;
import '../products/catalog_fixture.dart' show productJson;
import '../../support/form_finders.dart';
import '../addresses/addresses_test.dart' show reveal;

Widget inVendorShell(WidgetTester t, Widget page, String screen) {
  final scope = page as ProviderScope, app = scope.child as MaterialApp;
  final router = GoRouter(initialLocation: '/vendor/more/$screen', routes: [
    StatefulShellRoute.indexedStack(
        builder: (c, s, shell) => RoleShell(shell: shell, role: AppRole.vendor),
        branches: [
          for (final branch in [
            'home',
            'orders',
            'products',
            'customers',
            'more'
          ])
            StatefulShellBranch(routes: [
              GoRoute(
                  path: '/vendor/$branch',
                  builder: (c, s) => const SizedBox.shrink(),
                  routes: [
                    if (branch == 'more')
                      GoRoute(path: screen, builder: (c, s) => app.home!),
                  ])
            ]),
        ]),
  ]);
  addTearDown(router.dispose);
  return ProviderScope(
      overrides: scope.overrides,
      child: MaterialApp.router(
          routerConfig: router,
          debugShowCheckedModeBanner: false,
          theme: app.theme,
          builder: app.builder,
          localizationsDelegates: app.localizationsDelegates,
          supportedLocales: app.supportedLocales));
}

Future<void> captureFinance(
    WidgetTester t, GlobalKey boundary, String name) async {
  await t.runAsync(() async {
    final image = await (boundary.currentContext!.findRenderObject()!
            as RenderRepaintBoundary)
        .toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('../../build/t217-vendor-finance/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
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

  for (final spec in [(320.0, 2.0), (390.0, 1.0)]) {
    testWidgets(
        'T-217 inline product stepper keeps whole-pack minimum and editable rates ${spec.$1}',
        (t) async {
      t.view.physicalSize = Size(spec.$1, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final f = SalesFixture(), m = sales.salesModel(f, MemoryDrafts());
      await t.runAsync(m.load);
      await t.pumpWidget(sales.salesApp(m, scale: spec.$2));
      await sales.settleSales(t, m);
      await reveal(t, find.byTooltip('Add product'));
      await t.tap(find.byTooltip('Add product'));
      await t.pumpAndSettle();
      final steps = find.byType(VendorFinanceStep);
      expect(t.widget<VendorFinanceStep>(steps.first).onPressed, isNull);
      expect(t.getSize(steps.first), const Size(48, 48));
      await reveal(t, steps.last);
      await t.tap(steps.last);
      await t.pumpAndSettle();
      expect(
          t
              .widget<TextFormField>(
                  labeledControl(TextFormField, 'Quantity (whole packs)'))
              .initialValue,
          '2');
      await reveal(t, labeledControl(TextFormField, 'Rate per pack (₹)'));
      await t.enterText(
          labeledControl(TextFormField, 'Rate per pack (₹)'), '65.00');
      await t.pumpAndSettle();
      expect(find.textContaining('₹130.00'), findsWidgets);
      expect(f.writes, isEmpty);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
      m.dio.close(force: true);
    });
  }

  for (final screen in ['sales', 'khata', 'account', 'payments']) {
    for (final spec in [
      (320.0, 2.0),
      (390.0, 1.0),
      (840.0, 2.0),
      (1280.0, 1.0)
    ]) {
      testWidgets(
          'T-217 $screen ${spec.$1}px ${spec.$2}x keeps existing controls accessible',
          (t) async {
        t.view.physicalSize = Size(spec.$1, 900);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        final sf = SalesFixture()..products.clear();
        for (var i = 0; i < 4; i++) {
          sf.products.add(productJson(
              id: '${i + 1}1111111-1111-4111-8111-111111111111',
              name: ['Cow Milk', 'Buffalo Milk', 'Curd', 'Paneer'][i])
            ..['sellingPricePaise'] = [5600, 6800, 4000, 9000][i]
            ..['unitValue'] = [1, 1, 500, 250][i]
            ..['unitType'] = i < 2 ? 'L' : 'G'
            ..['productType'] = ['MILK', 'MILK', 'CURD', 'PANEER'][i]);
        }
        final sm = sales.salesModel(sf, MemoryDrafts());
        final f = VendorKhataFixture()
          ..rows.clear()
          ..summaryReceivable = '995000'
          ..summaryReceived = '2120000';
        for (var i = 0; i < 7; i++) {
          f.rows.add(vendorAccount(
              id: i == 0
                  ? vendorAccountId
                  : '${i + 1}1111111-1111-4111-8111-111111111111',
              due: [
                '320000',
                '-150000',
                '295000',
                '180000',
                '-50000',
                '200000',
                '-190000'
              ][i])
            ..['name'] = [
              'Sample Aarav',
              'Sample Meera',
              'Sample Nisha',
              'Sample Ravi',
              'Sample Neha',
              'Sample Arjun',
              'Sample Diya'
            ][i]);
        }
        final km = khata.vendorKhataModel(f, MemoryDrafts());
        await t.runAsync(() async {
          await sm.load();
          await km.load(id: screen == 'account' ? vendorAccountId : null);
        });
        final boundary = GlobalKey();
        final page = screen == 'sales'
            ? sales.salesApp(sm, scale: spec.$2)
            : khata.vendorKhataApp(km,
                scale: spec.$2,
                page: VendorKhataPage(
                    id: screen == 'account' ? vendorAccountId : null,
                    paymentsOnly: screen == 'payments'));
        await t.pumpWidget(RepaintBoundary(
            key: boundary, child: inVendorShell(t, page, screen)));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        if (screen == 'khata') {
          expect(find.byType(VendorFinanceStrip), findsOneWidget);
        }
        if (spec == (390.0, 1.0)) {
          await captureFinance(t, boundary, '$screen-v2');
          if (screen == 'sales') {
            await reveal(t, find.byTooltip('Add product').first);
            await t.tap(find.byTooltip('Add product').first);
            await t.pumpAndSettle();
            await reveal(
                t, find.widgetWithText(VendorFinanceButton, 'Save Sale'));
            await captureFinance(t, boundary, 'sales-payment-v2');
          }
        }
        // Exercise lazy rows and bottom sections, including signed balances.
        for (var i = 0; i < 16; i++) {
          await t.drag(find.byType(Scrollable).first, const Offset(0, -450));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        }
        if (screen == 'khata') {
          // The total is built from all loaded accounts, never just search hits.
          expect(km.accounts.length, 7);
        }
        expect(f.writes, isEmpty);
        await t.pumpWidget(const SizedBox.shrink());
        // Provider-owned models are disposed when their page is removed.
        if (screen == 'sales') {
          km.dispose();
        } else {
          sm.dispose();
        }
        sm.dio.close(force: true);
        km.client.close();
      });
    }
  }
}
