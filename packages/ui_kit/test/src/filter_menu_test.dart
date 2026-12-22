// T-201 / TC-610/613: compact filter choices retain labels, counts and touch areas.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';
import 'test_app.dart';

void main() {
  setUpAll(loadTestLocalizations);
  for (final width in [320.0, 390.0, 840.0, 1280.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('filter menus fit $width at $scale and keep all choices',
          (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(width, 1100);
        addTearDown(t.view.resetDevicePixelRatio);
        addTearDown(t.view.resetPhysicalSize);
        final semantics = t.ensureSemantics();
        try {
          var view = 'ENTRIES', source = 'ALL', changes = 0;
          await t.pumpWidget(testApp(
              StatefulBuilder(
                  builder: (context, update) =>
                      SbFilterBar(key: const ValueKey('filters'), filters: [
                        SbFilterMenu<String>(
                            key: const ValueKey('view'),
                            label: 'View',
                            value: view,
                            options: const [
                              SbFilterOption('ENTRIES', 'Entries'),
                              SbFilterOption('UPCOMING', 'Upcoming orders (3)')
                            ],
                            onChanged: (v) => update(() {
                                  view = v;
                                  changes++;
                                })),
                        SbFilterMenu<String>(
                            key: const ValueKey('source'),
                            label: 'Source',
                            value: source,
                            options: const [
                              SbFilterOption('ALL', 'All sources'),
                              SbFilterOption('ORDER', 'App orders'),
                              SbFilterOption('SUBSCRIPTION', 'Subscriptions'),
                              SbFilterOption('MANUAL', 'Outside entries')
                            ],
                            onChanged: (v) => update(() {
                                  source = v;
                                  changes++;
                                })),
                      ])),
              scale: scale));
          await t.pumpAndSettle();
          if (scale == 1) {
            expect(t.getSize(find.byKey(const ValueKey('filters'))).height, 48);
          }
          expect(find.bySemanticsLabel(RegExp('Source: All sources')),
              findsWidgets);
          for (final key in ['source', 'view']) {
            expect(t.getSize(find.byKey(ValueKey(key))).height,
                greaterThanOrEqualTo(48));
          }
          await t.tap(find.byKey(const ValueKey('source')));
          await t.pumpAndSettle();
          expect(find.byType(CheckedPopupMenuItem<String>), findsNWidgets(4));
          for (final item
              in find.byType(CheckedPopupMenuItem<String>).evaluate()) {
            expect(t.getSize(find.byWidget(item.widget)).height,
                greaterThanOrEqualTo(48));
          }
          await t.tap(find
              .widgetWithText(CheckedPopupMenuItem<String>, 'Outside entries')
              .last);
          await t.pumpAndSettle();
          expect(source, 'MANUAL');
          await t.tap(find.byKey(const ValueKey('view')));
          await t.pumpAndSettle();
          await t.tap(find
              .widgetWithText(
                  CheckedPopupMenuItem<String>, 'Upcoming orders (3)')
              .last);
          await t.pumpAndSettle();
          expect(view, 'UPCOMING');
          expect(changes, 2);
          expect(find.text('Upcoming orders (3)'), findsOneWidget);
          expect(find.text('Outside entries'), findsOneWidget);
          expect(t.takeException(), isNull);
        } finally {
          semantics.dispose();
        }
      });
    }
  }
  testWidgets(
      'disabled or reloading choices do not invoke a filter or invent a selection',
      (t) async {
    var called = false;
    await t.pumpWidget(testApp(SbFilterMenu<String>(
        label: 'Category',
        value: 'REMOVED',
        options: const [],
        onChanged: (_) => called = true)));
    await t.pumpAndSettle();
    expect(find.text('Category'), findsOneWidget);
    await t.tap(find.text('Category'));
    await t.pumpAndSettle();
    expect(called, isFalse);
    expect(find.byType(CheckedPopupMenuItem<String>), findsNothing);
    expect(t.takeException(), isNull);
  });
}
