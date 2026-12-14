// S-C-06 / T-194: vendor profile, one-time orders and subscription share two tabs.
import 'package:flutter/widgets.dart';
import '../checkout/new_order_page.dart';

class CustomerVendorPage extends StatelessWidget {
  const CustomerVendorPage({required this.id, super.key});
  final String id;
  @override
  Widget build(BuildContext context) =>
      NewOrderPage(id: id, showVendorDetails: true);
}
