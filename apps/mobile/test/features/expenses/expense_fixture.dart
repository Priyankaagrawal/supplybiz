import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';

const externalId = '77777777-7777-4777-8777-777777777777';
const expenseOrderId = '11111111-1111-4111-8111-111111111111';
Map<String, dynamic> expenseJson(
        {String id = externalId,
        String source = 'MANUAL',
        String kind = 'EXPENSE',
        String amount = '500',
        bool upcoming = false}) =>
    {
      'id': id,
      'source': source,
      'kind': kind,
      'date': '2026-12-14',
      'amountPaise': amount,
      'category': source == 'MANUAL' ? 'Transport' : '',
      'note': source == 'MANUAL' ? 'Synthetic bus fare' : '',
      'version': source == 'MANUAL' ? 1 : null,
      'orderId': source == 'MANUAL' ? null : id,
      'orderNo': source == 'MANUAL' ? null : 'SYN-EXP',
      'vendorName': source == 'MANUAL' ? null : 'Synthetic supply vendor',
      'upcoming': upcoming,
    };

class ExpenseFixture implements HttpClientAdapter {
  final rows = <Map<String, dynamic>>[
    expenseJson(),
    expenseJson(id: expenseOrderId, source: 'ORDER', amount: '1000'),
    expenseJson(
        id: '22222222-2222-4222-8222-222222222222',
        source: 'SUBSCRIPTION',
        amount: '1800'),
    expenseJson(
        id: '33333333-3333-4333-8333-333333333333',
        source: 'ORDER',
        amount: '3000',
        upcoming: true),
  ];
  final writes = <RequestOptions>[], reads = <RequestOptions>[];
  final replays = <String, Map<String, dynamic>>{};
  bool offline = false, loseResponse = false, failRefresh = false;
  int? denial;
  int commits = 0;
  @override
  void close({bool force = false}) {}
  ResponseBody json(Object body, [int status = 200]) =>
      ResponseBody.fromString(jsonEncode(body), status, headers: {
        Headers.contentTypeHeader: ['application/json']
      });
  @override
  Future<ResponseBody> fetch(RequestOptions request, Stream<Uint8List>? stream,
      Future<void>? cancel) async {
    if (offline) {
      throw DioException(
          requestOptions: request, type: DioExceptionType.connectionError);
    }
    if (denial != null) {
      return json({'code': 'CUSTOMER_ROLE_REQUIRED'}, denial!);
    }
    if (request.method == 'GET') {
      reads.add(request);
      if (failRefresh && commits > 0) {
        return json({'code': 'EXPENSES_UNAVAILABLE'}, 503);
      }
      final q = request.queryParameters,
          view = q['view'] ?? 'EXPENSES',
          source = q['source'] ?? 'ALL',
          month = q['month'] ?? '2026-12';
      final monthRows =
          rows.where((r) => (r['date'] as String).startsWith(month as String));
      String total(String source,
              {bool upcoming = false, String kind = 'EXPENSE'}) =>
          monthRows
              .where((r) =>
                  r['upcoming'] == upcoming &&
                  (r['kind'] ?? 'EXPENSE') == kind &&
                  (source == 'ALL' || r['source'] == source))
              .fold<BigInt>(BigInt.zero,
                  (sum, r) => sum + BigInt.parse(r['amountPaise'] as String))
              .toString();
      final selected = monthRows
          .where((r) =>
              r['upcoming'] == (view == 'UPCOMING') &&
              (q['kind'] == 'ALL' ||
                  (r['kind'] ?? 'EXPENSE') == (q['kind'] ?? 'EXPENSE')) &&
              (source == 'ALL' || r['source'] == source))
          .toList();
      final offset = q['offset'] as int? ?? 0, limit = q['limit'] as int? ?? 20;
      return json({
        'businessDate': '2026-12-14',
        'month': month,
        'summary': {
          'earningPaise': total('MANUAL', kind: 'EARNING'),
          'balancePaise': (BigInt.parse(total('MANUAL', kind: 'EARNING')) -
                  BigInt.parse(total('ALL')))
              .toString(),
          'totalPaise': total('ALL'),
          'orderPaise': total('ORDER'),
          'subscriptionPaise': total('SUBSCRIPTION'),
          'manualPaise': total('MANUAL'),
          'upcomingPaise': total('ALL', upcoming: true),
          'upcomingCount': monthRows.where((r) => r['upcoming'] == true).length
        },
        'items': selected.skip(offset).take(limit).toList(),
        'total': selected.length
      });
    }
    writes.add(request);
    final key = request.headers['Idempotency-Key'] as String;
    if (replays[key] != null) {
      return json(replays[key]!, request.method == 'POST' ? 201 : 200);
    }
    final body = Map<String, dynamic>.from(request.data is String
        ? jsonDecode(request.data as String) as Map
        : request.data as Map);
    late Map<String, dynamic> row;
    if (request.method == 'POST') {
      row = {
        ...expenseJson(id: '44444444-4444-4444-8444-444444444444'),
        ...body
      };
      rows.add(row);
    } else {
      final id = request.uri.path.split('/').last;
      final match = rows.where((r) => r['id'] == id && r['source'] == 'MANUAL');
      if (match.isEmpty) return json({'code': 'EXPENSE_NOT_FOUND'}, 404);
      row = match.first;
      if (row['version'] != body['version']) {
        return json({'code': 'VERSION_CONFLICT'}, 409);
      }
      if (request.method == 'DELETE') {
        rows.remove(row);
      } else {
        row.addAll({...body, 'version': (row['version'] as int) + 1});
      }
    }
    final ack = {
      'id': row['id'],
      'version': request.method == 'DELETE'
          ? (row['version'] as int) + 1
          : row['version'],
      'deleted': request.method == 'DELETE'
    };
    replays[key] = ack;
    commits++;
    if (loseResponse) {
      loseResponse = false;
      throw DioException(
          requestOptions: request, type: DioExceptionType.connectionError);
    }
    return json(ack, request.method == 'POST' ? 201 : 200);
  }
}
