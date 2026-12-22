import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';
import 'test_app.dart';

void main() {
  setUpAll(loadTestLocalizations);
  testWidgets('T-203 compact footer leaves the page body visible', (t) async {
    var saved = false;
    await t.pumpWidget(MaterialApp(
        theme: sbLightTheme(const Locale('en')),
        localizationsDelegates: SbLocalizations.delegates,
        supportedLocales: SbLocalizations.supportedLocales,
        home: SbScaffold(
          body: const Center(child: Text('Visible page content')),
          bottomNavigationBar: Padding(
              padding: const EdgeInsets.all(12),
              child: SbButton(
                  label: 'Save changes',
                  onPressed: () {
                    saved = true;
                  })),
        )));
    await t.pumpAndSettle();
    final body = find.text('Visible page content');
    expect(t.getCenter(body).dy, lessThan(500));
    final save = find.widgetWithText(FilledButton, 'Save changes');
    expect(t.getSize(save).height, greaterThanOrEqualTo(48));
    expect(
        t
            .getSize(
                find.ancestor(of: save, matching: find.byType(Padding)).last)
            .height,
        lessThan(120));
    await t.tap(save);
    expect(saved, isTrue);
    expect(t.takeException(), isNull);
  });
  testWidgets('T-203 default actions use content width inside stretched lists',
      (t) async {
    var called = 0;
    await t.pumpWidget(testApp(SizedBox(
        width: 390,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SbButton(
              label: 'Save',
              onPressed: () {
                called++;
              }),
          SbButton(
              label: 'View history',
              variant: SbButtonVariant.tertiary,
              onPressed: () {
                called++;
              }),
          const SbButton(
              label: 'Unavailable',
              variant: SbButtonVariant.tertiary,
              onPressed: null),
        ]))));
    await t.pumpAndSettle();
    final primary = find.widgetWithText(FilledButton, 'Save');
    final link = find.widgetWithText(TextButton, 'View history');
    expect(t.getSize(primary).width, lessThan(200));
    for (final target in [primary, link]) {
      expect(t.getSize(target).height, greaterThanOrEqualTo(48));
      expect(t.getSize(target).width, greaterThanOrEqualTo(48));
      await t.tap(target);
    }
    expect(called, 2);
    expect(t.widget<Text>(find.text('View history')).style!.decoration,
        TextDecoration.underline);
    expect(
        t
            .widget<TextButton>(find.widgetWithText(TextButton, 'Unavailable'))
            .onPressed,
        isNull);
  });
  for (final width in [320.0, 840.0, 1280.0]) {
    testWidgets('T-203 primary and secondary links reflow at 200% / $width',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = Size(width, 1000);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      var opened = false;
      await t.pumpWidget(testApp(
          SingleChildScrollView(
              child: SbActionGroup(children: [
            SbButton(label: 'Approve subscription', onPressed: () {}),
            SbButton(
                label: 'View subscription history',
                variant: SbButtonVariant.tertiary,
                onPressed: () {
                  opened = true;
                }),
            const SbButton(
                label: 'Pause subscription',
                variant: SbButtonVariant.secondary,
                onPressed: null),
          ])),
          scale: 2));
      await t.pumpAndSettle();
      final link = find.widgetWithText(TextButton, 'View subscription history');
      await t.ensureVisible(link);
      await t.tap(link);
      expect(opened, isTrue);
      expect(t.takeException(), isNull);
    });
  }
}
