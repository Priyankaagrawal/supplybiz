import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supplybiz_mobile/features/dashboard/category_banner_artwork.dart';
import 'package:supplybiz_mobile/core/widgets/vendor_reference.dart';
import '../onboarding/onboarding_test.dart' show MemoryDrafts;
import 'dashboard_test.dart' as dashboard;

const specs = {
  'MILK': ('Milk', 'milk', [670, 323, 434, 442], [18, 894, 1086, 457]),
  'DAIRY_PRODUCTS': (
    'Dairy Products',
    'dairy',
    [650, 354, 454, 420],
    [18, 916, 1086, 435]
  ),
  'WATER_CANS': (
    'Water Cans',
    'water',
    [672, 357, 432, 450],
    [18, 936, 1086, 432]
  ),
  'TIFFIN': ('Tiffin', 'tiffin', [650, 313, 454, 462], [18, 897, 1086, 474]),
  'LAUNDRY': ('Laundry', 'laundry', [670, 352, 429, 453], [23, 921, 1076, 444]),
};

class BannerFixture extends dashboard.DashboardFixture {
  BannerFixture(this.code, this.bytes);
  String code;
  final Uint8List bytes;
  bool active = true, brokenImage = false, bannerFailure = false;
  String get revision =>
      String.fromCharCode(97 + specs.keys.toList().indexOf(code)) * 64;
  @override
  Map<String, dynamic> metrics(String day) =>
      {...super.metrics(day), 'shopName': 'Sample Water Business'};
  @override
  Future<ResponseBody> fetch(
      RequestOptions o, Stream<Uint8List>? s, Future<void>? c) async {
    if (o.path.endsWith('/banners')) {
      calls.add(o);
      if (bannerFailure) {
        return ResponseBody.fromString('{"code":"UNAVAILABLE"}', 503, headers: {
          Headers.contentTypeHeader: ['application/json']
        });
      }
      final spec = specs[code]!;
      return ResponseBody.fromString(
          jsonEncode({
            'categoryId': '11111111-1111-4111-8111-111111111111',
            'categoryCode': code,
            'categoryName': spec.$1,
            'banners': [
              for (final slot in ['WELCOME', 'PROMOTION'])
                {
                  'slot': slot,
                  'active': active,
                  'hasDefault': true,
                  'image': !active
                      ? null
                      : {
                          'source': 'DEFAULT',
                          'revision': revision,
                          'width': 1122,
                          'height': 1402,
                          'altText': '${spec.$1} $slot banner',
                          'crop': {
                            for (final item
                                in ['x', 'y', 'width', 'height'].indexed)
                              item.$2: (slot == 'WELCOME'
                                  ? spec.$3
                                  : spec.$4)[item.$1]
                          }
                        }
                }
            ]
          }),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json']
          });
    }
    if (o.path.contains('/banners/') && o.path.endsWith('/content')) {
      calls.add(o);
      if (brokenImage) {
        return ResponseBody.fromString('{"code":"UNAVAILABLE"}', 503, headers: {
          Headers.contentTypeHeader: ['application/json']
        });
      }
      return ResponseBody.fromBytes(bytes, 200, headers: {
        Headers.contentTypeHeader: ['image/png']
      });
    }
    return super.fetch(o, s, c);
  }
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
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
  for (final code in specs.keys) {
    testWidgets(
        'T-227 $code uses actual category artwork and deduplicates the approved image',
        (t) async {
      t.view.physicalSize = const Size(390, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final spec = specs[code]!,
          bytes = await t.runAsync(() =>
              File('../../apps/api/assets/category-banners/${spec.$2}.png')
                  .readAsBytes());
      final f = BannerFixture(code, bytes!),
          m = dashboard.model(f, MemoryDrafts());
      await t.runAsync(m.load);
      expect(m.categoryBanners?.categoryCode, code);
      expect(
          f.calls.where((r) =>
              r.path.contains('/banners/') && r.path.endsWith('/content')),
          hasLength(1));
      final boundary = GlobalKey();
      await t
          .pumpWidget(RepaintBoundary(key: boundary, child: dashboard.app(m)));
      await dashboard.settle(t, m);
      await t.pumpAndSettle();
      await t.runAsync(() => precacheImage(
          MemoryImage(bytes), t.element(find.byType(VendorBusinessHero))));
      await t.pumpAndSettle();
      expect(
          t
              .widget<VendorBusinessHero>(find.byType(VendorBusinessHero))
              .supplier,
          spec.$1);
      expect(find.byType(CategoryBannerArtwork), findsWidgets);
      expect(find.byType(CategoryPromotionBanner), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.runAsync(() async {
        final img = await (boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary)
            .toImage();
        final data = await img.toByteData(format: ui.ImageByteFormat.png);
        final file =
            File('../../build/t227-category-banners/${spec.$2}-dashboard.png');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(data!.buffer.asUint8List());
        img.dispose();
      });
      await t.pumpWidget(const SizedBox.shrink());
      m.client.close();
    });
  }
  testWidgets(
      'T-227 disabled/unavailable images preserve dashboard data and 200% layout',
      (t) async {
    t.view.physicalSize = const Size(320, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final bytes = await t.runAsync(() =>
        File('../../apps/api/assets/category-banners/laundry.png')
            .readAsBytes());
    final f = BannerFixture('LAUNDRY', bytes!)..active = false,
        m = dashboard.model(f, MemoryDrafts());
    await t.runAsync(m.load);
    await t.pumpWidget(dashboard.app(m, scale: 2));
    await dashboard.settle(t, m);
    expect(find.byType(CategoryPromotionBanner), findsNothing);
    expect(find.byType(CategoryBannerArtwork), findsNothing);
    expect(m.metrics?.todayOrders, 5);
    f.active = true;
    f.brokenImage = true;
    await t.runAsync(m.load);
    await t.pumpAndSettle();
    expect(m.failure, isNull);
    expect(m.metrics?.todayOrders, 5);
    expect(find.byType(CategoryPromotionBanner), findsNothing);
    f.bannerFailure = true;
    await t.runAsync(m.load);
    await t.pumpAndSettle();
    expect(m.failure, isNull);
    expect(m.categoryBanners, isNull);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox.shrink());
    m.client.close();
  });
}
