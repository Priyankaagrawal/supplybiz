# T-197 - Customer Expenses

2026-12-14. READY_FOR_VERIFY, pending physical/manual review. The user corrected
Admin to Customer panel and chose delivered purchases as expenses, upcoming
orders separate, and outside-expense CRUD with amount/date/category/note.
ADR-044 records this narrow extension of deferred SR-01/Q-21. Other Money,
wallet/bank import/budget/income/payment features stay deferred.

## Delivered behavior

Dashboard and Profile link to Expenses in the existing Customer Orders branch.
Choose a month and source, see total monthly expenses plus App orders,
Subscriptions and Outside expenses breakdown. Upcoming amount/list is separate.
Recorded order delivery dates define purchase months. These are purchase costs,
not proof of payment or Khata balance. Automatic delivered snapshots are read-only
and counted once by order ID, including all products/charges already in the
subscription order; plan estimates and payment/claim entries are never added again.
Upcoming is limited to existing current/future nonterminal orders in that month.

Outside entries have positive exact amount, calendar date, required custom
category and optional note. Edit uses the current version; Delete is confirmed.
Successful create/edit shows the saved entry in its own month/source. Manual
records never alter an order, subscription, vendor ledger or personal loan balance.
Forms retain fields across background refresh and remain scrollable at 200% text.
Pending requests persist encrypted body/key for safe replay after process loss.
Known acknowledgement is distinct from refresh failure, preventing another CREATE.

## Server and clients

New CustomerExpensesController/ExpensesService/DTOs expose owned monthly reads
and minimal versioned mutations through existing SessionGuard/KhataAccess durable
idempotency. No Vendor/Admin expense access. SQL computes complete monthly totals,
independent of list pagination, using numeric/string amounts. Calendar boundaries
are explicit DATE strings. PATCH is a full replacement with version; app rows
cannot be edited/deleted. The table migration is additive and preserves old data.
Generated OpenAPI, Dart serializers/client and TypeScript client match the source.
No dependency added. Existing personal Khata is not repurposed as spending.

Subject export includes the new owned financial fields with free text excluded,
matching current policy. Personal account erasure deletes outside-expense records.
Ledger/payment/order policies and permissions are retained.

## Verification

Evidence under build/customer-expenses-20261214 unless another path is shown:

- 53 focused mobile tests PASS: mobile-verified.log. Includes six expense cases,
  Home, Profile and router/guard regressions. Expense checks cover monthly/source
  filters, pagination, exact amounts, create/edit/delete, known-save refresh
  failure, permission loss, lost-response recreation and exact key/body replay.
- Six final overlapping expense rechecks PASS: mobile-expenses-recheck.log.
  Both 320/840dp and 200% forms validate inputs/year zero and submit one create.
  The real router opens an app order and returns to Expenses without key errors.
- 21 native HTTP/PostgreSQL cases PASS: six expense and 15 privacy regressions.
  build/customer-flow-20261213/customer-expenses-20261214-privacy-results.json
  and matching tests.log. They prove delivered/subscription totals without double
  counting; month-start dates/today's upcoming boundary; source/page independence;
  cancelled/rejected/failed/other-month exclusion; exact amounts above 2^53;
  concurrent replay, versioned edits/soft delete/replay after deletion; ownership,
  role/auth denial, automatic-row immutability, input validation and subject-export
  minimization. Existing privacy export/account-erasure suites pass.
- API strict tsc output in api-dist; api-build.log PASS. Affected ESLint clean in
  api-lint-final.log. Prisma schema/client generation and audit DB migration PASS.
- Mobile analysis clean; generated Dart client analysis clean; installed Admin
  Next typegen/TypeScript consumer check PASS. No Admin UI implementation.
- Source preview: preview.png (synthetic data, native widgets/fonts); no screenshot
  baseline was created or refreshed.

Early failures are retained: wrong test logger import, a synthetic delivered
order's completed_at before created_at, initial test style/localization findings,
and a real SQL DATE versus timestamp issue that excluded today/month-start rows.
DATE bindings fixed the latter and native tests prove both boundaries. The router
regression checks its actual imperative route rather than the intentionally
unchanged browser URL. No test/lint/security rule was disabled.

## Runtime and rollout limits

Only supplybiz_phase2_audit_20261209_test was migrated/granted. Active app DB remains
unchanged. Prisma's Windows DLL was held by the previously started development API:
that verified process was briefly stopped for generation and restarted on its
unchanged compiled backend. Existing API readiness returned 200. No expense API,
new schema, worker or APK was deployed; no new tunnel started.

Before device use: back up the intended target, deploy migration
202612140001_customer_expenses, grant the existing runtime role access to the table,
regenerate matching Prisma, build/restart the matching API/worker, and package the
mobile source as a separate requested APK step. Preserve old data; no reset needed.
Physical Android/TalkBack, actual account/device journeys and manual PASS remain
pending. The previously built APK does not contain this screen.

## Main changed components

- apps/api/src/modules/expenses/{expenses.controller.ts,expenses.service.ts,expenses.dto.ts,expenses.postgres.spec.ts}
- apps/api/src/prisma/schema.prisma and migrations/202612140001_customer_expenses
- apps/api/src/app.module.ts; privacy/subject-snapshot.ts and personal-erasure.service.ts
- apps/mobile/lib/features/expenses/{expenses_controller.dart,expenses_page.dart}
- Customer Home/Profile entries and typed router source/generated output
- English ARB/localization outputs; contracts/openapi.yaml; generated Dart/TS clients
- apps/mobile/test/features/expenses
- ADR-044, scope, task log, API/data/screen specifications and changelog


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
