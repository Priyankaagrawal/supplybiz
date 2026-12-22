import 'dart:async';
import 'package:go_router/go_router.dart';
import 'package:supplybiz_mobile/features/home/dashboard_spending.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/core/network/app_failure.dart';
import 'package:supplybiz_mobile/core/network/network_client.dart';
import 'package:supplybiz_mobile/core/config/app_environment.dart';
import 'package:supplybiz_mobile/core/router/app_router.dart';
import 'package:supplybiz_mobile/core/router/guards.dart';
import 'package:supplybiz_mobile/core/router/routing_controller.dart';
import 'package:supplybiz_mobile/core/router/route_widgets.dart';
import 'package:supplybiz_mobile/features/auth/auth_pages.dart'
    show authEnabledProvider;
import 'package:supplybiz_mobile/core/storage/device_location.dart';
import 'package:supplybiz_mobile/features/home/home_controller.dart';
import 'package:supplybiz_mobile/features/home/home_page.dart';
import 'package:supplybiz_mobile/features/home/home_dashboard_widgets.dart';
import 'package:supplybiz_mobile/features/home/location_page.dart';
import 'package:supplybiz_mobile/features/home/search_page.dart';
import 'package:supplybiz_mobile/features/notifications/notifications_controller.dart';
import 'package:ui_kit/ui_kit.dart';
import '../onboarding/onboarding_test.dart' show MemoryDrafts, TestSession;
import '../addresses/addresses_test.dart' show reveal;
import '../auth/auth_fixture.dart' show testAuthConfig;
import '../notifications/notification_fixture.dart' show NotificationSession;
import 'package:supplybiz_mobile/features/auth/session_controller.dart';
import 'package:supplybiz_mobile/features/customers/customer_links_controller.dart';
import 'home_fixture.dart';

const manualLocation = HomeLocation(
    address: 'Synthetic area',
    city: 'Synthetic city',
    pincode: '560001',
    latitude: 12.97,
    longitude: 77.59);
NetworkClient fixtureClient(HomeFixture fixture) => NetworkClient(
    baseUrl: 'https://api.example.test',
    session: TestSession(),
    adapter: fixture,
    delay: (_) async {});
HomeController homeModel(HomeFixture fixture, MemoryDrafts store,
    {String owner = 'synthetic:home'}) {
  final client = fixtureClient(fixture);
  addTearDown(client.close);
  return HomeController(client, store, owner);
}

HomeSearchController searchModel(HomeFixture fixture, MemoryDrafts store,
    {HomeLocation? location = manualLocation,
    String? category,
    String owner = 'synthetic:search'}) {
  final client = fixtureClient(fixture);
  addTearDown(client.close);
  return HomeSearchController(
      DiscoveryApi(client.dio), location, category, store, owner);
}

Widget homeApp(HomeController model, HomeFixture fixture,
    {Widget home = const CustomerHomePage(),
    double scale = 1,
    HomeSearchController? search,
    SessionController Function()? sessionBuilder}) {
  final client = fixtureClient(fixture);
  addTearDown(client.close);
  return ProviderScope(
      overrides: [
        authConfigProvider.overrideWithValue(testAuthConfig),
        authAdapterProvider.overrideWithValue(fixture),
        sessionProvider
            .overrideWith(sessionBuilder ?? () => NotificationSession()),
        customerLinksProvider.overrideWith((ref) => CustomerLinksController(
            client,
            MemoryDrafts(),
            '${testAuthConfig.baseUrl}:synthetic:links')),
        homeProvider.overrideWith((ref) => model),
        notificationsProvider.overrideWith((ref) =>
            NotificationsController(NotificationsApi(client.dio), 'synthetic')),
        if (search != null)
          homeSearchProvider(null).overrideWith((ref) => search)
      ],
      child: MaterialApp(
          debugShowCheckedModeBanner: false,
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
          home: home));
}

void main() {
  test(
      'T-203 search defaults to delivery city and resets pagination when city changes',
      () async {
    final f = HomeFixture(), m = searchModel(f, MemoryDrafts());
    addTearDown(m.dispose);
    await m.search('milk');
    expect(f.calls.last.uri.queryParameters['city'], manualLocation.city);
    await m.search('milk', city: '  Synthetic Other  ');
    expect(m.city, 'Synthetic Other');
    expect(f.calls.last.uri.queryParameters['city'], 'Synthetic Other');
    expect(f.calls.last.uri.queryParameters['cursor'], isNull);
    await m.search('city', city: '');
    expect(m.city, '');
  });

  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
      'T-198 quick actions and reference controls navigate to existing flows',
      (tester) async {
    final fixture = HomeFixture(), model = homeModel(fixture, MemoryDrafts());
    await tester.runAsync(model.load);
    final router = GoRouter(initialLocation: '/customer/home', routes: [
      GoRoute(
          path: '/customer/home', builder: (_, __) => const CustomerHomePage()),
      for (final path in [
        '/customer/vendors',
        '/customer/favorites',
        '/customer/search',
        '/customer/expenses',
        '/customer/orders',
        '/customer/services'
      ])
        GoRoute(
            path: path,
            builder: (_, state) => Scaffold(body: Text(state.uri.toString()))),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(homeApp(model, fixture,
        home: MaterialApp.router(
            routerConfig: router,
            theme: sbLightTheme(const Locale('en')),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...SbLocalizations.delegates
            ],
            supportedLocales: AppLocalizations.supportedLocales)));
    await tester.pumpAndSettle();
    // The production stateful shell retains Home; retain its fixture here too.
    final keepHome =
        ProviderScope.containerOf(tester.element(find.byType(CustomerHomePage)))
            .listen(homeProvider, (_, __) {});
    addTearDown(keepHome.close);
    final cases = <(Finder, String)>[
      (find.text('Add Vendor'), '/customer/vendors'),
      (find.text('Place Order'), '/customer/vendors'),
      (find.text('Add Subscription'), '/customer/vendors?subscription=true'),
      (find.text('Repeat Order'), '/customer/orders?tab=DELIVERED'),
      (find.text('Outside expenses'), '/customer/expenses'),
      (find.text('Explore Services'), '/customer/services'),
      (find.byTooltip('Favorites'), '/customer/favorites'),
    ];
    for (final entry in cases) {
      await reveal(tester, entry.$1);
      await tester.tap(entry.$1);
      await tester.pumpAndSettle();
      expect(find.text(entry.$2), findsOneWidget);
      expect(tester.takeException(), isNull);
      router.go('/customer/home');
      await tester.pumpAndSettle();
    }
  });
  test(
      'T-198 spend metrics retain offline values and purge them on role denial',
      () async {
    final fixture = HomeFixture(), client = fixtureClient(fixture);
    addTearDown(client.close);
    final model = DashboardSpending(CustomerExpensesApi(client.dio));
    addTearDown(model.dispose);
    await model.load();
    expect(model.data!.summary.allTimeTotalPaise, '520000');
    fixture.offline = true;
    await model.load();
    expect(model.stale, isTrue);
    expect(model.data, isNotNull);
    fixture
      ..offline = false
      ..deny = true;
    await model.load();
    expect(model.failure, isA<ForbiddenFailure>());
    expect(model.data, isNull);
    expect(fixture.calls.every((r) => r.method == 'GET'), isTrue);
  });
  testWidgets(
      'Home hides vendor linking when no request, including read failure',
      (tester) async {
    final fixture = HomeFixture(), model = homeModel(fixture, MemoryDrafts());
    await tester.runAsync(model.load);
    await tester.pumpWidget(homeApp(model, fixture));
    await tester.pumpAndSettle();
    final links =
        ProviderScope.containerOf(tester.element(find.byType(CustomerHomePage)))
            .read(customerLinksProvider);
    await tester.runAsync(links.load);
    await tester.pumpAndSettle();
    expect(find.text('Link vendor accounts'), findsNothing);
    expect(find.text('No vendor accounts waiting to be linked.'), findsNothing);
    fixture.offline = true;
    await tester.runAsync(links.load);
    await tester.pumpAndSettle();
    expect(links.failure, isNotNull);
    expect(find.text('Link vendor accounts'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Home removes link panel after the last pending request clears',
      (tester) async {
    final fixture = HomeFixture()
      ..linkRequests.add({
        'id': '77777777-7777-4777-8777-777777777777',
        'vendorId': '88888888-8888-4888-8888-888888888888',
        'businessName': 'Synthetic pending vendor'
      });
    final model = homeModel(fixture, MemoryDrafts());
    await tester.runAsync(model.load);
    await tester.pumpWidget(homeApp(model, fixture));
    await tester.pumpAndSettle();
    final links =
        ProviderScope.containerOf(tester.element(find.byType(CustomerHomePage)))
            .read(customerLinksProvider);
    await tester.runAsync(links.load);
    await tester.pumpAndSettle();
    expect(find.text('Link vendor accounts'), findsOneWidget);
    fixture.linkRequests.clear();
    await tester.runAsync(links.load);
    await tester.pumpAndSettle();
    expect(find.text('Link vendor accounts'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  for (final width in [320.0, 390.0, 840.0, 1280.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('Customer reference dashboard fits $width at $scale text',
          (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 900);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final fixture = HomeFixture(),
            model = homeModel(fixture, MemoryDrafts());
        await tester.runAsync(model.load);
        await tester.pumpWidget(homeApp(model, fixture, scale: scale));
        await tester.pumpAndSettle();
        expect(find.text('Your Daily Supply Partner'), findsOneWidget);
        expect(tester.takeException(), isNull);
        for (final label in [
          'Milk & Dairy',
          'Explore Services',
          'Quick Actions',
          'Place Order',
          "Today's deliveries"
        ]) {
          await reveal(tester, find.text(label));
          expect(tester.takeException(), isNull);
        }
      });
    }
  }
  testWidgets(
      'TC-064 resumes an initially empty Home and reveals a newly added matching Vendor',
      (tester) async {
    final fixture = HomeFixture(), model = homeModel(fixture, MemoryDrafts());
    await tester.runAsync(model.load);
    await tester.pumpWidget(homeApp(model, fixture));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
        tester.element(find.byType(CustomerHomePage)));
    final links = container.read(customerLinksProvider);
    await tester.runAsync(links.load);
    await tester.pumpAndSettle();
    expect(links.requests, isEmpty);
    expect(find.text('Link account'), findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    fixture.linkRequests.add({
      'id': '77777777-7777-4777-8777-777777777777',
      'vendorId': '88888888-8888-4888-8888-888888888888',
      'businessName': 'Synthetic newly added vendor'
    });
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();

    expect(links.requests.single.businessName, 'Synthetic newly added vendor');
    expect(find.text('Synthetic newly added vendor'), findsOneWidget);
    expect(find.text('Link account'), findsOneWidget);
    expect(fixture.calls.where((request) => request.method != 'GET'), isEmpty);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
      'TC-064 Home resume does not read Customer data after a role change or logout',
      (tester) async {
    final fixture = HomeFixture(), model = homeModel(fixture, MemoryDrafts());
    await tester.runAsync(model.load);
    await tester.pumpWidget(homeApp(model, fixture));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
        tester.element(find.byType(CustomerHomePage)));
    final session =
        container.read(sessionProvider.notifier) as NotificationSession;
    await session.selectRole('VENDOR');
    await tester.pumpAndSettle();
    final reads = fixture.calls.length;
    for (final signedOut in [false, true]) {
      if (signedOut) session.signOut();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pumpAndSettle();
      expect(fixture.calls.length, reads);
    }
    await tester.pumpWidget(const SizedBox());
  });
  test(
      'search authorization denial clears memory even if encrypted cache cleanup fails',
      () async {
    final f = HomeFixture(),
        store = MemoryDrafts(),
        model = searchModel(f, store);
    addTearDown(model.dispose);
    await model.search('milk');
    store.fail = true;
    f.deny = true;
    await expectLater(model.search('milk'), completes);
    expect(model.items, isEmpty);
    expect(model.recent, isEmpty);
    expect(model.failure?.code, 'CACHE_CLEAR_FAILED');
  });
  testWidgets(
      'T-043 typed Home to location selection to category search uses live controller state',
      (tester) async {
    final f = HomeFixture(),
        store = MemoryDrafts(),
        m = homeModel(f, store),
        search = searchModel(f, store, category: homeCategoryId);
    await tester.runAsync(m.load);
    final client = fixtureClient(f);
    addTearDown(client.close);
    final routing = RoutingController()
      ..update(const RouteAccess(signedIn: true, activeRole: AppRole.customer));
    final router = createAppRouter(routing, initialLocation: '/customer/home');
    addTearDown(router.dispose);
    addTearDown(routing.dispose);
    await tester.pumpWidget(ProviderScope(
        overrides: [
          authEnabledProvider.overrideWithValue(true),
          sessionProvider.overrideWith(() => NotificationSession()),
          customerLinksProvider.overrideWith((ref) => CustomerLinksController(
              client, MemoryDrafts(), 'synthetic:links')),
          authConfigProvider.overrideWithValue(testAuthConfig),
          authAdapterProvider.overrideWithValue(f),
          homeProvider.overrideWith((ref) => m),
          homeSearchProvider(homeCategoryId).overrideWith((ref) => search),
          notificationsProvider.overrideWith((ref) => NotificationsController(
              NotificationsApi(client.dio), 'synthetic'))
        ],
        child: AppRoutingScope(
            controller: routing,
            environment: AppEnvironment.dev,
            child: MaterialApp.router(
                routerConfig: router,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  ...SbLocalizations.delegates
                ],
                supportedLocales: AppLocalizations.supportedLocales))));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(
        '${m.location!.address}, ${m.location!.city} · ${m.location!.pincode}'));
    await tester.pumpAndSettle();
    expect(find.byType(CustomerLocationPage), findsOneWidget);
    await tester.enterText(
        find.byKey(const ValueKey('home-address')), 'Another synthetic area');
    await reveal(tester, find.text('Use this location'));
    await tester.runAsync(() async {
      await tester.tap(find.text('Use this location'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(find.byType(CustomerHomePage), findsOneWidget);
    expect(m.location!.address, 'Another synthetic area');
    await reveal(tester, find.text('Milk & Dairy'));
    await tester.tap(find.text('Milk & Dairy'));
    await tester.pumpAndSettle();
    expect(find.byType(CustomerSearchPage), findsOneWidget);
    expect(find.text('Synthetic search vendor'), findsOneWidget);
  });
  test(
      'TC-201 home defaults to owned saved address, paginates snapshots and refreshes persisted status',
      () async {
    final f = HomeFixture(), m = homeModel(f, MemoryDrafts());
    addTearDown(m.dispose);
    await m.load();
    expect(m.location?.pincode, '560001');
    expect(m.home!.deliveries.single.items.single.name, 'Synthetic milk');
    await m.more();
    expect(m.home!.deliveries, hasLength(2));
    f.status = 'PREPARING';
    await m.load();
    expect(m.home!.deliveries.single.status.value, 'PREPARING');
    expect(f.calls.where((r) => r.method != 'GET'), isEmpty);
  });
  test(
      'TC-200 selected location is account-scoped and restores without an automatic GPS request',
      () async {
    final f = HomeFixture()..addresses = [], store = MemoryDrafts();
    var m = homeModel(f, store);
    await m.load();
    expect(m.location, isNull);
    expect(await m.select(manualLocation), isTrue);
    m.dispose();
    m = homeModel(f, store);
    addTearDown(m.dispose);
    await m.load();
    expect(m.location?.address, manualLocation.address);
    final other = homeModel(f, store, owner: 'another-account:home');
    addTearDown(other.dispose);
    await other.load();
    expect(other.location, isNull);
    expect(
        await m.select(const HomeLocation(
            address: 'x',
            city: 'x',
            pincode: '000000',
            latitude: 0,
            longitude: 0)),
        isFalse);
  });
  test(
      'midnight invalid cursor reloads the first page; offline home is stale and role denial purges private state',
      () async {
    final f = HomeFixture(), store = MemoryDrafts(), m = homeModel(f, store);
    addTearDown(m.dispose);
    await m.load();
    f
      ..invalidCursor = true
      ..day = '2026-11-13';
    await m.more();
    expect(m.home!.businessDate.day, 13);
    expect(m.home!.deliveries, hasLength(1));
    f.offline = true;
    await m.load();
    expect(m.stale, isTrue);
    expect(m.home, isNotNull);
    f
      ..offline = false
      ..deny = true;
    await m.load();
    expect(m.failure, isA<ForbiddenFailure>());
    expect(m.home, isNull);
    expect(m.location, isNull);
    expect(await store.read(m.owner), isEmpty);
  });
  test(
      'TC-202 search sends validated location/category and stores bounded recent searches only within the account',
      () async {
    final f = HomeFixture(),
        store = MemoryDrafts(),
        m = searchModel(f, store, category: homeCategoryId);
    addTearDown(m.dispose);
    await m.search('milk');
    expect(m.items.single.businessName, 'Synthetic search vendor');
    expect(f.calls.last.queryParameters, containsPair('pincode', '560001'));
    expect(
        f.calls.last.queryParameters, containsPair('category', homeCategoryId));
    for (var i = 0; i < 12; i++) {
      await m.search('Synthetic $i');
    }
    expect(m.recent, hasLength(10));
    final restored = searchModel(f, store, category: homeCategoryId);
    addTearDown(restored.dispose);
    await restored.search('');
    expect(restored.recent, hasLength(10));
    final other = searchModel(f, store, owner: 'other:search');
    addTearDown(other.dispose);
    await other.search('');
    expect(other.recent, isEmpty);
    final noLocation = searchModel(f, store, location: null);
    addTearDown(noLocation.dispose);
    final count = f.calls.length;
    await noLocation.search('milk');
    expect(f.calls.length, count);
  });
  test(
      'TC-203 search handles empty/error/authorization states and ignores disposed responses',
      () async {
    final f = HomeFixture()..emptySearch = true,
        m = searchModel(f, MemoryDrafts());
    addTearDown(m.dispose);
    await m.search('none');
    expect(m.ready, isTrue);
    expect(m.items, isEmpty);
    f.offline = true;
    await m.search('milk');
    expect(m.failure, isA<NetworkFailure>());
    f
      ..offline = false
      ..deny = true;
    await m.search('milk');
    expect(m.items, isEmpty);
    expect(m.recent, isEmpty);
    final gate = Completer<void>(),
        late = HomeFixture()..gate = gate,
        disposed = searchModel(late, MemoryDrafts());
    final pending = disposed.search('milk');
    await late.started.future;
    disposed.dispose();
    gate.complete();
    await pending;
    expect(disposed.items, isEmpty);
  });
  test(
      'TC-200 manual coordinate/pincode boundaries reject missing, infinite and out-of-range input',
      () {
    for (final field in [
      'address',
      'city',
      'pincode',
      'latitude',
      'longitude'
    ]) {
      expect(validHomeLocationField(field, ''), isFalse);
    }
    for (final n in ['NaN', 'Infinity', '91', '-91']) {
      expect(validHomeLocationField('latitude', n), isFalse);
    }
    expect(validHomeLocationField('latitude', '-90'), isTrue);
    expect(validHomeLocationField('longitude', '180'), isTrue);
    expect(validHomeLocationField('pincode', '000000'), isFalse);
  });
  testWidgets(
      'TC-201 200% home renders snapshots/statuses and disables coming-soon categories',
      (tester) async {
    final f = HomeFixture(), m = homeModel(f, MemoryDrafts());
    await tester.runAsync(m.load);
    await tester.pumpWidget(homeApp(m, f, scale: 2));
    await tester.pumpAndSettle();
    final coming = find.byKey(const ValueKey('home-category:3'));
    await reveal(tester, coming);
    expect(tester.widget<DashboardCategoryTile>(coming).available, isFalse);
    await tester.tap(coming);
    await tester.pumpAndSettle();
    expect(find.textContaining('Coming soon'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    await reveal(tester, find.text('Scheduled'));
    expect(find.text('Synthetic milk'), findsOneWidget);
    expect(find.text('2 packs'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'TC-200 denied GPS leaves manual 200% form available without mutating saved addresses',
      (tester) async {
    final f = HomeFixture()..addresses = [], m = homeModel(f, MemoryDrafts());
    await tester.runAsync(m.load);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(DeviceLocation.channel,
            (_) async => throw PlatformException(code: 'LOCATION_DENIED'));
    addTearDown(() => TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger
        .setMockMethodCallHandler(DeviceLocation.channel, null));
    await tester
        .pumpWidget(homeApp(m, f, home: const HomeLocationForm(), scale: 2));
    await tester.pumpAndSettle();
    await reveal(tester, find.text('Use current location'));
    await tester.tap(find.text('Use current location'));
    await tester.pumpAndSettle();
    expect(find.textContaining('manually'), findsWidgets);
    await reveal(tester, find.text('Use this location'));
    await tester.tap(find.text('Use this location'));
    await tester.pumpAndSettle();
    expect(f.calls.where((r) => r.method != 'GET'), isEmpty);
    expect(m.location, isNull);
    expect(tester.takeException(), isNull);
  });
  testWidgets('TC-203 200% search empty state suggests changing location',
      (tester) async {
    final f = HomeFixture()..emptySearch = true,
        m = homeModel(f, MemoryDrafts()),
        search = searchModel(f, MemoryDrafts());
    await tester.runAsync(m.load);
    await tester.pumpWidget(homeApp(m, f,
        home: const CustomerSearchPage(), search: search, scale: 2));
    await tester.pumpAndSettle();
    await reveal(tester, find.textContaining('No vendors match'));
    expect(find.textContaining('No vendors match'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
