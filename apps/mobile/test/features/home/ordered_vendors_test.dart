import 'package:flutter_test/flutter_test.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:supplybiz_mobile/core/network/app_failure.dart';
import 'package:supplybiz_mobile/features/home/ordered_vendors.dart';
import '../orders/customer_orders_test.dart' show CustomerOrdersFixture;
import '../orders/orders_test.dart' show ordersClient;

void main() {
  test('TC-201 vendors deduplicate across pages and omit failed-only attempts',
      () async {
    final api = CustomerOrdersFixture();
    api.rows[0]['status'] = 'CANCELLED';
    api.rows[0]['vendorId'] = '99999999-9999-4999-8999-999999999999';
    api.rows[1]['status'] = 'DELIVERED';
    api.rows[22]['vendorId'] = '66666666-6666-4666-8666-666666666666';
    final client = ordersClient(api);
    addTearDown(client.close);
    final m = OrderedVendors(CustomerOrdersApi(client.dio));
    addTearDown(m.dispose);
    await m.load();
    expect(m.failure, isNull);
    expect(m.orders.length, 1);
    expect(m.orders.values.single.id, api.rows[1]['id']);
    expect(m.names.values.single, 'Synthetic vendor');
    expect(m.hasMore, isTrue);
    await m.load(more: true);
    expect(m.orders.length, 2);
    expect(m.hasMore, isFalse);
    expect(m.orders.containsKey(api.rows[0]['vendorId']), isFalse);
    api.offline = true;
    await m.load();
    expect(m.failure, isNotNull);
    expect(m.orders.length, 2);
    api.offline = false;
    api.denial = 403;
    await m.load();
    expect(m.failure, isA<ForbiddenFailure>());
    expect(m.orders, isEmpty);
    expect(m.names, isEmpty);
  });
}
