import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supplybiz_mobile/core/widgets/customer_reference.dart';
import 'package:supplybiz_mobile/features/khata/general_khata_reference.dart';
import '../onboarding/onboarding_test.dart' show MemoryDrafts;
import '../customers/reference_management_screens_test.dart'
    show managementShell;
import 'customer_khata_fixture.dart';
import 'customer_khata_test.dart' as khata;

class GeneralFixture extends CustomerKhataFixture {
  GeneralFixture() {
    rows.clear();
    for (var i = 0; i < 5; i++) {
      rows.add({
        'id': 'sample-$i',
        'name': [
          'Sample Aarav',
          'Sample Meera',
          'Sample Traders',
          'Sample Kirana',
          'Sample Nisha'
        ][i],
        'kind': i == 2 ? 'VENDOR' : 'PERSONAL',
        'balancePaise': ['500000', '-320000', '1250000', '-800000', '0'][i],
        'status': i == 4
            ? 'SETTLED'
            : i.isEven
                ? 'RECEIVABLE'
                : 'PAYABLE',
      });
    }
    for (var i = 0; i < 25; i++) {
      historyRows.add({
        'id': 'transaction-$i',
        'accountId': 'sample-${i % 5}',
        'accountName': rows[i % 5]['name'],
        'kind': i % 5 == 2 ? 'VENDOR' : 'PERSONAL',
        'direction': i % 5 == 2
            ? 'DEBIT'
            : i.isEven
                ? 'GOT'
                : 'GAVE',
        'amountPaise': i == 0 ? '200000' : '150000',
        'entryDate': '2026-12-25',
        'note': '',
        'isReversal': false,
      });
    }
  }
  @override
  Future<ResponseBody> fetch(
      RequestOptions o, Stream<Uint8List>? stream, Future<void>? cancel) {
    if (o.method == 'GET' && o.uri.path.endsWith('/summary')) {
      calls.add(o);
      return Future.value(ResponseBody.fromString(
          jsonEncode({
            'items': rows,
            'total': rows.length,
            'totalReceivablePaise': '1750000',
            'totalPayablePaise': '1120000',
            'netBalancePaise': '630000',
            'serverTime': '2026-12-25T07:00:00Z',
            'businessDate': '2026-12-25',
          }),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json']
          }));
    }
    return super.fetch(o, stream, cancel);
  }
}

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
    (390.0, 2.0),
    (840.0, 1.0),
    (1280.0, 1.0)
  ]) {
    testWidgets(
        'T-219 General Khata ${spec.$1} ${spec.$2}x keeps readable account balances',
        (t) async {
      t.view.physicalSize = Size(spec.$1, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final f = GeneralFixture();
      final controller = khata.model(f, MemoryDrafts());
      await t.runAsync(controller.load);
      final key = GlobalKey();
      final shadows = debugDisableShadows;
      debugDisableShadows = false;
      await t.pumpWidget(RepaintBoundary(
          key: key,
          child: managementShell(
              khata.app(controller, scale: spec.$2), 'customer-khata')));
      await khata.settle(t, controller);
      expect(t.takeException(), isNull);
      expect(find.text('General Khata'), findsOneWidget);
      final summaries = find.byType(GeneralKhataSummary);
      expect(summaries, findsOneWidget);
      if (spec.$2 == 1) {
        final cards = find.byType(GeneralKhataAccountCard);
        expect(cards, findsWidgets);
        expect(t.getSize(cards.first).height, lessThan(115));
      }
      await t.runAsync(() async {
        final img = await (key.currentContext!.findRenderObject()!
                as RenderRepaintBoundary)
            .toImage();
        final data = await img.toByteData(format: ui.ImageByteFormat.png);
        final file = File(
            '../../build/t219-general-khata/general-khata-${spec.$1.toInt()}-${spec.$2.toInt()}x.png');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(data!.buffer.asUint8List());
        img.dispose();
      });
      final scrolls = find
          .byWidgetPredicate((w) =>
              w is Scrollable &&
              axisDirectionToAxis(w.axisDirection) == Axis.vertical)
          .hitTestable();
      for (var i = 0; i < 6; i++) {
        await t.drag(scrolls.first, const Offset(0, -350));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      }
      expect(f.writes, isEmpty);
      debugDisableShadows = shadows;
      await t.pumpWidget(const SizedBox());
      controller.client.close();
    });
  }
  testWidgets(
      'T-219 View All and Load more reveal combined history through existing screen controls',
      (t) async {
    final f = GeneralFixture();
    final m = khata.model(f, MemoryDrafts());
    await t.runAsync(m.load);
    await t.runAsync(m.history.load);
    await t.pumpWidget(khata.app(m));
    await khata.settle(t, m);
    final vertical = find
        .byWidgetPredicate((w) =>
            w is Scrollable &&
            axisDirectionToAxis(w.axisDirection) == Axis.vertical)
        .hitTestable();
    await t.scrollUntilVisible(find.text('View All'), 300,
        scrollable: vertical.first);
    await t.tap(find.text('View All'));
    await t.pumpAndSettle();
    expect(m.history.expanded, isTrue);
    expect(m.history.visible, hasLength(20));
    for (var i = 0;
        i < 20 && find.text('Load more').hitTestable().evaluate().isEmpty;
        i++) {
      await t.drag(vertical.first, const Offset(0, -350));
      await t.pumpAndSettle();
    }
    expect(find.text('Load more').hitTestable(), findsOneWidget);
    await t.tap(find.text('Load more').hitTestable());
    await t.pumpAndSettle();
    await t.runAsync(() async {
      for (var i = 0; i < 100 && m.history.busy; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    });
    await t.pumpAndSettle();
    expect(m.history.items, hasLength(25));
    expect(m.history.hasMore, isFalse);
    expect(f.writes, isEmpty);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    m.client.close();
  });
  testWidgets(
      'T-219 original kind filters, name search and create action stay functional without writes',
      (t) async {
    final f = GeneralFixture();
    final controller = khata.model(f, MemoryDrafts());
    await t.runAsync(controller.load);
    await t.pumpWidget(khata.app(controller));
    await khata.settle(t, controller);
    final chips = t.widgetList<ChoiceChip>(find.byType(ChoiceChip)).toList();
    expect(chips, hasLength(3));
    await t.tap(find.byType(ChoiceChip).at(1));
    await t.pumpAndSettle();
    expect(controller.balanceFilter, 'RECEIVABLE');
    expect(controller.filtered, hasLength(2));
    await t.tap(find.byType(ChoiceChip).at(2));
    await t.pumpAndSettle();
    expect(controller.balanceFilter, 'PAYABLE');
    expect(controller.filtered, hasLength(2));
    await t.tap(find.byType(ChoiceChip).at(0));
    await t.pumpAndSettle();
    await t.tap(find.byType(PopupMenuButton<String>));
    await t.pumpAndSettle();
    await t.tap(find.byWidgetPredicate(
        (w) => w is CheckedPopupMenuItem<String> && w.value == 'CUSTOMERS'));
    await t.pumpAndSettle();
    expect(controller.tab, 'CUSTOMERS');
    expect(controller.filtered, hasLength(4));
    await t.enterText(find.byType(TextField), 'Meera');
    await t.pumpAndSettle();
    expect(controller.filtered.single.balancePaise, '-320000');
    expect(find.text('Payable'), findsWidgets);
    final add = find.text('Add New Khata');
    await t.ensureVisible(add);
    await t.tap(add);
    await t.pumpAndSettle();
    expect(find.byType(CustomerReferenceDialog), findsOneWidget);
    expect(f.writes, isEmpty);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    controller.client.close();
  });
}
