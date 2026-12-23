# T-213 Vendor order confirmation navigation and Customer visibility

READY_FOR_VERIFY; client/Android manual PASS pending.
Evidence: build/t213-vendor-order-errors and build/testing-20261223-orders-v2023.

## Account diagnosis

Authorized reads of the user-supplied Vendor and Customer show one saved NEW
order for this exact linked customer, scheduled for today. OrdersService and
HomeService both return it (one owned order and one today's delivery). Audit
provenance identifies it as customer-side placement, not a completed vendor
on-behalf placement. No matching on-behalf creation was found. Do not confuse
these flows or claim a failed vendor order was repaired in the database.

Only redacted aliases/counts are recorded in reports. No account link, order,
status, delivery date, payment, credential or plan was changed. No real order
was re-submitted or accepted by the agent.

## Reproduced red-screen root cause

Vendor Dashboard opens its filtered Orders drill-down as a root-level route above
the existing Vendor shell. The order-card action then used push() to enter an
Orders-shell detail route. This pushed a second instance of the same shell/page
keys: navigator.dart line 4029 assertion !keyReservation.contains(key), before
VendorOrderPage could load its details. The regression reproduces this precise
assertion before the fix (drilldown-before.log).

Change Vendor order-card detail links and Customer activity order links to go()
into the existing Orders shell, consistent with the previously corrected Vendor
creation receipt link. Same destinations, ownership, details, filters and order
mutations; no router graph/API change. Back returns to the Orders list. The
regression now opens the pending detail, accepts the order in the simulated
fixture, and returns to Orders without a Flutter exception.

## Customer visibility correction

Customer Orders loaded only on first mount or manual refresh, so a preserved
page could retain older data after app resume or returning to it. Reload on
foreground resume and route/branch visibility. Home already refreshed on resume;
also refresh its existing providers when returning to it. Preserve the selected
filter and controller serialization/retry behavior. No background polling.
Active-role and controller-identity guards prevent cross-role reads.

## Checks

- 40 focused mobile cases pass across Vendor creation/navigation, Customer orders
  and Home. The new drill-down regression fails on the original callback with
  the Navigator assertion and passes after the navigation change.
- Vendor creation confirms two selected products at 320 x 740 and 200% text,
  explicit in-flight quote/create responses, exactly one create, receipt, View
  order, acceptance and Back. Same-key retry/storage/price-error checks retained.
- New Customer regression starts empty, adds a simulated externally-created
  order, resumes to retrieve it, covers/pops the page to retrieve another, and
  verifies no extra requests after switching to Vendor. GET-only assertions pass.
- Session-aware filter tests retain all assertions; add a synthetic session to
  their isolated wrapper. Test import/lint corrections retained; checks not disabled.
- Mobile analysis clean; Android APK 2023 rebuilt from final navigation/refresh
  source. Archive/version/signature/update compatibility, embedded API URL and
  feature markers, artwork, 16KB alignment and API/worker checks recorded alongside.

No backend, contract, schema, permissions, linkage, financial or order-state rule
changes. Native business tests were not rerun for this UI-only change. Existing
API/tunnel/worker preserved. No phone installation or production deployment.

Manual client check: install final APK 2023, open Vendor Dashboard pending-order
list and the customer's activity order link, view/confirm the intended order,
then return to Customer Home/Orders or resume the app. Verify the saved order and
its latest status. If the client sees a different red screen, obtain its screenshot
or first error line and entry path; no claim of reproducing every unidentified
client failure is made.
