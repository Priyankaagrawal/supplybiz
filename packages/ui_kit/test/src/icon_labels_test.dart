import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';
import 'test_app.dart';

void main() {
  setUpAll(loadTestLocalizations);
  int lines(WidgetTester tester, String label) {
    final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
    return paragraph
        .getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: label.length))
        .map((box) => box.top)
        .toSet()
        .length;
  }

  for (final width in [320.0, 360.0, 840.0]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('icon labels remain whole at $width dp / $scale text',
          (t) async {
        t.view.physicalSize = Size(width, 1200);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        final tapped = <String>[];
        const labels = [
          'Add product',
          'Orders',
          'Customers',
          'Payments',
          'Quick Sale',
          'Reports'
        ];
        await t.pumpWidget(testApp(
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SbQuickActionGrid(maxColumns: 6, actions: [
                for (final label in labels)
                  SbQuickAction(
                      label: label,
                      icon: Icons.storefront_outlined,
                      onPressed: () => tapped.add(label)),
              ]),
              SbBottomNav(
                  raisedIndex: 2,
                  selectedIndex: 0,
                  onSelected: (i) => tapped.add('tab:$i'),
                  items: const [
                    NavigationDestination(
                        icon: Icon(Icons.home), label: 'Home'),
                    NavigationDestination(
                        icon: Icon(Icons.receipt), label: 'History'),
                    NavigationDestination(
                        icon: Icon(Icons.inventory),
                        label: 'Catalog',
                        tooltip: 'Products'),
                    NavigationDestination(
                        icon: Icon(Icons.people),
                        label: 'Clients',
                        tooltip: 'Customers'),
                    NavigationDestination(
                        icon: Icon(Icons.more_horiz), label: 'More'),
                  ])
            ]),
            scale: scale));
        await t.pumpAndSettle();
        for (final label in [
          ...labels,
          'Home',
          'History',
          'Catalog',
          'Clients',
          'More'
        ]) {
          expect(lines(t, label), 1,
              reason: '$label must not split at $width / $scale');
        }
        if (width == 360 && scale == 1) {
          final baseline = t.getTopLeft(find.text('Home')).dy;
          for (final label in ['History', 'Catalog', 'Clients', 'More']) {
            expect(t.getTopLeft(find.text(label)).dy, closeTo(baseline, .1));
          }
        }
        await t.ensureVisible(find.text('Payments'));
        await t.tap(find.text('Payments'));
        await t.ensureVisible(find.text('Clients'));
        await t.tap(find.text('Clients'));
        expect(tapped, ['Payments', 'tab:3']);
        expect(find.byTooltip('Customers'), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }
  }
  for (final scale in [1.0, 2.0]) {
    testWidgets(
        'Customer navigation labels remain whole at 320dp / $scale text',
        (t) async {
      t.view.physicalSize = const Size(320, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      var selected = 0;
      const labels = ['Home', 'Orders', 'Khata', 'Services', 'Profile'];
      await t.pumpWidget(testApp(
          SbBottomNav(
              selectedIndex: 0,
              onSelected: (index) => selected = index,
              items: [
                for (final label in labels)
                  NavigationDestination(
                      icon: const Icon(Icons.home_outlined), label: label),
              ]),
          scale: scale));
      await t.pumpAndSettle();
      for (final label in labels) {
        expect(lines(t, label), 1);
      }
      await t.tap(find.text('Services'));
      expect(selected, 3);
      expect(t.takeException(), isNull);
    });
  }
}
