import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import '../../core/network/app_failure.dart';

/// Independent read state: a history failure never blocks ledger editing/claims.
class CustomerKhataHistoryController extends ChangeNotifier {
  CustomerKhataHistoryController(this.api);
  final CustomerKhataApi api;
  List<CustomerKhataTransaction> items = [];
  int total = 0, _offset = 0, _epoch = 0;
  bool busy = false, loaded = false, expanded = false, _disposed = false;
  AppFailure? failure;
  List<CustomerKhataTransaction> get visible =>
      expanded ? items : items.take(3).toList();
  void expand() {
    expanded = true;
    notifyListeners();
  }

  void clear() {
    _epoch++;
    items = [];
    total = 0;
    _offset = 0;
    loaded = false;
    busy = false;
    failure = null;
    if (!_disposed) notifyListeners();
  }

  Future<void> load({bool more = false}) async {
    if (_disposed || more && (busy || _offset >= total)) return;
    final epoch = ++_epoch, offset = more ? _offset : 0;
    busy = true;
    failure = null;
    notifyListeners();
    try {
      final page =
          (await api.customerKhataControllerHistory(limit: 20, offset: offset))
              .data!;
      if (_disposed || epoch != _epoch) return;
      if (page.items.isEmpty && offset < page.total) {
        throw const ServerFailure(code: 'KHATA_CHANGED');
      }
      final combined = <String, CustomerKhataTransaction>{
        if (more)
          for (final row in items) '${row.kind.value}:${row.id}': row,
        for (final row in page.items) '${row.kind.value}:${row.id}': row,
      };
      items = combined.values.toList();
      total = page.total;
      _offset = offset + page.items.length;
      loaded = true;
    } catch (e) {
      if (_disposed || epoch != _epoch) return;
      failure = e is DioException
          ? mapDioFailure(e)
          : e is AppFailure
              ? e
              : const UnknownFailure();
      if (failure is UnauthorizedFailure ||
          failure is ForbiddenFailure ||
          failure is NotFoundFailure) {
        items = [];
        total = 0;
        _offset = 0;
        loaded = false;
      }
    } finally {
      if (!_disposed && epoch == _epoch) {
        busy = false;
        notifyListeners();
      }
    }
  }

  bool get hasMore => _offset < total;
  @override
  void dispose() {
    _disposed = true;
    _epoch++;
    super.dispose();
  }
}
