# Supply Biz — software audit report

Analysis date: 9 December 2026. Original requirement source: [October 2026 v1.0 Word document](SupplyBiz_Milk_Vendor_Customer_App_Project_Document.docx). Scope: Phase 1 requirements/source analysis, extended by Phase 2 screen and connected workflow verification below. **No application code or existing test/configuration/schema/task status was changed; connected tests used a separately created synthetic audit database and test-only grants.**

## 1. Executive assessment

This is a substantial implemented modular application, not merely a collection of UI screens. One Flutter app serves Vendor and Customer role shells; Next.js serves Admin; NestJS/Prisma/PostgreSQL/PostGIS implement real role-scoped business logic. Orders, subscription revisions/generation, POS, immutable Khata, external-payment claims, reports, manual KYC, manual plan administration and privacy queues have identifiable backend/data paths.

It is nevertheless **not justified to call all OG features implemented or all live workflows working**. Several original features were explicitly deselected/deferred, and active defects/gaps remain. The most consequential findings are production KYC rejection, locally unsafe ledger credentials, unwired customer-detail/order-on-behalf functionality, a missing stock-alert consumer and a lower-tier stock/ordering dead end. Manual/full connected acceptance and release readiness remain separate from source completeness.

The exhaustive OG inventory and classification counts are in [REQUIREMENT_CHECKLIST.md](REQUIREMENT_CHECKLIST.md). Its counts measure checklist clauses, not completed tasks, test cases, release progress or a percentage of production readiness.

## 2. Phase 1 method and evidence boundaries

1. Read the original DOCX by extracting every nonempty Word paragraph/table cell, 304 paragraphs. Reviewed its vendor/customer functional descriptions, four-tier price table, design/technology suggestions, flows and KPIs; inspected the twelve-screen `Wireframe.png`.
2. Compared later approved decisions, delivery reductions, business rules, screen inventory and task/evidence records. Distinguish OG absence from approved deferral/replacement.
3. Inspected actual Flutter routes/guards and feature controllers/pages, API controller/service/DTO implementations, schema/migration constraints, worker consumers, Admin pages/BFF/permissions and native/offline integration points. A menu item/template or fixture is not treated as business implementation.
4. Enumerated 26 mobile feature directories, 21 Admin page files, 35 API controller source files, 188 HTTP method decorators, 65 Prisma models and 49 migrations. The decorator count includes inherited/test-only declarations and is not a deployed endpoint or screen count.
5. Executed a **read-only** PostgreSQL transaction using the local API configuration, querying public table/column names, completed migration count, PostGIS presence, visible constraint count and ledger privilege booleans. No customer/business rows or secrets were printed. Result: 65/65 model tables, 572/572 mapped scalar columns, 49 applied migrations, PostGIS present; configured runtime ledger permissions unsafe.
6. Ran an isolated TypeScript source probe of KycService's key selection using fake configuration/database dependencies: development/test accepted a valid 32-byte key; staging/production threw 503 `KYC_ENCRYPTION_UNAVAILABLE`. No account/KYC mutation was attempted.
7. Reviewed historical tests/UAT/security evidence as historical, including `T178_INTERNAL_UAT.md` and `T173_SECURITY_REVIEW.md`. Their PASS/NOT_RUN/DEFERRED qualifications remain intact. At Phase 1, no full test suite, live OTP/FCM/payment provider, order placement, admin mutation or device journey was executed. Phase 2 executed the bounded synthetic tests listed below; actual external provider/device acceptance remains unclaimed.

Supporting extraction/inventory/probe files are in ignored `build/software-audit/`. Phase 1 produced five requested root Markdown deliverables; Phase 2 updates this report/checklist and adds the screen audit. Pre-existing documentation changes remain untouched.

### Status vocabulary

Implemented = a substantive relevant UI/API/data path exists in source, without a known direct defect in the specific clause; **not fresh runtime acceptance**. Partially Implemented = some required parts exist but others do not, or integration/provider acceptance is not established. Not Implemented = no active implementation found. Buggy = direct source/config evidence contradicts the clause. Not Applicable = explicitly removed, superseded or incompatible with the approved current model; the OG clause still appears in the checklist. Approved future features use Not Implemented + a separate Post-delivery label, so they are not confused with active missing requirements.

## 3. Findings register

P1 = blocks a core journey or required environment/capability. P2 = incomplete or misleading behavior requiring correction/validation. "Source-confirmed" means the cited code establishes the mechanism, not that a live customer was used to reproduce it. Suspected findings are explicitly separated.

| ID | Priority / type | Finding | Evidence strength |
|---|---|---|---|
| AUD-01 | P1 / defect | KYC writes and manual decisions reject staging/production unconditionally | Source + isolated source probe |
| AUD-02 | P1 / local operational blocker | API-configured DB credential fails the immutable-ledger privilege precondition | Read-only DB metadata + source enforcement |
| AUD-03 | P1 / active missing workflow | Vendor customer detail has disabled Add Order and nonfunctional activity tabs/statistics | Actual UI source and absent Vendor placement API |
| AUD-04 | P1 / integration defect | STOCK_LOW events have no registered consumer/inbox notification type | Source + J09 actual event/dispatcher missing-handler reproduction |
| AUD-05 | P1 / cross-feature dead end | New BASIC/STANDARD vendor cannot seed/increase stock needed for one-time orders/POS | Source + J05 actual BASIC stock-write rejection |
| AUD-06 | P2 / metric defect | Admin pending-KYC total excludes PENDING re-verification cases | Source + J10 actual revision/queue/dashboard comparison |
| AUD-07 | P1 / missing provider | Visible WhatsApp OTP action always reaches an unavailable provider | Mobile action + explicit provider implementation |
| AUD-08 | P2 / operational gap | Help call/email actions remain disabled; verified support contacts unpublished | Help UI TODO + existing Q-30 decision |
| AUD-09 | P1 / potential policy bypass | Generic NEW-order cancellation can bypass recurring-delivery cutoff | J08 actual alternate HTTP/DB outcomes; policy reconciliation required |
| AUD-10 | P2 / validation/specification gap | Subscription quantity is not checked against product MOQ | J08 qty 1 accepted for MOQ 5; FR-036 vs narrower RULE-06 wording |
| AUD-11 | P2 / incomplete analytics | Admin dashboard GMV remains delivered-orders-only after POS exists; full OG KPI suite absent | Dashboard SQL/DTO/UI contrasted with POS-aware export/report SQL |
| AUD-12 | P2 / consent integrity gap | Supplied consent versions are not checked against published legal versions; later login ignores new consent versions | Source + J01 unpublished version accepted; renewal gap source-traced |
| AUD-13 | P2 / config integration gap | Maintenance/feature flags persist without located mobile consumers; minimum-version gate remains implemented | Source consumer search + J11 flag round-trip, M-core gate coverage |

## 4. Detailed confirmed findings

### AUD-01 — production KYC cannot proceed

**Trigger:** submit/revise KYC or decide a manual case with NODE_ENV staging/production and an otherwise valid encryption key. `KycService.key()` requires NODE_ENV in development/test. It is called by submit and by the mutation HMAC, including admin decisions. Isolated probe observed the 503 in both nondevelopment environments.

**Evidence:** [kyc.service.ts:16](apps/api/src/modules/kyc/kyc.service.ts#L16), submission and `mutate`; config accepts staging/production and a key in [env.schema.ts](apps/api/src/config/env.schema.ts). Probe: ignored `build/software-audit/kyc-environment-probe.cjs`.

**Impact:** manual KYC cannot be completed in the intended hosted environments. Discovery requires VERIFIED KYC, so a working dev demo does not establish an onboarding-to-commerce production journey.

**Recommended follow-up:** provide an approved environment-independent encryption/key lifecycle, preserve AAD/versioning and data compatibility, and verify submit/revise/admin decision on staging with synthetic documents. Do not use development NODE_ENV in production as the workaround. No fix applied.

### AUD-02 — local financial workflow is blocked by configured DB privileges

**Observed:** read-only metadata using the DATABASE_URL in `apps/api/.env` returned `can_insert=true`, `unsafe=true` using the same privilege predicates as LedgerService. `assertPrivileges` rejects unsafe UPDATE/DELETE/TRUNCATE/TRIGGER or protected balance/reconciliation permissions with `LEDGER_GRANTS_NOT_APPLIED`.

**Evidence:** [ledger.service.ts:77](apps/api/src/modules/ledger/ledger.service.ts#L77), [delivery-effects.service.ts](apps/api/src/modules/orders/delivery-effects.service.ts), [sales.service.ts](apps/api/src/modules/sales/sales.service.ts), `tools/ledger-grants.sql`; ignored `build/software-audit/database-metadata.json`.

**Impact:** under that configured connection, delivery completion/POS/ledger-backed payment writes fail closed even though all migrations exist. This is an operational configuration problem plus a correctly enforced safeguard, not a reason to weaken the safeguard. The environment of an independently started existing API process was not inspected; this finding is explicitly tied to the file-configured credential.

**Recommended follow-up:** use the documented separate owner/restricted runtime grants on a backed-up isolated environment, then test all financial paths and restore. Do not grant ordinary application UPDATE/DELETE on the ledger. No grants or rows in the existing application database were changed. Phase 2 used separate test-only grants/fixtures and passed a restricted-role financial rehearsal; this does not repair the original connection.

### AUD-03 — customer detail and Vendor order-on-behalf are not integrated

**Evidence:** [customers_page.dart:307](apps/mobile/lib/features/customers/customers_page.dart#L307) explicitly leaves activity unavailable, disables Add Order with `onPressed:null`, and renders all three tabs as unavailability text. [customers.service.ts](apps/api/src/modules/customers/customers.service.ts) presents contact/link/status fields without the OG aggregate/detail data. [orders.controller.ts](apps/api/src/modules/orders/orders.controller.ts) has Customer placement and Vendor list/detail/transitions; it has no Vendor create-order action.

**Impact:** OG §3.6 / FR-062 requires totals, pending amount, subscription summary and functional history/payment/subscription tabs. An operator cannot use Add Order to place a normal order for a customer. Existing POS and Vendor subscription creation are different workflows.

**Recommended follow-up:** implement the retained customer-detail read model and authorize an explicit Vendor-on-behalf order flow, preserving address/price/stock/customer-cap/plan/idempotency rules. No UI-only enabling of the button or switching users behind the scenes. No implementation applied.

### AUD-04 — low-stock alerts never reach the Vendor

**Evidence:** [catalog.service.ts:98](apps/api/src/modules/catalog/catalog.service.ts#L98) emits STOCK_LOW when packs cross from above ten to at most ten. Source contains no `dispatcher.register('STOCK_LOW',...)` consumer and no corresponding notification event template. [outbox-dispatcher.service.ts:124](apps/api/src/outbox/outbox-dispatcher.service.ts#L124) retries unknown event types then marks failure after its bounded attempts.

**Impact:** inventory updates succeed and an event is recorded, but the advertised BUSINESS/PREMIUM stock alert is absent; events can end FAILED/WORKER_HANDLER_MISSING. An event row is not a notification implementation.

**Recommended follow-up:** add a real entitlement-aware deduplicated consumer and inbox/push event, respecting role/device preferences and current ownership; test crossing/replay/downgrade. No consumer added.

### AUD-05 — lower-tier plans and mandatory stock validation conflict

**Trigger:** a new Vendor assigned BASIC or STANDARD creates a product. With stock 0, creation succeeds; positive stock invokes STOCK_MANAGEMENT and is denied. Increasing stock later also requires this feature. The approved policy grants that feature only to BUSINESS/PREMIUM. Customer checkout rejects packs above stock, POS rejects insufficient stock, and subscription delivery decrements stock without going negative.

**Evidence:** [catalog.service.ts:38](apps/api/src/modules/catalog/catalog.service.ts#L38), `changeStock`; [plan-policy.ts](apps/api/src/modules/plans/plan-policy.ts); [orders.service.ts:116](apps/api/src/modules/orders/orders.service.ts#L116); SalesService/DeliveryEffectsService.

**Impact:** BASIC's basic-order/POS benefits and STANDARD's recurring-delivery benefit are unusable for a new empty catalog without a previous higher-tier stock balance or external inventory modification. This is not resolved by a successful plan assignment or visible product form.

**Recommended follow-up:** reconcile simple availability/stock entry needed for base commerce with advanced stock management, then test an entirely new Vendor on each tier. Product must still prevent overselling/negative inventory according to the final rule; do not guess a policy in this analysis.

### AUD-06 — pending KYC dashboard undercounts re-verification

**Evidence:** [dashboard.service.ts:13](apps/api/src/modules/dashboard/dashboard.service.ts#L13) counts only vendor `kyc_status='MANUAL_REVIEW'`. KycService's revise/businessRevision paths set PENDING, while its queue includes both MANUAL_REVIEW and PENDING.

**Impact:** a re-verification case can be in the work queue and absent from the pending metric. The dashboard and queue disagree about pending workload.

**Recommended follow-up:** agree a shared pending-state definition and verify original submissions plus re-submissions against it. No query changed.

### AUD-07 — WhatsApp OTP button has no delivery implementation

**Evidence:** [otp.providers.ts:72](apps/api/src/modules/auth/otp.providers.ts#L72) explicitly implements WhatsAppOtpProvider as unavailable; auth UI/repository exposes WHATSAPP. SMS is a different implemented adapter; neither fixtures nor a dev OTP proves provider delivery.

**Impact:** this OG §3.1 alternative login path cannot work as presented. No WhatsApp provider/template is configured by the source implementation.

**Recommended follow-up:** integrate an approved provider/template or make availability explicit through authorized configuration/UI behavior; verify handset receipt and provider error states. This analysis does not request or store provider secrets.

### AUD-08 — real support contact path is unavailable

**Evidence:** [help_page.dart:118](apps/mobile/lib/features/help/help_page.dart#L118) retains Q-30 TODO and disabled call/email buttons. Published FAQ/legal endpoints are functional sources; ticket/chat were explicitly deselected under PRD F-D2.

**Impact:** users can read help but cannot contact support through these actions. This is a known content/operational prerequisite, not an authorization to invent phone numbers or build a ticket service.

**Recommended follow-up:** supply/publish verified contact details/hours and connect the retained action, then test absence/offline/dialer fallback. No contact details changed.

### AUD-11 — complete original platform analytics are not delivered

Admin DashboardService sums delivered order totals and returns `gmvScope=DELIVERED_ORDERS_ONLY`; the UI honestly labels the limitation. It still describes POS as unavailable even though SalesService, vendor reports and the platform CSV export now include POS. `kycPending` has the separate defect above. OG conversion/retention/stock-out/upgrade/NPS/DAU/MAU metrics are not a complete implemented analytics system.

**Evidence:** [dashboard.service.ts](apps/api/src/modules/dashboard/dashboard.service.ts), [dashboard/page.tsx](apps/admin/src/app/dashboard/page.tsx), [reports.service.ts](apps/api/src/modules/reports/reports.service.ts), [management.service.ts](apps/api/src/modules/management/management.service.ts), OG §8 and approved SR-06.

**Impact:** do not treat the dashboard value as full platform GMV, receipts, SaaS revenue or commission. Some KPI gaps are explicitly deferred; stale POS exclusion is a later integration omission, not fabricated revenue.

**Recommended follow-up:** reconcile the documented metric definition/source/labels with existing POS-aware aggregates, separately track approved analytics backlog, and validate source parity. No report changed.

### AUD-12 — consent-version integrity is incomplete

**Evidence:** [sessions.controller.ts](apps/api/src/modules/auth/sessions.controller.ts) accepts arbitrary bounded version strings; [sessions.service.ts:24](apps/api/src/modules/auth/sessions.service.ts#L24) requires consent only for a newly created user and persists the supplied strings without a lookup of published legal versions. Existing-user login does not append new consent. Mobile AuthConfig uses build-time Terms/Privacy text/version; CMS legal publishing is separate.

**Impact:** a logged consent version is not proof that a published/current document was shown and accepted; later legal changes are not automatically reflected in that login record. This is a traceability/integrity gap, not a legal compliance ruling.

**Recommended follow-up:** specify and enforce published-version validation and re-consent behavior, preserving secure login and document history. Do not assume a legal obligation/value beyond the approved requirement. No consent/user records changed.

## 5. Potential issues / business-rule conflicts requiring targeted validation

### AUD-09 — recurring cutoff versus generic order cancellation

SubscriptionsService.change(SKIP) rejects Customer dates before the effective cutoff day; vendor-only after-cutoff skip is explicit (SRS FR-077, ADR-033). OrdersService.cancel checks only CUSTOMER ownership, NEW and version; it does not inspect source/subscription/cutoff. Customer UI generally enables cancellation for NEW. A generated recurring order may be NEW after 22:00, providing an apparent path to cancel tomorrow's frozen delivery.

**Evidence:** [subscriptions.service.ts:178](apps/api/src/modules/subscriptions/subscriptions.service.ts#L178), [orders.service.ts:260](apps/api/src/modules/orders/orders.service.ts#L260), `customer_orders_pages.dart`.

**Confidence:** alternate code paths are source-confirmed; calling this an incorrect business outcome is **conditional** because ADR-032 broadly permits NEW-order cancellation while ADR-033 limits recurring changes. Reconcile their interaction explicitly, then test NEW generated orders before/after cutoff versus APP orders. Phase 2 J08 reproduced the alternate HTTP/DB behavior on a synthetic seeded subscription order. No production cancellation was performed and no rule was changed; the policy interpretation remains conditional.

### AUD-10 — subscription MOQ is not enforced

SubscriptionSetup/Patch validate quantity ≥1. SubscriptionsService checks selectable product/slot but does not compare with product.moq; plansFor offers CUSTOM quantity 1. Edit and generation likewise omit that comparison. SRS FR-036 explicitly includes subscriptions in MOQ, whereas USER_STORIES RULE-06 spells out MOQ for one-time orders and generation regardless of stock.

**Confidence:** missing comparison is source-confirmed, but specification reconciliation is required. If FR-036 stands, a product with MOQ 5 accepts a subscription quantity of 1, contradicting validation. If subscription MOQ is intentionally different, the requirements must say so. No test or production validation was weakened or modified.

### Additional follow-up checks (not confirmed defects)

- Effective-dated subscription edits/cancellations display latest revision/status while generation evaluates the delivery-effective revision. Verify future/current labels and estimates, especially just after 21:00; no incorrect posting established here.
- Stock is not reserved at ordinary placement/acceptance. Two accepted orders can compete; final delivery failure may be intentional under the current rule. Validate operator UX rather than report phantom double-debit/negative-stock bugs.
- A saved address edit does not rewrite a subscription's snapshot; verify the intended future-delivery address-change workflow. The OG does not supply enough policy to declare this a defect automatically.
- API readiness checks DB/files, not worker progress, full ledger grants, legal contacts, FCM/OTP or backup restore. Treat this as an observability/acceptance limit.
- One user.active_role affects multiple sessions/devices. Check simultaneous Vendor/Customer device usage; the current accepted architecture intentionally uses a shared active role.
- Review event templates with no producer, including SECURITY/SUBSCRIPTION_RENEWED/DELIVERY_UPDATE; a name in `notification-events.ts` is not a delivered event. Missing renewal marketing must not be confused with manual SaaS expiry reminders, which are actually scheduled.

## 6. Approved omissions and replacements — do not misclassify

| OG item | Current disposition | Functional replacement / retained behavior |
|---|---|---|
| Automated PAN/bank/Aadhaar provider verification | Post-delivery SR-03 | Manual reviewed KYC; provider checks NOT_RUN |
| In-app SaaS purchase/invoice/automatic activation | Post-delivery SR-03 | Audited authorized Admin assignment/extension |
| Wallet, platform collection, payout/settlement and commission/take-rate | Not applicable to direct-payment active model / unresolved future scope | Cash/UPI/external payment records and vendor-confirmed claims |
| Money tracker, insights, voice/image grocery, multilingual recognition | Post-delivery SR-01 | Catalog/text search/cart; vendor and private personal Khata remain |
| Bill payments and all listed recharge/utility bill categories | Post-delivery SR-02 | Supply directory; no bill payment transaction |
| Coupons, referrals/rewards and payment-method-management module | Post-delivery SR-02 | Pay on delivery and direct settlement remain |
| Ratings/reviews, promotional banners, marketing offers/broadcasts | Post-delivery SR-05 | Nearby/Popular/favorites and operational inbox/push remain |
| Interactive maps/places, chart polish and PDF report export | Post-delivery SR-04 | Manual/GPS coordinates, server geo checks, SQL tables and CSV |
| Staff/delivery-boy management, ticket/chat support | Stakeholder deselected | Vendor performs delivery, CMS FAQ and retained contact support |
| Change Password and Language | Superseded | OTP-only mobile auth, English-only delivery |
| S3/Cloudinary and Redis/container queue suggestions | Superseded ADR-023 | Private persistent files and PostgreSQL-backed jobs/abuse state |
| iOS testing/release execution | Deferred ADR-025 until Android production release | Shared Flutter/iOS source preserved; not claimed tested |

## 7. Vendor/Customer interactions traced to implementation

| Interaction | Frontend paths | Shared backend/data |
|---|---|---|
| Customer association | Vendor customer editor; Customer link consent prompt | CustomersService → vendor_customers.user_id + decision record; mobile matching alone is insufficient |
| Customer discovers Vendor | Customer home/search/vendor/product | DiscoveryService → VERIFIED + active audited plan + category + coverage; suspension/re-review removes eligibility |
| One-time order | Customer cart/checkout; Vendor order list/detail | OrdersService → snapshots/order request; source APP; vendor actions versioned |
| Recurring supply | Vendor create or Customer request/manage | SubscriptionsService/revisions/pauses/skips → generation worker → source SUBSCRIPTION orders |
| Fulfilment | Vendor delivery/actions; Customer timeline/home | DeliveryEffectsService → stock, immutable debit/receipt/credit + status/timeline |
| Payment claim | Customer settlement/claim; Vendor claim decision | PaymentClaimsService → pending claim, then authorized confirmation credit; no platform fund transfer |
| Financial visibility | Vendor/customer Khata and statements | Same ledger/balance data, sign interpreted for each role; no private personal-Khata leakage |
| Holiday/pause | Vendor availability; Customer notice/subscription | Vendor settings/holidays + cancellation/generation guard + transactional operational notifications |
| Communication | Notifications/call buttons | Role inbox, optional FCM, native phone intents; no implemented ticket/chat/live courier subsystem |

## 8. Release and operational readiness

Historical UAT states READY_FOR_VERIFY, not full manual PASS; the native evidence deliberately separates real HTTP/PostgreSQL rehearsal from device tests with simulated transport. Historical security review retains residual moderate findings and NOT_RUN tooling, not a current vulnerability-free claim. Hosting/domain/support/public legal/backup restore/store signing/rollout remain separate release gates in TASKS/ROADMAP. No fresh online vulnerability or legal analysis was performed, and none is implied by this report.

### Recommended next work order (analysis only)

1. Resolve staging/production KYC key lifecycle and verify local restricted ledger runtime credentials in an isolated environment.
2. Reconcile base-tier stock usability; complete Vendor customer detail/on-behalf ordering.
3. Complete stock-alert consumption and WhatsApp/support availability handling.
4. Reconcile recurring cutoff and MOQ policies, then validate the relevant alternate paths.
5. Align Admin queue/GMV metrics and legal-consent version handling.
6. Execute connected synthetic role-by-role UAT, provider/device checks and required backup/security/release gates; retain approved deferred items as backlog.

No remediation was performed. T-186 or any other implementation task is not marked DONE by this audit.

## Phase 2 — executed evidence and remaining limits

Executed on 9 December 2026. This extends the Phase 1 source analysis. **No application source, existing tests, schema, existing environment configuration or task status was edited.** Audit-only scripts/logs are ignored under `build/software-audit/phase2/`. An empty, separately named PostgreSQL database, synthetic users/businesses and dedicated test-only roles/grants were created for connected verification; existing application database rows/grants were not changed. The operator URL came from the existing ignored operator configuration and was not published. Test credentials remain in an ignored access-restricted state file.

Screen coverage: **102 canonical screen IDs plus 10 concrete dialogs/routes/sections = 112 inspection records**, including explicit removed/deferred/absent entries. See [SCREEN_BY_SCREEN_AUDIT.md](SCREEN_BY_SCREEN_AUDIT.md) for every screen's purpose, navigation, fields/validation, actions, API/data operations, auth boundaries, expected/actual behavior and states. SOURCE means inspected implementation, not a manually completed screen. Each test below covers its asserted behavior only.

### Executed checks

| Evidence | Result | What it establishes / limits |
|---|---|---|
| M-feature/router/accessibility | 306 passed; 35 suites; exit 0 | Existing Flutter feature/controller/widget/router/accessibility assertions, with simulated HTTP. Not physical Android acceptance. |
| M-core/config/network/storage | 48 passed; exit 0 | Existing config, network and encrypted-storage assertions. These are separate from the 306 above. |
| A-unit | 14 passed, 0 failed/skipped; exit 0 | Existing Admin test files via tsx/Node. Sandbox Node startup failure was environmental; permitted rerun passed. |
| N-initial | 317 tests: 248 passed, 67 failed, 2 pending; 38 suites, 13 failed; exit 1 | Existing PostgreSQL/HTTP/selected production BFF tests against the isolated database. Failed run retained; not an all-pass claim. |
| N-targeted-rerun | 38 tests: 35 passed, 2 failed, 1 pending; 4 suites, 1 failed; exit 1 | OTP 9/9, Customers 8/8, KYC 9 passed/1 pending, Vendors 9 passed/2 fixture-permission failures. Overlaps the initial run; do not add these as unique tests. KYC rollback fixture used the isolated operator connection for trigger DDL, so this does not prove restricted-role privileges. |
| UAT-financial | 1 existing rehearsal passed; exit 0 | Real HTTP + PostgreSQL: Customer order → Vendor accept/out/deliver → Customer payment claim → Vendor confirmation → both ledger views/report parity, stock 12→10, replay/foreign-access assertions. Restricted test runtime grants; identity/KYC/plan/session fixtures. |
| J01–J14 | 14 probe assertions passed | Includes successful business journeys AND successful reproductions of defects. Captured OTP provider; no real SMS, automatic KYC or SaaS payment. Details below. |
| B-browser (J14) | 26/26 route observations passed; 26 screenshots retained | Actual Chrome + existing production Next build + real synthetic API: anonymous login redirects, 17 SUPER_ADMIN pages, two retry entry pages, SUPPORT allow/deny and one 390×844 Vendor-list view. 1440×1000 otherwise; no detected horizontal overflow in those observations. Synthetic session cookies came from real API password/TOTP, not browser form submission. Does not establish every mutation, error state or all-screen responsiveness. |

Artifacts (ignored, local): `mobile-tests.jsonl`, `mobile-core-tests.jsonl`, `mobile-suite-results.json`, `admin-tests.log`, `native-results.json`, `native-summary.json`, `native-tests.log`, `rerun-results.json`, `rerun-summary.json`, `rerun-tests.log`, `uat-results.json`, `uat-tests.log`, `connected-probes-results.json`, `admin-browser-results.json`, and `admin-browser/01.png`–`26.png`, all under `build/software-audit/phase2/`. Earlier failed probe/fixture attempts were retained alongside final evidence. No passwords, tokens or OTPs belong in these Markdown deliverables.

### Connected journey ledger

PASS in this table means the stated assertion was observed. A reproduced defect remains a product failure. Prefix P2-J is shortened to J in the screen records.

| Probe | Actual tested journey | Observation and boundary |
|---|---|---|
| P2-J01 | Mobile OTP capture -> user creation -> role assignment | Real API/DB; external SMS replaced by in-memory capture; unpublished versions accepted (AUD-12). |
| P2-J02 | Admin password/TOTP and default-deny role boundary | Synthetic Admin provisioning fixture; actual password + TOTP API login. |
| P2-J03 | Vendor category/business form -> persisted onboarding step | Category enabled fixture; forms submitted through real HTTP. |
| P2-J04 | Private upload -> KYC rejection -> correction -> approval | Test environment manual review only; three synthetic tiny images, no real identity document or provider. |
| P2-J05 | Manual BASIC assignment -> lower-tier inventory dead end | AUD-05 reproduced through actual API: positive stock and stock adjustment denied on BASIC. |
| P2-J06 | BUSINESS assignment -> delivery setup -> product stock -> offline customer consent | Actual HTTP setup and explicit Customer acceptance, no silent mobile-number merge. |
| P2-J07 | Customer recurring request -> Vendor approval -> expiry blocks new creation | Actual request/approval and entitlement API checks; expired dates are a test fixture, not a wall-clock wait or purchase. |
| P2-J08 | Subscription MOQ gap and post-cutoff generic cancellation path | AUD-10 qty 1 accepted for MOQ 5. AUD-09: Customer skip rejected after 21:00 IST, generic cancel accepted for owned NEW SUBSCRIPTION order. Order seeded; cancellation is actual HTTP/DB. Business-policy conflict remains. |
| P2-J09 | Low-stock producer lacks dispatcher consumer | AUD-04 reproduced: threshold event persisted; one dispatch attempt reports WORKER_HANDLER_MISSING, no fabricated stock alert. |
| P2-J10 | Business re-review -> Admin pending count excludes queue case | AUD-06 reproduced through review update/queue/dashboard; metric definition excludes PENDING re-verification. |
| P2-J11 | CMS publication, app config and profile update through real HTTP | Actual CMS/config/profile HTTP/DB writes in isolated DB. Arbitrary flag round-trip is not proof of a mobile feature consumer. |
| P2-J12 | Admin account management, privacy export and aggregate CSV permissions | Real permission/mutation/export APIs; password breach-check dependency stubbed in audit only (not provider-tested). Only synthetic subject data exported; no ordinary retention purge executed. |
| P2-J13 | Purpose-bound deletion OTP -> own synthetic account revocation | Actual own synthetic account deactivation + OTP/session denial. Erasure worker/deadline/legal-hold/purge not exercised. |
| P2-J14 | Production Next.js browser screen/permission navigation against actual synthetic API | 26 real production Next/browser route observations; direct API-authenticated synthetic cookies, no browser login-form submission or full mutation flow inferred. |

### Failed-suite and rerun triage

These distinctions are necessary: a failed test setup is neither a product PASS nor proof of a product defect. Existing tests and their security guards were not modified.

| Initial area | Exact failure mechanism | Final disposition |
|---|---|---|
| Media 9; audit 6 | Existing suites create upload roots with Windows ACLs rejected by the private-file safety check; secondary cleanup errors follow. | NOT_VERIFIED for those assertions. J04 used an explicitly private root and actual owned image uploads; J12 tested authorized audit listing and SUPPORT denial. Full media/retention/redaction matrix still pending. |
| Content 7; profile 5; account deletion 6; Admin accounts 7; Vendor settings 7; Admin privacy 9 | Existing suites require literal database name `supplybiz_service_area_test`; the separate audit DB is intentionally different. | Blocked by fixture guard. Did not redirect into the existing DB or relax the guard. Selected actual API flows covered independently by J03/J06/J11/J12/J13; this does not convert all blocked cases to PASS. |
| Customers 1 | Initial empty plan snapshot changed when the suite's own plan fixture seeded four catalog rows. | Seeded isolated DB rerun: 8/8 pass. No product change. |
| KYC 1 + 1 pending | Intentional trigger-based rollback fixture needs table ownership; restricted runtime correctly rejects DDL. | Operator-fixture rerun: 9 passed/1 pending. Manual rejection/resubmit/approval also exercised through restricted-runtime API in J04. Automatic provider remains deferred. |
| Vendors initial load failure | Audit runner initially omitted VENDORS_TEST_DATABASE_URL. | Corrected audit runner: 9 passed; 2 rollback-injection fixtures still fail `42501 must be owner of table idempotency_keys`. No runtime ownership expanded to force a pass. |
| OTP 8 | Audit runner's disabled delivery environment overrode suite console configuration. | Console/captured test mode rerun: 9/9 pass. No real SMS delivery verified. |
| Ledger 1 | Ordinary-runtime forbidden writes return 42501 as expected. Operator history UPDATE is also denied, but by immutable trigger P0001 while the test expects 42501. | Assertion/SQLSTATE mismatch retained, not a ledger-write bypass. 10 other ledger assertions and restricted-role financial rehearsal pass. |
| Browser SUPPORT KYC initial mismatch | Audit matcher recognized “Access denied” but page actually said “You do not have permission to review KYC.” Screenshot and source confirmed denial. | Corrected audit matcher only; final 26/26 observations pass. No access-control defect established. |
| Custom harness early attempts | Type-aware loader, synthetic DTO/order-number expectations and deletion OTP cooldown required fixture corrections; immediate repeated OTP correctly returned 429. | Corrected audit scripts only. Final J13 respects the real cooldown. No product validation/rate limit weakened. |

### Workflow verification matrix

| Complete journey | Evidence / actual transitions | Status / remaining acceptance |
|---|---|---|
| Vendor registration / role | J01 captured OTP → identity, consent rows, role assignment; M-auth/router; N-otp/sessions | Tested API/data path; real SMS, WhatsApp and native autofill not verified. Unpublished consent version accepted (AUD-12). |
| Vendor business / documents | J03 business/category → step 3; J04 upload → MANUAL_REVIEW → REJECTED → resubmit → VERIFIED | Manual path tested in test mode. Staging/production key blocker AUD-01 remains; automatic provider checks NOT_RUN by approved scope. |
| Verification update / retry | J04 rejection correction; J10 business revision → PENDING re-review; N-kyc replay/authorization | Tested transitions. Queue/count mismatch AUD-06 reproduced; no claim that production KYC works. |
| Plan selection / purchase / payment | M-plans + N-plans/plan-admin/plan-assignments; J05/J06 actual Admin BASIC/BUSINESS assignment | Manual activation implemented/tested. Actual checkout/provider purchase/invoice is absent, approved SR-03 deferral; cannot mark paid purchase PASS. |
| Subscription activation / expiry | J07 PENDING_APPROVAL → ACTIVE; fixture-expired plan → EXPIRED, creation denied; renewal assignment | Actual HTTP/DB enforcement tested with injected dates. No multi-day wall-clock/provider auto-renewal test; expiry reminders worker not proven by this probe. |
| Offline customer → account association | J06 Vendor customer creation → matching signed-in Customer proposal → explicit accept → user_id persisted | Tested consent-bound linking. N-customers isolates linked phone/ownership/caps. No silent association by matching phone. |
| Customer login / access / profile | J01 OTP/role; N-sessions; J11 own profile save and forged-role field 400 | Tested API scope, selected router/widget behavior. Not a physical handset login journey. |
| Browse / address / checkout | N-home/discovery/addresses/orders; J06 address; UAT actual Customer placement | Source + actual HTTP tests. GPS/phone/store/UPI/native external intents not run. |
| Ordinary order → delivery → payment | UAT accept → out → delivered uncollected → claim → confirm; both-role due 0 and stock/ledger/report parity | Tested real financial synchronization in isolated DB. Existing configured connection remains unsafe (AUD-02). No money transferred. |
| Vendor order on behalf | S-V customer detail Add Order is disabled; no Vendor placement endpoint; subscriptions/POS are separate | Active missing workflow AUD-03, not a test PASS. |
| Recurring generation / changes | N-subscriptions/generation/settings; M-subscriptions; J07/J08 request/approval/cutoff/cancel | Core paths tested; MOQ missing and alternate cancellation observed (AUD-09/10). Generation clock is controlled in tests; no background multi-day phone run. |
| Stock / POS / availability | N-catalog/sales/availability/deliveries + M-products/sales/availability; J05/J09 | Actual integration assertions, not all mobile offline/native paths. BASIC stock dead end and missing STOCK_LOW consumer reproduced. |
| Customer/Vendor Khata / personal Khata | N-khata + N-ledger + UAT; M-khata | Selected real API/DB balances/claims and privacy boundaries; private personal ledger stays separate. Production grants and native background queues not accepted. |
| Notifications / navigation / support | N-notifications + M-notifications/router/help; source destination normalization | Selected inbox/route assertions. Real FCM not run; WhatsApp provider unavailable; support contacts disabled. Do not infer a push receipt from an inbox row. |
| Reports / export | N-reports/report-exports; UAT parity; J12 FINANCE aggregate CSV; browser reports page | Selected real CSV/parity and permissions. Charts/PDF/advanced KPIs deferred; delivered-only Admin GMV remains partial. |
| Admin operations / permissions | N-admin-auth/management/categories/plan-admin; A-unit; J02/J04/J10/J11/J12 + B-browser | API MFA, manual review/assignments, CMS, config, Admin create/disable, export/audit and explicit denials exercised. Not every role×endpoint or browser form/error permutation. |
| Privacy / deletion | J12 own synthetic subject export; J13 purpose-bound OTP → PENDING_ERASURE, user DELETED, session 401 | Actual immediate deactivation tested only on synthetic account. Retention erasure, holds, legal deadlines, backup restoration and physical purge not run. |
| Other OG features | Per-clause [checklist](REQUIREMENT_CHECKLIST.md) and removed/deferred screen records | No invented API calls for unimplemented bills, Money/insights, reviews/promotions, driver/staff/chat, automatic provider payments or iOS release. |

### Phase 2 defect evidence and priorities

| Priority | Findings / requested follow-up | Evidence now established |
|---|---|---|
| P1 first | AUD-01 production KYC key lifecycle; AUD-02 deploy restricted ledger runtime credentials | Prior source probe and metadata still apply. Successful isolated test KYC/financial journeys do not fix the actual configured/production conditions. |
| P1 | AUD-05 reconcile base-tier stock entitlement; AUD-03 finish Vendor customer activity/detail and order-on-behalf | J05 actual 403 PLAN_FEATURE_LOCKED for initial positive stock and stock increase on BASIC; source STANDARD has same exclusion. Disabled UI/absent endpoint remains. |
| P1 | AUD-04 register durable low-stock consumer and inbox template; AUD-07 resolve visible unavailable WhatsApp login path | J09 persisted STOCK_LOW then dispatcher WORKER_HANDLER_MISSING. WhatsApp absence is direct source evidence, not provider outage speculation. |
| P1 policy review, then fix if required | AUD-09 reconcile recurring cutoff and NEW-order cancellation rules | J08 skip tomorrow after 21:00 IST rejected 422 PAST_CUTOFF, but generic cancel of an owned seeded NEW SUBSCRIPTION order accepted and persisted CANCELLED. Actual path tested; whether prohibited remains ADR-032/033 policy conflict. |
| P2 | AUD-10 enforce/document subscription MOQ; AUD-12 validate published legal versions and renewed consent | J08 qty 1 accepted for MOQ 5; J01 unpublished legal version accepted. Requirement reconciliation remains explicit for MOQ. |
| P2 | AUD-06 correct pending-review metric; AUD-11 complete/clarify dashboard KPI scope; AUD-08 publish functioning support contacts | J10 queue includes PENDING case omitted from metric. Analytics/contact gaps source-confirmed, not expanded into fabricated live failures. |
| P2 | AUD-13 define/consume intended maintenance and feature flags | Config round-trip works (J11), but no production mobile feature/maintenance consumers located. Minimum-version ConfigGate DOES work; it must not be conflated with missing flag consumers. |
| Acceptance follow-up | Resolve fixture guards/private ACL setup and rollback SQLSTATE expectation, then run blocked assertions; execute Android/native/provider/offline/release gates | This is test/operational follow-up, not permission to weaken guards or mark unfinished modules DONE. |

### AUD-13 — configuration flags do not establish maintenance/feature behavior

App configuration persists bounded boolean flags, and public `/api/v1/config` returns them. J11 confirms a synthetic flag round-trip. `apps/mobile/lib/core/config/app_config.dart` exposes `flags` and `enabled(key)`; source search found no production feature/maintenance consumers. The configured-maintenance common screen therefore has no complete implemented journey; ordinary network/config-unavailable recovery is a different state. The Android minimum-version ConfigGate is implemented and covered by M-core. This is a source-confirmed integration gap, not proof that an unspecified flag ought to enable a particular feature.

No code fixes were applied. Automatic KYC and SaaS payment remain approved deferrals, not working purchases. Native Android, real SMS/WhatsApp/FCM/UPI, production hosted mutations, full offline synchronization, all-screen visual responsiveness, actual erasure deadlines and backup/restore remain NOT_RUN/DEFERRED as applicable. The 26 browser observations used the existing production Next build; no fresh build/whole-project lint/typecheck is claimed. No task was marked DONE.

Phase 2 final integrity check (before implementation): SHA-256 comparison of all 530 baselined application/source/test files found zero changes. The 112 screen IDs are unique, all referenced local file targets exist, and `git diff --check` reported no whitespace errors. Pre-existing documentation edits were preserved.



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
