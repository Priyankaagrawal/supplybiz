# T-192: Vendor-owned delivery-slot cutoffs

12 December 2026. ADR-041 implements the user's selected option: each Vendor
edits a separate same-day order cutoff for each delivery slot in Settings.

## Behavior and configuration

Vendor Settings > Delivery settings has a separate-cutoff switch and one IST
cutoff field for each configured slot. Cutoffs must be before their slot starts.
Shared-cutoff mode remains available. Existing Vendors retain their settings;
old clients omitting the optional field preserve matching overrides.

The specifically authorized testing Vendor now has 07:00-09:00 / 06:00 and
17:00-19:00 / 16:00. These are not global defaults. An audited operator update
preserved other settings. The earlier approved Customer-address pincode remains
covered. No account verification, plan, link, address coordinates or ledger was
changed. No order or subscription was placed for the real account pair.

Today offers only slots whose cutoff has not passed; future permitted dates
retain all slots. Server quote and submission recheck availability. Recurring
subscription D-1 change/cancellation and nightly generation rules are unchanged.

## Automated verification

| Scenario | Expected and actual result | Status/evidence |
|---|---|---|
| Exact 06:00 and 16:00 IST boundaries | Morning closes at 06:00; evening remains until 16:00; today disappears after both close; tomorrow keeps both | PASS: native PostgreSQL HTTP tests |
| Late cached checkout | Quote and order submission reject expired slot; no order persisted | PASS: native PostgreSQL HTTP tests |
| Invalid settings | Duplicate, unknown, null nested entry, cutoff at/after slot start and uncovered slots rejected | PASS: native PostgreSQL HTTP tests |
| Persistence, role and tenant isolation | Owned save/reload; Customer forbidden; another Vendor isolated | PASS: native PostgreSQL HTTP tests |
| Legacy and replay compatibility | Omitted overrides preserved; explicit empty list uses shared fallback; identical retry replay | PASS: native PostgreSQL HTTP tests |
| Customer date/slot transition | Today selects evening only; future allows morning; switching back resets expired selection | PASS: Flutter controller test |
| Vendor Settings at 200% text | Paired inputs display and save exact values without layout exceptions | PASS: Flutter widget test |
| Interrupted settings save | Recreated controller retries identical per-slot payload and Idempotency-Key | PASS: Flutter test |
| Existing checkout/on-behalf interactions | Existing order fixtures and interactions pass | PASS: affected Flutter suite |
| Recurring subscription regression | Existing Customer/Vendor subscription workflows pass | PASS: 18 Flutter tests |
| Static and build checks | API typecheck/lint/build, Admin typecheck, mobile analyze, generated Dart client analyze | PASS |
| Testing APK | Universal debug build, embedded API URL and new feature strings, ZIP integrity, package metadata, signature and same update certificate | PASS |
| Live runtime | Updated local API and public API readiness 200; existing public Admin login 200 after transient Cloudflare reconnection | PASS |

API: 29 tests / 3 suites pass; logs/results in
`build/software-audit/final/slot-cutoffs-final-*`.
Affected Flutter suites: 22 pass; final settings retry recheck: 9 pass.
These counts overlap and are not additive coverage claims. Logs are under
`build/slot-cutoffs-20261212/`. Contracts and clients were generated from source;
the additive migration was applied to local testing databases after private
backups. No production deployment was performed.

APK: `build/testing-20261212/SupplyBiz-debug-slot-cutoffs.apk`.
API: `https://familiar-county-sunday-minister.trycloudflare.com/api/v1`.
Package: `in.supplybiz.mobile.dev`, minimum Android SDK 24. Existing testing
build signing certificate matches, allowing an update without uninstalling.

## Manual acceptance still required

Install the updated testing APK as an update. In the Vendor account, open
Settings > Delivery settings, verify both configured slot cutoffs, edit a cutoff,
save and reopen. Check a Customer order for today and tomorrow; expired slots
must not be offered today. Repeat Vendor order-on-behalf selection. A fresh quote
or submission must reject any slot that expired while the screen was open.
Use dummy accounts for actual order placement. Confirm existing subscription
setup still works. Physical-handset acceptance and Android TalkBack are pending;
passing host tests and an APK build do not certify those checks.

The Quick Tunnel needs this computer, its database, API and cloudflared process
running. It is temporary. Production legal/provider/KMS blockers tracked in the
existing audit remain separate. T-192 is not DONE without the user's manual PASS.
