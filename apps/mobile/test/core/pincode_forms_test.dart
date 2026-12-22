import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/core/network/network_client.dart';
import 'package:supplybiz_mobile/core/storage/device_location.dart';
import 'package:supplybiz_mobile/core/widgets/location_assist.dart';
import 'package:supplybiz_mobile/features/home/location_page.dart';
import 'package:supplybiz_mobile/features/onboarding/onboarding_controller.dart';
import 'package:supplybiz_mobile/features/onboarding/onboarding_pages.dart';
import 'package:ui_kit/ui_kit.dart';
import '../features/home/home_fixture.dart';
import '../features/home/home_test.dart' as customer;
import '../features/onboarding/onboarding_test.dart' as vendor;
import 'pincode_autofill_test.dart' show match;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const secureChannel = MethodChannel('in.supplybiz/onboarding');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  setUp(() {
    messenger.setMockMethodCallHandler(secureChannel, (_) async => null);
    messenger.setMockMethodCallHandler(DeviceLocation.channel,
        (call) async => call.method == 'pincode' ? [match()] : null);
  });
  tearDown(() {
    messenger.setMockMethodCallHandler(secureChannel, null);
    messenger.setMockMethodCallHandler(DeviceLocation.channel, null);
  });

  testWidgets(
      'TC-207 Customer Choose location autofills after scrolling without saving',
      (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 640);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    final api = HomeFixture();
    final model = customer.homeModel(api, vendor.MemoryDrafts());
    await t.pumpWidget(
        customer.homeApp(model, api, home: const HomeLocationForm(), scale: 2));
    await t.pumpAndSettle();
    final pin = find.byKey(const ValueKey('home-pincode'));
    await t.scrollUntilVisible(pin, 200,
        scrollable: find.byType(Scrollable).first);
    await t.enterText(pin, '560001');
    await t.pump(const Duration(milliseconds: 700));
    await t.pumpAndSettle();
    final assist = t.widget<LocationAssist>(find.byType(LocationAssist));
    expect(assist.city!.text, 'Synthetic city');
    expect(assist.latitude.text, '12.0');
    expect(assist.longitude.text, '77.0');
    expect(model.location, isNull);
    expect(api.calls.where((r) => r.method != 'GET'), isEmpty);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets(
      'TC-207 Vendor registration autofills its editable draft without submitting',
      (t) async {
    final api = vendor.OnboardingFixture()..step = 2;
    final network = NetworkClient(
        baseUrl: 'https://api.example.test',
        adapter: api,
        session: vendor.TestSession());
    final model = OnboardingController(
        network, vendor.MemoryDrafts(), 'synthetic:pincode');
    addTearDown(network.close);
    await t.runAsync(model.load);
    for (final key in ['city', 'state', 'latitude', 'longitude']) {
      model.values[key] = '';
    }
    await t.pumpWidget(ProviderScope(
        overrides: [onboardingProvider.overrideWith((ref) => model)],
        child: MaterialApp(
            theme: sbLightTheme(const Locale('en')),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...SbLocalizations.delegates
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const OnboardingPage())));
    await t.pumpAndSettle();
    final pin = find.byWidgetPredicate(
        (w) => w is TextFormField && w.controller?.text == '110001');
    await t.scrollUntilVisible(pin, 200,
        scrollable: find.byType(Scrollable).first);
    await t.enterText(pin, '560001');
    await t.pump(const Duration(milliseconds: 700));
    await t.pumpAndSettle();
    expect(model.values['city'], 'Synthetic city');
    expect(model.values['state'], 'Synthetic state');
    expect(model.values['latitude'], '12.0');
    expect(model.values['longitude'], '77.0');
    expect(api.calls.where((r) => r.method != 'GET'), isEmpty);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
}
