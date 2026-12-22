# T-196 - Vendor approval navigation and Orders/Subscriptions tabs

2026-12-14. READY_FOR_VERIFY. Source changes only; existing working-tree changes
from previous tasks were retained. No APK rebuilt, database/schema/API changed,
runtime deployment, dependency installation or manual/device acceptance.

## Root causes

The user's exact Navigator error was reproduced with the real router and a
synthetic, fully onboarded Vendor: `!keyReservation.contains(key)` in navigator.dart.
From the retained Vendor shell, the old /vendor/subscriptions list was pushed as
a standalone route. Its View action then pushed a subscription detail inside the
Customer-management branch of a second Vendor StatefulShell. Those shells shared
Navigator page keys. This was a routing/key-ownership failure before approval,
not an API validation failure. Before evidence:
build/vendor-orders-20261214/navigation-before-configured.log.

The list now lives in the Orders shell. Canonical subscription details are
/vendor/orders/subscriptions/:id, registered ahead of the generic order :id route.
Typed go opens the existing shell; both old list/detail URLs redirect compatibly.
Notification/deep links resolve into Orders. Back keeps Subscriptions selected.
Typed router output was regenerated using the existing builder, not hand-edited.

Real rejection UI testing exposed another error: TextEditingController used after
being disposed while the dialog's reverse animation still displayed its field.
The action route now waits for DialogRoute.completed before disposing controllers.
Confirmations and the submitted version/reason/body/idempotency behavior remain.
This was also fixed rather than suppressing framework exceptions.

## Navigation and counts

- Orders and Subscriptions are actual tabs in the Vendor Orders branch. Independent
  lists, search, filters and scroll state stay mounted; inactive content is
  explicitly offstage. Current delivery and subscription-settings actions remain.
- Existing order status chips add counts fetched from owned list APIs with
  limit=1 and matching search/date. ALL, PENDING and CANCELLED use the server's
  exact totals/groupings; totals are not summed or inferred from the current page.
- Subscription tab and clickable status chips count the complete loaded owned
  list, including Pending approval, Active, Paused and terminal statuses. Counts
  refresh when the subscription controller refreshes after a decision.
- Counter failures do not block order detail/actions. Old totals are omitted and
  refresh feedback appears; authorization failures clear count values. Counts
  are account/role scoped and not persisted. Concurrent filter changes queue a
  new count read rather than publishing counts for the wrong query/date.
- Creation remains gated by the same server controls. Its embedded action is
  inside the scrollable content: pinning it below the tab left no list viewport
  at 320dp / 200% text in the existing responsive Vendor shell. Standalone form
  behavior, settings, deliveries, pagination and all subscription actions remain.

No order/payment/subscription business rule, endpoint or persistence changed.
Approval/rejection still requires existing plan/role permissions and online fresh
state, explicit confirmation, a required rejection reason, record version and
saved Idempotency-Key. Existing uncertain-write retry and expired-plan reducing
controls are retained.

## Checks and limits

- 64 focused host checks PASS: build/vendor-orders-20261214/focused-final.log.
  Covers Customer/Vendor orders and subscriptions plus router/deep-link guards;
  includes existing 500-row paging/search, offline/conflict/replay, settings,
  legacy customer navigation, and approval/large-text flows.
- New real-router tests open two-product pending details from the legacy list
  and legacy detail URL, approve/reject with one committed mutation, verify the
  saved state, endpoint, version/key and required rejection reason, and return
  to the tabs. Phone 390dp/100%, 320dp/200% rejection, tablet 840dp/200% approval.
- Final six flow/count rechecks also PASS: final-return-counts.log. These overlap
  the 64-check suite and additionally assert the Orders bottom branch stays selected,
  Back returns to the Subscriptions tab and Pending approval updates to zero.
- Counter checks prove server totals even without loaded order rows, Cancelled
  grouping, Pending grouping, search/date propagation and failed-read recovery.
  Tab checks at 320/840dp and 200% retain filters and correct count labels.
- 21 native PostgreSQL-backed subscription API cases PASS using the existing
  guarded isolated audit database runner. Evidence:
  build/customer-flow-20261213/vendor-approval-20261214-results.json and
  vendor-approval-20261214-tests.log. Includes real approval/rejection, ownership,
  version/idempotency and multi-product persistence; the active app DB was not
  used for test writes. No tests or security checks disabled.
- Mobile lib/test analysis: no issues (analysis-final.log in the task build folder).
  Router and English localization sources regenerated with installed tools.
- Initial failures are retained in the task build folder. They include the
  exact pre-fix assertion, an initially incomplete synthetic route setup, the
  synthetic HTTP 201 fixture correction, narrow-list viewport issue and real
  rejection controller lifetime error. Corrected source and focused suite pass.

Physical Android/TalkBack, real-account end-to-end confirmation and visual review
remain pending. This handoff does not mark the task DONE or certify an APK.

## Main files

- apps/mobile/lib/features/orders/vendor_order_management_page.dart (new)
- apps/mobile/lib/features/orders/orders_pages.dart
- apps/mobile/lib/features/subscriptions/vendor_subscriptions_pages.dart
- apps/mobile/lib/core/router/{routes.dart,routes.g.dart,app_router.dart,deep_links.dart}
- apps/mobile/lib/l10n/app_en.arb and regenerated English localization outputs
- apps/mobile/test/features/orders/{vendor_order_management_test.dart,order_routing_test.dart}
- apps/mobile/test/features/subscriptions/vendor_subscription_navigation_test.dart
- apps/mobile/test/core/router/deep_links_test.dart
- Screen specification, task log and changelog


Authorized APK/tunnel follow-up (2026-12-15), READY_FOR_VERIFY: the user requested
"create apk with tunnel" after T-198. Built the latest ARM64 dev/debug APK with
T-196 approval/navigation fixes, T-197 Expenses and T-198 reference dashboard.
Protected local test DB backup/catalog verified, only the tested expense-table
migration and runtime grants applied, matching API restarted, expired tunnel
replaced under prior explicit exposure approval. Build, ZIP/ABI/artwork/current URL,
manifest version 2002, signature/update certificate and 16KB alignment pass. Local
restricted-role Home/Expenses reads and final public readiness/auth checks pass.
62,278,253 bytes; SHA-256 8b070bdfdb167e30ea97b7e87f2495cc3a160d10291e7950b35b631fc4ea10f6.
No handset installation, manual PASS, production deployment or new worker.
Handoff: build/testing-20261215-dashboard-cloudflare/README.md.
