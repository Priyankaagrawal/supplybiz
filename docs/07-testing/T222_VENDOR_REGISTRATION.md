# T-222 Vendor registration, trial and optional profile

READY_FOR_VERIFY, 2026-12-26. User approved implementation of the design after
the existing mobile-number/OTP screens. Those screens and backend authentication
sources are unchanged (20 protected source hashes). Role selection, consent,
session/account/role guards remain. Customer screens are unchanged.

Registration now collects owner/business/category/PIN/address/city in one form.
Verified session mobile is read-only. Existing PIN assistance fills city/state/
approximate coordinates, with manual/GPS correction in Review location details.
Coordinates/state remain required for existing serviceability safeguards. A busy
lookup stays enabled until completion, preventing cancellation by its own busy UI.
An invalid/disabled saved category remains unselected instead of crashing.

PUT /vendor/onboarding/register atomically writes vendor/owner and one SYSTEM
audited Basic trial for exactly 30 days from the database clock. Legacy registration
endpoints stay compatible. Registration retries, edits and expired/other existing
assignments cannot renew the trial. Historical grants remain unchanged. Show real
Vendor ID and trial validity, then optional profile or Skip to Dashboard. Restarting
the app resumes the registered account on Dashboard; missing profile sections can
be completed from the dashboard card or Settings. No KYC submission is fabricated.

PUT /vendor/onboarding/optional-profile independently saves owned shop media,
owner name and optional bank details. Account confirmation, ownership, optimistic
version, role/suspension, idempotency and secure-screen protections apply. Only
masked bank suffix/status is returned. Bank payload uses existing guarded field
encryption; plaintext never enters audit/idempotent responses. Successful sensitive
local drafts are cleared. Profile changes also advance the shared settings version
to reject stale business/settings writes. New private fields are cleared by privacy
erasure. Production KMS safeguards remain; no production encryption fallback.

Registration, profile completion, plan and KYC are independent. Admin list/detail
shows factual lifecycle badges. KYC remains optional for dashboard/discovery/orders
and paid-plan continuation; approval still controls Verified. Existing secure KYC
submission/review remains available in Settings, including first submission and
reverification. Settlement/payout providers/endpoints are not introduced or enabled
by saving a bank profile. Existing manual paid-plan activation, Basic limits,
expiry restrictions, history retention and coverage rules remain.

Verification: 41 HTTP/PostgreSQL/lifecycle checks, 38 mobile/controller/router/UI/
dashboard checks and 3 admin rendering checks pass (82 unique focused cases).
The six optional-profile/registration native checks pass again after adding shared
settings-version protection. Final render checks pass. Clean mobile analysis,
API typecheck/build/lint, admin typecheck/lint. Native regression includes existing
vendor onboarding/service area, admin access/management and registration/discovery.
Tests cover concurrent/restarted retries, atomic rollback, forged identity/plan/
KYC input rejection, private bank storage, cross-account media, stale versions,
skip without writes, draft failure, PIN lookup, old router/KYC validation, incomplete
card visibility, 390px and 320px/200% layouts. No screenshot baseline refresh.

Additive migration 202612260001_optional_vendor_profile was applied only to the
authorized local test database. No historical data backfill or production action.
Contract and TypeScript/Dart clients regenerated through existing generators.
Windows client generation retained the identical loaded Prisma engine while
generating standard client sources/types; API build passes. The running older API,
worker and tunnel were not restarted. API output is staged in this build folder's
api-dist. Activate that staged API before packaging/testing this UI against the
running development endpoint. No APK was built in this task.

Review: build/t222-vendor-registration/review.html. Evidence: verification.json,
scope.json, native.log, profile.log, mobile.log, final-renders.log, analysis.log,
api-lint.log, admin-tests.log, admin-types.log, admin-lint.log, types.log, build.log,
migrate.log, prisma-default.log and generated-client logs. Manual Android review
of registration/retry, optional photo/bank upload, Skip/resume, dashboard card,
KYC and expiry remains pending. Keep READY_FOR_VERIFY until manual PASS.

Requested APK 2034 follow-up (2026-12-26): this UI is now packaged and the staged
T-222 development API is active on port 3000. Healthy Cloudflare tunnel/worker/data
retained; migration was already applied. Packaging/signature/update/16KB/source/
UI/assets/API URL and 12 runtime checks pass. Manual Android PASS pending.
Handoff: `build/testing-20261226-onboarding-v2034/README.md`.

T-223 runtime correction (2026-12-26): OTP verification returned 200, but the following vendor profile read failed with Prisma P2022. The active API database differed from the native-test database and lacked migration 202612260001_optional_vendor_profile. Applied only that reviewed additive migration to the active local development database using the existing operator credential; no business records or privileges changed. Profile reads pass for three active vendors; live GET /vendor/onboarding now returns 200. Added tools/check-development-api-schema.cjs and wired the active development launcher to fail before startup if migrations/profile columns are missing. APK 2034 remains valid; no rebuild or OTP/UI change required. READY_FOR_VERIFY; user retry confirmation pending.
