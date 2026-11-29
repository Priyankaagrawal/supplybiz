// T-178: real host readiness plus native encrypted retry rehearsals.
// Checkout, delivery and POS HTTP adapters remain synthetic; not manual UAT PASS.
import 'baseline_test.dart' as baseline;
import 'checkout_test.dart' as checkout;
import 'deliveries_test.dart' as deliveries;
import 'sales_test.dart' as sales;

void main() {
  baseline.main();
  checkout.main();
  deliveries.main();
  sales.main();
}
