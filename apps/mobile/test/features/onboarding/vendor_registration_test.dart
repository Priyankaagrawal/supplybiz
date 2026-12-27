import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/core/storage/onboarding_device.dart';
import 'package:supplybiz_mobile/features/auth/session_controller.dart';
import 'package:supplybiz_mobile/features/onboarding/onboarding_controller.dart';
import 'package:supplybiz_mobile/features/onboarding/vendor_registration_page.dart';
import '../auth/auth_fixture.dart';
import 'onboarding_test.dart'
    show OnboardingFixture, MemoryDrafts, makeController, categoryId;

class RegistrationFixture extends OnboardingFixture {
  int registrationFailures = 0;
  bool completed = false;
  String? last4;
  @override
  Map<String, dynamic> get profile => {
        ...super.profile,
        'registered': step >= 3,
        'profileComplete': completed,
        'ownerName': 'Synthetic Owner',
        'mobile': '+919000000000',
        'profileUpdatedAt': '2026-12-26T10:00:00Z',
        'bankAccountLast4': last4,
        'trialStartsAt': '2026-12-26T10:00:00Z',
        'trialEndsAt': '2027-01-25T10:00:00Z',
        'kycStatus': 'NOT_VERIFIED',
        'lifecycleStatuses': [
          'REGISTERED',
          'MOBILE_VERIFIED',
          'PROFILE_INCOMPLETE',
          'TRIAL_ACTIVE',
          'KYC_PENDING'
        ]
      };
  @override
  Future<ResponseBody> fetch(
      RequestOptions o, Stream<Uint8List>? stream, Future<void>? cancel) async {
    ResponseBody json(Object value, [int code = 200]) =>
        ResponseBody.fromString(jsonEncode(value), code, headers: {
          Headers.contentTypeHeader: ['application/json']
        });
    if (o.uri.path.endsWith('/register')) {
      calls.add(o);
      if (registrationFailures-- > 0) return json({'code': 'UNAVAILABLE'}, 503);
      step = 4;
      return json(profile);
    }
    if (o.uri.path.endsWith('/optional-profile')) {
      calls.add(o);
      final b = jsonDecode(o.data as String) as Map;
      if (b['bank'] != null) {
        last4 = (b['bank']['accountNumber'] as String).substring(8);
      }
      completed = b['shopPhotoMediaId'] != null && last4 != null;
      return json(profile);
    }
    if (o.uri.path.endsWith('/kyc')) {
      return json({'code': 'KYC_NOT_SUBMITTED'}, 404);
    }
    return super.fetch(o, stream, cancel);
  }
}

class PreviewSession extends SessionController {
  @override
  AuthState build() => AuthState(
      ready: true,
      user: MeResponse.fromJson({
        'id': categoryId,
        'mobile': '+919000000000',
        'name': 'Synthetic Owner',
        'language': 'EN',
        'roles': ['VENDOR'],
        'activeRole': 'VENDOR'
      }));
}

void fill(OnboardingController m) => m.values.addAll({
      'ownerName': 'Synthetic Owner',
      'businessName': 'Synthetic Business',
      'categoryId': categoryId,
      'pincode': '560001',
      'addressLine': 'Synthetic road',
      'city': 'Synthetic City',
      'state': 'Synthetic State',
      'latitude': '12.97',
      'longitude': '77.59'
    });
Widget preview(OnboardingController m,
    {bool optional = false, double scale = 1, GlobalKey? boundary}) {
  final router = GoRouter(initialLocation: '/registration', routes: [
    GoRoute(
        path: '/registration',
        builder: (_, __) => VendorRegistrationPage(optionalProfile: optional)),
    GoRoute(
        path: '/vendor/registration-profile',
        builder: (_, __) =>
            const VendorRegistrationPage(optionalProfile: true)),
    GoRoute(
        path: '/vendor/home',
        builder: (_, __) => const Scaffold(body: Text('Synthetic dashboard')))
  ]);
  return ProviderScope(
      overrides: [
        onboardingProvider.overrideWith((ref) => m),
        sessionProvider.overrideWith(PreviewSession.new),
        authStorageProvider.overrideWithValue(MemoryAuthStorage()),
        authConfigProvider.overrideWithValue(testAuthConfig)
      ],
      child: RepaintBoundary(
          key: boundary,
          child: MaterialApp.router(
              debugShowCheckedModeBanner: false,
              routerConfig: router,
              theme: sbLightTheme(const Locale('en')),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...SbLocalizations.delegates
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!))));
}

Future<void> visible(WidgetTester t, Finder target) async {
  final scroll = find.byType(Scrollable).hitTestable();
  for (var i = 0; i < 25 && target.hitTestable().evaluate().isEmpty; i++) {
    await t.drag(scroll.first, const Offset(0, -300));
    await t.pumpAndSettle();
  }
  expect(target.hitTestable(), findsOneWidget);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(onboardingChannel, (call) async => null));
  tearDown(() => TestDefaultBinaryMessengerBinding
      .instance.defaultBinaryMessenger
      .setMockMethodCallHandler(onboardingChannel, null));
  setUpAll(() async {
    for (final family in ['Manrope', 'NotoSans']) {
      final loader = FontLoader('packages/ui_kit/$family');
      for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
        loader.addFont(File('../../packages/ui_kit/assets/fonts/$family-$w.ttf')
            .readAsBytes()
            .then(ByteData.sublistView));
      }
      await loader.load();
    }
    await (FontLoader('MaterialIcons')
          ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
        .load();
  });
  test(
      'T-222 retry keeps registration key and confirmed server trial; finishing review opens access without KYC',
      () async {
    final f = RegistrationFixture()..registrationFailures = 1,
        m = makeController(f, MemoryDrafts());
    await m.load();
    fill(m);
    await m.register();
    expect(m.failure, isNotNull);
    await m.register();
    expect(m.failure, isNull);
    final calls =
        f.calls.where((r) => r.uri.path.endsWith('/register')).toList();
    expect(calls, hasLength(2));
    expect(calls[0].headers['Idempotency-Key'],
        calls[1].headers['Idempotency-Key']);
    expect(calls[0].data, calls[1].data);
    final body = jsonDecode(calls.last.data as String) as Map;
    expect(
        body.keys,
        unorderedEquals([
          'categoryId',
          'ownerName',
          'businessName',
          'pincode',
          'addressLine',
          'city',
          'state',
          'latitude',
          'longitude'
        ]));
    expect(m.registered, isTrue);
    expect(m.complete, isFalse);
    expect(m.profile!.kycStatus, 'NOT_VERIFIED');
    m.finishRegistrationReview();
    expect(m.complete, isTrue);
    m.dispose();
  });
  test(
      'T-222 optional profile saves independently and removes sensitive successful draft payload',
      () async {
    final f = RegistrationFixture()..step = 4,
        store = MemoryDrafts(),
        m = makeController(f, store);
    await m.load();
    fill(m);
    m.values.addAll({
      'shopPhotoMediaId': categoryId,
      'holderName': 'Synthetic Holder',
      'bankName': 'Synthetic Bank',
      'accountNumber': '123456789012',
      'accountNumberConfirmation': '123456789012',
      'ifsc': 'TEST0001234'
    });
    await m.saveOptionalProfile(saveBank: true);
    expect(m.failure, isNull);
    expect(m.profile!.profileComplete, isTrue);
    expect(m.profile!.kycStatus, 'NOT_VERIFIED');
    await m.flush();
    expect(m.values.containsKey('accountNumber'), isFalse);
    expect(store.rows['owner']!.containsKey('optionalProfilePayload'), isFalse);
    expect(
        f.calls.where((r) => r.uri.path.endsWith('/kyc') && r.method == 'POST'),
        isEmpty);
    m.dispose();
  });
  for (final screen in ['registration', 'success', 'profile']) {
    for (final spec in [(390.0, 1.0), (320.0, 2.0)]) {
      testWidgets('T-222 $screen ${spec.$1} ${spec.$2}x readable actual render',
          (t) async {
        t.view.physicalSize = Size(spec.$1, 1100);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        final f = RegistrationFixture()
              ..step = screen == 'registration' ? 1 : 4,
            m = makeController(f, MemoryDrafts());
        await t.runAsync(m.load);
        fill(m);
        m.registrationReview = screen == 'success';
        final key = GlobalKey();
        await t.pumpWidget(preview(m,
            optional: screen == 'profile', scale: spec.$2, boundary: key));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        final writes = f.calls.where((r) => r.method != 'GET').length;
        expect(writes, 0);
        final dir = Directory('../../build/t222-vendor-registration');
        await t.runAsync(() => dir.create(recursive: true));
        await t.runAsync(() async {
          final img = await (key.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage();
          final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
          await File(
                  '${dir.path}/$screen-${spec.$1.toInt()}-${spec.$2.toInt()}x.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          img.dispose();
        });
        final scroll = find.byType(Scrollable).hitTestable();
        for (var i = 0; i < 7; i++) {
          await t.drag(scroll.first, const Offset(0, -300));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        }
        await t.pumpWidget(const SizedBox());
      });
    }
  }
  testWidgets(
      'T-222 optional Skip reaches dashboard without saving or submitting KYC',
      (t) async {
    final f = RegistrationFixture()..step = 4,
        m = makeController(f, MemoryDrafts());
    await t.runAsync(m.load);
    await t.pumpWidget(preview(m, optional: true));
    await t.pumpAndSettle();
    await t.tap(find.text('Skip for now'));
    await t.pumpAndSettle();
    expect(find.text('Synthetic dashboard'), findsOneWidget);
    expect(f.calls.where((r) => r.method != 'GET'), isEmpty);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets(
      'T-222 registration submits once then shows real ID/trial success',
      (t) async {
    final f = RegistrationFixture(), m = makeController(f, MemoryDrafts());
    await t.runAsync(m.load);
    fill(m);
    await t.pumpWidget(preview(m));
    await t.pumpAndSettle();
    final button = find.widgetWithText(FilledButton, 'Create vendor account');
    await visible(t, button);
    await t.tap(button);
    await t.pumpAndSettle();
    await t
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pumpAndSettle();
    expect(find.text('Your business is registered!'), findsOneWidget);
    expect(find.text(categoryId), findsOneWidget);
    expect(m.registrationReview, isTrue);
    expect(
        f.calls.where((r) => r.uri.path.endsWith('/register')), hasLength(1));
    await t.pumpWidget(const SizedBox());
  });
}
