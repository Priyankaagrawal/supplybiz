import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supplybiz_mobile/features/onboarding/vendor_registration_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:supplybiz_mobile/app.dart';
import 'package:supplybiz_mobile/core/config/app_environment.dart';
import 'package:supplybiz_mobile/features/auth/session_controller.dart';
import 'auth_fixture.dart';
import '../../../../../packages/ui_kit/test/src/test_app.dart'
    show loadTestLocalizations;

void main() {
  setUpAll(() async {
    await loadTestLocalizations();
    for (final delegate in SbLocalizations.delegates) {
      await delegate.load(const Locale('en'));
    }
  });
  Future<void> launch(
      WidgetTester tester, AuthFixture api, MemoryAuthStorage storage,
      {AuthConfig config = testAuthConfig}) async {
    await tester.pumpWidget(ProviderScope(
        overrides: [
          authConfigProvider.overrideWithValue(config),
          authStorageProvider.overrideWithValue(storage),
          authAdapterProvider.overrideWithValue(api)
        ],
        child: const SupplyBizApp(
            environment: AppEnvironment.dev, enableAuth: true)));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Future<void> settings(WidgetTester tester) async {
    if (find.byTooltip('Settings').evaluate().isNotEmpty) {
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
    } else {
      await tester.tap(find.byTooltip('Menu'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Settings'), 180,
          scrollable: find
              .descendant(
                  of: find.byType(Drawer), matching: find.byType(Scrollable))
              .first);
      await tap(tester, 'Settings');
    }
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets(
        'login keeps consent and actions separate at ${scale * 100}% with keyboard',
        (tester) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final api = AuthFixture();
      await launch(tester, api, MemoryAuthStorage());
      final phone = find.byType(TextField).first;
      final consent = find.byKey(const ValueKey('login-consent'));
      final send = find.widgetWithText(SbButton, 'Send OTP');
      if (scale == 1) {
        expect(
            tester
                .getSize(find.byKey(const ValueKey('login-introduction')))
                .height,
            lessThan(130));
        expect(tester.getTopLeft(phone).dy, lessThan(300));
      }
      expect(tester.getBottomLeft(consent).dy,
          lessThan(tester.getTopLeft(send).dy));
      final material = tester.widget<Material>(consent);
      expect(material.type, MaterialType.transparency);
      await tester.enterText(phone, '9000000000');
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();
      await tester.ensureVisible(phone);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.byType(Checkbox));
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      expect(
          tester
              .widget<FilledButton>(
                  find.widgetWithText(FilledButton, 'Send OTP'))
              .onPressed,
          isNotNull);
      expect(tester.getBottomLeft(consent).dy,
          lessThan(tester.getTopLeft(send).dy));
      expect(api.calls.where((r) => r.uri.path.endsWith('/otp/send')), isEmpty);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets(
      'T-187 anonymous Terms and Privacy links show pending publication without accepting consent',
      (tester) async {
    final api = AuthFixture()..legalStatus = 404;
    await launch(tester, api, MemoryAuthStorage());
    await tap(tester, 'Terms, privacy and consent');
    for (final pair in [('Terms', 'TERMS'), ('Privacy Policy', 'PRIVACY')]) {
      await tap(tester, pair.$1);
      expect(find.textContaining('approved content will be provided later'),
          findsOneWidget);
      expect(api.calls.last.uri.path, endsWith('/content/legal/${pair.$2}'));
      expect(find.byType(Checkbox), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Send OTP'))
            .onPressed,
        isNull);
    expect(api.calls.where((c) => c.uri.path.endsWith('/otp/send')), isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-013 startup only offers recovery after loading fails',
      (tester) async {
    final storage = DelayedAuthStorage();
    await tester.pumpWidget(ProviderScope(
        overrides: [
          authConfigProvider.overrideWithValue(testAuthConfig),
          authStorageProvider.overrideWithValue(storage),
          authAdapterProvider.overrideWithValue(AuthFixture())
        ],
        child: const SupplyBizApp(
            environment: AppEnvironment.dev, enableAuth: true)));
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    expect(find.text('Logout'), findsNothing);

    storage.gate.completeError(Exception('Synthetic initialization failure'));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    storage.gate = Completer<void>();
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    expect(find.text('Logout'), findsNothing);
    storage.gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
      'TC-001/013 login needs valid mobile and consent; change number retains input',
      (tester) async {
    final api = AuthFixture();
    await launch(tester, api, MemoryAuthStorage());
    await tester.enterText(find.byType(TextField).first, '5000000000');
    await tester.pump();
    expect(find.textContaining('Enter a valid 10-digit'), findsOneWidget);
    expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Send OTP'))
            .onPressed,
        isNull);
    await tester.enterText(find.byType(TextField).first, '90000 00000');
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tap(tester, 'Continue with WhatsApp');
    expect(find.text('Verify mobile number'), findsOneWidget);
    // Rendering can consume part of the real-time cooldown. It must remain
    // within the existing 30-second window and must still prevent resending.
    final resend =
        find.textContaining(RegExp(r'^Resend in (?:[1-9]|[12]\d|30)s$'));
    expect(resend, findsOneWidget);
    expect(
        tester
            .widget<TextButton>(
                find.ancestor(of: resend, matching: find.byType(TextButton)))
            .onPressed,
        isNull);
    await tap(tester, 'Change number');
    expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        '9000000000');
    expect(api.calls.where((call) => call.uri.path.endsWith('/otp/send')),
        hasLength(1));
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
      'TC-003/008/010 sign in, select role and logout-all through real generated client',
      (tester) async {
    final api = AuthFixture(), storage = MemoryAuthStorage();
    await launch(tester, api, storage);
    await tester.enterText(find.byType(TextField).first, '9000000000');
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tap(tester, 'Continue with WhatsApp');
    await tester.enterText(find.byType(TextField).first, '123456');
    await tester.pumpAndSettle();
    expect(find.text('Choose your role'), findsOneWidget);
    await tap(tester, 'I want to buy');
    expect(find.byType(SbBottomNav), findsOneWidget);
    await settings(tester);
    await tap(tester, 'I sell / supply');
    expect(find.byType(VendorRegistrationPage), findsOneWidget);
    await settings(tester);
    await tap(tester, 'I want to buy');
    await settings(tester);
    await tap(tester, 'Logout from all devices');
    expect(find.text('Sign in'), findsOneWidget);
    expect(storage.wipes, 1);
    expect(storage.token, isNull);
    expect(api.calls.where((call) => call.uri.path.endsWith('/auth/logout')),
        hasLength(1));
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
      'TC-013 missing legal docs fails closed; login is accessible at 200% scale',
      (tester) async {
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
        tester.binding.platformDispatcher.clearTextScaleFactorTestValue);
    final semantics = tester.ensureSemantics();
    await launch(tester, AuthFixture()..legalStatus = 503, MemoryAuthStorage(),
        config: const AuthConfig(baseUrl: 'https://api.example.test/api/v1'));
    expect(find.textContaining('Terms and Privacy Policy are unavailable'),
        findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '9000000000');
    await tester.pump();
    expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Send OTP'))
            .onPressed,
        isNull);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    semantics.dispose();
  });
}

class DelayedAuthStorage extends MemoryAuthStorage {
  Completer<void> gate = Completer<void>();
  @override
  Future<void> initialize() => gate.future;
}
