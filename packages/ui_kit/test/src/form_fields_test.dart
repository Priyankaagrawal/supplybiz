import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';
import 'test_app.dart';

void main() {
  setUpAll(loadTestLocalizations);
  for (final width in [320.0, 390.0, 840.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('external labels fit at $width dp / $scale text', (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(width, 1000);
        addTearDown(t.view.resetDevicePixelRatio);
        addTearDown(t.view.resetPhysicalSize);
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        final key = GlobalKey<FormState>();
        String? chosen;
        await t.pumpWidget(testApp(
            Form(
                key: key,
                child: Column(children: [
                  SbFieldLabel(
                      label: 'Amount',
                      controller: controller,
                      maxLength: 20,
                      child: TextFormField(
                          controller: controller,
                          maxLength: 20,
                          validator: (v) =>
                              v!.isEmpty ? 'Enter an amount' : null,
                          decoration: const InputDecoration(counterText: ''))),
                  SbFieldLabel(
                      label: 'Payment preference',
                      child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: 'cash',
                          decoration: const InputDecoration(),
                          items: const [
                            DropdownMenuItem(
                                value: 'cash', child: Text('Cash on delivery')),
                            DropdownMenuItem(
                                value: 'bank', child: Text('Bank transfer'))
                          ],
                          onChanged: (v) => chosen = v)),
                ])),
            scale: scale));
        expect(t.takeException(), isNull);
        final field = find.byType(TextFormField);
        final decorator =
            find.descendant(of: field, matching: find.byType(InputDecorator));
        expect(t.getRect(find.text('Amount')).bottom,
            lessThan(t.getRect(decorator).top));
        expect(t.getSize(decorator).height, greaterThanOrEqualTo(48));
        expect(key.currentState!.validate(), isFalse);
        await t.pump();
        expect(find.text('Enter an amount'), findsOneWidget);
        await t.enterText(field, '123');
        await t.pump();
        expect(find.text('3/20'), findsOneWidget);
        expect(key.currentState!.validate(), isTrue);
        final dropdown = find.byType(DropdownButtonFormField<String>);
        await t.ensureVisible(dropdown);
        await t.tap(dropdown);
        await t.pumpAndSettle();
        await t.tap(find.text('Bank transfer').last);
        await t.pumpAndSettle();
        expect(chosen, 'bank');
        expect(controller.text, '123');
        expect(t.takeException(), isNull);
      });
    }
  }
  testWidgets('external label remains the accessible editable-field name',
      (t) async {
    final semantics = t.ensureSemantics();
    try {
      await t.pumpWidget(testApp(SbFieldLabel(
          label: 'Amount',
          child: TextFormField(decoration: const InputDecoration()))));
      expect(find.bySemanticsLabel('Amount'), findsOneWidget);
      await t.enterText(find.byType(TextFormField), '25');
      await t.pump();
      expect(find.bySemanticsLabel('Amount'), findsOneWidget);
    } finally {
      semantics.dispose();
    }
  });
}
