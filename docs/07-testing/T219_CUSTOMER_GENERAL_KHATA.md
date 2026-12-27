# T-219 Customer General Khata reference

Status: READY_FOR_VERIFY, 2026-12-25. Manual Android/visual PASS pending.
The user explicitly approved balance filters and combined recent history.

The root customer Khata screen follows the supplied reference with the existing
orange customer frame, equal pastel summary cards, directional icons, compact
account avatars, right-aligned amounts, direction badges, search and outlined
Add New Khata. Real fonts/icons, accessible targets and responsive wrapping are
retained. Existing bottom navigation and all Details/edit/claim routes remain.
The list API supplies account types, not mobile numbers; no fake phone data.

## Approved functions

- All / Receivable / Payable pills use exact signed integer-paise balances.
  Zero balances appear in All. Counts intersect the selected account type and
  name search; summary totals remain the original global server values.
- All / Personal / Vendors filtering remains in the search field filter menu,
  with a selected-state icon and tooltip. It combines with balance/name filters.
- Recent Transactions previews three items across all owned accounts/all dates.
  View All expands the first 20; Load more fetches subsequent pages. Rows open
  existing account Details. Original per-account history/month controls remain.
- Personal GOT is positive/green Amount received; GAVE is negative/red Amount
  given. Vendor rows retain unsigned exact amounts with Ledger debit/credit labels
  and reversal indicators. They are not represented as verified cash receipts.
- Loading/error/retry/empty states are independent from ledger mutation state.
  Failed reads retain explicitly marked prior history, authorization failures
  clear it, and stale/disposed responses cannot restore old account data.

## API and preservation

`GET /api/v1/customer/khata/history?limit=20&offset=0` is a read-only owned feed.
It unions immutable linked Vendor ledger entries and non-deleted owned Personal
entries/contacts, with strict actor role/ownership checks, stable newest-date /
created-time / kind / ID ordering and a repeatable-read total/page. Pending claims
are excluded until confirmation creates a ledger row. No balance recalculation,
mutation API/validation/permission/route, schema or database migration changes.
OpenAPI, TypeScript and Dart clients/serializers were generated from API source.

AST evidence retains all financial mutation methods, validators and callbacks.
Only approved local filtering, history refresh and disposal/auth cleanup hooks
change existing controller methods. Protected-source changes are restricted to
owned Khata files, English labels and generated clients. Shared UI is unchanged.
No new dependency, customer live-data edit, running API/worker/tunnel replacement
or APK build. API implementation is compiled and exercised over real HTTP in the
isolated local PostgreSQL test environment; the existing installed APK is unchanged.

## Verification

- 27 mobile checks pass: six real responsive renders (320/390px at 100/200%,
  840/1280px), real filter/create/history expansion/load-more interactions, four
  controller cases for intersecting filters/paging/offline/auth/response races,
  and fifteen existing ledger/claim/CRUD/idempotency/month/validation checks.
- 19 real HTTP/PostgreSQL Khata checks pass, including two new cases covering
  combined dates/exact large amounts/stable paging/deletions/foreign ownership/
  role/validation and pending-claim exclusion/confirmed credits/reversal retention.
- Mobile static analysis, API typecheck/lint/build and preservation/scope checks
  pass. Test data is synthetic and isolated; manual Android PASS remains pending.

Actual render gallery: `build/t219-general-khata/review.html`.
Final logs/proof: `build/t219-general-khata/extension/` (`mobile.log`, `native.log`,
`analysis.log`, `types.log`, `lint.log`, `build.log`, `preservation.json`, `changed.json`).

Manual review: compare the reference, exercise all three balance filters and the
type menu with search, expand/page history, open each account type, inspect large
text, retry offline, and verify existing edits/deletes/payment claims on Android.
Do not mark DONE until explicit manual PASS.

## Requested APK handoff

APK 2031 now packages this implementation. Local development API updated after
staged readiness/authentication checks to support the approved history endpoint;
existing healthy Cloudflare tunnel, worker and database retained without migration.
Build/package/signature/update/16KB/artwork/source-stability and final runtime
checks pass. Handoff: `build/testing-20261225-khata-v2031/README.md`.
Manual Android/visual PASS remains pending.
