# API SPECIFICATION

| Field | Value |
|---|---|
| Status | Draft v0.1 |
| Owner | Technical Architect (Backend) |
| Last updated | 2026-10-29 |
| Related | [DATA_DESIGN](DATA_DESIGN.md), [AUTH_SECURITY](AUTH_SECURITY.md), [SRS](../02-requirements/SRS.md) |

## 1. Purpose
REST contract between the Flutter app / admin panel and the NestJS API. The machine-readable source of truth is `contracts/openapi.yaml` (generated, CI-diffed); this document defines conventions and the endpoint catalog the OpenAPI must implement.

## 2. Conventions
| Topic | Rule |
|---|---|
| Base URL | `https://{env-api-host}/api/v1` (domains TBD Q-33) |
| Format | JSON UTF-8; `camelCase` fields; dates `YYYY-MM-DD` (IST business date); timestamps ISO-8601 UTC |
| Money | Integer paise: `"totalPaise": 13000` |
| Auth | `Authorization: Bearer <accessToken>`; admin uses httpOnly cookie session |
| Role scoping | `/vendor/**` requires VENDOR role and resolves `vendorId` from token; `/customer/**` requires CUSTOMER role; `/admin/**` admin session + permission |
| Idempotency | `Idempotency-Key: <uuid>` **required** on all mobile POST/PATCH that create or change state; replay returns original response; same key + different body → `422 IDEMPOTENCY_MISMATCH` |
| Concurrency | Mutable resources return `version`; PATCH/transition bodies include `version` → `409 VERSION_CONFLICT` |
| Pagination | Cursor: `?limit=20&cursor=<opaque>`; response `{ "items": [], "nextCursor": "..." | null }`; max limit 100 |
| Filtering/sorting | Query params, e.g. `?status=NEW,ACCEPTED&q=ramesh&sort=-createdAt` |
| Localization | `Accept-Language: en` (unsupported locales fall back to English) for server-provided text (errors, CMS, notifications) |
| Tracing | `X-Request-Id` (client UUID) echoed; `traceparent` supported |
| Client info | `X-App-Version`, `X-Platform` (`android`/`ios`) — used for force-update (`426 UPGRADE_REQUIRED`) |
| Rate limits | Per IP & per user; `429` with `Retry-After` |

## 3. Error Model (RFC 9457 Problem Details)
```json
{
  "type": "https://docs.supplybiz.app/errors/INVALID_STATE_TRANSITION",
  "title": "Order cannot be accepted",
  "status": 409,
  "code": "INVALID_STATE_TRANSITION",
  "detail": "Order ORD00012345 is CANCELLED.",
  "requestId": "4f1c…",
  "errors": [{ "field": "qty", "code": "BELOW_MOQ", "message": "Minimum 2" }]
}
```
| HTTP | code | Meaning |
|---|---|---|
| 400 | `VALIDATION_FAILED` | Field errors in `errors[]` |
| 401 | `UNAUTHENTICATED`, `TOKEN_EXPIRED`, `REFRESH_REUSED` | Auth problems |
| 403 | `FORBIDDEN`, `ROLE_REQUIRED`, `PLAN_FEATURE_LOCKED`, `KYC_NOT_VERIFIED`, `ACCOUNT_BLOCKED` | Authorization |
| 404 | `NOT_FOUND` | Also returned for resources of other tenants (no existence leak) |
| 409 | `INVALID_STATE_TRANSITION`, `VERSION_CONFLICT`, `DUPLICATE`, `PRODUCT_IN_USE`, `PRICE_CHANGED` | Conflicts |
| 410 | `OTP_EXPIRED` | |
| 422 | `OTP_INVALID`, `OTP_ATTEMPTS_EXCEEDED`, `BELOW_MOQ`, `OUT_OF_STOCK`, `NOT_SERVICEABLE`, `VENDOR_UNAVAILABLE`, `VENDOR_HOLIDAY`, `CAPACITY_REACHED`, `PAST_CUTOFF`, `PLAN_CUSTOMER_LIMIT`, `WALKIN_MUST_BE_PAID`, `AMOUNT_EXCEEDS_DUE`, `SELF_ORDER_NOT_ALLOWED`, `IDEMPOTENCY_MISMATCH` | Business rule violations |
| 426 | `UPGRADE_REQUIRED` | App below min version |
| 429 | `RATE_LIMITED` | |
| 5xx | `INTERNAL`, `DEPENDENCY_UNAVAILABLE` | Retry with backoff (idempotent only) |

## 4. Endpoint Catalog

### 4.1 Auth & users (FR-001–FR-009)
| Method | Path | Purpose |
|---|---|---|
| POST | `/auth/otp/send` | `{ mobile, channel: SMS|WHATSAPP, appHash? }` → `{ resendAfterSec, expiresInSec }` |
| POST | `/auth/otp/verify` | `{ mobile, code, consent?: {termsVersion, privacyVersion}, device }` → tokens + user |
| POST | `/auth/refresh` | `{ refreshToken }` → rotated tokens |
| POST | `/auth/logout` | current session; `?all=true` revokes all |
| GET | `/me` | user, roles, activeRole, vendor summary (onboarding step, kycStatus, plan) |
| PATCH | `/me` | name, email, photoMediaId, language |
| POST | `/me/roles` | `{ role }` add role |
| PUT | `/me/active-role` | `{ role }` |
| PUT | `/me/devices/current` | push token, notification permission, app/os version |
| POST | `/me/deletion` | `{ otp }` → schedules deletion |

T-014 send boundary: `Idempotency-Key` and `X-Device-Id` (stable installation
identifier, 1–128 ASCII letters/digits/hyphens/underscores) are required headers.
Mobile accepts the ten Indian digits or the same number prefixed by `+91`.
The server uses the socket IP rather than a client-supplied forwarded-IP header.
Rate rejection returns `429 RATE_LIMITED` with a `Retry-After` seconds header.
Until Q-09 is resolved, real SMS/WhatsApp delivery returns
`503 OTP_PROVIDER_UNAVAILABLE`; explicitly enabled development/test console mode
simulates delivery without exposing OTPs. PostgreSQL OTP/rate-state failures return `503 OTP_UNAVAILABLE`.
OTP verification is an internal, single-use service in T-014; the public verify
endpoint, user/session creation and tokens belong to T-015.
| GET | `/config` | public: `minVersionAndroid` (numeric `major.minor.patch`), `flags` (boolean map); DB-backed, max-age 60 s; invalid/missing policy → 503. Categories/legal are owned by their content tasks |

### 4.2 Vendor onboarding, settings (FR-010–FR-018, FR-075, FR-082–FR-085, FR-130–FR-132)
| Method | Path |
|---|---|
| GET | `/vendor/onboarding/categories` (enabled SUPPLY categories, English names/icons, MILK first) |
| GET | `/vendor/onboarding` (owned profile, next step and settings defaults; 404 before category selection) |
| POST | `/vendor/onboarding/category` `{ categoryId }` |
| PUT | `/vendor/onboarding/business` `{ businessName, gstin?, addressLine, city, state, pincode, latitude, longitude, shopPhotoMediaId? }` |
| POST | `/vendor/kyc` (atomic validated document/bank submission; see T-022 below) |
| GET | `/vendor/kyc` (latest revision/status/reason; PAN/account last-4 only) |
| GET | `/vendor/kyc/notices` (latest 50 durable owned KYC decision notices) |
| GET/PATCH | `/vendor/settings` (delivery, subscription, availability, service area) |
| PUT | `/vendor/settings/service-pincodes` |
| GET/PUT | `/vendor/settings/service-area` (T-023 combined radius/pincode configuration; provisional until task verification) |
| GET/POST | `/vendor/holidays` ; DELETE `/vendor/holidays/{id}` |
| GET/PATCH | `/vendor/availability` (T-074 shared settings version) |
| GET | `/vendor/availability/impact` ; `/vendor/holidays/impact?date=YYYY-MM-DD` |
| POST | `/vendor/delivery/pause` `{ until? }` ; POST `/vendor/delivery/resume` |
| GET | `/vendor/dashboard?date=YYYY-MM-DD` |

T-030 implements `GET /vendor/dashboard?date=YYYY-MM-DD` for the signed-in active
vendor only, with no-store and repeatable database snapshot. Date defaults to DB
current IST date; invalid dates and unknown selectors are rejected. Response:
`serverTime`, `businessDate`, `date`, nullable `shopName`/`city`/`shopPhotoMediaId`,
`verified`, `todayOrders`, `pendingOrders`, `completedOrders`, `todaySalesPaise`,
`totalEarningsPaise`, `milkStockLitres`, `milkStockUnmeasuredProducts`, `activeCustomers`.
Order counts use scheduled delivery date (pending = NEW/ACCEPTED/PREPARING/
OUT_FOR_DELIVERY; completed = DELIVERED). Gross sales use actual completion IST
date plus POS sale_date; lifetime recorded sales exclude duplicate payment/claim/
ledger credit value. Money and stock are exact strings. Current active milk L/ML
stock and customer links are independent of date; stocked non-volume milk units
are separately flagged rather than assigned invented litres. Basic dashboard read
survives expiry/pre-assignment, grants no feature, and denies suspended vendors.
Mobile consumption/quick actions/offline display belong to T-031.

T-075 implements `GET/PATCH /vendor/settings` for subscription controls and
`GET /vendor/settings/subscription-customers?limit=&offset=` for owned customers
with ACTIVE/PAUSED subscriptions. Other delivery/settings fields remain their
owning task; unknown PATCH fields are rejected. Reads require vendor history
access; all routes derive vendor identity from the authenticated active role,
deny suspension and return no-store responses. Customer lists expose only owned
id/name/mobile/status and active/paused counts, default 20/max 50 rows, ordered by
name/UUID. Summary counts use the same dated end/pause/latest-intent projection
as subscriptions, including completed and pending requests; individual statuses
remain separate from the global pause/availability switches.

PATCH requires Idempotency-Key and shared vendor_settings `version` and accepts
`autoAcceptSubscriptions`, `deliveryAvailable`, `deliveryStartTime`,
`deliveryEndTime`, `maxDailyOrders`, `dailyMilkCapacityLitres`, and
`pauseAllSubscriptions`. Enabling auto-accept requires BUSINESS+; ordinary writes
require active STANDARD+. History/expiry/downgrade access still permits reducing
controls (auto-accept false, pause-all true, deliveryAvailable false). Responses
include configured/effective auto-accept and server feature flags; a stale
configured true flag cannot grant a feature after downgrade or expiry.

Maximum orders is a positive integer or null (unlimited). Milk capacity is a
positive decimal-string number of litres with at most three fractional digits,
up to 2147483.647 L, stored exactly as integer ml in the existing field consumed
by T-045 quote/place. Zero/negative/overflow/fractional-ml limits are rejected.
Clear both limits with null; typed clients that omit nulls may send
`clearMaxDailyOrders:true` and `clearDailyMilkCapacity:true`. Clear flags must be
true and cannot accompany non-null replacement values. Saved caps constrain
actual dated order placement; they do not change existing orders or financial
history. Shared settings version conflicts with another settings edit return
409 VERSION_CONFLICT.

Delivery times are optional paired HH:mm IST clock values; no default hours
are invented. End earlier than start represents an overnight window; equal or
partially configured ends are invalid. Clear both with null or
`clearDeliveryWindow:true`. The stored window describes delivery hours; configured
subscription slot labels are retained separately. These times do not change
ADR-033's 22:00 generation schedule. Legacy delivery availability stays enabled,
window times stay null and pause-all defaults false. The generation policy
`subscriptionForDate(row,date,settings)` rejects every candidate while pause-all
is true or deliveryAvailable is false, and restores each individual pause/skip
on re-enable. T-073 must pass locked current settings and enforce the shared caps;
T-075 does not start a scheduler or cancel already-generated deliveries.

The settings update, redacted USER audit before/after, version and acknowledgement
cache commit atomically. A same-key/body retry returns its original response for
24 hours, even after restart; changed intent is 422 IDEMPOTENCY_MISMATCH. After
cache expiry, the original version conflicts rather than reapplying old intent.
Refresh/review current settings before submitting a new change. Cached responses
are acknowledgement snapshots; GET returns current feature flags and summary.

T-021 onboarding requires a held and active VENDOR role. Category creates the profile and
settings atomically, with next step 2; valid business save advances to step 3 without
regressing progress. GET restores persisted values. Business fields are required except
GSTIN and photo; omitted photo preserves it, null removes it. Photo IDs must be owned,
READY SHOP_PHOTO media. Mutations require a key of at most 120 characters; owner-scoped
24-hour replay and profile changes commit together; changed payload/endpoint returns 422.
Business before category returns 409. Onboarding writes cannot edit reviewed KYC business
fields (409); KYC-aware settings/re-verification editing belongs to T-106. No plan is granted.

T-023's combined service-area PUT accepts required `{ serviceRadiusKm, pincodes }`.
Radius is an integer 1–20 km or null to disable radius coverage; pincodes are unique
strings matching `^[1-9]\\d{5}$`. At least one coverage method must remain configured.
GET/PUT return the owned vendor profile with `settings.pincodes`, radius and version.
PUT requires Idempotency-Key and replaces the list/radius in the same replay-protected
transaction, incrementing settings version once. Radius requires saved shop coordinates
(409 SHOP_LOCATION_REQUIRED); no profile returns 409 CATEGORY_REQUIRED on PUT.
An empty combined area returns 400 SERVICE_AREA_REQUIRED. Session-derived ownership,
active vendor role and the onboarding replay rules apply. New settings default to 3 km;
the additive migration initializes previous unconfigured radii. Coverage is radius OR
listed pincode, using PostGIS geography meters (TC-028), with no geocoding fallback.
The shared coverage service is available to T-041/T-045; discovery and order integration
remain those tasks' responsibility. The combined endpoint is implemented by T-023;
the broader settings and separate pincode routes above remain future contracts.

### 4.3 Media
| Method | Path | Notes |
|---|---|---|
| POST | `/media` | Authenticated multipart `file` + allow-listed `purpose`; validate/quarantine then return `{mediaId, status}`; see LOCAL_FILE_STORAGE |
| GET | `/media/{id}/content` | Owner-only authenticated stream of READY file; no raw filesystem paths; cross-owner returns 404 |
| GET | `/admin/media/{id}/content` | KYC_DOC/SHOP_PHOTO stream with `kyc.documents` permission and persisted per-read audit; no-store, nosniff, attachment disposition |

### 4.4 Catalog (FR-030–FR-036)
T-027 adds `GET /vendor/products/options` → `{ productTypes: string[] }` for the
signed-in vendor's category. It uses the same active vendor-role/ownership and
suspension checks as catalog reads; types come from the admin-managed category,
with no client-invented taxonomy or cross-vendor category parameter.

`GET/POST /vendor/products`, `GET/PATCH/DELETE /vendor/products/{id}`, `POST /vendor/products/{id}/stock-adjustments` `{ delta, reason }`.

T-026 uses the held and active VENDOR role and derives vendor ownership from the
session; suspended vendors are denied. All mutations require `Idempotency-Key`.
List query: `search`, `productType` (category product-type code or `ALL`), `limit`
(1–100, default 50), `offset` (default 0); response `{ items, total }`. Vendor lists
include inactive products and exclude soft-deleted products. Other-owner/deleted
IDs return 404. Product input uses camelCase fields from FR-030; money is integral
paise, quantities are integer packs, and unitValue supports up to three decimals.
Required fields: name, productType, unitValue, unitType, sellingPricePaise; MILK
also requires milkType. Subscription price may be null or 0 through selling price.
Omitted stockQty/moq/description/isActive default to 0/1/empty/true. Image references
must be owned READY PRODUCT_IMAGE media; imageMediaId/subscriptionPricePaise and
non-milk milkType may explicitly be null. PATCH validates the merged product;
changing stockQty additionally requires stockReason. Delta adjustments require a
nonzero delta and nonblank reason; stock cannot become negative or overflow int32.
Soft delete returns `{ id, deleted: true }`, preserves history and returns 409
PRODUCT_IN_USE for ACTIVE/PAUSED subscription references. No customer/POS product
route is introduced here; those modules must use the active-selection guard.
Crossing from >10 to ≤10 packs atomically records a STOCK_LOW outbox domain event.
T-032 must gate notification delivery against real STOCK_ALERTS entitlements
(BUSINESS+) from T-084/T-103; recording an event is not a delivered notification.

### 4.5 Vendor customers (FR-060–FR-064)
`GET/POST /vendor/customers`, `GET/PATCH /vendor/customers/{id}`, `GET /vendor/customers/{id}/orders|subscriptions|ledger`. Customer side: `GET /customer/link-requests`, `POST /customer/link-requests/{id}/accept|decline`.

T-028 implements customer list/detail/create/PATCH and link-request list/accept/decline.
List accepts `search`, `filter=ALL|ACTIVE|SUBSCRIPTION|INACTIVE`, `limit` (1–100,
default 50), `offset`; response is `{items,total,activeCount,customerLimit}`.
Creation takes `name`, Indian `mobile` (10 digits or +91), optional `email`,
`address`, `preferredPayment=CASH|UPI|BANK|WALLET`; PATCH also accepts
`status=ACTIVE|INACTIVE`. Mobile is stored as +91 and unique per vendor, including
inactive rows. Null only clears email. Inactivation retains linkage/history;
linked mobile changes return 409 `LINKED_MOBILE_IMMUTABLE`.

ADR-028 permits exactly 50 active customers before any assignment, without
granting a plan. T-084/T-103 set the server-only assigned customer-limit projection
atomically with audited assignment; catalog caps remain 100/250/500/1000.
Create/reactivate lock the vendor and enforce capacity (422 `PLAN_CUSTOMER_LIMIT`),
including concurrent requests. No public field can set ownership, user linkage or
the limit. Every mutation requires Idempotency-Key; changed-body/path replay is 422.

Link requests are derived at read time from the authenticated, verified account's
mobile and unlinked vendor-customer records, so later registration is supported
without automatically linking. List accepts `limit`/`offset`, returning
`{items:[{id,vendorId,businessName}],total}`. IDs are vendor-customer IDs.
Decline persists and removes the prompt; only accept sets user_id. Another user's
ID/mobile, suspended vendor, or stale match is 404; conflicting decisions are 409.
Downstream ledger readers must use the accepted-link guard, never mobile matching.
Order/subscription/ledger histories and computed purchase/payment statistics remain
with their owning modules; T-028 does not return fabricated totals or history.

### 4.6 Orders & deliveries (FR-040–FR-046, FR-080–FR-081, FR-220–FR-225, FR-240–FR-243)
ADR-032: customer checkout accepts only `POD_CASH` / `POD_UPI`; reject `KHATA`
even when a legacy vendor credit flag is true. Existing ledger/payment access is
preserved. Vendor settings determine delivery charges, minimum, slots and cutoff;
today requires explicit enablement and a configured cutoff evaluated in server IST.
Customer cancellation is permitted only for NEW, without fee; later states return
409. T-045 implements quote/place, owned lists/details, NEW-only customer cancel
and vendor transitions through OUT_FOR_DELIVERY. Monetary responses use decimal
integer-paise strings to preserve BIGINT precision. Placement requires the reviewed
`expectedTotalPaise`; a mismatch returns 409 PRICE_CHANGED with `quote`. Product
errors include `productId`. Quote is a read-only POST (201), requiring no mutation
key; placement/cancel/transitions require Idempotency-Key. Request identity is
permanent and actor-scoped; mismatched path/body is 422. Reads use limit (20,
max 50)/offset and return `{items,total}`; vendor status CANCELLED includes REJECTED.
Optional vendor filters are status/q/date, customer filters include tab. Version
conflict is 409 VERSION_CONFLICT; capacity is 422 CAPACITY_REACHED. Details include
owned customer contact, address/item price snapshots and persisted status timeline.
T-051 list results also include optional itemSummary strings from saved item
names/quantities. Owned detail includes vendorMobile for customer dialer handoff.
POST `/customer/orders/{id}/reorder` is a read-only past-order preview (201),
not a new order or reservation: only DELIVERED/FAILED/REJECTED/CANCELLED sources
are accepted. Current eligible vendor/NEW_ORDER entitlement and active owned
customer checks precede product reads. It returns `{vendorId,vendorName,items:
[{product,qty}],unavailable:[{productId,name,reason}]}`. Products use the existing
ProductResponse at current prices; archived/inactive products, changed MOQ and
insufficient stock are listed as PRODUCT_UNAVAILABLE/BELOW_MOQ/INSUFFICIENT_STOCK.
Saved quantities are preserved and grouped per SKU; no client prices, vendor ID,
new order, stock, ledger or notices are written. No mutation key is needed for
this preview. Checkout quote/place revalidate current prices, coverage and timing.
Rejected-order reasons are available in detail; push content stays PII-minimized.
Unconfigured vendor slots/cutoff are not guessed. T-049 implements versioned
OUT_FOR_DELIVERY → DELIVERED/FAILED under vendor/order locks. DELIVERED requires
explicit `payment: {collected:false}` or `{collected:true,method,amountPaise}`.
False forbids method/amount; true requires a positive decimal-string paise amount
within signed BIGINT and CASH/UPI/BANK/WALLET, recording an external receipt only.
Partial/full/advance collection is allowed; full or greater sets PAID, partial
remains UNPAID. Stock per SKU, snapshot-total ORDER debit, optional immutable
receipt/PAYMENT credit, completion time, timeline, inbox/outbox and replay result
commit together. Invalid stored bills, insufficient stock or ledger failure leave
no partial effects. FAILED requires trimmed nonempty `reason` up to 200 characters
and creates no stock/payment/ledger effects. Rejection still uses the listed enum
and OTHER requires reasonText of 5–200 characters. T-051 owns reorder,
T-074 implements vendor holiday/pause cancellation through dedicated controls;
general vendor CANCELLED transitions remain unexposed.
Vendor-created Add Order remains outside this customer-placement slice; the route
below is the planned contract and is not exposed by T-045. Check evidence/manual
handoff is recorded in the API README; this does not claim a module gate pass.

| Method | Path | Notes |
|---|---|---|
| GET | `/vendor/orders?status=&q=&date=` | |
| GET | `/vendor/orders/{id}` | |
| POST | `/vendor/orders` | vendor-created order for a customer ("Add Order") |
| POST | `/vendor/orders/{id}/transitions` | `{ to: ACCEPTED|REJECTED|PREPARING|OUT_FOR_DELIVERY|DELIVERED|FAILED, version, clientCreatedAt?, reason?, reasonText?, payment?: { collected, method, amountPaise } }` |
| GET | `/vendor/deliveries?date=&status=&limit=&offset=` | No-store owned snapshot: serverTime/businessDate/deliveryDate/counts/items/total. Date defaults to DB IST today; ALL/PENDING (=ACCEPTED)/PREPARING/OUT_FOR_DELIVERY/DELIVERED/FAILED counts before filter, filtered total, detail cards, limit 20/max 50. NEW/REJECTED/CANCELLED excluded. |
| GET | `/customer/orders/options?vendorId=&addressId=` | T-046: owned address and eligible vendor; serverTime/businessDate, configured timeSlots/sameDayCutoff and availableDates today through +7 excluding cutoff/holiday/pause. Quote/place recheck price, stock and capacity. No guessed defaults or business writes. |
| POST | `/customer/orders/quote` | validates cart and returns priced bill (no side effects) |
| POST | `/customer/orders` | place order |
| GET | `/customer/orders?tab=ALL|ONGOING|DELIVERED|CANCELLED` | |
| GET | `/customer/orders/{id}` | |
| POST | `/customer/orders/{id}/cancel` | |
| POST | `/customer/orders/{id}/reorder` | returns cart lines + unavailable items |

T-050: optional `clientCreatedAt` must be an ISO timestamp with an explicit zone.
It is untrusted audit metadata stored on the status event and included in the
immutable request identity. It never controls event/completion time, payment date,
cutoffs, authorization, prices or financial posting. Legacy retries omit it unchanged.

### 4.7 Quick sale (FR-050–FR-054)
`POST /vendor/sales`, `GET /vendor/sales?date=`.

T-079 implements these plus owned `GET /vendor/sales/{id}`. POST requires
Idempotency-Key and `{vendorCustomerId?,items:[{productId,qty,ratePaise?}],paidPaise,
paymentMethod,clientCreatedAt?}`. There are 1–100 unique active owned products;
qty is integer packs (1–2147483647). POS does not impose customer online-order
MOQ. The authenticated vendor may override a rate per FR-052; omission uses the
current selling price. All paise inputs/outputs are exact decimal strings, bounded
by signed BIGINT; server computes each amount, total, paid bounds and balance.
Client totals/vendor identity/status are rejected. Payment methods are CASH/UPI/
OTHER, recorded external preferences only; no wallet/settlement/provider success.

Without vendorCustomerId the sale is anonymous and paid must equal total, otherwise
422 WALKIN_MUST_BE_PAID. No synthetic customer/Khata is created. A supplied customer
must be active, undeleted and owned; accepted app linkage is not required for a
vendor's offline customer. Paid must be 0–total (422 PAID_EXCEEDS_TOTAL for overpay).
Current audited POS entitlement and active vendor role/suspension are enforced.
For customer sales, completion posts a gross SALE DEBIT and any paid SALE CREDIT;
valid zero amounts do not create ledger entries. The immutable sale's paid amount
is the POS receipt, including OTHER, not a duplicate standalone `payments` row.
Consumers/reports must aggregate POS paid values alongside their relevant payment
sources without double counting credits. T-080 owns POS mobile/outbox and T-100
owns report presentation; this task does not change unrelated receipt routes.

Sale/items, immutable name/unit/rate snapshots, stock movements/low-stock outbox,
both ledger effects, USER audit and permanent source replay identity commit in
one transaction. Lock order is actor → vendor → ordered products → customer.
Source/item UPDATE/DELETE/TRUNCATE, inconsistent bills and cross-tenant lines are
rejected by DB guards. Same actor/key replays the original receipt even after
price, stock or plan-expiry changes; changed body is 422 IDEMPOTENCY_MISMATCH.
Different keys represent separate sales, with serialized stock checks preventing
oversell. clientCreatedAt is untrusted zoned ISO audit metadata, never business
date, posting time, historical authorization or a backdated sale. Date/time use
the DB clock after locks. History reads survive expiry under ADR-029.

Responses contain id/saleNo, nullable vendorCustomerId, total/paid/balance paise,
derived PAID/UNPAID, method, server businessDate/createdAt, nullable clientCreatedAt
and item snapshots. List accepts optional exact string date/customer ID, limit
(default 20, max 50)/offset and returns total/server clock in stable createdAt/UUID
order. Foreign detail/customer filters are 404; inactive/unavailable products,
insufficient stock, malformed audit timestamps and overflow fail without effects.

### 4.8 Subscriptions (FR-070–FR-077, FR-230–FR-233)
| Method | Path |
|---|---|
| GET/POST | `/vendor/subscriptions` ; GET/PATCH `/vendor/subscriptions/{id}` |
| POST | `/vendor/subscriptions/{id}/{approve|reject|pause|resume|cancel|skip}` |
| GET | `/customer/vendors/{vendorId}/subscription-plans` |
| GET/POST | `/customer/subscriptions` ; GET/PATCH `/customer/subscriptions/{id}` |
| POST | `/customer/subscriptions/{id}/{pause|resume|cancel|skip}` |
| GET | `/customer/subscriptions/{id}/statement?month=YYYY-MM` |

T-072 implements the list/create/detail/PATCH and named action routes above,
plus address-owned subscription plans. T-078 implements customer screens and the
statement read; generation/scheduling is T-073 and settings T-075.

The statement accepts `month=YYYY-MM` (default server IST month), limit 1–50
and offset. It requires an active CUSTOMER role and accepted subscription account
ownership; foreign/unlinked IDs return 404. It remains historical/readable at
vendor expiry or suspension. Within one repeatable-read transaction it returns
`subscriptionId,month,items,total,deliveredAmountPaise,deliveredQty,ledger`.
Items contain delivered order ID/date, immutable product-name snapshot, pack qty,
exact amount string and stored payment status, ordered delivery date descending
then UUID. Cancelled/undelivered/other-subscription orders are excluded. Amount
and quantity totals cover the entire selected month independently of pagination.
`ledger` reuses the T-082 vendor-account reader (first 50 ledger entries, full
month aggregates/current due), with identical ownership and payment/reversal
rules. Its paid and due amounts are explicitly shared account balances across
all purchases; no allocation of standalone payments/claims to a subscription or
delivered row is invented. This read creates no ledger/payment/schema changes.

All mutations require Idempotency-Key. Changes require the current integer
`version`; stale versions return 409 VERSION_CONFLICT. Permanent actor-scoped
request records return the original `{id,version,status,effectiveFrom}` on replay
without recreating references/notices. Use GET detail after mutation for the
current view. UUIDs/roles/vendor scope and money are derived or rechecked server-side.

Create fields: `{productId,qty,weekdays:[1..7],startDate,endDate?,timeSlot,paymentMethod}`.
Weekdays are unique ISO weekdays (Monday=1), qty is positive integer packs,
startDate is at least server IST tomorrow and endDate is inclusive. Payment
preference is CASH/UPI/WALLET (external record only); ADR-033 billing is postpaid
Khata, with no charge, stock movement or ledger entry at setup. Vendor creation
requires exactly one of `vendorCustomerId` or `newCustomer` (T-028 CustomerInput);
new customers count against the assigned limit atomically and never auto-link.
Customer creation requires `vendorId,addressId`, an owned address, serviceable
coverage, eligible vendor, active STANDARD+ assignment and active selectable
product/configured slot. Existing matching offline records need accepted consent.
BUSINESS+ auto-accept may start ACTIVE; otherwise customer creation is
PENDING_APPROVAL. Vendor creation is ACTIVE. Below BUSINESS, a stale auto-accept
flag cannot grant that feature. Vendor approve/reject only accept pending requests.

PATCH accepts `version` and one or more of qty/weekdays/timeSlot. Server DB time
and ADR-033 determine effectiveFrom: before 21:00 IST tomorrow, at/after 21:00 the
day after tomorrow; edits also follow the last already-generated delivery date.
Append-only revisions preserve frozen configurations. Returned latest intent
(including scheduled cancellation) includes its effective date; it does not
rewrite existing orders. Pause accepts optional fromDate/toDate, inclusive,
defaulting to the earliest modifiable date and open-ended when toDate is absent.
Range pauses resume automatically by date; explicit resume closes their future
effect while preserving historical pause dates. Cancel stops generation from
its effective date. Existing generated orders remain; skip is the explicit
cancellation operation. Customer pause/skip of a frozen date returns 422
PAST_CUTOFF with the earliest date and a 21:00 IST explanation.

Skip `{version,date}` adds a durable date exclusion. The vendor may skip after
cutoff, atomically cancelling an already-generated NEW/ACCEPTED order, advancing
its version, and adding timeline/inbox notices. Progressed deliveries are 409;
no receipt, stock or ledger reversal is invented. All config/reference/notice/
order-cancellation/request writes commit together or roll back. Customer reads
use accepted user linkage, never mobile matching. Expiry preserves owned history
and reducing operations; new/edit/approve/resume business remains plan-gated.

Lists use limit (default 20, max 50)/offset, stable createdAt/UUID order, no-store
responses and serverTime/businessDate. Owned detail includes address snapshot,
dated revisions, pause/resume ranges and skips. Daily/monthly paise estimates
are exact strings, with current product subscription price (selling price
fallback) and RULE-16's clipped server calendar month, not a prepaid invoice.
`GET /customer/vendors/{id}/subscription-plans?addressId=` returns CUSTOM and
exactly representable 500/1000/2000 ml daily pack combinations, configured slots,
freeDelivery and earliestStartDate. `mostPopular` is null while no real vendor
selection is configured; no popularity is inferred. T-073 must price actual
generated orders from current catalog data and apply vendor/plan/capacity/holiday
eligibility in addition to T-072's `subscriptionForDate` revision/pause/skip policy.

T-073 now implements that worker without a new public endpoint or client schema.
At 22:00 IST it generates next-day orders using effective dated revisions, current
catalog prices/settings/plan, holidays and shared daily order/milk caps. Eligible
orders are NEW, or ACCEPTED with configured BUSINESS+ auto-accept; both roles use
the existing owned order readers. KHATA debit and stock movement happen only on
actual delivery, with no debit for a valid zero-total order. Creation atomically
schedules first-date work; restart recovers missed dated work and retry cannot
duplicate an order or inbox effect. Catch-up uses current eligibility/prices and
never fabricates delivery or settlement. Incomplete generation after 22:30 writes
a durable SYSTEM audit and redacted operational log; runtime/capacity limits and
manual checks are documented in the API README T-073 handoff.

### 4.8.1 Vendor availability and holidays (T-074 / FR-082–085)

Owned GET `/vendor/availability` returns version, acceptingToday, deliveryPaused,
nullable deliveryPausedUntil, canResume/canReduceActivity and serverTime/businessDate.
PATCH requires Idempotency-Key and `{version,acceptingToday?,deliveryPaused?}` with
at least one boolean. The version is shared with subscription/service-area settings.
Accepting-today off rejects new one-time orders today and retains existing orders;
it does not pause subscriptions. Delivery pause is open-ended, clears a legacy
finite end, and atomically cancels NEW/ACCEPTED/PREPARING orders dated today onward.
OUT_FOR_DELIVERY and terminal orders, past orders and other vendors are unchanged.
Resume affects future eligibility; cancelled orders are never resurrected.

GET `/vendor/holidays?limit=20&offset=0` returns owned today/upcoming holidays,
stable date/UUID order, total and server clock (limit max 50). POST accepts an IST
calendar date >= today and a trimmed reason of 1–100 characters. Date request
fields use string patterns in OpenAPI so generated clients preserve YYYY-MM-DD.
It inserts one unique vendor/date holiday and atomically cancels the same three
eligible statuses on that date. Duplicate date is 409 HOLIDAY_EXISTS. DELETE by
owned UUID permits only strictly future dates; today/past is 409
HOLIDAY_NOT_FUTURE and foreign/missing UUID is 404 HOLIDAY_NOT_FOUND. Removing an
exclusion before generation permits eligible future generation, without reviving
previously cancelled orders. Impact routes return affectedOrders and server clock;
preview is advisory and the mutation rechecks under the vendor lock.

History/reducing controls remain available on an expired historical plan; enabling
acceptingToday, resuming deliveries or deleting a holiday requires an active plan
allowing new orders. Suspension/role checks remain mandatory. Every write locks
actor then vendor, with ordered order updates in pages of 100. The entire action,
version/timeline changes, owned customer cancellation notices, eligible subscriber
calendar notices, USER audit and permanent replay response commit together, or
roll back. Generated order/customer checkout writes serialize on the same vendor.
Replay checks ownership/role before returning the original response, including
after application recreation/deletion; key/path/body mismatch is 422. No stock,
ledger, receipt, refund or financial-history reversal is created. Canonical
customer order notices open `/customer/orders/{id}` and refresh owned readers;
calendar notices open customer subscriptions. Live push/manual checks remain
pending, and S-V-22 mobile controls belong to T-077.

### 4.9 Ledger & payments (FR-110–FR-116, FR-250–FR-253)
T-071 exposes vendor payment recording/list/summary (other routes below remain
their owning tasks). POST `/vendor/payments` requires Idempotency-Key and
`{vendorCustomerId,amountPaise,method,receivedOn,note?}`. Amount is a positive
decimal-string integer within signed BIGINT; method is CASH/UPI/BANK/WALLET and
receivedOn is a valid YYYY-MM-DD business date. Note defaults to empty and is
trimmed, max 200 characters. No vendorId/orderId/client_ref input is accepted.
The server derives vendor ownership, checks an undeleted owned customer and
RECORD_PAYMENT entitlement (including ADR-029 expiry settlement), and commits
the immutable receipt and PAYMENT CREDIT atomically. A standalone customer
payment does not allocate to or mark individual orders PAID. External receipt
labels do not move money or implement Q-05 wallet/settlement.

Response PaymentRecord contains id/vendorCustomerId/orderId (null for standalone),
amountPaise/method/receivedOn/note/createdAt. A hashed actor-scoped key and
normalized-body hash live permanently on the receipt; same-key replay rechecks
current actor/vendor/customer authorization and returns that record, independent
of expiring HTTP cache. Changed body is 422; DB/grant/overflow failure rolls back
and returns redacted 503. GET list accepts optional vendorCustomerId, limit
(20/max 50), offset; returns `{items,total}`, sorted receivedOn/createdAt/id
descending, including delivery receipts. GET summary returns serverTime,
businessDate (DB IST), totalReceivablePaise (sum of positive per-customer dues)
and thisMonthReceivedPaise (all receipt dates in that IST calendar month).
Reads require READ_HISTORY and use one repeatable-read snapshot; all responses
are no-store. Advances do not offset other customers' positive receivables.

| Method | Path |
|---|---|
| GET | `/vendor/khata?tab=ALL|RECEIVABLE|PAID&q=` |
| GET | `/vendor/khata/{vendorCustomerId}/entries?month=` |
| POST | `/vendor/khata/{vendorCustomerId}/opening` |
| POST | `/vendor/payments` |
| GET | `/vendor/payments/summary` ; GET `/vendor/payments` |
| GET | `/vendor/payment-claims?status=PENDING` ; POST `/vendor/payment-claims/{id}/confirm|reject` |
| POST | `/vendor/ledger-entries/{id}/reverse` `{ reason }` |
| GET | `/customer/khata/summary` ; GET `/customer/khata/vendors/{vendorId}/entries?month=` |
| POST | `/customer/khata/vendors/{vendorId}/claims` |
| GET/POST/PATCH/DELETE | `/customer/personal-contacts[/{id}]`, `/customer/personal-entries[/{id}]` |

T-082 implements customer summary/vendor entries, owned personal contact/entry
CRUD and customer/vendor claim workflows above, plus GET
`/customer/khata/vendors/{id}/claims`, GET
`/customer/khata/vendors/{id}/settlement-options` and GET/PATCH
`/vendor/khata/payment-details`. Vendor entries are also exposed read-only at
`/vendor/khata/{id}/entries` for ledger parity. T-081 adds the gated vendor account,
collection, opening and reversal controls described below.

T-081 GET `/vendor/khata` accepts tab ALL/RECEIVABLE/PAID, literal name/mobile q,
limit (20/max 50) and offset. RECEIVABLE means positive due; PAID means exactly
zero (settled); advances stay visible in ALL. Owned inactive/archived history is
retained and marked archived. Each row contains customer identity/status, total
debit/credit, net recorded payments and current due as exact string paise. Global
totalReceivablePaise sums positive per-account dues without netting other advances;
thisMonthReceivedPaise includes PAYMENT/SALE/CLAIM credit roots and signed
corrections in the current server IST month. Both totals are unaffected by tab,
search or pagination. Returned canAdjust requires an active KHATA feature;
canRecordPayment retains ADR-029's existing settlement exceptions.

GET `/vendor/khata/collections?month=YYYY-MM&limit=&offset=` returns net collection
lines with ledger/customer ID/name, signed amount, method, entry date, recorded
timestamp, source and reversal flag. It includes standalone/delivery receipts,
paid POS customer sales and confirmed claims once, and their signed reversal
chains. Anonymous POS receipts have no customer ledger and are outside Khata
collections. Opening credits and reversal of goods debits are not payments.
The T-071 receipt-only list/summary contract remains unchanged. All reads require
owned VENDOR/READ_HISTORY, use repeatable-read, are no-store and remain historical
at expiry. No wallet balance, bank transfer or provider verification is added.

POST `/vendor/khata/{id}/opening` takes `{type:DEBIT|CREDIT,amountPaise,note}`;
positive exact amount ≤ signed BIGINT and trimmed required note ≤500. Server IST
sets entry date; client vendor/date/source fields are not accepted. POST
`/vendor/ledger-entries/{id}/reverse` takes trimmed required `{reason}` ≤500.
Both require an active KHATA entitlement (no new expiry exemption), owned
undeleted account/source, Idempotency-Key and the existing immutable append
guards/runtime grant checks. Plan check, append, trigger balance/audit and the
minimal permanent `{id}` replay acknowledgement commit in one transaction.
Existing same-key replay checks role/vendor ownership and returns the original
ack even at expiry; changed body/path is 422. Another reversal key on the same
original is 409 ENTRY_ALREADY_REVERSED; the original is never edited/deleted.
Corrections may themselves be reversed; recursive root resolution preserves
net receipt totals and immutable product summaries through the chain. No schema,
financial backfill, ledger grants or receipt/source status rewrite is involved.

All customer reads bind accepted vendor_customers.user_id to the active customer;
matching mobile alone grants no history. Owned vendor history survives inactive/
archived customer state, plan expiry and unavailable discovery. Current due uses
canonical ledger_balances. The month selector defaults to server IST current
YYYY-MM; month debit/credit, opening/closing due and recorded paid totals use
immutable entries, including SALE/CLAIM/PAYMENT sources and payment reversals.
Product descriptions come from immutable order/sale snapshots. Per-entry payment
state is only persisted source state; claims/standalone payments do not invent
allocations or mark unrelated orders/subscriptions PAID. Current lifetime due is
distinct from the selected month's closing due. Pending/rejected claims add no
ledger credit. Responses expose billing account IDs and current maxClaimPaise;
the existing unique vendor/user linkage is preserved.

Summary accepts tab=ALL|CUSTOMERS|VENDORS, literal q and limit/offset (20/max 50).
Vendor due is reversed to the customer perspective; personal GAVE minus GOT is
receivable when positive. Global Receivable/Payable sum positive/negative account
balances independently, and Net=Receivable-Payable. Tabs/search paginate rows
without changing those global totals. All money values, including aggregate
amounts beyond JS safe integer range, remain exact decimal strings.

Personal contacts accept `{name,mobile?}` and entries accept `{contactId,direction:
GAVE|GOT,amountPaise,date:YYYY-MM-DD,note?}`. Only the active customer owns them;
they never change vendor financial ledgers. Amount is positive signed-BIGINT paise,
dates are valid calendar strings and note is max 500 characters. PATCH/DELETE
require the current version and Idempotency-Key; typed clients clear contact mobile
with clearMobile=true. Soft deletion hides records; deleting a contact also hides
its entries from reads/totals. Foreign IDs are 404, stale version is 409. All
mutations are audited, transactional and permanently replayed using minimal
ID/version acknowledgements, without contact/note/VPA snapshots in replay rows.

POST customer claims requires `{vendorCustomerId,amountPaise,method:UPI|CASH,
upiTxnRef?}` and Idempotency-Key. The billing account must be the accepted owned
link for the URL vendor; amount must be positive and <= both current account and
vendor due (422 AMOUNT_EXCEEDS_DUE). UPI references are customer statements, not
provider verification. Creation returns PENDING and notifies the vendor without
money effects. Vendor list defaults to PENDING; confirm/reject require current
version and a key, with a nonempty rejection reason. Confirmation rechecks current
due under vendor/customer/claim locks and posts one source-unique CLAIM CREDIT
before transitioning to CONFIRMED. The immutable confirmed claim is its receipt;
no duplicate payments-table credit or money movement is added. Concurrent decisions,
credit/inbox/audit failure and app recreation preserve atomicity/replay; terminal
claims and original amount/creator/reference cannot be rewritten. Normal expired-
plan settlement remains allowed under ADR-029; suspension/role/ownership still apply.

Payment UPI publication is separate from verification-only KYC: the new setting
starts null and no KYC value is copied. Only the owning vendor may PATCH
`{version,publish:true,upiId}` to explicitly share the supplied address with linked
customers, or `{version,publish:false}` to unpublish. It uses the shared settings
version and normal settlement entitlement; audit/replay records omit the address.
Customer settlement options return only that published address/payee business
name, eligibility, current due/account limits and upiAvailable/cashAvailable.
Unpublished or unavailable settlement returns no UPI address and supports cash
claims when eligible. Per user confirmation (2026-11-17), retain the optional
separate setting for later use; when unset, offer cash only. New UPI claims are
rejected with 422 `UPI_NOT_AVAILABLE` until the vendor publishes a payment UPI ID.
Existing pending UPI claims remain decidable after unpublishing; no payment is
automatically verified. External/manual UPI claims still require vendor confirmation.
Native Android UPI launch/no-app QR/copy UI is T-083, never provider verification.

### 4.10 Discovery, reviews, favorites (FR-200–FR-214)
| Method | Path |
|---|---|
| GET | `/customer/home?lat=&lng=` (categories, today's deliveries) |
| GET | `/customer/vendors?category=&lat=&lng=&sort=NEARBY|POPULAR&cursor=` |
| GET | `/customer/vendors/{id}` ; `/customer/vendors/{id}/products` |
| GET | `/customer/search?q=&lat=&lng=` |
| PUT/DELETE | `/customer/favorites/{vendorId}` |
| GET/POST/PATCH/DELETE | `/customer/addresses[/{id}]` |

T-042 implements `GET /customer/home` for active CUSTOMER sessions, returning
`{serverTime,businessDate,categories,deliveries,nextCursor}` with `Cache-Control:
no-store`. Database time determines businessDate in Asia/Kolkata; clients cannot
override date, owner or vendor. Categories are SUPPLY with ENABLED/COMING_SOON
status, sorted by admin sort order then ID; names use name_en. `available` means
category ENABLED, not vendor coverage. Hidden and BILL categories are omitted;
productTypes come from admin-managed values. Marketing/billing/provider fields
are absent. Deliveries are persisted orders due on that IST date whose accepted
vendor-customer linkage belongs to the session user. Matching mobile alone grants
no access. All statuses are preserved, including cancelled/rejected history;
expired plans, vendor suspension, inactive linked customers or deleted products
do not hide existing owned orders. Cards expose order/vendor IDs, order number,
vendor name, source, status, slot, date and snapshot product names/quantities;
addresses, customer records and financial fields are not exposed.
`limit` defaults to 20 (1–50); the last returned order UUID is the next cursor,
validated against the same owner/current IST day. Order is created_at then ID,
descending. Foreign, stale-day or invalid cursors return 400 INVALID_CURSOR.
Optional lat/lng must be provided as a valid numeric pair; optional pincode is
validated. These do not filter existing orders; discovery enforces coverage.
Refresh without a cursor when the IST day changes. Status changes load on refresh;
T-033 supplies the existing notification bell/inbox rather than duplicating it here.

Discovery sorting follows ADR-031 / FR-210: apply RULE-13 eligibility first and
place the current customer's favorites first. Within each favorite/non-favorite
group, NEARBY sorts by distance ascending; POPULAR sorts by completed (DELIVERED)
order count in the preceding 30 days descending, then distance ascending. Count
completion timestamps, not order creation; no qualifying orders means zero.
Vendor ID breaks remaining ties for deterministic pagination. Ratings, reviews,
POS sales and plan assignments do not contribute to popularity.

T-041 implements authenticated active-CUSTOMER reads above plus
`GET /customer/favorites`, `GET /customer/vendors/{id}/products/{productId}`
(returns `{items:[product],total:1}`) and
`GET /customer/vendors/{id}/media/{mediaId}/content`. All accept required numeric
`lat`, `lng` and six-digit `pincode`; list/search additionally accept category UUID,
q (literal substring, max 120), NEARBY/POPULAR, limit 1–50 (default 20) and cursor.
Search matches vendor names or active product names; the vendor products endpoint
supports q filtering and exposes current paise prices, MOQ, attributes and owned
image IDs. List responses are `{items,nextCursor}` with no ratings or review counts.
The signed keyset cursor binds customer/location/search/category/sort/favorites,
fixes the database-time popularity window, and expires after 15 minutes. Refresh
without a cursor to see new completions/favorite ordering. Eligibility is rechecked
on every page/detail/product/image read; unavailable vendors return 404
VENDOR_UNAVAILABLE. About includes address, charges and persisted holidays;
openingHours is explicitly null until business-hours settings are configured.
Media reads permit only attached READY shop/product media of eligible vendors,
using existing private storage checks; KYC and unrelated uploads remain denied.
Favorites PUT/DELETE require Idempotency-Key (max 120), with transactional user-scoped
24-hour replay/mismatch rejection. PUT requires current vendor eligibility; DELETE
can remove an unavailable vendor without exposing its data. Responses are no-store.

T-040 / FR-291: authenticated active CUSTOMER role only. Collection GET returns
`{ items: AddressResponse[] }` (default first, then creation time/ID); detail GET
returns one owned live address. POST requires `label`, `line1` (house/flat), `line2`
(street/area), `city`, `state`, `pincode` (six digits, first nonzero), numeric
`latitude` [-90,90] and `longitude` [-180,180]. `landmark` is optional and defaults
to empty; `isDefault` is optional. PATCH accepts the same fields partially; null,
unknown ownership fields and numeric strings are rejected. Empty landmark clears it.
All mutations require `Idempotency-Key` (max 120 characters), scoped to the user
across address method/target/payload, with atomic 24-hour replay; mismatches return
422 `IDEMPOTENCY_MISMATCH`. First address becomes default; setting another default
clears the previous one atomically. Clearing the current default without choosing
another returns 409 `DEFAULT_ADDRESS_REQUIRED`. DELETE soft-deletes, returns
`{ id, deleted: true }`, and promotes the oldest remaining live address when needed.
Nonempty collections always have one default. Foreign/deleted IDs return 404
`ADDRESS_NOT_FOUND`; responses use `Cache-Control: no-store`. Saving addresses
does not assert vendor coverage: discovery/checkout must combine the transactional
owned-address lookup with the existing server radius-OR-pincode helper; no provider
or address-to-coordinate inference is used.

### 4.11 POST-DELIVERY customer features (SR-01/SR-02)
These endpoints are future reference only; no routes, credentials or tests are required for this delivery. Personal Khata endpoints in §4.9 remain active.
| Area | Endpoints |
|---|---|
| Money (FR-260–FR-262) | `GET /customer/money/summary?month=`, CRUD `/customer/money/transactions` |
| Insights (FR-294) | `GET /customer/insights?month=` |
| Grocery assist (FR-282) | `POST /customer/grocery/parse` `{ vendorId, text, source: VOICE|IMAGE, locale }` → `{ matched[], unmatched[] }` |
| Bill payments (FR-271–272) | `/customer/bills/**` — TBD with partner (Q-07) |
| Referral (FR-293) | `GET /customer/referral` — TBD (Q-14) |

### 4.12 Reports, notifications, plans, content
| Method | Path |
|---|---|
| GET | `/vendor/reports/summary?from=&to=` ; `/vendor/reports/sales-daily` (table data) ; `/vendor/reports/products` |
| POST | `/vendor/reports/exports` `{ from, to, format: CSV }` → `{ exportId }` ; GET `/vendor/reports/exports/{id}` → `{ status, downloadPath } (authenticated download endpoint; no public filesystem path)` |
| GET | `/notifications?role=&category=` ; POST `/notifications/read` `{ ids | all }` ; DELETE `/notifications` |
| GET/PUT | `/me/notification-prefs` |
| GET | `/vendor/plans` ; GET `/vendor/plan` (current, entitlements) |
| GET | `/content/faqs?topic=` ; `/content/legal/{type}` |

T-101 implements POST `/vendor/reports/exports` with required Idempotency-Key and
`{ from, to, format: CSV }` (inclusive valid IST dates, max 366 days), returning
`{ exportId }`. Generation completes synchronously under 10,000 product groups /
8 MiB; 413 REPORT_EXPORT_TOO_LARGE never creates a truncated ready file. GET
`/vendor/reports/exports/{id}` returns READY/EXPIRED, dates, createdAt/expiresAt,
format, sizeBytes, sha256 and a nullable same-API authenticated downloadPath. GET
`/vendor/reports/exports/{id}/download` streams immutable UTF-8 CSV bytes as an
attachment with no-store/nosniff. Active BUSINESS/PREMIUM, held vendor role,
suspension and actor/vendor ownership are rechecked on create/replay/status/
download; foreign IDs are 404, expired artifact download 410. Artifact/retry cache
expires after 24 hours and is removed by bounded worker cleanup, independently
of source financial retention. Same-key mismatch is 422 IDEMPOTENCY_MISMATCH;
identical concurrent requests reuse one artifact/audit. Summary/daily-or-weekly/
all product groups share one repeatable snapshot, including numeric semantics
and unknown/gap metadata. Uniform quoted CSV sections preserve exact paise/pack/
volume strings; untrusted formula/control prefixes are neutralized as text. No
public filesystem URL, PDF, share provider or new financial mutation is introduced.
T-102 owns actual mobile download/share interaction.

T-100 implements the three report GET routes above. `from`/`to` are inclusive IST
dates supplied together (max 366 days), or both omitted for server Today. Vendor
identity is session-derived; unknown selectors are rejected. No-store/repeatable
snapshot and held/active role/suspension guards apply. Summary follows assigned-plan
READ_HISTORY access including approved expiry history; daily/product tables require
active BUSINESS/PREMIUM ADVANCED_REPORTS (403 PLAN_FEATURE_LOCKED otherwise).
Gross sales use actual delivered/POS completion/sale dates, with stored charges;
counts use scheduled-range orders. Report earnings are net receipt credit roots
PAYMENT/SALE/CLAIM plus walk-in POS paid once, by ledger value date; opening credits
and pending claims are excluded. Reversal chains can make net receipts negative.
Pending Khata receivable and active customers are current, independent of range.
Summary includes product/charge/discount/unitemized-gap reconciliation and frozen
milk litres/unknown-line disclosure. Daily sales include zero days (<=62 days),
otherwise clipped Monday-based weeks. Product table groups immutable ID/name/pack
snapshots; exact integer packs/paise strings, limit 1–50/offset, global count/total.
Responses include normalized from/to, serverTime and current IST businessDate.
Legacy unknown milk classification/volume is never inferred from current products.
CSV/T-101 remains separate; no export stub or deferred chart/PDF provider added.

T-103 implements `/vendor/plans` (active DB catalog, integer-paise prices, approved
tier features/caps) and `/vendor/plan` (owned assignment ID/tier/dates, lifecycle
status, effective features, active customer count and growth availability).
Vendor responses exclude internal reasons/admin/audit identifiers. States are
UNASSIGNED, SCHEDULED, ACTIVE, EXPIRED and UNAVAILABLE; setup has limit 50 and no
paid features. No checkout, invoice or payment record is fabricated.

Plan administrators (SUPER_ADMIN/FINANCE, `plans.manage`) use GET `/admin/plans`
and `/admin/vendors/{id}/plan`, POST `/admin/vendors/{id}/plan-assignments`
`{ planId, startsAt, endsAt, reason }`, and POST
`/admin/vendors/{id}/plan-assignments/{assignmentId}/extend` `{ endsAt, reason }`.
Mutations require bearer session, X-CSRF-Token and Idempotency-Key. Dates must be
timezone-qualified ISO timestamps; end must be after start and DB now. Extension
targets the current owned assignment and strictly increases its end; it returns
a new assignment ID while retaining old dates/audit as history. A new assignment
supersedes the current row immediately; a future start remains SCHEDULED without
new-business access until validity begins. Earlier authorized history/settlement
operations remain available under ADR-029 and their normal domain rules.
Permanent actor-scoped replay returns the original result; changed payload/path
returns 422 IDEMPOTENCY_MISMATCH. Invalid input/dates return 400; unavailable plan
409; unknown vendor/current assignment 404; forbidden role/CSRF/suspension 403.
Assignment, audit, cap projection, replay identity and 7/3/1/expiry jobs commit
atomically. Catalog editing/admin screens are supplied by T-156; billing remains deferred.

T-156 implements PUT `/admin/plans/{id}` with `{ name, status, isPopular,
expectedUpdatedAt, reason, prices: [{ duration, pricePaise }] }`. All three catalog
durations are required once each; paise must be non-negative safe integers.
Approved tier codes/caps/features are read-only; attempts to submit policy fields
are rejected. `updatedAt` is returned by catalog reads; stale edits return 409
PLAN_CATALOG_CHANGED. Catalog metadata/prices, audit and permanent replay commit
atomically. INACTIVE catalog status also removes active assignment entitlements;
the admin screen explains this effect. Prices remain reference data, not payments.

GET `/admin/plan-vendors?search=&offset=` is a plans.manage-scoped lookup returning
only vendor ID/business name, 20 rows per page. It grants no KYC/customer/contact
access. GET `/admin/vendors/{id}/plan-history?offset=` returns 20 retained records
with reason, validity, superseded time, admin/audit IDs. Search is limited to 80
characters; offset is an integer from 0 to 1,000,000. All routes require the
existing SUPER_ADMIN/FINANCE plan permission. Admin BFF forms retain server-only
credentials and require same origin, session CSRF and operation/target-bound keys.

T-032 implements these notification routes and PUT `/me/devices/current`.
Session identity owns all reads/mutations; optional role must be held by that user
(default active role). Customer DELIVERY filtering is rejected. List supports
category ALL/ORDERS/PAYMENTS/DELIVERY/SYSTEM, limit 1–100 (default 50), offset ≥0;
returns items/total and role-wide unreadCount. Items expose id/role/category/type,
generic English title/body, safe internal path and UTC createdAt/readAt only.
Rows cleared or ≥90 days old are invisible. Read accepts exactly ids (1–100 UUIDs)
or all=true, plus optional role; foreign/wrong-role IDs fail atomically. Clear is
role-scoped. Every mutation requires Idempotency-Key. Preferences replace the four
orders/payments/delivery/system booleans; they affect optional pushes, not inbox
storage or mandatory KYC/security. Marketing preferences remain excluded.
Current-device updates derive the device from the authenticated session, never a
client device/user ID. pushEnabled is required; a token is required when enabled.
Null/omitted pushToken with false removes it. Only Android registration is active;
responses contain deviceId/pushEnabled, never tokens. Logout clears affected tokens.
Notification creation is internal to authorized domain transactions. FCM acceptance
is not proof of device delivery; live delivery and T-033 handling require separate
evidence. Existing low-stock domain events are not consumed without real entitlement
policy from T-084/T-103; this is not a module/event-coverage pass.

### 4.13 Admin (`/admin/**`, FR-400–FR-413)
T-150 implements password login → five-minute challenge → mandatory TOTP verification/enrolment → session. `GET /admin/auth/challenge` reads enrolment setup using the pending bearer credential; `GET /admin/auth/me` returns only id/role/permissions. These are server-to-server BFF operations; the browser receives httpOnly Strict cookies (Secure over HTTPS), while the Next.js server supplies the opaque bearer to the API. Logout additionally requires `X-CSRF-Token`; all mutations require `Idempotency-Key`, but auth responses are never replay-cached. Five password/TOTP failures lock an account for 30 minutes; session expiry is 30 minutes idle/eight hours absolute. Unannotated admin routes and unlisted permissions are denied. Local operator provisioning uses breached-password checks; T-162 adds account management below.

`POST /admin/auth/login`, `/admin/auth/totp/verify`, `/admin/auth/logout`; `GET /admin/dashboard`; `GET /admin/kyc?beforeId=`, `GET /admin/kyc/{submissionId}`, `POST /admin/kyc/{submissionId}/decision` (T-022); document reads use `GET /admin/media/{mediaId}/content` (authorized private stream, audit-logged); `GET/PATCH /admin/vendors[/{id}]`, `POST /admin/vendors/{id}/suspend|reinstate`; `GET/PATCH /admin/customers[/{id}]`; CRUD `/admin/categories`, `/admin/plans`, `/admin/faqs`, `/admin/legal`, `/admin/config`; `GET /admin/audit-logs`; `GET/POST /admin/data-requests`; `POST /admin/reports/exports`; CRUD `/admin/admins`.

T-154 implements GET `/admin/dashboard`, with `dashboard.read` permission
(SUPER_ADMIN under ADR-026), live session authorization and `Cache-Control: no-store`.
One database statement returns `serverTime`, `vendorsTotal`, `vendorsSuspended`,
`kycPending` (MANUAL_REVIEW), `kycVerified`, `customersTotal`, `customersBlocked`,
`ordersTotal`, `ordersDelivered`, `ordersFailed`, `recordedGmvPaise`,
`gmvScope: DELIVERED_ORDERS_ONLY`, `planAssignmentsTotal` and `planRevenueStatus: UNAVAILABLE`. Counts are all-time
retained rows. Customer accounts require a CUSTOMER role (including dual-role,
blocked and deleted accounts); vendor-owned offline links are not accounts.
The available GMV component is the sum of persisted DELIVERED order totals, including stored delivery
charges/discounts, returned as a decimal integer paise string for exact BigInt
precision. It is not payment receipts or platform revenue. Full PRD platform GMV also includes quick sales; that component is unavailable before T-079/T-080 and is not fabricated here. Delivery success is
DELIVERED / (DELIVERED + FAILED), with no percentage when there are no completed
attempts. Pending/cancelled/rejected orders are excluded from this denominator.
Plan grants count all audited assignment rows, including superseded history;
there is no billing revenue calculation or purchase inference. No date filter or
forecast is implemented. Aggregate metrics expose no individual account/PII data.
Actual order/delivery writers remain T-045/T-049; seeded fixtures only verify reads.

T-155 implements GET `/admin/vendors` and `/admin/customers` with optional search
(name/mobile/ID, at most 80 characters) and offset (0–1,000,000), 20 records/page;
GET `/admin/vendors/{id}` and `/admin/customers/{id}` return retained details.
Customer management targets app accounts holding CUSTOMER, including dual-role
accounts, rather than vendor-owned offline contact records. vendors.read and
customers.read permit the corresponding views; FINANCE has neither permission.
Vendor detail includes safe read-only KYC/plan state, not private KYC documents.

POST `/admin/vendors/{id}/suspend|reinstate`, PATCH `/admin/vendors/{id}` (display
badges), and POST `/admin/customers/{id}/block|unblock` require the corresponding
manage permission (OPS/SUPER_ADMIN), CSRF and Idempotency-Key. Bodies contain
`{ reason, expectedUpdatedAt }`; badge PATCH additionally accepts `badges`, up to
10 unique trimmed display labels, each 1–40 characters. Labels do not alter KYC,
plan or discovery authorization. Other policy/status fields are rejected.
All mutations return 200; stale records/deleted accounts return 409, changed
replay payload/path 422. Status, redacted before/after audit and permanent replay
commit atomically. Customer block revokes active sessions and clears push tokens
under the session user lock; verified-OTP login fails ACCOUNT_BLOCKED until
unblocked. Unblock requires fresh login and cannot reactivate deleted accounts.
Suspension persists the server guard flag; T-041/T-045 must also enforce it on
discovery/new order acceptance. Those downstream journeys remain unverified.

T-153 implements `GET/POST /admin/categories` and `PUT /admin/categories/{id}`.
OPS/SUPER_ADMIN require `categories.manage`; writes also require CSRF and a
1–120 character Idempotency-Key. Fields: `code` (uppercase identifier), `name`
(English), `icon` (identifier or empty), `type` (SUPPLY/BILL), `status`
(ENABLED/COMING_SOON/HIDDEN), nonnegative integer `sortOrder`, `productTypes`
(up to 50 unique nonblank names). List returns `{ items }` in order/code order.
Hidden replaces removal and preserves vendor references. Type changes are rejected
when a vendor references the category. Duplicate code returns 409, missing ID 404,
changed retry payload/path 422. Actor-scoped concurrent replay, category write and
immutable before/after audit commit together. No bill-payment actions are added.

T-152 implements `GET /admin/audit-logs` with `audit.read` (SUPER_ADMIN only), no-store responses and no write endpoint. Optional `action` (uppercase/underscore, ≤64), `actorId` and `beforeId` (UUID cursor) filters return `{items, hasMore}` in descending `(at,id)` order, at most 50 rows. Each item includes actor type/id, action, entity/id, redacted before/after, socket IP and UTC time. Historical unavailable values remain null. S-A-16 calls this only from the Next.js server; no staff token reaches the browser.

## 5. Key Examples

### 5.1 Place order
```http
POST /api/v1/customer/orders
Authorization: Bearer eyJ…
Idempotency-Key: 0f8d6a1e-7c1b-4a8e-9a0b-3f0d1c2e4b5a
Content-Type: application/json

{
  "vendorId": "0192f…",
  "items": [{ "productId": "0192f…a1", "qty": 2 }, { "productId": "0192f…a2", "qty": 1 }],
  "addressId": "0192f…ad",
  "deliveryDate": "2026-10-20",
  "timeSlot": "07:00-08:00",
  "paymentMode": "POD_UPI",
  "expectedTotalPaise": 13000
}
```
```json
201 Created
{
  "id": "0192f…o1", "orderNo": "ORD00012345", "status": "NEW",
  "deliveryDate": "2026-10-20", "timeSlot": "07:00-08:00",
  "items": [
    { "productId": "…a1", "name": "Cow Milk", "unit": "1 L", "unitPricePaise": 5000, "qty": 2, "lineTotalPaise": 10000 },
    { "productId": "…a2", "name": "Curd", "unit": "500 g", "unitPricePaise": 3000, "qty": 1, "lineTotalPaise": 3000 }
  ],
  "subtotalPaise": 13000, "deliveryChargePaise": 0, "discountPaise": 0, "totalPaise": 13000,
  "paymentMode": "POD_UPI", "paymentStatus": "UNPAID", "version": 1
}
```
If server total ≠ `expectedTotalPaise` → `409 PRICE_CHANGED` with the new quote.

### 5.2 Mark delivered with payment
```http
POST /api/v1/vendor/orders/0192f…o1/transitions
Idempotency-Key: 6b1c…
{ "to": "DELIVERED", "version": 3, "payment": { "collected": true, "method": "CASH", "amountPaise": "13000" } }
```
Response: updated order (`paymentStatus: PAID`, assuming snapshot total 13000).
Atomic effects: ORDER DEBIT 13000 + immutable receipt/PAYMENT CREDIT 13000,
stock −2/−1 for the saved quantities, timeline and customer inbox/outbox notice.
Live push delivery requires the configured worker/provider and separate verification.

### 5.3 Create subscription (vendor)
```json
POST /api/v1/vendor/subscriptions
{ "vendorCustomerId": "…", "productId": "…", "qty": 1, "weekdays": ["MON","TUE","WED","THU","FRI","SAT","SUN"],
  "startDate": "2026-10-21", "endDate": null, "timeSlot": "07:00-08:00", "paymentMethod": "CASH" }
→ 201 { "id": "…", "status": "ACTIVE", "dailyAmountPaise": 4800, "monthlyEstimatePaise": 148800, "version": 1 }
```

### 5.4 Error example
```json
422 { "code": "BELOW_MOQ", "status": 422, "title": "Quantity too low",
      "errors": [{ "field": "items[0].qty", "code": "BELOW_MOQ", "message": "Minimum order is 2" }] }
```

## 6. Validation Summary
Server re-validates everything listed in SRS/SCREEN_SPECIFICATIONS (regexes, ranges, RULE-xx). DTOs use `class-validator` + whitelist (`forbidNonWhitelisted: true`). Unknown enum values from newer clients are rejected with `VALIDATION_FAILED`.

## 7. Versioning & Compatibility
- URI major version (`/v1`). Additive changes only within v1; mobile tolerates unknown fields/enum values (maps to `unknown`).
- Breaking changes require `/v2` or a force-update via `minVersion` with ≥ 30 days overlap.

## 8. Open Questions
Bill payments, coupons, referral endpoints pending Q-07, Q-06, Q-14. Billing checkout payload depends on ADR-015.

## 7. Approved delivery contract boundaries
ADR-024: no active Money/insights/recognition/BBPS/referral/coupon/review/banner/broadcast, automated KYC webhook or billing checkout/verification/webhook/invoice routes. Future descriptions above remain POST-DELIVERY only. Unsupported client inputs such as Rating sort, coupon discount or provider status cannot bypass active server validation.

Manual KYC approval/rejection records reviewer, reason, method MANUAL_REVIEW, audit and notification; provider checks are NOT_RUN. `POST /admin/vendors/{id}/plan-assignments` and `POST /admin/vendors/{id}/plan-assignments/{assignmentId}/extend` accept validated catalog plan/dates/reason and require permission/idempotency; record audit and update effective entitlements atomically. `GET /vendor/plan` shows real assigned validity/limits. No assignment creates a payment, invoice or revenue. ADR-029 resolves Q-04: no automatic trial/grace; expired assignments retain history/settlement and normally permitted existing-order operations but deny new business/customer additions/reactivations; over-limit downgrade retains records and restricts additions/reactivations while applying new feature gates. No fallback to the pre-assignment allowance. Retain A-04/RULE-13 visibility baseline; Q-18 does not block the manual assignment service.

Address/discovery requests accept manual pincode/address/validated coordinates or device GPS; coverage checks stay server-side without a maps provider. Reports are tables and CSV-only authorized downloads. Basic `/config`/admin config uses existing API/DB, not campaign tooling.

ADR-025: active client platform is Android; keep compatible iOS enum values/contracts for later validation. Existing source/OpenAPI/generated clients are unchanged by this documentation revision; reconcile from source under authorized task implementation, never hand-edit generated artifacts.

### T-022 manual KYC contract
`POST /vendor/kyc` accepts `aadhaarFrontMediaId`, `aadhaarBackMediaId`, `panMediaId`,
`pan`, `holderName`, `bankName`, `accountNumber`, `accountNumberConfirmation`, `ifsc`,
and optional `upiId`. Requires active/held VENDOR role, completed business information,
three distinct owned READY KYC_DOC attachments and an Idempotency-Key. Uploaders supply
already-masked Aadhaar (ADR-027); no Aadhaar number is accepted or automatically validated.
This smallest slice saves all submission fields atomically rather than exposing a partial
KYC/bank draft. T-024 owns the mobile form. Invalid/confirmation input returns 400,
unavailable attachments 404, invalid state/incomplete business 409 and changed-key reuse 422.
Submission creates a revision in MANUAL_REVIEW and advances onboarding to step 4.

`GET /admin/kyc` requires `kyc.review`, returns `{items,hasMore}` (50 pending revisions,
oldest `(submittedAt,id)` first); `beforeId` is the continuation cursor. Detail and
`POST /admin/kyc/{submissionId}/decision` use revision IDs, not vendor IDs.
Decision body is `{decision: VERIFIED|REJECTED, reason}` with 3–500 characters after
trimming; Idempotency-Key and X-CSRF-Token are required. OPS/SUPER_ADMIN can review;
SUPPORT/FINANCE cannot. Reads are no-store; response objects expose only PAN/account
last-4, document IDs and the other submitted business fields, never full numbers/ciphertext.
Revision, vendor status, immutable redacted audit reference and owned durable in-app notice
commit together. Rejection permits a new revision; a closed revision cannot be edited/deleted.
Reason/reviewer/time remain on the revision; free-text reasons are omitted from general
audit snapshots. Status/method/provider evidence is explicit: MANUAL_REVIEW and NOT_RUN.
Push/SMS delivery is not claimed; the notice endpoint is runnable before T-032.

Development/test PAN and account encryption uses FIELD_ENCRYPTION_KEY with AES-256-GCM,
fresh nonces and vendor/field-bound AAD. No automatic secret fallback exists. Staging/production
writes return 503 KYC_ENCRYPTION_UNAVAILABLE until the documented KMS envelope path is
implemented/configured; local task evidence is not production encryption readiness.

### T-158 English CMS and app-config contract

Implemented paths, all under `/api/v1`: public `GET /content/faqs?topic=&offset=`
returns `{items,total}` (20 records, published only; topic is a lowercase slug);
`GET /content/legal/{type}?version=` returns exact published `{type,version,title,
text,sha256,publishedAt}` (TERMS/PRIVACY; omitted version selects current).
Public content reads cache at most 60 seconds. Missing legal publication is 404
LEGAL_NOT_PUBLISHED, never placeholder wording.

Admin `GET /admin/faqs?topic=&offset=`, `/admin/legal` (latest 20 versions),
`/admin/legal/{type}?version=` and `PUT /admin/faqs/{id}`, `/admin/legal/{type}`
require cms.manage (SUPER_ADMIN/OPS). `GET/PUT /admin/config` require config.manage
(SUPER_ADMIN only). All admin responses are no-store; writes require current
session/CSRF and Idempotency-Key, rechecked inside the same transaction as content,
audit and replay. There is no raw HTML renderer or remote-content URL fetch.

FAQ input: `{expectedUpdatedAt:null|string,topic,question,answer,published}`;
null creates a new caller-generated UUID, nonnull compares the server timestamp.
Legal input: `{expectedVersion:null|string,version,title,text}`; publishing appends
an immutable version and atomically moves the current pointer. Version reuse is
409 LEGAL_VERSION_EXISTS; stale edits are 409 VERSION_CONFLICT; changed-body/key
reuse is 422 IDEMPOTENCY_MISMATCH. FAQ hiding changes public visibility without
deleting records. Plaintext bounds: question 200, answer 5000, title 120, legal
text 50000 characters; version identifiers up to 50 safe characters.

Config input `{expectedUpdatedAt:null|string,minVersionAndroid,flags}` validates
numeric major.minor.patch and at most 50 boolean presentation flags with safe
names. Response adds updatedAt; existing public `/config` response stays unchanged.
Flags do not authorize entitlements or enable deferred routes. The active Android
app's existing four-minute/resume refresh meets TC-407. Existing consent rows are
not rewritten by legal publishing; mobile CMS display/consent integration belongs
to T-107/T-126. Storage namespaces and handoff are documented in DATA_DESIGN/admin
README. No migration is required for the existing app_config JSONB store.

### T-106 vendor settings and re-verification

`GET /vendor/settings/profile` returns VendorProfileResponse, distinct from the
existing subscription `GET/PATCH /vendor/settings`. `PUT /vendor/settings/business`
accepts VendorBusinessEditDto (existing business fields plus required shared
settings version); `PUT /vendor/settings/delivery` accepts version, integer paise
charges/minimum, at most 12 explicit non-overlapping IST HH:mm-HH:mm timeSlots,
acceptingToday and nullable IST HH:mm sameDayCutoff. ADR-041 adds optional
slotCutoffs entries `{timeSlot, cutoff}`: unique configured slots and HH:mm cutoffs
strictly before slot start. Omission preserves overrides for retained slots;
explicit `[]` selects the shared fallback. Each enabled same-day slot requires
an override or shared cutoff; an empty slot list stays empty. Both return owned profile, increment the
shared settings version and require Idempotency-Key with atomic audit/replay.
Role/suspension/ownership is checked before replay. No input permits checkout
Khata, entitlement changes, actor/vendor IDs or historical bill modification.

`PUT /vendor/kyc` accepts KycRevisionDto: existing private KYC inputs plus UUID
expectedSubmissionId. It creates a new PENDING revision with encrypted banking
fields, supersedes an older pending revision when applicable and sets vendor KYC
to PENDING. Reviewed business-name edits copy encrypted evidence into a new PENDING
name snapshot. Customer discovery pauses until authorized approval (ADR-034);
normal plan/vendor eligibility still applies afterward. Initial MANUAL_REVIEW
must be decided before replacement; initial POST cannot replace pending edits.
Queue/reviewer accepts MANUAL_REVIEW/PENDING; only the latest open revision can be
decided. Approved/rejected/superseded revisions and submitted fields cannot mutate.
Stale settings/submission is 409 VERSION_CONFLICT; changed-key replay is 422
IDEMPOTENCY_MISMATCH. Responses never include raw PAN/account or stored ciphertext.

KycResponse adds optional nullable businessName; VendorSettingsResponse adds
optional nullable sameDayCutoff for compatibility with old replay snapshots.
T-192 also adds optional slotCutoffs to settings/profile and CheckoutOptions, plus
sameDayTimeSlots in CheckoutOptions. For today's date, mobile checkout and Vendor
on-behalf ordering use the remaining sameDayTimeSlots; future dates use timeSlots.
The server's IST clock closes each slot exactly at its effective cutoff and
rechecks both quotes and submissions. OrderQuote.sameDayCutoff is the selected
slot's effective cutoff. Pauses, holidays, eligibility, coverage, stock and
recurring D-1 cutoff/generation rules remain unchanged.
Existing operations remain unchanged. Re-verification continues manual review,
provider checks NOT_RUN and existing production KMS fail-closed policy. The two
T-106 migrations and focused check/manual handoff are recorded in mobile README.

### T-126 personal account profile

`GET /me/profile` returns `{id,mobile,name,email,photoMediaId,updatedAt}` for the
current authenticated ACTIVE user. `PUT /me/profile` accepts only required
`{expectedUpdatedAt,name,email,photoMediaId}` with required Idempotency-Key. Name is
trimmed/nonblank and at most 120 characters; email is nullable validated contact
text (at most 254), not verified by saving; photoMediaId is nullable and must be
an owned READY PROFILE attachment. Mobile, status, user/vendor/actor IDs, roles,
business name and KYC identity cannot be supplied. No edits to historical records.

ProfileResponse.updatedAt is a server date-time and the exact optimistic token.
A stale token returns 409 VERSION_CONFLICT; altered same-key body returns 422
IDEMPOTENCY_MISMATCH; unowned/wrong-purpose media returns 404 MEDIA_NOT_FOUND.
Ownership/ACTIVE user is rechecked before replay under the user lock. Profile,
monotonic updatedAt, PII-minimized audit change-flags and 24-hour replay commit
atomically; failed audit rolls back all. Both responses are no-store. Existing
session/auth and public /me contracts remain unchanged. Photos continue through
the existing owned media upload/content APIs. No schema migration/dependency.
Mobile recovery/cache/photo/actual-device limitations are in mobile README T-126.

### T-162 admin accounts and platform CSV

GET `/admin/admins?offset=0` (20 rows, offset 0..100000) returns `{ items, total }`.
POST `/admin/admins` accepts `{ email, password, role, reason }`, returns 200.
PATCH `/admin/admins/{id}` accepts `{ role, status, expectedUpdatedAt, reason }`.
Both return only `{ id, email, role, status, totpEnrolled, updatedAt }`. All three
require admins.manage (SUPER_ADMIN). The four ADR-026 roles are fixed; status is
ACTIVE/DISABLED. Disable is the removal operation; no hard-delete endpoint.
Email is immutable, unknown fields are rejected. Password length 12..128, breached
password rejection (400 PASSWORD_BREACHED), and fail-closed HIBP outages (503)
apply. New accounts must enroll TOTP before receiving their first session.
Self changes return 409 ADMIN_SELF_CHANGE_FORBIDDEN; stale updates 409
ADMIN_CHANGED; missing targets 404; duplicate email 409 ADMIN_EMAIL_EXISTS.
Actual role/status changes revoke all target sessions and pending challenges.

POST `/admin/reports/exports` requires reports.export (SUPER_ADMIN/FINANCE) and
`{ kind: PLATFORM_SUMMARY }`. Returns 200 `{ filename, csv, snapshotAt }`; the BFF
serves this bounded UTF-8 BOM/CRLF content as a no-store CSV attachment. One SQL
snapshot supplies current vendor/KYC/customer counts, retained order counts,
delivered-order/POS/combined gross as exact integer paise, and manual assignment
count. No personal records are exported; plan revenue is UNAVAILABLE, gross is
not receipts. This is an aggregate retained-history snapshot, without date filters.

Writes require Idempotency-Key and X-CSRF-Token and recheck current authorization
inside the transaction, including retries. Existing idempotency_keys stores the
safe response for 24 hours under an actor-scoped key and keyed canonical request
digest (no raw passwords). Different path/body reuse returns 422; expired cache
permits a fresh operation, still subject to email/version constraints. Account
change/reason audit, session revocation, export audit and replay commit atomically.
Private responses are no-store. No public export URLs or new retention policy.

### T-019 self-service deletion (FR-008 / US-006 / ADR-035)

GET `/me/deletion` returns `{ vendor, outstandingReceivablesPaise }` for the live
session owner. Positive vendor balances are summed individually as exact text
paise (advances do not hide another customer's debt). POST `/me/deletion/otp`
requires X-Device-Id/Idempotency-Key and sends an SMS code to the server-owned
mobile, with the existing provider policy, 30-second resend and five-minute TTL.
Deletion challenges are bound to DELETE_ACCOUNT:userId and cannot serve as login
or another account's OTP. Shared mobile/IP/device send budgets remain intact.
No client mobile/owner/role is accepted. Responses are no-store.

POST `/me/deletion` accepts `{ code, acknowledgeReceivables }` and requires
Idempotency-Key. If current vendor receivables are positive and acknowledgement
is false, returns 409 RECEIVABLES_ACK_REQUIRED before consuming the OTP. Fresh OTP
verification is single-use. The transaction rechecks active account/session and
dues, records the request/deadline and audit, changes the user to DELETED, revokes
all sessions/push tokens and suspends its vendor. Returns 200
`{ requestId, requestedAt, eraseBy, status: PENDING_ERASURE }`. It never cancels
financial obligations or changes ledger totals. Old/revoked credentials cannot
replay a success; duplicate/concurrent confirmations cannot create extra requests.
Failed durable writes roll back deactivation and return 503 DELETION_UNAVAILABLE;
the consumed OTP may require resend. OTPs are not persisted in replay bodies/logs.

The worker's bounded personal-erasure stage starts on day 29, skips HELD requests,
atomically tombstones the user/profile, clears vendor/KYC personal fields and
marks media ERASING. File removal uses fixed private roots/server-generated keys,
retries missing files idempotently and finishes ERASED/audit only after cleanup.
KYC ordinary mutation guards remain; the retention exception requires the deleted
owner, a due ERASING request and transaction-local retention context, and permits
only exact erasure values. Financial/counterparty identity required for retained
records remains access-controlled; a new registration gets a distinct identity.
Admin privacy/hold review and long-term financial/audit expiry are T-161;
90-day backups and deletion replay before restore serves traffic remain T-175.

### T-161 administrative privacy (FR-412 / FR-008 / ADR-035)

All `/admin/data-requests` operations require a live SUPER_ADMIN session with
privacy.manage and return no-store. No administrator deletion-confirmation bypass.
GET returns `{items,total}` with offset 0..100000, 20 rows/page; mixed deletion/export
rows contain id, userId, kind, status, createdAt, deadline, nullable reason and version.
POST accepts `{userId,identityVerified:true,reason}` (trimmed 3..500 characters),
requires Idempotency-Key/X-CSRF-Token and creates metadata only. Subject existence
and live authorization are checked within the transaction. It returns a request row.

POST `/{id}/hold` accepts `{action:HOLD|RELEASE,expectedVersion,reason}` with the same
write headers. Locks serialize with the worker; stale edits or ERASING state return
409. Pending holds pause personal erasure; release restores eligibility, including
overdue work. ERASED rows may receive remaining-evidence holds (ERASED_HELD); these
never restore personal data. Every change increments version and audits the reason.
Any hold conservatively pauses shared audit/source expiry. Owner-scoped financial
erasure checks the individual request. Requests remain visible while held.

GET `/{id}/export` returns `{filename,json}` for the requesting administrator only;
another administrator gets 404, expiry after 24 hours returns 410. Every successful
read builds a fresh repeatable-read snapshot and audit event; no artifact/public
URL or prior content is persisted/replayed. The admin BFF turns this envelope into
an attachment. Explicit projections include own profile/consents/addresses/settings,
owned transaction and subscription records, personal Khata and masked KYC metadata.
Credentials, document bytes, full encrypted bank/PAN values, third-party contacts
and free-text notes are excluded. Exact paise are JSON strings. More than 1,000 rows
per collection or 4 MiB returns 413 without partial output. A manifest describes
this structured subset; authorized private delivery to the verified subject is manual.

Write replay is permanent actor-scoped metadata in management_requests; path/body
mismatch returns 422. Canonical request hashes are HMAC-keyed by ADMIN_TOTP_KEY;
raw request bodies are never stored alongside digests or logged. Live role/CSRF
checks apply to retries. Generic idempotency response caching is disabled for these
routes. Invalid bodies/keys return 400, missing/forbidden sessions 401/403. Existing
OpenAPI definitions remain unchanged; three paths/five schemas are additive.

## Phase 3 additive workflow contracts (T-187, 2026-12-09)
- GET `/api/v1/vendor/customers/{id}/activity`: authenticated Vendor and owned customer before READ_HISTORY; repeatable-read order/subscription/payment pages, offsets default 0/page 20, exact decimal-string totals and signed ledger due. Payments include actual receipts, paid linked POS and CONFIRMED claims as distinct PAYMENT/POS/CLAIM sources; pending/rejected claims excluded; no personal Khata disclosure. Foreign customer is 404; Customer role denied.
- POST `/api/v1/vendor/orders/checkout-options`, `/quote`, and `/api/v1/vendor/orders`: authenticated Vendor supplies owned ACTIVE vendorCustomerId and explicit delivery-address snapshot (no saved Customer address ID). Server derives Vendor, validates coverage/dates/slots/MOQ/current tier, recomputes prices; placement requires Idempotency-Key and persists normal APP/NEW order, audit and existing notifications atomically. Linked Customer visibility follows explicit account association, never matching mobile alone. No role impersonation or Customer address-book modification.
- ProductResponse optional `stockTracked`: omission/null preserves tracked behavior for old servers/caches. BASIC/STANDARD fulfil without stock mutations; BUSINESS/PREMIUM enforce tracked stock. Stock management remains BUSINESS+.
- AdminDashboard adds optional `recordedPosSalesPaise` and `recordedPlatformSalesPaise`; old `recordedGmvPaise`/DELIVERED_ORDERS_ONLY meaning retained. New fields are recorded value, not cash receipts or fabricated plan revenue.
- OTP login validates published Terms/Privacy pointers; stale/unpublished versions reject with CONSENT_OUTDATED/CONSENT_UNAVAILABLE; missing renewed consent returns CONSENT_REQUIRED. Public legal route behavior is unchanged. User content publication remains T-189 TODO.
- Recurring generic Customer cancellation respects PAST_CUTOFF; normal APP cancellation unchanged. Subscription MOQ applies to create/explicit quantity changes; existing approval/resume/non-quantity edits preserve agreed quantities (ADR-040).
OpenAPI and both clients regenerated from source. No database schema migration or replacement of existing endpoints.


## T-194 / ADR-043 subscription basket extension (2026-12-13)

No endpoint is removed. `POST /customer/subscriptions` accepts exactly one of
legacy `{productId, qty}` or `items: [{productId, qty}, ...]` (1-50 unique
products). Vendor/address, weekdays, inclusive date range, time slot and external
payment preference remain shared and server-validated. Mixed shapes, duplicate,
foreign, inactive, fractional/zero/below-MOQ or overflowing lines fail atomically.
The server derives every price and records one subscription and one immutable
revision with every line. No setup payment/ledger/stock mutation is added.

Subscription list/detail adds optional-compatible `items` containing productId,
productName, qty, unitPricePaise (exact string) and MOQ. Historical single-product
rows expand from their existing product/quantity; cached/older responses without
items remain supported by mobile. Legacy productId/qty remain the primary line;
aggregate daily/monthly amounts include all items. Statement delivered snapshots
already aggregate the lines of the single generated order.

PATCH may send the full existing `items` product set with new quantities; it
cannot change products after creation, nor combine items and legacy qty. Existing
shared-schedule/version/cutoff rules apply. A non-quantity edit or approval/resume
retains agreed below-current-MOQ quantities; an actual line quantity change must
meet that product's current MOQ. Vendor legacy qty edits affect only the primary
line; the UI identifies it explicitly, and other lines remain intact.

Permanent Idempotency-Key replay covers the complete basket, notices/references
and schedule. The worker generates one order per subscription/date, all items,
one delivery charge, exact total and combined milk-capacity use. Existing tenant,
plan/approval, holiday/skip/pause, price/stock and financial rules remain. Contract
and both clients were regenerated from DTO/schema source, not hand-edited.


## Customer Expenses (T-197 / ADR-044)

All routes require a current active Customer session, recheck record ownership and
return Cache-Control: no-store. Values are exact integer paise encoded as strings.

- GET /api/v1/customer/expenses: month=YYYY-MM (default database IST month),
  view=EXPENSES|UPCOMING, source=ALL|ORDER|SUBSCRIPTION|MANUAL, limit=1..50,
  offset>=0. Returns businessDate, month, summary, items, filtered total. Summary
  always covers the complete selected month across sources, independent of view,
  source and pagination: totalPaise, orderPaise, subscriptionPaise, manualPaise,
  upcomingPaise and upcomingCount. Upcoming is excluded from totalPaise.
- POST /api/v1/customer/expenses: amountPaise, date (YYYY-MM-DD), category
  (1..60 trimmed characters), note (0..500). Positive amount <= signed BIGINT.
- PATCH /api/v1/customer/expenses/:id: full replacement of those four editable
  values plus current version. Only owned, nondeleted outside entries are mutable.
- DELETE /api/v1/customer/expenses/:id: version in JSON body; soft delete and clear
  note. Automatic purchase rows are read-only; sending an order ID returns 404.

All mutations require Idempotency-Key and return minimal {id,version,deleted}.
Reuse the actor-scoped permanent request mechanism: same key/body replays; changed
body/path conflicts with 422, stale version 409, foreign/deleted record 404, role
denial 403. No input may override user, source, order or payment ownership.

Delivered purchases are a read-only union of owned order snapshots. Subscription
classification uses subscription_id or legacy SUBSCRIPTION source; each order ID
occurs once. No subscription plan estimate, claim, payment, Khata adjustment or
POS sale is independently added. Calendar month uses recorded delivery_date;
queries bind explicit SQL DATE values to avoid timestamp/timezone boundary drift.
Upcoming includes existing NEW/ACCEPTED/PREPARING/OUT_FOR_DELIVERY orders within the
month from the server business date onward, without forecasts of ungenerated dates.


### Dashboard read metadata (T-198 / ADR-045)

GET /customer/expenses additionally returns optional summary.allTimeTotalPaise
(all owned DELIVERED order snapshots plus nondeleted outside expenses, all dates)
and summary.allUpcomingCount (owned generated NEW/ACCEPTED/PREPARING/OUT_FOR_DELIVERY
orders from database IST today, all months). These do not change the existing monthly
fields or list filters and are computed in the same RepeatableRead transaction.
GET /customer/home delivery items additionally expose optional unitValue/unitType
from immutable unit_snapshot and current product imageMediaId. Existing authenticated
media access remains authoritative; no public media URL or private vendor fields.


### Combined earnings and expenses (T-199 / ADR-046)

GET /customer/expenses accepts kind=ALL|EXPENSE|EARNING, default EXPENSE for legacy
clients. New combined-screen reads explicitly request ALL. The existing source,
month, view and pagination filters remain. Each item includes optional kind; the
server emits EXPENSE or EARNING and app purchase rows always emit EXPENSE. Existing
view=EXPENSES means non-upcoming entries; with kind=ALL it includes both directions.
Monthly summaries additionally expose earningPaise and signed balancePaise. Existing
totalPaise/manualPaise/allTimeTotalPaise remain expense-only. Balance is earningPaise
minus totalPaise; upcoming excluded. All summary fields remain independent of kind,
source, view and list pagination. These are recorded amounts, not payment balances.
POST/PATCH accept optional kind=EXPENSE|EARNING: create omission defaults EXPENSE;
PATCH omission preserves existing kind. Type changes require current version and
use existing durable idempotency. Null/unknown kinds fail validation. Ownership,
positive amount bounds, read-only automatic rows, audit and deletion rules remain.

### T-203 additive discovery city filter

Discovery list/search/favourites accept optional city (0-100 characters, trimmed).
Match exact vendor city case-insensitively, and include vendor city in q free-text
matching. Combine city/category/q with existing radius-or-pincode, active plan,
verified vendor and active-user eligibility. Bind pagination context to normalized
city so a cursor from a different city is rejected. ID-based about/product/image
reads and favourite eligibility ignore search filters while retaining the original
access/delivery rules. No schema migration. DTO-generated OpenAPI and regenerated
Dart/TypeScript clients remain the contract source of truth.


### Registration and discovery update (2026-12-22)

T-211 / ADR-052: discovery badges include one canonical VERIFIED/UNVERIFIED token. Optional serviceable defaults true for backward compatibility and is always emitted by the current server. Same-city queries include outside-coverage vendors. Explicit vendor detail/media reads retain role, account, suspension, category and audited active-plan checks and expose the coverage result independently of the listing city filter. Assignment history grantedByAdmin is nullable for SYSTEM registration grants.

### Vendor order reference-card projection (T-215, 2026-12-24)

The existing authenticated Vendor order list emits optional `customerDisplayName`
and `customerDisplayMobile` on `OrderResult`, selected from the customer relation
inside the existing owned-order transaction. Customer list responses omit them.
No endpoint, query parameter, ownership rule, filtering, sorting, paging, count,
pricing or transition changes. Existing required `OrderDetail.customerName` and
`customerMobile` remain required; optional display fields do not replace them.
Older clients/cache rows remain compatible. OpenAPI and clients are generated
from source; no database migration. Profile presentation reuses existing owned
Vendor/Profile/Dashboard/Plan/Media APIs and their existing authorization.

### Customer combined Khata history (T-219, 2026-12-25)

User-approved `GET /api/v1/customer/khata/history` accepts existing KhataPage
limit (1–50, default 20) and offset (>=0). Authenticated active Customer only.
Returns CustomerKhataHistory { items, total }; each CustomerKhataTransaction has
id, accountId (existing Vendor/Personal Details ID), kind (VENDOR/PERSONAL),
accountName, persisted direction (DEBIT/CREDIT/GAVE/GOT), positive string
amountPaise, date-only entryDate, note and isReversal. No floating-point money.
Only ledger entries linked through vendor_customers.user_id to the actor and
non-deleted personal entries/contacts owned by that actor are included. Existing
historical vendor links retain the same visibility as the per-vendor reader.
Pending claims are excluded until confirmed into the immutable ledger. All dates
are included, newest entry date / creation time / kind / ID first; page and count
share a repeatable-read transaction. Header Cache-Control: no-store. No mutation,
balance, role, route, schema or settlement-rule changes. Generated OpenAPI/clients.

### T-222 / ADR-053 registration and optional profile
Add authenticated owner-only idempotent registration and optional profile save
operations under vendor onboarding. Registration grants Basic exactly once for
30 days by database time. Profile reads expose masked bank status only; private
bank values are encrypted, never returned or audited in plaintext. Existing
legacy endpoints and KYC/manual review remain; contracts/openapi.yaml is canonical.

### T-227 / ADR-054 category dashboard banners
Admin categories.manage endpoints read/update two banner slots and upload validated
PNG/JPEG files; writes require CSRF and idempotency keys with atomic audits. Vendor
metadata/content reads resolve only the authenticated vendor's category. Content
is private, revision-checked and no-store. See CATEGORY_DASHBOARD_BANNERS.md and the
generated contracts/openapi.yaml for endpoint and payload details.
