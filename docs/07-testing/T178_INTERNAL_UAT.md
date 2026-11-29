# T-178 internal synthetic-account UAT

## Continuation — 2026-11-29

Status: **READY_FOR_VERIFY** for manual UAT. No manual acceptance, external beta,
live-provider delivery or G5/G6 completion is claimed.

The connected CPH2661 / Android 16 resolves the device prerequisite. The old
`supplybiz_sessions_test` is still incomplete; `supplybiz_manual_test` has ledger
schema but only migrations through 2026-11-17. Created a **separate**
`supplybiz_uat_test`, applied all 49 checked-in migrations, and installed the
checked-in ledger/privacy grants for existing `supplybiz_manual_app` with separate
non-login ledger owner `supplybiz_uat_ledger_owner`. Existing databases and global
login-role settings were preserved. Runtime login verifies ledger INSERT=true,
UPDATE/DELETE/TRUNCATE/TRIGGER=false; the rehearsal also runs `assertPrivileges`.

The native HTTP/PostgreSQL rehearsal now **PASSES (1 case)** with all expected
stock/debit/claim/replay/role/foreign-customer/report assertions below. Two fixture
errors were corrected: nonempty address line2 and a synthetic Indian mobile in
the format required when checkout creates the vendor-customer link. Neither was
an application defect. No live OTP, push, payment or admin-grant UI is inferred.

Final API typecheck/build/lint and targeted Flutter analysis PASS. Android test
APK build and all **four native scenarios PASS** on CPH2661 / Android 16 (the
runner also counts its teardown). Native scenarios finish in about 20 seconds;
installation time is excluded and is not a performance measurement.
The first Android build failed because local package configuration lacked the
already-declared/locked `qr`; `flutter pub get --enforce-lockfile` restored it
without changing manifests/lockfiles. No dependency upgrades or API codegen.

Executed from repository root (database writes target only the new DB):

```sh
createdb supplybiz_uat_test
DATABASE_URL=postgresql://ankit@localhost:5432/supplybiz_uat_test pnpm --filter @supplybiz/api prisma:migrate:deploy
psql -X -v ON_ERROR_STOP=1 -d supplybiz_uat_test -c "GRANT CONNECT ON DATABASE supplybiz_uat_test TO supplybiz_manual_app; GRANT USAGE ON SCHEMA public TO supplybiz_manual_app; GRANT SELECT,INSERT,UPDATE,DELETE ON ALL TABLES IN SCHEMA public TO supplybiz_manual_app; GRANT USAGE,SELECT ON ALL SEQUENCES IN SCHEMA public TO supplybiz_manual_app; REVOKE ALL ON TABLE public._prisma_migrations FROM supplybiz_manual_app"
psql -X -d supplybiz_uat_test -v runtime_role=supplybiz_manual_app -v ledger_owner=supplybiz_uat_ledger_owner -f tools/ledger-grants.sql
psql -X -d supplybiz_uat_test -v runtime_role=supplybiz_manual_app -f tools/privacy-grants.sql
UAT_TEST_DATABASE_URL=postgresql://supplybiz_manual_app@localhost:5432/supplybiz_uat_test pnpm --filter @supplybiz/api exec jest --config test/jest-e2e.json --runInBand --runTestsByPath test/internal-uat.e2e-spec.ts
pnpm --filter @supplybiz/api typecheck
pnpm --filter @supplybiz/api build
pnpm --filter @supplybiz/api lint
NODE_ENV=test DATABASE_URL=postgresql://supplybiz_manual_app@localhost:5432/supplybiz_uat_test UPLOAD_ROOT=/Users/ankit/SupplyBizT178/android-readiness OTP_DELIVERY_MODE=disabled FCM_ENABLED=false PORT=3018 pnpm --filter @supplybiz/api dev
curl --silent --fail http://127.0.0.1:3018/api/v1/health/ready
```

The API health probe returns strict database/storage UP. No worker was started.
UAT fixtures remain synthetic, their sessions revoked and categories hidden.

Executed from `apps/mobile` using Flutter 3.35.7 / Dart 3.9.2:

```sh
/Users/ankit/fvm/versions/3.35.7/bin/flutter pub get --enforce-lockfile
/Users/ankit/fvm/versions/3.35.7/bin/flutter analyze --no-pub integration_test/internal_uat_test.dart
/Users/ankit/Library/Android/sdk/platform-tools/adb -s 192.168.1.34:45917 reverse tcp:3018 tcp:3018
/Users/ankit/fvm/versions/3.35.7/bin/flutter drive --debug --no-dds --flavor dev -d 192.168.1.34:45917 --target=integration_test/internal_uat_test.dart --driver=test_driver/performance_driver.dart --dart-define-from-file=config/dev.json --dart-define=API_BASE_URL=http://127.0.0.1:3018/api/v1 --no-pub --android-project-arg=kotlin.incremental=false --no-android-gradle-daemon
```

That command built the APK, but its IP-transport installer stalled and was
terminated (exit -15, not a test PASS). The existing mDNS transport responded;
its transfer finished but Android required the user to approve installation.
After the user approved it, this exact retry completed with driver exit 0:

```sh
/Users/ankit/Library/Android/sdk/platform-tools/adb -s adb-a67b196a-X5acm5._adb-tls-connect._tcp reverse tcp:3018 tcp:3018
/Users/ankit/fvm/versions/3.35.7/bin/flutter drive --debug --no-dds --flavor dev -d adb-a67b196a-X5acm5._adb-tls-connect._tcp --target=integration_test/internal_uat_test.dart --driver=test_driver/performance_driver.dart --use-application-binary=build/app/outputs/flutter-apk/app-dev-debug.apk --dart-define-from-file=config/dev.json --dart-define=API_BASE_URL=http://127.0.0.1:3018/api/v1 --no-pub
```

The APK is preserved at ignored `apps/mobile/build/t178-uat-debug.apk`, SHA-256
`d8e2224f07eb41868d3228cf4e60a9589ab0dbb24314888de3bd13559580eab1`.
The POS scenario emits the existing Drift multiple-handle warning while testing
two coordinated storage handles; no warning suppression or test exemption added.

`internal_uat_test.dart` composes four existing native scenarios: actual host
API/PostgreSQL/private-storage readiness and signed-out shell, encrypted checkout
retry/recreation, encrypted delivery recovery/FIFO/conflict and encrypted POS
retry/shared-worker/logout. The last three use **simulated HTTP** and 200% test
text scaling, not a live customer/vendor UI→API→DB acceptance journey. The
separate API rehearsal above uses real HTTP/PostgreSQL. TalkBack is disabled
(`enabled_accessibility_services=null`); manual reader acceptance is NOT_RUN.
Full role/login/subscription/admin/browser/CSV/privacy UAT and G5/G6/manual PASS
remain pending. External beta scheduling is separate. iOS remains DEFERRED.

The five manual verification steps at the end remain required; replace the old
DB URL there with the new isolated runtime URL above. Use the existing test-only
`test/mobile-auth-harness.ts` with debugger capture for synthetic login; never
log/persist OTPs or relax production authentication. For the regular development
app, use the existing mobile run command targeting `lib/main_dev.dart` and
`--dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1`, with phone port 3000
mapped to that test-only auth harness. These are suggested manual setup steps,
not commands executed as part of this smoke; synthetic login still requires
debugger inspection per the harness instructions. The automated API fixtures
have revoked sessions and are not reviewer login accounts.

Cleanup executed (own processes only): stopped API PID 3576 with SIGTERM, verified
its session exited; force-stopped the smoke app; removed reverse port 3018 and
verified no mapping/app PID remains. The pre-existing ADB server/connections stay
running. Attempted `adb uninstall in.supplybiz.mobile.dev` returned
`DELETE_FAILED_INTERNAL_ERROR`: the stopped smoke APK remains installed and may
be removed manually or replaced by a normal development build. No device setting
was changed to bypass that failure. Removed the empty `kyc`, `media`, `staging`
directories and their own readiness root with `rmdir`. Retained only the isolated
test DB, synthetic immutable fixtures and local build artifacts for reproduction.

```sh
/Users/ankit/Library/Android/sdk/platform-tools/adb -s adb-a67b196a-X5acm5._adb-tls-connect._tcp shell am force-stop in.supplybiz.mobile.dev
/Users/ankit/Library/Android/sdk/platform-tools/adb -s adb-a67b196a-X5acm5._adb-tls-connect._tcp uninstall in.supplybiz.mobile.dev
/Users/ankit/Library/Android/sdk/platform-tools/adb -s adb-a67b196a-X5acm5._adb-tls-connect._tcp reverse --remove tcp:3018
kill -TERM 3576
rmdir /Users/ankit/SupplyBizT178/android-readiness/kyc /Users/ankit/SupplyBizT178/android-readiness/media /Users/ankit/SupplyBizT178/android-readiness/staging /Users/ankit/SupplyBizT178/android-readiness
git diff --check
```

## Historical attempt — 2026-11-28

Status: **BLOCKED**, no manual UAT PASS and no G5/G6 claim. The selected local
`supplybiz_sessions_test` database does not contain `public.ledger_entries`.
Provide a current migrated dedicated local `_test` database with the restricted
runtime ledger privileges described in [API README](../../apps/api/README.md)
and [ledger grants](../../tools/ledger-grants.sql). This attempt did not apply
migrations, create a database, reset data or alter database roles/grants.

Selection followed ROADMAP order: T-014 remains blocked by Q-09; T-175 by Q-02;
T-176 requires T-175. T-177 package completion needs unresolved publisher choices
(including category in DEPLOYMENT_OPERATIONS §4), real public privacy/deletion
URLs (Q-33), contacts (Q-30) and working reviewer access (Q-09).
T-178's gate-only G5 prerequisites T-017/T-018/T-122 are READY_FOR_VERIFY, allowing
provisional implementation under ADR-030. G5 itself remains NOT RUN.

## Rehearsal added

`apps/api/test/internal-uat.e2e-spec.ts` exercises one synthetic cross-module
HTTP/PostgreSQL journey: place/replay a cash-on-delivery order, accept and deliver
without collection, reload both roles, submit/replay a cash payment claim, confirm
it twice with the same key, and compare both Khata balances with stock, immutable
debit/credit counts and report totals. Wrong-role mutation and foreign-customer
order access are rejected. References: TC-080/087/095/245/500.

Expected values: 2 × 12,345 paise + 500 delivery = 25,190 paise; stock 12 → 10;
one delivery movement and debit; unconfirmed claim leaves due 25,190; confirmed
claim produces one credit, due zero and report receipts 25,190. These are
assertions to execute, **not observed outcomes** from this blocked attempt.

The harness fails rather than skips when its DB URL is missing/unsafe; it accepts
only loopback PostgreSQL `_test` URLs without URL overrides. Missing ledger schema
fails before application startup or fixtures. Existing authZ, DTO validation,
idempotency, rate limits and ledger privilege checks stay enabled. OTP/push are
disabled; accounts/sessions, KYC status and plan grants are direct synthetic test
fixtures, not evidence of login, manual KYC, admin grant UI or provider delivery.
Successful/partially completed future runs retain synthetic financial fixtures,
hide their category and revoke their sessions; they never delete ledger entries.
Own application/DB handles and unique private upload directory are cleaned up.

## Commands executed and results

From repository root on macOS arm64, Node 26.13.0; pnpm reported 9.12.0:

```sh
pnpm --filter @supplybiz/api prisma:generate
pnpm --filter @supplybiz/api typecheck
pnpm --filter @supplybiz/api build
pnpm --filter @supplybiz/api lint
UAT_TEST_DATABASE_URL=postgresql://ankit@localhost:5432/supplybiz_sessions_test pnpm --filter @supplybiz/api exec jest --config test/jest-e2e.json --runInBand --runTestsByPath test/internal-uat.e2e-spec.ts
/Users/ankit/Library/Android/sdk/platform-tools/adb devices
/Users/ankit/Library/Android/sdk/platform-tools/adb kill-server
git diff --check
```

Prisma regeneration, final typecheck/build/lint and diff check: PASS. No tracked
schema or generated client changed. Initial compilation failed on stale installed
Prisma types and a missing fixture `line2`; regenerated current local Prisma and
corrected the fixture. Native run then failed on the absent ledger table; final
run fails explicitly with `UAT_DATABASE_NOT_READY` before fixture writes. **Zero
completed native journey checks**, no application defect established. Local DB
and ADB access required sandbox escalation; no security check was bypassed.
ADB discovery succeeded with no connected devices. Stopped the ADB server started
by this attempt. Android build/UI/offline/TalkBack UAT: NOT_RUN (no device and DB
prerequisite unmet). iOS: DEFERRED per ADR-025. No full suite/module gate, live
provider, external beta or store action executed.

## Manual verification after environment preparation

1. Supply a dedicated, migrated local test DB and restricted runtime login;
   set `UAT_TEST_DATABASE_URL` privately and rerun the exact Jest command above.
   Require a passing journey, not just a passing preflight. Never use production.
2. On Android against a separate synthetic dev/staging environment, log in as a
   customer and vendor; use the actual admin UI to approve vendor KYC and assign
   BUSINESS with an audit reason. Create milk at ₹123.45, stock 12, delivery ₹5.
   Use a customer address inside coverage and an available server-offered date.
3. Place two packs for ₹251.90, accept/deliver without collection, and restart both
   role sessions. Confirm delivered order, stock 10 and matching ₹251.90 due.
   Queue/retry one supported offline delivery and verify it cannot duplicate debt.
4. Customer records a ₹251.90 cash claim. Confirm due stays unchanged until vendor
   approval; retry approval and verify one credit, zero due and matching reports.
   Also check a second customer cannot read the first customer's order.
5. Record device/build/provider mode and observed outcomes for subscription
   creation → approval → generation, POS/offline restart, CSV sharing, plan expiry,
   privacy/deletion and TalkBack/200% journeys using owning-task handoffs. Log
   P0/P1 defects with reproduction steps before any manual UAT acceptance.

Manual result: **NOT_RUN**. Reviewer/date/device/build: unassigned. Defects: none
established by this preflight-only attempt; this does not assert no P0/P1 defects.
Full UAT coverage, manual PASS, module gates and external beta remain outstanding.
