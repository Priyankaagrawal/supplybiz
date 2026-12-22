# T-202 Customer subscription navigation and delivery generation

READY_FOR_VERIFY, 2026-12-15. User reported an active subscription card crash and
no deliveries for the selected Thursday. No manual handset PASS is claimed.

## Root causes and changes

The standalone `/customer/subscriptions` list was pushed above the Customer shell.
Its detail push created another shell using the same Navigator page keys. The
actual router regression reproduced `!keyReservation.contains(key)` before the
fix. List and details now belong to the Customer Orders branch at
`/customer/orders/subscriptions` and `/:id`; the old list URL redirects, existing
detail URLs remain valid, and typed `go` keeps one shell. The subscriptions route
precedes the generic order `:id` route.

A cold direct detail link also mounted the parent list and detail together. The
controller's busy guard discarded the second read. Serialize list/detail loads
and follow with the requested selection, while preserving auth failures,
disposal, saved state and mutation/idempotency behavior. A regression reproduced
the missing selection before this change. Display the existing API effective date
beside the status using existing localized text.

The matching active record starts on 14 December, with approval effective on
16 December. Its selected weekdays include Tuesday, Thursday, Friday and Sunday.
The first eligible date is Thursday, 17 December; its generation is due Wednesday,
16 December at 22:00 IST (16:30 UTC). No order should exist on Tuesday the 15th or
Wednesday the 16th. A second matching subscription is still pending approval.
No customer/vendor names, contact details or real identifiers are recorded here.

The API-only development runtime had no worker. Restore subscription-only
background processing using the existing scheduler, consumers, due checks, leases
and retry rules. Process only `SUBSCRIPTION_GENERATION_SCAN/BATCH` events, leaving
unrelated outbox consumers/cleanup inactive. Catch-up scans for the 14th/15th
complete; the 16th remains queued for its normal due time. The named subscription
has no early orders. Do not change its start, weekdays, approval or prices.
The empty Deliveries view explains the existing 22:00 generation rule and checking
delivery/effective dates; the explanation is absent for merely empty filters.

## Verification

- 80 focused mobile subscription/order/router/delivery tests PASS. Actual-router
  cases cover Orders-to-list-to-detail, legacy list and cold detail, at 390dp/100%,
  320dp/200% and 840dp/200%. Check single navigation, detail API GET, selected ID,
  back navigation, no assertion and no overflow. Existing mutation tests remain
  included. Mobile analysis: no issues.
- 15 native subscription generation policy/PostgreSQL tests PASS in a new local
  synthetic `supplybiz_subscription_20261215_test` database with restricted runtime
  grants. Covers calendar eligibility, batches, leases, actual process death,
  duplicate prevention, exclusions, basket generation and both roles' order reads.
  New policy regression mirrors the reported approval/Thursday dates with fake
  data and verifies the exact generation due time.
- Initial run against the retained audit database: 13 PASS, two FAIL. A rolled-back
  diagnostic traced the future-date scan to a retained subscription without any
  revisions (`retireReferences`, undefined status); its subprocess lease wait also
  timed out. No business source guards or tests were weakened. The clean isolated
  run passes both cases unchanged. Active application data was never reset.
- ARM64 dev/debug APK version 2004 builds; ZIP CRC, bundled artwork/current feature
  and route markers, current HTTPS API URL, update signing certificate, signature
  v2, manifest and 16KB alignment PASS. Local/public readiness 200; unauthenticated
  subscription/delivery reads 401. Worker heartbeat fresh.

Ignored evidence: `build/subscription-delivery-fix-20261215/` (before/final mobile
logs, router codegen, clean native logs/results, rolled-back diagnostics,
read-only schedule inspection and worker metadata),
`build/testing-20261215-subscription-fix-cloudflare/` (APK and verification).
Existing failing-audit logs remain in `build/customer-flow-20261213/`.

## APK/runtime handoff

`build/testing-20261215-subscription-fix-cloudflare/SupplyBiz-subscription-fix-dev-arm64-debug.apk`
is 62,289,205 bytes. SHA-256:
`4a5e89cdba40c449d3110562972b5d156798600dd4059a1465ab5d5f0c804fc7`.
Includes T-201 compact filter menus and the preceding earnings/expense/dashboard
work. Same development signing identity; versionCode rises from 2003 to 2004.

Keep this computer, API, Cloudflare tunnel and subscription worker running. The
development runner and PID metadata are in the evidence folder and
`build/tunnel-runtime/subscription-worker-active.json`; API/tunnel metadata remain
beside it. The temporary URL changing requires another APK/configuration. No new
schema/API contract, active business-data edit, production/store release or
handset installation. Existing business generation rules remain unchanged.

Manual checks pending: install the APK as an update; open the active Customer
subscription and return to Orders; inspect effective date and Thursday calendar;
after Wednesday 16 December 22:00 IST, verify Thursday's generated order appears
once for Customer and Vendor, with its original products and prices. Verify the
delivery date filter points to Thursday. Manual review is required before DONE.
