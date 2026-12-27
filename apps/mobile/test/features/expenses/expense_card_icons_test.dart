import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import '../onboarding/onboarding_test.dart' show MemoryDrafts;
import '../customers/reference_management_screens_test.dart'
    show managementShell;
import 'expenses_test.dart' as expenses;
import 'expense_fixture.dart';

void main() {
  setUpAll(() async {
    for (final family in ['Manrope', 'NotoSans']) {
      final loader = FontLoader('packages/ui_kit/$family');
      for (final weight in [
        'Regular',
        'Medium',
        'SemiBold',
        'Bold',
        if (family == 'Manrope') 'ExtraBold'
      ]) {
        loader.addFont(
            File('../../packages/ui_kit/assets/fonts/$family-$weight.ttf')
                .readAsBytes()
                .then(ByteData.sublistView));
      }
      await loader.load();
    }
    await (FontLoader('MaterialIcons')
          ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
        .load();
  });
  for (final spec in [
    (320.0, 1.0),
    (390.0, 1.0),
    (320.0, 2.0),
    (840.0, 2.0),
    (1280.0, 1.0)
  ]) {
    testWidgets(
        'T-220 entry icons stay right aligned at ${spec.$1} ${spec.$2}x with 48dp targets',
        (t) async {
      t.view.physicalSize = Size(spec.$1, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final f = ExpenseFixture()..rows.clear();
      f.rows.addAll([
        expenseJson(kind: 'EARNING', amount: '50000')..['category'] = 'Salary',
        expenseJson(id: 'sample-expense', amount: '100000')
          ..['category'] = 'Groceries',
      ]);
      final m = expenses.expenseModel(f, MemoryDrafts());
      await t.runAsync(m.load);
      final key = GlobalKey();
      final shadows = debugDisableShadows;
      debugDisableShadows = false;
      await t.pumpWidget(RepaintBoundary(
          key: key,
          child: managementShell(
              expenses.expenseApp(m, scale: spec.$2), 'customer-expenses')));
      await t.pumpAndSettle();
      final vertical = find
          .byWidgetPredicate((w) =>
              w is Scrollable &&
              axisDirectionToAxis(w.axisDirection) == Axis.vertical)
          .hitTestable();
      final header = find.byKey(const ValueKey('expense-header:$externalId'));
      await t.scrollUntilVisible(header, 300, scrollable: vertical.first);
      await t.pumpAndSettle();
      final edit =
          find.descendant(of: header, matching: find.byType(IconButton)).at(0);
      final remove =
          find.descendant(of: header, matching: find.byType(IconButton)).at(1);
      final e = t.getRect(edit), d = t.getRect(remove), h = t.getRect(header);
      expect(e.width, greaterThanOrEqualTo(48));
      expect(e.height, greaterThanOrEqualTo(48));
      expect(d.width, greaterThanOrEqualTo(48));
      expect(d.height, greaterThanOrEqualTo(48));
      expect((e.top - d.top).abs(), lessThan(1));
      expect(e.left, greaterThan(h.center.dx));
      expect(d.right, lessThanOrEqualTo(h.right + 1));
      expect(find.widgetWithText(TextButton, 'Edit entry'), findsNothing);
      expect(find.widgetWithText(TextButton, 'Delete entry'), findsNothing);
      expect(f.writes, isEmpty);
      expect(t.takeException(), isNull);
      await t.runAsync(() async {
        final image = await (key.currentContext!.findRenderObject()!
                as RenderRepaintBoundary)
            .toImage();
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File(
            '../../build/t220-expense-card-icons/entries-${spec.$1.toInt()}-${spec.$2.toInt()}x.png');
        await file.writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
      debugDisableShadows = shadows;
      await t.pumpWidget(const SizedBox());
    });
  }
  testWidgets(
      'T-220 delete icon retains confirmation/cancel/versioned delete; app rows remain read only',
      (t) async {
    final f = ExpenseFixture();
    final model = expenses.expenseModel(f, MemoryDrafts());
    await t.runAsync(model.load);
    await t.pumpWidget(expenses.expenseApp(model));
    await t.pumpAndSettle();
    final vertical = find
        .byWidgetPredicate((w) =>
            w is Scrollable &&
            axisDirectionToAxis(w.axisDirection) == Axis.vertical)
        .hitTestable();
    final delete = find.byTooltip('Delete entry');
    await t.scrollUntilVisible(delete, 300, scrollable: vertical.first);
    await t.tap(delete);
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(f.writes, isEmpty);
    await t.tap(find.widgetWithText(TextButton, 'Cancel'));
    await t.pumpAndSettle();
    expect(f.writes, isEmpty);
    await t.tap(delete);
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(TextButton, 'Confirm'));
    await t.pumpAndSettle();
    await t
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pumpAndSettle();
    expect(f.writes.single.method, 'DELETE');
    expect(f.writes.single.path, contains(externalId));
    expect(find.byTooltip('Edit entry'), findsNothing);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
}
