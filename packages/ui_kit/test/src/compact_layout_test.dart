import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';
import 'test_app.dart';

void main() {
  setUpAll(loadTestLocalizations);
  testWidgets(
      'compact order card retains information, inline action and 48dp tap target',
      (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    var opened = 0;
    await t.pumpWidget(testApp(SbOrderCard(
        number: 'ORD00000002',
        status: 'NEW',
        statusLabel: 'New',
        date: '2026-12-13 · 17:00–19:00',
        amount: '₹40',
        openLabel: 'View order',
        onOpen: () => opened++)));
    await t.pumpAndSettle();
    for (final label in [
      'ORD00000002',
      'New',
      '2026-12-13 · 17:00–19:00',
      '₹40'
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(t.getSize(find.byType(SbOrderCard)).height, lessThan(190));
    expect(t.getSize(find.widgetWithText(TextButton, 'View order')).height,
        greaterThanOrEqualTo(48));
    expect(
        (t.getCenter(find.text('₹40')).dy -
                t.getCenter(find.text('View order')).dy)
            .abs(),
        lessThan(4));
    await t.tap(find.text('View order'));
    expect(opened, 1);
    expect(t.takeException(), isNull);
  });
  for (final width in [320.0, 840.0]) {
    testWidgets(
        'compact records and actions wrap safely at $width dp and 200% text',
        (t) async {
      t.view.physicalSize = Size(width, 1200);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      var tapped = 0;
      await t.pumpWidget(testApp(
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SbOrderCard(
                number: 'ORD00000002',
                status: 'OUT_FOR_DELIVERY',
                statusLabel: 'Out for delivery',
                date: '2026-12-13 · 17:00–19:00',
                amount: '₹12,34,56,789.99',
                openLabel: 'View order',
                onOpen: () => tapped++),
            SbActionGroup(children: [
              SbButton(label: 'Accept', onPressed: () => tapped++),
              const SbButton(
                  label: 'Reject',
                  onPressed: null,
                  variant: SbButtonVariant.secondary)
            ])
          ]),
          scale: 2));
      await t.pumpAndSettle();
      expect(find.text('₹12,34,56,789.99'), findsOneWidget);
      final accept = find.widgetWithText(FilledButton, 'Accept');
      final reject = find.widgetWithText(OutlinedButton, 'Reject');
      expect(t.getTopLeft(reject).dy, greaterThan(t.getTopLeft(accept).dy));
      expect(t.widget<OutlinedButton>(reject).onPressed, isNull);
      await t.tap(accept);
      expect(tapped, 1);
      expect(t.takeException(), isNull);
    });
  }
}
