import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';
import 'test_app.dart';

void main() {
  setUpAll(loadTestLocalizations);
  for (final width in [320.0, 1280.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('Customer navigation works at $width / $scale text',
          (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(width, 900);
        addTearDown(t.view.resetDevicePixelRatio);
        addTearDown(t.view.resetPhysicalSize);
        var selected = -1;
        const labels = ['Home', 'Orders', 'Payments', 'Services', 'Profile'];
        await t.pumpWidget(testApp(
            SbBottomNav(
              referenceCustomer: true,
              items: [
                for (final label in labels)
                  NavigationDestination(
                      icon: const Icon(Icons.home), label: label)
              ],
              selectedIndex: 0,
              onSelected: (i) => selected = i,
            ),
            scale: scale));
        await t.pumpAndSettle();
        for (var i = 0; i < labels.length; i++) {
          final target = find.ancestor(
              of: find.text(labels[i]), matching: find.byType(InkWell));
          expect(t.getSize(target).height, greaterThanOrEqualTo(48));
          await t.tap(find.text(labels[i]));
          expect(selected, i);
        }
        expect(t.takeException(), isNull);
      });
    }
  }
}
