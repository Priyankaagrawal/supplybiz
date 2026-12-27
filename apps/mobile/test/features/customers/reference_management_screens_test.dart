import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart'
    hide DiscoveryPage;
import 'package:supplybiz_mobile/core/router/route_widgets.dart';
import 'package:supplybiz_mobile/core/router/guards.dart';
import 'package:supplybiz_mobile/features/home/home_dashboard_widgets.dart'
    show ReferenceArt;
import 'package:supplybiz_mobile/features/customers/customer_reference_accounts.dart';
import 'package:supplybiz_mobile/features/khata/vendor_khata_page.dart';
import 'package:supplybiz_mobile/features/discovery/cart_controller.dart';
import 'package:supplybiz_mobile/features/discovery/discovery_controller.dart';
import 'package:supplybiz_mobile/features/discovery/favorites_controller.dart';
import 'package:supplybiz_mobile/features/discovery/discovery_page.dart';
import 'package:supplybiz_mobile/features/checkout/new_order_page.dart';
import 'package:supplybiz_mobile/features/checkout/checkout_controller.dart';
import 'package:supplybiz_mobile/features/orders/customer_orders_controller.dart';
import 'package:supplybiz_mobile/features/orders/customer_orders_pages.dart';
import '../onboarding/onboarding_test.dart' show MemoryDrafts;
import '../addresses/addresses_test.dart' show reveal;
import 'customers_test.dart' as customers;
import 'customer_fixture.dart';
import '../khata/vendor_khata_test.dart' as vendor;
import '../khata/vendor_khata_fixture.dart';
import '../khata/customer_khata_test.dart' as khata;
import '../khata/customer_khata_fixture.dart';
import '../orders/vendor_reference_screens_test.dart' as settings;
import '../orders/customer_orders_test.dart' as orders;
import '../orders/orders_test.dart' show ordersClient;
import '../expenses/expenses_test.dart' as expenses;
import '../expenses/expense_fixture.dart';
import '../checkout/checkout_test.dart' as checkout;
import '../discovery/discovery_test.dart' as discovery;
import '../discovery/discovery_fixture.dart';
import '../home/home_test.dart' show manualLocation;

Future<Widget> managementApp(
    WidgetTester t, String screen, double scale) async {
  final drafts = MemoryDrafts();
  if (screen == 'vendor-settings') {
    return settings.referenceApp(t, 'profile', scale);
  }
  if (screen == 'vendor-customers') {
    final f = CustomerFixture()..entries.clear();
    for (var i = 0; i < 4; i++) {
      f.entries.add(customerJson(
          id: 'sample-$i',
          name: [
            'Sample Aarav',
            'Sample Meera',
            'Sample Nisha',
            'Sample Arjun'
          ][i]));
    }
    final m = customers.customerModel(f, drafts);
    await t.runAsync(m.load);
    final app = customers.customerApp(m, scale: scale) as ProviderScope;
    return ProviderScope(overrides: [
      customerReferenceAccountsProvider.overrideWith((ref) async => {
            for (var i = 0; i < 4; i++)
              'sample-$i': VendorKhataAccount.fromJson(vendorAccount(
                  id: 'sample-$i', due: ['0', '24000', '0', '12000'][i])),
          })
    ], child: app);
  }
  if (screen == 'vendor-payment') {
    final f = VendorKhataFixture()..summaryReceivable = '320000';
    f.rows[0] = vendorAccount(due: '320000')..['name'] = 'Sample Aarav';
    final m = vendor.vendorKhataModel(f, drafts);
    addTearDown(m.client.close);
    await t.runAsync(() => m.load(id: vendorAccountId));
    return vendor.vendorKhataApp(m,
        scale: scale, page: const VendorKhataPage(id: vendorAccountId));
  }
  if (screen == 'customer-khata') {
    final m = khata.model(CustomerKhataFixture(), drafts);
    await t.runAsync(m.load);
    return khata.app(m, scale: scale);
  }
  if (screen == 'customer-expenses' || screen == 'customer-entry') {
    final m = expenses.expenseModel(ExpenseFixture(), drafts);
    await t.runAsync(m.load);
    return expenses.expenseApp(m, scale: scale);
  }
  if (screen == 'customer-orders') {
    final f = orders.CustomerOrdersFixture()..rows.removeRange(4, 25);
    final client = ordersClient(f);
    addTearDown(client.close);
    final m = CustomerOrdersController(
        CustomerOrdersApi(client.dio), drafts, 'sample:orders');
    await t.runAsync(m.load);
    return orders.customerOrdersApp(m,
        scale: scale, child: const CustomerOrdersPage());
  }
  if (screen == 'customer-checkout') {
    final f = checkout.CheckoutFixture();
    final network = checkout.checkoutClient(f);
    addTearDown(network.close);
    final cart = await checkout.checkoutCart(drafts);
    final m = CheckoutController(checkoutOrdersApi(network.dio),
        CustomerAddressesApi(network.dio), cart, drafts, 'sample:checkout');
    await t.runAsync(m.load);
    return checkout.checkoutApp(m, scale: scale);
  }
  final f = DiscoveryFixture();
  final network = discovery.discoveryClient(f);
  addTearDown(network.close);
  final api = DiscoveryApi(network.dio),
      cart = CartController(drafts, 'sample:cart');
  final fav = FavoritesController(api, drafts, 'sample:fav', manualLocation);
  final selected = VendorController(api, manualLocation, vendorId);
  final list = DiscoveryController(
      api, manualLocation, (category: null, favorites: false));
  await t.runAsync(() async {
    await cart.load();
    await fav.load();
    await selected.load();
    await list.load();
  });
  return discovery.discoveryApp(
      cart: cart,
      favorites: fav,
      vendor: selected,
      list: list,
      scale: scale,
      child: screen == 'customer-vendors'
          ? const DiscoveryPage()
          : const NewOrderPage(id: vendorId));
}

Widget managementShell(Widget page, String screen) {
  ProviderScope scope = page as ProviderScope;
  var child = scope.child;
  final overrides = [...scope.overrides];
  if (child is ProviderScope) {
    overrides.addAll(child.overrides);
    child = child.child;
  }
  final app = child as MaterialApp, isVendor = screen.startsWith('vendor-');
  final branches = isVendor
      ? ['home', 'orders', 'products', 'customers', 'more']
      : ['home', 'orders', 'khata', 'services', 'profile', 'expenses'];
  final selected = isVendor
      ? (screen == 'vendor-customers' ? 'customers' : 'more')
      : screen.contains('expense') || screen.endsWith('entry')
          ? 'expenses'
          : screen.endsWith('khata')
              ? 'khata'
              : screen.endsWith('vendors')
                  ? 'services'
                  : 'orders';
  final router =
      GoRouter(initialLocation: '/review/$screen/$selected', routes: [
    StatefulShellRoute.indexedStack(
        builder: (c, s, shell) => RoleShell(
            shell: shell, role: isVendor ? AppRole.vendor : AppRole.customer),
        branches: [
          for (final branch in branches)
            StatefulShellBranch(routes: [
              GoRoute(
                  path: '/review/$screen/$branch',
                  builder: (c, s) =>
                      branch == selected ? app.home! : const SizedBox.shrink())
            ]),
        ]),
  ]);
  addTearDown(router.dispose);
  return ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(
          routerConfig: router,
          debugShowCheckedModeBanner: false,
          theme: app.theme,
          builder: app.builder,
          localizationsDelegates: app.localizationsDelegates,
          supportedLocales: app.supportedLocales));
}

Future<void> managementCapture(
    WidgetTester t, GlobalKey key, String name) async {
  await t.runAsync(() async {
    final image =
        await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary)
            .toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('../../build/t218-vendor-management/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(data!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await ReferenceArt.precache();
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
  for (final screen in [
    'vendor-customers',
    'vendor-settings',
    'vendor-payment',
    'customer-vendors',
    'customer-order-create',
    'customer-checkout',
    'customer-orders',
    'customer-khata',
    'customer-expenses',
    'customer-entry'
  ]) {
    for (final spec in [
      (390.0, 1.0),
      (320.0, 2.0),
      if (screen == 'vendor-settings') (840.0, 2.0),
      if (screen == 'customer-checkout') (1280.0, 1.0)
    ]) {
      testWidgets(
          'T-218 $screen ${spec.$1} ${spec.$2}x preserves readable reference controls',
          (t) async {
        t.view.physicalSize = Size(spec.$1, 1000);
        t.view.devicePixelRatio = 1;
        final priorShadows = debugDisableShadows;
        debugDisableShadows = false;
        addTearDown(() => debugDisableShadows = priorShadows);
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        final key = GlobalKey();
        final app = await managementApp(t, screen, spec.$2);
        await t.pumpWidget(
            RepaintBoundary(key: key, child: managementShell(app, screen)));
        await t.pumpAndSettle();
        await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        if (screen == 'vendor-payment') {
          await reveal(t, find.text('Record payment').first);
          await t.tap(find.text('Record payment').first);
          await t.pumpAndSettle();
        }
        if (screen == 'customer-entry') {
          await reveal(t, find.text('Add entry'));
          await t.tap(find.text('Add entry'));
          await t.pumpAndSettle();
        }
        expect(t.takeException(), isNull);
        if (spec.$1 == 390) {
          await managementCapture(t, key, screen);
          if (screen == 'customer-entry') {
            await t
                .tap(find.byKey(const ValueKey('expense-editor-kind:EARNING')));
            await t.pumpAndSettle();
            await managementCapture(t, key, 'customer-entry-income');
          }
        }
        if (spec.$1 == 1280) await managementCapture(t, key, '$screen-desktop');
        for (var i = 0; i < 10; i++) {
          final scrolls = find
              .byWidgetPredicate((w) =>
                  w is Scrollable &&
                  axisDirectionToAxis(w.axisDirection) == Axis.vertical)
              .hitTestable();
          if (scrolls.evaluate().isEmpty) break;
          await t.drag(scrolls.first, const Offset(0, -350));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        }
        debugDisableShadows = priorShadows;
      });
    }
  }
}
