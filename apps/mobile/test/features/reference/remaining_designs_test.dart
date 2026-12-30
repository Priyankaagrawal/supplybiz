// Read-only current-screen captures. No application changes or baseline refresh.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart' show ContentApi;
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/core/network/network_client.dart';
import 'package:supplybiz_mobile/features/addresses/address_editor.dart';
import 'package:supplybiz_mobile/features/service_area/service_area_controller.dart';
import 'package:supplybiz_mobile/features/service_area/service_area_page.dart';
import 'package:supplybiz_mobile/features/subscriptions/vendor_subscriptions_pages.dart';
import 'package:supplybiz_mobile/features/deliveries/deliveries_controller.dart';
import 'package:supplybiz_mobile/features/customers/vendor_order_controller.dart';
import 'package:supplybiz_mobile/features/customers/vendor_order_page.dart';
import 'package:supplybiz_mobile/features/profile/profile_controller.dart';
import 'package:supplybiz_mobile/features/profile/profile_pages.dart';
import 'package:supplybiz_mobile/features/dashboard/dashboard_page.dart';
import 'package:supplybiz_mobile/features/home/location_page.dart';
import 'package:supplybiz_mobile/features/home/search_page.dart';
import 'package:supplybiz_mobile/features/onboarding/onboarding_pages.dart';
import 'package:supplybiz_mobile/features/onboarding/onboarding_controller.dart';
import 'package:supplybiz_mobile/core/widgets/remaining_reference.dart';
import 'package:supplybiz_mobile/features/home/home_dashboard_widgets.dart'
    show ReferenceArt;
import 'package:supplybiz_mobile/features/auth/auth_pages.dart';
import 'package:supplybiz_mobile/features/auth/session_controller.dart';
import 'package:supplybiz_mobile/core/router/route_widgets.dart';
import 'package:supplybiz_mobile/core/router/routing_controller.dart';
import 'package:supplybiz_mobile/core/config/app_environment.dart';
import 'package:supplybiz_mobile/features/privacy/account_deletion.dart';
import 'package:supplybiz_mobile/features/orders/vendor_order_management_page.dart';
import '../orders/vendor_reference_screens_test.dart' as reference;
import '../privacy/account_deletion_test.dart' as deletion;
import '../onboarding/onboarding_test.dart' as onboarding;
import '../plans/plans_test.dart' as plans;
import '../availability/availability_test.dart' as availability;
import '../availability/availability_fixture.dart';
import '../service_area/service_area_test.dart' as area;
import '../subscriptions/vendor_subscriptions_test.dart' as subscriptions;
import '../subscriptions/subscription_fixture.dart';
import '../deliveries/deliveries_test.dart' as deliveries;
import '../orders/orders_test.dart' as orders;
import '../addresses/addresses_test.dart' as addresses;
import '../addresses/address_fixture.dart';
import '../profile/profile_test.dart' as profile;
import '../home/home_test.dart' as home;
import '../home/home_fixture.dart';
import '../customers/vendor_order_test.dart' as vendor_order;
import '../customers/customer_fixture.dart' show syntheticCustomerId;
import '../help/help_test.dart' as help;
import '../dashboard/dashboard_test.dart' as dashboard;
import '../notifications/notifications_test.dart' as notifications;
import '../notifications/notification_fixture.dart';
import '../auth/auth_fixture.dart' show testAuthConfig;

class PreviewSession extends NotificationSession {
  @override
  AuthState build() {
    config = testAuthConfig;
    return super.build();
  }
}

Widget app(Widget page, [List<Override> overrides = const []]) => ProviderScope(
    overrides: overrides,
    child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: sbLightTheme(const Locale('en')),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...SbLocalizations.delegates
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: page));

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
    await ReferenceArt.precache();
  });
  for (final name in [
    'vendor-deliveries',
    'vendor-sync-queue',
    'vendor-availability',
    'vendor-plans',
    'vendor-service-area',
    'vendor-subscription-detail',
    'vendor-subscription-settings',
    'vendor-create-order',
    'vendor-more',
    'vendor-kyc',
    'vendor-subscription-editor',
    'vendor-subscription-approval',
    'vendor-subscription-list',
    'vendor-business-settings',
    'vendor-delivery-settings',
    'customer-addresses',
    'customer-address-editor',
    'customer-location',
    'customer-search',
    'customer-help',
    'shared-account-settings',
    'shared-account-edit',
    'shared-account-profile',
    'shared-common-settings',
    'shared-about',
    'shared-legal',
    'shared-notifications',
    'shared-delete',
  ]) {
    for (final spec in [(390.0, 1.0), (320.0, 2.0), (768.0, 1.0)]) {
      if (Platform.environment['SB_REFERENCE_MOBILE_ONLY'] == '1' &&
          spec.$1 != 390) { continue; }
      testWidgets('T-228 $name ${spec.$1} ${spec.$2}', (t) async {
        final originalShadows = debugDisableShadows;
        debugDisableShadows = false;
        try {
          t.view.physicalSize = Size(
              spec.$1,
              double.tryParse(
                      Platform.environment['SB_REFERENCE_HEIGHT'] ?? '') ??
                  1000);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          Widget page;
          final store = onboarding.MemoryDrafts();
          if (name == 'vendor-plans') {
            final m = plans.model(plans.PlansFixture(), store);
            addTearDown(m.client.close);
            await t.runAsync(m.load);
            page = plans.app(m);
          } else if (name == 'vendor-availability') {
            final m =
                availability.availabilityModel(AvailabilityFixture(), store);
            addTearDown(m.client.close);
            await t.runAsync(m.load);
            page = availability.availabilityApp(m);
          } else if (name == 'vendor-subscription-list' ||
              name == 'vendor-business-settings' ||
              name == 'vendor-delivery-settings') {
            page = await reference.referenceApp(
                t,
                name == 'vendor-business-settings'
                    ? 'business'
                    : name == 'vendor-delivery-settings'
                        ? 'delivery'
                        : 'orders',
                1);
            if (name == 'vendor-subscription-list') {
              final p = page as ProviderScope;
              page = app(
                  const VendorOrderManagementPage(initialSubscriptions: true),
                  p.overrides);
            }
          } else if (name.startsWith('vendor-subscription')) {
            final m = subscriptions.subscriptionModel(
                SubscriptionFixture()
                  ..rows.first['status'] =
                      (name == 'vendor-subscription-approval'
                          ? 'PENDING_APPROVAL'
                          : 'ACTIVE'),
                store);
            addTearDown(m.client.close);
            await t.runAsync(m.load);
            page = subscriptions.subscriptionApp(m,
                child: name.endsWith('settings')
                    ? const VendorSubscriptionSettingsPage()
                    : name.endsWith('editor')
                        ? VendorSubscriptionEditor(model: m)
                        : const VendorSubscriptionsPage(id: subscriptionId));
          } else if (name == 'vendor-service-area') {
            final client = NetworkClient(
                baseUrl: 'https://api.example.test',
                session: onboarding.TestSession(),
                adapter: area.AreaApi()..step = 4);
            addTearDown(client.close);
            final m = ServiceAreaController(client, store, 'preview');
            await t.runAsync(m.load);
            page = app(const ServiceAreaPage(),
                [serviceAreaProvider.overrideWith((ref) => m)]);
          } else if (name == 'vendor-deliveries' ||
              name == 'vendor-sync-queue') {
            final client = orders.ordersClient(deliveries.DeliveriesFixture());
            addTearDown(client.close);
            final m = DeliveriesController(client.dio, store, 'preview');
            await t.runAsync(m.load);
            page = deliveries.deliveriesApp(m, queue: name.endsWith('queue'));
          } else if (name == 'vendor-create-order') {
            final (m, _) =
                vendor_order.harness(vendor_order.VendorOrderFixture(), store);
            await t.runAsync(m.load);
            page = app(const VendorCustomerOrderPage(syntheticCustomerId), [
              vendorOrderProvider(syntheticCustomerId).overrideWith((ref) => m)
            ]);
          } else if (name == 'vendor-more') {
            final m = dashboard.model(dashboard.DashboardFixture(), store);
            addTearDown(m.client.close);
            await t.runAsync(m.load);
            page = dashboard.app(m, page: const VendorMorePage());
          } else if (name == 'vendor-kyc') {
            final m = onboarding.makeController(
                onboarding.OnboardingFixture()..step = 3, store);
            await t.runAsync(m.load);
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
                .setMockMethodCallHandler(
                    const MethodChannel('in.supplybiz/onboarding'),
                    (_) async => null);
            page = app(const OnboardingPage(kycOnly: true),
                [onboardingProvider.overrideWith((ref) => m)]);
          } else if (name == 'customer-addresses' ||
              name == 'customer-address-editor') {
            final f = AddressFixture()..rows.add(addressJson());
            final m = addresses.addressModel(f, store);
            await t.runAsync(m.load);
            page = name.endsWith('editor')
                ? addresses.addressApp(m,
                    home: const AddressEditorPage(id: addressId))
                : addresses.addressApp(m);
          } else if (name == 'customer-location' || name == 'customer-search') {
            final f = HomeFixture(), m = home.homeModel(f, store);
            final search = home.searchModel(f, store);
            await t.runAsync(() async {
              await m.load();
              await search.search('milk');
            });
            page = home.homeApp(m, f,
                search: search,
                home: name.endsWith('location')
                    ? const CustomerLocationPage()
                    : const CustomerSearchPage());
          } else if (name == 'customer-help') {
            final (client, m) = help.model(help.Fixture(), store);
            addTearDown(client.close);
            await t.runAsync(m.load);
            page = help.app(m);
          } else if (name == 'shared-common-settings') {
            final routing = RoutingController();
            addTearDown(routing.dispose);
            page = app(
                AppRoutingScope(
                    controller: routing,
                    environment: AppEnvironment.dev,
                    child: const AuthPage(RouteTitle.settings)),
                [
                  authEnabledProvider.overrideWithValue(true),
                  authConfigProvider.overrideWithValue(testAuthConfig),
                  sessionProvider.overrideWith(() => PreviewSession()),
                ]);
          } else if (name == 'shared-delete') {
            final client = deletion.client(deletion.Fixture());
            addTearDown(client.close);
            final m = DeletionController(
                client, () async => 'synthetic-device', () async {});
            await t.runAsync(m.load);
            page = deletion.host(m);
          } else if (name == 'shared-about') {
            page = app(const ProfileAboutPage(),
                [profileVersionProvider.overrideWith((ref) async => '0.1.0')]);
          } else if (name == 'shared-legal') {
            final client = profile.client(profile.Fixture());
            addTearDown(client.close);
            final m = ProfileLegalController(ContentApi(client.dio), 'TERMS');
            await t.runAsync(m.load);
            page = app(const ProfileLegalPage(type: 'TERMS'),
                [profileLegalProvider('TERMS').overrideWith((ref) => m)]);
          } else if (name == 'shared-notifications') {
            final m = notifications.notificationModel(NotificationFixture());
            page = notifications.notificationApp(
                m, FakePushGateway(), NotificationSession());
          } else {
            final client = profile.client(profile.Fixture());
            addTearDown(client.close);
            final m = ProfileController(client, store, 'preview-profile');
            await t.runAsync(m.load);
            page = app(
                AccountProfilePage(
                    section: name.endsWith('profile')
                        ? null
                        : name.endsWith('edit')
                            ? 'edit'
                            : 'settings'),
                [profileProvider.overrideWith((ref) => m)]);
          }
          final scope = page as ProviderScope;
          final material = scope.child as MaterialApp;
          page = ProviderScope(
              overrides: scope.overrides,
              child: material.routerConfig == null
                  ? MaterialApp(
                      debugShowCheckedModeBanner: false,
                      theme: material.theme,
                      localizationsDelegates: material.localizationsDelegates,
                      supportedLocales: material.supportedLocales,
                      builder: (context, child) {
                        final built =
                            material.builder?.call(context, child) ?? child!;
                        return MediaQuery(
                            data: MediaQuery.of(context).copyWith(
                                textScaler: TextScaler.linear(spec.$2)),
                            child: built is MediaQuery ? built.child : built);
                      },
                      home: material.home)
                  : MaterialApp.router(
                      debugShowCheckedModeBanner: false,
                      routerConfig: material.routerConfig,
                      theme: material.theme,
                      localizationsDelegates: material.localizationsDelegates,
                      supportedLocales: material.supportedLocales,
                      builder: (context, child) {
                        final built =
                            material.builder?.call(context, child) ?? child!;
                        return MediaQuery(
                            data: MediaQuery.of(context).copyWith(
                                textScaler: TextScaler.linear(spec.$2)),
                            child: built is MediaQuery ? built.child : built);
                      }));
          final key = GlobalKey();
          await t.pumpWidget(RepaintBoundary(key: key, child: page));
          await t.runAsync(() async =>
              Future<void>.delayed(const Duration(milliseconds: 150)));
          await t.pumpAndSettle();
          if (name == 'vendor-subscription-editor' &&
              Platform.environment['SB_REFERENCE_EXAMPLE_SELECTION'] == '1') {
            // Match the selected draft shown in the approved preview by using
            // the actual controls and loaded fixtures; no server mutation.
            for (var i = 0; i < 3; i++) {
              final field = find
                  .byWidgetPredicate(
                      (w) => w is DropdownButtonFormField<String>)
                  .at(i);
              await t.ensureVisible(field);
              final control = t.widget<DropdownButton<String>>(find
                  .descendant(
                      of: field, matching: find.byType(DropdownButton<String>))
                  .first);
              final label = control.items!.first.child as Text;
              await t.tap(field);
              await t.pumpAndSettle();
              await t.tap(find.text(label.data!).last);
              await t.pumpAndSettle();
            }
            for (final scroll
                in t.stateList<ScrollableState>(find.byType(Scrollable))) {
              if (scroll.axisDirection == AxisDirection.down) {
                scroll.position.jumpTo(0);
              }
            }
            await t.pumpAndSettle();
          }
          await t.runAsync(() async =>
              Future<void>.delayed(const Duration(milliseconds: 200)));
          await t.pumpAndSettle();
          await t.runAsync(() async {
            final image = await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage(pixelRatio: 2);
            final data = await image.toByteData(format: ui.ImageByteFormat.png);
            await File(
                    '../../build/${Platform.environment['SB_REFERENCE_OUTPUT'] ?? 't228-remaining-designs'}/$name-${spec.$1.toInt()}-${(spec.$2 * 100).toInt()}.png')
                .writeAsBytes(data!.buffer.asUint8List());
            image.dispose();
          });
          expect(t.takeException(), isNull);
          expect(
              find.byType(RemainingReferencePage).evaluate().isNotEmpty ||
                  name == 'vendor-subscription-list' ||
                  name == 'vendor-business-settings' ||
                  name == 'vendor-delivery-settings',
              isTrue);
          if (name == 'vendor-subscription-approval') {
            await addresses.reveal(t, find.text('Approve'));
            expect(find.text('Approve'), findsOneWidget);
            expect(find.text('Reject'), findsOneWidget);
          }
          if (Platform.environment['SB_REFERENCE_BOTTOM_CAPTURE'] == '1') {
            final scrolls = t
                .stateList<ScrollableState>(find.byType(Scrollable))
                .where((s) =>
                    s.axisDirection == AxisDirection.down &&
                    s.position.maxScrollExtent > 0)
                .toList()
              ..sort((a, b) => b.position.maxScrollExtent
                  .compareTo(a.position.maxScrollExtent));
            if (scrolls.isNotEmpty) {
              scrolls.first.position
                  .jumpTo(scrolls.first.position.maxScrollExtent);
              await t.pumpAndSettle();
              await t.runAsync(() async {
                final image = await (key.currentContext!.findRenderObject()!
                        as RenderRepaintBoundary)
                    .toImage(pixelRatio: 2);
                final data =
                    await image.toByteData(format: ui.ImageByteFormat.png);
                await File(
                        '../../build/${Platform.environment['SB_REFERENCE_OUTPUT'] ?? 't228-remaining-designs'}/$name-bottom.png')
                    .writeAsBytes(data!.buffer.asUint8List());
                image.dispose();
              });
              expect(t.takeException(), isNull);
            }
          }
          await t.pumpWidget(const SizedBox.shrink());
        } finally {
          debugDisableShadows = originalShadows;
        }
      });
    }
  }
}
