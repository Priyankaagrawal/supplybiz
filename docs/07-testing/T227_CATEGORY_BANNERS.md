# T-227 Admin-managed category dashboard banners

READY_FOR_VERIFY, 2026-12-28. Manual Android/user visual confirmation pending.

The user approved per-category Admin uploads, preview images as defaults and
category-based Vendor dashboard display. Implemented ADR-054 end to end:
Categories → Dashboard banners, two server-rendered upload/settings/default
controls; authenticated API metadata/content, private validated image storage,
atomic settings/audit/idempotency; actual Vendor category resolution; native
live welcome identity with approved artwork and uploaded promotion rendering.

Five original approved PNGs are saved byte-for-byte under apps/api/assets/
category-banners. Crop metadata selects artwork/banner regions while preserving
original files. Runtime checks compare their hashes with approved previews and
verify two defaults per enabled category. No business names are baked into the
welcome UI. Dashboard refresh picks up admin changes, with per-revision image
deduplication, account/role disposal and local artwork fallback on image failure.
Metrics, orders, paid entitlements, KYC, existing navigation and Customer UI remain.

## Focused verification

- Six actual HTTP/PostgreSQL cases pass in a separate native database: ten default
  regions, authorization/CSRF/slot and owner isolation, upload/content/retry/audit,
  disable/reset, malformed/oversized/non-image rejection and audit-failure rollback
  with unpublished-file cleanup. Real Windows private-file/ACL checks remain enabled.
- Nineteen mobile dashboard cases pass (six new plus existing functional checks),
  covering all five category images, actual category instead of shop-name matching,
  byte deduplication, disabled/unavailable banner fallback, unchanged totals and
  320px/200% text. Actual decoded Flutter captures are available for each category.
- Seven Admin form/security unit cases pass, including bounded streamed multipart
  parsing and existing CSRF/session-bound form key checks.
- Real Chrome Admin smoke passes on isolated synthetic accounts/data: anonymous
  redirect, SUPPORT denial, default previews, browser upload, disable, restore,
  wrong-origin/missing-CSRF/tampered slot-key denial and mobile overflow check.
  Synthetic sessions were revoked and fixture settings restored afterward.
- API typecheck/build/lint, Admin typecheck/build/lint, focused mobile analysis and
  diff checks pass. OpenAPI, TS and Dart clients/serializers were regenerated using
  established tools. Prisma generation completed after releasing the Windows DLL
  locks during the local API/worker restart. No new dependency or auth bypass.

Evidence: build/t227-category-banners/native-tests.log,
admin-browser-verification.json, public-admin-verification.json,
runtime-banner-verification.json, runtime-migration.json; build/t227-mobile-tests.log,
t227-mobile-render-final.log, t227-admin-tests.log and corresponding build/analyze/
lint logs. Captures are review artifacts, not screenshot baselines.

## Local activation and APK

Applied only 202612280001_category_banners to the actual local development database;
other pending migrations were explicitly rejected before activation. No vendor,
customer, order, plan or historical business records were altered. Active schema
preflight checks 56 migration names, two optional-profile columns and the banner
column. The compiled API and Admin build were activated locally. The subscription
worker resumed with its existing durable generation scope. The mobile API tunnel
was healthy and retained; the expired Admin tunnel was replaced. Public login
still requires password/authenticator, rejects wrong origin/missing CSRF and issues
no session for invalid credentials. No real account login was attempted in tests.

Admin: https://written-changed-secrets-controls.trycloudflare.com/categories
APK/handoff: build/testing-20261228-category-banners-v2038/README.md.
ARM64 dev/debug version 2038 preserves the prior update certificate. Package, ZIP,
source stability, feature/URL/assets, v2 signature and 16KB alignment pass. Actual
handset/manual visual testing and production/store deployment are not claimed.
