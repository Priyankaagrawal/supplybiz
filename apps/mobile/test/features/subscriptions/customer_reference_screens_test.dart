import 'dart:io';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:dio/dio.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:supplybiz_mobile/core/router/route_widgets.dart';
import 'package:supplybiz_mobile/core/router/guards.dart';
import 'package:supplybiz_mobile/features/profile/customer_profile_overview.dart';
import 'package:supplybiz_mobile/features/subscriptions/customer_subscription_action_page.dart';
import 'package:supplybiz_mobile/features/subscriptions/customer_subscription_calendar.dart';
import '../addresses/address_fixture.dart' show addressJson;
import 'package:supplybiz_mobile/features/home/home_dashboard_widgets.dart'
    show ReferenceArt;
import 'package:supplybiz_mobile/features/profile/profile_controller.dart';
import 'package:supplybiz_mobile/features/subscriptions/customer_subscriptions_pages.dart';
import '../onboarding/onboarding_test.dart' show MemoryDrafts;
import '../profile/profile_test.dart' as profile;
import 'customer_subscriptions_test.dart' as subs;
import 'customer_subscription_fixture.dart';
import 'subscription_fixture.dart' show subscriptionId;

class ReferenceSubscriptionFixture extends CustomerSubscriptionFixture {
  ReferenceSubscriptionFixture() {
    rows.first.addAll({
      'productName': 'Cow Milk (1 L)',
      'startDate': '2026-12-01',
      'effectiveFrom': '2026-12-01',
      'dailyAmountPaise': '6000',
      'monthlyEstimatePaise': '186000',
      'estimateMonth': '2026-12',
      'skips': ['2026-12-10', '2026-12-11', '2026-12-12']
    });
  }
  @override
  Future<ResponseBody> fetch(
      RequestOptions o, Stream<Uint8List>? stream, Future<void>? cancel) async {
    final response = await super.fetch(o, stream, cancel);
    final decoded = jsonDecode(await utf8.decoder.bind(response.stream).join());
    if (decoded is Map<String, dynamic>) {
      if (decoded.containsKey('businessDate')) {
        decoded['businessDate'] = '2026-12-26';
      }
      if (decoded.containsKey('serverTime')) {
        decoded['serverTime'] = '2026-12-26T03:00:00Z';
      }
      if (decoded.containsKey('earliestStartDate')) {
        decoded['earliestStartDate'] = '2026-12-27';
      }
      if (decoded.containsKey('estimateMonth')) {
        decoded['estimateMonth'] = '2026-12';
      }
      if (decoded.containsKey('freeDelivery')) {
        for (final item in decoded['items'] as List) {
          item['productName'] = 'Cow Milk (1 L)';
          item['dailyAmountPaise'] = '6000';
          item['monthlyEstimatePaise'] = '186000';
        }
      }
    }
    return ResponseBody.fromString(jsonEncode(decoded), response.statusCode,
        headers: response.headers);
  }
}

Widget referenceShell(Widget widget, String screen, double scale) {
  final scope = widget as ProviderScope, app = scope.child as MaterialApp;
  final selected = screen == 'profile' ? 'profile' : 'orders';
  final router = GoRouter(initialLocation: '/reference/$selected', routes: [
    StatefulShellRoute.indexedStack(
      builder: (c, s, shell) => RoleShell(shell: shell, role: AppRole.customer),
      branches: [
        for (final branch in [
          'home',
          'orders',
          'khata',
          'services',
          'profile',
          'expenses'
        ])
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/reference/$branch',
                builder: (c, s) =>
                    branch == selected ? app.home! : const SizedBox())
          ])
      ],
    )
  ]);
  addTearDown(router.dispose);
  return ProviderScope(
      overrides: [
        ...scope.overrides,
        if (screen == 'profile')
          customerProfileOverviewProvider
              .overrideWith((ref) async => CustomerProfileOverview(
                  orders: 12,
                  khataPaise: '520000',
                  expensesPaise: '125000',
                  address: AddressResponse.fromJson(addressJson()
                    ..['city'] = 'Anuppur'
                    ..['state'] = 'Madhya Pradesh')))
      ],
      child: MaterialApp.router(
          routerConfig: router,
          theme: app.theme,
          debugShowCheckedModeBanner: false,
          localizationsDelegates: app.localizationsDelegates,
          supportedLocales: app.supportedLocales,
          builder: (c, child) => MediaQuery(
              data: MediaQuery.of(c)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!)));
}

Future<void> capture(WidgetTester t, GlobalKey key, String name) async {
  await t.runAsync(() async {
    final image =
        await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary)
            .toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('../../build/t221-customer-profile-subscriptions/$name.png')
        .writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  setUpAll(() async {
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
    'profile',
    'subscription',
    'editor',
    'quantity',
    'skip'
  ]) {
    for (final spec in [
      (390.0, 1.0),
      (320.0, 2.0),
      if (screen == 'profile') (840.0, 2.0),
      if (screen == 'editor') (1280.0, 1.0)
    ]) {
      testWidgets(
          'T-221 $screen ${spec.$1} ${spec.$2}x readable reference layout',
          (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(spec.$1, 1000);
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        late Widget app;
        final f = ReferenceSubscriptionFixture();
        if (screen == 'profile') {
          final fixture = profile.Fixture();
          fixture.profile['name'] = 'Sample Customer';
          final network = profile.client(fixture);
          addTearDown(network.close);
          final m =
              ProfileController(network, MemoryDrafts(), 'reference-profile');
          await t.runAsync(m.load);
          app = profile.app(m);
        } else {
          final m = subs.customerSubscriptionModel(f, MemoryDrafts());
          addTearDown(m.client.close);
          await t.runAsync(() => m.load(id: subscriptionId));
          app = subs.customerSubscriptionApp(m,
              child: const CustomerSubscriptionsPage(id: subscriptionId));
        }
        final key = GlobalKey(), shadows = debugDisableShadows;
        debugDisableShadows = false;
        try {
          await t.pumpWidget(RepaintBoundary(
              key: key, child: referenceShell(app, screen, spec.$2)));
          await t.pumpAndSettle();
          await t.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 30)));
          await t.pumpAndSettle();
          if (screen == 'editor' || screen == 'quantity') {
            final edit = find.byWidgetPredicate(
                (w) => w is SbButton && w.icon == Icons.edit_calendar_outlined);
            final vertical = find
                .byWidgetPredicate((w) =>
                    w is Scrollable &&
                    axisDirectionToAxis(w.axisDirection) == Axis.vertical)
                .hitTestable();
            for (var i = 0;
                i < 25 && edit.hitTestable().evaluate().isEmpty;
                i++) {
              await t.drag(vertical.first, const Offset(0, -250));
              await t.pumpAndSettle();
            }
            await t.tap(edit.hitTestable());
            await t.pumpAndSettle();
            await t.runAsync(
                () => Future<void>.delayed(const Duration(milliseconds: 40)));
            await t.pumpAndSettle();
            expect(find.byType(CustomerSubscriptionEditor), findsOneWidget);
            if (screen == 'quantity') {
              await t.ensureVisible(find.text('Change Quantity'));
              await t.pumpAndSettle();
              if (spec.$2 > 1.5) {
                final horizontal = find
                    .byWidgetPredicate((w) =>
                        w is Scrollable &&
                        axisDirectionToAxis(w.axisDirection) == Axis.horizontal)
                    .hitTestable();
                final state = t.state<ScrollableState>(horizontal.first);
                state.position.jumpTo(240);
                await t.pumpAndSettle();
              }
              await t.tap(find.text('Change Quantity').hitTestable());
              await t.pumpAndSettle();
            }
          }
          if (screen == 'skip') {
            final button = find.byWidgetPredicate(
                (w) => w is SbButton && w.icon == Icons.event_busy_outlined);
            final vertical = find
                .byWidgetPredicate((w) =>
                    w is Scrollable &&
                    axisDirectionToAxis(w.axisDirection) == Axis.vertical)
                .hitTestable();
            for (var i = 0;
                i < 25 && button.hitTestable().evaluate().isEmpty;
                i++) {
              await t.drag(vertical.first, const Offset(0, -250));
              await t.pumpAndSettle();
            }
            expect(button.hitTestable(), findsOneWidget);
            await t.tap(button.hitTestable());
            await t.pumpAndSettle();
            expect(find.byType(CustomerSubscriptionActionPage), findsOneWidget);
            expect(
                find.descendant(
                    of: find.byType(CustomerSubscriptionActionPage),
                    matching: find.byType(CustomerSkipCalendar)),
                findsOneWidget);
          }
          expect(t.takeException(), isNull);
          expect(f.writes, isEmpty);
          await t.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 40)));
          await t.pumpAndSettle();
          await capture(
              t, key, '$screen-${spec.$1.toInt()}-${spec.$2.toInt()}x');
          for (var i = 0; i < 7; i++) {
            final vertical = find
                .byWidgetPredicate((w) =>
                    w is Scrollable &&
                    axisDirectionToAxis(w.axisDirection) == Axis.vertical)
                .hitTestable();
            if (vertical.evaluate().isEmpty) break;
            await t.drag(vertical.first, const Offset(0, -300));
            await t.pumpAndSettle();
            expect(t.takeException(), isNull);
          }
          if (spec.$1 == 390 && spec.$2 == 1) {
            await capture(t, key, '$screen-390-1x-end');
          }
          await t.pumpWidget(const SizedBox());
        } finally {
          debugDisableShadows = shadows;
        }
      });
    }
  }
  testWidgets(
      'T-221 quantity icons use the existing editor confirmation and unchanged EDIT body',
      (t) async {
    final f = CustomerSubscriptionFixture();
    final m = subs.customerSubscriptionModel(f, MemoryDrafts());
    addTearDown(m.client.close);
    await t.runAsync(() => m.load(id: subscriptionId));
    await t.pumpWidget(subs.customerSubscriptionApp(m,
        child: const CustomerSubscriptionsPage(id: subscriptionId)));
    await t.pumpAndSettle();
    final edit = find.byWidgetPredicate(
        (w) => w is SbButton && w.icon == Icons.edit_calendar_outlined);
    final vertical = find
        .byWidgetPredicate((w) =>
            w is Scrollable &&
            axisDirectionToAxis(w.axisDirection) == Axis.vertical)
        .hitTestable();
    for (var i = 0; i < 25 && edit.hitTestable().evaluate().isEmpty; i++) {
      await t.drag(vertical.first, const Offset(0, -250));
      await t.pumpAndSettle();
    }
    await t.tap(edit.hitTestable());
    await t.pumpAndSettle();
    await t
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pumpAndSettle();
    expect(find.byType(CustomerSubscriptionEditor), findsOneWidget);
    final increase = find.byTooltip('Increase packs per delivery');
    for (var i = 0; i < 25 && increase.hitTestable().evaluate().isEmpty; i++) {
      await t.drag(vertical.first, const Offset(0, -250));
      await t.pumpAndSettle();
    }
    await t.tap(increase.hitTestable());
    await t.pumpAndSettle();
    expect(t.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
        '2');
    for (var i = 0;
        i < 20 && find.text('Change Quantity').hitTestable().evaluate().isEmpty;
        i++) {
      await t.drag(vertical.first, const Offset(0, 300));
      await t.pumpAndSettle();
    }
    await t.tap(find.text('Change Quantity').hitTestable());
    await t.pumpAndSettle();
    expect(t.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
        '2');
    await t.ensureVisible(find.text('Skip Days'));
    await t.tap(find.text('Skip Days'));
    await t.pumpAndSettle();
    expect(find.byType(CustomerSubscriptionActionPage), findsOneWidget);
    final cancel = find.widgetWithText(TextButton, 'Cancel');
    final actionScroll = find
        .byWidgetPredicate((w) =>
            w is Scrollable &&
            axisDirectionToAxis(w.axisDirection) == Axis.vertical)
        .hitTestable();
    for (var i = 0; i < 20 && cancel.hitTestable().evaluate().isEmpty; i++) {
      await t.drag(actionScroll.first, const Offset(0, -300));
      await t.pumpAndSettle();
    }
    await t.tap(cancel.hitTestable());
    await t.pumpAndSettle();
    expect(f.writes, isEmpty);
    expect(t.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
        '2');
    final save = find.byWidgetPredicate(
        (w) => w is SbButton && w.label == 'Update Subscription');
    for (var i = 0; i < 25 && save.hitTestable().evaluate().isEmpty; i++) {
      await t.drag(vertical.first, const Offset(0, -250));
      await t.pumpAndSettle();
    }
    await t.tap(save.hitTestable());
    await t.pumpAndSettle();
    expect(f.writes, isEmpty);
    await t.tap(find.widgetWithText(TextButton, 'Confirm'));
    await t.pumpAndSettle();
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pumpAndSettle();
    final raw = f.writes.single.data;
    final body = raw is String ? jsonDecode(raw) : raw;
    expect(body, {
      'qty': 2,
      'weekdays': [1, 2, 3, 4, 5, 6, 7],
      'timeSlot': 'AM',
      'version': 1
    });
    expect(find.byType(CustomerSubscriptionEditor), findsNothing);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets(
      'T-221 skip calendar confirms exactly one date through the original versioned action',
      (t) async {
    final f = CustomerSubscriptionFixture();
    final model = subs.customerSubscriptionModel(f, MemoryDrafts());
    addTearDown(model.client.close);
    await t.runAsync(() => model.load(id: subscriptionId));
    await t.pumpWidget(subs.customerSubscriptionApp(model,
        child: const CustomerSubscriptionsPage(id: subscriptionId)));
    await t.pumpAndSettle();
    final button = find.byWidgetPredicate(
        (w) => w is SbButton && w.icon == Icons.event_busy_outlined);
    final vertical = find
        .byWidgetPredicate((w) =>
            w is Scrollable &&
            axisDirectionToAxis(w.axisDirection) == Axis.vertical)
        .hitTestable();
    for (var i = 0; i < 25 && button.hitTestable().evaluate().isEmpty; i++) {
      await t.drag(vertical.first, const Offset(0, -250));
      await t.pumpAndSettle();
    }
    expect(button.hitTestable(), findsOneWidget);
    await t.tap(button.hitTestable());
    await t.pumpAndSettle();
    final day = find.descendant(
        of: find.byType(CustomerSubscriptionActionPage),
        matching: find.byKey(const ValueKey('customer-skip-date:2026-11-19')));
    await t.ensureVisible(day);
    await t.tap(day);
    await t.pumpAndSettle();
    expect(f.writes, isEmpty);
    final confirm = find.widgetWithText(TextButton, 'Save Changes');
    await t.ensureVisible(confirm);
    await t.tap(confirm);
    await t.pumpAndSettle();
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pumpAndSettle();
    expect(f.writes, hasLength(1));
    final raw = f.writes.single.data;
    final body = raw is String ? jsonDecode(raw) : raw;
    expect(body, {'version': 1, 'date': '2026-11-19'});
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
}
