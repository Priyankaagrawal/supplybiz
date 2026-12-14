# T-194 - Customer Order and Subscription flow

2026-12-13. READY_FOR_VERIFY; source only. No APK generated/built/exported/packaged,
no installation, live migration, production deployment or manual/device PASS.
Authority: user's Customer Order & Subscription Flow request and confirmation
that the submission error was "globalkey used multiple times". ADR-043 records
the required multi-product extension; existing approval/financial rules remain.

## Root cause, reproduced before the fix

The save succeeded, then navigation failed. The old journey retained the Home
StatefulShell, pushed the subscription-plans route and a raw MaterialPageRoute
editor, then popped the editor and called router.push into another Customer
shell. The Navigator reserved the same page key twice and asserted
`!keyReservation.contains(key)`. This matched the user's GlobalKey report.

The regression first checks that the synthetic API committed exactly once, then
fails on the Navigator assertion. Evidence: `navigation-before.log`. The fix uses
`CustomerSubscriptionRoute(id).go(context)` to open the saved record in the
existing Orders branch. The final real-router test covers selection, changing
quantity, removal/reselection, Order/Subscription tab switching, confirmation,
exact submitted lines, the refreshed saved record and the resulting route.

The old backend was also strictly single-product: required productId/qty in the
DTO, one product on the subscription and one qty per revision, one product
reference, and one worker order item. A UI-only basket would either lose products
or fail validation. Those assumptions are now extended end to end, not hidden.

## UI and workflow changes

- Vendor profile, existing new-order entry and subscription-plans compatibility
  entry now share actual Order/Subscription tabs. Mounted drafts survive tab
  switching. Vendor photo/address, delivery charge/minimum, badges, holidays and
  product detail access remain; Vendor details is expandable. One-time selection
  keeps the existing single-vendor cart, product limits, server quote and payment
  path, with All/Milk/Water product filtering.
- Dashboard heart opens Favourite Vendors. Existing vendor hearts and favourite
  APIs persist mark/unmark across sessions; listing cards offer profile and Order.
  No product favourite is introduced.
- Subscription uses one CUSTOM entry per available product rather than repeated
  radio presets. Add/check products, change whole-pack quantities, remove/reselect
  lines and review the complete selection before one confirmation. Address,
  weekdays, dates, slot and payment preference are shared and shown in the review.
  Server MOQ/per-pack prices are used; estimates use exact paise.
- Schedule fields stay mounted when scrolling to long/200%-text summaries, so
  validation remains registered. A review dialog does not display an indefinite
  waiting spinner merely while awaiting confirmation. Returning from another
  Vendor restores that Vendor's fresh plans before enabling a retained draft.
- A confirmed save is tracked separately from cache/list refresh. Refresh failure
  cannot invite a second CREATE with a new key. Existing encrypted pending-body
  and permanent Idempotency-Key replay remain. Optional settlement-metadata
  outages keep cash available; role/auth errors still fail closed.
- Customer list/detail/edit represents all products and quantities. Vendor
  summaries show all lines, and an existing Vendor legacy quantity edit explicitly
  identifies the primary product and preserves the other lines. No unrelated
  Vendor UI/workflow is redesigned.

## API, persistence and generation

Endpoints are unchanged. Customer POST accepts either the legacy productId/qty
shape or `items: [{productId,qty}, ...]` with 1-50 distinct products from one
Vendor. The cap bounds one transaction; nested DTO validation rejects missing,
duplicate, foreign, fractional/zero, below-MOQ, mixed-shape and price-overflow
requests. Prices, customer link, vendor/role/plan/coverage and dates remain
server-derived or validated. The complete basket commits atomically with its
references, notices, idempotency response and generation schedule.

`subscription_revision_items` stores product/qty under each immutable revision,
with positive quantities and restricted product/revision FKs. Historical
revisions without child rows fall back to their original product/qty; existing
rows/financial tables are preserved. Product subscription references use the
expanded (subscription_id, product_id) key so every line has the existing deletion
guard. The migration contains no record deletion or historical backfill.

Read responses add compatible optional items with product name, quantity, current
per-pack paise and MOQ; legacy primary fields remain. PATCH can revise quantities
for the same product set; existing dates/version/cutoff rules still apply. Current
MOQ applies to actual changes, while approval/resume/non-quantity edits retain
previously agreed quantities. The generator uses the revision effective on the
delivery date, locks all products, totals all lines and milk quantities, and
creates ONE order with ONE existing delivery charge per subscription/date.

DTO/OpenAPI, Prisma and both Dart/TypeScript clients were regenerated from
source. Privacy export's explicit projection includes the new non-PII line data.
A fresh backend build also exposed a pre-existing Vendor delivery DTO-to-JSON
assignment issue: the identical timeSlot/cutoff fields are now projected to plain
objects. This changes no Vendor values/rules and passed the existing settings
suite. No dependency was added.

## Verification

| Check | Result / evidence under build/customer-flow-20261213 |
|---|---|
| Full mobile host regression | 407 passed: mobile-final.log |
| Final flow rechecks | 13 passed, overlapping the full suite plus the Vendor-return regression: mobile-final-recheck.log |
| Focused API/Pg/worker/catalog/privacy | 69 passed: api-final-results.json; all seven primary suites pass |
| Vendor favourite persistence/eligibility | 5 passed: favourites-results.json |
| Vendor settings compatibility | 8 passed: vendor-settings-results.json |
| Total distinct targeted API cases | 82, no failing assertions: combined-api-summary.json |
| Mobile and generated-client analysis | Clean; source-checks.json |
| Backend strict build / affected ESLint / Prisma validation | PASS; isolated output api-dist, api-lint.log |
| Generated TypeScript consumer | Admin Next typegen and tsc PASS using installed tools; no Admin design change |
| Existing APK preservation | SHA-256 unchanged: apk-preserved.json |

Real PostgreSQL cases prove all selected products/quantities are saved in one
subscription, listed/read with tenant isolation, and replayed without duplicates.
They verify immutable prior quantities, MOQ compatibility, legacy revisions,
invalid-basket rollback, exact-price overflow, one generated order with all lines,
one charge and combined milk capacity. Existing subscription, worker kill/restart,
product guards, privacy, Vendor settings and financial generation checks pass.
Mobile covers one-time ordering/payment regression, favourites, tab switching,
quantities/removal, saved listing, failure/retry, real-shell navigation and
320/840dp large-text setup/review (plus the existing full accessibility suite).

Failures were retained and resolved, not skipped: the first added native fixtures
needed the existing required milk subtype; one worker recovery timing check
failed under parallel CPU load and passed in the final isolated run with unchanged
deadlines. The extra Vendor settings suite initially could not load without its
private fixture operator URL, then passed all 8 cases once configured. Its initial
suite-load failure remains in api-final-results.json; the combined summary links
the successful dedicated rerun. No lint/test rule or baseline was disabled.

The pnpm launcher could not fetch/verify its requested historical version in this
environment. Existing local Next/typegen, TypeScript, Prisma, ESLint and generator
entrypoints ran the same checks directly; no signature check was overridden and
no new package was installed. No screenshot baseline was generated/refreshed.

## Deployment and manual checks still pending

Only the existing isolated audit test database was migrated and granted access
to the new table. The active app database was not migrated. Its running API was
kept on the original compiled backend with an isolated baseline Prisma client
while the new client/schema are reviewed. Current runtime metadata is in
build/tunnel-runtime/api-active.json; the preservation wrapper is
build/customer-flow-20261213/start-legacy-api.cjs. Existing local and approved
Cloudflare API readiness both returned 200. This is baseline availability,
not deployment of T-194 to that API.

Before serving the new source, back up the target DB, coordinate API/worker
maintenance, apply `202612130001_subscription_items`, regenerate the matching
Prisma client, grant the configured runtime role access to the new table, build
and restart API/worker normally with that matching source/client. Stop using the
baseline compatibility wrapper when deploying the new backend. Do not start a
new client against an unmigrated DB or run an old backend's primary-key metadata
against the changed reference key. No data reset is necessary.

Physical Android/TalkBack and connected handset journeys remain manual checks.
Verify both tabs, Favourite Vendors persistence, multi-product creation/list/edit,
Vendor approval, actual scheduled generation/delivery, pause/skip/cancel/cutoff,
validation and lost-response recovery. Existing providers/legal/KMS limitations
remain separate. APK generation is expressly prohibited for this request; any
later APK must be separately requested. No release or DONE claim is made.

## Changed files

- `apps/api/src/modules/catalog/catalog.service.ts`
- `apps/api/src/modules/privacy/subject-snapshot.ts`
- `apps/api/src/modules/subscriptions/subscription-generation.policy.spec.ts`
- `apps/api/src/modules/subscriptions/subscription-generation.postgres.spec.ts`
- `apps/api/src/modules/subscriptions/subscription-generation.service.ts`
- `apps/api/src/modules/subscriptions/subscription-policy.spec.ts`
- `apps/api/src/modules/subscriptions/subscription-policy.ts`
- `apps/api/src/modules/subscriptions/subscriptions.dto.ts`
- `apps/api/src/modules/subscriptions/subscriptions.postgres.spec.ts`
- `apps/api/src/modules/subscriptions/subscriptions.service.ts`
- `apps/api/src/modules/vendors/vendors.service.ts`
- `apps/api/src/prisma/migrations/202612130001_subscription_items/migration.sql`
- `apps/api/src/prisma/schema.prisma`
- `apps/mobile/lib/core/l10n/generated/app_localizations.dart`
- `apps/mobile/lib/core/l10n/generated/app_localizations_en.dart`
- `apps/mobile/lib/core/router/routes.dart`
- `apps/mobile/lib/features/checkout/new_order_page.dart`
- `apps/mobile/lib/features/discovery/discovery_page.dart`
- `apps/mobile/lib/features/discovery/vendor_page.dart`
- `apps/mobile/lib/features/home/home_page.dart`
- `apps/mobile/lib/features/subscriptions/customer_subscription_setup.dart`
- `apps/mobile/lib/features/subscriptions/customer_subscriptions_controller.dart`
- `apps/mobile/lib/features/subscriptions/customer_subscriptions_pages.dart`
- `apps/mobile/lib/features/subscriptions/vendor_subscriptions_pages.dart`
- `apps/mobile/lib/l10n/app_en.arb`
- `apps/mobile/test/features/discovery/discovery_test.dart`
- `apps/mobile/test/features/subscriptions/customer_subscription_navigation_test.dart`
- `apps/mobile/test/features/subscriptions/customer_subscriptions_test.dart`
- `apps/mobile/test/features/subscriptions/subscription_fixture.dart`
- `contracts/openapi.yaml`
- `docs/03-ux/SCREEN_SPECIFICATIONS.md`
- `docs/03-ux/UI_UX_GUIDELINES.md`
- `docs/04-architecture/API_SPECIFICATION.md`
- `docs/04-architecture/DATA_DESIGN.md`
- `docs/05-ai-development/ADR-043_MULTI_PRODUCT_SUBSCRIPTIONS.md`
- `docs/05-ai-development/DECISIONS.md`
- `docs/05-ai-development/TASKS.md`
- `docs/07-testing/T194_CUSTOMER_ORDER_SUBSCRIPTION_FLOW.md`
- `packages/api_client/README.md`
- `packages/api_client/doc/CustomerSubscriptionInput.md`
- `packages/api_client/doc/SubscriptionItemInput.md`
- `packages/api_client/doc/SubscriptionItemRecord.md`
- `packages/api_client/doc/SubscriptionPatch.md`
- `packages/api_client/doc/SubscriptionRecord.md`
- `packages/api_client/doc/VendorSubscriptionInput.md`
- `packages/api_client/lib/src/deserialize.dart`
- `packages/api_client/lib/src/model/customer_subscription_input.dart`
- `packages/api_client/lib/src/model/customer_subscription_input.g.dart`
- `packages/api_client/lib/src/model/subscription_item_input.dart`
- `packages/api_client/lib/src/model/subscription_item_input.g.dart`
- `packages/api_client/lib/src/model/subscription_item_record.dart`
- `packages/api_client/lib/src/model/subscription_item_record.g.dart`
- `packages/api_client/lib/src/model/subscription_patch.dart`
- `packages/api_client/lib/src/model/subscription_patch.g.dart`
- `packages/api_client/lib/src/model/subscription_record.dart`
- `packages/api_client/lib/src/model/subscription_record.g.dart`
- `packages/api_client/lib/src/model/vendor_subscription_input.dart`
- `packages/api_client/lib/src/model/vendor_subscription_input.g.dart`
- `packages/api_client/lib/supplybiz_api_client.dart`
- `packages/ts-client/src/generated/openapi.ts`
