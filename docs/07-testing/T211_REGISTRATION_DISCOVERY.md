# T-211 Registration Basic plan and Customer vendor discovery

READY_FOR_VERIFY; user/device PASS pending. ADR-052 records the explicit scope
change and both user clarifications. Evidence: build/t211-registration-discovery.

## Behavior

- First persisted business registration receives exactly one Basic plan for one
  calendar month in IST, from database time. Month ends clamp; this is not a
  rolling 30-day grant. Category-only drafts remain unpublished and unassigned.
- Business/profile, default grant, SYSTEM audit, customer-limit projection,
  reminders and replay identity commit together. No payment or revenue is created.
- Distinct REGISTRATION source with nullable admin attribution; existing records
  remain ADMIN. A partial unique index prevents more than one lifetime default.
  Retry, fresh-key profile edits and expired/replaced plans never renew/downgrade.
- Existing Basic feature/cap rules stay intact: 100 customers; subscriptions still
  require a plan that includes subscriptions. Normal admin upgrades/extensions,
  expiry exceptions, reminders and all ownership/permission rules remain.
- Same-city vendor listings/search/favorites no longer hide unverified vendors or
  those outside radius/pincodes. Verification comes from actual KYC status and is
  shown as localized Verified/Unverified, preserving other admin badges. No KYC
  state is changed or fabricated. Blocked/suspended accounts, disabled categories
  and inactive/expired/unaudited plans remain excluded.
- Current API always emits serviceable. Existing generated-client defaults support
  omitted values from older fixtures. Outside-area cards have a bottom warning
  and disabled Order/Subscription; details/products remain browsable, cart add and
  embedded subscription setup are disabled. Direct detail reads recheck role,
  account/suspension/category/active-plan eligibility independently of list city.
- Server order/quote/options/reorder/subscription flows accept unverified vendors
  but still enforce actual delivery coverage, plan, dates, prices, MOQ, inventory,
  idempotency and ownership. Forged/direct requests cannot bypass coverage.
- Updated obsolete onboarding/dashboard copy that claimed KYC hid the shop.
  Existing KYC submission/review workflow is retained; no Customer redesign.
- Admin grant history tolerates automatic grants and displays factual attribution;
  its plan summary reuses the same audit validator as entitlements/discovery.

## Verification

- 86 unique native/unit cases pass across registration, discovery, onboarding,
  orders, subscriptions, plan entitlements and admin assignments. Native HTTP /
  PostGIS checks use the guarded isolated supplybiz_subscription_20261215_test
  database. Calendar cases include Jan 31, leap year, year crossing and IST/UTC
  date boundaries. Native grant dates independently match PostgreSQL month math.
- Registration concurrency/fresh-key/replay, one-time grant, source/audit, Basic
  cap/features, reminder count, admin summary, expiry/replacement and rollback
  after forced reminder failure pass. No partial registration/grant/audit remains.
- Newly registered unverified vendor is found by city with coverage true/false;
  unrelated cities excluded. Suspended/blocked/expired/invalid assignments remain
  inaccessible. Unverified order and subscription placement pass, and outside-
  coverage subscription creation is still rejected. Existing quote/coverage/order
  tests pass. Admin CSRF, role, replay, renewal, reminder and grant tests pass.
- Initial isolated catalog lacked Premium; seed existing catalog defaults only
  in that isolated database and rerun the admin/registration suites. native-summary
  combines distinct final outcomes (86/86); first failure evidence retained.
- 53 focused mobile cases pass for discovery, Home and checkout. Added Unverified
  badge/outside-warning/disabled Order and Subscription at 200% text tests, plus
  direct Product Add-to-cart disabled test. Existing navigation/retry tests pass.
- API build/typecheck/changed-source lint, Admin typecheck/page lint, generated
  contract/TS/Dart clients/serializers and mobile analysis pass. No test disabling,
  new dependencies, manual generated edits or screenshot baseline updates.

## Local runtime

Additive migration 202612220001_registration_basic applied to the isolated test
DB and then the existing local development DB. Runtime login deliberately lacks
migration privileges, so the existing local migration operator applied it.
No backfill, existing assignment overwrite, account credential/real-user changes
or database reset. API restarted from the verified T-211 build; existing approved
Cloudflare tunnel retained; subscription-only worker restarted unchanged.
Normal Prisma generation succeeded after briefly releasing the worker/API DLL
lock. Local/public readiness and unauthenticated access checks plus worker
heartbeat pass. No production/store deployment.

Updated Android testing package: build/testing-20261222-registration-v2021.
APK packaging/signature/tunnel checks are recorded in its README/verification.
Manual Android review pending: register a new Vendor; see Basic dates/limits;
find from a Customer in same city; check both badges and outside-area warning,
disabled actions, supported-pincode exception, normal unverified ordering and
subscription tier gating. Revisit KYC approval and verify badge becomes Verified.
No handset/manual PASS claimed.
