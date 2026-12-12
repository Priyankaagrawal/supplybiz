# Supply Biz — complete Vendor workflow

Analysis date: 9 December 2026. This maps existing behavior, not proposed code changes. Read [audit findings](SOFTWARE_AUDIT_REPORT.md) for defects and [requirement checklist](REQUIREMENT_CHECKLIST.md) for OG coverage. "Implemented" below means a source path exists across relevant layers; it does not claim a fresh handset acceptance pass.

## 1. End-to-end journey

```mermaid
flowchart TD
    A[Open same Supply Biz app] --> B[Config and session checks]
    B --> C[Mobile number and consent]
    C --> D[Request and verify OTP]
    D --> E[Choose or switch to Vendor]
    E --> F[Choose enabled supply category]
    F --> G[Business details, location and optional photo]
    G --> H[Masked Aadhaar, PAN and bank details]
    H --> I[Submit for manual verification]
    I --> J[Dashboard with review status]
    I --> K[Authorized Admin review]
    K -->|Reject with reason| H
    K -->|Approve| L[KYC VERIFIED]
    L --> M[Admin assigns an active plan]
    M --> N[Configure service area, slots and products]
    N --> O[Customers and subscriptions]
    N --> P[Orders, delivery and POS]
    O --> Q[Worker generates dated orders]
    Q --> P
    P --> R[Stock, Khata, external payment records and reports]
```

Submission, manual KYC approval, Vendor SaaS plan assignment and a household's recurring subscription activation are **four separate events**. One must not be used as evidence of the others.

## 2. Startup, registration, OTP and role

| Step | Screen/action | Frontend → backend → database | Validation / outcome |
|---|---|---|---|
| Startup | Splash/config/session restore | `bootstrap.dart`, `_SessionBridge`, `ConfigGate` → public app config + auth refresh/me → app_config, sessions, users | Persistent local storage required; minimum-version gate can block entry; retry only for actual failure |
| Number/consent | +91 number, SMS/WhatsApp, legal consent | `auth_pages.dart`, `SessionController.send`, `AuthRepository` → OTP controller/service → auth_abuse_state | Indian mobile format, consent available/accepted, installation ID; shared cooldown/limits |
| Verify | Six-digit OTP, resend, change number | `SessionController.verify` → SessionsService.login → users/consents/devices/sessions | Hashed expiring single-use challenge; blocked/deleted accounts denied; new identity created only after verification |
| Role | Select Vendor or add/switch from Customer | `selectRole` → add-role and active-role endpoints → user_roles and users.active_role | Same account/session; backend services recheck role; held Customer data is not automatically Vendor data |

There is no separate mobile password registration or password-change workflow. Development OTP is available only under explicit dev mode; WhatsApp provider currently fails unavailable (AUD-07). Existing-user consent-version freshness is a separate audit concern (AUD-12), not proof supplied by a login checkbox.

## 3. Category and business form

`OnboardingController.load` requests enabled SUPPLY categories and current vendor profile. No profile means category first. Category selection creates/upserts `vendors` and default `vendor_settings`; Milk is prioritized in the returned category order. Only categories actually enabled by Admin are selectable, so all OG category names are not guaranteed operational.

Business information saves through `VendorsService.business`: business name, optional GSTIN, address, city/state/pincode, latitude/longitude and optional shop photo ID. DTOs trim text, bound lengths, validate GSTIN, six-digit pincode and coordinates. Media must be READY, of the right purpose and owned by the same user. UI drafts live in encrypted local storage; mutation retries retain the request key.

Current step values are category UI 1, business 2, KYC 3 and status 4. Business submission advances to KYC. Coordinates are real user-entered or optional GPS values, not an invented postcode centroid. Service area can subsequently use radius OR explicit pincodes; radius requires the shop location.

## 4. KYC and bank verification

| Stage | Implementation | State/data and important restriction |
|---|---|---|
| Document preparation/upload | `mask_document.dart`, onboarding pages → MediaService | Three distinct owned KYC files: Aadhaar front, Aadhaar back, PAN. Uploader must supply masked Aadhaar; images/PDF limits/type checks apply. |
| Bank form | KYC input DTO and UI | PAN, holder/bank, account and account-confirmation, IFSC, optional verification UPI; account confirmation must match. |
| Submit | `OnboardingController` → `KycService.submit` | Encrypt PAN/account; append vendor_kyc revision, audit; set vendor MANUAL_REVIEW and onboarding step 4. |
| Await decision | Verification status/dashboard | "Awaiting manual verification" is expected pending state, not an automatic document-service progress indicator. |
| Review | Admin `/kyc` → private file viewer → `KycService.decide` | Authorized reviewer, CSRF/idempotency, latest revision, reason; decision + vendor state + notice/audit commit together. |
| Approved | VERIFIED | Means authorized **manual** approval with `verificationMethod=MANUAL_REVIEW`, `providerChecks=NOT_RUN`. |
| Rejected | REJECTED + reason | Correct/re-upload and resubmit. Historical revisions remain; no fake provider success. |
| Edit verified details | Settings → KYC/business revision | Relevant business-name or KYC changes create PENDING re-review; discovery pauses until approved (ADR-034). |

Onboarding is considered complete once submission reaches step 4, so the Vendor can reach its dashboard while review is pending. This does not make the Vendor discoverable or grant paid features. Customer discovery requires verified KYC plus active audited plan eligibility and service coverage.

**Blocker AUD-01:** the current KYC encryption key method permits only development/test. In isolated checks, staging and production both return HTTP 503 `KYC_ENCRYPTION_UNAVAILABLE` even with a valid 32-byte key. Because the mutation digest also uses this method, manual decisions are affected too. This is not the approved deferral of automated providers.

## 5. Vendor SaaS plan, payment and activation

The Vendor plans page displays catalog prices, caps/features, current assignment and validity. There is **no active in-app plan checkout, payment receipt verification, automatic billing or invoice flow**. Admin assignment/extension with actor, dates and reason is the approved activation mechanism. Seeing a plan card or selecting a display duration does not constitute purchasing/activating a plan.

| Tier | Monthly / six-month / yearly OG prices | Active customer cap | Active policy features |
|---|---|---|---|
| Before assignment | No assigned tier/trial | 50 | Customer setup allowance only; no paid entitlements or discovery |
| BASIC | ₹99 / ₹499 / ₹999 | 100 | Basic orders, Quick Sale, Khata/payment records, basic reports |
| STANDARD | ₹199 / ₹999 / ₹1,499 | 250 | BASIC + subscriptions and delivery management |
| BUSINESS | ₹299 / ₹1,499 / ₹1,999 | 500 | STANDARD + auto-accept, stock management/alerts, advanced reports |
| PREMIUM | ₹499 / ₹1,999 / ₹3,499 | 1,000 | Same active feature family as BUSINESS; no platform wallet/settlement |

Prices are catalog data and can be edited by authorized Admin; the entitlement policy fixes caps/features in `plan-policy.ts`. No automatic trial/grace is granted. Expiry blocks new business/customer growth/generation but preserves permitted history/payment/claim and existing-order completion/cancellation operations. Downgrade retains all customer records and blocks additions while over the new cap.

**AUD-05:** lower-tier vendors encounter a stock setup dead end: orders/POS require stock, but nonzero initial stock and stock increases require BUSINESS/PREMIUM stock management. A new BASIC/STANDARD vendor can therefore have an active plan and usable screens without a usable product-to-delivery workflow. This needs policy-consistent correction before claiming lower-tier usability.

## 6. Dashboard and operational setup

`VendorDashboardPage` → `VendorDashboardController` → `VendorDashboardService.get` → vendor identity, orders, sales, products and vendor_customers. The selected IST date affects daily activity; stock and active-customer counts are current values. Lifetime "earnings" transport is actually recorded sales value and the UI labels it accordingly; it is not money held by the platform.

Set service radius/pincodes, delivery slots, delivery fee/minimum and same-day enable/cutoff. Empty slots prevent checkout. Current schema defaults are not a promise that default morning slots have been configured. Publish a separate optional payment VPA for customer UPI settlement; verification-only KYC UPI is not published automatically.

## 7. Product management and inventory

Products list/add/edit → CatalogService → products/media_files/stock_movements. Product type comes from the category's allowlist; Milk requires milk type. Unit, selling price, optional subscription price, MOQ, description/active flag and image are persisted. Subscription price cannot exceed selling price. Stock adjustments require nonzero delta/reason, prevent negative/overflow stock and create movements.

Deletion soft-deletes/deactivates the product; active/paused subscription references can prevent deletion. Historical order snapshots remain usable. Stock is deducted on **delivery completion or POS completion**, not reservation at ordinary order placement. Multiple accepted orders can therefore compete for remaining stock; the final delivery check can reject insufficient stock rather than make stock negative.

Stock crossing the fixed ten-pack threshold emits STOCK_LOW, but no registered consumer creates the expected notification (AUD-04).

## 8. Customer creation, consent and customer detail

Vendor → Customers → Add Customer → CustomerEditor → CustomersController → `POST /vendor/customers` → vendor_customers. Name/mobile/address/payment preference and optional email are vendor-owned data. Creating a customer does **not** create/login the person's mobile account. Capacity checks are atomic; reactivation also consumes cap; inactive records do not count.

If a registered Customer has the same mobile, the Customer must explicitly accept the vendor-link request before offline order/Khata/subscription history becomes visible. Decline does not grant access. Linked mobile is immutable in the vendor editor. A Customer's discovery/checkout can create a linked record for a new relationship, but cannot silently take over an existing unlinked record with the same number.

**Incomplete:** customer detail provides contact/edit/status, but total-order/purchase/due/subscription summaries and Order History / Current Subscription / Payments tabs are not integrated. **Add Order is disabled**. There is no corresponding vendor order-placement endpoint; customer checkout uses a CUSTOMER-role identity and owned address. Linked Quick Sale and vendor-created subscriptions are available alternative flows, but neither is an implementation of the missing standard "place order on customer's behalf" requirement (AUD-03).

## 9. Subscription creation and activation

Vendor → More/Subscriptions → Create → select existing customer or inline New Customer → product, integer packs, weekdays, start/end, slot and external payment preference → VendorSubscriptionsController → SubscriptionsService.create → subscriptions + initial revision + customer/product reference tables.

Vendor-created subscriptions become ACTIVE. Customer-created requests are PENDING_APPROVAL unless the Vendor has effective auto-accept and eligible plan features. Vendor approves/rejects the owned versioned request; notices go to the linked customer. STANDARD or above is required for recurring supply; auto-accept requires BUSINESS/PREMIUM.

Pause, resume, edit, cancel and skip append effective-dated revisions/exceptions with optimistic version checks. Before 21:00 IST D-1, changes can affect D; afterward they move to D+1. Vendor can skip an already-generated NEW/ACCEPTED order after cutoff under the special rule. Customer cannot use the subscription skip endpoint that way. The generic customer order cancellation path needs separate cutoff review (AUD-09).

Monthly display is an estimate from rate × packs × scheduled weekdays, not a prepaid payment, invoice or guarantee of delivered amount. Postpaid Khata records only completed deliveries. The subscription MOQ check is missing, despite SRS FR-036; the detailed one-time-stock rule has a narrower wording, so the requirement inconsistency is explicitly noted in AUD-10 rather than inventing a fix.

## 10. Daily order generation

Separate worker → SubscriptionGenerationService scheduling/scan/batches → effective subscription calendar + vendor/plan/customer/product/holiday/capacity checks → one order for each subscription/delivery date + item/address/price snapshots + timeline/notices.

Generation runs at 22:00 IST for tomorrow, with durable catch-up, bounded batches and duplicate protection. It can generate despite low current stock; delivery still enforces stock. Generated orders use source SUBSCRIPTION and payment mode KHATA. Initial status is NEW or ACCEPTED under actual auto-accept eligibility. No delivery ledger debit exists merely because the subscription or order exists. The API alone does not start this scheduler.

## 11. Orders and delivery

Order list → detail → versioned transition endpoint → orders, timeline and notifications. Customer can call Vendor and Vendor can call Customer. Valid primary state graph:

```mermaid
stateDiagram-v2
    NEW --> ACCEPTED
    NEW --> REJECTED
    NEW --> CANCELLED: customer cancellation
    ACCEPTED --> PREPARING
    ACCEPTED --> OUT_FOR_DELIVERY
    PREPARING --> OUT_FOR_DELIVERY
    OUT_FOR_DELIVERY --> DELIVERED
    OUT_FOR_DELIVERY --> FAILED
```

Rejection requires an allowed reason; OTHER requires explanatory text. Failed delivery requires a reason. DELIVERED requires explicit collection true/false; collection needs method/amount. Status/version rules and ownership reject stale or foreign actions. Holidays/pauses add separate cancellation rules for eligible pre-delivery orders.

Delivery date/status view maps pending to ACCEPTED and offers start/deliver/failure/contact actions. There are no driver accounts/live GPS routes. Offline actions preserve exact keys/payload and conflict state; reconnect/background WorkManager submits them to the same authoritative API.

**Financial precondition AUD-02:** the configured local database credentials currently fail ledger grant safety checks. Migration completeness does not make the delivery transaction usable under that connection.

## 12. Quick Sale / POS

Vendor → Quick Sale → walk-in or customer → select products/packs/rate → enter paid amount/method → Complete. SalesService verifies active plan, customer scope, valid amounts and current stock, then atomically creates sale/items and stock movements. Linked-customer sales post full debit and paid credit; walk-in sales must be paid in full. Partial/unpaid linked sale leaves Khata due. Vendor-owned rate editing is intentional; customer checkout prices remain server-controlled. POS is not a standard order or recurring subscription.

## 13. Khata, receipts and collection claims

Vendor Khata lists each owned relationship's balance and collections. Opening balance and correction require explicit reasons; corrections append reversals. Record Payment → PaymentsService → payments + ledger CREDIT. Customer claim → PENDING → Vendor confirm/reject; only confirmation appends a credit, subject to due/ownership/version checks. Pending claims never reduce the balance.

Customers pay the Vendor directly by the allowed external method. UPI QR/intents use a separately published VPA. No platform wallet, payment gateway fund handling, payout or "settle to bank" transfer exists in active delivery. Recent collection lists and report receipts derive from persisted financial sources. Dues and receipts are not equivalent to GMV or plan revenue.

## 14. Reports, notification, settings and support

- Reports: backend SQL range summaries (all assigned tiers), daily/product tables and CSV (advanced feature gates), expiring export snapshots and native share. Chart/PDF polish is deferred; tables are functional reports.
- Notifications: role inbox/read/clear/preferences, operational order/subscription/KYC/claim/plan events and optional FCM. A running worker and actual Firebase config/credentials are required for push. Not every OG notification type has a producer.
- Availability/holidays: impact preview and confirmation, cancel eligible pre-delivery orders and suppress generation; resume does not resurrect cancelled orders. Out-for-delivery/completed financial history is preserved.
- Settings: business/KYC re-review, service area, delivery and subscription controls, notification preferences, published payment UPI, profile/security sessions, legal/help/logout. OTP-only identity has no Change Password; English-only has no language selector.
- Help: published FAQ topics/legal content; phone/email remain disabled pending verified support contact details. Ticketing, in-app support chat and staff/driver management were deselected, not half-created role systems.
- Account deletion: fresh OTP, warning for receivables, whole-account deactivation/session revoke, scheduled personal erasure/retention; not a Vendor-only logout.

## 15. Acceptance sequence to verify after analysis

On an isolated synthetic environment: verify real OTP channel → complete/resume forms → submit and inspect admin decision → assign correct plan → configure location/slots → create product and stock → add customer and accept linkage → create/approve recurring supply → run generation → accept/start/deliver → compare stock and both ledgers → record/confirm direct payment → compare report/CSV → test role switch, denial, offline recovery, holiday and expiry. Correct the audit blockers before treating this as a release checklist pass. No such mutation journey was run during this analysis phase.



<!-- PHASE3-EXECUTION-RECORD -->

## Phase 3 — current implementation and verification record (T-187/T-188)

9 December 2026. **Phase 3 is IN_PROGRESS, not complete.** Phases 1/2 remain historical evidence; their source-only classifications and no-code-change statements apply to those phases. The latest state is this section. User authorized targeted fixes, restored manual-plus-automatic KYC/paid plans (ADR-038), delegated recurring cutoff/MOQ recommendations (ADR-037), and confirmed untracked BASIC/STANDARD stock with BUSINESS+ inventory management (ADR-039). Existing designs/routes/manual flows remain; no existing data was deleted or migrated.

### Finding-by-finding disposition

| Finding | Current classification | Implementation / remaining work |
|---|---|---|
| AUD-01 | Blocked / Requires Clarification | Production KYC intentionally requires KMS envelope encryption; user does not yet know provider/key. Guard retained. No production-key shortcut applied. |
| AUD-02 | Implemented and Verified | Actual local runtime repaired after protected .env/database backup and pg_restore manifest validation: dedicated restricted login, ledger ownership/grants and DATABASE_URL update. Immutable-ledger guard now passes and local readiness returns 200. Existing business rows unchanged. Separate isolated financial tests pass; production provisioning/restore exercise remains pending. |
| AUD-03 | Implemented / device acceptance pending | Owned activity endpoint/UI and normal Vendor order-on-behalf implemented across generated clients, API, database and mobile. Native checks cover four tiers, direct/offline associations, consent linking, role/tenant denial, audited atomic replay and immutable financial effects. Mobile checks cover reviewed submission and encrypted loss/restart recovery; full physical-device acceptance pending. |
| AUD-04 | Implemented and Verified | Real STOCK_LOW consumer registered; current BUSINESS/PREMIUM entitlement, suspended/deleted/restocked suppression, role inbox and source dedup tested. Live FCM delivery remains Pending Verification. |
| AUD-05 | Implemented and Verified | ADR-039 approved untracked BASIC/STANDARD and tracked BUSINESS/PREMIUM. Backend + regenerated optional stockTracked model + cart/POS/UI changes implemented; four-tier real HTTP/DB regression passes; physical-device acceptance pending. |
| AUD-06 | Implemented and Verified | Dashboard includes MANUAL_REVIEW and PENDING; native transitions MANUAL_REVIEW→PENDING→REJECTED verify count parity. |
| AUD-07 | Blocked / Requires Clarification | WhatsApp provider/template not configured; no fabricated delivery or removal of the retained action. SMS production adapter unchanged. |
| AUD-08 | Blocked / Requires Clarification | User does not yet know support contacts; Q-30 retained, no invented phone/email. FAQ/legal unchanged except current consent consumption. |
| AUD-09 | Implemented and Verified | ADR-037: owned NEW recurring cancellation after cutoff returns PAST_CUTOFF; before-cutoff cancellation and Vendor NEW/ACCEPTED exceptions retained; APP cancellation regression covered. |
| AUD-10 | Implemented and Verified | ADR-040 clarifies MOQ on creation and explicit quantity changes. Plan choices respect MOQ. Existing approval/resume and non-quantity edits preserve agreed quantity if MOQ increases; historical revisions/generation unchanged. Native regression covers both rejection and compatible resume. |
| AUD-11 | Partially Implemented | Optional POS and delivered-order-plus-POS value metrics added; legacy delivered-order metric retained. Actual POS delta/native BFF checks recorded below. Full advanced analytics remain approved deferred scope; plan revenue remains honestly unavailable until billing exists. |
| AUD-12 | Implemented and Verified | Published TERMS/PRIVACY pointers/documents validated on OTP login; unpublished/stale consent rejected; existing users explicitly accept missing current versions, earlier rows preserved. Mobile reads published versions, links public legal screens and fails closed/retries on unavailable content; startup race fixed. Actual local Terms/Privacy return 404. User will supply content later: T-189 TODO. Live signup/renewal requiring unpublished consent remains blocked, not verified. |
| AUD-13 | Implemented and Verified | Existing flags.maintenance now gates mobile routes with localized message/retry; offline cached maintenance and force-update precedence tested. Arbitrary unspecified flags do not acquire invented behavior. |
| Automatic KYC / paid plan activation | Blocked / Requires Clarification | Scope restored alongside manual paths. Cashfree payment reference selected; required automatic checks PAN/Aadhaar. Cashfree-hosted DigiLocker selected. Billing channel, KMS/config/account access and real provider verification still pending. No fake paid activation or automatic VERIFIED status. |

### Root causes, changed files and regression scope

| Change | Root cause / concrete implementation | Files (relative to root) | Affected journeys |
|---|---|---|---|
| Stock alerts | Producer had no handler/template. Added transactional consumer with real plan resolution, current product/owner checks, stable source key and existing generic push pipeline; allowlisted existing product-list navigation only. | apps/api/src/modules/notifications/stock-alerts.service.ts, notification-events.ts; apps/api/src/app.module.ts; apps/api/src/modules/catalog/catalog.postgres.spec.ts; mobile notifications controller/test | Vendor inventory/inbox; protects other Vendor/Customer accounts; live push NOT_RUN |
| Pending-KYC metric | Dashboard omitted PENDING re-review state. Count both actual queue states without changing review decisions. | apps/api/src/modules/dashboard/dashboard.service.ts, dashboard.postgres.spec.ts | Admin workload; Vendor review status |
| Recurring cancel / MOQ | Generic order cancellation bypassed recurring cutoff; setup/change never compared MOQ; suggested plans included qty 1. Enforce server clock for recurring cancellation and product MOQ on eligible subscription writes/choices; localized both-role error. | API orders.service.ts; subscriptions.service.ts/subscriptions.postgres.spec.ts; mobile customer/vendor subscription pages and English ARB | Both-role recurring operations, ordinary orders retained, historical generation retained |
| Current consent | Client versions not checked against published CMS; existing login ignored renewed versions. Transactionally validate pointers/documents, append only explicitly accepted current versions; mobile fetches current text/versions, blocks unavailable consent and retries. Startup state is not occupied by a premature legal fetch. | API auth/sessions.service.ts, sessions.service.spec.ts, sessions.postgres.spec.ts; mobile auth repository/session controller/pages and auth tests/fixtures | Shared Vendor/Customer OTP, single-use/expiry, refresh/logout/role regression; actual SMS delivery unchanged |
| Maintenance consumer | Stored boolean flags lacked concrete consumer. Define flags.maintenance presentation behavior in existing ConfigGate; preserve force-update priority, retry, cached-offline behavior and session state. | mobile core/config/app_config.dart, config_pages.dart, config test; English ARB/generated localization | Global mobile route gate, both roles; does not grant permissions or fabricate an API outage |
| Inventory tiers | BASIC/STANDARD could not seed stock but all commerce required stock. Explicit ADR-039 separates tracked/untracked fulfilment. Keep immutable history; no stock mutation for untracked transactions; all remaining validation/ledger effects remain. | API plan-policy, catalog DTO/service, discovery service, order/reorder/delivery effects and sales service; stock-policy.postgres.spec.ts and affected tracked fixtures; contracts/openapi.yaml; regenerated TS/Dart ProductResponse/docs/serializer; mobile product_inventory helper, discovery/cart, checkout, sales, products and focused tests | Four-tier discovery→cart→checkout→delivery, POS, replay, downgrade/upgrade presentation and privacy; final acceptance remains bounded by executed tests below |

No DB schema migration, table/column deletion or business-data backfill. Actual local operational repair changed ownership/grants and the ignored environment DATABASE_URL only after a protected backup; no credentials are published in these docs. Safe metadata: build/software-audit/phase3/runtime-repair-result.json, local-api-restart.json and local-api-health.json. API compatibility: existing methods/routes/fields retained; ProductResponse adds optional stockTracked (older server/cache omission means tracked). Error codes CONSENT_OUTDATED/CONSENT_REQUIRED/CONSENT_UNAVAILABLE and existing BELOW_MOQ/PAST_CUTOFF express the actual validation. Updated APKs are needed to consume the untracked-stock hint; older APKs retain conservative local stock checks. Existing manual KYC/plan allotment and direct Customer→Vendor payment recording remain unchanged.

### Executed evidence (local ignored build/software-audit/phase3)

| Run | Latest completed result | Boundary |
|---|---|---|
| API unit | 107 passed / 0 failed / 0 pending (19 suites) | Actual selected assertions; overlapping reruns are not unique requirement totals. |
| API auth | 27 passed / 0 failed / 0 pending (3 suites) | Actual selected assertions; overlapping reruns are not unique requirement totals. |
| API focused | 64 passed / 0 failed / 0 pending (5 suites) | Actual selected assertions; overlapping reruns are not unique requirement totals. |
| API stock | 40 passed / 0 failed / 0 pending (5 suites) | Actual selected assertions; overlapping reruns are not unique requirement totals. |
| API uat | 1 passed / 0 failed / 0 pending (1 suites) | Actual selected assertions; overlapping reruns are not unique requirement totals. |
| Full Flutter pre-inventory run | {'success': 382}; completed=True | Widget/controller/router/accessibility and native-storage abstractions, simulated HTTP; Android device/provider not claimed. |
| Affected stock Flutter run | {'success': 44}; completed=True | Updated cart/cache/quantity/POS and product paths; final full regression remains separate. |
| Full Flutter final run | {'success': 389}; completed=True | Includes the newly implemented order/activity/legal flows; fake HTTP tests are not live provider/device evidence. |

Earlier run evidence is preserved. API unit initial 96/103 had runner OTP-mode/config-variable setup failures; configured rerun passed 107/107 including actual config smoke. Native consent initial fixture failures (missing devices.updateMany mock and overlapping Supertest server setup) were corrected without weakening production behavior; 27/27 rerun passed. Initial stock run failures were invalid synthetic empty address street plus a STANDARD stock expectation superseded by ADR-039; correction and rerun are recorded. Initial pnpm launcher failed fetching pinned tooling; installed compiler/linter/generator/SDK binaries were used without disabling package integrity or changing dependencies. No fake provider adapter was promoted to production.

Pre-inventory API typecheck/lint/build, full Flutter 382 assertions, clean mobile analysis and Android dev debug APK passed. Final exit/log artifacts below supersede earlier builds; failures or pending checks are not counted as passes. Generated clients/localizations were produced by existing generators, not hand edited. See log files and final execution addendum for actual current exits. Real Cashfree sandbox payment/KYC, WhatsApp/SMS/FCM delivery, deployed KMS, full Android manual/TalkBack/offline background walkthrough and production mutation remain NOT_RUN. Manual acceptance is still required; no task is DONE.

### Remaining work, not skipped

1. Secure production KYC with real KMS configuration; repeat validated local runtime provisioning and restore evidence on the actual production deployment before release.
2. Obtain physical Android/manual acceptance for the implemented customer activity and normal order-on-behalf paths, including durable storage/background behavior; no blanket acceptance of all screens.
3. Complete actual Cashfree PAN + hosted DigiLocker KYC/paid activation after channel/configuration choices; preserve manual decisions and allotment. PAN/Aadhaar are required checks, not permission to infer a verified identity from uploaded images.
4. Configure actual WhatsApp template/provider and support contacts; publish approved Terms/Privacy when supplied (T-189 TODO); complete other active incomplete requirements retained in the checklist.
5. Finish remaining screen/native/provider/release acceptance, including actual offline/background behavior. Other approved SR deferrals/removals remain recorded; only the two requested automation areas were restored.

Provider references: [Cashfree payment documentation supplied by the user](https://www.cashfree.com/docs/api-reference/payments/previous/v2023-08-01/overview), [Cashfree PAN verification](https://www.cashfree.com/docs/api-reference/vrs/v2/pan/verify-pan-sync), [Cashfree DigiLocker product reference](https://www.cashfree.com/digilocker-api/). Reviewed as integration references, not evidence of a configured account, successful transaction or compliance certification.

### Implemented Vendor and Customer transitions

Vendor customer detail now loads server-owned order/subscription/payment history independently of contact editing. Add order opens a multi-product form with explicit delivery address/coordinates, server checkout options, current quotation and reviewed confirmation. Placement uses the real authenticated Vendor and stable encrypted request/key; response loss restores exactly the same request. Receipt opens the existing order detail, then normal acceptance/out-for-delivery/delivery applies. BASIC/STANDARD do not touch stock; BUSINESS/PREMIUM enforce it. Customer visibility requires an existing explicit association or later accepted linking; matching phone alone does not disclose orders. Paid linked POS receipts and real confirmed payments contribute to history; immutable ledger computes signed due.

Both roles open Terms/Privacy from sign-in; absent documents show the pending-content screen. No legal version or acceptance is invented. T-189 tracks approved text/publication. Manual KYC/rejection/resubmission and Admin plan allotment remain; PAN + Cashfree-hosted DigiLocker and automatic paid plans are selected scope, not implemented/provider-verified paths.

### Final execution artifacts

The ignored phase3 directory contains API/admin/mobile final-exits JSON, final analysis/build/test logs, per-native-run Jest JSON and mobile-final-tests.jsonl. Private .env/database backups and local server logs must not be attached or committed. Exact final results and limitations are recorded in the final validation addendum.

### Final validation addendum - 9 December 2026

- API: typecheck, lint and build pass. Isolated actual HTTP/PostgreSQL runs: 107 unit assertions, 27 auth, 64 focused catalog/dashboard/notification/order/subscription, 40 stock/delivery/POS/discovery/generation, and 1 complete order-to-settlement rehearsal passed. These overlap and are not unique feature counts. The last UAT checks pending claims excluded and confirmed claims included as CLAIM receipts with signed due zero. The focused set includes compatible legacy-MOQ resume and actual POS/Admin production BFF assertions.
- Mobile: full Flutter suite passed 389 visible, non-skipped assertions. Following the additive CLAIM source regeneration, 30 affected customer/auth/order checks passed; final analysis has no issues and Android dev debug APK builds. Tests use synthetic HTTP/storage; real Android manual/TalkBack/provider/background verification is NOT_RUN. Initial failed tests/style findings are preserved; final successful artifacts supersede them.
- Admin: 14 tests, typecheck, lint and production build passed; native focused tests also exercised the production dashboard BFF, authorization and outage recovery. Installed tooling was used because the pinned pnpm launcher could not fetch/verify its version; integrity checks were not disabled.
- Contract compatibility: no previous path/method/schema/property removed, no existing schema required-field sets changed. Three new paths and a new POST operation on existing /vendor/orders; eight new schemas; optional ProductResponse stockTracked and Admin metrics. TS/Dart clients/serializers and localization are generated.
- Local API refreshed with tested code and restricted runtime login; GET /api/v1/health/ready returns 200. Both public legal documents return 404, intentionally pending user-supplied approved content (T-189 TODO). No real signup requiring that consent is claimed to work yet. Existing business rows were not deleted; no schema migration/new dependency. Private backup and environment files remain ignored.
- APK: apps/mobile/build/app/outputs/flutter-apk/app-dev-debug.apk uses the development emulator API (10.0.2.2), not a new public tunnel or production distribution build.
- T-187 remains IN_PROGRESS and T-188 BLOCKED; no task marked DONE. Real Cashfree PAN/DigiLocker/payment implementation and provider acceptance still require account configuration, billing-channel resolution and production KMS/key. WhatsApp/support/legal publication and manual/device/release acceptance remain explicit blockers. Other approved deferred features stay deferred.

## Final regression follow-up - 10 December 2026

[FINAL_TESTING_REPORT.md](FINAL_TESTING_REPORT.md) is the latest test authority; earlier counts/classifications are historical. Latest completed per-suite API results: 467/467 assertions across 63 suites, plus 7/7 API end-to-end checks. Full host Flutter: 389 passed; Admin: 14 passed; shared UI-kit/client and standalone tool checks recorded separately. Fifteen connected Vendor/Customer/Admin journeys and 26 production Admin browser observations passed. These are bounded automated results, not blanket production/manual acceptance.

The combined journey exercises Vendor creation/contact update, explicit Customer association, permitted contact visibility, independent private Customer profile/address book, on-behalf placement, duplicate protection, inactive restrictions and DB ownership/status persistence. Manual KYC rejection/resubmission/approval and manual plan allotment/renewal work in the synthetic development/test environment without Cashfree keys. Production KMS and published legal documents remain prerequisites; automatic Cashfree verification/payment paths remain unimplemented.

Native Android aggregation was attempted on an isolated emulator: nine scenarios completed before the emulator disconnected; remaining scenarios did not complete. The lower-resource retry stalled in setUpAll for more than 180 seconds and was stopped; its cause remains unverified. The isolated emulator was stopped, SDK path restored and the normal app APK rebuilt. No physical-device/TalkBack/provider acceptance is inferred. Video remains HOLD pending critical blockers. All 203 original requirement clauses have an updated final overlay in REQUIREMENT_CHECKLIST.md; no task marked DONE.
