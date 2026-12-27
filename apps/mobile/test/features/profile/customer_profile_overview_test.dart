import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supplybiz_mobile/features/profile/customer_profile_overview.dart';
import '../addresses/address_fixture.dart';

class OverviewFixture implements HttpClientAdapter {
  final calls = <RequestOptions>[];
  bool allTime = true, denied = false;
  final addresses = [
    addressJson(isDefault: false),
    addressJson(id: '22222222-2222-4222-8222-222222222222')
  ];
  @override
  void close({bool force = false}) {}
  @override
  Future<ResponseBody> fetch(
      RequestOptions o, Stream<Uint8List>? stream, Future<void>? cancel) async {
    calls.add(o);
    final path = o.uri.path;
    final Object body = denied
        ? {'code': 'CUSTOMER_ROLE_REQUIRED'}
        : path.endsWith('/orders')
            ? {'items': [], 'total': 143, 'businessDate': '2026-12-26'}
            : path.endsWith('/summary')
                ? {
                    'items': [],
                    'total': 67,
                    'totalReceivablePaise': '0',
                    'totalPayablePaise': '9007199254740993',
                    'netBalancePaise': '-9007199254740993',
                    'serverTime': '2026-12-26T03:00:00Z',
                    'businessDate': '2026-12-26'
                  }
                : path.endsWith('/expenses')
                    ? {
                        'items': [],
                        'total': 97,
                        'month': '2026-12',
                        'businessDate': '2026-12-26',
                        'summary': {
                          'totalPaise': '100',
                          'orderPaise': '0',
                          'subscriptionPaise': '0',
                          'manualPaise': '100',
                          'upcomingPaise': '0',
                          'upcomingCount': 0,
                          if (allTime) 'allTimeTotalPaise': '9007199254740995'
                        }
                      }
                    : {'items': addresses};
    return ResponseBody.fromString(jsonEncode(body), denied ? 403 : 200,
        headers: {
          Headers.contentTypeHeader: ['application/json']
        });
  }
}

void main() {
  late OverviewFixture fixture;
  late Dio dio;
  setUp(() {
    fixture = OverviewFixture();
    dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'))
      ..httpClientAdapter = fixture;
  });
  tearDown(() => dio.close(force: true));
  test(
      'T-221 Profile reads authoritative total, exact signed balance, all-time expenses and default address using GET only',
      () async {
    final value = await readCustomerProfileOverview(dio);
    expect(value.orders, 143);
    expect(value.khataPaise, '-9007199254740993');
    expect(value.expensesPaise, '9007199254740995');
    expect(value.address!.id, fixture.addresses.last['id']);
    expect(fixture.calls, hasLength(4));
    expect(fixture.calls.every((r) => r.method == 'GET'), isTrue);
    expect(
        fixture.calls
            .where((r) => r.uri.path.endsWith('/expenses'))
            .single
            .queryParameters['kind'],
        'ALL');
  });
  test(
      'T-221 absent all-time metric is unavailable instead of fabricated monthly total',
      () async {
    fixture.allTime = false;
    fixture.addresses.clear();
    final value = await readCustomerProfileOverview(dio);
    expect(value.expensesPaise, isNull);
    expect(value.address, isNull);
  });
  test('T-221 address falls back to first saved address when no default exists',
      () async {
    fixture.addresses.removeLast();
    expect((await readCustomerProfileOverview(dio)).address!.id, addressId);
  });
  test(
      'T-221 denied summaries propagate an error without synthetic zero balances',
      () async {
    fixture.denied = true;
    await expectLater(
        readCustomerProfileOverview(dio), throwsA(isA<DioException>()));
    expect(fixture.calls.every((r) => r.method == 'GET'), isTrue);
  });
}
