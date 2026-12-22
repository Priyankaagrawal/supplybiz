import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/core/storage/device_location.dart';
import 'package:supplybiz_mobile/core/widgets/pincode_autofill.dart';
import 'package:ui_kit/ui_kit.dart';

Map<String, Object> match(
        {String pin = '560001',
        String city = 'Synthetic city',
        double lat = 12,
        double lng = 77}) =>
    {
      'label': '$city area',
      'latitude': lat,
      'longitude': lng,
      'city': city,
      'state': 'Synthetic state',
      'pincode': pin,
      'countryCode': 'IN'
    };

class Fields {
  final pin = TextEditingController(),
      city = TextEditingController(),
      state = TextEditingController(),
      lat = TextEditingController(),
      lng = TextEditingController();
  int edits = 0;
  final activity = <bool>[];
  void dispose() {
    for (final field in [pin, city, state, lat, lng]) {
      field.dispose();
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(
      () => messenger.setMockMethodCallHandler(DeviceLocation.channel, null));
  Future<Fields> launch(WidgetTester t,
      {Fields? fields, double scale = 1}) async {
    final f = fields ?? Fields();
    addTearDown(f.dispose);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 800);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    await t.pumpWidget(MaterialApp(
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
        home: Scaffold(
            body: SingleChildScrollView(
                child: PincodeAutofill(
                    pincode: f.pin,
                    city: f.city,
                    state: f.state,
                    latitude: f.lat,
                    longitude: f.lng,
                    enabled: true,
                    onChanged: () => f.edits++,
                    onBusy: f.activity.add)))));
    await t.pumpAndSettle();
    return f;
  }

  Future<void> enter(WidgetTester t, Fields f, String value) async {
    f.pin.text = value;
    await t.pump(const Duration(milliseconds: 700));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
  }

  testWidgets(
      'TC-207 incomplete PIN ignored; complete entry debounced and fills four fields',
      (t) async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(DeviceLocation.channel, (call) async {
      calls.add(call);
      return [match(pin: '560002')];
    });
    final f = await launch(t);
    await enter(t, f, '056001');
    await enter(t, f, '56000');
    expect(calls, isEmpty);
    f.pin.text = '560001';
    await t.pump(const Duration(milliseconds: 300));
    f.pin.text = '560002';
    await t.pump(const Duration(milliseconds: 700));
    await t.pumpAndSettle();
    expect(calls.single.method, 'pincode');
    expect(calls.single.arguments, {'pincode': '560002'});
    expect([f.city.text, f.state.text, f.lat.text, f.lng.text],
        ['Synthetic city', 'Synthetic state', '12.0', '77.0']);
    expect(f.edits, 1);
    expect(f.activity, [true, false]);
    expect(
        find.textContaining('Pincode location is approximate'), findsOneWidget);
  });

  testWidgets(
      'TC-207 saved PIN does not lookup; existing precise values need explicit replacement',
      (t) async {
    var calls = 0;
    messenger.setMockMethodCallHandler(DeviceLocation.channel, (_) async {
      calls++;
      return [match()];
    });
    final saved = Fields()
      ..pin.text = '560001'
      ..city.text = 'Saved city'
      ..lat.text = '12.123'
      ..lng.text = '77.123';
    final f = await launch(t, fields: saved, scale: 2);
    expect(calls, 0);
    await t.tap(find.text('Fill from pincode'));
    await t.pumpAndSettle();
    expect([f.city.text, f.lat.text, f.lng.text],
        ['Saved city', '12.123', '77.123']);
    await t.tap(find.byKey(const ValueKey('pincode-choice-0')));
    await t.pumpAndSettle();
    expect([f.city.text, f.lat.text, f.lng.text],
        ['Synthetic city', '12.0', '77.0']);
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'TC-207 never overwrite manual edits during lookup or mix coordinate sources',
      (t) async {
    final gate = Completer<Object?>();
    messenger.setMockMethodCallHandler(
        DeviceLocation.channel, (_) => gate.future);
    final f = await launch(t);
    await enter(t, f, '560001');
    f.city.text = 'Manual city';
    f.lat.text = '13';
    gate.complete([match()]);
    await t.pumpAndSettle();
    expect(f.city.text, 'Manual city');
    expect(f.lat.text, '13');
    expect(f.lng.text, isEmpty);
  });

  testWidgets('TC-207 PIN change cancels and ignores old lookup result',
      (t) async {
    final gate = Completer<Object?>(), calls = <String>[];
    messenger.setMockMethodCallHandler(DeviceLocation.channel, (call) async {
      calls.add(call.method);
      if (call.method == 'cancel') return null;
      return (call.arguments as Map)['pincode'] == '560001'
          ? gate.future
          : [match(pin: '560002', city: 'New city')];
    });
    final f = await launch(t);
    await enter(t, f, '560001');
    await enter(t, f, '560002');
    gate.complete([match(city: 'Old city')]);
    await t.pumpAndSettle();
    expect(f.city.text, 'New city');
    expect(calls, ['pincode', 'cancel', 'pincode']);
  });

  testWidgets(
      'TC-207 multiple matching localities require explicit selection at 200%',
      (t) async {
    messenger.setMockMethodCallHandler(DeviceLocation.channel,
        (_) async => [match(), match(city: 'Second city', lat: 13)]);
    final f = await launch(t, scale: 2);
    await enter(t, f, '560001');
    expect(f.city.text, isEmpty);
    await t.ensureVisible(find.byKey(const ValueKey('pincode-choice-1')));
    await t.tap(find.byKey(const ValueKey('pincode-choice-1')));
    await t.pumpAndSettle();
    expect(f.city.text, 'Second city');
    expect(f.lat.text, '13.0');
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'TC-207 reject wrong pincode, country and missing locality; retry can recover',
      (t) async {
    var fail = true;
    messenger.setMockMethodCallHandler(
        DeviceLocation.channel,
        (_) async => fail
            ? [
                match(pin: '560002'),
                {...match(), 'countryCode': 'US'},
                {...match(), 'city': ''}
              ]
            : [match()]);
    final f = await launch(t);
    await enter(t, f, '560001');
    expect(f.city.text, isEmpty);
    expect(find.textContaining('Pincode lookup unavailable'), findsOneWidget);
    fail = false;
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(f.city.text, 'Synthetic city');
  });

  testWidgets('TC-207 timeout releases lookup and keeps manual entry',
      (t) async {
    final gate = Completer<Object?>(), calls = <String>[];
    messenger.setMockMethodCallHandler(DeviceLocation.channel, (call) async {
      calls.add(call.method);
      return call.method == 'cancel' ? null : gate.future;
    });
    final f = await launch(t);
    await enter(t, f, '560001');
    await t.pump(const Duration(seconds: 16));
    await t.pumpAndSettle();
    expect(f.activity, [true, false]);
    expect(calls, ['pincode', 'cancel']);
    f.city.text = 'Manual city';
    gate.complete([match()]);
    await t.pumpAndSettle();
    expect(f.city.text, 'Manual city');
  });

  testWidgets(
      'TC-207 dispose cancels lookup and ignores late native completion',
      (t) async {
    final gate = Completer<Object?>(), calls = <String>[];
    messenger.setMockMethodCallHandler(DeviceLocation.channel, (call) async {
      calls.add(call.method);
      return call.method == 'cancel' ? null : gate.future;
    });
    final f = await launch(t);
    await enter(t, f, '560001');
    await t.pumpWidget(const SizedBox());
    gate.complete([match()]);
    await t.pumpAndSettle();
    expect(f.city.text, isEmpty);
    expect(calls, ['pincode', 'cancel']);
    expect(t.takeException(), isNull);
  });
}
