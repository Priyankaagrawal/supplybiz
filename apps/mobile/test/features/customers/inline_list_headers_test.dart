import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supplybiz_mobile/core/widgets/vendor_reference.dart';
import 'package:supplybiz_mobile/features/home/home_dashboard_widgets.dart'
    show ReferenceArt;
import '../onboarding/onboarding_test.dart' show MemoryDrafts;
import '../products/products_test.dart' as products;
import '../products/catalog_fixture.dart';
import 'customers_test.dart' as customers;
import 'customer_fixture.dart';

void main() {
  setUpAll(() async {
    await ReferenceArt.precache();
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
  testWidgets(
      'T-216 large-text summary scrolling does not page the customer list',
      (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 1000);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    final f = CustomerFixture()..entries.clear();
    for (var i = 0; i < 25; i++) {
      f.entries.add(customerJson(id: 'synthetic-$i', name: 'Synthetic $i'));
    }
    final m = customers.customerModel(f, MemoryDrafts());
    await t.runAsync(m.load);
    await t.pumpWidget(customers.customerApp(m, scale: 2));
    await t.pumpAndSettle();
    final requests = f.calls.length;
    expect(m.visible, hasLength(20));
    final strip = find.descendant(
        of: find.byType(VendorSummaryGrid),
        matching: find.byWidgetPredicate((w) =>
            w is Scrollable &&
            axisDirectionToAxis(w.axisDirection) == Axis.horizontal));
    await t.drag(strip, const Offset(-500, 0));
    await t.pumpAndSettle();
    expect(m.visible, hasLength(20));
    expect(f.calls.length, requests);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
  for (final screen in ['customers', 'products']) {
    for (final width in [320.0, 360.0, 390.0]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets(
            'T-216 $screen add icon/text stay inline; summary row fits $width/$scale',
            (t) async {
          t.view.devicePixelRatio = 1;
          t.view.physicalSize = Size(width, 1000);
          addTearDown(t.view.resetDevicePixelRatio);
          addTearDown(t.view.resetPhysicalSize);
          late Widget app;
          if (screen == 'customers') {
            final f = CustomerFixture()..entries.clear();
            for (var i = 0; i < 4; i++) {
              f.entries.add(customerJson(
                  id: i == 0 ? syntheticCustomerId : 'synthetic-$i',
                  name: [
                    'Synthetic Aarav',
                    'Synthetic Meera',
                    'Synthetic Nisha',
                    'Synthetic Ravi'
                  ][i],
                  status: i == 3 ? 'INACTIVE' : 'ACTIVE'));
            }
            f.subscribed.add(syntheticCustomerId);
            final m = customers.customerModel(f, MemoryDrafts());
            await t.runAsync(m.load);
            app = customers.customerApp(m, scale: scale);
          } else {
            final f = CatalogFixture()..entries.clear();
            f.entries.add(productJson(name: 'Water can 20 L')
              ..['productType'] = 'OTHER'
              ..['milkType'] = null);
            final m = products.productModel(f, MemoryDrafts());
            await t.runAsync(m.load);
            app = products.productApp(m, scale: scale);
          }
          final boundary = GlobalKey();
          await t.pumpWidget(RepaintBoundary(key: boundary, child: app));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          final button = find.byType(VendorAction).first;
          final label = find.descendant(
              of: button,
              matching: find.text(
                  screen == 'customers' ? 'Add customer' : 'Add product'));
          final icon =
              find.descendant(of: button, matching: find.byIcon(Icons.add));
          expect(t.getCenter(icon).dy, closeTo(t.getCenter(label).dy, 0.5));
          expect(t.getRect(icon).right, lessThan(t.getRect(label).left));
          expect(t.getSize(button).height, greaterThanOrEqualTo(48));
          if (screen == 'customers') {
            final title = find.text('Customers');
            expect(t.getCenter(title).dy, closeTo(t.getCenter(button).dy, 0.5));
            final tiles = find.byType(VendorStatistic);
            expect(tiles, findsNWidgets(4));
            final first = t.getRect(tiles.at(0));
            for (var i = 1; i < 4; i++) {
              final next = t.getRect(tiles.at(i));
              expect(next.top, closeTo(first.top, 0.5));
              expect(next.height, closeTo(first.height, 0.5));
              expect(next.width, greaterThanOrEqualTo(48));
            }
          }
          if (Platform.environment['T216_RENDER'] == '1' &&
              width == 360 &&
              scale != 1.3) {
            await t.runAsync(() async {
              final image = await (boundary.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary)
                  .toImage();
              final bytes =
                  await image.toByteData(format: ui.ImageByteFormat.png);
              await File(
                      '../../build/t216-inline-actions/$screen-${scale.toInt()}.png')
                  .writeAsBytes(bytes!.buffer.asUint8List());
              image.dispose();
            });
          }
          await t.pumpWidget(const SizedBox());
        });
      }
    }
  }
}
