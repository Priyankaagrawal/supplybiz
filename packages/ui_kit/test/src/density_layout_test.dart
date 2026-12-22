// T-200 / TC-610/613: compact records retain full content, actions and scalable layouts.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';
import 'test_app.dart';

void main() {
  setUpAll(loadTestLocalizations);
  for (final width in [320.0, 390.0, 840.0, 1280.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('compact records and summaries at $width / $scale',
          (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(width, 1200);
        addTearDown(t.view.resetDevicePixelRatio);
        addTearDown(t.view.resetPhysicalSize);
        var opened = false;
        await t.pumpWidget(testApp(
            Column(children: [
              SbMetricGrid(children: const [
                SbMetricTile(label: 'Monthly earnings', value: '1,23,456.78'),
                SbMetricTile(label: 'Monthly expenses', value: '2,34,567.89'),
                SbMetricTile(label: 'Monthly balance', value: '-1,11,111.11'),
              ]),
              SbOrderCard(
                  number: 'ORD00000002',
                  status: 'OUT_FOR_DELIVERY',
                  statusLabel: 'Out for delivery',
                  date: '2026-12-15 07:00-09:00',
                  amount: '12,34,56,789.99',
                  openLabel: 'View order',
                  onOpen: () => opened = true),
            ]),
            scale: scale));
        await t.pumpAndSettle();
        for (final label in [
          'Monthly earnings',
          'Monthly expenses',
          'Monthly balance',
          '1,23,456.78',
          '2,34,567.89',
          '-1,11,111.11',
          'ORD00000002',
          'Out for delivery',
          '2026-12-15 07:00-09:00',
          '12,34,56,789.99'
        ]) {
          expect(find.text(label), findsOneWidget);
        }
        final action = find.widgetWithText(TextButton, 'View order');
        await t.ensureVisible(action);
        expect(t.getSize(action).height, greaterThanOrEqualTo(48));
        await t.tap(action);
        expect(opened, isTrue);
        expect(t.takeException(), isNull);
        if (width == 840 && scale == 2) {
          expect(t.getTopLeft(find.text('Monthly earnings')).dy,
              t.getTopLeft(find.text('Monthly expenses')).dy);
        }
      });
    }
  }
  testWidgets('five complete order cards fit a 390dp phone without scrolling',
      (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    await t.pumpWidget(MaterialApp(
        theme: sbLightTheme(const Locale('en')),
        supportedLocales: SbLocalizations.supportedLocales,
        localizationsDelegates: SbLocalizations.delegates,
        home: SbScaffold(
            appBar: const SbAppBar(title: Text('Orders')),
            bottomNavigationBar: const SizedBox(height: 72),
            body: SbListView(
                padding: const EdgeInsets.all(SbSpacing.screen),
                children: [
                  for (var i = 0; i < 6; i++)
                    SbOrderCard(
                        key: ValueKey(i),
                        number: 'ORD0000000$i',
                        status: 'NEW',
                        statusLabel: 'New',
                        date: '2026-12-15 07:00-09:00',
                        amount: '40.00',
                        openLabel: 'View order',
                        onOpen: () {}),
                ]))));
    await t.pumpAndSettle();
    expect(t.getBottomLeft(find.byKey(const ValueKey(4))).dy,
        lessThanOrEqualTo(772));
    expect(t.takeException(), isNull);
  });
}
