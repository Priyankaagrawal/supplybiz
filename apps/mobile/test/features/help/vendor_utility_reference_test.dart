import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart'
    show ReportSummary;
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/core/widgets/vendor_utility_reference.dart';
import 'package:supplybiz_mobile/features/help/help_page.dart';
import 'package:supplybiz_mobile/features/help/help_controller.dart';
import 'package:supplybiz_mobile/features/reports/reports_page.dart';
import 'package:supplybiz_mobile/features/reports/reports_controller.dart';
import '../onboarding/onboarding_test.dart' show MemoryDrafts;
import '../reports/reports_test.dart' as reports;
import '../orders/vendor_reference_screens_test.dart' as settings;
import '../sales/vendor_finance_reference_test.dart' show inVendorShell;
import '../addresses/addresses_test.dart' show reveal;
import 'help_test.dart' as help;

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

  for (final screen in ['reports', 'help', 'profile']) {
    for (final spec in [(390.0, 1.0), (320.0, 2.0), (1280.0, 1.0)]) {
      testWidgets(
          'T-224 $screen ${spec.$1} ${spec.$2} reference and readable actions',
          (t) async {
        t.view.physicalSize = Size(spec.$1, 1000);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        final hf = help.Fixture();
        final hm = help.model(hf, MemoryDrafts());
        final rm = reports.model(reports.Fixture(), MemoryDrafts());
        await t.runAsync(() async {
          await hm.$2.load();
          await rm.$1.load();
        });
        if (screen == 'reports' && spec.$2 == 1) {
          rm.$1.summary = ReportSummary.fromJson({
            ...rm.$1.summary!.toJson(),
            'totalSalesPaise': '784000',
            'totalEarningsPaise': '665000',
            'milkSoldLitres': '48',
            'milkSoldUnmeasuredLines': 0,
          });
        }
        Widget page;
        if (screen == 'profile') {
          page = await settings.referenceApp(t, screen, spec.$2);
        } else {
          page = ProviderScope(
              overrides: [
                helpProvider.overrideWith((ref) => hm.$2),
                reportsProvider.overrideWith((ref) => rm.$1),
              ],
              child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  theme: sbLightTheme(const Locale('en')),
                  localizationsDelegates: const [
                    AppLocalizations.delegate,
                    ...SbLocalizations.delegates
                  ],
                  supportedLocales: AppLocalizations.supportedLocales,
                  builder: (c, child) => MediaQuery(
                      data: MediaQuery.of(c)
                          .copyWith(textScaler: TextScaler.linear(spec.$2)),
                      child: child!),
                  home: screen == 'help'
                      ? const HelpPage(vendor: true)
                      : const ReportsPage()));
        }
        final boundary = GlobalKey();
        final oldShadows = debugDisableShadows;
        debugDisableShadows = false;
        try {
          await t.pumpWidget(RepaintBoundary(
              key: boundary, child: inVendorShell(t, page, screen)));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          Future<void> capture(String suffix) async {
            await t.runAsync(() async {
              final image = await (boundary.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary)
                  .toImage();
              final bytes =
                  await image.toByteData(format: ui.ImageByteFormat.png);
              final file = File(
                  '../../build/t224-vendor-reports-help-profile/$screen-${spec.$1.toInt()}$suffix.png');
              await file.parent.create(recursive: true);
              await file.writeAsBytes(bytes!.buffer.asUint8List());
              image.dispose();
            });
          }

          await capture('');
          if (screen == 'help') {
            final grid =
                t.widget<VendorTopicGrid>(find.byType(VendorTopicGrid));
            expect(
                grid.items.map((v) => v.$1),
                containsAll([
                  'orders',
                  'payments',
                  'delivery',
                  'account',
                  'kyc',
                  'general'
                ]));
            await reveal(t, find.text(hf.rows.first['question'] as String));
            await t.tap(find.text(hf.rows.first['question'] as String));
            await t.pumpAndSettle();
            expect(
                find.text(hf.rows.first['answer'] as String), findsOneWidget);
            await reveal(t, find.text('Call support'));
            await capture('-contact');
            final call = t.widget<SbButton>(
                find.widgetWithText(SbButton, 'Call support'));
            expect(call.onPressed, isNull);
            await t.runAsync(() async {
              grid.onSelect!('payments');
              while (hm.$2.busy) {
                await Future<void>.delayed(const Duration(milliseconds: 10));
              }
            });
            await t.pumpAndSettle();
            expect(hm.$2.topic, 'payments');
            expect(hf.calls.last.queryParameters['topic'], 'payments');
          } else if (screen == 'reports') {
            await reveal(
                t, find.byKey(const ValueKey('reports-metric-Total sales')));
            expect(
                find.textContaining(
                    spec.$2 == 1 ? '7,840.00' : '9,00,71,99,25,47,409.93'),
                findsWidgets);
            await capture('-metrics');
          } else {
            await reveal(t, find.text('Switch user'));
            expect(find.text('Switch to customer'), findsOneWidget);
            await reveal(t, find.text('Help and FAQ'));
          }
          expect(t.takeException(), isNull);
          await t.pumpWidget(const SizedBox.shrink());
        } finally {
          debugDisableShadows = oldShadows;
          hm.$1.close();
          rm.$2.close();
        }
      });
    }
  }
}
