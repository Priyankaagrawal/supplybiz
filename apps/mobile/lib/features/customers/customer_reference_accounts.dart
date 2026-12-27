import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'customers_controller.dart';

/// Existing, owned Khata values for the reference list; never estimates a due.
final customerReferenceAccountsProvider =
    FutureProvider.autoDispose<Map<String, VendorKhataAccount>>((ref) async {
  final scope = ref.watch(customersProvider
      .select((m) => (m.client, m.ready && !m.busy && !m.cached)));
  if (!scope.$2) return const {};
  final api = VendorKhataApi(scope.$1.dio),
      accounts = <String, VendorKhataAccount>{};
  for (var offset = 0;;) {
    final page =
        (await api.vendorKhataControllerAccounts(limit: 50, offset: offset))
            .data!;
    for (final account in page.items) {
      accounts[account.id] = account;
    }
    offset += page.items.length;
    if (offset >= page.total || page.items.isEmpty) break;
  }
  return accounts;
});
