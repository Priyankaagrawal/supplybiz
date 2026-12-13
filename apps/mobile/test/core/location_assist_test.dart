import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/core/storage/device_location.dart';
import 'package:supplybiz_mobile/core/widgets/location_assist.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(
      () => messenger.setMockMethodCallHandler(DeviceLocation.channel, null));
  Future<(TextEditingController, TextEditingController)> launch(
      WidgetTester tester,
      {String query = 'Synthetic address, Bengaluru 560001',
      double scale = 1}) async {
    final lat = TextEditingController(), lng = TextEditingController();
    addTearDown(lat.dispose);
    addTearDown(lng.dispose);
    await tester.pumpWidget(MaterialApp(
        theme: sbLightTheme(const Locale('en')),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...SbLocalizations.delegates
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Scaffold(
                body: SingleChildScrollView(
                    child: LocationAssist(
                        query: () => query, latitude: lat, longitude: lng))))));
    await tester.pumpAndSettle();
    return (lat, lng);
  }

  testWidgets(
      'TC-028/200 search selects a candidate before filling coordinates',
      (tester) async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(DeviceLocation.channel, (call) async {
      calls.add(call);
      return [
        {'label': 'Synthetic match', 'latitude': 12.9, 'longitude': 77.6}
      ];
    });
    final (lat, lng) = await launch(tester);
    expect(calls, isEmpty);
    await tester.tap(find.text('Find entered address'));
    await tester.pumpAndSettle();
    expect(calls.single.method, 'search');
    expect(lat.text, isEmpty);
    await tester.tap(find.text('Synthetic match'));
    await tester.pumpAndSettle();
    expect(lat.text, '12.9');
    expect(lng.text, '77.6');
    expect(find.text('Synthetic match'), findsNothing);
  });
  testWidgets(
      'TC-028 GPS denial preserves manual coordinates with a clear error',
      (tester) async {
    messenger.setMockMethodCallHandler(DeviceLocation.channel,
        (_) async => throw PlatformException(code: 'LOCATION_DENIED'));
    final (lat, lng) = await launch(tester, scale: 2);
    lat.text = '12';
    lng.text = '77';
    await tester.ensureVisible(find.text('Use current location'));
    await tester.tap(find.text('Use current location'));
    await tester.pumpAndSettle();
    expect(find.textContaining('permission was denied'), findsOneWidget);
    expect(lat.text, '12');
    expect(lng.text, '77');
    expect(tester.takeException(), isNull);
  });
  testWidgets('TC-200 empty search and unavailable map recover without writes',
      (tester) async {
    messenger.setMockMethodCallHandler(DeviceLocation.channel,
        (call) async => call.method == 'search' ? [] : false);
    final (lat, lng) = await launch(tester);
    await tester.tap(find.text('Find entered address'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No matching address found'), findsOneWidget);
    lat.text = '12';
    lng.text = '77';
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review location in Maps'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No map app'), findsOneWidget);
  });
  testWidgets('TC-200 leaving search cancels and ignores a late result',
      (tester) async {
    final gate = Completer<Object?>(), calls = <String>[];
    messenger.setMockMethodCallHandler(DeviceLocation.channel, (call) async {
      calls.add(call.method);
      return call.method == 'search' ? gate.future : null;
    });
    final (lat, _) = await launch(tester);
    await tester.tap(find.text('Find entered address'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    gate.complete([
      {'label': 'Late match', 'latitude': 12, 'longitude': 77}
    ]);
    await tester.pumpAndSettle();
    expect(calls, ['search', 'cancel']);
    expect(lat.text, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
