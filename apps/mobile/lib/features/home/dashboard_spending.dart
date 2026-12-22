// T-198: read-only Home metrics from the existing owned Expenses API.
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import '../../core/network/app_failure.dart';
import '../auth/session_controller.dart';
import 'home_controller.dart' show homeClient;

final dashboardSpendingProvider =
    ChangeNotifierProvider.autoDispose<DashboardSpending>((ref) {
  final identity = ref.watch(
      sessionProvider.select((s) => (s.user?.id, s.user?.activeRole?.value)));
  final client = homeClient(ref);
  ref.onDispose(client.close);
  final model = DashboardSpending(CustomerExpensesApi(client.dio));
  if (identity.$1 != null && identity.$2 == 'CUSTOMER') {
    Future.microtask(model.load);
  }
  return model;
});

class DashboardSpending extends ChangeNotifier {
  DashboardSpending(this.api);
  final CustomerExpensesApi api;
  ExpenseList? data;
  AppFailure? failure;
  bool busy = false, stale = false, _disposed = false;
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    if (busy || _disposed) return;
    busy = true;
    failure = null;
    notifyListeners();
    try {
      final result = (await api.customerExpensesControllerList(limit: 1)).data;
      if (!_disposed) {
        data = result;
        stale = false;
      }
    } catch (error) {
      if (!_disposed) {
        failure = error is DioException
            ? mapDioFailure(error)
            : const UnknownFailure();
        stale = true;
        if (failure is UnauthorizedFailure || failure is ForbiddenFailure) {
          data = null;
        }
      }
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }
}
