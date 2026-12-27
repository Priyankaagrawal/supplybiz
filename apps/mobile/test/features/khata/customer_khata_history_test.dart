import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supplybiz_mobile/core/network/app_failure.dart';
import '../onboarding/onboarding_test.dart' show MemoryDrafts;
import 'customer_khata_test.dart' as khata;
import 'general_khata_reference_test.dart' show GeneralFixture;

class DelayedHistoryFixture extends GeneralFixture {
  final gate = Completer<void>();
  bool hold = true;
  @override
  Future<ResponseBody> fetch(
      RequestOptions o, Stream<Uint8List>? stream, Future<void>? cancel) async {
    if (o.uri.path.endsWith('/khata/history') && hold) {
      hold = false;
      final snapshot = jsonDecode(jsonEncode(historyRows.take(20).toList()));
      await gate.future;
      return ResponseBody.fromString(
          jsonEncode({'items': snapshot, 'total': 25}), 200,
          headers: {
            Headers.contentTypeHeader: ['application/json']
          });
    }
    return super.fetch(o, stream, cancel);
  }
}

void main() {
  test(
      'T-219 balance filters intersect original kind/name filters and retain global totals and zero accounts',
      () async {
    final m = khata.model(GeneralFixture(), MemoryDrafts());
    addTearDown(() => khata.closeModel(m));
    await m.load();
    await m.history.load();
    expect(m.balanceCounts, {'ALL': 5, 'RECEIVABLE': 2, 'PAYABLE': 2});
    m.selectBalance('RECEIVABLE');
    expect(m.filtered.map((a) => a.balancePaise), ['500000', '1250000']);
    m.filter('', 'CUSTOMERS');
    expect(m.filtered.single.balancePaise, '500000');
    expect(m.balanceCounts, {'ALL': 4, 'RECEIVABLE': 1, 'PAYABLE': 2});
    m.selectBalance('PAYABLE');
    m.filter('Meera', 'CUSTOMERS');
    expect(m.filtered.single.balancePaise, '-320000');
    m.filter('', 'ALL');
    m.selectBalance('ALL');
    expect(m.filtered.where((a) => a.balancePaise == '0'), hasLength(1));
    expect(m.summary!.netBalancePaise, '630000');
  });
  test(
      'T-219 combined history previews three, expands and pages without changing balances or writing',
      () async {
    final f = GeneralFixture();
    final controller = khata.model(f, MemoryDrafts());
    addTearDown(() => khata.closeModel(controller));
    final h = controller.history;
    await h.load();
    expect(h.total, 25);
    expect(h.items, hasLength(20));
    expect(h.visible, hasLength(3));
    h.expand();
    expect(h.visible, hasLength(20));
    await h.load(more: true);
    expect(h.items, hasLength(25));
    expect(h.hasMore, isFalse);
    expect(f.calls.map((o) => o.queryParameters['offset']), [0, 20]);
    expect(f.writes, isEmpty);
    expect(h.items[0].direction.value, 'GOT');
    expect(h.items[2].kind.value, 'VENDOR');
  });
  test(
      'T-219 history offline/error retry and authorization clearing are independent from ledger writes',
      () async {
    final f = GeneralFixture();
    final controller = khata.model(f, MemoryDrafts());
    addTearDown(() => khata.closeModel(controller));
    final h = controller.history;
    await controller.load();
    await h.load();
    f.offline = true;
    await h.load(more: true);
    expect(h.failure, isNotNull);
    expect(h.items, hasLength(20));
    expect(controller.stale, isFalse);
    expect(controller.canWrite, isTrue);
    f.offline = false;
    await h.load(more: true);
    expect(h.failure, isNull);
    expect(h.items, hasLength(25));
    f.denial = 403;
    await h.load();
    expect(h.failure, isA<ForbiddenFailure>());
    expect(h.items, isEmpty);
    expect(f.writes, isEmpty);
  });
  test(
      'T-219 stale history responses and responses after disposal cannot restore account data',
      () async {
    final f = DelayedHistoryFixture();
    final controller = khata.model(f, MemoryDrafts());
    final h = controller.history;
    // Launch an older snapshot, then replace it through a fresh successful read.
    final old = h.load();
    await Future<void>.delayed(Duration.zero);
    f.historyRows.clear();
    await h.load();
    expect(h.items, isEmpty);
    expect(h.total, 0);
    f.gate.complete();
    await old;
    expect(h.items, isEmpty);
    expect(h.total, 0);
    khata.closeModel(controller);
    final lateFixture = DelayedHistoryFixture();
    final disposed = khata.model(lateFixture, MemoryDrafts());
    final pending = disposed.history.load();
    await Future<void>.delayed(Duration.zero);
    final history = disposed.history;
    disposed.dispose();
    lateFixture.gate.complete();
    await pending;
    expect(history.items, isEmpty);
    disposed.client.close();
  });
}
