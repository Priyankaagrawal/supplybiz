# Supply Biz — complete Customer workflow

Analysis date: 9 December 2026. Same mobile application as Vendor; role-scoped UI/API access. Companion documents: [architecture](SOFTWARE_ARCHITECTURE.md), [audit findings](SOFTWARE_AUDIT_REPORT.md), [OG checklist](REQUIREMENT_CHECKLIST.md).

## 1. Journey map

```mermaid
flowchart TD
    A[Open app / restore session] --> B[Mobile and consent]
    B --> C[Verify OTP / create or retrieve account]
    C --> D[Choose or switch to Customer]
    D --> E[Profile and location / saved address]
    D --> F[Accept or decline existing vendor association]
    E --> G[Search categories / nearby eligible vendors]
    G --> H[Vendor / products / subscription options]
    H --> I[Single-vendor cart and one-time checkout]
    H --> J[Recurring subscription request]
    J --> K[Vendor approval or effective auto-accept]
    K --> L[Worker generates delivery orders]
    I --> M[Orders and status tracking]
    L --> M
    M --> N[Vendor delivers / posts Khata]
    N --> O[Direct cash or UPI / payment claim]
    O --> P[Vendor confirmation / ledger credit]
    D --> Q[Private personal Khata / services / notifications / help]
```

## 2. Account creation, login and role access

Mobile-number entry and explicit legal consent → `SessionController`/`AuthRepository` → OTP request/verification → `OtpService`/`SessionsService` → users, initial consents, device and rotating session. There is no independent email/password customer signup. A Customer account is created on first successful OTP verification; a pre-existing vendor-owned offline customer record does not itself create a user/session.

New users choose Customer; an account holding Vendor can add/switch Customer in the same app. Route guards redirect to explicit role switching for cross-role destinations. Backend reads current active role/held roles and ownership; changing a route parameter is not permission. Active role lives on the shared user record, so simultaneous devices using different roles need explicit multi-device acceptance testing.

OTP is six digits with resend/change-number controls and server abuse/expiry/single-use rules. Development fixed mode is not real provider delivery. WhatsApp action has no available provider (AUD-07); SMS adapter exists but real delivery was not exercised by this audit. Local/API/network failures must not be mistaken for a requirement to create another Customer account.

## 3. Customer home and location

HomeController → `/customer/home` → HomeService reads enabled/coming-soon supply categories and today's orders for accepted linked relationships, using DB-derived IST date. It does not grant access merely by matching a phone number. The header/search/category actions open location/discovery/search; the current tab set is Home / Orders / Khata / Services / Profile, not the OG's Money tab.

Location can come from a saved address or explicit address/city/pincode/coordinates, with optional device GPS. No geocoding/maps provider fabricates coordinates. Unsupported/coming-soon categories are not working purchase/payment services. Today's delivery cards show persisted order statuses, not a driver's tracked location or a guaranteed live ETA.

### Saved delivery addresses

AddressesPage/AddressEditor → AddressesController → AddressesService → addresses. List/add/edit/default/delete are owner-authorized and idempotent. First address becomes default; changing/removing default preserves a valid remaining default; deletion is soft at ordinary UI level. Checkout takes an owned saved address and snapshots it into the order. Editing a saved address does not rewrite past order history or necessarily an existing subscription address snapshot.

## 4. Vendor association and offline history

| Situation | Actual behavior | Data/security boundary |
|---|---|---|
| Vendor previously added the person's mobile | Customer home link prompt lists eligible vendor relationships | vendor_customers exists with user_id NULL |
| Customer accepts | CustomersService.decide attaches this user and records ACCEPTED | Matching authenticated mobile, vendor scope/suspension and concurrency checks |
| Customer declines | Records DECLINED; history remains private | No silent merge or account-level data disclosure |
| First customer checkout/subscription with a new vendor | Can create an owned linked relationship within plan/customer cap | Server derives mobile/user and ownership |
| Existing unlinked record with same mobile during checkout | `CUSTOMER_LINK_REQUIRED` | Customer must consent instead of silently inheriting offline history |
| Relationship inactive or cap reached | Relevant new actions denied | No client role/limit bypass |

After accepted linkage, customer order/subscription/Khata readers use user_id ownership. A Customer may be linked to multiple Vendors, and each Vendor owns a separate commercial relationship and ledger. Customer-side personal contacts are not other Vendors' customer records.

## 5. Discovery, vendor details and products

DiscoveryPage/search/favorites → DiscoveryController → DiscoveryService → PostGIS vendors/settings/pincodes, audited plan assignments, products, categories, favorites and completed orders.

Each result must have VERIFIED KYC, active unsuspended vendor account, enabled SUPPLY category, usable location and an effective active audited plan, plus radius **OR** configured-pincode coverage. Favorites come first. Nearby sorts by distance; Popular ranks delivered orders completed in the past 30 days, with distance/stable-ID tie-breaks. There is no active Rating sort, review count or review tab (SR-05).

Vendor details offer Products/Subscription/About, available product prices/packs/MOQ/stock and favorite controls. Product detail supports quantity and Add to Cart; subscription entry goes to actual vendor product-based options. Claims such as "free delivery" derive from configured charge, not universal marketing promises. A manual verified badge is not third-party PAN/bank certification.

## 6. One-time ordering

| Stage | Frontend → backend → persistence | Enforcement |
|---|---|---|
| Choose products | Product/vendor page → CartController | Single-vendor cart; replacing a different vendor requires confirmation; quantities are packs |
| Checkout choices | Checkout/NewOrder controllers → `/customer/orders/options` | Owned address, actual serviceability, DB date, vendor slots, holiday/pause/cutoff |
| Quote | `/customer/orders/quote` → OrdersService.price | Active vendor/plan/product; price/MOQ/stock/capacity/minimum/delivery charges recomputed server-side |
| Place | `/customer/orders` → orders/items/timeline/order_requests | Exact expected total; PRICE_CHANGED response requires refreshed confirmation; permanent idempotent placement |
| Relationship | Create or reuse vendor_customers | Matching unlinked history requires consent; inactive customer/cap/self-order denied |
| Result | New order detail | Source APP, initial NEW, immutable item/unit/price/address snapshot; vendor gets operational inbox event |

Payment at new checkout is **Cash or UPI on delivery only** (ADR-032). There is no supported customer Add to Khata checkout toggle, coupon, platform wallet, gateway collection or advance captured payment. This is distinct from postpaid subscription orders and later ledger dues. Current stock is checked at placement, but no general stock reservation is created; stock is checked/decremented when fulfilled.

Allowed dates are at most seven days ahead, with today offered only when Vendor explicitly enables and configures a not-yet-passed cutoff. Empty/unconfigured slots prevent checkout. No invented default slot is provided by the checkout service.

An interrupted placement persists the exact payload/key for retry; successful retry must return the original order rather than duplicate it. Offline cart state/recovery does not mean the backend accepted an order while disconnected.

## 7. Orders, tracking, cancellation and reorder

Customer Orders list has All/Ongoing/Delivered/Cancelled presentation, status/amount/date and order details. Backend ownership is linked vendor_customers.user_id. Detail includes vendor contact, address/item/charge snapshots, payment status and timeline. Customer may call Vendor; no delivery-boy identity/GPS trail is implemented.

One-time NEW orders can be cancelled with no fee; after ACCEPTED cancellation is denied. Reorder is a read-only preview using current products/prices/stock/MOQ, with unavailable items explained; it does not create the order until checkout. Notifications can refresh screens, but there is no guarantee of instantaneous updates or handset push from API existence.

**AUD-09:** the generic NEW-order cancellation implementation has no subscription-source or server-time cutoff check. Generated subscription orders can also be NEW. The stricter customer subscription skip route enforces cutoff, so this is a potential alternate-path bypass requiring an explicit policy decision and focused test. It was not exercised on live customer data.

## 8. Customer recurring subscriptions

Vendor details/Product Subscribe → CustomerSubscriptionPlansPage → backend subscription-plan options using an owned address → choose product/pack quantity, weekdays, start/end and slot → CustomerSubscriptionController → SubscriptionsService.create.

Options such as 500 ml/1 L/2 L are derived only when the product's pack unit divides into an integer quantity; Custom remains product-based. They are not prepayment SKUs. Earliest start is tomorrow. Monthly estimate uses schedule/rate, while actual statement totals completed deliveries.

New request is PENDING_APPROVAL unless Vendor's active plan supports effective auto-accept. Vendor decision or eligible auto-accept changes it to ACTIVE; a Customer cannot authorize the Vendor's plan or approve their own request.

| Customer action | Backend state and rule |
|---|---|
| Pause | Date-range/open pause, with server cutoff and date validation |
| Resume | Effective-date change; active Vendor/plan/product/slot/customer checks |
| Skip one date | Calendar exception; after-cutoff explicit frozen date rejected for Customer |
| Modify packs/weekdays/slot | New revision/effective date; existing frozen order snapshots retained |
| Cancel subscription | Confirmed terminal revision, effective according to cutoff; history remains |
| View statement | Delivered order quantity/value and related Khata, not a generated tax invoice or prepaid charge |

At 22:00 IST the separate worker generates tomorrow's eligible recurring orders, including catch-up/duplicate protection and holiday/pause/capacity checks. Price comes from subscription price or selling-price fallback at generation. Low stock does not suppress generation, but stock shortages can block completion later. Every completed delivery posts debit through the same transactional financial logic.

**AUD-10:** API subscription creation/edit does not compare pack quantity with product MOQ, while FR-036 requires it. Detailed rule wording must be reconciled before remediation. Scheduled effective state versus immediately displayed latest revision is also a focused follow-up test, not a proven financial-posting error.

## 9. Customer Khata and direct settlement

CustomerKhataController/Page → KhataReadService → accepted vendor links, ledger entries/balances and private personal contacts/entries. Summary includes receivable/payable/net; All/Customers/Vendors differentiate personal records from Vendor commercial accounts. A debit due to a Vendor is payable from Customer perspective. Vendor ledger details show month opening/debit/credit/closing and current due with actual source snapshots.

### Payment claim flow

1. Vendor separately publishes a payment VPA; KYC UPI alone is not customer-facing payment authorization.
2. Customer settlement options check linked accounts, positive due, Vendor state and permissible settlement access.
3. Customer pays directly outside the platform: cash to Vendor or UPI app/QR/copy to the published Vendor VPA. Without a published VPA, only eligible cash claim is available.
4. Customer submits a Cash/UPI payment claim with amount and optional allowed UPI reference. Server limits it to owned current due and records PENDING.
5. Vendor confirms or rejects with ownership/version checks. Confirmation posts one ledger CREDIT; rejection does not change balance. A UPI intent success/return never automatically credits the ledger.
6. Both roles reread the same financial record and get operational claim-result notification where configured.

The platform never transfers/holds customer funds or performs settlement to a bank. `LedgerService.assertPrivileges` currently rejects the local configured credential (AUD-02), so actual collection/claim completion requires operational correction before a live acceptance pass.

## 10. Private personal Khata

Customer can add/edit/delete private contacts and GAVE/TOOK entries through `/customer/personal-contacts` and `/customer/personal-entries`, with owner checks, versioned mutations and soft deletion. These records calculate private payable/receivable balances. They are not vendor-approved financial ledger adjustments, a wallet, or the deferred Money income/expense tracker. A private contact name/phone does not grant access to another user's account.

## 11. Profile, services, notifications and support

- Profile: read/edit owned name, contact email and photo; authenticated mobile is read-only. Menu links to orders, subscriptions, addresses, Khata, notifications, help/settings/legal/about. Email update does not verify the email.
- Services: supply-category directory, not a working BBPS/recharge/medicine/voice-grocery marketplace simply because names appear in OG/mockups. Enabled category setup and catalog determine actual purchasability.
- Notifications: current role inbox, All/Orders/Payments/System and read/clear/preferences. Offers/marketing are deferred. FCM delivery needs enabled Firebase/credentials/device registration/permission and a worker. Generic privacy-preserving notification text links to re-fetched details.
- Role switch: explicit confirmation for cross-role notifications; current user/role checked around asynchronous work. Known older subscription paths normalize to implemented routes.
- Help: CMS-published FAQ topics and legal versions. Contact actions are disabled until verified support details are supplied; no working chat/ticket system is implied.
- Settings/logout: notification controls, role/session operations, cache clearing and logout. No password or language menu in current OTP-only English baseline.
- Deletion: fresh purpose-bound OTP, whole-account warning/deactivation/session revocation and erasure schedule. Both roles are affected if the identity holds both.

## 12. Original features intentionally absent

Money/income-expense/insights, grocery voice/image recognition, BBPS and every listed utility-payment category, referrals/rewards, saved payment-method management, coupons, reviews/ratings and marketing banners are approved post-delivery scope. Staff/driver management and support ticket/chat were deselected; live driver tracking was replaced by status tracking. The OG checklist retains each feature and its exact classification rather than treating an approved deferral as delivered.

## 13. Cross-role boundaries to test next

Verify Customer registration is distinct from offline customer creation; linkage requires consent; foreign order/address/ledger IDs fail; only own saved addresses enter checkout; self-order/subscription is denied; active plan/KYC/coverage gates agree between discovery and checkout; customer cannot confirm their own payment claim; mutation retries preserve IDs; role switch/logout cannot reveal previous-account cache. Test these in an isolated synthetic environment after the analysis findings are addressed. No live transactional journey was performed in this phase.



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
