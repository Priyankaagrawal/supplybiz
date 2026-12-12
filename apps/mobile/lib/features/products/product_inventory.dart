import 'package:supplybiz_api_client/supplybiz_api_client.dart';

/// ADR-039: the bound is a quantity-validation limit, never a stock balance.
extension ProductInventory on ProductResponse {
  bool get tracksStock => stockTracked ?? true;
  int get quantityLimit => tracksStock ? stockQty : 2147483647;
}
