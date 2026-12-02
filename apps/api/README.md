# Supply Biz API

## T-014 SMSGatewayHub and fixed development OTP (2026-12-02)

The local ignored `.env` now uses `NODE_ENV=development` and
`OTP_DELIVERY_MODE=development`: request an OTP normally, then enter **123456**.
No SMS is sent in this mode. The request still creates a purpose-bound HMAC
challenge in PostgreSQL with the existing expiry, cooldown, rate/attempt limits
and single-use consumption. Login and account deletion still require six digits;
no mobile validation change or code returned in the API response.

| Mode | Environment | Behavior |
|---|---|---|
| `disabled` | Any | Unavailable; default example setting |
| `console` | Development/test only | Random code simulation, no SMS or OTP logs |
| `development` | Development only | Fixed `123456`, no SMS |
| `smsgatewayhub` | Staging/production only | Random six-digit code sent through SMSGatewayHub |

To configure production, set `NODE_ENV=production`,
`OTP_DELIVERY_MODE=smsgatewayhub`, and the required existing production signing,
storage/database and persistent private `OTP_HMAC_PEPPER` settings. Fill these
private environment fields (never commit their values):

```dotenv
SMSGATEWAYHUB_API_URL=https://www.smsgatewayhub.com/api/mt/SendSMS
SMSGATEWAYHUB_API_KEY=
SMSGATEWAYHUB_SENDER_ID=
SMSGATEWAYHUB_ENTITY_ID=
SMSGATEWAYHUB_DLT_TEMPLATE_ID=
SMSGATEWAYHUB_OTP_TEMPLATE=""
SMSGATEWAYHUB_CHANNEL=2
SMSGATEWAYHUB_DCS=0
SMSGATEWAYHUB_FLASH_SMS=0
SMSGATEWAYHUB_ROUTE=1
```

Use the account's approved six-letter sender/header, numeric DLT IDs and assigned
route. Template text must exactly match DLT approval, replacing its OTP variable
position with `{otp}`. Optional `{appHash}` is inserted only when explicitly in
that registered template and supplied by the request; otherwise no hash is
appended. A registered hash placeholder without a valid request hash fails closed.
Panel login/password are not used by the API. Provider documentation:
[SMS API with API Key](https://www.smsgatewayhub.com/http-api-key).

The adapter uses a ten-second, no-redirect HTTPS form POST to the fixed official
endpoint, never a URL containing credentials/message/recipient. It bounds response
size to 64 KiB, accepts only a successful job and matching single-recipient message
acknowledgement, and does not automatically retry sends. Provider acceptance does
not prove handset delivery. HTTP/network/timeout/malformed/rejected responses use
the existing generic 503 and discard the pending challenge before verification;
no fallback to the dev code or raw provider errors. WhatsApp remains unavailable.

Executed checks from `apps/api`:

```powershell
.\node_modules\.bin\jest.cmd --runInBand --runTestsByPath src/modules/auth/otp.providers.spec.ts src/modules/auth/otp.service.spec.ts src/modules/auth/otp.http.spec.ts src/modules/auth/sessions.http.spec.ts
.\node_modules\.bin\jest.cmd --runInBand --runTestsByPath src/modules/auth/otp.postgres.spec.ts -t 'T-014 fixed development'
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
```

The second command ran with `ABUSE_TEST_DATABASE_URL` derived privately from the
local URL with its database changed to the existing `supplybiz_service_area_test`,
`NODE_ENV=test` and `OTP_DELIVERY_MODE=console`; only the named case ran. It removes
its own synthetic challenge/budget keys and closes both clients. Thirty-three
focused checks plus one native PostgreSQL case PASS. Focused ESLint for changed
config/auth files PASS. OpenAPI generation, installed openapi-typescript and Dart
generator 7.26.0 followed by project normalization/formatting PASS; only the OTP
operation summary changed, no request/response schema. Standalone generated TS
typecheck and regenerated Dart auth-client analysis PASS. No dependency, migration,
application database or iOS change. No mobile business code remains changed.

Manual verification:

1. Start the dev API normally; request an OTP, enter `123456`, then confirm a new
   verification attempt with a fresh idempotency key cannot reuse the challenge.
2. Confirm wrong codes, cooldown and expiry retain the documented errors and that
   deletion requires its separate OTP request. No OTP/recipient/key appears in logs.
3. On the agreed staging/production host, fill approved provider values and use
   `smsgatewayhub` mode. Request SMS for an authorized test handset, confirm actual
   delivery and login with the received random code. Do not use the fixed dev code.
4. Confirm invalid credentials/template/provider outage returns generic unavailable
   errors and never activates a challenge; reject `development` mode outside dev.

Live SMS/handset acceptance is NOT_RUN: configuration is awaiting the private
approved account/DLT values. Manual PASS, G0 and WhatsApp provider/template remain
pending; T-014 stays IN_PROGRESS. This is not a completed OTP-provider gate.

## T-173 security (2026-11-27): READY_FOR_VERIFY

Patch Node dependency advisories, migrate Zod record schemas and constrain API
correlation to UUIDs. Final audit: 0 high/critical, 3 production / 5 total moderate
findings remain open. Forty-one API, seven admin and 28 mobile focused cases pass;
API/admin static checks and builds pass. Canonical frozen-install verification and full
release scanners remain NOT_RUN. See [findings, commands and four manual checks](../../docs/07-testing/T173_SECURITY_REVIEW.md).

## T-171 representative API load (2026-11-27): READY_FOR_VERIFY

Adds a bounded native HTTP/PostgreSQL diagnostic harness and four measurement/
safety unit cases. No application query/index tuning was justified: the observed
burst is within NFR-003's latency budgets. This is **not production-capacity or
NFR-005 target-scale acceptance**; the broader scale campaign is DEFERRED by SR-06.

Three authenticated workers each execute 30 requests: catalog/customer pages and
idempotent stock adjustments. Each worker owns a separate synthetic vendor with
200 products and 100 customers (600/300 total). Warm-up checks actual totals/page
sizes before timing. Real auth/roles, plans, validation, PostgreSQL transactions,
stock movements, idempotency and the DB-backed HTTP limiter remain active. JWTs
and audited plan grants are direct test fixtures; OTP/provider throughput is not
measured. OTP delivery/FCM are disabled; no real contacts or payments are involved.

| Final measured burst | Count | p95 | Budget | Errors |
|---|---:|---:|---:|---:|
| Authenticated reads | 60 | 37.35 ms | 500 ms | 0 |
| Stock-adjustment writes | 30 | 45.13 ms | 800 ms | 0 |

The 90-request burst lasted 840.67 ms. This short sample is not a sustained RPS,
soak, real-network, financial/order workload or full production dataset claim.
The generator shares the Nest/Jest process. Observed host: Windows x64, i7-9750H,
12 logical CPUs, ~16 GiB RAM, Node 23.11.0 and PostgreSQL 18.3; these differ from
canonical Node 22/CI PostgreSQL 16. Repeat on the agreed host/runtime before
capacity acceptance. The earlier run (34.57/58.98 ms read/write p95) is preserved
as `build/t171-load-first.json`; no optimization or speedup is claimed between runs.

Outside measured samples, checks confirm ten movements and stock 110 per hot
product, two concurrent retries of the final key without another increment, and
404 for another tenant's product. A separate 88-request exhaustion probe reaches
429 with the unchanged 120 requests/60 seconds policy. Expected denial/throttling
responses are not mixed into the successful workload's latency population.
Unexpected measured status codes remain counted as errors; missing/invalid
samples cannot pass. Raw response bodies, tokens, connection URLs, mobiles,
fixture IDs, hostnames and private paths are absent from the aggregate report.

The harness accepts only loopback `supplybiz_service_area_test`, the existing
documented isolated test DB. Normal app credentials could not create a new DB;
no role changes, admin credentials, schema migrations or resets were used.
Fixtures are uniquely scoped and retained for inspection; their category is
hidden on cleanup. Existing rows and immutable history are preserved. A UUID
upload directory under `~/SupplyBizT171` is created with the real private Windows
ACL checks, then removed through a validated direct-child cleanup path. The
60-second HTTP deadline, app/DB shutdown and environment restoration bound the
run; old reports are invalidated before a new attempt. API/server/worker services
started elsewhere are preserved.

Executed from `apps/api` (credentials stay in the child environment):

```powershell
$dbLine = Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl = [UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path = '/supplybiz_service_area_test'
$env:NATIVE_TEST_DATABASE_URL = $taskUrl.Uri.AbsoluteUri
$env:DATABASE_URL = $env:NATIVE_TEST_DATABASE_URL
$env:NODE_ENV = 'test'
$env:OTP_DELIVERY_MODE = 'disabled'
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=180000 --runTestsByPath test/api-load.postgres.spec.ts test/api-load.utils.spec.ts
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\eslint.cmd src test scripts jest.config.ts --max-warnings=0
```

**PASS:** 5 cases (4 safety/accounting + 1 native HTTP/DB scenario), API
typecheck/build/lint and root `git diff --check`. No new dependency, API contract,
app behavior, bypassed controls or mobile changes. Final numeric report:
`build/t171-load.json`; production acceptance explicitly `NOT_RUN`.

Manual verification before finalization:

1. Confirm the profile/host is representative of approved capacity; record the
   canonical-runtime/staging comparison separately, not as already executed.
2. Wait at least the configured rate-limit window (60 s here), then repeat the
   exact isolated-DB command; inspect all 90 samples, status counts and p95.
3. Inspect synthetic fixture stock/movement counts, concurrent replay, cross-tenant
   denial and the separate 429 result; verify existing fixtures remain intact.
4. Confirm local private storage/test HTTP processes are cleaned up; record manual
   PASS and gate evidence separately. G4/G6, production capacity and broad campaigns
   remain pending/deferred as applicable.

## T-018 safe unhandled diagnostics (2026-11-24): READY_FOR_VERIFY

The central Problem Details filter logs API_UNHANDLED_EXCEPTION through existing
Pino with only UUID-shaped request ID, allowlisted NODE_ENV and hexadecimal BUILD_SHA
(otherwise unavailable). It never logs exception/stack, request URL/body/headers or
arbitrary stringification. Generic 500 and typed HTTP/validation responses remain.
This is not an exhaustive log audit. No endpoint/contract/schema/dependency or DB
change. Mobile local diagnostics/four manual steps are in [its handoff](../mobile/README.md).

Executed in `apps/api` (all passed):
```powershell
.\node_modules\.bin\jest.cmd --runInBand src/common/problem-details.diagnostics.spec.ts
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\eslint.cmd src/common/problem-details.filter.ts src/common/problem-details.diagnostics.spec.ts src/bootstrap.ts --max-warnings=0
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
```
Three real loopback HTTP cases use a test-only controller/captured logger: generic
500/redaction, opaque exceptions/hostile header/build values and unchanged typed
validation. No DB/live provider involved; the test application closes. No diagnostic
fixture route is registered in AppModule. Manual PASS/G5 remain pending; remote
crash capture is unavailable. Basic business-specific logging remains unchanged.

## T-161 administrative privacy (2026-11-24): READY_FOR_VERIFY

SUPER_ADMIN `/admin/data-requests` queue, versioned legal holds and owner-bound
24-hour structured subject exports; current authorization/CSRF, safe durable replay,
exact paise and no cached export content. Worker honors holds and expires personal
financial annotations after eight completed IST fiscal years and audit data after
three years, preserving balances, replay IDs and necessary proof tombstones.
Nine additive/guard migrations and operator-only `tools/privacy-grants.sql` were
applied only to local `supplybiz_service_area_test`. Runtime receives narrow function
EXECUTE, no ordinary ledger UPDATE. Apply using an operator before coordinated
API/worker restart. Never use operator credentials as application credentials.
All 22 focused native/policy checks, API/admin checks/builds, codegen and generated
Dart analysis pass. Exact commands, operator setup and four manual steps are in
[the admin T-161 handoff](../admin/README.md#t-161-privacy-requests-and-retention-2026-11-24-ready_for_verify).
Manual/browser/HTTPS/G4 remain pending; Q-30 stays TBD, backup/restore remains T-175.

## T-019 deletion/retention (2026-11-24): READY_FOR_VERIFY

GET/POST `/api/v1/me/deletion`, POST `/api/v1/me/deletion/otp`; SessionGuard,
server-owned target/mobile, purpose-bound single-use OTP and shared send budgets.
Confirmation atomically records the 30-day request/deadline, deactivates the whole
account, suspends its vendor, revokes all sessions/push tokens and audits safe
metadata. Exact positive receivables require acknowledgement; no balances change.
Revoked credentials cannot replay a success. Failed durable writes roll back
deactivation; OTP may be consumed, requiring a new code. No raw OTP is cached/logged.

The hourly worker processes bounded due personal-erasure batches on day 29, skips
HELD rows, and resumes ERASING file cleanup after failures. KYC erasure is narrowly
guarded; ordinary edits remain immutable. Profile/KYC/media identity is removed,
financial FKs/totals and legally retained counterparties' records remain. T-161
owns admin holds and long-term financial/audit expiry, T-175 backup expiry/restore.
Two additive migrations applied only to isolated test DB. Six native HTTP/worker
cases plus 16 OTP cases and 22 mobile cases pass across final focused runs;
API/mobile/client checks/builds and Android APK pass. Full commands, behavior,
four manual checks and remaining release limitations: mobile README T-019.

## T-162 admin accounts/platform CSV (2026-11-19): READY_FOR_VERIFY

`modules/admin-accounts` adds SUPER_ADMIN-only paginated GET/POST admin/admins and
PATCH admin/admins/:id (fixed role/status, expectedUpdatedAt, reason), plus
SUPER_ADMIN/FINANCE POST admin/reports/exports (PLATFORM_SUMMARY JSON envelope with
CSV content, filename and snapshotAt; admin BFF serves an attachment). Mandatory
TOTP, CSRF, live role checks, safe atomic audit/replay, Argon2id/HIBP policy,
self-change protection and session/challenge revocation apply. Existing schema
and 24-hour idempotency cache are reused; no migration. Request HMAC excludes raw
passwords from replay records; responses exclude hashes/secrets. Aggregate sales
remain exact text paise, manual grants never become plan revenue. Seven isolated
native security/runtime checks pass; API/admin checks/builds and regenerated Dart
analysis pass. Exact commands, scope and four manual steps: admin README T-162.
Live HIBP provisioning/browser/accessibility/HTTPS/manual PASS/G4 pending.

## T-126 owned profile (2026-11-19): READY_FOR_VERIFY

GET/PUT /api/v1/me/profile reads/edits the authenticated account's personal name,
optional unverified contact email and owned READY PROFILE media reference. Mobile,
roles, status, actor/owner and business/KYC identity are not editable here. PUT
requires Idempotency-Key and exact expectedUpdatedAt; user locking, active-account
check, monotonic timestamp, audit change-flags and replay commit together. Foreign/
wrong-purpose media returns 404; stale version 409 and mismatched retry body 422.
Both endpoints are no-store and existing auth/session semantics are unchanged.

No schema migration/dependency: existing users name/email/photo columns. Five
native HTTP/PostgreSQL ownership/validation/concurrency/replay/media/blocking/
recreation/rollback cases PASS on supplybiz_service_area_test only. Twenty-three
focused mobile checks, API build/typecheck/lint, shared-client admin typecheck,
mobile/Dart analysis and final Android APK pass. One path/two schemas generated;
all existing operations/schemas compared unchanged. Media fixtures validate
ownership metadata; actual native photo picker/upload/download journey NOT_RUN.
Full exact commands, four manual checks and limitations are in mobile README
T-126. Pending manual PASS/G4; iOS deferred. No main DB/KYC/financial/grant change.

## T-106 settings and re-verification (2026-11-19): READY_FOR_VERIFY

GET /vendor/settings/profile and PUT /vendor/settings/business|delivery use
owned active-vendor role, suspension guard, shared version, required key and
atomic audit/replay. Existing GET/PATCH /vendor/settings subscription semantics
remain unchanged. Delivery configuration validates exact bounded integer paise,
explicit IST slots/cutoff; old checkout snapshots stay unchanged. No checkout
credit/payment UPI publication is introduced.

PUT /vendor/kyc takes KycRevisionDto (existing submission fields plus required
expectedSubmissionId), encrypts new bank/PAN values and creates PENDING; business
name edits clone the last encrypted document/bank evidence into a new name snapshot.
ADR-034 pauses discovery until current review approval. One open MANUAL_REVIEW or
PENDING revision/vendor, expected submission checks, supersession and latest-only
review decisions prevent stale approval. Closed/superseded revisions and submitted
fields remain DB-immutable. Initial POST onboarding remains MANUAL_REVIEW; PENDING
edits use PUT. Admin queue/reviewer supports both open states and the new optional
businessName snapshot. Existing settings/KYC response additions are optional.

Both additive migrations applied ONLY to supplybiz_service_area_test; no main DB
migration/backfill/grant or financial mutation. Seven focused native settings
checks plus nine legacy KYC native checks pass across focused runs; mobile's
23 focused checks, API/admin checks/builds, mobile/client analysis and final
Android APK pass. An initial Windows ACL setup timeout was resolved using the
bounded --testTimeout=60000 rerun. Optional production admin smoke flag was not
enabled; browser/manual pending-review checks remain NOT_RUN. Full exact commands,
four manual steps, migration/rollback notes and limitations are in mobile README
T-106. Manual PASS/G4 pending; iOS deferred. No dependency change.

## T-158 CMS/config API (2026-11-19): READY_FOR_VERIFY

Admin GET /faqs, /legal, /legal/{type}, /config and PUT /faqs/{id},
/legal/{type}, /config use current cms.manage/config.manage permissions,
CSRF and required Idempotency-Key. Public GET /content/faqs?topic=&offset= and
/content/legal/{type}?version= expose published English plaintext and immutable
historical legal versions. Types are TERMS/PRIVACY. Config retains the existing
GET /config contract and force-update guard. All paths are under /api/v1.
Existing app_config namespaces store FAQ records, immutable legal versions/current
pointers and mobile policy. No migration/dependency or financial/grant change.
Live admin/session authorization is held through audit and replay; expected record
version/timestamp prevents stale overwrite. FAQ hide never deletes it. Old legal
versions cannot be republished/overwritten through these endpoints. Public reads
cache at most 60 seconds; private reads/writes are no-store. Body text stays out
of general audit snapshots (content hashes/publication metadata only).
Seven CMS native tests, four existing config checks, three admin security and six
mobile config checks pass, with API/admin builds/lint/typechecks and generated
Dart analysis. Seven paths/eight schemas added; existing definitions unchanged.
Full executed commands, four manual checks and limitations are in admin README
T-158. Test DB ONLY: supplybiz_service_area_test, prior mobile/current pointers
restored and task FAQ/legal records removed. Production Next test server closed.
Browser retry JavaScript/keyboard/200%/screen reader, hosted HTTPS, manual PASS/G4
pending; iOS deferred. T-107/T-126 own mobile CMS integration, including migration
from build-configured auth legal text; this task does not alter past consents.

## T-101 CSV report exports (2026-11-19): READY_FOR_VERIFY

`POST /api/v1/vendor/reports/exports` requires Idempotency-Key and
`{ from: YYYY-MM-DD, to: YYYY-MM-DD, format: CSV }`, returning `{ exportId }`.
`GET /vendor/reports/exports/:id` returns READY/EXPIRED, normalized dates, creation/
expiry instants, CSV format, byte size, SHA-256 checksum and nullable authenticated
`downloadPath`. `GET /vendor/reports/exports/:id/download` returns an attachment
with text/csv UTF-8, no-store and nosniff. No public URL/filesystem path is exposed.
All three routes, including replay, recheck held active vendor role, suspension,
ownership and current BUSINESS/PREMIUM ADVANCED_REPORTS. Downgrade/expiry denies
existing artifact access; foreign actor/vendor IDs return 404. PDF is rejected.

Generation is synchronous for bounded ranges: max 366 inclusive IST days, 10,000
complete product snapshot groups, 8 MiB UTF-8. Oversize export returns 413
REPORT_EXPORT_TOO_LARGE with no truncated/ready artifact; narrow the range.
Existing SQL selectors were extracted without changing their GET behavior. One
repeatable transaction obtains summary, daily/clipped weekly and complete product
tables, creates the artifact/replay key and a minimal USER REPORT_EXPORTED audit.
Advisory locks and bounded serialization/unique-conflict retries preserve one
artifact/audit for simultaneous identical requests. Changed input under the same
key returns 422 IDEMPOTENCY_MISMATCH. Download bytes remain unchanged after source
sales change or application recreation.

Migration `202611190002_report_exports` stores private derived CSV bytes, owner,
range, checksum/size and hashed key/body in PostgreSQL. Artifact/retry validity is
24 hours (the existing retry-cache window), not source financial retention policy.
Expired downloads immediately return 410; metadata reports EXPIRED/null path until
cleanup, then 404. The existing worker cleanup cycle removes expired derived rows
in bounded SKIP LOCKED batches; no financial source/audit retention is changed.
Q-20 remains unchanged. Migration applied **only to supplybiz_service_area_test**;
runtime environments must deploy it before export use. Old code can ignore the
additive table during app rollback; no source backfill/grant/dependency change.

CSV has a BOM, CRLF and a uniform eleven-column section table: metadata, summary,
daily/weekly totals and all product groups. Values are exact paise/pack/volume
strings, with units and report basis/as-of metadata. Current due/customer counts,
known/unknown milk, fees/discount/unitemized gap and net receipts retain T-100
semantics. All cells are quoted, internal quotes doubled, and formula-like text
after whitespace/control/BOM/full-width prefixes gets a protective tab inside the
quoted cell. Only validated decimal literals use numeric cells, including negative
receipt corrections. Text prefixes remain part of CSV data; spreadsheet behavior
varies. Import large value/quantity columns as text to preserve every digit.
Encoding references: [RFC 4180](https://www.rfc-editor.org/rfc/rfc4180) and
[OWASP CSV injection guidance](https://owasp.org/www-community/attacks/CSV_Injection).

Executed from `apps/api` (private URL derivation, isolated local test DB only):

```powershell
$baseLine=Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$exportUrl=[UriBuilder]::new(($baseLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$exportUrl.Path='/supplybiz_service_area_test'
$env:DATABASE_URL=$exportUrl.Uri.AbsoluteUri
$env:NATIVE_TEST_DATABASE_URL=$exportUrl.Uri.AbsoluteUri
$env:NODE_ENV='test'
$env:OTP_DELIVERY_MODE='disabled'
.\node_modules\.bin\prisma.cmd migrate deploy --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd generate --schema src/prisma/schema.prisma
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=90000 --runTestsByPath src/modules/reports/report-exports.postgres.spec.ts src/modules/reports/report-csv.spec.ts src/modules/reports/reports.postgres.spec.ts
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=90000 --runTestsByPath src/modules/reports/report-exports.postgres.spec.ts -t 'rechecks owner'
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\eslint.cmd src/modules/reports/*.ts test/fixtures/report-csv.ts src/app.module.ts src/worker.ts --max-warnings=0
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
node -r ts-node/register test/fixtures/contract-compare-t082.ts
```

Executed from root (`C:\flutter\bin` on PATH for generation):

```powershell
& 'C:/Program Files/Git/bin/bash.exe' tools/codegen.sh
.\apps\api\node_modules\.bin\tsc.cmd --noEmit --strict --skipLibCheck packages/ts-client/src/generated/openapi.ts
git diff --check
```

Executed from `apps/mobile` using the installed Flutter/Dart SDK:

```powershell
dart format test/core/network/report_exports_client_test.dart
flutter test --no-pub test/core/network/report_exports_client_test.dart
flutter analyze --no-pub test/core/network/report_exports_client_test.dart ../../packages/api_client/lib
```

Evidence: seven native export cases, four CSV exactness/safety/capacity unit cases,
eight existing native report regressions and one simulated generated-Dart binary
transport smoke pass (20 unique focused checks). Native export cases cover 52
product snapshot groups, UTF-8/control/quote/newline text, >JS-safe paise, hash/
size/headers, source changes, same-key concurrency, real application-context
recreation, mismatch, faults, ownership/current plan/role/suspension and TTL cleanup.
The first combined run passed 18/19 API cases; one test pre-created ephemeral HTTP
requests against a closing server. Its corrected focused rerun, with explicit
expired-plan assertions, passed. Typecheck/lint, API build/schema and TS/Dart
checks pass; initial parser-type/control-regex/test lint issues were corrected
without disabling safeguards. Semantic contract diff: three paths/three schemas
added, zero existing changes. Logs: `%TEMP%/supplybiz-t101-{focused,auth,codegen}.log`.
Nest test contexts/connections closed; no long-running service was started.

Manual verification (pending):
1. As a synthetic BUSINESS/PREMIUM vendor, create CSV for Today/week/month/custom
   ranges, inspect status and authenticated attachment headers/checksum/size; parse
   summary/daily-or-weekly/product sections and reconcile every numeric value with
   the report endpoints at generation time, including receipts/fees/unknown milk.
2. Import UTF-8 CSV using comma delimiter and text numeric columns in the intended
   spreadsheet app. Check quotes/newlines/Unicode/formula-prefix handling and exact
   large/negative values. There must be no PDF option or publicly readable path.
3. Replay/concurrently submit one key, recreate API context and download again.
   Verify one artifact/audit, unchanged bytes after new sales and mismatch rejection.
4. Check anonymous/customer/foreign/suspended/downgraded/expired-plan denial on all
   routes. At artifact expiry check EXPIRED/null path, download 410 and eventual
   cleanup 404; source orders/sales/ledger/audits must remain untouched.

Spreadsheet interoperability, Android share sheet/mobile UI (T-102), actual worker
cleanup timer/restart operational drill, manual PASS and G4 remain NOT_RUN/pending.
The cleanup method and API context recreation were tested, not a real OS-process
kill or live-provider action. No Android build needed for this API/client task;
iOS remains deferred.

## T-100 report tables (2026-11-19): READY_FOR_VERIFY

`GET /api/v1/vendor/reports/summary`, `/sales-daily`, `/products` implement
FR-090–093/095. All accept inclusive IST `from=YYYY-MM-DD&to=YYYY-MM-DD`; omit both
for database Today. Supply both or neither, max 366 inclusive days. Weekly/monthly/
custom UI presets translate to date pairs in T-102. Products accepts limit 1–50
(default 20), offset >=0. Reads derive vendor identity, recheck held/active role,
suspension and audited server plan, use repeatable snapshots and return no-store.
Summary uses existing READ_HISTORY policy: every assigned tier, plus valid expiry
history exception; no paid access before assignment. Daily/product tables require
active BUSINESS/PREMIUM ADVANCED_REPORTS, including after downgrade/expiry.

Summary: gross `totalSalesPaise` (delivered-order totals + POS totals on actual IST
completion/sale dates), scheduled-range `totalOrders`/`deliveredOrders`/
`cancelledOrders`, immutable `milkSoldLitres`/`milkSoldUnmeasuredLines`, net external
receipts `totalEarningsPaise`, current `pendingPaymentsPaise` and `activeCustomers`.
Report earnings are receipts, unlike T-030 dashboard lifetime recorded-sales
earnings. Ledger CREDIT roots PAYMENT/SALE/CLAIM and their reversal chains count
once by entry/value date; only walk-in POS paid amounts are added outside ledger.
Pending claims/opening credits are not receipts. Corrections can make period net
receipts negative. Current pending = sum of positive customer dues (including
archived/inactive balances), not netted against other customers' advances.

Daily table includes zero days through 62 days; longer ranges use Monday-based
weeks clipped to the requested edges. Product rows group immutable product ID/name/
pack snapshots and exact pack quantities; name/pack edits split groups. Page total
count and totalProductSalesPaise cover the whole range. Product sales exclude fees;
summary exposes productSalesPaise + deliveryChargesPaise - discountPaise +
unitemizedSalesPaise = totalSalesPaise. The gap discloses legacy missing/inconsistent
item subtotals. Money/packs/volume are exact strings, never JS floats.

Additive migration `202611190001_report_volume_snapshots` adds frozen milk volume/
known status to POS lines and known status to order lines. New POS/checkout/
generation writers set these fields from trusted product state. Positive legacy
order volume stays usable; unknown legacy zero-volume lines and sold milk units
without a volume conversion are disclosed, never reclassified using today's
catalog. No financial backfill, receipt rewrite, grant or dependency change.
**Applied only to isolated supplybiz_service_area_test.** Other runtime databases
must deploy the migration before running this build. Old code tolerates the added
defaulted columns; an application rollback can retain them without dropping history.
Existing sale APIs/contracts are unchanged. CSV export is T-101; mobile is T-102.

Executed PASS from `apps/api` (test URL privately derived; credentials never printed):

```powershell
$baseLine=Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$reportUrl=[UriBuilder]::new(($baseLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$reportUrl.Path='/supplybiz_service_area_test'
$env:DATABASE_URL=$reportUrl.Uri.AbsoluteUri
$env:NATIVE_TEST_DATABASE_URL=$reportUrl.Uri.AbsoluteUri
$env:NODE_ENV='test'
$env:OTP_DELIVERY_MODE='disabled'
.\node_modules\.bin\prisma.cmd migrate deploy --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd generate --schema src/prisma/schema.prisma
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=90000 --runTestsByPath src/modules/reports/reports.postgres.spec.ts
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=90000 --runTestsByPath src/modules/orders/orders.postgres.spec.ts -t 'snapshots exact milk pack volumes'
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=90000 --runTestsByPath src/modules/subscriptions/subscription-generation.postgres.spec.ts -t 'scheduler scans bounded pages to success'
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=90000 --runTestsByPath src/modules/reports/reports.postgres.spec.ts -t 'immutable POS/order'
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\eslint.cmd src/modules/reports/*.ts src/modules/sales/sales.service.ts src/modules/orders/orders.service.ts src/modules/orders/orders.postgres.spec.ts src/modules/subscriptions/subscription-generation.service.ts src/modules/subscriptions/subscription-generation.postgres.spec.ts src/app.module.ts --max-warnings=0
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
node -r ts-node/register test/fixtures/contract-compare-t082.ts
```

Executed from root with `C:\flutter\bin` on PATH for generation:

```powershell
& 'C:/Program Files/Git/bin/bash.exe' tools/codegen.sh
.\apps\api\node_modules\.bin\tsc.cmd --noEmit --strict --skipLibCheck packages/ts-client/src/generated/openapi.ts
git diff --check
```

Executed from `apps/mobile` with the installed Flutter/Dart SDK:

```powershell
dart format test/core/network/reports_client_test.dart
flutter test --no-pub test/core/network/reports_client_test.dart
flutter analyze --no-pub test/core/network/reports_client_test.dart ../../packages/api_client/lib
```

Evidence: eight native report cases PASS plus two targeted checkout/generation
snapshot regressions (other cases deliberately unselected); the added pagination
assertion was rechecked in one report case. Real POS replay, linked/walk-in payments,
claim confirmation, opening balances and reversal-of-reversal reconcile to SQL.
Order range/boundary inputs are stored fixtures, not a claimed complete delivery
UI journey. One simulated Dart transport smoke PASS covers signed huge receipts,
exact milk/packs, calendar ranges, typed weekly bucket and pagination. API build/
typecheck/lint/schema and TS/Dart checks PASS. Semantic diff: three new paths/five
schemas, zero changed existing. Initial lint unused import and transport enum
expectation were corrected; no check was weakened. Logs are under `%TEMP%` as
`supplybiz-t100-{reports,order,generation,pages,codegen}.log`. All task-started
Nest contexts/connections closed; no service/device was started for handoff.

Manual verification (pending):
1. With synthetic BASIC/STANDARD/BUSINESS/PREMIUM vendors, compare summary to stored
   sales/receipts/Khata; tables must deny BASIC/STANDARD, expired and unassigned
   access with PLAN_FEATURE_LOCKED. Verify suspension/role/tenant denials/no-store.
2. Mix delivered orders, paid/unpaid linked POS and walk-ins; record a payment and
   confirm/reject claims. Check gross versus net receipts without duplicate credits,
   same-key replay, archived dues and advances. Reverse a backdated receipt: its
   original period stays intact while correction period reflects the debit.
3. Compare Today/7-day/month/custom IST ranges and midnight boundaries, 62 versus
   63 days, zero buckets, clipped weeks, 366-day allowance and 367-day rejection.
   Sum table rows and reconcile fees/discount/gap to summary gross sales.
4. Sell milk, then rename/repack/change the catalog product. Product/milk snapshots
   must retain sold values; unknown legacy/non-volume lines must flag incomplete
   milk totals. Page product groups and verify stable global totals/exact amounts.

Manual PASS and G4 integrated reconciliation remain pending. CSV/T-102 UI, live
customer/vendor UI–API–DB journey and external providers NOT_RUN here; no Android
build/device check is applicable to this API/client task. iOS remains deferred.

## T-030 vendor dashboard (2026-11-19): READY_FOR_VERIFY

`GET /api/v1/vendor/dashboard?date=YYYY-MM-DD` returns a fresh, no-store,
repeatable PostgreSQL snapshot for the authenticated held/active vendor role.
Unknown selectors, suspended/blocked/switched-role identities are denied. This
basic read works before plan assignment/after expiry and grants no paid operation.
No cache service, migration, dependency, financial backfill or grant change.
Existing admin dashboard is unchanged. Mobile UI/cache/quick actions remain T-031.

Fields: database `serverTime`/current IST `businessDate`, selected `date`, nullable
`shopName`/`city`/`shopPhotoMediaId`, `verified`, `todayOrders`, `pendingOrders`,
`completedOrders`, `todaySalesPaise`, `totalEarningsPaise`, `milkStockLitres`,
`milkStockUnmeasuredProducts`, `activeCustomers`. Photo uses the existing authorized
media route. No private customer/vendor records or public photo URL are exposed.

Order counts use selected scheduled delivery date; total includes terminal rows,
pending means NEW/ACCEPTED/PREPARING/OUT_FOR_DELIVERY, completed means DELIVERED.
Sales use actual completion within half-open IST midnight bounds plus POS sale_date.
Lifetime earnings mean recorded gross delivered-order/POS totals including stored
charges, rather than receipts/profit. Payments, claims, ledger corrections and plan
assignments are not new sales. Discounts remain zero under existing active scope.
Customer/stock counts are current regardless of date. Only active non-deleted MILK
L/ML packs contribute litres; stocked G/KG/PCS products are counted separately so
T-031 can disclose unknown volume. Money/stock use exact decimal strings.

Executed PASS from `apps/api`:

```powershell
$dbLine=Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl=[UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path='/supplybiz_service_area_test'
$env:NATIVE_TEST_DATABASE_URL=$taskUrl.Uri.AbsoluteUri
$env:NODE_ENV='test'
$env:OTP_DELIVERY_MODE='disabled'
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=90000 --runTestsByPath src/modules/dashboard/vendor-dashboard.postgres.spec.ts
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\eslint.cmd src/modules/dashboard/vendor-dashboard.*.ts src/app.module.ts --max-warnings=0
node -r ts-node/register test/fixtures/contract-compare-t082.ts
```

Executed from root (`C:\flutter\bin` on PATH for generation):

```powershell
& 'C:/Program Files/Git/bin/bash.exe' tools/codegen.sh
.\apps\api\node_modules\.bin\tsc.cmd --noEmit --strict --skipLibCheck packages/ts-client/src/generated/openapi.ts
git diff --check
```

Executed from `apps/mobile` with `C:\flutter\bin\dart.bat` / `flutter.bat`:

```powershell
dart format test/core/network/vendor_dashboard_client_test.dart
flutter test --no-pub test/core/network/vendor_dashboard_client_test.dart
flutter analyze --no-pub test/core/network/vendor_dashboard_client_test.dart ../../packages/api_client/lib
```

Seven API checks PASS: six native HTTP/PostgreSQL cases plus redacted-failure
injection/recovery. They cover TC-030 (5 orders, 2 pending, 3 completed, sales ₹450),
IST boundaries, huge totals, exact current milk volume, active links, fresh header,
tenant/role/date denials and actual POS/payment/replay/expiry writes and reads.
Order fixtures are persisted synthetic rows, not a full delivery-writer journey.
The failure injection is not a real DB outage. One generated Dart transport smoke
PASS (simulated HTTP), exact large strings, nullable header and date query. API/TS
build/typecheck/lint and Dart analysis PASS. Semantic diff: one new path/one new
schema, zero changed existing. Initial fixture number/timestamp/discount constraints,
scale and blocked-status expectations were corrected without weakening safeguards.
An initial path-based edit command ran from the wrong directory and was corrected.
Logs: `%TEMP%/supplybiz-t030-focused.log` and `supplybiz-t030-codegen.log`.
All task-created Nest/DB test contexts closed; no long-running service started.

Manual verification (pending):
1. GET without date and with two dates. Match scheduled counts against stored
   orders; two NEW + three DELIVERED of ₹150 each must yield 5 / 2 / 3 / ₹450.
2. Complete a late order on a different IST date, make a POS sale and record payment.
   Check actual completion/sale-day totals/lifetime gross, midnight bounds and
   charges. Neither payment nor same-key POS replay adds sales again.
3. Change active L/ML stock/customer status; refresh a past date and today. Current
   counts must update on both. Check inactive/deleted/nonmilk exclusion and unknown
   volume disclosure for stocked G/KG/PCS milk products.
4. Check nullable header/photo/VERIFIED state, no-store, invalid date/forged vendorId
   rejection and anonymous/customer/suspended/blocked/switched-role denials. Confirm
   no foreign totals and continued basic reads at expiry.

Manual PASS and G4 integration/reconciliation remain pending. No implementation
blocker. Mobile screen/device/Android build not applicable to this API task; iOS
validation deferred. No live-provider delivery or module-gate PASS is claimed.

## T-081 vendor Khata financial controls (2026-11-18): READY_FOR_VERIFY

Added owned GET `/vendor/khata` and `/vendor/khata/collections`, POST
`/vendor/khata/{customerId}/opening` and
`/vendor/ledger-entries/{entryId}/reverse`. Account tabs/search/page preserve
global positive receivables; settled means zero and advances stay in All. Net
customer collections include payment/POS/confirmed-claim credits and their signed
corrections once; opening credits are not payments. The receipt-only T-071 API
is unchanged. Anonymous POS receipts remain outside customer Khata collections.

Public adjustments require an active KHATA entitlement under the existing expiry
default, owned source/customer, required note/reason and exact positive BIGINT
amounts. History and existing payment/claim settlement exceptions remain. Opening
dates are server-owned. The existing ledger append can participate in the outer
plan/ownership/replay transaction; no nested transaction or ungated write is added.
Immutable ledger/balance/audit guards and minimal permanent `{id}` acknowledgements
commit or roll back together. Existing-key replay remains available at expiry;
another key reversing the same original is a conflict. Originals remain visible.
Recursive source resolution handles reversal-of-reversal net payment totals and
immutable item summaries. No schema/migration/grant/backfill/dependency change.

Executed PASS (apps/api unless indicated):

```powershell
# Root: regenerate OpenAPI and TS/Dart clients from source.
& 'C:/Program Files/Git/bin/bash.exe' tools/codegen.sh
# Dedicated local test database only; never print the URL/credentials.
$dbLine=Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl=[UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path='/supplybiz_service_area_test'
$env:DATABASE_URL=$taskUrl.Uri.AbsoluteUri
$env:NATIVE_TEST_DATABASE_URL=$taskUrl.Uri.AbsoluteUri
$env:NODE_ENV='test'
$env:OTP_DELIVERY_MODE='disabled'
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=90000 --runTestsByPath src/modules/khata/khata.postgres.spec.ts src/modules/ledger/ledger.service.spec.ts
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\eslint.cmd src/modules/khata/vendor-khata.*.ts src/modules/khata/khata.controller.ts src/modules/khata/khata-read.service.ts src/modules/khata/khata.postgres.spec.ts src/modules/ledger/ledger.service.ts src/modules/ledger/ledger-roots.ts src/app.module.ts --max-warnings=0
node -r ts-node/register test/fixtures/contract-compare-t082.ts
# Root:
.\apps\api\node_modules\.bin\tsc.cmd --noEmit --strict --skipLibCheck packages/ts-client/src/generated/openapi.ts
git diff --check
```

23 checks PASS: seventeen native HTTP/PostgreSQL Khata cases (four new T-081,
thirteen existing customer/personal/claim regressions) and six ledger boundary
unit cases. Native coverage proves exact signed totals, filtering/page isolation,
concurrent opening/reversal replay, original preservation, foreign-role/source
denial, actual POS/payment/claim net receipts, correction chains, rollback after
the real append/audit, expiry flags/replay and suspension. Initial rollback fault
injection on the non-transaction Prisma delegate did not intercept the transaction;
it was corrected to fail after the actual append inside the transaction, and passes.
Native execution uses the existing Windows private-upload ACL context and existing
isolated runtime ledger grants. No main dev DB writes/migrations or financial
history cleanup. Application contexts close; synthetic test financial history stays.
Semantic contract comparison: four paths/seven schemas added, no existing changes.

25 mobile/client/router/notice checks and normal Android build pass; mobile HTTP
is simulated and distinct from native API/DB evidence. Manual financial journey,
actual Android storage/recreation/TalkBack/live FCM and G3 remain pending. Mobile
README has entry routes, exact commands, limitations and five manual steps.

## T-078 subscription monthly statement (2026-11-18): READY_FOR_VERIFY

GET `/customer/subscriptions/{id}/statement?month=YYYY-MM&limit=50&offset=0`
now supplies S-C-16 with accepted-link-owned delivered order snapshots, full-month
exact pack/amount totals and the shared T-082 vendor ledger. One repeatable-read
transaction preserves parity with the vendor reader, including payments/reversals
and month opening/closing versus current due. No standalone payment/claim is
allocated to a particular subscription. Existing source payment status is retained.
Historical reads remain available after expiry/suspension. No migration, financial
write, grants, dependency or service configuration changed. OpenAPI/TS/Dart were
regenerated from source; one path/two schemas added, existing semantics unchanged.

Executed PASS (apps/api unless specified):

```powershell
# Root: regenerate the contract and clients from source.
& 'C:/Program Files/Git/bin/bash.exe' tools/codegen.sh
# Set these only to the existing isolated local supplybiz_service_area_test URL;
# never print credentials. No main dev database migration or write was performed.
$dbLine=Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl=[UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path='/supplybiz_service_area_test'
$env:DATABASE_URL=$taskUrl.Uri.AbsoluteUri
$env:NATIVE_TEST_DATABASE_URL=$taskUrl.Uri.AbsoluteUri
$env:NODE_ENV='test'
$env:OTP_DELIVERY_MODE='disabled'
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=90000 --runTestsByPath src/modules/subscriptions/subscriptions.postgres.spec.ts -t 'T-078'
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\eslint.cmd src/modules/subscriptions/subscriptions.service.ts src/modules/subscriptions/subscriptions.controller.ts src/modules/subscriptions/subscriptions.dto.ts src/modules/subscriptions/subscriptions.postgres.spec.ts src/modules/khata/khata-read.service.ts --max-warnings=0
node -r ts-node/register test/fixtures/contract-compare-t082.ts
# Root:
.\apps\api\node_modules\.bin\tsc.cmd --noEmit --strict --skipLibCheck packages/ts-client/src/generated/openapi.ts
node --test tools/checks.spec.mjs
git diff --check
```

Two focused native HTTP/PostgreSQL cases PASS, eleven existing cases intentionally
unselected (not claimed as rerun): actual delivery transitions/stock/debit/payment,
multi-subscription filtering, paging, cancelled exclusion, exact full totals,
immutable renamed-product snapshots, vendor ledger parity, payment reversal,
role/accepted-link ownership, invalid month, no-store, empty history, expiry and
suspension. The first fixture attempted duplicate subscription/date orders; corrected
it to respect the existing generation uniqueness constraint. Windows private-upload
ACL initialization required the approved native execution context. Test synthetic
financial history is retained; application contexts close. Five runner guards PASS.

32 mobile/router/notice checks, generated client analysis and normal Android build
PASS; mobile HTTP is simulated and is distinct from this native DB evidence.
Device runtime/TalkBack/live FCM/integrated UI–API–DB and manual PASS/G3 are pending;
no connected Android device/emulator was available. iOS deferred. Five manual
verification steps and entry routes are in mobile README T-078.

## T-082 customer Khata handoff (2026-11-17): READY_FOR_VERIFY

User confirmation (2026-11-17): keep the separate optional payment UPI setting
for later use. An eligible account without a published payment UPI ID offers cash
only; new UPI claims return 422 `UPI_NOT_AVAILABLE`. Publishing enables UPI;
unpublishing restores cash only without invalidating existing pending claims.
The focused native FR-253 case covers both states and direct-request enforcement.
Clarification checks PASS: `jest --runInBand --testTimeout=90000
--runTestsByPath src/modules/khata/khata.postgres.spec.ts -t FR-253` (one native
case, twelve intentionally skipped), `tsc --noEmit`, and ESLint on the claim
service/spec. The sandbox run could not initialize the existing Windows private
upload ACL check; the approved native rerun passed against only the isolated test DB.

Customer summary/vendor entries, owned personal contact/entry CRUD and customer/
vendor claim decisions now expose the FR-250–253 contract. Accepted user linkage
grants vendor history; phone matching alone never does. Summary combines exact
vendor payables/advances and signed personal balances, with global totals distinct
from paginated/search/tab rows. Month views match vendor ledger entries, including
opening/closing/current due, source product snapshots and payment reversals.
Persisted source payment states are not invented allocations of general credits.

Personal GAVE/GOT records use positive exact paise and calendar strings; owner/
version guards, soft deletion, audit and minimal permanent replay support edits/
deletes without touching vendor ledgers. Typed clearMobile handles nullable contact
fields. A deleted contact hides its entries; no Money/insights scope was added.

Claims are unverified external CASH/UPI statements. Creation only writes PENDING/
notice/audit. Vendor confirmation rechecks current due and atomically posts one
CLAIM CREDIT, decision, notice/audit/replay; rejection never credits and requires a
reason. Current due is checked again after intervening payments. Terminal source
fields cannot change, and no duplicate payments-table receipt or bank/platform
transfer is fabricated. Historical expiry settlement stays allowed by ADR-029.

Payment addresses use a separate nullable vendor setting, unpublished by default;
KYC's verification-only UPI ID is never copied or disclosed. An explicit owned
PATCH publish=true request supplies the payment VPA; publish=false removes it.
Shared settings versions prevent lost updates. Linked settlement-options reads
return only the explicitly published address/business payee name and current
eligibility/limits. Cash remains available when eligible and UPI is unconfigured.
The user confirmed this optional-setting/cash-only default on 2026-11-17.
Android UPI launch/fallback UI remains T-083; later payment-settings UI is deferred.

Migration 202611170003_customer_khata adds personal tables, guarded claim source,
minimal immutable replay and optional payment UPI setting. Applied only to
supplybiz_service_area_test, with no ledger grants/backfill/dependency changes.
Migrate intended dev/staging before manual use; retain financial/claim/replay
history on app rollback. OpenAPI/TS/Dart regenerated; semantic comparison found
13 added paths/24 added schemas and zero changed existing paths/schemas.

Executed from apps/api (PowerShell):

```powershell
$dbLine=Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl=[UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path='/supplybiz_service_area_test'
$env:DATABASE_URL=$taskUrl.Uri.AbsoluteUri
$env:NATIVE_TEST_DATABASE_URL=$taskUrl.Uri.AbsoluteUri
$env:NODE_ENV='test'
$env:OTP_DELIVERY_MODE='disabled'
.\node_modules\.bin\prisma.cmd generate --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd migrate deploy --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=90000 --runTestsByPath src/modules/khata/khata.postgres.spec.ts
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\eslint.cmd src/modules/khata/*.ts src/app.module.ts src/modules/notifications/notification-events.ts test/fixtures/contract-compare-t082.ts --max-warnings=0
node -r ts-node/register test/fixtures/contract-compare-t082.ts
```

Executed from root, then apps/mobile:

```powershell
& 'C:/Program Files/Git/bin/bash.exe' tools/codegen.sh
.\apps\api\node_modules\.bin\tsc.cmd --noEmit --strict --skipLibCheck packages/ts-client/src/generated/openapi.ts
git diff --check
# apps/mobile:
dart format test/core/network/khata_client_test.dart
flutter analyze --no-pub ../../packages/api_client/lib test/core/network/khata_client_test.dart
flutter test --no-pub test/core/network/khata_client_test.dart
```

Results: 13/13 native HTTP/PostgreSQL cases and 2/2 generated-Dart transport smokes
pass, along with API build/typecheck/lint/schema, TS compile, Dart analysis and
contract comparison. Native checks cover exact mixed totals, immutable POS/reversal
month parity, phone-match denial, personal owner/version/deletion/replay, pending
claim no-money, duplicate/concurrent decisions, intervening payment, app-context
recreation, rollback after real credit/inbox insertion, expiry settlement and
explicit linked-only publication. The first fixture attempted a second accepted
account; the corrected test verifies the existing unique vendor/user guard and
advance-adjusted claim cap without weakening that constraint. API contexts close
and no new services/devices were left running; synthetic financial history is kept.

Client HTTP is simulated; native API/DB financial evidence is separate. Android
device/UPI/QR/OS-kill/live FCM checks are NOT_RUN for this API/client slice; T-081/
T-083 own those screens and TC-254. No mobile app source changed, so no APK/device
build was required. iOS is deferred. Manual PASS and G3 remain pending.

Manual verification (suggested, not yet executed):

1. Migrate the intended dev/staging DB and run the API. Use a customer with an
   accepted vendor link; compare monthly customer/vendor entries, exact totals,
   source snapshots and reversal handling. A matching phone without linkage must
   not reveal history. Check page/search/tab and current versus month closing due.
2. Create/edit/delete an owned personal GAVE/GOT entry and contact. Check signed
   receivable/payable changes, nullable mobile clear, version conflicts, foreign-ID
   denial and no changes to the vendor financial ledger.
3. Submit a positive cash/UPI claim <= current due; verify PENDING changes no money.
   As the owning vendor, confirm/reject with the current version; check one credit
   only for confirmation, a required rejection reason and owned inbox notices.
4. Retry the original key concurrently/after API recreation, and record another
   payment before confirming a pending claim. Check safe replay and current-due
   rejection; expired plans retain authorized settlement/history without new business.
5. Read settlement options with no configured UPI, then explicitly publish a separate
   vendor payment VPA and verify linked-only visibility; unpublish and check fallback.
   Test actual Android UPI launch/no-app QR/copy and the full UI/API/DB flow when
   T-083 is implemented, without treating return-from-UPI as payment verification.

T-082 now supplies the prerequisite contracts for T-078/T-081/T-083; their mobile
work and manual/module acceptance remain separate tasks.

## T-079 Quick Sale handoff (2026-11-17): READY_FOR_VERIFY

POST /vendor/sales now atomically records an owned counter sale; GET /vendor/sales
supports exact IST date/customer filters and bounded pagination, and GET
/vendor/sales/{id} returns the owned immutable receipt. BASIC+ POS entitlement,
active vendor role/suspension, owned active products and optional active customer
are rechecked server-side. Omit vendorCustomerId for anonymous walk-in; it never
creates a fake customer and paid must equal total. Customer sales allow 0–total
paid; overpayment fails. Qty is integer packs, without customer online-order MOQ.
Rates default to current selling price or accept an authorized vendor override
per FR-052. Totals/rates/paid/balance are exact paise strings bounded by BIGINT.

The immutable sale is the recorded external CASH/UPI/OTHER POS receipt. Customer
sales post gross SALE DEBIT and positive paid SALE CREDIT; valid zero amounts
produce no zero ledger entry. No duplicate payments-table receipt/CREDIT is added
and no platform money movement/provider success is inferred. POS receipt consumers
and T-100 reports must include sales paid values alongside relevant receipt sources
without double counting. This task exposes persisted sales; T-080 owns POS UI and
offline outbox, and T-100 owns report presentation.

Sale/items, name/unit/rate snapshots, stock movements/low-stock outbox, ledger and
USER audit share one transaction. Lock order is actor → vendor → sorted products
→ customer. Permanent actor/key source identity handles concurrent/late retries,
including after price/stock/plan-expiry changes and application recreation; a
changed payload is 422. clientCreatedAt is untrusted zoned audit metadata only;
posting/business date use the DB clock after locks. No historical authorization
or backdated financial entry is inferred. Different keys are separate sales.

Migration 202611170002_quick_sales adds sales/sale_items/number sequence, restrictive
scope FKs, line arithmetic/bill-sum guards, immutable source/item triggers and a
unique SALE stock-source index. The service explicitly forces deferred bill checks
inside the transaction callback before stock/ledger effects, rather than relying
on the client's handling of COMMIT-time errors. Direct inconsistent/cross-tenant
sources and update/delete attempts fail. Applied only to the isolated test DB;
migrate intended dev/staging before manual use. Preserve financial source tables,
sequence and history on application rollback. No financial backfill, dependency
or existing ledger grant changed. OpenAPI/TS/Dart clients regenerated.

Executed in apps/api (PowerShell):

```powershell
$dbLine=Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl=[UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path='/supplybiz_service_area_test'
$env:DATABASE_URL=$taskUrl.Uri.AbsoluteUri
$env:NATIVE_TEST_DATABASE_URL=$taskUrl.Uri.AbsoluteUri
$env:NODE_ENV='test'
$env:OTP_DELIVERY_MODE='disabled'
.\node_modules\.bin\prisma.cmd generate --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd migrate deploy --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=90000 --runTestsByPath src/modules/sales/sales.postgres.spec.ts
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\eslint.cmd src/modules/sales/*.ts src/app.module.ts --max-warnings=0
```

Executed from root, then apps/mobile:

```powershell
& 'C:/Program Files/Git/bin/bash.exe' tools/codegen.sh
.\apps\api\node_modules\.bin\tsc.cmd --noEmit --strict --skipLibCheck packages/ts-client/src/generated/openapi.ts
git diff --check
# apps/mobile:
dart format test/core/network/sales_client_test.dart
flutter analyze --no-pub ../../packages/api_client/lib test/core/network/sales_client_test.dart
flutter test --no-pub test/core/network/sales_client_test.dart
```

Results: final 10/10 native HTTP/PostgreSQL cases pass, including walk-in/customer
payment modes, zero/large paise, immutable/cross-tenant/inconsistent-source guards,
concurrent same-key replay and separate-sale stock competition, application-context
recreation, expiry/history, snapshot retention, and rollback after the real credit
or second stock line. One generated-Dart transport smoke plus clean generated
client analysis/TS compile and API build/typecheck/lint/schema pass. The earlier
guard recheck exposed commit-time acknowledgement behavior; the explicit in-callback
validation fix is included in the passing final full focused run. API contexts
closed; no new persistent services/devices were started and fixtures retain
append-only history.

The Dart transport smoke is simulated HTTP, distinct from actual native API/DB
evidence. Native Android UI/OS-process-kill/offline outbox checks are NOT_RUN here:
this task adds API/client contracts; T-080 owns that mobile flow and full TC-059.
No Android app source changed, so an app APK/device run was not required for this
API slice. iOS remains deferred. Manual PASS and G3 remain pending.

Manual verification (suggested, not yet executed):

1. Migrate the intended dev/staging DB and start the API. As an assigned BASIC+
   vendor, complete a walk-in with 2 × ₹65, paid ₹130. Inspect the saved sale,
   snapshots and stock decrement; verify no new customer or customer ledger.
2. Select an owned active customer, total ₹130, paid ₹100 and Other. Verify gross
   debit ₹130, credit ₹100, due +₹30, the immutable sale receipt and one stock effect.
   Check unpaid, full and valid zero-price variants; reject walk-in partial/overpay.
3. Repeat the exact payload/key concurrently and after restarting the API; change
   catalog price and verify the original receipt. Change the payload under the old
   key and expect 422. Inspect no duplicated source/stock/debit/credit.
4. Check date/customer pagination and owned detail; reject foreign/inactive products
   or customers, overflow, fractional packs, unknown totals, suspended role and
   expired new sales. Retain owned history and acknowledged replay after expiry.
5. With eventual T-080 UI, complete offline, recreate/kill the app, reconnect and
   sync the original action once. Verify server date versus client audit time,
   real UI/API/DB values and report reconciliation at the owning module gate.

## T-074 holidays/availability handoff (2026-11-17): READY_FOR_VERIFY

Owned GET/PATCH /vendor/availability, GET/POST /vendor/holidays and DELETE
/vendor/holidays/{id} now implement FR-082–085. Two GET impact routes preview
eligible cancellation counts for a holiday date or an open-ended pause. Holiday
dates use server IST today, reasons trim to 1–100 characters, lists include today
and future dates with bounded pagination, and only strictly future holidays may
be deleted. Request calendar dates are pattern-validated strings in OpenAPI so
the generated Dart client sends YYYY-MM-DD rather than a timestamp.

Availability shares vendor_settings.version with T-075/service-area controls.
acceptingToday=false blocks new one-time orders today and retains existing
orders. deliveryPaused=true clears a legacy finite end and cancels dated orders
today onward. Holiday/pause cancellation covers NEW/ACCEPTED/PREPARING, including
one-time and subscription orders; OUT_FOR_DELIVERY, terminal/past/foreign orders
remain intact. Snapshots/payment state remain; no stock, ledger, receipt/refund or
financial-history reversal is created. Deletion/resume changes eligibility only,
never resurrecting cancelled orders. Expired historical plans retain reducing/
history controls; enabling acceptance/resume or deleting a holiday requires an
active new-order entitlement. Suspension/ownership/role guards remain mandatory.

Mutations lock actor → vendor → orders, update in pages of 100 inside one atomic
transaction, and commit timeline/version, owned customer cancellation notices,
subscriber calendar notices, USER audit and permanent replay response together.
Timeout/failure rolls the full operation back. Source keys deduplicate notices;
customer order cancellation notices open the canonical owned order reader and
refresh the active mobile view. Replaying an acknowledged creation after a later
holiday deletion returns its original acknowledgement without recreating state.
Impact previews are advisory; writes recheck current eligible states under lock.

Migration 202611170001_vendor_operations adds only vendor_operation_requests
with permanent actor/key hash, path/body hash and acknowledgement. Applied only
to supplybiz_service_area_test; migrate the intended dev/staging DB before manual
use. Preserve operational/history records on application rollback; no grants,
financial backfill or dependency changed. OpenAPI/TS/Dart clients regenerated.

Executed from apps/api (PowerShell):

```powershell
$dbLine=Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl=[UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path='/supplybiz_service_area_test'
$env:DATABASE_URL=$taskUrl.Uri.AbsoluteUri
$env:NATIVE_TEST_DATABASE_URL=$taskUrl.Uri.AbsoluteUri
$env:NODE_ENV='test'
$env:OTP_DELIVERY_MODE='disabled'
.\node_modules\.bin\prisma.cmd generate --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd migrate deploy --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=90000 --runTestsByPath src/modules/availability/availability.postgres.spec.ts
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/orders/orders.postgres.spec.ts -t TC-222/223
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/orders/orders.postgres.spec.ts -t TC-046/047
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\eslint.cmd src/modules/availability/*.ts src/app.module.ts src/modules/notifications/notification-events.ts --max-warnings=0
```

Executed from root:

```powershell
& 'C:/Program Files/Git/bin/bash.exe' tools/codegen.sh
.\apps\api\node_modules\.bin\tsc.cmd --noEmit --strict --skipLibCheck packages/ts-client/src/generated/openapi.ts
git diff --check
```

Eight native HTTP/PostgreSQL cases and two selected checkout/transition
regressions pass (other order cases intentionally excluded). Native evidence
includes real production generation consumers, holiday-versus-generation race,
application-context recreation, permanent replay after deletion, date boundary,
tenant isolation, expiry/reducing controls and notice-failure rollback. Fixture
checks corrected missing completion timestamps/plan assignments without relaxing
database constraints. No API timers or background services were started; contexts
close after checks. Client/mobile evidence is recorded in the mobile README.
No live FCM or manual PASS claim; G3 remains pending. iOS checks are deferred.

Manual verification (suggested, not yet executed; T-077 owns the S-V-22 UI):

1. Migrate the intended dev/staging DB and run the existing API/worker. As an
   assigned vendor, GET availability and holiday impact for a future delivery
   date containing NEW/ACCEPTED/PREPARING and OUT_FOR_DELIVERY orders.
2. POST a holiday with a new Idempotency-Key. Verify only the first three states
   cancel, the returned count/timelines/notices match and customer order readers
   reload CANCELLED. Retry the same key: no extra effects or financial changes.
3. PATCH open-ended deliveryPaused with the current shared settings version;
   verify today/future eligible orders cancel and generation skips. Resume with
   the new version; the next eligible dated generation runs, old cancellations
   remain. Turn acceptingToday off and retain existing orders/subscriptions.
4. Delete a strictly future holiday before its generation, then check normal
   eligible generation. Verify today deletion, stale version, key/body mismatch
   and foreign-vendor access fail; list/preview remain owned and server-dated.
5. Verify expired-plan reducing/history controls versus locked resume, and check
   offline/retried client actions and real notification refresh through the
   eventual T-077 UI. Complete live FCM and module-level/manual verification
   separately; no full module acceptance is claimed here.

## T-073 generation handoff (2026-11-16): READY_FOR_VERIFY

The existing native worker now durably schedules next-day subscription generation
at 22:00 IST (ADR-033). PostgreSQL scan cursors process 100 subscriptions per page,
then same-vendor batches of at most 25. Persistent date progress, unique job/order
keys and T-181 leases protect concurrent dispatch, retry and process restart.
Creation schedules its first delivery date in the same transaction; overdue first
work still runs after the daily scan has completed and reopens completion counts.
Startup queues current work first and advances historical scheduling by seven
dates per poll, preserving progress across restarts. Historical catch-up uses
current eligibility/prices to create undelivered dated orders; no delivery,
receipt, stock movement or financial history is fabricated.

Generation locks owner, vendor and products, then checks effective revisions,
calendar exclusions, persisted pause/availability, configured slots, active
STANDARD+ entitlement, vendor/customer/product status, holidays and shared daily
order/milk caps. BUSINESS+ configured auto-accept creates ACCEPTED orders;
otherwise NEW. Items snapshot current subscription price (selling fallback),
quantities, units and delivery charge. Orders use postpaid KHATA: actual delivery
posts the positive debit and stock once. Valid zero-total orders deliver stock
without an invalid zero debit. Generation only writes orders/timeline/inbox/jobs.
Ended/cancelled reference links are retired after the frozen horizon.

Incomplete dates at due + 30 minutes produce one persisted SYSTEM audit and a
redacted SUBSCRIPTION_GENERATION_INCOMPLETE log. The scheduler polls every 60
seconds: detection may lag by one poll, or until recovery if the worker is down.
Terminal failed jobs are retained for operator diagnosis/explicit recovery.
External alert routing and deployed throughput/SLA are not verified here.

Migration 202611160004_subscription_generation adds only operational progress and
schedule-state tables; applied only to supplybiz_service_area_test. Before manual
dev/staging use, apply pending migrations to that intended environment. Preserve
tables/history on application rollback. No grants, dependencies or public
OpenAPI/client contracts changed; contract codegen and mobile builds are NOT_RUN
because this task changes only API/worker internals. iOS checks are deferred.

Executed in apps/api (PowerShell; each command completed successfully):

```powershell
$dbLine=Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl=[UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path='/supplybiz_service_area_test'
$env:DATABASE_URL=$taskUrl.Uri.AbsoluteUri
$env:NATIVE_TEST_DATABASE_URL=$taskUrl.Uri.AbsoluteUri
$env:NODE_ENV='test'
$env:OTP_DELIVERY_MODE='disabled'
.\node_modules\.bin\prisma.cmd generate --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd migrate deploy --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=120000 --runTestsByPath src/modules/subscriptions/subscription-generation.policy.spec.ts src/modules/subscriptions/subscription-generation.postgres.spec.ts src/modules/subscriptions/subscription-settings.spec.ts src/modules/subscriptions/subscription-settings.postgres.spec.ts src/modules/subscriptions/subscription-policy.spec.ts src/modules/subscriptions/subscriptions.postgres.spec.ts
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/orders/deliveries.postgres.spec.ts -t 'unpaid delivery uses price snapshots|records full/partial/advance'
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\eslint.cmd src/modules/subscriptions/subscription-generation*.ts test/fixtures/subscription-generation-probe.ts src/modules/subscriptions/subscriptions.service.ts src/modules/orders/delivery-effects.service.ts src/worker.ts src/app.module.ts --max-warnings=0
git diff --check
```

Results: 38/38 targeted subscription/settings/generation checks and 2/2 selected
delivery regressions (8 unrelated delivery cases intentionally excluded), build,
typecheck, lint and Prisma validation pass. Native tests boot real HTTP +
PostgreSQL, including generated orders visible through both role readers, caps,
rollback after inbox insertion, five-attempt exhaustion, tenant forgery rejection,
UI role switching, current immutable prices, and positive/zero actual delivery.
The 101-subscription page/batch and deadline tests accelerate injectable service
clocks and only their synthetic future event availability. A separate real Node
process is killed after a durable claim while a vendor row lock blocks generation;
an unexpired lease prevents takeover, then a new process completes exactly once
after test-driven lease expiry. This proves real process recovery, not a deployed
load/SLA or live FCM test. Initial checks exposed time/shared-fixture assumptions;
fresh-date completion/deadline checks pass without resetting retained history.
Probe processes and app contexts closed; pre-existing services/devices preserved.

Manual verification (suggested, not yet executed; API clients may be used while
T-076 mobile subscription UI is pending):

1. Migrate the intended dev/staging database and start the existing API and worker
   with `pnpm.cmd --filter @supplybiz/api dev` and `pnpm.cmd --filter @supplybiz/api dev:worker`.
   Create an owned active subscription with a valid STANDARD+ assignment for the
   next eligible delivery date; confirm setup changes neither stock nor Khata.
2. At its 22:00 IST schedule, check one dated NEW order in both role readers.
   With BUSINESS+ auto-accept enabled, check ACCEPTED instead; verify price/units
   and delivery-charge snapshots, then change catalog price and retain old totals.
3. Check paused/skipped/holiday/unavailable and full-cap candidates produce no new
   order. Apply customer changes across 21:00 IST and retain the frozen-date rule.
4. In staging, stop/restart the worker around claimed work; allow the normal lease
   and retry lifecycle. Confirm one order/inbox effect per subscription/date and
   progress completion. For intentionally incomplete work, inspect the SYSTEM audit
   and redacted deadline log; diagnose failures before an explicit operational retry.
5. Deliver an unpaid generated order and retry the same action: verify one debit,
   stock movement and optional positive receipt; a zero-total order has no debit.

Manual PASS, G3, live push, and deployed capacity/external alert routing remain
pending. This handoff stops at T-073; T-076/T-078 remain separate Day 8 tasks.

## T-075 subscription settings handoff (2026-11-16): READY_FOR_VERIFY

GET/PATCH /vendor/settings now owns versioned subscription controls; GET
/vendor/settings/subscription-customers adds bounded owned customer pagination.
STANDARD+ can configure delivery availability/time window, pause-all and shared
positive order/milk caps; only BUSINESS+ may enable auto-accept. History access
survives expiry/downgrade, with reducing controls still allowed. Server feature
flags distinguish configured from effective auto-accept. Summary counts derive
end dates and per-subscription pauses, with no foreign contact/history access.

Milk litres are exact strings converted to integer ml. Null removes a limit;
clearMaxDailyOrders/clearDailyMilkCapacity/clearDeliveryWindow=true let generated
Dart clients express clears without sending omitted null properties. Conflicting
clear/value pairs fail. Time windows are paired IST HH:mm; overnight windows are
supported and no default hours are inferred. The global switch/pause gate leaves
individual revisions and existing orders unchanged. T-073 must pass locked current
settings to subscriptionForDate and enforce the same caps when generating.
The daily 22:00 generation schedule remains ADR-033; no job is started here.

Only the isolated supplybiz_service_area_test DB received migration
202611160003_subscription_settings. Legacy availability remains true, pause-all
false, times null; unrelated settings and positive-only cap rules are preserved.
Apply that additive migration to the intended dev/staging environment before
manual use. An application rollback may retain the columns; no history or ledger
grants/backfill changed. OpenAPI and TS/Dart clients were regenerated. A semantic
comparison finds two new paths and zero changed existing paths/schemas.

Executed in apps/api (PowerShell):

```powershell
$dbLine = Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl = [UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path = '/supplybiz_service_area_test'
$env:DATABASE_URL = $taskUrl.Uri.AbsoluteUri
$env:NATIVE_TEST_DATABASE_URL = $taskUrl.Uri.AbsoluteUri
$env:NODE_ENV = 'test'
$env:OTP_DELIVERY_MODE = 'disabled'
.\node_modules\.bin\prisma.cmd migrate deploy --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd generate --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/subscriptions/subscription-settings.spec.ts src/modules/subscriptions/subscription-settings.postgres.spec.ts src/modules/subscriptions/subscription-policy.spec.ts src/modules/subscriptions/subscriptions.postgres.spec.ts
.\node_modules\.bin\eslint.cmd src/modules/subscriptions/subscription-settings*.ts src/modules/subscriptions/subscription-policy.ts src/app.module.ts --max-warnings=0
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
```

Executed from root, then apps/mobile:

```powershell
& 'C:/Program Files/Git/bin/bash.exe' tools/codegen.sh
.\apps\api\node_modules\.bin\tsc.cmd --noEmit --strict --skipLibCheck packages/ts-client/src/generated/openapi.ts
node --test tools/checks.spec.mjs
# apps/mobile:
dart format test/core/network/subscription_settings_client_test.dart
flutter test --no-pub test/core/network/subscription_settings_client_test.dart
flutter analyze --no-pub ../../packages/api_client/lib test/core/network/subscription_settings_client_test.dart
```

PASS: 25 API/policy checks (nine settings checks and 16 subscription compatibility
checks), one generated Dart transport smoke, API lint/typecheck/build/schema,
codegen/TS compile/Dart analysis and five runner guards. Native checks cover actual
checkout capacity races, scope/role/session/suspension, shared version races,
same-key restart replay, expired-cache fencing, audit/readback rollback and
date-aware customer pagination. Audit actor type is USER per the existing schema;
initial actor/zero-cap mismatches were corrected without weakening constraints.
The typed transport test uses simulated HTTP; the API checks use real PostgreSQL
and HTTP. Pause-all/availability prove the candidate gate using persisted settings,
not actual T-073 scheduled generation. Worker/process-restart generation and full
TC-078 drill, T-076 UI/accessibility/manual PASS and G3 remain pending. iOS is
deferred; no Android device run was needed for this API/client-only change. No
new test server/worker/device remains running; existing services are preserved.

Manual verification:
1. With an eligible vendor session, GET settings and PATCH its version plus caps
   and a delivery window. Reload and verify unrelated slots/service-area settings
   survive; clear via null/true flags, and reject zero/overflow/partial windows.
2. Enable auto-accept as BUSINESS; verify a customer request becomes ACTIVE. Repeat
   as STANDARD/BASIC/expired and check server denials/effective flags, while
   permitted reducing controls still stop future activity.
3. Keep an individual pause/skip, toggle global pause/availability off and on and
   verify exclusions survive. Complete actual generation/no-order checks with
   T-073 before claiming the Day-8 generation milestone or TC-078 E2E pass.
4. Configure a small order/milk cap and place dated customer orders until full;
   verify CAPACITY_REACHED, then clear the cap. Check limits/shared version under
   concurrent writes, replay after restart and expired saved requests.
5. Verify summary and paginated customer names/counts across active, paused and
   ended subscriptions. Another vendor/customer/revoked session must not read or
   edit this data; verify the UI/a11y journey with T-076 before manual PASS.

## T-072 subscriptions handoff (2026-11-16): READY_FOR_VERIFY

User-approved ADR-033 resolves Q-15/Q-19: generate tomorrow at 22:00 IST,
customer changes close at 21:00 IST, and deliveries bill postpaid through Khata.
T-072 provides owned vendor/customer list/create/detail/PATCH, approval/rejection,
pause/resume, skip and cancellation plus customer product-derived plan estimates.
Every mutation uses permanent actor-scoped replay and optimistic versions.
Append-only effective revisions preserve frozen dates and the next ungenerated
configuration. Pause ranges are inclusive and naturally resume after their end;
explicit resume preserves past pauses. Vendor skip after cutoff cancels only a
seeded/generated NEW/ACCEPTED order, atomically with timeline and notices.
Account/role/link/coverage/slot/plan/customer-limit checks protect every operation.
No prepaid charge, stock write or ledger entry occurs at setup. Statements,
actual generation/catch-up, settings and mobile screens remain T-073/T-075 and
T-076/T-078/Khata tasks. `mostPopular` stays null without real vendor configuration.

Applied only to isolated supplybiz_service_area_test:
202611160001_subscriptions creates owned subscriptions/revisions/pauses/skips/
requests and the order subscription FK; 202611160002_subscription_index_name
aligns the truncated PostgreSQL index name. No historical or financial backfill,
ledger grant change or runtime dependency. Apply both migrations to the intended
dev/staging environment before manual use. Application rollback may retain the
additive tables/history; do not drop recorded decisions. OpenAPI, TS and Dart
clients were regenerated from source; existing paths/schemas compare unchanged.

Executed in apps/api (PowerShell, installed local binaries):

```powershell
$dbLine = Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl = [UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path = '/supplybiz_service_area_test'
$env:DATABASE_URL = $taskUrl.Uri.AbsoluteUri
$env:NATIVE_TEST_DATABASE_URL = $taskUrl.Uri.AbsoluteUri
$env:NODE_ENV = 'test'
$env:OTP_DELIVERY_MODE = 'disabled'
.\node_modules\.bin\prisma.cmd migrate deploy --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd generate --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/subscriptions/subscription-policy.spec.ts src/modules/subscriptions/subscriptions.postgres.spec.ts
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/subscriptions/subscriptions.postgres.spec.ts -t 'cutoff freezes qty'
.\node_modules\.bin\eslint.cmd src/modules/subscriptions src/modules/notifications/notification-events.ts src/app.module.ts --max-warnings=0
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
```

Executed from root and apps/mobile respectively:

```powershell
& 'C:/Program Files/Git/bin/bash.exe' tools/codegen.sh
.\apps\api\node_modules\.bin\tsc.cmd --noEmit --strict --skipLibCheck packages/ts-client/src/generated/openapi.ts
node --test tools/checks.spec.mjs
# apps/mobile:
flutter analyze --no-pub ../../packages/api_client/lib
```

PASS: 16 focused checks (five policy, 11 native HTTP/PostgreSQL), plus one
targeted cutoff-message recheck, API lint/typecheck/build/schema, client codegen/
TS compile/Dart analysis and five runner guards. A semantic YAML comparison
against HEAD reports zero changed existing paths/schemas and 15 new paths.
Initial native fixtures omitted the catalog's required milk type; corrected
fixtures pass without weakening validation. Clock tests use an injected DB
clock query, never a public time override. Generated orders in skip tests are
explicit synthetic source fixtures; this is not a T-073 scheduler/job pass.
Actual inbox writes/rollback are tested; live FCM transport is NOT_RUN.
TC-078 pause-all/settings and TC-080–084 generation belong to subsequent tasks;
no module gate, mobile journey, live provider, manual PASS or iOS pass is claimed.
All task-started Nest/HTTP test instances exited; existing services/devices remain.

Manual verification (use valid existing sessions and configured vendor slots):
1. As a customer of a STANDARD+ eligible vendor, use an owned serviceable address
   to load plans and create a future subscription. Confirm PENDING_APPROVAL, owned
   detail/estimate and the vendor inbox request; approve or reject as the vendor.
2. Enable existing auto-accept only with BUSINESS+, create another request and
   confirm ACTIVE. Check BASIC denial, foreign customer/vendor IDs and expired
   sessions; a matching offline mobile must require consent before creation.
3. Edit qty/days/slot before and after 21:00 IST and inspect effectiveFrom and
   revisions. Retry the same request/key, then a stale version; verify no duplicate
   row/notice and VERSION_CONFLICT for a competing change.
4. Pause a range/open-ended period, resume, skip and cancel. Check inclusive dates,
   frozen-date PAST_CUTOFF explanation and the vendor's NEW/ACCEPTED skip boundary;
   progressed orders must remain unchanged. Actual generated-order drill is T-073.
5. Reload both role lists/details after restart; inspect references, inbox and
   zero setup stock/ledger/receipt effects. Verify the full mobile/generation/
   delivered-debit journey with the owning tasks before G3 acceptance.

## T-053 accepted-link integration evidence (2026-11-16)

The new mobile Home prompt uses existing T-028 CustomerLinks APIs; no production
API, contract, migration or dependency changes were necessary. Native PostgreSQL
and HTTP checks PASS: the customer suite's eight cases include registration-time
matches without auto-linking, concurrent consent across two instances, single
decision ownership, decline/replay, conflicting choices, suspension and stale
mobile matching. One targeted order case proves checkout refuses a matching
offline customer before consent, uses the accepted record afterward and preserves
inactive-customer/cap guards. Customer ledger readers/screens remain T-082/T-083;
this evidence proves the accepted-link guard, not a customer Khata UI journey.

Executed from apps/api against the isolated local test database:

```powershell
$dbLine = Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl = [UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path = '/supplybiz_service_area_test'
$env:NATIVE_TEST_DATABASE_URL = $taskUrl.Uri.AbsoluteUri
$env:NODE_ENV = 'test'
$env:OTP_DELIVERY_MODE = 'disabled'
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/customers/customers.postgres.spec.ts -t TC-064
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/orders/orders.postgres.spec.ts -t 'never auto-links offline history'
```

PASS: eight customer cases (TC-064 also matches the parent describe name), one
selected order case; 16 unrelated order cases deliberately unselected. API static
checks/codegen were not repeated because only mobile source changed. No live OTP
or customer ledger UI pass is claimed. Manual integrated journey and G2 pending.

## T-052 order notification fan-out evidence (2026-11-14)

Existing transactional producers cover ORDER_NEW/ORDER_CANCELLED for the vendor
and ORDER_ACCEPTED/ORDER_REJECTED/OUT_FOR_DELIVERY/ORDER_DELIVERED/DELIVERY_FAILED
for the customer. Three focused native HTTP/PostgreSQL cases PASS: four real
order journeys yield 12 owned inbox rows and 17 push jobs across two vendor
devices and one customer device; application restart plus concurrent outbox
dispatch preserves single normal dispatch per job. Ownership, canonical paths,
sanitized notification text, concurrent/repeated request replay, transaction
rollback after enqueue and disabled orders-push preferences are checked. FCM
transport is mocked; live provider/OS delivery is NOT_RUN, not proven by dispatch.

Executed in apps/api against the isolated supplybiz_service_area_test database:

```powershell
$dbLine = Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl = [UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path = '/supplybiz_service_area_test'
$env:NATIVE_TEST_DATABASE_URL = $taskUrl.Uri.AbsoluteUri
$env:NODE_ENV = 'test'
$env:OTP_DELIVERY_MODE = 'disabled'
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/orders/orders.postgres.spec.ts -t T-052
.\node_modules\.bin\eslint.cmd src/modules/orders/orders.postgres.spec.ts --max-warnings=0
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
```

All commands PASS; Jest selects three cases and deliberately leaves 14 unrelated
cases unselected. No production API/schema/contract/dependency change or codegen
was needed. Mobile README contains Android evidence and five manual steps.
Manual UI/API/provider verification and G2 remain pending; non-order FR-101
events retain their owning-task scope.

## T-050 offline delivery audit support (2026-11-14)

Vendor order transitions accept optional ISO clientCreatedAt with an explicit
timezone. DTO validation rejects null/malformed/date-only values. The field is
untrusted metadata on order_status_events.client_created_at, included in permanent
request identity; server event/completion/receipt dates and financial effects
remain authoritative. Existing bodies without the field keep their replay
identity. A changed timestamp under the same key is rejected. No audit backfill,
ledger grant change or financial-history mutation was added.

The nullable additive migration 20261114160000_delivery_client_audit was deployed
only to the isolated local supplybiz_service_area_test DB. Other environments
must apply it before running this API version. An application rollback can retain
the extra nullable column; do not drop recorded audit data. OpenAPI and TS/Dart
clients were regenerated from DTO source with tools/codegen.sh.

Executed in apps/api (PowerShell, local installed binaries):

```powershell
.\node_modules\.bin\prisma.cmd generate --schema src/prisma/schema.prisma
$dbLine = Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl = [UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path = '/supplybiz_service_area_test'
$env:DATABASE_URL = $taskUrl.Uri.AbsoluteUri
.\node_modules\.bin\prisma.cmd migrate deploy --schema src/prisma/schema.prisma
$env:NATIVE_TEST_DATABASE_URL = $taskUrl.Uri.AbsoluteUri
$env:NODE_ENV = 'test'
$env:OTP_DELIVERY_MODE = 'disabled'
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/orders/deliveries.postgres.spec.ts
.\node_modules\.bin\jest.cmd --config test/jest-e2e.json --runInBand --testTimeout=60000 --runTestsByPath test/native-runtime.e2e-spec.ts
.\node_modules\.bin\eslint.cmd src/modules/orders/orders.dto.ts src/modules/orders/orders.service.ts src/modules/orders/deliveries.postgres.spec.ts --max-warnings=0
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
```

Executed from repository root:

```powershell
& 'C:/Program Files/Git/bin/bash.exe' tools/codegen.sh
.\apps\api\node_modules\.bin\tsc.cmd --noEmit --strict --skipLibCheck --target ES2022 --module NodeNext --moduleResolution NodeNext packages/ts-client/src/generated/openapi.ts
node --test tools/checks.spec.mjs
git diff --check
```

PASS: ten native PostgreSQL/HTTP delivery cases (including malformed time,
foreign-owner denial, immutable audit replay and future device time unable to
replace server posting time), two native readiness smokes, five runner guards,
API lint/typecheck/build/schema and generated TS compile. pnpm exec tsc initially
failed its sandboxed registry signature fetch; the required elevated retry found
no root tsc executable. The already-installed API TypeScript binary above passed;
signature enforcement was not disabled. Mobile/headless command evidence and
five manual verification steps are in the mobile README T-050 handoff. Actual
FCM, live mobile→API→DB, manual PASS and G2 remain pending; iOS is deferred.

## T-051 customer tracking/reorder support (2026-11-14)

Owned order lists now include optional saved item summaries; detail includes
vendorMobile for the customer's dialer. Read-only POST
`/api/v1/customer/orders/{id}/reorder` accepts only an owned terminal/past order,
checks active customer/current vendor eligibility and NEW_ORDER entitlement,
and returns current ProductResponse/quantity rows plus explicit unavailable
product names/reasons. No order, ledger, stock, replay or notification writes are
made. Checkout still revalidates the complete business rules. History stays
readable after plan expiry; fresh reorder remains new business and is gated.
No schema/migration/dependency change. OpenAPI/TS/Dart regenerated from source;
four targeted native cases and API/client checks pass. See the
[mobile T-051 handoff](../mobile/README.md) for exact commands, evidence limits
and five manual steps. Manual PASS, live UI/API/DB/providers and G2 are pending.

## T-071 payment wiring handoff (2026-11-14): READY_FOR_VERIFY

RULE-10 / FR-112/114 / US-111: vendor-owned POST `/api/v1/vendor/payments`
records `{vendorCustomerId,amountPaise,method,receivedOn,note?}` with a required
Idempotency-Key. Amount is a positive decimal string within signed BIGINT;
methods CASH/UPI/BANK/WALLET are external receipt labels. The date must be a valid
YYYY-MM-DD; note is trimmed, optional, max 200 characters. Ownership and plan
permissions are server-derived; inactive owned customers can settle dues.
ADR-029 expiry settlement/history remains accessible, while a first scheduled
plan grants no early access. Suspension and role/account authorization still apply.
Standalone payments credit the customer account without allocating individual
orders or changing their payment status. Checkout stays POD Cash/UPI only.

The immutable receipt and real T-070 PAYMENT CREDIT/balance/audit commit in one
transaction. The actor advisory/vendor/customer lock order matches T-049 and the
ledger service. A permanent actor-key hash in client_ref and normalized-body hash
on the receipt prevent concurrent/restart duplicates independently of expiring
HTTP cache. Replay rechecks current ownership/authorization; body mismatch is
422. Credit/overflow/grant failure leaves no receipt or credit; safe retry remains
possible. Unknown DB diagnostics are redacted as PAYMENTS_UNAVAILABLE (503).
No platform money movement, settlement, Q-05 wallet, provider verification or new
dependency is introduced.

GET `/vendor/payments` returns owned standalone and delivery receipts with optional
vendorCustomerId, limit (20/max 50), offset; sorting is receivedOn/createdAt/id
descending and response is `{items,total}`. GET `/vendor/payments/summary` returns
serverTime/businessDate (DB IST), totalReceivablePaise (sum of positive customer
dues, without offsetting another customer's advance) and thisMonthReceivedPaise
(receipts dated within that IST month). Reads use a repeatable-read snapshot and
no-store. Existing T-049 delivery debit/stock/receipt-credit posting is reused.
Other Khata, claims, POS and mobile payment UI remain their owning tasks.

Additive migration `202611140001_payment_replay` adds nullable request_hash; no
immutable historic receipt is modified or financial effect backfilled. Applied
only to local `supplybiz_service_area_test`; development/staging/production were
not migrated. Ledger ownership/runtime grants are unchanged. Retain financial
tables/columns on application rollback. OpenAPI/TS/Dart regenerated from source.

Executed checks PASS: seven new native HTTP/PostgreSQL payment cases plus nine
delivery cases (16 total), two targeted delivery-to-payment list/summary rechecks,
two native runtime smokes, five runner guards, API typecheck/build/lint/Prisma
validation, generated TS compile and generated Dart analysis. Coverage includes
real cash receipt/credit/due/month reads, permanent replay across concurrent calls
and application recreation/reconnect, mismatch/role/tenant denial, immutable
receipt protection, exact max-paise/overflow rollback, month/date/pagination,
inactive-customer settlement and expiry/scheduled-plan rules. A synthetic injected
CREDIT failure and privilege-check failure supplement real DB/runtime-grant
checks; injection is not evidence of an actual operator grant change.

Executed from root:
```powershell
pnpm.cmd --filter @supplybiz/api prisma:generate
& 'C:/Program Files/Git/bin/bash.exe' tools/codegen.sh
node --check tools/check-task.mjs
node --test tools/checks.spec.mjs
.\apps\api\node_modules\.bin\tsc.cmd --noEmit --strict --skipLibCheck --lib 'ES2022,DOM' packages/ts-client/src/generated/openapi.ts
git diff --check
```
Executed from `apps/api` (URL redirected privately; credentials never printed):
```powershell
$dbLine = Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl = [UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path = '/supplybiz_service_area_test'
$env:DATABASE_URL = $taskUrl.Uri.AbsoluteUri
pnpm.cmd prisma:migrate:deploy
$env:NATIVE_TEST_DATABASE_URL = $taskUrl.Uri.AbsoluteUri
$env:NODE_ENV = 'test'
$env:OTP_DELIVERY_MODE = 'disabled'
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/ledger/payments.postgres.spec.ts src/modules/orders/deliveries.postgres.spec.ts
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/orders/deliveries.postgres.spec.ts -t 'unpaid delivery|records full/partial'
.\node_modules\.bin\jest.cmd --config test/jest-e2e.json --runInBand --testTimeout=60000 --runTestsByPath test/native-runtime.e2e-spec.ts
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\eslint.cmd src test scripts jest.config.ts --max-warnings=0
.\node_modules\.bin\eslint.cmd src/modules/orders/deliveries.postgres.spec.ts src/modules/ledger/payments.postgres.spec.ts --max-warnings=0
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
```
Executed from `packages/api_client`: `flutter analyze --no-pub`.
An initial unqualified `prisma validate` failed to locate the nondefault schema;
the explicit-schema command above passed. No source workaround was required.

Manual verification (NOT_RUN; synthetic accounts, verification DB migrations and
T-070 operator ledger grants required):
1. Deliver an unpaid order; inspect its stock movement and ORDER debit, then GET
   payment summary and reload the saved due. This is the real T-049 writer.
2. POST a cash receipt with amountPaise `"50000"`, the owned vendorCustomerId,
   receivedOn and a unique key. Verify one receipt/PAYMENT CREDIT, due reduced by
   50000, and refreshed list/current-month total. Repeat with a partial/advance.
3. Restart the actual API process and retry the exact body/key: same receipt,
   one credit. Change amount under that key: 422; verify no financial change.
4. Test foreign customer, wrong role, suspension, invalid amount/date and actual
   test-DB ledger permission failure; verify denial without partial receipts.
   Confirm settlement/history still work after audited plan expiry.
5. Deliver with collection and reload payment list/summary: the delivery receipt
   appears once alongside standalone receipts. Compare actual cash/UPI outside
   the app; provider settlement is not performed or verified here.

Manual PASS, literal OS-process restart, full mobile UI/API/DB journey, live
OTP/FCM and module G2 remain NOT_RUN/pending. No mobile UI changed; Android device
checks were not needed for this API-only task, and iOS checks remain deferred.

## T-049 deliveries handoff (2026-11-14): READY_FOR_VERIFY

FR-080/081, RULE-10: `GET /api/v1/vendor/deliveries` returns owned detail cards,
server IST date and consistent tab counts (PENDING means ACCEPTED); date/status
filters and limit/offset exclude NEW/REJECTED/CANCELLED. Existing transitions now
allow OUT_FOR_DELIVERY → DELIVERED/FAILED with version and Idempotency-Key.
FAILED requires a nonempty reason up to 200 characters and has no financial effect.
DELIVERED requires explicit `payment:{collected:false}` or
`payment:{collected:true,method:"CASH",amountPaise:"13000"}`. False forbids
method/amount; positive exact signed-BIGINT paise and CASH/UPI/BANK/WALLET are
external vendor-recorded receipts. Partial/full/advance collection is supported;
full/advance sets PAID, partial stays UNPAID. No provider settlement or platform
wallet is introduced and ADR-032 POD-only checkout remains unchanged.

The owned vendor/order transaction validates stored item/bill arithmetic, locks
products deterministically and commits stock movements, snapshot-total ORDER
debit, optional immutable receipt/PAYMENT credit, status/completed_at, history,
customer inbox/outbox and permanent replay together. Existing archived products
can fulfill historical orders; public catalog/adjustment guards remain intact.
Actual ledger runtime grants are checked before writes. Shortage, invalid stored
bill, overflow or any downstream producer failure rolls everything back.
Same-key replay rechecks actor/ownership and returns the original result; changed
body/path returns 422. Alternate keys serialize and cannot duplicate effects.

Additive migration `202611130002_delivery_payments` creates immutable scoped
receipts and unique ORDER stock-source enforcement. It was applied only to local
`supplybiz_service_area_test`; development/staging/production were not migrated.
There are no ledger grant changes, new dependencies or fabricated historical
debits/receipts. Application rollback retains these additive financial tables.
OpenAPI and TS/Dart clients were regenerated from source. T-071 remains TODO for
remaining payment integration/verification; this delivery slice already calls
the real T-070 ledger service, never a stub.

Executed checks: nine real HTTP/PostgreSQL delivery tests PASS (including large
paise, source uniqueness, cross-vendor receipt denial, immutable receipts,
parallel requests, application recreation/reconnect and permanent replay,
malformed snapshots, stock/debit/credit/notice rollback and expiry/archival).
Three targeted order/catalog regressions, two native runtime smokes, five runner
guards and eight existing mobile order compatibility tests PASS. API typecheck,
build, lint, Prisma validation, generated TS compile and Dart analysis PASS.
Mobile compatibility HTTP responses were simulated. These checks do not claim
live FCM, full mobile delivery UI, actual OS-process restart, manual PASS or G2.

Executed from repository root (Prisma deploy used DATABASE_URL privately redirected
to the isolated local test database; credentials were not printed):
```powershell
pnpm.cmd --filter @supplybiz/api prisma:generate
pnpm.cmd --filter @supplybiz/api prisma:migrate:deploy
& 'C:/Program Files/Git/bin/bash.exe' tools/codegen.sh
node --check tools/check-task.mjs
node --test tools/checks.spec.mjs
.\apps\api\node_modules\.bin\tsc.cmd --noEmit --strict --skipLibCheck --lib 'ES2022,DOM' packages/ts-client/src/generated/openapi.ts
git diff --check
```
Executed from `apps/api`, with NATIVE_TEST_DATABASE_URL privately derived from
the local .env URL using database path `/supplybiz_service_area_test`,
NODE_ENV=test and OTP_DELIVERY_MODE=disabled:
```powershell
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/orders/deliveries.postgres.spec.ts
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/orders/deliveries.postgres.spec.ts src/modules/orders/orders.postgres.spec.ts -t 'unpaid delivery|ADR-029|TC-046'
.\node_modules\.bin\jest.cmd --config test/jest-e2e.json --runInBand --testTimeout=60000 --runTestsByPath test/native-runtime.e2e-spec.ts
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\eslint.cmd src test scripts jest.config.ts --max-warnings=0
.\node_modules\.bin\prisma.cmd validate
```
Executed from `packages/api_client`: `flutter analyze --no-pub`.
Executed from `apps/mobile`: `flutter test --no-pub test/features/orders`.
Codegen retried successfully after one transient OpenAPI-file access error.

Manual verification (NOT_RUN; use synthetic accounts and a verification database
with migrations and the T-070 runtime ledger grants applied):
1. With a configured vendor, audited plan and linked customer, place/accept/start
   an order. Fetch deliveries for its date and each tab; verify owned snapshot
   cards, contact/address, counts, pagination and absence of NEW/cancelled orders.
2. Deliver with collected=false and the current version. Inspect one stock
   movement per SKU, one snapshot ORDER debit, completed time/history/inbox/job.
   Restart the actual API process and retry the same key/body: no duplicates;
   changing the body under the same key must return 422.
3. Deliver other orders with positive string partial/full amounts and an external
   method. Inspect immutable receipt/PAYMENT credit, exact due and UNPAID/PAID;
   compare actual money separately, since the server only records the receipt.
4. Fail an out-for-delivery order with a nonempty reason: history/notice change,
   stock/ledger/receipts do not. Test foreign owner, stale version and shortage;
   verify denial and no partial writes.
5. Verify configured worker/customer delivery and failure notices end to end.
   T-050 owns the delivery UI/offline queue; live UI/API/DB, manual accessibility,
   manual PASS and module G2 remain pending. iOS checks are deferred.

## T-046 supporting checkout choices (2026-11-13)

`GET /api/v1/customer/orders/options?vendorId=&addressId=` returns no-store
serverTime/businessDate, vendor-configured timeSlots/sameDayCutoff, and dates
through IST today +7. Today requires explicit enablement and an unpassed cutoff;
holidays and paused dates are excluded. Empty slots remain empty. The service
checks CUSTOMER role, owned saved address, self-order prohibition, vendor KYC /
status/category, audited active plan and radius OR pincode coverage. Quote/place
still check current price/stock/minimum/capacity; this read reserves nothing.
No migration/dependency added. OpenAPI/TS/Dart regenerated from source. One
focused native HTTP/PostgreSQL case, API lint/typecheck/build, TS compile and
generated Dart/mobile analysis pass; complete integrated UI/API/DB and manual
PASS remain pending. See the [mobile handoff](../mobile/README.md) for exact
commands, Android evidence and five manual verification steps. T-045 status is
preserved; this change belongs only to T-046.

## T-045 orders handoff (2026-11-13): READY_FOR_VERIFY

FR-040–046 / FR-220–225 / ADR-032: customer quote/place/list/detail/cancel and
vendor list/detail/transitions now use the real PostgreSQL order foundations.
Checkout accepts only POD_CASH/POD_UPI, calculates integer-paise totals on the
server (decimal strings on the wire), validates owned saved addresses through the
existing radius OR pincode coverage service, and checks active KYC/plan/product,
MOQ/stock, dates, vendor slots/cutoff, holiday/pause, minimum and daily count/milk
capacity. A price mismatch returns 409 PRICE_CHANGED with the fresh quote;
product errors identify the affected product. Quote makes no business writes or
reservations. Placement creates NEW/UNPAID with address/product/price snapshots;
stock and ledger are unchanged until the owning delivery task.

Vendor settings stay vendor-owned. Initial empty slots and absent cutoff are not
invented by checkout: configure slots before an order, and explicitly enable
same-day ordering with a cutoff before selecting today. T-106 owns settings UI;
native tests supply labeled synthetic settings in the isolated test DB. For
manual API testing use an existing configured synthetic vendor, its real audited
active assignment, an owned address and active stocked products. An existing
offline customer record must be explicitly linked before placement; first-time
APP customers are created under the existing atomic plan-capacity guard, without
attaching another offline person's history. Inactive customers cannot order.

NEW → ACCEPTED/REJECTED, ACCEPTED → PREPARING/OUT_FOR_DELIVERY and PREPARING →
OUT_FOR_DELIVERY are versioned. Reject requires a listed reason; OTHER needs
5–200 characters. Customer cancellation is NEW-only and fee-free, including after
plan expiry. Vendor transitions enforce existing-order plan rules. DELIVERED /
FAILED are rejected until T-049 supplies atomic stock/ledger effects; vendor
holiday/pause cancellation remains T-074, reorder T-051, and UI T-046/T-048.
Transactional owned inbox notices/outbox jobs exist for new/accept/reject/out-for-
delivery/cancel; FCM delivery was NOT_RUN. T-052 owns remaining event/deep-link
integration. No customer money passes through the platform.

Migration `202611130001_orders` adds a collision-safe global ORD sequence,
append-only status events and permanent actor-scoped hashed replay identities,
plus exact decimal milk-volume snapshots for capacity. Replay returns the
original non-PII result after rechecking current account/role/order ownership;
key/path/body mismatch is 422. Vendor locks serialize capacity/accept/cancel and
deterministic product locks serialize catalog pricing/stock reads. T-049/T-072/
T-074 writers must use the same vendor lock before order/product writes. Current
read-foundation item volume is backfilled from stored units and product type;
unknown legacy historical status times are not fabricated. Migration was applied
only to local `supplybiz_service_area_test`, not development/staging/production.
Rollback is expand/contract: revert the application while retaining these additive
tables/columns/history; never drop order, request, status or financial records.

Executed checks (all final checks PASS): 11 native HTTP/PostgreSQL cases (including
restart replay, distinct-buyer capacity race, cancel/accept race, isolation,
large-paise/overflow and producer-failure rollback); one targeted transition
recheck after version-precedence tightening; two native runtime smokes; five
runner guards; API lint/typecheck/build/schema; TS compile and Dart analysis.
OpenAPI/TS/Dart regenerated from source. The shared formatter now emits only
explicit public business-error extensions; DB errors become redacted 503s.
The codegen normalizer removes dart-dio's unused imports of error-only models,
retaining exported OrderProblem for callers to decode DioException data; generated
files were never hand-edited.

Commands executed from repository root:
```powershell
pnpm.cmd --filter @supplybiz/api prisma:generate
# Migration command used DATABASE_URL redirected to the dedicated local _test DB:
pnpm.cmd --filter @supplybiz/api prisma:migrate:deploy
pnpm.cmd --filter @supplybiz/api typecheck
pnpm.cmd --filter @supplybiz/api lint
& 'C:/Program Files/Git/bin/bash.exe' tools/codegen.sh
node tools/normalize-generated-docs.mjs
node --check tools/normalize-generated-docs.mjs
node --check tools/check-task.mjs
node --test tools/checks.spec.mjs
.\apps\api\node_modules\.bin\tsc.cmd --noEmit --strict --skipLibCheck --lib 'ES2022,DOM' packages/ts-client/src/generated/openapi.ts
git diff --check
```
Executed from `apps/api` (the native-test environment below points only to the
dedicated local database; no URL/credentials printed):
```powershell
$dbLine = Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl = [UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path = '/supplybiz_service_area_test'
$env:NATIVE_TEST_DATABASE_URL = $taskUrl.Uri.AbsoluteUri
$env:NODE_ENV = 'test'
$env:OTP_DELIVERY_MODE = 'disabled'
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/orders/orders.postgres.spec.ts
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/orders/orders.postgres.spec.ts -t 'TC-046'
.\node_modules\.bin\jest.cmd --config test/jest-e2e.json --runInBand --testTimeout=60000 --runTestsByPath test/native-runtime.e2e-spec.ts
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\eslint.cmd src test scripts jest.config.ts --max-warnings=0
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
```
From `packages/api_client`: `flutter analyze --no-pub` → no issues.
Focused/runtime/codegen logs are in `$env:TEMP/supplybiz-t045-*.log`. Earlier
sandbox runs failed on pnpm registry verification/setup timeout; outside-sandbox
reruns passed. The initial milk fixture lacked required milkType and was fixed.
Initial generated-client analysis found unused error imports; the generator
normalizer correction passed analysis. An initial root-level tsc path was absent;
the corrected API-local compiler command above passed. No started check process
remains; pre-existing services/devices were preserved.

Manual verification pending (start the existing API using its normal dev script;
these are suggested manual steps, not an executed RUN workflow):
1. As a synthetic customer, POST `/customer/orders/quote` with vendorId, owned
   addressId, YYYY-MM-DD deliveryDate, configured timeSlot, POD_CASH/POD_UPI and
   items [{productId,qty}]. POST `/customer/orders` with the same data plus the
   reviewed expectedTotalPaise and an Idempotency-Key. Reload both roles' list /
   detail and confirm snapshots, totals and NEW timeline.
2. Repeat placement with the same key, including after restarting the test API;
   confirm one order/notice. Change the payload using that key → 422. Requote
   after a price change and require explicit review of the new 409 quote.
3. Accept/reject with the current version; verify reason validation, stale-version
   conflict, timeline and owned inbox. Cancel a separate NEW order without a fee;
   after acceptance cancellation must fail. Delivery completion is T-049.
4. Try foreign addresses/orders, a second vendor, KHATA (even with legacy flag on),
   below-MOQ/out-of-stock products, outside coverage, holiday/paused date and
   unset/passed cutoff. Confirm scoped errors and no new business writes.
5. Set synthetic daily count/milk capacity and race requests; confirm the cap,
   then reload filters/search/pagination. Check existing history after expiry;
   new placement stays locked. Mobile/TalkBack/dialer verification awaits UI tasks.

NOT_RUN: live OTP/push, mobile checkout/vendor-order UI, real delivery/stock/ledger
integration, deployed-host behavior, manual PASS and comprehensive G0/G1/G2 gates.
iOS is DEFERRED under ADR-025. READY_FOR_VERIFY is not DONE or module acceptance.

## T-154 admin dashboard handoff (2026-11-12): READY_FOR_VERIFY

`GET /api/v1/admin/dashboard` requires `dashboard.read` (SUPER_ADMIN under ADR-026)
and current admin session authorization, returns no-store aggregate metrics from
one PostgreSQL statement, and exposes no individual account data. All-time retained
counts distinguish CUSTOMER-role accounts from offline contacts. Delivered-order
GMV uses exact decimal integer paise; `gmvScope: DELIVERED_ORDERS_ONLY` marks the
missing quick-sale component (T-079/T-080). Delivery success follows the PRD formula.
Historical audited grants are counted separately; automated plan revenue remains
UNAVAILABLE. No migration or dependency added. Actual domain writers remain their
owning tasks; read fixtures are not integrated order/delivery/quick-sale evidence.

Four focused native cases, including production Next.js to API to DB and outage
recovery, pass. API/admin lint/typecheck/build, TS consumer, Dart analysis, two
admin display/precision checks and five runner guards pass. See
[admin T-154 handoff](../admin/README.md#t-154-dashboard-handoff-2026-11-12-ready_for_verify)
for exact commands and five manual verification steps. Manual PASS, browser
accessibility/200%, deployed HTTPS and gates remain pending; iOS deferred.

## T-042 customer home handoff (2026-11-12): READY_FOR_VERIFY

FR-201 / US-201 / S-C-01 / TC-201: `GET /api/v1/customer/home` returns
database serverTime, IST businessDate, English supply categories and today's owned
persisted deliveries. Categories include ENABLED/COMING_SOON with `available`
reflecting enabled state, not coverage. Hidden and BILL categories are excluded;
no banners, coupons or provider actions are returned. T-033 owns the existing bell.
Status and product snapshot names/quantities come from orders/order_items, not
current catalog names/prices. Mobile matching never substitutes for accepted
account linkage. Vendor suspension/plan expiry, inactive customers and deleted
products do not erase existing owned order history. Responses omit customer,
address and financial details and use no-store.

Optional coordinates must be a valid lat/lng pair; optional pincode is validated.
They do not filter these owned orders. Limit defaults to 20 (max 50); nextCursor
is an order UUID scoped to the same owner/current IST day. Newest creation time
then ID determine order. Foreign/stale-day anchors return INVALID_CURSOR; refresh
without a cursor after midnight. Client-supplied date/user/vendor fields are rejected.
Additive order_items schema stores snapshots, exact BIGINT line totals and positive
quantities with restrictive FKs. T-045 owns item creation/total validation; T-049
owns actual delivery/financial effects. No order mutation or fake delivery is added.

Executed from apps/api:
```powershell
$dbLine = Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl = [UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path = '/supplybiz_service_area_test'
$env:DATABASE_URL = $taskUrl.Uri.AbsoluteUri
.\node_modules\.bin\prisma.cmd migrate deploy --schema src/prisma/schema.prisma
$env:NATIVE_TEST_DATABASE_URL = $taskUrl.Uri.AbsoluteUri
$env:NODE_ENV = 'test'
$env:OTP_DELIVERY_MODE = 'disabled'
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/home/home.postgres.spec.ts
.\node_modules\.bin\jest.cmd --config test/jest-e2e.json --runInBand --testTimeout=60000 --runTestsByPath test/native-runtime.e2e-spec.ts
.\node_modules\.bin\eslint.cmd src test scripts jest.config.ts --max-warnings=0
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
```
Executed from root: `.\apps\api\node_modules\.bin\prisma.cmd generate --schema apps/api/src/prisma/schema.prisma`,
`& 'C:/Program Files/Git/bin/bash.exe' tools/codegen.sh`,
`.\apps\api\node_modules\.bin\tsc.cmd --noEmit --strict --skipLibCheck --target ES2022 --module NodeNext --moduleResolution NodeNext packages/ts-client/src/generated/openapi.ts`,
`node --test tools/checks.spec.mjs`, `git diff --check`.
From packages/api_client: `flutter analyze --no-pub lib`.
All PASS: six focused native DB/HTTP cases, two runtime smokes, five runner guards,
API lint/typecheck/build/schema and regenerated TypeScript/Dart client checks.
The six cases cover category visibility/English/absence of marketing, linked-owner
isolation with mobile-match denial, snapshots/history, IST midnight boundaries,
45-order pagination, refresh/restart/empty states and role/query abuse.
Native startup required approved Windows private-storage ACL inspection; codegen/
client analysis required existing package/SDK cache access. Logs redirected to host
TEMP supplybiz-t042-focused.log, supplybiz-t042-runtime.log and supplybiz-t042-codegen.log.
Only the isolated _test DB received migration 202611120003_home_items. Synthetic
order fixtures remain in that DB with their categories hidden on cleanup. Test
applications closed and pre-existing services/devices preserved. No dev/staging/
production migration was applied. Rollback retains additive item/history storage;
revert consumers first, with no automatic destructive down migration.

Manual verification (suggested, NOT executed):
1. Apply the additive migration to the intended local dev DB, start the API and
   sign in as CUSTOMER. Read home; confirm IST businessDate, English enabled/
   coming-soon categories, no hidden/BILL categories and no marketing actions.
2. In an isolated test DB, prepare owned and foreign/unlinked orders due yesterday,
   today and tomorrow with item snapshots. Confirm only owned orders for today
   appear, with saved names even when catalog products are renamed/deactivated.
3. Change a persisted order status, refresh and restart the API. Confirm the current
   status loads. Check empty accounts and existing history after plan expiry or
   vendor suspension. This is a seeded-read check, not actual delivery-flow PASS.
4. Page through more than 20 today orders and verify unique IDs. Try another
   customer's cursor, a stale-day cursor, forged user/date/vendor, invalid location
   pairs and a vendor/blocked session; confirm validation and authorization denial.

NOT_RUN: real T-045/T-049 order/item creation/delivery/financial integration, T-043
mobile UI/accessibility and manual PASS, live OTP and G0/G1/G2. These need their
owning implementations and manual environment. No mobile build is required for
this API-only task; iOS checks remain deferred under ADR-025.

## T-041 discovery handoff (2026-11-12): READY_FOR_VERIFY

FR-202/210–212/214 / ADR-031. Active CUSTOMER sessions can list/search eligible
vendors, read details/products and attached images, and manage favorites. Routes
and parameters are in API_SPECIFICATION §4.10; `/api/v1` is the route prefix.
All requests require lat/lng/pincode. RULE-13 filters verified, non-suspended,
active-user/category/assigned-plan vendors serving radius OR pincode. No ratings.
Favorites lead both sorts. Popular counts DELIVERED `orders.completed_at` within
the rolling 30-day DB-time window; Nearby uses distance; UUID breaks ties.
List pages are bounded (default 20, max 50) with signed customer/query/location-bound
15-minute cursors. New completions require a fresh list; current eligibility is
always rechecked. Literal search matches active product or vendor names.
Product reads preserve integer paise/MOQ/attributes; no internal cost/KYC data.
Attached READY product/shop files use existing secure private-file streams.
Favorite PUT/DELETE require stable Idempotency-Key (max 120) and have 24-hour atomic
per-user replay. Unfavorite may remove an unavailable vendor; favoriting may not.

Additive migration adds documented favorites/holidays and order storage with
completion-time, integer-money, status and subscription/date constraints. These
are read foundations: T-045/T-049 own real order/delivery/stock/ledger writes;
T-074 owns holiday writes. About returns actual holiday rows and null openingHours
until business-hours settings exist. No fake production counters, delivered orders,
provider evidence or downstream gate pass is supplied by this task.

Executed from apps/api:
```powershell
$dbLine = Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl = [UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path = '/supplybiz_service_area_test'
$env:DATABASE_URL = $taskUrl.Uri.AbsoluteUri
.\node_modules\.bin\prisma.cmd migrate deploy --schema src/prisma/schema.prisma
$env:NATIVE_TEST_DATABASE_URL = $taskUrl.Uri.AbsoluteUri
$env:NODE_ENV = 'test'
$env:OTP_DELIVERY_MODE = 'disabled'
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/discovery/discovery.postgres.spec.ts
.\node_modules\.bin\jest.cmd --config test/jest-e2e.json --runInBand --testTimeout=60000 --runTestsByPath test/native-runtime.e2e-spec.ts
.\node_modules\.bin\eslint.cmd src test scripts jest.config.ts --max-warnings=0
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
```
Executed from root: `.\apps\api\node_modules\.bin\prisma.cmd generate --schema apps/api/src/prisma/schema.prisma`,
`& 'C:/Program Files/Git/bin/bash.exe' tools/codegen.sh`,
`.\apps\api\node_modules\.bin\tsc.cmd --noEmit --strict --skipLibCheck --target ES2022 --module NodeNext --moduleResolution NodeNext packages/ts-client/src/generated/openapi.ts`,
`node --test tools/checks.spec.mjs`, `git diff --check`.
From packages/api_client: `flutter analyze --no-pub lib`.
All final commands PASS: five native cases, two runtime smokes, five runner guards,
API lint/typecheck/build/schema and generated TS/Dart client compilation/analysis.
Native checks required Windows ACL inspection; codegen/cache access was approved.
Logs redirected to host TEMP supplybiz-t041-focused.log, supplybiz-t041-runtime.log
and supplybiz-t041-codegen.log. Tests use synthetic persisted orders, not actual
delivery transitions. Synthetic audited fixtures remain only in the isolated DB;
their category is hidden on cleanup. Test apps closed; existing services preserved.

The first migration failed at its first statement because the SQL file contained
a UTF-8 BOM; no DDL applied in that failed run. Removed the BOM, executed
`prisma.cmd migrate resolve --rolled-back 202611120002_discovery --schema src/prisma/schema.prisma`
against the same isolated DB and redeployed successfully. Two fixture failures
(customer mobile length and missing milk type) were corrected. No dev/staging/
production migration was applied. Rollback retains additive data; revert consumers
first, and do not drop order/favorite history as an automatic down migration.

Manual verification (suggested, NOT executed):
1. Apply the migration to the intended local dev DB, start the API using existing
   setup and sign in as CUSTOMER. Query vendors with valid coordinates/pincode;
   verify empty/error states and radius OR listed-pincode coverage.
2. With real authorized admin KYC/plan operations, verify unverified, suspended,
   expired/unassigned vendors disappear from lists and return 404 on direct reads.
3. In an isolated test DB, prepare synthetic DELIVERED orders completed recently/
   over 30 days ago and non-delivered records. Check Popular counts only recent
   completions, Nearby sorts by distance, favorites lead, and 45 vendors page
   without duplicates. This is a ranking fixture check, not delivery-flow PASS.
4. Favorite/unfavorite, repeat original-key retries and restart the API. Verify
   persistence, mismatch 422 and another customer's independent favorites.
5. Read vendor products and current paise prices/MOQ, stream an attached image,
   then deactivate it. Verify unavailable/private KYC/unrelated media return 404.

NOT_RUN: T-044 UI and manual accessibility/PASS, actual T-045/T-049 completion
production path and financial effects, T-074 holiday changes, live OTP and G0/G1/G2.
No mobile build required for this API task; iOS validation remains deferred.

## T-040 addresses handoff (2026-11-12): READY_FOR_VERIFY

FR-291 / US-290 / TC-290: customer-owned list/detail/create/partial edit/soft-delete
at `/api/v1/customer/addresses`. Required fields: label, line1 (house/flat), line2
(street/area), city, state, six-digit nonzero-leading pincode, numeric latitude
[-90,90] and longitude [-180,180]. Optional landmark defaults to empty. Every
mutation needs a fresh Idempotency-Key (max 120 characters), reused unchanged
for retries. Keys are user-scoped across method/target/payload for 24 hours.
First address is default; PATCH `{ "isDefault": true }` moves it atomically.
Deleting the default promotes the oldest remaining address. Clearing the current
default alone returns DEFAULT_ADDRESS_REQUIRED; null/forged fields are rejected.
GET excludes deleted/foreign records. Mutations serialize with session/role writes
and check current authorization before replay. No user address data is logged.

Executed from apps/api (local binaries avoid Windows package-manager shims):
```powershell
.\node_modules\.bin\prisma.cmd generate --schema src/prisma/schema.prisma
$dbLine = Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl = [UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path = '/supplybiz_service_area_test'
$env:DATABASE_URL = $taskUrl.Uri.AbsoluteUri
.\node_modules\.bin\prisma.cmd migrate deploy --schema src/prisma/schema.prisma
$env:NATIVE_TEST_DATABASE_URL = $taskUrl.Uri.AbsoluteUri
$env:NODE_ENV = 'test'
$env:OTP_DELIVERY_MODE = 'disabled'
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/addresses/addresses.postgres.spec.ts
.\node_modules\.bin\jest.cmd --config test/jest-e2e.json --runInBand --testTimeout=60000 --runTestsByPath test/native-runtime.e2e-spec.ts
.\node_modules\.bin\eslint.cmd src test scripts jest.config.ts --max-warnings=0
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
```
From root: `& 'C:/Program Files/Git/bin/bash.exe' tools/codegen.sh`,
`.\apps\api\node_modules\.bin\tsc.cmd --noEmit --strict --skipLibCheck --target ES2022 --module NodeNext --moduleResolution NodeNext packages/ts-client/src/generated/openapi.ts`,
`node --test tools/checks.spec.mjs`, `git diff --check`.
From packages/api_client: `flutter.bat analyze lib`; after final response-contract
regeneration, `flutter.bat analyze --no-pub lib` also passed. Final API
lint/typecheck/build and generated TypeScript compile were repeated and passed.
The first Prisma generate was invoked from root with the corresponding root-relative
schema/binary paths. Test output was redirected to host TEMP supplybiz-t040-focused.log;
codegen output is in supplybiz-t040-codegen.log. Native tests required approved Windows
ACL inspection outside the sandbox; codegen required network access for verified pnpm
selection. Initial runs exposed and corrected a fixture key-type error and the expected
403 response for a blocked user; sandbox-only startup failed closed on ACL inspection.

Seven focused HTTP/native PostgreSQL/PostGIS checks and two native runtime smokes pass:
CRUD/default/soft-delete, strict validation, ownership/roles/revocation, cross-instance
concurrency, restart replay, key mismatches and server coverage-helper composition.
Five runner guards, API lint/typecheck/build/schema and generated client checks pass.
Only the isolated _test DB received the additive migration. No dev/staging/production
migration was run. Test accounts use synthetic DB sessions; live OTP delivery is NOT_RUN.
All test apps were closed; pre-existing services/devices were preserved.

Manual verification (suggested, NOT executed):
1. Apply the additive migration to the intended local development DB, start the API
   using existing setup, and obtain an active CUSTOMER session. POST a synthetic
   address with all required fields; GET list/detail must show it as default.
2. Add another address, PATCH it to default, edit its coordinates/landmark, reload
   both records, and confirm exactly one default plus persisted edits.
3. Retry identical POST/PATCH/DELETE requests with their original keys; confirm the
   same responses/IDs. Changed payload or target with the same key must return 422.
4. Delete the default and reload: oldest remaining address becomes default, deleted
   detail returns 404; deleting the last address leaves an empty list.
5. With a different customer, test detail/edit/delete of the first user's ID (404).
   Try a vendor session (403), missing key, null/string coordinates and invalid pincode
   (400). Stop only the processes started for this manual check.

T-047 owns Android UI; discovery/checkout must use AddressesService.requireOwned plus
VendorsService.covers transactionally. Saving an address does not certify vendor coverage.
Those downstream journeys, manual PASS and G0/G1/G2 remain pending; iOS checks are deferred.
Rollback: revert consumers first and retain the additive table/history; no destructive
down migration is supplied.

## T-032 notification infrastructure handoff (2026-11-11): READY_FOR_VERIFY

Implemented role/owner-scoped operational inbox, persisted read/read-all/clear-all,
90-day visibility/retention, category push preferences and current-session Android
token registration. All mutations require Idempotency-Key; tokens are never echoed
or copied to jobs/logs. Omission/null of pushToken with pushEnabled=false removes
the token, supporting generated-client serialization. Old-key replay cannot restore
a rotated token. Logout/current-family and logout-all clear affected device tokens.

KYC decisions atomically preserve their existing notice/audit/state and add a
mandatory generic inbox item plus per-device outbox jobs. The additive migration
copies actual last-90-day KYC notice history without retrospective pushes; it does
not delete legacy KYC records or resolve their separate Q-20 retention policy.
Server templates contain no KYC/bank/name/address details. Optional category flags
control pushes, while inbox items persist; KYC/security bypass those flags but
respect device permission. Offers/campaigns remain excluded under approved SR-05.

FCM uses built-in Node crypto/fetch and fixed Google HTTPS endpoints, with scoped
RS256 OAuth assertions, bounded HTTP timeouts, token-cache refresh and no new SDK
dependency. FCM_ENABLED defaults false (unavailable, never simulated success).
Enable it only with private FCM_SERVICE_ACCOUNT_JSON and a registered Android device.
Provider failures use existing leased/bounded worker retries and exhaustion alerts;
only exact FCM UNREGISTERED clears the matching token. A concurrent replacement
token is preserved. Auth/user locks are not held during external HTTP, so slow
pushes cannot delay logout. Already in-flight/accepted messages cannot be recalled.
Inbox/job creation deduplicates by source key; external delivery is at least once,
using stable notificationId plus Android tag. T-033 must deduplicate by that ID and
confirm role changes on tap. No live Google message was sent by these checks.

The worker registers NOTIFICATION_PUSH; it also prunes expired inbox rows hourly
with bounded catch-up batches. Expired rows are hidden immediately. Cleared,
expired, blocked, signed-out, rotated-token or permission-disabled jobs are skipped.
The internal dispatchPendingBatch optional event-ID selector uses the same lease/
retry logic and lets focused checks operate only their own jobs, leaving other
queued events untouched. No public notification creation/retry endpoint was added.

Final evidence: 13 native notification/worker/session checks and 5 simulated FCM
adapter checks pass, including slow-provider/logout and token-rotation races.
Nine KYC native regression cases and 2 readiness/disabled-OTP runtime smoke cases
pass; the optional production Next.js KYC smoke was skipped (admin UI unchanged).
Four task-runner guards, API lint/typecheck/build/schema validation, generated TS
compile and generated Dart analysis pass. Clients/serializers were regenerated.
The migration was applied only to existing supplybiz_service_area_test. A separate
test-DB provisioning attempt could not proceed without local admin credentials;
no new database was created, and helper edits were reverted. Scoped job checks
used the existing isolated DB. No API/worker service was left running by this task.

Executed commands from apps/api (connection secrets loaded privately from ignored
.env; DATABASE_URL overridden to supplybiz_service_area_test for migrations;
NOTIFICATIONS_TEST_DATABASE_URL/KYC_TEST_DATABASE_URL/NATIVE_TEST_DATABASE_URL
point to that isolated DB; NODE_ENV=test, OTP_DELIVERY_MODE=disabled, FCM_ENABLED=false):
```powershell
.\node_modules\.bin\prisma.cmd generate --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd migrate deploy --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\eslint.cmd src test scripts jest.config.ts --max-warnings=0
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\jest.cmd --silent --runInBand --runTestsByPath src/modules/notifications/fcm.service.spec.ts
.\node_modules\.bin\jest.cmd --silent --runInBand --testTimeout=60000 --runTestsByPath src/modules/notifications/notifications.postgres.spec.ts src/modules/kyc/kyc.postgres.spec.ts
.\node_modules\.bin\jest.cmd --silent --runInBand --testTimeout=60000 --runTestsByPath src/modules/notifications/fcm.service.spec.ts src/modules/notifications/notifications.postgres.spec.ts
.\node_modules\.bin\jest.cmd --config test/jest-e2e.json --runInBand --testTimeout=60000 --runTestsByPath test/native-runtime.e2e-spec.ts
.\node_modules\.bin\ts-node.cmd scripts/generate-openapi.ts
```
At repository root, executed the same openapi-typescript/openapi-generator-cli,
normalizer, Dart formatter and generated TS compile commands documented below for
T-026, plus `node --test tools/checks.spec.mjs`. From packages/api_client:
```powershell
& 'C:\flutter\bin\cache\dart-sdk\bin\dart.exe' run build_runner build '--build-filter=lib/src/model/*.g.dart'
& 'C:\flutter\bin\cache\dart-sdk\bin\dart.exe' analyze
```
The full task runner was not invoked; its focused T-032 commands are registered.
Native checks ran with permission for existing private Windows storage/ACL handling.
The KYC fixture now initializes ACLs on its newly created temporary test directory;
application storage validation was preserved. No dependencies/checks were disabled.

Manual verification (suggested, not manual PASS):
1. Apply migrations to your selected local DB before restarting API/worker. Sign in
   on Android and PUT /api/v1/me/devices/current with its token/pushEnabled and a new
   key. Check the response has deviceId/permission only, and another account cannot
   claim the registered token. With FCM disabled, inbox still works; push jobs must
   never be reported as SENT.
2. Review a synthetic vendor KYC submission through the existing authorized admin
   workflow. GET /api/v1/notifications?role=VENDOR&category=SYSTEM; verify generic
   KYC text, persisted read/all-read/clear and isolation from another account/role.
3. PUT /api/v1/me/notification-prefs with all four booleans. Verify optional pushes
   are suppressed while KYC/security bypass category preferences. Real order/POS/
   subscription producer integration is checked with their owning tasks, not faked.
4. Configure live FCM privately, register your permitted Android device, produce a
   fresh synthetic KYC decision and check actual delivery. Rotate/unregister/logout
   and confirm later queued attempts are skipped. Check failure/retry/exhaustion
   records without exposing tokens. Real FCM/Android delivery is NOT_RUN here.

Remaining: T-033 mobile inbox/push handling; T-052 order fan-out and owning-domain
producers; actual STOCK_LOW consumption must wait for T-084/T-103 server entitlement
rules (no fabricated BUSINESS plans or ungated stock pushes). Existing STOCK_LOW
jobs retain their explicit missing-handler state. Full FR-101/TC-103 coverage,
manual PASS and G0/G1/G2 gates remain pending. No Android/iOS builds were needed for
this API-only task; iOS remains deferred. No separate RUN or DONE finalization.

Protocol references: [FCM HTTP v1](https://firebase.google.com/docs/cloud-messaging/send/v1-api),
[service-account OAuth](https://developers.google.com/identity/protocols/oauth2/service-account),
[FCM error codes](https://firebase.google.com/docs/cloud-messaging/error-codes).

## T-070 ledger foundation handoff (2026-11-11): READY_FOR_VERIFY

T-005 DONE / T-028 READY_FOR_VERIFY permit this foundation under TASKS §10.
Day-4 plan policy is now approved in ADR-029 (Q-04 resolved); implement T-084 then
T-103/T-156 in dependency order rather than skipping that workstream.
This implementation adds internal transaction services, not ungated public
financial HTTP routes. No plan, payment provider or entitlement policy is invented.
Future financial endpoints must apply approved entitlements and derive actor/vendor
from the session before calling these methods. Order/POS/payment/claim state
transitions and actual UI flows remain owning tasks, including T-049/T-071/T-079/
T-081/T-082; no financial source transition is simulated as implemented here.

Implemented: append-only ledger entries; positive BIGINT paise; vendor/customer scope;
source-reference uniqueness; permanent opening/reversal request identity; immutable
opposite-entry reversal; an insert trigger updating balance and redacted audit
atomically; database UPDATE/DELETE/TRUNCATE rejection. Internal serialized amounts
are decimal strings to preserve values above JavaScript safe integers. Default
entry business dates use PostgreSQL's Asia/Kolkata clock. No history is overwritten.

The worker registers LEDGER_RECONCILE, schedules a daily 00:15 IST cumulative check
from the DB clock, catches the most recent due check on startup and uses existing
durable leases/retries. Batches are bounded to 100 customers, with transactional
continuations scoped to the root run and cursor. Single-statement snapshots compare entry sums and balances without
false alerts from concurrent commits. Drift records and audits are immutable;
alerts contain a fixed code, never notes or account details. No automatic repair.
`ledger:reconcile` processes the latest scheduled run and its continuations; it
does not create a second daily run if that run already completed.

The operator configuration blocker is resolved. The application role remains
non-superuser/NOCREATEROLE. The additive migration and separate ownership/grants
were applied only to `supplybiz_service_area_test`; the configured app DB was not
migrated or granted here. The runtime can SELECT/INSERT entries/findings and SELECT
balances. Unsafe table/column write privileges fail closed with
LEDGER_GRANTS_NOT_APPLIED; runtime ownership or administrator privileges are not needed.

POSTGRES_ADMIN_URL is in ignored `.env.ledger-operator.local`, separate from the
normal API `.env`. Normal API/worker startup must never load the operator file.
For another environment, copy `.env.ledger-operator.example` to that ignored file
and configure it privately. The operator uses `tools/ledger-grants.sql` with an existing runtime
role and a dedicated non-login owner. It transfers only the new ledger tables/
trigger functions, grants runtime SELECT/INSERT on entries/findings and SELECT on
balances, and rejects unsafe table/column permissions or owner-role membership.
Future migrations changing these owned objects need operator/migration ownership,
not elevated API credentials. The SQL script applied and reapplied successfully
to the isolated test DB without elevating the runtime login. No credential values
were printed, committed or used by the runtime-only CLI smoke.

Executed checks (apps/api, native URL privately loaded from ignored .env and
overridden to supplybiz_service_area_test):
```powershell
.\node_modules\.bin\prisma.cmd generate --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd migrate deploy --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\eslint.cmd src test scripts jest.config.ts --max-warnings=0
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\tsc.cmd --noEmit --strict --esModuleInterop --experimentalDecorators --emitDecoratorMetadata --target ES2021 --module commonjs --moduleResolution node --skipLibCheck scripts/reconcile-ledger.ts
.\node_modules\.bin\jest.cmd --runInBand --runTestsByPath src/modules/ledger/ledger.service.spec.ts
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/ledger/ledger.service.spec.ts src/modules/ledger/ledger.postgres.spec.ts
.\node_modules\.bin\jest.cmd --config test/jest-e2e.json --runInBand --testTimeout=60000 --runTestsByPath test/native-runtime.e2e-spec.ts
.\node_modules\.bin\ts-node.cmd scripts/reconcile-ledger.ts
```
Final focused checks pass: 6 boundary/IST-clock unit and 11 real PostgreSQL cases.
Native cases cover source replay/concurrency/reconnect, atomic source/entry/balance/
audit rollback, precision above JS safe integers, int64 overflow rollback, permanent
opening identity, sequential/concurrent reversal, tenant/role/suspension denial,
DB-level scope/reversal validation, table and column privileges, immutable drift
evidence without silent repair, scheduling and bounded continuation after reconnect.
The column-grant test restores its temporary operator grant in finally. Synthetic
append-only ledger/audit fixtures remain in the isolated DB. Drift-fixture balance
changes are restored by the test operator, not the reconciliation job.

Both native startup/readiness checks pass. The runtime-only CLI completed 3 durable
batches and closed its context. Before that CLI run, POSTGRES_ADMIN_URL,
LEDGER_TEST_ADMIN_URL and PGPASSWORD were removed from the child process environment;
only the restricted runtime test URL was supplied. No process/service was retained.
No API contract/client codegen or Android build was needed; iOS remains deferred.

At repository root, executed `node --test tools/checks.spec.mjs` (5 guards PASS)
and `git diff --check` (PASS). T-070's new task registration refuses missing
native administrator/grant coverage before running commands. The full task runner
was not invoked on Windows; its registered checks were executed directly using
installed binaries. No manual PASS or module gate is claimed.

Executed operator command (repository root; administrator connection/password and
runtime role loaded privately from the separate files; psql 18 client):
```powershell
& 'C:\Program Files\PostgreSQL\18\bin\psql.exe' -X -w -v ON_ERROR_STOP=1 -h $taskAdmin.Host -p $taskAdmin.Port -U ([uri]::UnescapeDataString($taskAdminAuth[0])) -d supplybiz_service_area_test -v "runtime_role=$taskRuntimeRole" -v ledger_owner=supplybiz_ledger_test_owner -f tools/ledger-grants.sql
```
The password was supplied only through the operator child's PGPASSWORD, not a
command argument. For native tests, LEDGER_TEST_DATABASE_URL used the restricted
login and LEDGER_TEST_ADMIN_URL the operator login, both explicitly targeting the
same local `_test` DB. The CLI and runtime smokes used the restricted login only.

Next verification steps (suggested, not executed):
1. On your selected verification environment, apply the migration and use the
   operator-only credentials for `tools/ledger-grants.sql` with `runtime_role` and `ledger_owner`.
   Verify the API login cannot UPDATE/DELETE/TRUNCATE entries or mutate balances.
2. Set LEDGER_TEST_DATABASE_URL to the runtime test URL and LEDGER_TEST_ADMIN_URL
   to the operator URL pointing to that same local `_test` DB. Run the focused
   `src/modules/ledger/ledger.postgres.spec.ts` suite. Its 11 cases cover concurrency/
   reconnect replay, rollback, precision, opening/reversal, isolation, actual DB
   permissions, drift evidence and durable scheduling; failed grants cannot skip.
3. Check reversal leaves the original and one audited opposite entry; changed
   opening payload under the same permanent key must fail. Financial source
   reference replay must not add another balance effect.
4. Run `ledger:reconcile` using runtime credentials against the isolated DB.
   Check job counts and immutable findings; simulate drift only through the test
   suite's operator fixture, and confirm the job reports rather than repairs it.

Full ordering/delivery/payment/claim integration and G2 follow their owning tasks.
Operator setup is complete for the isolated DB. Manual PASS, actual worker-process
restart/alert drill and G2 remain pending. Stop at READY_FOR_VERIFY; do not mark DONE.

## T-028 customers handoff (2026-11-11): READY_FOR_VERIFY

ADR-028 resolves the pre-assignment policy: allow 50 active customers, excluding
inactive records; no default plan or feature entitlement is granted. Assigned
catalog caps remain BASIC 100, STANDARD 250, BUSINESS 500, PREMIUM 1000; seed data
is unchanged. ADR-028 resolves this cap; ADR-029 now resolves Q-04 trial/expiry/
downgrade policy. T-084/T-103 must wire the approved lifecycle checks into this hook.

Implemented owned vendor customer list/detail/create/PATCH (inactivation retains
history), case-insensitive name/mobile search, All/Active/Inactive/Subscription
filters and pagination. Normalize Indian mobiles to +91 and enforce per-vendor
uniqueness even for inactive records. Creation/reactivation locks the vendor and
counts active rows in the same transaction; simultaneous final-slot attempts
cannot exceed the limit. Mutations require a body/path-sensitive idempotency key.
Clients cannot supply vendorId, userId or customerLimit.

GET `/api/v1/customer/link-requests` derives pending prompts from the authenticated
verified mobile, including accounts registered after the offline record existed.
Only explicit accept writes user_id; decline is durable. IDs are vendor-customer
IDs, not user IDs. Declining removes the prompt. Cached writes still require a
current authorized role; wrong owner/match and suspended vendors are denied.
Linking an existing row does not consume a second customer slot. Linked mobile
cannot be edited; inactivation preserves accepted linkage and history.

Internal transaction hooks: `requireCapacity` locks/counts before future customer
creation by orders; `setAssignedCustomerLimit` writes a real catalog limit within
T-084/T-103's audited assignment transaction; `setSubscriptionReference` must be
maintained by T-072; `requireLinked` must guard later customer ledger/history
reads. The nullable vendors.assigned_customer_limit means never assigned, not
expired. Never clear it on expiry to reinstate the 50 allowance. No assignment
API, expiry behavior, subscription/order/ledger history or financial totals are
fabricated by this slice. TC-063 and full TC-064 ledger visibility remain NOT_RUN
until their owning modules exist; T-029/T-053 own the mobile flows. Audited plan
assignment integration remains T-084/T-103/T-156. G0/G1/manual PASS remain pending.
Generated Dart nullable fields omit null on serialization; T-029's email-clear
request must preserve an explicit `email:null` in its request map.

Checks executed: 8 focused customer PostgreSQL/HTTP tests (two API instances and
restart), 2 native runtime smoke tests, 4 task-runner guards, API lint/typecheck/
build/schema, regenerated TS compile and Dart serializer generation/analysis pass.
The first runtime attempt stopped at sandbox Windows private-upload ACL access;
the host-access rerun exposed independent ephemeral signing keys in the test
harness. Sharing a newly generated test-only key across instances fixed the
harness; no production auth code changed. The final 8 tests all pass. Initial
Dart generation needed host network access for pub.dev advisories. Client analysis
also caught an enum-default generator issue; removing wire defaults from optional
input fields fixed it and prevents PATCH from overwriting omitted fields.
No new dependencies. No check process/service was left running. iOS is deferred;
this API-only task required no Android build. Local Node 23 differs from pinned 20.

Executed commands (apps/api, env loaded privately; only the existing isolated
`supplybiz_service_area_test` DB was migrated, never the configured app DB):
```powershell
.\node_modules\.bin\prisma.cmd generate --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd migrate deploy --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\eslint.cmd src test scripts jest.config.ts --max-warnings=0
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
# CUSTOMERS_TEST_DATABASE_URL and NATIVE_TEST_DATABASE_URL point to the isolated DB:
.\node_modules\.bin\jest.cmd --silent --runInBand --testTimeout=60000 --runTestsByPath src/modules/customers/customers.postgres.spec.ts
.\node_modules\.bin\jest.cmd --config test/jest-e2e.json --runInBand --testTimeout=60000 --runTestsByPath test/native-runtime.e2e-spec.ts
.\node_modules\.bin\ts-node.cmd scripts/generate-openapi.ts
```
At repository root (installed codegen binaries, same options as tools/codegen.sh):
```powershell
.\node_modules\.bin\openapi-typescript.cmd contracts/openapi.yaml -o packages/ts-client/src/generated/openapi.ts
.\node_modules\.bin\openapi-generator-cli.cmd generate -g dart-dio -i contracts/openapi.yaml -o packages/api_client --template-dir tools/openapi/dart-dio --global-property=apiTests=false,modelTests=false --skip-validate-spec --additional-properties=pubName=supplybiz_api_client,pubVersion=0.1.0,serializationLibrary=json_serializable,skipCopyWith=true
node tools/normalize-generated-docs.mjs
& 'C:\flutter\bin\cache\dart-sdk\bin\dart.exe' format packages/api_client/lib
.\apps\api\node_modules\.bin\tsc.cmd packages/ts-client/src/generated/openapi.ts --noEmit --skipLibCheck
node --test tools/checks.spec.mjs
git diff --check
```
From packages/api_client:
```powershell
& 'C:\flutter\bin\cache\dart-sdk\bin\dart.exe' run build_runner build '--build-filter=lib/src/model/*.g.dart'
& 'C:\flutter\bin\cache\dart-sdk\bin\dart.exe' analyze
```
The task-runner command itself was not invoked on Windows; its registered focused
commands were run directly. Its new T-028 registration requires native DB coverage.
The module gate was not run. Migration is additive; rollback is to stop using the
new handlers while retaining new tables/column and all data; no reset/drop needed.

Manual verification (suggested; not executed as manual PASS):
1. Apply the additive migration to your selected local DB and start the API with
   an active vendor session/category. POST `/api/v1/vendor/customers` with a fresh
   Idempotency-Key and a synthetic `{name,mobile,address,preferredPayment}` record;
   replay it, confirm one row and normalized +91 mobile. Duplicate mobile with a
   fresh key must return 409 DUPLICATE. Search/filter and edit the record.
2. With no assignment, reach 50 active synthetic customers; the 51st must return
   422 PLAN_CUSTOMER_LIMIT. Inactivate one, add another, then try reactivating the
   old one: it must fail until another slot is freed. Assigned-cap hook tests cover
   100/250/500/1000; real admin-assignment verification waits for T-103/T-156.
3. Use a second vendor and customer-role session: cross-vendor detail/edit must
   return 404, and customer access to vendor routes 403. Attempting forged owner,
   linkage or limit fields must return 400.
4. Register/sign in with the synthetic offline record's matching verified mobile,
   hold/select CUSTOMER role, GET link-requests, and accept with a fresh key.
   Vendor detail must show LINKED and retain the same customer ID. Another
   account must not list/accept it. Retry accept without duplicating decisions.
5. Decline a separate matching record, reload and restart: its prompt must stay
   absent and user_id remain null. Deactivate an accepted record: the linkage is
   retained. Verify actual ledger/UI visibility only with the owning later tasks.

## T-026 catalog handoff (2026-11-10): READY_FOR_VERIFY

Final checks: 9 focused native PostgreSQL/HTTP/private-image cases pass (no skipped
cases), including concurrent/restarted replay, merged validation/zero subscription
price, ownership/role/suspension, upload/attachment/read, search/filter, selection
guard, stock crossings/concurrency/append-only history, rollback, delivery/reversal
transaction hooks and ACTIVE/PAUSED-reference deletion protection. Both native
runtime smoke checks and all 4 task-runner guards pass. API typecheck/build/lint,
Prisma validation, generated TypeScript compile and generated Dart analysis pass.
Clients were regenerated from the OpenAPI source, serializers generated and Dart
formatted; unchanged generated files have no retained formatting differences.
The full task runner was not invoked; its registered commands were executed
directly on Windows. Manual PASS and comprehensive G0/G1 gates remain pending.
Local Node 23.11.0 differs from pinned Node 20; Dart is 3.9.2 (Flutter 3.35.7).

Owned catalog CRUD/search/filter/pagination, merged PATCH validation, soft deletion,
private PRODUCT_IMAGE attachment, atomic stock movements and fixed 10-pack crossing
events are implemented. Q-34 is resolved. No new packages are needed. Earlier
scope/SRS edits in this working tree are the user's threshold decision.

Both additive migrations were applied only to the existing isolated local
`supplybiz_service_area_test`; the API-configured database was not migrated here.
The second migration permits zero subscription price per FR-030, retaining positive
selling-price validation. Its first isolated application failed before changing
data because the autogenerated constraint was named `products_check`; the corrected
migration was marked rolled back and successfully reapplied. No baseline data or
past migration was reset. Append-only synthetic stock fixtures/private test images
are retained in the isolated database/storage rather than bypassing immutability.

Executed commands (from apps/api unless stated; env values loaded privately from
ignored `.env`, database path overridden to supplybiz_service_area_test):
```powershell
.\node_modules\.bin\prisma.cmd generate --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd migrate deploy --schema src/prisma/schema.prisma
# Recovery of the failed second migration, before its successful deploy:
.\node_modules\.bin\prisma.cmd migrate resolve --rolled-back 20261110123000_catalog_subscription_price --schema src/prisma/schema.prisma
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\eslint.cmd src test scripts jest.config.ts --max-warnings=0
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
# CATALOG_TEST_DATABASE_URL points to the isolated database; NODE_ENV=test, OTP_DELIVERY_MODE=disabled:
.\node_modules\.bin\jest.cmd --silent --runInBand --testTimeout=60000 --runTestsByPath src/modules/catalog/catalog.postgres.spec.ts
# NATIVE_TEST_DATABASE_URL points to the isolated database:
.\node_modules\.bin\jest.cmd --config test/jest-e2e.json --runInBand --testTimeout=60000 --runTestsByPath test/native-runtime.e2e-spec.ts
.\node_modules\.bin\ts-node.cmd scripts/generate-openapi.ts
```
At repository root, contract/client generation used the installed binaries directly:
```powershell
.\node_modules\.bin\openapi-typescript.cmd contracts/openapi.yaml -o packages/ts-client/src/generated/openapi.ts
.\node_modules\.bin\openapi-generator-cli.cmd generate -g dart-dio -i contracts/openapi.yaml -o packages/api_client --template-dir tools/openapi/dart-dio --global-property=apiTests=false,modelTests=false --skip-validate-spec --additional-properties=pubName=supplybiz_api_client,pubVersion=0.1.0,serializationLibrary=json_serializable,skipCopyWith=true
node tools/normalize-generated-docs.mjs
& 'C:\flutter\bin\cache\dart-sdk\bin\dart.exe' format packages/api_client/lib
.\apps\api\node_modules\.bin\tsc.cmd packages/ts-client/src/generated/openapi.ts --noEmit --skipLibCheck
node --test tools/checks.spec.mjs
```
From packages/api_client:
```powershell
& 'C:\flutter\bin\cache\dart-sdk\bin\dart.exe' run build_runner build '--build-filter=lib/src/model/*.g.dart'
& 'C:\flutter\bin\cache\dart-sdk\bin\dart.exe' analyze
```
Initial sandboxed native tests failed at existing Windows private-storage ACL
verification, before catalog assertions. The rerun outside the sandbox passed;
the storage checks were preserved. Initial Dart serializer generation was blocked
by pub.dev advisory access; its approved rerun completed. The pnpm/Dart wrapper
attempts that stalled were stopped; direct installed binaries were used instead.

Manual verification (suggested; not executed as manual PASS):
1. Apply both migrations to your chosen local database, start the existing API
   normally, and use a real vendor session/category. POST `/api/v1/vendor/products`
   with a new Idempotency-Key and `{ "name":"Test Cow Milk", "productType":"MILK",
   "milkType":"COW", "unitValue":1, "unitType":"L", "sellingPricePaise":6000,
   "stockQty":12 }`; retry the same request and confirm one persisted product.
2. GET the list with `?search=cow&productType=MILK`; PATCH prices, MOQ and activity
   with fresh keys. Subscription price above selling price must return 400.
   Deactivation remains visible in the vendor list; downstream customer/POS hiding
   is verified when those routes are implemented.
3. POST `/{id}/stock-adjustments` with `{ "delta":-2, "reason":"Stock count" }`:
   stock becomes 10, one movement and one STOCK_LOW event persist. Retry the same
   key: no extra change. Drop to 9: no new event; replenish to 12 then drop to 10:
   one additional crossing event. Blank reason/insufficient stock must fail.
4. Use a second vendor/customer session: reads/edits/deletes/adjustments of this
   product must fail (404 for other vendor ownership, 403 for customer role).
5. DELETE an unreferenced product with a new key; repeat that key. Its list/detail
   disappears, its DB row and movements remain. ACTIVE/PAUSED reference protection
   is exercised by the focused suite through the real transaction hook; verify
   actual subscription create/pause/end/delete integration with T-072.

Remaining integration: T-049/T-079/T-071 own order/POS financial wiring and exactly
once delivery effects; T-072 must maintain product_subscription_links atomically.
STOCK_LOW is an ungated domain event with requiredFeature=STOCK_ALERTS and
minimumPlan=BUSINESS. T-032 must check actual T-084/T-103 server entitlements and
deduplicate before inbox/push delivery; BASIC must receive no notification. No
notification consumer/delivery or real plan assignment is claimed here. Until
registered, the dispatcher explicitly retries/fails these events as missing a
handler. Full TC-038/040/041 module integration, manual PASS and G0/G1 are pending.
No iOS work or separate RUN workflow was started.

## T-023 service-area handoff (2026-11-10): READY_FOR_VERIFY

Windows blocker resolved: new storage directories receive a protected owner-only
DACL; existing paths are validated without automatically changing their ACLs.
Ownership, protected directory inheritance and permitted principals (service user,
SYSTEM and local Administrators only) are checked using SIDs. File reads validate
their inherited/private ACLs and reject reparse points. POSIX 0700/0600 checks remain
unchanged. The user approved restricting the four existing local upload directory
ACLs; that one-time setup is separate from application startup. Windows PowerShell
is required for native ACL validation; subprocess failure/timeout fails closed.

Final evidence: all 11 native HTTP/PostGIS/onboarding checks pass, including real
photo upload/read, 2.9/3.1 km boundaries, pincode-only coverage, replay/restart,
rollback and ownership. Six storage checks pass, including rejection of a protected
ACL granting Everyone access. Both native readiness/disabled-provider smoke checks
and all four task-runner guards pass. API lint/typecheck/build and client/schema
evidence below remain passing. No new process remains running. Manual PASS and
module gates remain pending; this is a Windows/Node 23 local handoff, not a claim
of pinned Node 20 or production readiness.

Final executed commands from apps/api (environment: NODE_ENV=test,
OTP_DELIVERY_MODE=disabled, VENDORS_TEST_DATABASE_URL/NATIVE_TEST_DATABASE_URL loaded
privately from API credentials with database path supplybiz_service_area_test):
```powershell
.\node_modules\.bin\jest.cmd --silent --runInBand --testTimeout=60000 --runTestsByPath src/modules/vendors/vendors.postgres.spec.ts src/storage/local-storage.service.spec.ts
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/storage/local-storage.service.spec.ts
.\node_modules\.bin\jest.cmd --config test/jest-e2e.json --runInBand --testTimeout=60000 --runTestsByPath test/native-runtime.e2e-spec.ts
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\eslint.cmd src test scripts jest.config.ts --max-warnings=0
```
The combined command passed all 11 vendor tests but exposed an ACL-tampering test
fixture issue (Set-Acl tried to use SeSecurityPrivilege). Changing the fixture to
icacls for its temporary DACL change made the subsequent six-test storage run pass.
No security check was weakened. Initial photo reads exposed a second POSIX-only
file-mode check, now fixed with Windows ACL validation. The task runner registers
both the vendor and storage suites; on this Windows host the explicit commands
above were used with a 60-second cold-start allowance.

Local setup is now complete: created `supplybiz_user` (LOGIN, no superuser/role/DB
creation privileges), API-configured `supplybiz_test` and isolated
`supplybiz_service_area_test`. Installed the official stable PostGIS 3.6.2 Windows
PG18 bundle after checking its published checksum; existing PostgreSQL files were
preserved. Enabled PostGIS in both databases and applied all 12 migrations to both.
The configured API login connects successfully; existing seed completed in the API
database only. No administrator password is saved in source or this documentation.
`tools/provision-local-postgres.ps1` reads DATABASE_URL and POSTGRES_ADMIN_URL from
the ignored environment file (or transient process environment for the admin URL),
preserving existing roles, credentials and database contents on rerun.

Selected in Day 4 roadmap order: T-021 is READY_FOR_VERIFY. Provisional source adds
GET/PUT `/api/v1/vendor/settings/service-area`, both returning the owned vendor
profile; `settings` includes `serviceRadiusKm`, sorted `pincodes` and `version`.
PUT replaces `{ serviceRadiusKm, pincodes }` atomically, requires an Idempotency-Key,
and derives ownership from the held/active vendor session. Radius is an integer
1–20 or null for pincode-only; pincodes are unique six-digit Indian pincodes;
an empty combined area is rejected. Radius requires shop coordinates. The shared
`VendorsService.covers` query uses PostGIS geography meters and radius OR pincode
coverage per TC-028. Discovery/order wiring belongs to T-041/T-045; it is not yet
an end-to-end customer order restriction. The additive migration creates the
pincode table and initializes previously unconfigured radii to FR-018's 3 km.

**Historical blocker (resolved by the Windows fix above):** storage checked POSIX
mode 0700 on Windows directories and fails closed during API startup. The focused
suite first exceeded the default cold-start timeout, then a 60-second allowance
revealed this existing runtime error. All 11 HTTP tests fail during setup; none
of their service-area assertions ran in that initial attempt. Windows-aware private
ACL validation was required; the implemented fix and passing HTTP/smoke results
are recorded above. No permission check was bypassed.
Local Node is v23.11.0; `.nvmrc` pins 20, so pinned-runtime evidence remains pending.

Executed successfully (API working directory unless noted; local `.cmd` shims
avoid PowerShell's blocked ps1 shims and package-manager startup downloads):
```powershell
# Repository root:
pnpm.cmd install --frozen-lockfile --reporter=append-only
node --test tools/checks.spec.mjs
node --check tools/check-task.mjs
# apps/api:
.\node_modules\.bin\prisma.cmd generate --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
.\node_modules\.bin\prisma.cmd migrate deploy --schema src/prisma/schema.prisma
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\eslint.cmd src test scripts jest.config.ts --max-warnings=0
.\node_modules\.bin\ts-node.cmd --transpile-only scripts/generate-openapi.ts
.\node_modules\.bin\ts-node.cmd --transpile-only src/prisma/seed.ts
.\node_modules\.bin\tsc.cmd --noEmit --skipLibCheck --target ES2022 --module NodeNext --moduleResolution NodeNext ../../packages/ts-client/src/generated/openapi.ts
```
Migration command ran once with the isolated DATABASE_URL and once with API `.env`.
OpenAPI generation used OTP_DELIVERY_MODE=disabled. Bare Prisma db seed failed
to find the ts-node shim; the explicit command above succeeded with DATABASE_URL
loaded from the ignored API environment file. No secrets were printed.

From repository root, OpenAPI/TS/Dart regeneration executed:
```powershell
.\node_modules\.bin\openapi-typescript.cmd contracts/openapi.yaml -o packages/ts-client/src/generated/openapi.ts
.\node_modules\.bin\openapi-generator-cli.cmd generate -g dart-dio -i contracts/openapi.yaml -o packages/api_client --template-dir tools/openapi/dart-dio --global-property=apiTests=false,modelTests=false --skip-validate-spec --additional-properties=pubName=supplybiz_api_client,pubVersion=0.1.0,serializationLibrary=json_serializable,skipCopyWith=true
node tools/normalize-generated-docs.mjs
C:\flutter\bin\flutter.bat pub get
# packages/api_client:
C:\flutter\bin\cache\dart-sdk\bin\dart.exe run build_runner build --delete-conflicting-outputs --build-filter='lib/src/model/*.g.dart'
# Repository root:
C:\flutter\bin\cache\dart-sdk\bin\dart.exe format packages/api_client/lib
C:\flutter\bin\cache\dart-sdk\bin\dart.exe analyze packages/api_client/lib
```
All pass; Dart analyzer reports no issues. The first serializer command without
--delete-conflicting-outputs stopped on existing generated outputs; the explicit
noninteractive regeneration above passed. Client files were generated, never edited.
Provisioning script syntax, four runner guards and whitespace checks pass.

Executed FAILED: `.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000
--runTestsByPath src/modules/vendors/vendors.postgres.spec.ts` from apps/api with
VENDORS_TEST_DATABASE_URL pointing to the isolated database, NODE_ENV=test and
OTP_DELIVERY_MODE=disabled. Runtime readiness smoke is NOT_RUN after the confirmed
shared startup blocker in the initial attempt; the final runtime smoke above passes.
The suite includes T-023 checks and affected onboarding
regressions. Both services and databases are preserved; no newly started service,
installer, download or check process remains running. No module-gate pass is claimed.

Suggested manual verification after successful implementation checks (NOT_RUN):
1. As a vendor with saved shop coordinates, load the service area; verify default
   3 km, no pincodes, then save radius and pincodes and reload after API restart.
2. Retry a PUT with the same key/body; verify identical response and one version
   increment; changing its body with the same key must return 422.
3. Try radius 0/21, malformed/duplicate pincodes, empty combined area and forged
   vendorId; confirm rejection without changing the saved area. Other owners and
   customer-role sessions must not read or mutate this vendor's area.
4. Run TC-028 against native PostGIS: 2.9 km inside and 3.1 km outside a 3 km radius;
   a listed pincode adds coverage, and null radius allows only listed pincodes.

Manual PASS and G0/G1 remain pending. No mobile runtime changes; iOS checks deferred.
Rollback application code while retaining the additive table/data; do not delete
saved service areas. This handoff stops for task-specific manual verification.

## T-015 sessions

Current status: READY_FOR_VERIFY for the user-approved development/test OTP scope
(2026-11-04). See **T-015 development/test verification handoff** below for current
native PostgreSQL evidence. Earlier check/codegen notes in this section are historical;
the Day 1 client audit supersedes the initial incomplete-generation notes.

Session source implements `POST /auth/otp/verify`, `/auth/refresh`, `/auth/logout`,
`GET /me`, `POST /me/roles`, and `PUT /me/active-role` under `/api/v1`.
Verify accepts `{mobile, code, device:{platform, appVersion?, osVersion?},
consent?:{termsVersion, privacyVersion}}`. New accounts require both consent
versions; server timestamps are recorded atomically with account creation.
New users have no held role and return `activeRole:null` until their first role
selection. Adding the first role selects it; switching requires a held role.

Access tokens are Ed25519 JWTs with a 15-minute lifetime. Configure
`AUTH_SIGNING_PRIVATE_KEY` as a PEM Ed25519 private key and `AUTH_SIGNING_KEY_ID`
as its public identifier through local secret configuration. Development/test
can use a process-local ephemeral key; persistent keys are required across
replicas/restarts and mandatory in staging/production. Rotate keys every 90 days;
retain still-valid public PEM keys in `AUTH_PREVIOUS_PUBLIC_KEYS` (JSON object
keyed by key ID). Public JWKS: `GET /api/v1/auth/.well-known/jwks.json`.

Refresh tokens contain 256 random bits, are stored only as SHA-256 hashes and
rotate with a sliding 30-day expiry. Consumed token records are retained for
family reuse detection. Reuse commits family revocation before returning 401
`REFRESH_REUSED`. Guards check live session/account state on every call.
`POST /auth/logout?all=true` revokes every session for the caller; default logout
revokes only the current family. All mutations require `Idempotency-Key`, but
these credential-sensitive endpoints deliberately bypass persistent response
caching. Retrying a consumed refresh token revokes its family, including when
the same idempotency key is reused. Clients must use single-flight refresh.

No persistent services were started. API typecheck and generated TypeScript
typecheck pass. The session/OTP service tests pass (17 tests); session/OTP HTTP
tests also pass (8 tests, using temporary Supertest loopback sockets outside the
sandbox). The production-key test explicitly isolates Jest's `NODE_ENV=test`
when verifying that production rejects an absent signing key.
The focused Swagger contract test also passes (1 test; 4 HTTP tests excluded
by its name filter), confirming optional logout scope and mutation-only headers.
The runtime specialist attempted API startup and received Prisma `P1001` because
PostgreSQL was unreachable at `localhost:5432`; no API process was left running.

Executed commands:
```sh
pnpm --filter @supplybiz/api typecheck
pnpm --filter @supplybiz/api test -- --runTestsByPath src/modules/auth/sessions.service.spec.ts src/modules/auth/otp.service.spec.ts
# HTTP suites passed in the focused four-file run; its service suite was
# subsequently corrected and passed in the two-file run above.
pnpm --filter @supplybiz/api test -- --runTestsByPath src/modules/auth/sessions.service.spec.ts src/modules/auth/sessions.http.spec.ts src/modules/auth/otp.service.spec.ts src/modules/auth/otp.http.spec.ts
pnpm --filter @supplybiz/api test -- --runTestsByPath src/modules/auth/sessions.http.spec.ts --testNamePattern=Swagger
pnpm --filter @supplybiz/api exec tsc --noEmit --skipLibCheck --strict --target es2021 --moduleResolution node ../../packages/ts-client/src/generated/openapi.ts
```

`tools/codegen.sh` regenerated OpenAPI, TypeScript types and Dart source, then
failed at Flutter SDK cache writes denied by the sandbox. Permission for the
outside-sandbox retry was declined without a stated reason. Dart serializers
and formatting remain incomplete; generated files were not edited manually.
The Day 1 audit has now completed `tools/codegen.sh` and `dart analyze lib` in `packages/api_client`; T-015 remains IN_PROGRESS for live session verification. Generated output currently includes
unformatted code/Markdown whitespace and missing serializers for new models.
Swagger source now marks logout's `all` query optional and limits required
idempotency headers to mutations. Those two corrections are now regenerated and checked by the Day 1 audit.
API source whitespace checks pass; T-184 now supplies real ESLint, which passes.

These checks used installed Node 26.13.0, pnpm 9.12.0 (repository version) and
Flutter 3.47.8/Dart 3.13.7. The repository pins Node 20 and Flutter 3.35.7;
repeat final client generation/checks with that toolchain when available.
Then verify real PostgreSQL transactions and concurrent refresh/reuse; two-device
logout-all; first signup consent records; and held-role switch persistence.
Revised PostgreSQL OTP/rate-state verification awaits T-180; real provider login awaits Q-09.

## T-014 OTP and revised delivery baseline

`POST /api/v1/auth/otp/send` accepts `{mobile, channel?, appHash?}` with `Idempotency-Key` and a stable `X-Device-Id`. Normalize Indian mobile numbers; channel defaults to SMS. Responses expose only resend/expiry timing, never OTPs. Q-09 remains unresolved; disabled-provider mode fails safely, console delivery simulation is dev/test only and never logs OTPs. Production delivery requires the approved provider/DLT setup.

T-180 implements PostgreSQL OTP/shared HTTP abuse storage, preserving HMAC digest/salt and purpose-separated mobile/IP/device keys, constant-time comparison, five-minute expiry, five wrong-attempt limit, single-use consumption, 30-second resend cooldown, mobile/IP/device hourly budgets and escalating exhaustion lockout. PostgreSQL time and advisory-locked transactions enforce limits across processes. Delivery reservation/activation rejects stale revisions and retains failed-send abuse budgets. All HTTP routes, including verify/refresh/logout, use durable route/IP rolling budgets; database failure returns sanitized 503 without a local-counter fallback. Expiry cleanup deletes at most 500 expired rows/minute per API process and emits a redacted warning on failure.

The direct Redis client, OTP scripts and Redis environment settings/readiness dependency are removed by T-180. Broader native setup, storage and CI reconciliation remain T-182/T-184. Use native PostgreSQL/PostGIS and persistent local upload configuration after reconciliation. Files use authenticated multipart uploads and authorized API streaming per LOCAL_FILE_STORAGE; no public private-document links.

API build/typecheck scripts exist; lint is currently a placeholder and T-184 must replace it. Per task run real build/typecheck, lint and endpoint smoke with focused critical-rule checks. At module completion run comprehensive real-DB integration/regression/end-to-end cases. See TASKS, PROMPTS and TEST_STRATEGY for gates and exact evidence requirements.

Approved SR-01–SR-06 applicability is defined in DELIVERY_SCOPE/ADR-024. Preserve security and shared iOS source/configuration; current mobile builds/runs/tests/releases are Android-only until Android production release, with iOS validation tracked separately in T-185 (ADR-025). Do not add deferred provider, telemetry, navigation or platform prerequisites. This revision changes documentation only.

## T-180 verification handoff

Executed: the commands below pass (20 focused tests, 4 skeleton smoke tests and 8 native PostgreSQL tests).
After the user supplied a dedicated database, all three repository migrations applied successfully to `supplybiz_test` on `localhost:5432`. The 8 previously skipped tests now pass against real PostgreSQL: concurrent sends/single-use verification, mobile/IP/device budgets, escalating lockout, stale revisions, client reconnect persistence, shared HTTP counters and cleanup. Credentials were supplied only to subprocess environments and are omitted here.
Policy tests use an in-memory clock/store; HTTP/skeleton smoke uses fake persistence and temporary loopback sockets.
At initial T-180 implementation the lint command was a placeholder; T-184 now supplies real ESLint (including floating/misused promise checks), and it passes.
Prisma client regeneration and schema validation pass. No API/database service was started or left running.

```sh
pnpm --filter @supplybiz/api typecheck
pnpm --filter @supplybiz/api build
DATABASE_URL=postgresql://localhost:5432/supplybiz pnpm --filter @supplybiz/api exec prisma validate --schema src/prisma/schema.prisma
pnpm --filter @supplybiz/api exec jest --runInBand --runTestsByPath src/modules/auth/postgres-otp.store.spec.ts src/modules/auth/otp.service.spec.ts src/modules/auth/otp.http.spec.ts src/modules/auth/otp.postgres.spec.ts
pnpm --filter @supplybiz/api exec jest --config test/jest-e2e.json --runInBand --runTestsByPath test/app.e2e-spec.ts
# Executed with DATABASE_URL and ABUSE_TEST_DATABASE_URL supplied securely:
pnpm --filter @supplybiz/api prisma:migrate:deploy
pnpm --filter @supplybiz/api exec jest --runInBand --runTestsByPath src/modules/auth/otp.postgres.spec.ts
```

Manual verification (not executed):
1. Confirm the migrated test database is selected through local secret configuration; all 8 native PostgreSQL tests above have passed. Rerun them if the database or migration changes.
2. With development/test console delivery simulation and a local random `OTP_HMAC_PEPPER`, run the API using `pnpm --filter @supplybiz/api dev`. Send a synthetic OTP request with device/idempotency headers; immediate resend must return 429/Retry-After. Console simulation never exposes/logs a code; correct-code verification is covered through the test provider capture, not an HTTP backdoor.
3. Submit five wrong codes, confirm exhaustion and resend lockout, then restart the API with the same DB/pepper and confirm that the lockout remains. Inspect stored keys/values for absence of plaintext mobile/IP/device/code.
4. Set a small HTTP budget in test config and exhaust one route across two API processes; expect a shared 429. Interrupt test DB connectivity and confirm safe 503 responses; restore connectivity and confirm expiry recovery. Stop test processes afterward.

Manual PASS, actual API-process restart/failure drills and G0 remain pending. Client disconnect/reconnect is tested; it is not an API-process restart drill. Real SMS/WhatsApp delivery is still blocked by Q-09; this storage task does not claim live provider login.

## Native baseline / CI (T-002, T-182, T-184)

See [Day 1 handoff](../../docs/05-ai-development/DAY1_HANDOFF.md) for commands, results and manual checks. `infra:check` now loads local environment values and verifies authenticated PostgreSQL/PostGIS queries and persistent private upload directories. Normal API startup excludes synthetic `/test/idempotency` routes; automated test mode retains them. Basic pino/error diagnostics remain; automatic telemetry SDK/exporter startup and obsolete cloud-storage settings are removed. The shared OpenTelemetry API library is retained.

`pnpm --filter @supplybiz/api lint` is real ESLint. ESLint 9, @eslint/js and typescript-eslint 8 are MIT-licensed development-only tooling implementing the existing coding standard; they add no shipped API/mobile runtime SDK. Task CI uses explicit T-ID selections and native DB smoke; comprehensive gates run only through the manual module workflow after required task/manual/prior-gate evidence exists. Unsupported/missing test selections fail closed. Admin availability is explicitly NOT_RUN until real T-150 scripts exist. Hosted GitHub jobs have not been executed by this local work.

## T-181 durable worker handoff

`OutboxDispatcherService.register(eventType, handler)` registers a real consumer before
`start()`. There are no active domain consumers yet; later feature tasks register them.
Unknown events remain retryable, then fail with an alert; they are never silently delivered.
Handlers receive `(event, tx)` and may return JSON completion counts. Write DB effects
through `tx` so effects and acknowledgement commit together. External deliveries are
at least once and must deduplicate by the stable `event.id`; never perform financial
updates outside the originating business transaction.

`schedule(jobType, businessDate, scopeId, dueAt, payload)` atomically persists a job and
its outbox event. Its unique `(job_type, business_date, scope_id)` preserves the first
payload/due time on replay. Dates are explicit `YYYY-MM-DD` business dates, due instants
are UTC; callers compute IST business policy server-side. Retry status/attempts/time/lease
and sanitized error live on the linked event; counts/finish time live on `job_runs`.
T-073 supplies subscription recurrence, eligibility, cutoff and the 22:30 generation alert.

Worker polls immediately at startup and every 5 seconds without overlapping ticks.
PostgreSQL time controls due/retry/lease eligibility; `SKIP LOCKED` claims one event at a
time with a 60-second token lease. Execution holds the row lock in a transaction with a
45-second timeout. Expired claims are reclaimed, handlers run at most five times, and
failures back off from 5 seconds exponentially. Errors persist only fixed codes; retry
warnings, `WORKER_DELIVERY_EXHAUSTED` and `WORKER_POLL_FAILED` are redacted operational
log alerts. Graceful shutdown drains the in-flight poll. No broker or new dependency.

Executed successfully against isolated native `supplybiz_worker_test`:
```sh
pnpm --filter @supplybiz/api prisma:generate
DATABASE_URL=postgresql://ankit@localhost:5432/supplybiz_worker_test pnpm --filter @supplybiz/api prisma:migrate:deploy
WORKER_TEST_DATABASE_URL=postgresql://ankit@localhost:5432/supplybiz_worker_test pnpm --filter @supplybiz/api exec jest --runInBand --runTestsByPath src/outbox/outbox-dispatcher.postgres.spec.ts
pnpm --filter @supplybiz/api lint
pnpm --filter @supplybiz/api typecheck
pnpm --filter @supplybiz/api build
node --test tools/checks.spec.mjs
```
Eight worker checks and four task-runner guards passed. No long-running API/worker was
started. Test clients reconnect and the dispatcher startup path is tested; actual OS-process
restart/kill is a pending manual drill. `tools/check-task.mjs T-181` now selects these tests,
using `WORKER_TEST_DATABASE_URL` or the dedicated `NATIVE_TEST_DATABASE_URL` from CI.
No HTTP contract change or API-client codegen. G0/manual PASS remain pending.

Manual verification (use only an isolated migrated test database):
1. Stop any old workers before applying migration `20261104090000_durable_worker`;
   regenerate Prisma and run `pnpm --filter @supplybiz/api dev:worker` against that DB.
2. Insert a synthetic due outbox event with an unregistered event type. Confirm it stays
   PENDING with `WORKER_HANDLER_MISSING`, increments attempts and waits until `available_at`.
3. Stop/restart the worker with the same DB. Confirm due work resumes, future rows wait,
   and a synthetic PENDING row with an expired lease is reclaimed. Run a second worker
   and confirm claims do not overlap (the focused test covers real-handler exclusion).
4. Let five attempts fail (or advance `available_at` in the test DB between attempts).
   Confirm FAILED plus `WORKER_DELIVERY_EXHAUSTED`; logs and `last_error` contain no payload.
5. Rerun the focused suite to inspect job-key deduplication, persisted counts and transactional
   rollback. Stop manual workers afterward. Rollback retains additive tables/columns and
   queued data with workers stopped; do not run the old acknowledge-only dispatcher.

## T-015 development/test verification handoff

User authorization (2026-11-04): proceed with T-015 using the existing development/test
OTP provider despite T-014/Q-09 being blocked. This exception permits session development
and verification; it does not resolve provider/DLT selection, enable production simulation,
claim real message delivery or pass G0. Mobile auth/manual Android UI belongs to T-016.

Login now reloads account status/roles after acquiring its user lock, preventing a stale
pre-lock snapshot from issuing a session for a newly blocked account or with old roles.
No HTTP contract, schema, client generation or provider behavior changed for T-015.
The new `sessions.postgres.spec.ts` boots the actual AppModule with PostgreSQL and shared
Ed25519 signing keys across independent API instances. Only delivery and Nest logging are
overridden: existing ConsoleOtpProvider captures random OTPs in test memory, with no code
logging, fixed code or HTTP backdoor. The suite closes/reboots one instance to verify durable
role/session state; an OS-process restart remains manual. Refresh reuse revokes its family
per AUTH_SECURITY §2.2 and TC-009; logout-all revokes every device's sessions.

Executed successfully (isolated native `supplybiz_sessions_test`, no tests skipped):
```sh
DATABASE_URL=postgresql://ankit@localhost:5432/supplybiz_sessions_test pnpm --filter @supplybiz/api prisma:migrate:deploy
SESSIONS_TEST_DATABASE_URL=postgresql://ankit@localhost:5432/supplybiz_sessions_test pnpm --filter @supplybiz/api exec jest --runInBand --runTestsByPath src/modules/auth/sessions.service.spec.ts src/modules/auth/sessions.http.spec.ts src/modules/auth/sessions.postgres.spec.ts
pnpm --filter @supplybiz/api lint
pnpm --filter @supplybiz/api typecheck
pnpm --filter @supplybiz/api build
node --test tools/checks.spec.mjs
```
24 session checks (8 native HTTP/DB, 5 HTTP boundary, 11 service/token checks) and 4 runner
guards pass. Checks cover TC-008/009/010/013, single-use OTP, consent timestamps/versions,
hashed refresh storage, role/account rechecks, replay, concurrent refresh and logout,
current/all-device revocation, expired sessions, blocked accounts and forged ownership.
Test fixtures/clients and the disposable private directory under
`~/.local/share/supplybiz/test-uploads` are cleaned afterward. No persistent API process
was started. T-015 is registered in `tools/check-task.mjs`; it uses SESSIONS_TEST_DATABASE_URL
or falls back to CI's dedicated NATIVE_TEST_DATABASE_URL. The entire runner was not rerun;
its selected session checks and the guard checks above were run directly.

Manual verification (pending; use this native harness in a debugger for code capture and
DB inspection, since the normal console simulation intentionally exposes no OTP):
1. Configure a migrated database ending in `_test` as SESSIONS_TEST_DATABASE_URL. Run the
   native suite above; set a breakpoint after signup in TC-013 before automatic cleanup.
   Inspect consent versions/timestamps, hashed refresh storage and the initial empty roles.
2. Step through TC-008: select Customer, add/switch to Vendor, then confirm `/me` and refresh
   preserve Vendor on the other/rebooted API instance without another login.
3. Step through TC-009: refresh once, confirm the prior access token fails, then replay the
   old refresh token and confirm REFRESH_REUSED and committed family revocation.
4. Step through TC-010: current logout leaves the second device active; logout-all makes
   its next `/me` and refresh fail. Confirm the concurrent-logout case leaves no active session.
5. Resume through cleanup. Record manual PASS separately. Real SMS/WhatsApp delivery,
   Android login UI, OS-process restart drills and G0 are not claimed by these test results.

## T-017 app configuration handoff (2026-11-04)

`GET /api/v1/config` publicly reads only the `app_config` key `mobile`, validates
`{minVersionAndroid: "0.1.0", flags: {}}`, and caches the response for 60 seconds.
Other config keys never enter this response. Versions use three numeric components
(up to six digits each, no leading zeroes, prerelease or build suffixes). Android
requests declaring `X-Platform: android` must supply `X-App-Version`; older versions
receive Problem Details `426 UPGRADE_REQUIRED`, malformed/missing versions receive
400. Config/version/health GETs remain accessible. Non-mobile callers retain their
existing behavior; version metadata never replaces authentication or authorization.
Missing/invalid policy or DB failures return a redacted 503. There is no public
config mutation. Admin edits and their authorization/audit remain T-158/T-152.
The additive migration seeds the current `0.1.0` minimum with no enabled flags.

Executed from the repository root (native PostgreSQL; four focused checks passed,
including three HTTP/real-DB smoke checks; the test restores the original policy):
```sh
pnpm --filter @supplybiz/api prisma:generate
DATABASE_URL=postgresql://ankit@localhost:5432/supplybiz_sessions_test pnpm --filter @supplybiz/api prisma:migrate:deploy
CONFIG_TEST_DATABASE_URL=postgresql://ankit@localhost:5432/supplybiz_sessions_test pnpm --filter @supplybiz/api exec jest --runInBand --runTestsByPath src/modules/content/app-config.spec.ts
pnpm --filter @supplybiz/api typecheck
pnpm --filter @supplybiz/api lint
pnpm --filter @supplybiz/api build
JAVA_HOME=/Library/Java/JavaVirtualMachines/openjdk-21.jdk/Contents/Home PATH=/Users/ankit/.pub-cache/bin:$PATH tools/codegen.sh
pnpm --filter @supplybiz/api exec tsc --noEmit --skipLibCheck --target ES2022 --module ESNext ../../packages/ts-client/src/generated/openapi.ts
node --check tools/check-task.mjs
node --test tools/checks.spec.mjs
git diff --check
```
Generation succeeded after allowing SDK-cache access; no dependency upgrades or
hand edits to generated clients. Initial fixture type errors and mobile retry/test
failures were corrected before the recorded passing checks. Generated TypeScript contract standalone typecheck passed using the API workspace compiler
(the root has no tsc executable). Task-runner guards: 4 passed. T-017 is registered for API/mobile CI; the complete task runner, hosted
CI and module gates were NOT_RUN. No API service was left running. The dedicated
test DB was migrated; other databases still require migration before normal use.
See the mobile README for Android evidence and the manual verification procedure.

## T-020 scope clarification (2026-11-04)

Status: **TODO**; the user removed document malware scanning and automated
pre-persistence Aadhaar validation from T-020 (ADR-027), clearing the prior
prerequisite blocker. Neither a scanner nor an automated masking validator is
required for this task. The masked-Aadhaar-only storage rule remains; uploaders
must supply masked documents.

Retain file type/magic-byte/size/pixel/decode validation, image EXIF stripping,
private local storage, idempotency, authorized reads and admin KYC access audit.
PDFs remain attachment-only. No application implementation or task verification
is claimed by this documentation change.

## T-020 private media handoff (2026-11-04)

Status: **READY_FOR_VERIFY** under ADR-027. `POST /api/v1/media` streams one
multipart `file` plus `purpose` into private exclusive staging, enforces the
configured byte limit (inclusive), validates JPEG/PNG/PDF signatures and decode,
bounds image pixels/time, strips image EXIF and atomically publishes a private
file with durable READY metadata. Files are 0600; directories are checked 0700
without symlinks. Invalid/interrupted uploads and failed metadata transactions
are compensated. Uploads have a 30-second receive deadline. Each upload scans
at most 100 entries per directory for staging/unreferenced files older than
24 hours; referenced files are never removed by this cleanup.

Owner/key advisory locking prevents concurrent duplicate uploads. Identical
original bytes/purpose/MIME return the same mediaId after restart; mismatches
return 422. Mapping is retained with media metadata. Authenticated owner reads
use `/media/{id}/content`; another owner gets 404. Authorized `kyc.documents`
admins use `/admin/media/{id}/content` for KYC_DOC/SHOP_PHOTO, with an append-only
DB access event before streaming. Responses are no-store/nosniff and use safe
attachment names. PDFs never render inline. No static directory is exposed.
`MediaService.requireOwnedReady` supplies the attachment ownership/purpose
check for later vendor/catalog tasks. Business attachments/discovery/UI are
implemented in those owning tasks; an unattached ID grants no public access.
T-020 omits malware scanning and automated masking checks per ADR-027; supplied
Aadhaar must already be masked. No provider verification is claimed.

Additive migrations: `20261104040000_media` and
`20261104040100_media_audit_immutable`. Apply both before starting the API on
another database. Rollback: revert application routes first and retain private
files/metadata/audit history; do not drop data or bypass retention policy.

Executed checks (PASS; native checks required sandbox escalation):
```sh
pnpm --filter @supplybiz/api prisma:generate
DATABASE_URL=postgresql://ankit@localhost:5432/supplybiz_sessions_test pnpm --filter @supplybiz/api prisma:migrate:deploy
MEDIA_TEST_DATABASE_URL=postgresql://ankit@localhost:5432/supplybiz_sessions_test pnpm --filter @supplybiz/api exec jest --runInBand --runTestsByPath src/modules/media/media.postgres.spec.ts
pnpm --filter @supplybiz/api lint
pnpm --filter @supplybiz/api typecheck
pnpm --filter @supplybiz/api build
pnpm --filter @supplybiz/api exec prisma validate --schema src/prisma/schema.prisma
pnpm --filter @supplybiz/api exec tsc --noEmit --skipLibCheck --target ES2022 --moduleResolution node ../../packages/ts-client/src/generated/openapi.ts
JAVA_HOME=/Library/Java/JavaVirtualMachines/openjdk-21.jdk/Contents/Home PATH=/Users/ankit/.pub-cache/bin:$PATH tools/codegen.sh
(cd packages/api_client && /Users/ankit/.pub-cache/bin/fvm dart analyze lib)
node --test tools/checks.spec.mjs
git diff --check
```
9 native HTTP/DB/files checks pass: image/metadata/read, restart/concurrent
replay, invalid inputs/limits, inclusive byte boundary, auth/multipart fields,
truncated stream cleanup, PDF/admin authorization/immutable access audit,
transaction rollback/file+directory symlink denial, and reference-safe cleanup.
The fixture starts real Nest HTTP servers, uses real sessions/PostgreSQL/private
files, and closes servers/removes its disposable files. No new service remains
running. The first boundary/config test setup and multipart part-count handling
were corrected before the final passing run. Codegen initially required SDK
cache access; the escalated full rerun passed. The test database also received
its previously pending T-150 migration; other databases were not migrated.

Dependency rationale: pinned busboy 1.6.0 (MIT; existing transitive dependency)
provides bounded streaming multipart parsing; pinned sharp 0.35.5 (Apache-2.0;
already present via Next.js) provides maintained native image decode/re-encode
with pixel/time bounds. Pinned pdf-lib 1.17.1 (MIT) adds PDF structural parsing
and its JS font/deflate dependencies; it adds no service/browser runtime and
avoids accepting a PDF from magic bytes alone. Its older release cadence is a
maintenance tradeoff; PDF parsing is size-bounded and delivery remains
attachment-only. @types/busboy 1.5.4 is development-only. Lockfile changes contain
no unrelated upgrades.

Manual verification (suggested; NOT yet executed):
1. Migrate your local DB, configure private persistent UPLOAD_ROOT, then start
   `pnpm --filter @supplybiz/api dev`. Use an existing local test session; live
   OTP is still subject to T-014/Q-09. POST multipart file/purpose with a bearer
   token and Idempotency-Key; confirm only mediaId/READY are returned.
2. GET `/api/v1/media/{id}/content` as owner; inspect the image/download and
   no-store/nosniff headers. Repeat as another user and unauthenticated: 404/401.
3. Repeat identical upload/key, including after restarting the API: same ID,
   one metadata/file record. Change content/purpose with that key: 422.
4. Try malformed/forged MIME, >5 MB, excessive pixels, extra fields and an
   interrupted upload: no READY metadata or staging leftovers for denied input.
5. Upload a synthetic KYC PDF. OPS/SUPER_ADMIN reads via the admin route download
   it and append an access row; SUPPORT/FINANCE are denied. Use no real identity
   documents for verification.

NOT_RUN: manual PASS, actual full-disk/device-abort drills, business attachment
and UI/discovery integration, complete task runner/hosted CI and G1 module suite.
This API-only change has no Android UI build requirement; iOS remains deferred.
The existing TASKS/LOCAL_FILE_STORAGE TC-508 reference names an upload case,
while TEST_CASES TC-508 currently names UI-kit interactions; evidence here is
explicitly TC-503 and the named security cases, not a TC-508 UI-suite pass.


## T-021 vendor profile/onboarding handoff (2026-11-04)

READY_FOR_VERIFY; FR-010/011/016, US-010/011, API portions of TC-020–022.
New source: `src/modules/vendors/{vendors.controller,vendors.dto,vendors.service,vendors.postgres.spec}.ts`,
additive `20261104120000_vendor_onboarding` migration/schema and AppModule wiring;
OpenAPI/TS/Dart clients regenerated; focused task runner registered. No new dependency.

`GET /api/v1/vendor/onboarding/categories` lists enabled supply categories (MILK first).
`POST /api/v1/vendor/onboarding/category` with `{ "categoryId": "<UUID>" }` creates an owned
profile/default settings and returns next step 2. `PUT /api/v1/vendor/onboarding/business`
requires businessName (2–80), addressLine (5–200), city/state, six-digit pincode and numeric
latitude/longitude; GSTIN is optional/validated, shopPhotoMediaId optional (null clears).
GET `/api/v1/vendor/onboarding` resumes step/data; 404 means category not yet selected.
Held + active VENDOR required, with live session and account checks. Each mutation requires
Idempotency-Key (1–120 characters); profile and owner-scoped 24-hour replay commit together.
Changing endpoint/payload under the key returns 422. No plan/trial/KYC approval is assigned.
Reviewed-business editing is reserved for T-106, with onboarding returning 409 to avoid
bypassing its re-verification workflow. Settings are returned within the profile; the
separate settings editor is outside T-021. Onboarding saves completed steps, not each keystroke.

Executed successfully from repository root (native PostgreSQL 17, test DB only):
```sh
pnpm --filter @supplybiz/api prisma:generate
DATABASE_URL=postgresql://ankit@localhost:5432/supplybiz_sessions_test pnpm --filter @supplybiz/api prisma:migrate:deploy
pnpm --filter @supplybiz/api exec prisma validate --schema src/prisma/schema.prisma
NATIVE_TEST_DATABASE_URL=postgresql://ankit@localhost:5432/supplybiz_sessions_test ABUSE_TEST_DATABASE_URL=postgresql://ankit@localhost:5432/supplybiz_sessions_test node tools/check-task.mjs T-021
PATH=/Users/ankit/.pub-cache/bin:$PATH tools/codegen.sh
pnpm --filter @supplybiz/api exec tsc --noEmit --strict --skipLibCheck --target ES2022 --moduleResolution node ../../packages/ts-client/src/generated/openapi.ts
node --test tools/checks.spec.mjs
```
Also executed in `packages/api_client`: `/Users/ankit/.pub-cache/bin/fvm dart analyze`.
Results: real API lint/typecheck/build PASS; 8 focused HTTP→DB checks PASS (concurrent
retries, app recreation/replay, field validation, PostGIS coordinates, role/owner isolation,
real upload→profile→authorized byte display, attachment rejection, transaction rollback,
reviewed-field/account blocking); 2 native readiness/provider-fail-closed smoke checks PASS;
4 task-runner guards PASS; schema validation, complete codegen, TS compilation and Dart
analysis PASS. Earlier fixture failures (development signing-key renewal on app recreation,
invalid quarantine metadata unsupported by the media schema) were corrected; final checks
pass. Initial sandbox DB/Flutter-cache denials were rerun with approval. Only the isolated
`_test` DB received migration/PostGIS; the normal development DB was not migrated.
All started check apps closed and fixture users/rows/upload files were removed.

Manual verification (suggested; NOT_RUN):
1. Apply the migration to your intended local dev DB with `pnpm --filter @supplybiz/api prisma:migrate:deploy`,
   then start `pnpm --filter @supplybiz/api dev`. Use the existing development/test login
   harness or session to hold/select VENDOR; Q-09 live SMS remains unavailable.
2. List categories, save one with a fresh key, GET onboarding: verify step 2/defaults.
3. Save business (e.g. Synthetic Dairy, 123 Test Road, Test City/Test State, 560001,
   numeric 12.97/77.59); try short name, malformed GSTIN/pincode and out-of-range coordinates:
   invalid requests must return 400 without advancing progress; valid save returns step 3.
4. Upload SHOP_PHOTO via `/media`, save its ID, GET onboarding and `/media/{id}/content`;
   confirm display. Re-login/restart API and confirm persisted fields/step. Use refresh or
   re-login after restart when development signing keys are ephemeral.
5. Retry same request/key (same response), change its payload (422), then use a different
   vendor/customer session: no profile/photo leakage and customer access denied (403).

Pending: task-specific manual PASS, T-024 app onboarding UI/restart and Android accessibility,
T-022 KYC, T-106 reviewed settings, G0/G1 comprehensive gates (NOT_RUN). This API-only task
ran no mobile platform builds; iOS validation remains deferred to T-185.
Migration rollback: stop use of the new endpoints and roll application code back while
retaining the additive tables/data; do not drop populated profiles/settings or PostGIS.

## T-022 manual KYC handoff (2026-11-05)

Local API slice: validated atomic submission at `POST /api/v1/vendor/kyc`, owned
latest revision at `GET /api/v1/vendor/kyc`, durable decision notices at
`GET /api/v1/vendor/kyc/notices`; OPS/SUPER_ADMIN pending queue/detail/decision at
`GET /api/v1/admin/kyc`, `GET /api/v1/admin/kyc/{submissionId}` and
`POST /api/v1/admin/kyc/{submissionId}/decision`. See API_SPECIFICATION T-022
for request fields, cursor, state conflicts and replay behavior. The API-client
source includes all endpoints; mobile onboarding and admin review UI belong to
T-024/T-151. The existing T-020 private content stream remains the document reader.

Supply only already-masked Aadhaar; automated masking checks remain excluded under
ADR-027. No full Aadhaar number input exists. PAN/account numbers are encrypted
with AES-256-GCM; responses/replay/audits never contain their full values. Use a
persistent, independently generated 32-byte `FIELD_ENCRYPTION_KEY` (64 hex chars)
in the local API environment; do not commit it or reuse the TOTP key. Development/
test permits this key per ENVIRONMENT_SETUP. KYC mutations in staging/production
return 503 until KMS envelope encryption is implemented/configured. This is a local
handoff, not production encryption readiness. Provider checks always remain NOT_RUN;
MANUAL_REVIEW is the verification method even after a manual VERIFIED decision.

Review status, reason/reviewer/time, vendor status, redacted append-only audit
(before/after and socket IP) and a durable owned in-app notice commit together.
Reason is retained on the immutable reviewed revision and linked by audit entity ID;
free text stays outside the general audit snapshot. Rejected cases can resubmit a
new revision; pending/approved cases cannot submit again through onboarding.
Notifications here mean persisted API-readable in-app notices. Push/SMS delivery
is NOT_RUN (T-032); no outbox event is silently discarded or marked delivered.
Retention/deletion remains Q-20. No plan/visibility/expiry policy was invented;
discovery enforcement is T-041. Do not interpret local task checks as a G0/G1 pass.

Executed successfully (repository root unless a directory is stated):
```sh
pnpm --filter @supplybiz/api prisma:generate
DATABASE_URL=postgresql://ankit@localhost:5432/supplybiz_sessions_test pnpm --filter @supplybiz/api prisma:migrate:deploy
NATIVE_TEST_DATABASE_URL=postgresql://ankit@localhost:5432/supplybiz_sessions_test ABUSE_TEST_DATABASE_URL=postgresql://ankit@localhost:5432/supplybiz_sessions_test node tools/check-task.mjs T-022
node --test tools/checks.spec.mjs
pnpm --filter @supplybiz/api exec prisma validate --schema src/prisma/schema.prisma
JAVA_HOME=/Library/Java/JavaVirtualMachines/openjdk-21.jdk/Contents/Home PATH=/Users/ankit/.pub-cache/bin:$PATH tools/codegen.sh
pnpm --filter @supplybiz/api exec tsc --noEmit --skipLibCheck --target ES2022 --module NodeNext --moduleResolution NodeNext ../../packages/ts-client/src/generated/openapi.ts
pnpm --filter @supplybiz/admin typecheck
```
Also executed from `packages/api_client`: `/Users/ankit/.pub-cache/bin/fvm dart analyze lib`.
Results: 9 focused real HTTP/PostgreSQL/upload checks, 2 native runtime smoke checks
and 4 runner guards PASS; API lint/typecheck/build, schema, TS/Dart generation and
client analysis/compilation and admin consumer typecheck PASS. The first expanded
suite exposed a stale synthetic token after API restart; reissuing it fixed the
fixture. A final audit assertion also caught a missing socket-IP argument in the
decision controller; that connection is fixed and the final nine checks pass. Earlier sandbox migration/codegen attempts
failed; reruns with approved access succeeded. Only the dedicated test DB migration
was applied; application/dev DB migration was NOT_RUN. Synthetic immutable test
records remain in that test DB; temporary private upload folders were removed.
No newly started service/check process remains running.

Manual verification (suggested, NOT executed; use synthetic details):
1. Configure the local encryption key, apply migrations to the intended local dev
   DB and start the API with `pnpm --filter @supplybiz/api dev`. Use existing
   T-015/T-150 development login/provisioning instructions, complete category/
   business onboarding and upload three distinct already-masked KYC attachments.
2. Submit valid bank/PAN/document data with a fresh Idempotency-Key. Verify
   MANUAL_REVIEW/NOT_RUN; retry across API restart with that key and verify the
   same revision; mismatch confirmation/IFSC must fail without saving a case.
3. As OPS, load the pending queue and private document streams. Reject with a
   reason, check vendor status/reason/notice, and resubmit a fresh revision.
4. As SUPER_ADMIN, approve the new revision; verify VERIFIED, MANUAL_REVIEW and
   NOT_RUN, exactly one notice, and before/after/actor/IP in the audit viewer.
   SUPPORT/FINANCE decisions and missing CSRF must be denied.

Manual PASS, T-024/T-151 screens/accessibility, live notifications, staging/production
KMS and G0/G1 remain pending; no mobile native checks were needed for this API task.
iOS testing remains deferred under ADR-025. Migration is additive: rollback API
code while preserving review/audit data; do not drop evidence tables to roll back.

## T-084 plan entitlement implementation handoff (2026-11-11)

READY_FOR_VERIFY. ADR-029 policy is implemented as a reusable PlanGuard and
transactional PlanEntitlementsService. SessionGuard runs before PlanGuard;
the guard derives the vendor from the authenticated active vendor role.
Business mutations must also call requireFeature/requireOperation inside their
own transaction so a concurrent expiry/downgrade cannot bypass authorization.
Those methods supplement existing ownership/order-state/cutoff rules.

Assignment validity uses database time after the vendor-row lock (start inclusive,
end exclusive), with no trial or grace. The approved tier allowlist excludes
wallet/settlement and undefined support actions. Customer creation/reactivation
now checks effective validity and capacity under that same lock. Never-assigned
vendors retain 50 setup slots; assigned caps stay 100/250/500/1000. Expiry cannot
restore setup access; over-cap downgrades keep all rows and block growth until
below the new cap. Customer reads/edits/inactivation remain available. Stock
opening, adjustments and quantity-changing stockQty PATCH require BUSINESS+;
zero-stock setup and edits with unchanged quantity remain available. Existing
delivery/reversal stock changes remain subject
to their owning transaction's order/financial rules.

The additive vendor_plan_assignments table requires catalog/admin/audit links,
valid dates/reason and one non-superseded row per vendor. Effective grants require
matching ADMIN/PLAN_ASSIGNED/VENDOR audit evidence. T-103 must implement actual
authorized, idempotent assignment/extension writes: lock vendor, supersede current
assignment, write audit/assignment and update assigned_customer_limit atomically.
No public assignment endpoint, production default assignment, billing or fake
revenue was added. Test grants live only in test/fixtures/plans.ts, excluded from
the production build. The fixture guard routes exist only in the testing module.

Executed in apps/api (PowerShell; local binaries avoid a stalled pnpm launcher):

```powershell
.\node_modules\.bin\prisma.cmd generate --schema src/prisma/schema.prisma
$dbLine = Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl = [UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path = '/supplybiz_service_area_test'
$env:DATABASE_URL = $taskUrl.Uri.AbsoluteUri
.\node_modules\.bin\prisma.cmd migrate deploy --schema src/prisma/schema.prisma
$env:NATIVE_TEST_DATABASE_URL = $taskUrl.Uri.AbsoluteUri
$env:CATALOG_TEST_DATABASE_URL = $env:NATIVE_TEST_DATABASE_URL
$env:NODE_ENV = 'test'
$env:OTP_DELIVERY_MODE = 'disabled'
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/plans/plans.postgres.spec.ts src/modules/customers/customers.postgres.spec.ts src/modules/catalog/catalog.postgres.spec.ts
.\node_modules\.bin\jest.cmd --config test/jest-e2e.json --runInBand --testTimeout=60000 --runTestsByPath test/native-runtime.e2e-spec.ts
.\node_modules\.bin\eslint.cmd src test scripts jest.config.ts --max-warnings=0
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
```

From repository root: `node --test tools/checks.spec.mjs` and `git diff --check`.
Results: 30 focused native checks (12 plan, 8 customer, 10 catalog), 2 runtime
smokes and 5 runner guards PASS; lint/typecheck/build/schema PASS. The first native
run was blocked by sandbox ACL inspection; permitted reruns used the existing
Windows private-storage checks. Test expectations were corrected for the public
problem-detail envelope and disabled-user 403; retained synthetic fixture mobile
IDs were made unique across reruns. The final focused test log is in the host
temporary directory as supplybiz-t084-focused.log. No client contract changed;
OpenAPI/client generation NOT_RUN (unneeded). Only the isolated test DB migration
was applied; dev/staging/production migrations NOT_RUN. Test servers were closed;
pre-existing services were preserved. Synthetic append-only audit/stock fixtures
remain in the isolated DB.

Manual verification (suggested, NOT executed; dedicated local _test DB only):
1. Apply the migration to that isolated DB, start the API using its configuration
   and authenticate a synthetic vendor using the existing T-015 instructions.
   Create customers through the API: slot 50 succeeds and slot 51 returns 422
   PLAN_CUSTOMER_LIMIT with support guidance. No default assignment is created.
2. For this test DB only, use a ts-node REPL to import PrismaService and
   assignPlanFixture from test/fixtures/plans. Call the fixture in a transaction
   for that vendor with BASIC, then BUSINESS. Verify the displayed cap changes
   100 to 500 and stock adjustments/opening quantities require BUSINESS+.
3. Use the fixture's optional start/end Dates to assign an already-expired plan.
   Verify create/reactivate return 403 PLAN_FEATURE_LOCKED, reads/edits remain,
   and the count/records are retained. Renew to BASIC and verify capacity returns.
4. With more than 100 active synthetic customers under BUSINESS, assign BASIC.
   Verify no records are removed, new additions/reactivations are blocked, and
   growth resumes only below 100. Repeat attempts using another vendor's token
   and confirm ownership denial. Stop manually started processes afterward.

Remaining: T-103/T-156 actual admin workflow; downstream orders/POS/subscriptions/
generation/settlement/reports must call the transaction hooks as implemented.
Manual PASS and G0/G1 remain pending. Mobile/iOS checks NOT_RUN (API task; iOS
deferred under ADR-025). Preserve assignment/audit data during code rollback;
do not delete history or clear the projection to regain setup access.

## T-103 audited plan assignment implementation handoff (2026-11-11)

The API now supplies GET /vendor/plans and /vendor/plan, plus plans.manage-gated
GET /admin/plans and /admin/vendors/{id}/plan. Catalog names/prices/popularity
come from the database; approved tier caps/features are server-owned. Vendor
responses omit the internal assignment reason and admin/audit identifiers.
SUPER_ADMIN and FINANCE may POST /admin/vendors/{id}/plan-assignments with
{planId, startsAt, endsAt, reason}; extend the current assignment with POST
/admin/vendors/{id}/plan-assignments/{assignmentId}/extend and {endsAt, reason}.
Both require a live bearer session, matching X-CSRF-Token and Idempotency-Key.

Authorization/session, permanent actor-scoped replay, vendor lock, before/after
audit, assignment history, effective customer-limit projection and reminder jobs
share one transaction. A replay cannot bypass a revoked role/session. Changed
payload/path returns 422; failed writes reserve no key. Extensions preserve the
old record, retain its start and create a new current assignment ID with a later
end. End must be after start and DB now. New assignments replace the current row
immediately; future dates show SCHEDULED without paid/new-business access until
start. Previously authorized history/settlement/existing-order operations remain
subject to their normal domain rules. No trial/grace, fallback plan, automatic
customer deletion, checkout, invoice or revenue write is introduced.

No API timer is added. Existing worker/outbox leases execute persisted 7/3/1-day
and expiry jobs scheduled relative to the assignment end. Due stages before the
grant/start are omitted; restart catches up the latest meaningful stage and
skips obsolete stages or superseded assignments. Notification source identity
prevents duplicate inbox rows; expiry uses PLAN_EXPIRED. Actual provider push
delivery is NOT_RUN; notification preferences/ownership checks remain in force.

Executed from apps/api (PowerShell; credentials read locally without printing):

```powershell
.\node_modules\.bin\prisma.cmd generate --schema src/prisma/schema.prisma
$dbLine = Get-Content .env | Where-Object { $_ -match '^DATABASE_URL=' } | Select-Object -First 1
$taskUrl = [UriBuilder]::new(($dbLine -replace '^DATABASE_URL=', '').Trim('"', "'"))
$taskUrl.Path = '/supplybiz_service_area_test'
$env:DATABASE_URL = $taskUrl.Uri.AbsoluteUri
.\node_modules\.bin\prisma.cmd migrate deploy --schema src/prisma/schema.prisma
$env:NATIVE_TEST_DATABASE_URL = $taskUrl.Uri.AbsoluteUri
$env:ADMIN_TEST_DATABASE_URL = $env:NATIVE_TEST_DATABASE_URL
$env:NODE_ENV = 'test'
$env:OTP_DELIVERY_MODE = 'disabled'
.\node_modules\.bin\jest.cmd --runInBand --testTimeout=60000 --runTestsByPath src/modules/plans/plan-assignments.postgres.spec.ts src/modules/plans/plans.postgres.spec.ts src/modules/admin-auth/admin-auth.postgres.spec.ts
.\node_modules\.bin\jest.cmd --config test/jest-e2e.json --runInBand --testTimeout=60000 --runTestsByPath test/native-runtime.e2e-spec.ts
.\node_modules\.bin\eslint.cmd src test scripts jest.config.ts --max-warnings=0
.\node_modules\.bin\tsc.cmd --noEmit
.\node_modules\.bin\tsc.cmd -p tsconfig.build.json
.\node_modules\.bin\prisma.cmd validate --schema src/prisma/schema.prisma
.\node_modules\.bin\tsc.cmd --noEmit --skipLibCheck --target ES2022 --module NodeNext --moduleResolution NodeNext ../../packages/ts-client/src/generated/openapi.ts
```

From root: `& 'C:/Program Files/Git/bin/bash.exe' tools/codegen.sh`,
`node --test tools/checks.spec.mjs`, `git diff --check`.
From packages/api_client: `flutter.bat analyze lib`.
From apps/admin: `.\node_modules\.bin\tsc.cmd --noEmit`.

Results: 30 focused native checks (9 assignment/reminder, 12 entitlement, 9 admin
auth including production Next.js BFF), 2 runtime smokes and 5 runner guards PASS.
API lint/typecheck/build/schema, TS/Dart generation, TS client compile, Dart
client analysis and admin consumer typecheck PASS. Manual PASS/G0/G1 pending.

Native checks used permission for Windows ownership/ACL inspection. The existing
admin-auth fixture needed private ACL initialization and a longer production
Next.js startup allowance; its real BFF login/TOTP/logout smoke is included.
The stalled Windows pnpm.cmd version probe was cancelled; local binaries and
canonical Bash codegen completed. TS/Dart clients were regenerated from source.
Only the isolated _test DB migration was applied; dev/staging/production migration
is NOT_RUN. Immutable synthetic fixtures remain in that DB; test servers were
closed and pre-existing services preserved. Focused output is in the host temp
directory as supplybiz-t103-focused.log.

Manual verification (suggested, NOT executed):
1. Apply the migration to the intended local dev DB and start API/worker using
   the existing instructions. Use a synthetic vendor and a real local FINANCE
   or SUPER_ADMIN login/TOTP session; capture its CSRF token locally.
2. Read GET /admin/plans, assign a catalog plan with timezone-qualified dates,
   reason and fresh key. Check GET /vendor/plan and the audit viewer; repeat the
   request with the same key and confirm the same ID and one audit/grant.
3. Extend the current ID with a later end. Verify the returned ID changes, the
   old row/audit remains and vendor validity/cap reflect the new current record.
   Attempt a stale ID, wrong CSRF, changed payload/key and SUPPORT session.
4. Downgrade a synthetic vendor above the new cap. Verify every customer remains,
   additions/reactivations are denied and permitted existing business continues.
5. In the isolated test DB only, inspect the 7/3/1/expiry jobs and use the focused
   job drill to dispatch due stages. Verify one inbox entry per stage, expired
   new-business locks and successful renewal. Stop manually started processes.

T-156 still owns admin catalog editing/screens; T-105 owns the mobile plan UI.
Downstream domain services must use T-084's transactional operation hooks.
Manual PASS, live push and G0/G1 remain pending. Android/iOS builds NOT_RUN for
this API task; iOS validation remains deferred by ADR-025.
