import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import '../auth/session_controller.dart';
import 'profile_controller.dart';

class CustomerProfileOverview {
  const CustomerProfileOverview(
      {required this.orders,
      required this.khataPaise,
      required this.expensesPaise,
      this.address});
  final int orders;
  final String khataPaise;
  final String? expensesPaise;
  final AddressResponse? address;
}

Future<CustomerProfileOverview> readCustomerProfileOverview(Dio dio) async {
  final values = await Future.wait<Object>([
    CustomerOrdersApi(dio)
        .customerOrdersControllerList(limit: 1)
        .then((r) => r.data!),
    CustomerKhataApi(dio)
        .customerKhataControllerSummary(limit: 1)
        .then((r) => r.data!),
    CustomerExpensesApi(dio)
        .customerExpensesControllerList(limit: 1, kind: 'ALL')
        .then((r) => r.data!),
    CustomerAddressesApi(dio).addressesControllerList().then((r) => r.data!),
  ]);
  final addresses = (values[3] as AddressList).items;
  return CustomerProfileOverview(
      orders: (values[0] as OrderList).total,
      khataPaise: (values[1] as KhataSummary).netBalancePaise,
      expensesPaise: (values[2] as ExpenseList).summary.allTimeTotalPaise,
      address: addresses.where((a) => a.isDefault).firstOrNull ??
          addresses.firstOrNull);
}

final customerProfileOverviewProvider =
    FutureProvider.autoDispose<CustomerProfileOverview>((ref) {
  ref.watch(
      sessionProvider.select((s) => (s.user?.id, s.user?.activeRole?.value)));
  final client = profileClient(ref);
  ref.onDispose(client.close);
  return readCustomerProfileOverview(client.dio);
});
