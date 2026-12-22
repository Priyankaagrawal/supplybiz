# T-199 Customer earnings and expenses

READY_FOR_VERIFY, 2026-12-15. User requests both directions in the existing screen,
an Earning/Expense add toggle, monthly earnings/expense/balance and card labels.
ADR-046 records the explicit scope extension and monthly balance meaning.

## Result

Earnings & Expenses uses the same authenticated Customer route from Home/Profile.
Add entry and Edit entry select Expense or Earning while retaining amount/date/
category/note, validation, pending-write recovery and versioned edit/delete. Edits
restore kind. Cards display a textual type chip (green earning, orange expense)
with an icon; app purchases always display Expense and stay read-only. Source
filters and month selection remain; Entries contains both kinds. Monthly earnings,
expenses and balance appear together, with upcoming costs separate. For example,
10,000 paise earnings minus 3,300 paise expenses gives 6,700 paise monthly balance.
Negative balances display exactly; no opening/carry-forward or wallet is implied.

Existing manual records/default creates remain EXPENSE. Legacy GET defaults to
expense rows; combined UI explicitly requests kind=ALL. Omitted PATCH kind retains
saved kind. Type changes are optimistic/versioned and the kind stays in the saved
idempotent request. Expense/dashboard totals exclude earnings. Server summaries
are independent of source/type/view/pagination; monthly values use the selected
month and database IST dates. Privacy export includes kind; erasure already removes
all private rows. No payment, Khata, order or subscription write rule changes.

## Checks and evidence

- 57 focused mobile Expenses/Home/Profile/router checks pass in
  build/customer-earnings-20261215/mobile-final.log. Includes 320/840dp at 200%,
  48dp toggle, both create kinds, edit restoration/conversion, card labels,
  durable earning retry after restart and private-state purge.
- Eight native PostgreSQL/HTTP cases pass in build/customer-flow-20261213/
  customer-earnings-20261215-results.json. Includes exact amounts beyond JS safe
  integer range, both balance signs, legacy defaults/edits, concurrent replay and
  changed-kind conflicts, version conflicts, owner/role controls, date/month/source/
  type/pagination totals, upcoming exclusion, deletion and minimized typed export.
- Strict API TypeScript build and changed-module ESLint pass. Mobile and generated
  Dart client analyses clean. OpenAPI/TS/Dart and serializers regenerated from
  owning sources. Prisma generation and isolated migration pass.
- Real-font synthetic render smoke passes; overview.png and editor.png in the
  task build folder were visually inspected. No screenshot baselines created.

Initial preview-only script duplicated a variable; fixed before render validation.
No test, lint, authorization or business rule was disabled.

## Rollout and preserved runtime

202612150001_customer_earning_kind is additive (default/check on existing table),
applied only to supplybiz_phase2_audit_20261209_test. Active supplybiz_test remains
on the earlier schema and compiled T-198 backend. To avoid Windows Prisma DLL locks
and selecting new columns from that unchanged database, its generated baseline
client was snapshotted under build/customer-earnings-20261215/prisma-baseline and
its existing startup wrapper pinned to that client before new codegen. Only the
identified API process was briefly restarted; active metadata updated. Baseline
Home/Expenses restricted-role reads and readiness pass; tunnel and existing APK
remain usable. No account/business records were changed for the preservation smoke.

When a later APK/backend update is requested: protect/verify a target backup, apply
the tested kind migration, build the current source and use its current generated
Prisma client (remove the preserved baseline pin for the new runtime), then package
against the approved tunnel. No new APK or active migration/deployment in this task.
Manual Android/device/TalkBack acceptance and user PASS remain pending; not DONE.


Authorized final APK follow-up (2026-12-15), READY_FOR_VERIFY: user requested
"built final apk" after T-199/T-200. Latest ARM64 dev/debug version 2003 includes
earnings/expense management and compact mobile UI. Reused the verified approved
Cloudflare URL, verified protected local DB backup, applied only earning-kind
migration with existing-row fingerprint preservation and runtime grants, and
started the current API/client without the former baseline pin. Build, archive/
artwork/feature/URL, signature/update certificate, manifest and alignment pass;
restricted-role combined-entry/monthly balance reads and public readiness/auth pass.
Size 62,289,009 bytes; SHA-256 04ec5f1fb6cce3dee92ee568aec1473ee3df6e434d43d68438afcbe9eec97a59.
No handset installation, manual PASS, production/store deployment or new worker.
Handoff: build/testing-20261215-final-cloudflare/README.md.
