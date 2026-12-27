import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/core/storage/customer_device.dart';
import 'package:supplybiz_mobile/features/auth/auth_pages.dart'
    show authEnabledProvider;
import 'package:supplybiz_mobile/features/customers/customers_controller.dart';
import 'package:supplybiz_mobile/features/customers/vendor_order_controller.dart';
import 'package:supplybiz_mobile/features/customers/vendor_order_page.dart';
import 'package:supplybiz_mobile/features/customers/customer_editor.dart';
import 'package:supplybiz_mobile/features/customers/customers_page.dart';
import 'package:supplybiz_mobile/features/customers/customer_reference.dart';
import 'package:ui_kit/ui_kit.dart';
import '../onboarding/onboarding_test.dart' show MemoryDrafts;
import 'customers_test.dart' as customers;
import 'customer_fixture.dart';
import 'vendor_order_test.dart' as order;

void main() {
  setUpAll(() async {
    for (final family in ['Manrope', 'NotoSans']) {
      final font = FontLoader('packages/ui_kit/$family');
      for (final weight in [
        'Regular',
        'Medium',
        'SemiBold',
        'Bold',
        if (family == 'Manrope') 'ExtraBold'
      ]) {
        font.addFont(
            File('../../packages/ui_kit/assets/fonts/$family-$weight.ttf')
                .readAsBytes()
                .then(ByteData.sublistView));
      }
      await font.load();
    }
    await (FontLoader('MaterialIcons')
          ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
        .load();
  });

  testWidgets(
      'T-214 approved shortcut opens existing order form for matching customer and returns to search',
      (t) async {
    final f = CustomerFixture();
    final m = customers.customerModel(f, MemoryDrafts());
    await t.runAsync(m.load);
    m.query('Synthetic', 'ALL');
    final orderFixture = order.VendorOrderFixture();
    final orderModel = order.harness(orderFixture, MemoryDrafts()).$1;
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, state) => const CustomersPage()),
      GoRoute(
          path: '/vendor/customers/:id/order/new',
          builder: (_, state) =>
              VendorCustomerOrderPage(state.pathParameters['id']!)),
    ]);
    addTearDown(router.dispose);
    await t.pumpWidget(ProviderScope(
        overrides: [
          authEnabledProvider.overrideWithValue(true),
          customersProvider.overrideWith((ref) => m),
          vendorOrderProvider(syntheticCustomerId)
              .overrideWith((ref) => orderModel),
        ],
        child: MaterialApp.router(
            routerConfig: router,
            theme: sbLightTheme(const Locale('en')),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...SbLocalizations.delegates
            ],
            supportedLocales: AppLocalizations.supportedLocales)));
    await t.pumpAndSettle();
    await customers.reveal(t, find.byTooltip('Add order'));
    await t.tap(find.byTooltip('Add order'));
    await t.pumpAndSettle();
    expect(find.byType(VendorCustomerOrderPage), findsOneWidget);
    expect(orderModel.customerId, syntheticCustomerId);
    expect(orderModel.ready, isTrue);
    expect(orderModel.products, isNotEmpty);
    expect(orderFixture.commits, 0);
    router.pop();
    await t.pumpAndSettle();
    expect(find.byType(CustomersPage), findsOneWidget);
    expect(m.search, 'Synthetic');
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets(
      'T-214 approved card icons retain dialer; paired actions align and dropdowns have gaps',
      (t) async {
    final f = CustomerFixture();
    final m = customers.customerModel(f, MemoryDrafts());
    await t.runAsync(m.load);
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(customerDeviceChannel, (call) async {
      calls.add(call);
      return true;
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger
        .setMockMethodCallHandler(customerDeviceChannel, null));
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 1000);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    await t.pumpWidget(customers.customerApp(m,
        child: const CustomerDetailPage(id: syntheticCustomerId)));
    await t.pumpAndSettle();
    final card = t.getRect(find.byType(VendorCustomerCard));
    for (final label in ['Call customer', 'Add order']) {
      final action = find.byTooltip(label);
      expect(card.contains(t.getCenter(action)), isTrue);
      expect(t.getSize(action).width, greaterThanOrEqualTo(48));
      expect(t.getSize(action).height, greaterThanOrEqualTo(48));
    }
    await t.tap(find.byTooltip('Call customer'));
    await t.pumpAndSettle();
    expect(calls.single.arguments, {'mobile': '+919000000000'});
    expect(find.text('Call customer'), findsNothing);
    expect(find.text('Add order'), findsNothing);
    final edit = t.getRect(find.widgetWithText(SbButton, 'Edit customer'));
    final status = t.getRect(find.widgetWithText(SbButton, 'Mark inactive'));
    expect(edit.top, status.top);
    expect(edit.width, status.width);
    expect(edit.height, status.height);
    final orders =
        t.getRect(find.widgetWithText(ExpansionTile, 'Order history'));
    final subscriptions =
        t.getRect(find.widgetWithText(ExpansionTile, 'Current subscription'));
    final payments = t.getRect(find.widgetWithText(ExpansionTile, 'Payments'));
    expect(subscriptions.top - orders.bottom, greaterThanOrEqualTo(12));
    expect(payments.top - subscriptions.bottom, greaterThanOrEqualTo(12));
    expect(f.writes, isEmpty);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets(
      'T-214 search, clear and compact filter use existing query; inactive order disabled',
      (t) async {
    final f = CustomerFixture();
    f.entries.add(customerJson(
        id: 'inactive-customer',
        name: 'Synthetic Inactive',
        status: 'INACTIVE'));
    f.subscribed.add(syntheticCustomerId);
    final m = customers.customerModel(f, MemoryDrafts());
    await t.runAsync(m.load);
    await t.pumpWidget(customers.customerApp(m));
    await t.pumpAndSettle();
    final requests = f.calls.length;
    final field = find.byKey(const ValueKey('customer-search'));
    await customers.reveal(t, field);
    await t.enterText(field, 'Inactive');
    await t.pumpAndSettle();
    expect(m.filtered.single.status.value, 'INACTIVE');
    expect(find.byType(VendorCustomerCard), findsOneWidget);
    final card = t.getRect(find.byType(VendorCustomerCard));
    final orderAction = t.getRect(find.byTooltip('Add order'));
    expect(orderAction.top, lessThan(card.top + 100));
    expect(card.contains(orderAction.center), isTrue);
    expect(
        t
            .widget<VendorCustomerIconAction>(
                find.byType(VendorCustomerIconAction))
            .onPressed,
        isNull);
    await t.tap(find.byTooltip('Clear search'));
    await t.pumpAndSettle();
    expect(m.search, isEmpty);
    await t.tap(find.byKey(const ValueKey('customer-filter')));
    await t.pumpAndSettle();
    await t
        .tap(find.widgetWithText(CheckedPopupMenuItem<String>, 'Subscription'));
    await t.pumpAndSettle();
    expect(m.filter, 'SUBSCRIPTION');
    expect(m.filtered.single.id, syntheticCustomerId);
    expect(f.calls.length, requests);
    expect(f.writes, isEmpty);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });

  for (final screen in ['list', 'search', 'create', 'edit', 'detail']) {
    for (final config in [
      (320.0, 2.0),
      (390.0, 1.0),
      (840.0, 2.0),
      (1280.0, 1.0)
    ]) {
      testWidgets('T-214 $screen fits/scrolls ${config.$1}/${config.$2}',
          (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(config.$1, 1000);
        addTearDown(t.view.resetDevicePixelRatio);
        addTearDown(t.view.resetPhysicalSize);
        final f = CustomerFixture()..entries.clear();
        const longAddress =
            'Apartment 204, Example Residency, Example Road, near the community library, '
            'Example District, Synthetic City\nExample State, Example Landmark';
        for (var i = 0; i < 4; i++) {
          f.entries.add(customerJson(
              id: i == 0 ? syntheticCustomerId : 'synthetic-$i',
              name: [
                'Synthetic Aarav',
                'Synthetic Meera',
                'Synthetic Nisha',
                'Synthetic Ravi'
              ][i],
              status: i == 3 ? 'INACTIVE' : 'ACTIVE')
            ..['address'] = longAddress);
        }
        f.subscribed.add(syntheticCustomerId);
        final m = customers.customerModel(f, MemoryDrafts());
        await t.runAsync(m.load);
        if (screen == 'search') m.query('Aarav', 'ALL');
        final Widget page = switch (screen) {
          'create' => const CustomerEditorPage(),
          'edit' => const CustomerEditorPage(id: syntheticCustomerId),
          'detail' => const CustomerDetailPage(id: syntheticCustomerId),
          _ => const CustomersPage(),
        };
        final boundary = GlobalKey();
        await t.pumpWidget(RepaintBoundary(
            key: boundary,
            child: customers.customerApp(m, child: page, scale: config.$2)));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        if (['list', 'search', 'detail'].contains(screen)) {
          final target = screen == 'list'
              ? find.descendant(
                  of: find.byKey(const ValueKey(syntheticCustomerId)),
                  matching: find.text(longAddress))
              : find.text(longAddress);
          await customers.reveal(t, target);
          final address = t.renderObject<RenderParagraph>(target);
          expect(address.didExceedMaxLines, screen != 'detail');
          if (screen == 'detail') {
            expect(address.size.height, greaterThan(24));
          }
        }
        if (Platform.environment['T214_RENDER'] == '1' && config.$1 == 390) {
          await t.runAsync(() async {
            final image = await (boundary.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
            final data = await image.toByteData(format: ui.ImageByteFormat.png);
            await File(
                    '../../build/t214-vendor-customers-reference/$screen.png')
                .writeAsBytes(data!.buffer.asUint8List());
            image.dispose();
          });
        }
        for (var i = 0; i < 5; i++) {
          await t.drag(find.byType(Scrollable).first, const Offset(0, -500));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        }
        await t.pumpWidget(const SizedBox());
      });
    }
  }
}
