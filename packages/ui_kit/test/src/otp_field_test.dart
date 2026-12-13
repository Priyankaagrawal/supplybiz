import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';
import 'test_app.dart';

void main() {
  setUpAll(loadTestLocalizations);
  testWidgets('TC-003 six OTP boxes advance, replace, paste and backspace',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final complete = <String>[];
    await tester.pumpWidget(testApp(SbOtpField(
        controller: controller,
        onChanged: (code) {
          if (code.length == 6) complete.add(code);
        })));
    final boxes = find.byType(TextField);
    expect(boxes, findsNWidgets(6));
    await tester.enterText(boxes.at(0), '1');
    await tester.pump();
    expect(tester.widget<TextField>(boxes.at(1)).focusNode!.hasFocus, isTrue);
    await tester.enterText(boxes.at(1), '2');
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(controller.text, '1');
    expect(tester.widget<TextField>(boxes.at(1)).focusNode!.hasFocus, isTrue);
    await tester.enterText(boxes.at(1), '654321');
    await tester.pump();
    expect(controller.text, '654321');
    expect(complete, ['654321']);
    await tester.enterText(boxes.at(2), '9');
    expect(controller.text, '659321');
    controller.clear();
    await tester.pump();
    expect(
        tester
            .widgetList<TextField>(boxes)
            .every((b) => b.controller!.text.replaceAll('\u200b', '').isEmpty),
        isTrue);
    controller.text = '123456';
    await tester.pump();
    expect(
        tester
            .widgetList<TextField>(boxes)
            .map((b) => b.controller!.text)
            .join(),
        '123456');
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('TC-003 software keyboard deletes backward from an empty OTP box',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
        testApp(SbOtpField(controller: controller, onChanged: (_) {})));
    await tester.enterText(find.byType(TextField).at(0), '1');
    await tester.pump();
    // Android IMEs delete the blank marker without sending a hardware key.
    tester.testTextInput.updateEditingValue(TextEditingValue.empty);
    await tester.pump();
    expect(controller.text, isEmpty);
    expect(
        tester
            .widget<TextField>(find.byType(TextField).at(0))
            .focusNode!
            .hasFocus,
        isTrue);
    await tester.pumpWidget(const SizedBox());
  });
  for (final width in [320.0, 360.0, 840.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('TC-613 OTP at $width / $scale preserves 48dp boxes',
          (tester) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester
            .pumpWidget(testApp(SbOtpField(onChanged: (_) {}), scale: scale));
        await tester.pumpAndSettle();
        for (final field
            in tester.widgetList<TextField>(find.byType(TextField))) {
          final size = tester.getSize(find.byWidget(field));
          expect(size.width, greaterThanOrEqualTo(48));
          expect(size.height, greaterThanOrEqualTo(48));
          final rect = tester.getRect(find.byWidget(field));
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(width));
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
