import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supplybiz_mobile/core/storage/device_location.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/features/onboarding/onboarding_controller.dart';
import 'package:supplybiz_mobile/features/auth/auth_pages.dart'
    show authEnabledProvider;
import 'package:supplybiz_mobile/features/onboarding/vendor_registration_page.dart';
import 'onboarding_test.dart' show makeController, MemoryDrafts;
import 'vendor_registration_test.dart'
    show RegistrationFixture, fill, preview, visible;

void main() {
  testWidgets(
      'T-222 PIN autofill completes while location controls report busy',
      (t) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            DeviceLocation.channel,
            (call) async => call.method == 'pincode'
                ? [
                    {
                      'label': 'Synthetic City, Synthetic State',
                      'latitude': 12.97,
                      'longitude': 77.59,
                      'city': 'Synthetic City',
                      'state': 'Synthetic State',
                      'pincode': '560001',
                      'countryCode': 'IN'
                    }
                  ]
                : null);
    addTearDown(() => TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger
        .setMockMethodCallHandler(DeviceLocation.channel, null));
    final f = RegistrationFixture(), m = makeController(f, MemoryDrafts());
    await t.runAsync(m.load);
    await t.pumpWidget(preview(m));
    await t.pumpAndSettle();
    await t.enterText(
        find.byKey(const ValueKey('registration:pincode')), '560001');
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(m.values['city'], 'Synthetic City');
    expect(m.values['state'], 'Synthetic State');
    expect(m.values['latitude'], '12.97');
    expect(m.values['longitude'], '77.59');
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
  test('T-222 failed encrypted draft persistence prevents registration write',
      () async {
    final f = RegistrationFixture(),
        store = MemoryDrafts(),
        m = makeController(f, store);
    await m.load();
    fill(m);
    store.fail = true;
    await m.register();
    expect(m.failure, isNotNull);
    expect(f.calls.where((r) => r.uri.path.endsWith('/register')), isEmpty);
    m.dispose();
  });
  testWidgets(
      'T-222 stale disabled category draft stays unselected without red screen',
      (t) async {
    final f = RegistrationFixture(), m = makeController(f, MemoryDrafts());
    await t.runAsync(m.load);
    fill(m);
    m.values['categoryId'] = '22222222-2222-4222-8222-222222222222';
    await t.pumpWidget(preview(m));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    final button = find.widgetWithText(FilledButton, 'Create vendor account');
    await visible(t, button);
    await t.tap(button);
    await t.pumpAndSettle();
    expect(f.calls.where((r) => r.uri.path.endsWith('/register')), isEmpty);
    await t.pumpWidget(const SizedBox());
  });
  for (final complete in [false, true]) {
    testWidgets(
        'T-222 dashboard completion card visibility when complete=$complete',
        (t) async {
      final f = RegistrationFixture()
            ..step = 4
            ..completed = complete,
          m = makeController(f, MemoryDrafts());
      await t.runAsync(m.load);
      await t.pumpWidget(ProviderScope(
          overrides: [
            onboardingProvider.overrideWith((ref) => m),
            authEnabledProvider.overrideWithValue(true)
          ],
          child: MaterialApp(
              theme: sbLightTheme(const Locale('en')),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...SbLocalizations.delegates
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(body: VendorProfileCompletionCard()))));
      await t.pumpAndSettle();
      expect(find.byWidgetPredicate((w) => w is OutlinedButton),
          complete ? findsNothing : findsOneWidget);
      expect(f.calls.where((r) => r.method != 'GET'), isEmpty);
      await t.pumpWidget(const SizedBox());
    });
  }
}
