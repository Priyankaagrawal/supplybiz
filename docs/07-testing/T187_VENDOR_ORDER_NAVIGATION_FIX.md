# T-187 Vendor View order navigation fix

12 December 2026. User reported a red Flutter GlobalKey error and confirmed the
trigger: tapping **View order** after creating an order for a Customer.

The actual-router regression reproduced a Navigator page-key assertion when
the creation screen, pushed above the Vendor shell, pushed the Orders shell
again. The earlier widget test used a standalone fake detail route and missed
this failure. Replace this single navigation action with the typed route's
`go` method so the saved order opens in the existing Orders tab. The finished
creation screen is removed from the stack; Back returns to the Orders list.
Order creation, idempotency, status handling, APIs and database code are unchanged.

## Evidence

Tests use synthetic data and simulated HTTP with the actual application router;
they do not create or update any real account's orders.

| Check | Expected / actual | Result |
|---|---|---|
| Before fix, create > View order with Vendor shell below | Navigator page-key assertion reproduced; detail did not appear | Reproduced failure |
| After fix, create > View order | Exactly the saved order's route and actual detail screen appear, no Flutter exception | PASS |
| Back from saved order | Orders list appears; completed creation form is absent; one order submission total | PASS |
| Normal Orders list > detail > Accept > Back | ACCEPTED, one mutation, no Flutter exception, returns to list | PASS |
| Dashboard order shortcut > detail > Accept > Back | Same expected result through actual router | PASS |
| Existing order retry, recovery and routing checks | Existing behavior retained | PASS: 20 tests across four affected suites |

Source tests: `apps/mobile/test/features/customers/vendor_order_test.dart` now
uses the real shell/router and verifies the saved order and Back path;
`apps/mobile/test/features/orders/order_routing_test.dart` adds both order entry
paths. Final on-behalf recheck, analysis/build and APK verification evidence is
kept in `build/order-confirmation-20261212/`.

Updated APK: `build/testing-20261212/SupplyBiz-debug-order-view-fix.apk`.
Android build, ZIP/universal-ABI/embedded API URL, changed application kernel,
signature and update-certificate checks pass. The existing public API readiness
endpoint returns 200. Install over the previous testing app; no uninstall or
data clearing is required. The per-slot cutoff changes remain included.

The fix is ready for manual verification after installing the updated APK.
Physical-handset confirmation remains pending; no production deployment,
full-app regression or manual PASS is claimed. Do not repeatedly submit an order
after a navigation error: the existing order may already have been created.
