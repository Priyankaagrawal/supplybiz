# T-223 Post-OTP vendor profile failure

READY_FOR_VERIFY, 2026-12-26.

T-223 runtime correction (2026-12-26): OTP verification returned 200, but the following vendor profile read failed with Prisma P2022. The active API database differed from the native-test database and lacked migration 202612260001_optional_vendor_profile. Applied only that reviewed additive migration to the active local development database using the existing operator credential; no business records or privileges changed. Profile reads pass for three active vendors; live GET /vendor/onboarding now returns 200. Added tools/check-development-api-schema.cjs and wired the active development launcher to fail before startup if migrations/profile columns are missing. APK 2034 remains valid; no rebuild or OTP/UI change required. READY_FOR_VERIFY; user retry confirmation pending.

The original 12 packaging checks tested readiness and unauthenticated guards; they did not prove authenticated profile reads or schema parity. Future API activation must run the new preflight against apps/api/.env, never infer schema readiness from native-test state. Original runtime failure was recorded as zero optional-profile columns and P2022, with exactly one pending migration. After repair both columns and migration are present. Application code, customer/vendor business records, existing grants, API/worker/tunnel processes and APK remain unchanged.

Evidence: build/t223-runtime-profile-migration/migrate.log, migration-check.json, profile-check.json and preflight.log. Manual retry in APK 2034 remains pending.
