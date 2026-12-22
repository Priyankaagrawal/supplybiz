import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supplybiz_mobile/features/home/search_page.dart';
import 'package:ui_kit/ui_kit.dart';
import '../home/home_test.dart' show homeApp, homeModel, searchModel;
import '../home/home_fixture.dart';
import '../onboarding/onboarding_test.dart' show MemoryDrafts;
import '../addresses/addresses_test.dart' show reveal;

void main() {
  setUpAll(() async {
    final font = FontLoader('packages/ui_kit/Manrope');
    for (final weight in [
      'Regular',
      'Medium',
      'SemiBold',
      'Bold',
      'ExtraBold'
    ]) {
      font.addFont(
          rootBundle.load('packages/ui_kit/assets/fonts/Manrope-$weight.ttf'));
    }
    await font.load();
    final icons = FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });
  for (final config in [
    (320.0, 1.0),
    (320.0, 2.0),
    (840.0, 2.0),
    (1280.0, 1.0)
  ]) {
    testWidgets(
        'T-203 city search works and reflows at ${config.$1}/${config.$2}',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = Size(config.$1, 1000);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      final fixture = HomeFixture(), drafts = MemoryDrafts();
      final home = homeModel(fixture, drafts),
          search = searchModel(fixture, drafts);
      await t.runAsync(home.load);
      final boundary = GlobalKey();
      await t.pumpWidget(RepaintBoundary(
          key: boundary,
          child: homeApp(home, fixture,
              home: const CustomerSearchPage(),
              search: search,
              scale: config.$2)));
      await t.pumpAndSettle();
      final city = find.byKey(const ValueKey('vendor-city'));
      await reveal(t, city);
      await t.enterText(city, '  Synthetic Other  ');
      final query = find.byKey(const ValueKey('home-query'));
      await reveal(t, query);
      await t.enterText(query, 'milk');
      final action = find.widgetWithText(SbButton, 'Search');
      await reveal(t, action);
      await t.tap(action);
      await t.pumpAndSettle();
      expect(fixture.calls.last.uri.queryParameters['city'], 'Synthetic Other');
      expect(fixture.calls.last.uri.queryParameters['q'], 'milk');
      expect(t.takeException(), isNull);
      if (Platform.environment['T203_RENDER'] == '1' &&
          config.$1 == 320 &&
          config.$2 == 1) {
        await t.runAsync(() async {
          final render = boundary.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
          final image = await render.toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File('../../build/t203-city-role-ui/city-search.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
    });
  }
}
