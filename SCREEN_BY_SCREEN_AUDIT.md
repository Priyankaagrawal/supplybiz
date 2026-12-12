# Supply Biz — Phase 2 screen-by-screen and workflow audit

Analysis/verification date: 9 December 2026. Builds on the [Phase 1 architecture](SOFTWARE_ARCHITECTURE.md), [original Word requirement](SupplyBiz_Milk_Vendor_Customer_App_Project_Document.docx), [audit report](SOFTWARE_AUDIT_REPORT.md) and [OG checklist](REQUIREMENT_CHECKLIST.md). Application/source/tests were not edited. Synthetic audit fixtures and logs are isolated from existing accounts.

## Evidence levels and interpretation

- **SOURCE**: actual route/widget/controller/DTO/API/service/schema path inspected. Sufficient for a stated implementation fact or obvious absent/disabled action; not a full UI runtime PASS.
- **M-***: existing Flutter widget/controller/router/accessibility tests re-run in Phase 2. HTTP/fixtures are simulated; not handset → API → DB acceptance. Counts/results appear in the evidence ledger.
- **N-***: existing HTTP/PostgreSQL/Next-BFF tests re-run against the separate synthetic audit database. Check each suite's passing/failed/blocked cases; a module ID does not imply all screens or fields passed.
- **J01–J10**: additional audit-only connected API/DB probes. OTP delivery is captured in memory; Admin accounts/category/clock/selected order inputs use explicit fixtures. Actual callbacks/actions asserted are listed, with no real SMS/payment/handset claim.
- **UAT**: re-run of existing actual HTTP/PostgreSQL order → delivery → claim → both-ledger/report/stock rehearsal; direct account/session/KYC/plan fixtures, so not login/KYC/browser acceptance.
- **GAP / DEFERRED / REMOVED / NOT_RUN** never mean PASS. A successful assertion that reproduces a defect means the defect was reproduced, not the product requirement passed.

All API paths in entries below use global prefix `/api/v1`. Cross-module calls described together do not mean every button invokes every listed endpoint. API definitions/DTOs and specific frontend source are linked per module; exact method/path inventory is appended. Navigation entries include named routes, tabs, parent-page sections, modal editors and retry pages. A mockup state is not counted as an independently implemented screen. The original 236 mobile HTML reference frames map to variants in `T186_SCREEN_AUDIT.md`; it remains visual reference evidence, not 236 current runtime PASS results.

**Isolation:** `supplybiz_phase2_audit_20261209_test` was created empty and migrated with all 49 existing migrations; a dedicated restricted test runtime and separate test ledger owner were configured. Existing application DB credentials/grants/rows were left unchanged. Existing suites requiring a different literal database name were not redirected into the existing database or relaxed. Initial setup failures, suite failures and reruns remain recorded.

## Complete canonical inventory and additional implemented views

### Common — 10 entries

| ID | Screen | Navigation | Source disposition |
|---|---|---|---|
| [S-COM-01](#s-com-01) | Startup / splash | `Launch → /splash` | SOURCE |
| [S-COM-02](#s-com-02) | Retired language selection | `No current route` | REMOVED |
| [S-COM-03](#s-com-03) | Mobile login / registration | `/login` | SOURCE |
| [S-COM-04](#s-com-04) | OTP | `/otp` | SOURCE |
| [S-COM-05](#s-com-05) | Choose role / switch role | `/role; /common/switch-role` | SOURCE |
| [S-COM-06](#s-com-06) | Force update | `ConfigGate over /common/update` | SOURCE |
| [S-COM-07](#s-com-07) | Maintenance / no service | `No dedicated implemented maintenance route` | GAP |
| [S-COM-08](#s-com-08) | Legal document / FAQ entry | `/common/legal; /account/legal/:type; /account/help` | SOURCE |
| [S-COM-09](#s-com-09) | Notification permission explanation | `Notifications → Enable → confirmation dialog` | SOURCE |
| [S-COM-10](#s-com-10) | Account deletion | `/account/delete` | SOURCE |
### Vendor — 35 entries

| ID | Screen | Navigation | Source disposition |
|---|---|---|---|
| [S-V-01](#s-v-01) | Business category | `Vendor selected → /vendor/onboarding/category` | SOURCE |
| [S-V-02](#s-v-02) | Business information | `/vendor/onboarding/business` | SOURCE |
| [S-V-03](#s-v-03) | KYC and bank details | `/vendor/onboarding/kyc` | SOURCE |
| [S-V-04](#s-v-04) | Verification status | `/vendor/onboarding/status; Dashboard status link` | SOURCE |
| [S-V-05](#s-v-05) | Vendor dashboard | `/vendor/home` | SOURCE |
| [S-V-06](#s-v-06) | Products list | `/vendor/products` | SOURCE |
| [S-V-07](#s-v-07) | Add/edit product | `Products → ProductEditor modal; /vendor/products/new wrapper` | SOURCE |
| [S-V-08](#s-v-08) | Vendor orders list | `/vendor/orders; /vendor/dashboard-orders?filter=&date=` | SOURCE |
| [S-V-09](#s-v-09) | Vendor order detail | `/vendor/orders/:id` | SOURCE |
| [S-V-10](#s-v-10) | Reject/fail/collection sheets | `Order or delivery detail → modal/bottom sheet` | SOURCE |
| [S-V-11](#s-v-11) | Quick Sale / POS | `/vendor/sales` | SOURCE |
| [S-V-12](#s-v-12) | Customers list | `/vendor/customers` | SOURCE |
| [S-V-13](#s-v-13) | Add/edit customer | `/vendor/customers/new; /vendor/customers/:id/edit` | SOURCE |
| [S-V-14](#s-v-14) | Customer detail | `/vendor/customers/:id` | GAP |
| [S-V-15](#s-v-15) | Create/edit recurring subscription | `/vendor/subscriptions → editor; customer-specific recurring detail → edit` | SOURCE |
| [S-V-16](#s-v-16) | Delivery list and detail | `/vendor/deliveries` | SOURCE |
| [S-V-17](#s-v-17) | Vendor reports | `/vendor/reports; optional initial date` | SOURCE |
| [S-V-18](#s-v-18) | Vendor notifications | `/common/notifications while VENDOR` | SOURCE |
| [S-V-19](#s-v-19) | More menu | `/vendor/more` | SOURCE |
| [S-V-20](#s-v-20) | Vendor settings menu | `/vendor/settings` | SOURCE |
| [S-V-21](#s-v-21) | Subscription settings/limits | `/vendor/subscription-settings` | SOURCE |
| [S-V-22](#s-v-22) | Availability and holidays | `/vendor/availability` | SOURCE |
| [S-V-23](#s-v-23) | Khata accounts | `/vendor/khata` | SOURCE |
| [S-V-24](#s-v-24) | Customer ledger detail | `/vendor/khata/:vendorCustomerId` | SOURCE |
| [S-V-25](#s-v-25) | Record payment / opening / reversal form | `Khata → _KhataForm dialog` | SOURCE |
| [S-V-26](#s-v-26) | Payments, collections and claim decisions | `/vendor/payments; Khata pending claims` | SOURCE |
| [S-V-27](#s-v-27) | SaaS plan catalog | `/vendor/plans` | SOURCE |
| [S-V-28](#s-v-28) | Current plan / validity / renewal guidance | `/vendor/plans current-assignment section` | SOURCE |
| [S-V-29](#s-v-29) | Vendor Help/FAQ | `/account/help` | SOURCE |
| [S-V-30](#s-v-30) | Service area | `/vendor/service-area` | SOURCE |
| [S-V-31](#s-v-31) | Delivery configuration | `/vendor/settings/delivery` | SOURCE |
| [S-V-32](#s-v-32) | Notification preferences | `/common/notifications preferences section` | SOURCE |
| [S-V-33](#s-v-33) | Profile / business / KYC edit | `/account/profile/edit; /vendor/settings/business; /vendor/settings/kyc` | SOURCE |
| [S-V-34](#s-v-34) | Sync queue | `/vendor/sync-queue; POS pending queue` | SOURCE |
| [S-V-35](#s-v-35) | Stock adjustment | `Products → StockAdjustmentDialog` | SOURCE |
### Customer — 38 entries

| ID | Screen | Navigation | Source disposition |
|---|---|---|---|
| [S-C-01](#s-c-01) | Customer home | `/customer/home` | SOURCE |
| [S-C-02](#s-c-02) | Location picker | `/customer/location` | SOURCE |
| [S-C-03](#s-c-03) | Search | `/customer/search; optional category query` | SOURCE |
| [S-C-04](#s-c-04) | Services directory | `/customer/services` | SOURCE |
| [S-C-05](#s-c-05) | Vendor discovery list | `/customer/vendors; category query` | SOURCE |
| [S-C-06](#s-c-06) | Vendor details | `/customer/home/vendors/:id` | SOURCE |
| [S-C-07](#s-c-07) | Vendor products | `Vendor detail Products tab` | SOURCE |
| [S-C-08](#s-c-08) | Product detail | `/customer/home/vendors/:id/products/:productId` | SOURCE |
| [S-C-09](#s-c-09) | Subscription options | `/customer/vendors/:id/subscription-plans` | SOURCE |
| [S-C-10](#s-c-10) | Customer subscription setup/edit | `Subscription options/list/detail → CustomerSubscriptionEditor` | SOURCE |
| [S-C-11](#s-c-11) | Cart and checkout | `/customer/cart` | SOURCE |
| [S-C-12](#s-c-12) | Place new order | `/customer/new-order/:vendorId` | SOURCE |
| [S-C-13](#s-c-13) | My orders | `/customer/orders` | SOURCE |
| [S-C-14](#s-c-14) | Order tracking/detail | `/customer/orders/:id` | SOURCE |
| [S-C-15](#s-c-15) | My subscriptions | `/customer/subscriptions` | SOURCE |
| [S-C-16](#s-c-16) | Subscription manage / statement | `/customer/orders/subscriptions/:id` | SOURCE |
| [S-C-17](#s-c-17) | Customer Khata | `/customer/khata` | SOURCE |
| [S-C-18](#s-c-18) | Vendor ledger | `/customer/khata/:vendorId` | SOURCE |
| [S-C-19](#s-c-19) | Personal contact/entry editor | `Khata → _PersonalEditor; /customer/personal-khata/:contactId` | SOURCE |
| [S-C-20](#s-c-20) | Settle payment / claim / UPI QR | `Vendor ledger → _SettlementEditor / KhataPaymentQr` | SOURCE |
| [S-C-21](#s-c-21) | Money overview | `No active route` | DEFERRED |
| [S-C-22](#s-c-22) | Add income/expense transaction | `No active route` | DEFERRED |
| [S-C-23](#s-c-23) | Bill payments categories | `No active route` | DEFERRED |
| [S-C-24](#s-c-24) | Bill payment transaction | `No active route` | DEFERRED |
| [S-C-25](#s-c-25) | Grocery voice/image recognition | `No active route` | DEFERRED |
| [S-C-26](#s-c-26) | Customer notifications | `/common/notifications while CUSTOMER` | SOURCE |
| [S-C-27](#s-c-27) | Customer profile | `/customer/profile` | SOURCE |
| [S-C-28](#s-c-28) | Saved addresses | `/customer/addresses` | SOURCE |
| [S-C-29](#s-c-29) | Address add/edit | `/customer/addresses/new; /customer/addresses/:id/edit` | SOURCE |
| [S-C-30](#s-c-30) | Payment methods manager | `No active route` | DEFERRED |
| [S-C-31](#s-c-31) | Invite and earn | `No active route` | DEFERRED |
| [S-C-32](#s-c-32) | Customer reports and insights | `No active route` | DEFERRED |
| [S-C-33](#s-c-33) | Customer app settings | `/account/settings; /common/settings for auth session controls` | SOURCE |
| [S-C-34](#s-c-34) | Customer Help/FAQ | `/account/help` | SOURCE |
| [S-C-35](#s-c-35) | Write/read review | `No active route` | DEFERRED |
| [S-C-36](#s-c-36) | Edit profile | `/account/profile/edit` | SOURCE |
| [S-C-37](#s-c-37) | Favorites | `/customer/favorites` | SOURCE |
| [S-C-38](#s-c-38) | Link Vendor account prompt | `Customer home → Link vendor accounts` | SOURCE |
### Admin — 19 entries

| ID | Screen | Navigation | Source disposition |
|---|---|---|---|
| [S-A-01](#s-a-01) | Admin login / TOTP enrollment and verify | `/login → /totp → /` | SOURCE |
| [S-A-02](#s-a-02) | Admin dashboard | `/dashboard` | SOURCE |
| [S-A-03](#s-a-03) | KYC queue | `/kyc` | SOURCE |
| [S-A-04](#s-a-04) | KYC case / document viewer / decision | `/kyc/:id; BFF private-document route` | SOURCE |
| [S-A-05](#s-a-05) | Vendor management list | `/vendors` | SOURCE |
| [S-A-06](#s-a-06) | Vendor management detail | `/vendors/:id` | SOURCE |
| [S-A-07](#s-a-07) | Customer management list/detail | `/customers; /customers/:id` | SOURCE |
| [S-A-08](#s-a-08) | Categories | `/categories` | SOURCE |
| [S-A-09](#s-a-09) | Plans catalog editor | `/plans` | SOURCE |
| [S-A-10](#s-a-10) | Vendor plan assignment / extension / history | `/plans/vendors/:id` | SOURCE |
| [S-A-11](#s-a-11) | Banners and coupons | `No active route` | DEFERRED |
| [S-A-14](#s-a-14) | Broadcast marketing notifications | `No active route` | DEFERRED |
| [S-A-15](#s-a-15) | Review moderation | `No active route` | DEFERRED |
| [S-A-12](#s-a-12) | CMS / FAQ / legal versions | `/cms` | SOURCE |
| [S-A-13](#s-a-13) | App configuration / flags | `/config` | SOURCE |
| [S-A-16](#s-a-16) | Audit log viewer | `/audit-logs` | SOURCE |
| [S-A-17](#s-a-17) | Admin account management | `/admins` | SOURCE |
| [S-A-18](#s-a-18) | Privacy requests / holds / exports | `/privacy` | SOURCE |
| [S-A-19](#s-a-19) | Platform CSV export | `/reports` | SOURCE |
### Additional concrete routes, dialogs and sections — 10 entries

| ID | Screen | Navigation | Source disposition |
|---|---|---|---|
| [X-COM-01](#x-com-01) | Auth session settings | `/common/settings` | SOURCE |
| [X-V-01](#x-v-01) | Vendor recurring list/detail/request approval | `/vendor/subscriptions; /vendor/customers/subscriptions/:id` | SOURCE |
| [X-V-02](#x-v-02) | Vendor payment UPI publication | `Khata/payment details editor` | SOURCE |
| [X-V-03](#x-v-03) | Document masking / preview | `Onboarding upload → MaskDocument dialog / attachment preview` | SOURCE |
| [X-V-04](#x-v-04) | Dashboard product/customer filtered lists | `/vendor/dashboard-milk; /vendor/dashboard-customers; /vendor/dashboard-orders` | SOURCE |
| [X-COM-02](#x-com-02) | About application | `/account/about` | SOURCE |
| [X-A-01](#x-a-01) | Admin workspace / permission menu | `/` | SOURCE |
| [X-A-02](#x-a-02) | Admin authentication redirect/expired state | `BFF /auth/* redirect states` | SOURCE |
| [X-A-03](#x-a-03) | Management mutation retry | `/management/retry` | SOURCE |
| [X-A-04](#x-a-04) | Plan mutation retry | `/plans/retry` | SOURCE |

## Per-screen inspection records

<a id="s-com-01"></a>

### S-COM-01 — Startup / splash

| Aspect | Inspection result |
|---|---|
| Purpose | Restore app environment, config, encrypted storage and session. |
| Navigation | Launch → /splash |
| Fields and validation | No user form; flavor/API URL and app version validated; secure-store failures fail closed. |
| Buttons and actions | Load config, refresh session, route to login/role/onboarding/home; recovery Retry/Logout only after restoration failure. |
| API calls | GET /config; auth refresh/me on startup |
| Database/local operations | Read app_config, sessions/users. Encrypted local storage initialization. |
| Authentication/authorization | Public config, then live session; update gate precedes role routes. |
| Expected behavior | Resolve server session and force-update before exposing account screens. |
| Actual behavior / limits | Implementation path exists as described; exact runtime coverage is limited to the evidence listed below. |
| Loading, empty, success, error | No independent data-mutation success/empty state. Parent/session/config fetch can still load/fail. Navigation/disabled actions must be distinguished from a backend result. |
| Verification status | SOURCE; relevant evidence M-core; M-auth; M-router; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/core/config/config_pages.dart](apps/mobile/lib/core/config/config_pages.dart); [apps/api/src/modules/content/app-config.ts](apps/api/src/modules/content/app-config.ts) |

<a id="s-com-02"></a>

### S-COM-02 — Retired language selection

| Aspect | Inspection result |
|---|---|
| Purpose | Original language choice removed. |
| Navigation | No current route |
| Fields and validation | N/A |
| Buttons and actions | N/A |
| API calls | POST /auth/otp/send, /auth/otp/verify, /auth/refresh, /auth/logout; GET /me; POST /me/roles; PUT /me/active-role |
| Database/local operations | users/user_roles, consents, auth_abuse_state, devices, sessions. Server derives identity; refresh rotation/revocation. |
| Authentication/authorization | OTP public; role/session actions authenticated; current account status rechecked. |
| Expected behavior | English-only delivery. |
| Actual behavior / limits | No language selector; deliberate ADR-023 change. |
| Loading, empty, success, error | No implemented screen or current API/data lifecycle; loading/empty/success/error therefore NOT_APPLICABLE. Generic error/placeholder or an original mockup is not this screen. |
| Verification status | REMOVED; relevant evidence M-auth; M-router; N-sessions; J01; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/auth/auth_pages.dart](apps/mobile/lib/features/auth/auth_pages.dart); [apps/api/src/modules/auth/sessions.controller.ts](apps/api/src/modules/auth/sessions.controller.ts) |

<a id="s-com-03"></a>

### S-COM-03 — Mobile login / registration

| Aspect | Inspection result |
|---|---|
| Purpose | Request verification for shared Vendor/Customer identity. |
| Navigation | /login |
| Fields and validation | 10-digit Indian mobile [6–9] + 9 digits; +91 prefix; explicit consent; configured legal text/versions. |
| Buttons and actions | Send SMS, Continue with WhatsApp, Terms/Privacy, expand legal/trust text. |
| API calls | POST /auth/otp/send, /auth/otp/verify, /auth/refresh, /auth/logout; GET /me; POST /me/roles; PUT /me/active-role |
| Database/local operations | users/user_roles, consents, auth_abuse_state, devices, sessions. Server derives identity; refresh rotation/revocation. |
| Authentication/authorization | OTP public; role/session actions authenticated; current account status rechecked. |
| Expected behavior | Valid request produces six-digit challenge and navigates to OTP. |
| Actual behavior / limits | SMS path backed by implementation/captured-provider tests; WhatsApp always unavailable (AUD-07). Consent version integrity AUD-12. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-auth; M-router; N-sessions; J01; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/auth/auth_pages.dart](apps/mobile/lib/features/auth/auth_pages.dart); [apps/api/src/modules/auth/sessions.controller.ts](apps/api/src/modules/auth/sessions.controller.ts) |
| Specific overrides / notes | DTO/source: auth/otp.controller.ts and sessions.controller.ts; phone/profile ownership never derived from a free-form vendor ID. |

<a id="s-com-04"></a>

### S-COM-04 — OTP

| Aspect | Inspection result |
|---|---|
| Purpose | Complete shared account authentication. |
| Navigation | /otp |
| Fields and validation | Six numeric digits; 30-second resend; 5-minute challenge; send/attempt rate limits enforced server-side. |
| Buttons and actions | Verify, resend, change number. |
| API calls | POST /auth/otp/send, /auth/otp/verify, /auth/refresh, /auth/logout; GET /me; POST /me/roles; PUT /me/active-role |
| Database/local operations | users/user_roles, consents, auth_abuse_state, devices, sessions. Server derives identity; refresh rotation/revocation. |
| Authentication/authorization | OTP public; role/session actions authenticated; current account status rechecked. |
| Expected behavior | Consume once; create/retrieve identity and issue session. |
| Actual behavior / limits | M-auth/N-sessions and J01 test captured OTP; real SMS/WhatsApp/autofill/handset NOT_RUN. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-auth; M-router; N-sessions; J01; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/auth/auth_pages.dart](apps/mobile/lib/features/auth/auth_pages.dart); [apps/api/src/modules/auth/sessions.controller.ts](apps/api/src/modules/auth/sessions.controller.ts) |

<a id="s-com-05"></a>

### S-COM-05 — Choose role / switch role

| Aspect | Inspection result |
|---|---|
| Purpose | Choose held or newly added Customer/Vendor role. |
| Navigation | /role; /common/switch-role |
| Fields and validation | CUSTOMER/VENDOR enum; signed-in identity; held role checked when selecting. |
| Buttons and actions | Select role; confirm cross-role notification; cancel pending link. |
| API calls | POST /auth/otp/send, /auth/otp/verify, /auth/refresh, /auth/logout; GET /me; POST /me/roles; PUT /me/active-role |
| Database/local operations | users/user_roles, consents, auth_abuse_state, devices, sessions. Server derives identity; refresh rotation/revocation. |
| Authentication/authorization | OTP public; role/session actions authenticated; current account status rechecked. |
| Expected behavior | Same identity routes to correct role; no relogin or privilege inference. |
| Actual behavior / limits | Router/widget and native session tests; role write tested in J01; all native navigation permutations NOT_RUN. |
| Loading, empty, success, error | No independent data-mutation success/empty state. Parent/session/config fetch can still load/fail. Navigation/disabled actions must be distinguished from a backend result. |
| Verification status | SOURCE; relevant evidence M-auth; M-router; N-sessions; J01; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/auth/auth_pages.dart](apps/mobile/lib/features/auth/auth_pages.dart); [apps/api/src/modules/auth/sessions.controller.ts](apps/api/src/modules/auth/sessions.controller.ts) |

<a id="s-com-06"></a>

### S-COM-06 — Force update

| Aspect | Inspection result |
|---|---|
| Purpose | Block unsupported app versions. |
| Navigation | ConfigGate over /common/update |
| Fields and validation | Version syntax and API minVersionAndroid; allowlisted config. |
| Buttons and actions | Update opens store; Retry reloads config. |
| API calls | GET /config; auth refresh/me on startup |
| Database/local operations | Read app_config, sessions/users. Encrypted local storage initialization. |
| Authentication/authorization | Public config, then live session; update gate precedes role routes. |
| Expected behavior | Cannot Back/deep-link around required update. |
| Actual behavior / limits | Actual ConfigGate provides actions; route placeholder alone is not the implementation. Native store launch NOT_RUN. |
| Loading, empty, success, error | No independent data-mutation success/empty state. Parent/session/config fetch can still load/fail. Navigation/disabled actions must be distinguished from a backend result. |
| Verification status | SOURCE; relevant evidence M-core; M-auth; M-router; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/core/config/config_pages.dart](apps/mobile/lib/core/config/config_pages.dart); [apps/api/src/modules/content/app-config.ts](apps/api/src/modules/content/app-config.ts) |

<a id="s-com-07"></a>

### S-COM-07 — Maintenance / no service

| Aspect | Inspection result |
|---|---|
| Purpose | Communicate configured platform outage. |
| Navigation | No dedicated implemented maintenance route |
| Fields and validation | API stores flags but no concrete maintenance flag consumer located. |
| Buttons and actions | Generic config/network recovery exists, not a complete maintenance workflow. |
| API calls | GET /config; auth refresh/me on startup |
| Database/local operations | Read app_config, sessions/users. Encrypted local storage initialization. |
| Authentication/authorization | Public config, then live session; update gate precedes role routes. |
| Expected behavior | API-configured maintenance message should be distinct from connection failure. |
| Actual behavior / limits | SOURCE GAP AUD-13: flags are persisted/read, but no mobile feature/maintenance consumer found. Generic configUnavailable is not configured maintenance. |
| Loading, empty, success, error | No implemented screen or current API/data lifecycle; loading/empty/success/error therefore NOT_APPLICABLE. Generic error/placeholder or an original mockup is not this screen. |
| Verification status | GAP; relevant evidence M-core; M-auth; M-router; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/core/config/config_pages.dart](apps/mobile/lib/core/config/config_pages.dart); [apps/api/src/modules/content/app-config.ts](apps/api/src/modules/content/app-config.ts) |

<a id="s-com-08"></a>

### S-COM-08 — Legal document / FAQ entry

| Aspect | Inspection result |
|---|---|
| Purpose | Read published legal/FAQ content. |
| Navigation | /common/legal; /account/legal/:type; /account/help |
| Fields and validation | TERMS/PRIVACY and version; FAQ topic and bounded page offset. |
| Buttons and actions | Switch Terms/Privacy; expand FAQ; reload/paginate. |
| API calls | Public FAQ/legal endpoints under /content; see exact controller suffix inventory |
| Database/local operations | Read published app_config CMS FAQ/legal versions; bounded encrypted FAQ cache; no ticket data. |
| Authentication/authorization | Public published legal/FAQ; signed-in route where reached; no private account access through CMS. |
| Expected behavior | Render published text without executing HTML and retain legal version context. |
| Actual behavior / limits | Implementation path exists as described; exact runtime coverage is limited to the evidence listed below. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-help; M-profile; N-content; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/help/help_page.dart](apps/mobile/lib/features/help/help_page.dart); [apps/api/src/modules/content/content.controller.ts](apps/api/src/modules/content/content.controller.ts) |

<a id="s-com-09"></a>

### S-COM-09 — Notification permission explanation

| Aspect | Inspection result |
|---|---|
| Purpose | Ask for optional Android notification permission after explanation. |
| Navigation | Notifications → Enable → confirmation dialog |
| Fields and validation | Current account/device; user opt-in and platform permission result. |
| Buttons and actions | Explain/continue/cancel; native permission; enable device registration. |
| API calls | GET/DELETE /notifications; POST /notifications/read; GET/PUT /me/notification-prefs; PUT /me/devices/current |
| Database/local operations | notifications/read/clear timestamps/preferences/devices; notification_pushes/outbox worker; no financial posting. |
| Authentication/authorization | Owned user/held role; role-switch confirmation, current session/device; server category/preference checks. |
| Expected behavior | No silent permission grant; logout prevents private account pushes. |
| Actual behavior / limits | Widget/native API checks exist; real OS prompt and provider receipt NOT_RUN. |
| Loading, empty, success, error | No independent data-mutation success/empty state. Parent/session/config fetch can still load/fail. Navigation/disabled actions must be distinguished from a backend result. |
| Verification status | SOURCE; relevant evidence M-notifications; N-notifications; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/notifications/notifications_page.dart](apps/mobile/lib/features/notifications/notifications_page.dart); [apps/api/src/modules/notifications/notifications.controller.ts](apps/api/src/modules/notifications/notifications.controller.ts) |

<a id="s-com-10"></a>

### S-COM-10 — Account deletion

| Aspect | Inspection result |
|---|---|
| Purpose | Deactivate entire dual-role account after fresh OTP. |
| Navigation | /account/delete |
| Fields and validation | Fresh six-digit purpose-bound OTP; receivable acknowledgement; exact current session; idempotency key. |
| Buttons and actions | Preview consequences, request OTP, confirm, cancel. |
| API calls | GET /me/deletion; POST /me/deletion/otp; POST /me/deletion |
| Database/local operations | account_deletions, user deactivation, sessions/device revocation, vendor suspension/audit; worker later erases personal files/data. |
| Authentication/authorization | Fresh purpose-bound OTP and current account/session; outstanding receivable acknowledgement; affects both roles. |
| Expected behavior | Deactivate/revoke immediately; worker later erases personal data under holds/retention. |
| Actual behavior / limits | Widget source/tests; existing native suite guard blocked on audit DB name. No destructive existing-account action run; source and selected underlying checks only. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-privacy; N-account-deletion; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/privacy/account_deletion.dart](apps/mobile/lib/features/privacy/account_deletion.dart); [apps/api/src/modules/privacy/account-deletion.controller.ts](apps/api/src/modules/privacy/account-deletion.controller.ts) |

<a id="s-v-01"></a>

### S-V-01 — Business category

| Aspect | Inspection result |
|---|---|
| Purpose | Create Vendor profile in enabled supply category. |
| Navigation | Vendor selected → /vendor/onboarding/category |
| Fields and validation | Enabled SUPPLY category UUID; MILK prioritized; cannot use unavailable category. |
| Buttons and actions | Select category, save/continue. |
| API calls | GET /vendor/onboarding/categories, /vendor/onboarding; POST /vendor/onboarding/category; PUT /vendor/onboarding/business; POST/GET /vendor/kyc; POST /media |
| Database/local operations | vendors/settings; vendor_kyc revisions; media_files/private files; audit; kyc_notices/notifications on decision. |
| Authentication/authorization | Active held VENDOR; owner-only media; category enabled; review does not grant plan/discovery. |
| Expected behavior | Persist vendor/settings and move to business form. |
| Actual behavior / limits | J03 actual HTTP/DB transition; M-onboarding presentation assertions; no live handset registration. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-onboarding; N-vendors; N-kyc; J03/J04; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/onboarding/onboarding_pages.dart](apps/mobile/lib/features/onboarding/onboarding_pages.dart); [apps/api/src/modules/vendors/vendors.controller.ts](apps/api/src/modules/vendors/vendors.controller.ts) |

<a id="s-v-02"></a>

### S-V-02 — Business information

| Aspect | Inspection result |
|---|---|
| Purpose | Save business identity, address/location and optional photo. |
| Navigation | /vendor/onboarding/business |
| Fields and validation | Name 2–80; address 5–200; city/state 1–120; six-digit pincode; lat ±90/lng ±180; optional GSTIN; owned photo ≤5 MB JPG/PNG/PDF. |
| Buttons and actions | Use GPS/manual coordinates; upload/replace/preview photo; Save & Continue. |
| API calls | GET /vendor/onboarding/categories, /vendor/onboarding; POST /vendor/onboarding/category; PUT /vendor/onboarding/business; POST/GET /vendor/kyc; POST /media |
| Database/local operations | vendors/settings; vendor_kyc revisions; media_files/private files; audit; kyc_notices/notifications on decision. |
| Authentication/authorization | Active held VENDOR; owner-only media; category enabled; review does not grant plan/discovery. |
| Expected behavior | Server step 3 and resumable draft without fake verification. |
| Actual behavior / limits | J03 actual business submit; photo/GPS native behavior only source/widget evidence. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-onboarding; N-vendors; N-kyc; J03/J04; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/onboarding/onboarding_pages.dart](apps/mobile/lib/features/onboarding/onboarding_pages.dart); [apps/api/src/modules/vendors/vendors.controller.ts](apps/api/src/modules/vendors/vendors.controller.ts) |

<a id="s-v-03"></a>

### S-V-03 — KYC and bank details

| Aspect | Inspection result |
|---|---|
| Purpose | Submit masked-document evidence and bank details. |
| Navigation | /vendor/onboarding/kyc |
| Fields and validation | 3 distinct owned READY KYC media UUIDs; PAN regex; holder/bank 2–120 nonblank; account 9–18 digits and confirmation equal; IFSC regex; optional UPI. |
| Buttons and actions | Mask/preview/replace; submit; resume/retry draft. |
| API calls | GET /vendor/onboarding/categories, /vendor/onboarding; POST /vendor/onboarding/category; PUT /vendor/onboarding/business; POST/GET /vendor/kyc; POST /media |
| Database/local operations | vendors/settings; vendor_kyc revisions; media_files/private files; audit; kyc_notices/notifications on decision. |
| Authentication/authorization | Active held VENDOR; owner-only media; category enabled; review does not grant plan/discovery. |
| Expected behavior | Append encrypted KYC revision and MANUAL_REVIEW, move to step 4. |
| Actual behavior / limits | J04 manual test-environment journey; AUD-01 blocks staging/production; provider checks NOT_RUN. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-onboarding; N-vendors; N-kyc; J03/J04; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/onboarding/onboarding_pages.dart](apps/mobile/lib/features/onboarding/onboarding_pages.dart); [apps/api/src/modules/vendors/vendors.controller.ts](apps/api/src/modules/vendors/vendors.controller.ts) |
| Specific overrides / notes | Sensitive-screen native FLAG_SECURE and physical document masking acceptance NOT_RUN. |

<a id="s-v-04"></a>

### S-V-04 — Verification status

| Aspect | Inspection result |
|---|---|
| Purpose | Show pending/verified/rejected result and recovery path. |
| Navigation | /vendor/onboarding/status; Dashboard status link |
| Fields and validation | Latest owned submission/reason; backend status, not client-generated badge. |
| Buttons and actions | Refresh, return home, revise rejected submission. |
| API calls | GET /vendor/onboarding/categories, /vendor/onboarding; POST /vendor/onboarding/category; PUT /vendor/onboarding/business; POST/GET /vendor/kyc; POST /media |
| Database/local operations | vendors/settings; vendor_kyc revisions; media_files/private files; audit; kyc_notices/notifications on decision. |
| Authentication/authorization | Active held VENDOR; owner-only media; category enabled; review does not grant plan/discovery. |
| Expected behavior | Pending is expected until authorized Admin decision; reject permits correction/retry. |
| Actual behavior / limits | J04 rejection → resubmit → approval and vendor state readback; pending dashboard is not active plan/discovery. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-onboarding; N-vendors; N-kyc; J03/J04; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/onboarding/onboarding_pages.dart](apps/mobile/lib/features/onboarding/onboarding_pages.dart); [apps/api/src/modules/vendors/vendors.controller.ts](apps/api/src/modules/vendors/vendors.controller.ts) |

<a id="s-v-05"></a>

### S-V-05 — Vendor dashboard

| Aspect | Inspection result |
|---|---|
| Purpose | Daily metrics and operational entry points. |
| Navigation | /vendor/home |
| Fields and validation | Today/custom valid IST date; financial values use exact strings. |
| Buttons and actions | Date picker; metric links; add product/orders/customers/reports; notifications/settings. |
| API calls | GET /vendor/dashboard; GET /vendor/plan; scoped product/customer/order destinations |
| Database/local operations | Read orders/sales/products/vendor_customers/vendor identity and audited plan state; no business mutation for dashboard. |
| Authentication/authorization | Active VENDOR, owned vendor not suspended; basic dashboard allowed before plan assignment. |
| Expected behavior | Selected-date count/sales views with current stock/customer totals. |
| Actual behavior / limits | M-dashboard/N-vendor-dashboard passed; recorded sales not platform funds or automatic plan activation. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-dashboard; N-vendor-dashboard; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/dashboard/dashboard_page.dart](apps/mobile/lib/features/dashboard/dashboard_page.dart); [apps/api/src/modules/dashboard/vendor-dashboard.controller.ts](apps/api/src/modules/dashboard/vendor-dashboard.controller.ts) |

<a id="s-v-06"></a>

### S-V-06 — Products list

| Aspect | Inspection result |
|---|---|
| Purpose | Find and operate owned catalog. |
| Navigation | /vendor/products |
| Fields and validation | Search ≤120; product-type filter; backend page bounds. |
| Buttons and actions | Search/filter/more/refresh; add/edit/stock/delete; image preview. |
| API calls | GET/POST /vendor/products; GET/PATCH/DELETE /vendor/products/:id; GET /vendor/products/options; POST /vendor/products/:id/stock-adjustments; media upload/content |
| Database/local operations | products, media_files, stock_movements, product_subscription_links and idempotency keys; soft delete retains history. |
| Authentication/authorization | Active owned VENDOR; STOCK_MANAGEMENT for positive initial stock/changes; subscription deletion guards. |
| Expected behavior | Only owned undeleted catalog and valid actions. |
| Actual behavior / limits | M-products/N-catalog; lower-tier stock dead end AUD-05 and alert consumer AUD-04. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-products; N-catalog; J05/J06/J09; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/products/products_page.dart](apps/mobile/lib/features/products/products_page.dart); [apps/api/src/modules/catalog/catalog.controller.ts](apps/api/src/modules/catalog/catalog.controller.ts) |

<a id="s-v-07"></a>

### S-V-07 — Add/edit product

| Aspect | Inspection result |
|---|---|
| Purpose | Maintain product attributes and prices. |
| Navigation | Products → ProductEditor modal; /vendor/products/new wrapper |
| Fields and validation | Name/type; allowed milk type; decimal unit/type; selling/subscription paise ≥0 and subscription ≤selling; integer stock ≥0 and MOQ ≥1; image/description/active. |
| Buttons and actions | Upload image, save, cancel, edit/delete/adjust where available. |
| API calls | GET/POST /vendor/products; GET/PATCH/DELETE /vendor/products/:id; GET /vendor/products/options; POST /vendor/products/:id/stock-adjustments; media upload/content |
| Database/local operations | products, media_files, stock_movements, product_subscription_links and idempotency keys; soft delete retains history. |
| Authentication/authorization | Active owned VENDOR; STOCK_MANAGEMENT for positive initial stock/changes; subscription deletion guards. |
| Expected behavior | Persist validated product and return to list with unchanged history. |
| Actual behavior / limits | M-products/N-catalog; nonzero initial stock denied to BASIC/STANDARD (AUD-05). |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-products; N-catalog; J05/J06/J09; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/products/products_page.dart](apps/mobile/lib/features/products/products_page.dart); [apps/api/src/modules/catalog/catalog.controller.ts](apps/api/src/modules/catalog/catalog.controller.ts) |

<a id="s-v-08"></a>

### S-V-08 — Vendor orders list

| Aspect | Inspection result |
|---|---|
| Purpose | Find current/history orders. |
| Navigation | /vendor/orders; /vendor/dashboard-orders?filter=&date= |
| Fields and validation | Status/date; customer-name/order-number search; page bounds. |
| Buttons and actions | Filter/date/search/more/refresh; view order; deliveries entry. |
| API calls | GET /vendor/orders, /vendor/orders/:id; POST /vendor/orders/:id/transitions; GET /vendor/deliveries |
| Database/local operations | orders/items/status_events/order_requests; DELIVERED atomically changes stock, ledger, optional receipt and notices. |
| Authentication/authorization | Active owned VENDOR, not suspended; current version/state and plan operations; expiry exceptions retain completion. |
| Expected behavior | Date/filter links preserve selected intent; own order summary. |
| Actual behavior / limits | N-orders/M-orders covered; list omits some OG customer/address fields present in detail. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-orders; M-deliveries; N-orders; N-deliveries; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/orders/orders_pages.dart](apps/mobile/lib/features/orders/orders_pages.dart); [apps/api/src/modules/orders/orders.controller.ts](apps/api/src/modules/orders/orders.controller.ts) |

<a id="s-v-09"></a>

### S-V-09 — Vendor order detail

| Aspect | Inspection result |
|---|---|
| Purpose | Review and fulfil an order. |
| Navigation | /vendor/orders/:id |
| Fields and validation | Owned UUID; exact version; allowed status graph; collection required at DELIVERED. |
| Buttons and actions | Call; accept/reject; mark preparing/start; fail; mark delivered with collected/method/amount. |
| API calls | GET /vendor/orders, /vendor/orders/:id; POST /vendor/orders/:id/transitions; GET /vendor/deliveries |
| Database/local operations | orders/items/status_events/order_requests; DELIVERED atomically changes stock, ledger, optional receipt and notices. |
| Authentication/authorization | Active owned VENDOR, not suspended; current version/state and plan operations; expiry exceptions retain completion. |
| Expected behavior | Transactional state, stock, ledger, receipt, timeline and notice synchronize. |
| Actual behavior / limits | UAT actual delivery/claim/ledger readback passed on restricted test role; existing local configured role still AUD-02. No physical delivery performed. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-orders; M-deliveries; N-orders; N-deliveries; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/orders/orders_pages.dart](apps/mobile/lib/features/orders/orders_pages.dart); [apps/api/src/modules/orders/orders.controller.ts](apps/api/src/modules/orders/orders.controller.ts) |

<a id="s-v-10"></a>

### S-V-10 — Reject/fail/collection sheets

| Aspect | Inspection result |
|---|---|
| Purpose | Validate status-transition inputs. |
| Navigation | Order or delivery detail → modal/bottom sheet |
| Fields and validation | Reject enum; OTHER explanatory text 5–200; failure reason; collected boolean and positive exact amount/method if collected. |
| Buttons and actions | Confirm/cancel rejection/failure; record collected/not collected. |
| API calls | GET /vendor/orders, /vendor/orders/:id; POST /vendor/orders/:id/transitions; GET /vendor/deliveries |
| Database/local operations | orders/items/status_events/order_requests; DELIVERED atomically changes stock, ledger, optional receipt and notices. |
| Authentication/authorization | Active owned VENDOR, not suspended; current version/state and plan operations; expiry exceptions retain completion. |
| Expected behavior | Reject invalid inputs, preserve key on ambiguous retry, no partial stock/ledger effects. |
| Actual behavior / limits | M-orders/N-orders/N-deliveries; UAT tests collected=false path; all individual input combinations see existing assertions. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-orders; M-deliveries; N-orders; N-deliveries; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/orders/orders_pages.dart](apps/mobile/lib/features/orders/orders_pages.dart); [apps/api/src/modules/orders/orders.controller.ts](apps/api/src/modules/orders/orders.controller.ts) |

<a id="s-v-11"></a>

### S-V-11 — Quick Sale / POS

| Aspect | Inspection result |
|---|---|
| Purpose | Complete walk-in or linked-customer sale. |
| Navigation | /vendor/sales |
| Fields and validation | Owned active products/packs; editable exact rate; paid ≤ total; walk-in must be fully paid; customer active/owned; method Cash/UPI/Other. |
| Buttons and actions | Choose mode/customer/products; +/-/rate/remove; paid switch/amount; complete/new sale; retry queue. |
| API calls | GET/POST /vendor/sales; GET /vendor/sales/:id; product/customer lookup |
| Database/local operations | sales/sale_items, stock movements; linked debit/paid credit; encrypted request queue; no ordinary order creation. |
| Authentication/authorization | Owned VENDOR + QUICK_SALE active entitlement; current products/customer; safe ledger privileges. |
| Expected behavior | Sale/items, stock and linked debit/credit commit atomically. |
| Actual behavior / limits | M-sales/N-sales passed; lower-tier stock AUD-05, local runtime grant AUD-02. Normal order Add Order not implemented by this screen. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-sales; N-sales; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/sales/sales_page.dart](apps/mobile/lib/features/sales/sales_page.dart); [apps/api/src/modules/sales/sales.controller.ts](apps/api/src/modules/sales/sales.controller.ts) |

<a id="s-v-12"></a>

### S-V-12 — Customers list

| Aspect | Inspection result |
|---|---|
| Purpose | Manage commercial customer relationships. |
| Navigation | /vendor/customers |
| Fields and validation | Search name/mobile ≤120; All/Active/Inactive/Subscription; full snapshot/paging. |
| Buttons and actions | Add/view/search/filter/more; subscription/settings shortcut. |
| API calls | GET/POST /vendor/customers; GET/PATCH /vendor/customers/:id; no Vendor POST /orders |
| Database/local operations | vendor_customers and request replay; atomic active-customer cap; account linkage is separate. |
| Authentication/authorization | Active owned VENDOR; plan growth cap, linked phone immutable; foreign IDs hidden. |
| Expected behavior | Owned customer list, active count/cap and accepted linkage status. |
| Actual behavior / limits | M-customers and native cases cover capacity/link isolation; one catalog seed assumption failed in initial run, separately triaged. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-customers; N-customers; J06; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/customers/customers_page.dart](apps/mobile/lib/features/customers/customers_page.dart); [apps/api/src/modules/customers/customers.controller.ts](apps/api/src/modules/customers/customers.controller.ts) |

<a id="s-v-13"></a>

### S-V-13 — Add/edit customer

| Aspect | Inspection result |
|---|---|
| Purpose | Create offline record or edit contact/status. |
| Navigation | /vendor/customers/new; /vendor/customers/:id/edit |
| Fields and validation | Name 1–120; Indian mobile; optional valid email ≤254; address ≤500; external payment enum; active cap; linked mobile immutable. |
| Buttons and actions | Save/cancel; optional new customer from recurring form. |
| API calls | GET/POST /vendor/customers; GET/PATCH /vendor/customers/:id; no Vendor POST /orders |
| Database/local operations | vendor_customers and request replay; atomic active-customer cap; account linkage is separate. |
| Authentication/authorization | Active owned VENDOR; plan growth cap, linked phone immutable; foreign IDs hidden. |
| Expected behavior | Persist vendor-owned record without creating/logging in a mobile user. |
| Actual behavior / limits | J06 actual creation/link acceptance; M-customers input checks; no auto-merge. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-customers; N-customers; J06; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/customers/customers_page.dart](apps/mobile/lib/features/customers/customers_page.dart); [apps/api/src/modules/customers/customers.controller.ts](apps/api/src/modules/customers/customers.controller.ts) |

<a id="s-v-14"></a>

### S-V-14 — Customer detail

| Aspect | Inspection result |
|---|---|
| Purpose | Contact, activity and on-behalf ordering hub. |
| Navigation | /vendor/customers/:id |
| Fields and validation | Owned record ID and allowed active/inactive toggle; required activity aggregates absent. |
| Buttons and actions | Call/edit/deactivate/reactivate; Add Order disabled; Order History/Current Subscription/Payments expand unavailability text. |
| API calls | GET/POST /vendor/customers; GET/PATCH /vendor/customers/:id; no Vendor POST /orders |
| Database/local operations | vendor_customers and request replay; atomic active-customer cap; account linkage is separate. |
| Authentication/authorization | Active owned VENDOR; plan growth cap, linked phone immutable; foreign IDs hidden. |
| Expected behavior | Working totals/subscription summary/activity and Add Order. |
| Actual behavior / limits | BROKEN/INCOMPLETE AUD-03: no Vendor order-placement API, aggregate/detail integration or working activity tabs. Existing contact/edit actions do not satisfy the full screen. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | GAP; relevant evidence M-customers; N-customers; J06; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/customers/customers_page.dart](apps/mobile/lib/features/customers/customers_page.dart); [apps/api/src/modules/customers/customers.controller.ts](apps/api/src/modules/customers/customers.controller.ts) |

<a id="s-v-15"></a>

### S-V-15 — Create/edit recurring subscription

| Aspect | Inspection result |
|---|---|
| Purpose | Configure regular supply for existing/new customer. |
| Navigation | /vendor/subscriptions → editor; customer-specific recurring detail → edit |
| Fields and validation | Customer XOR newCustomer; product/packs≥1; weekdays unique 1–7; start/end; actual time slot; payment preference Cash/UPI/Wallet external; version. |
| Buttons and actions | Choose/add customer, product/schedule, save/cancel; estimate. |
| API calls | GET/POST /vendor/subscriptions; GET/PATCH /vendor/subscriptions/:id; POST :id/approve,reject,pause,resume,skip,cancel; subscription-settings routes |
| Database/local operations | subscriptions/revisions/pauses/skips/requests and customer/product refs; worker outbox/job scheduling; settings/holiday/order snapshots. |
| Authentication/authorization | VENDOR ownership; SUBSCRIPTIONS entitlement on creation/eligible edits, AUTO_ACCEPT separately; version/cutoff. |
| Expected behavior | Vendor-created ACTIVE schedule, references and durable generation work. |
| Actual behavior / limits | M-subscriptions/N-subscriptions; no product MOQ comparison (AUD-10); configured monthly total is an estimate. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-subscriptions; N-subscriptions; N-subscription-settings; N-subscription-generation; J07/J08; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/subscriptions/vendor_subscriptions_pages.dart](apps/mobile/lib/features/subscriptions/vendor_subscriptions_pages.dart); [apps/api/src/modules/subscriptions/subscriptions.controller.ts](apps/api/src/modules/subscriptions/subscriptions.controller.ts) |

<a id="s-v-16"></a>

### S-V-16 — Delivery list and detail

| Aspect | Inspection result |
|---|---|
| Purpose | Operate dated fulfilment queue. |
| Navigation | /vendor/deliveries |
| Fields and validation | Date/status; owned versioned actions; pending means ACCEPTED. |
| Buttons and actions | Date/filter, call, start/preparing/deliver/fail; open detail; retry pending sync. |
| API calls | GET /vendor/deliveries; POST /vendor/orders/:id/transitions; background retries use same authorized endpoint |
| Database/local operations | Read orders/items/customer snapshots; delivery updates status, financial records and local encrypted queue; FIFO/conflicts. |
| Authentication/authorization | VENDOR ownership/state/version, plan and ledger privilege checks; native shared session lease. |
| Expected behavior | Correct counts, status changes and collection posting; no driver GPS. |
| Actual behavior / limits | M-deliveries/N-deliveries and UAT cover API effects; background OS/device execution not re-run. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-deliveries; N-deliveries; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/deliveries/deliveries_pages.dart](apps/mobile/lib/features/deliveries/deliveries_pages.dart); [apps/api/src/modules/orders/orders.controller.ts](apps/api/src/modules/orders/orders.controller.ts) |

<a id="s-v-17"></a>

### S-V-17 — Vendor reports

| Aspect | Inspection result |
|---|---|
| Purpose | Read financial/operational summaries and exports. |
| Navigation | /vendor/reports; optional initial date |
| Fields and validation | from/to paired valid dates ≤366 days; daily/product pagination; exact money and current-due semantics. |
| Buttons and actions | Today/week/month/custom; load tables; next/previous; export/download/share. |
| API calls | GET /vendor/reports/summary,sales-daily,products; POST /vendor/reports/exports; GET /vendor/reports/exports/:id and :id/download |
| Database/local operations | Read exact SQL order/POS/ledger sources; report_exports snapshot/content/expiry and audit on export. |
| Authentication/authorization | Owned VENDOR; basic history/summary versus ADVANCED_REPORTS tables/export; ownership rechecked on download. |
| Expected behavior | Delivered-order + POS sales and correct receipts, not platform revenue. |
| Actual behavior / limits | M-reports/N-reports/N-report-exports/UAT; native share sheet NOT_RUN; no PDF/chart polish requirement. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-reports; N-reports; N-report-exports; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/reports/reports_page.dart](apps/mobile/lib/features/reports/reports_page.dart); [apps/api/src/modules/reports/reports.controller.ts](apps/api/src/modules/reports/reports.controller.ts) |

<a id="s-v-18"></a>

### S-V-18 — Vendor notifications

| Aspect | Inspection result |
|---|---|
| Purpose | Operational role inbox. |
| Navigation | /common/notifications while VENDOR |
| Fields and validation | All/Orders/Payments/Delivery/System; current held role; read/clear/preferences payload. |
| Buttons and actions | Read/open/clear; categories; preferences; enable permission. |
| API calls | GET/DELETE /notifications; POST /notifications/read; GET/PUT /me/notification-prefs; PUT /me/devices/current |
| Database/local operations | notifications/read/clear timestamps/preferences/devices; notification_pushes/outbox worker; no financial posting. |
| Authentication/authorization | Owned user/held role; role-switch confirmation, current session/device; server category/preference checks. |
| Expected behavior | Owned notices with safe navigation and current session; optional push. |
| Actual behavior / limits | M-notifications/N-notifications; STOCK_LOW consumer absent AUD-04; real FCM delivery NOT_RUN. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-notifications; N-notifications; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/notifications/notifications_page.dart](apps/mobile/lib/features/notifications/notifications_page.dart); [apps/api/src/modules/notifications/notifications.controller.ts](apps/api/src/modules/notifications/notifications.controller.ts) |

<a id="s-v-19"></a>

### S-V-19 — More menu

| Aspect | Inspection result |
|---|---|
| Purpose | Reach retained Vendor operations. |
| Navigation | /vendor/more |
| Fields and validation | No business input; role-controlled menu. |
| Buttons and actions | POS/deliveries/recurring/Khata/payments/reports/plans/service area/availability/settings/profile/help/session. |
| API calls | GET /vendor/dashboard; GET /vendor/plan; scoped product/customer/order destinations |
| Database/local operations | Read orders/sales/products/vendor_customers/vendor identity and audited plan state; no business mutation for dashboard. |
| Authentication/authorization | Active VENDOR, owned vendor not suspended; basic dashboard allowed before plan assignment. |
| Expected behavior | No dead retained destination or deferred Staff/Billing route. |
| Actual behavior / limits | Source navigation/router/widget evidence. Staff deliberately absent; missing customer Add Order is separate. |
| Loading, empty, success, error | No independent data-mutation success/empty state. Parent/session/config fetch can still load/fail. Navigation/disabled actions must be distinguished from a backend result. |
| Verification status | SOURCE; relevant evidence M-dashboard; N-vendor-dashboard; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/dashboard/dashboard_page.dart](apps/mobile/lib/features/dashboard/dashboard_page.dart); [apps/api/src/modules/dashboard/vendor-dashboard.controller.ts](apps/api/src/modules/dashboard/vendor-dashboard.controller.ts) |

<a id="s-v-20"></a>

### S-V-20 — Vendor settings menu

| Aspect | Inspection result |
|---|---|
| Purpose | Group business/verification/operational preferences. |
| Navigation | /vendor/settings |
| Fields and validation | No mutation in menu itself; latest profile/setting snapshot. |
| Buttons and actions | Business/delivery/KYC/area/recurring/notification/payment/profile/role/delete entries as exposed. |
| API calls | GET /vendor/settings/profile; PUT /vendor/settings/business,delivery,service-area; GET /vendor/settings/service-area; PUT /vendor/kyc for revision |
| Database/local operations | vendors/settings/pincodes, KYC revision on business-name change, audit/replay; separate payment UPI publication. |
| Authentication/authorization | Owned VENDOR, suspension/version checks; relevant KYC edits require re-review and pause discovery. |
| Expected behavior | Reach appropriate real form under current Vendor session. |
| Actual behavior / limits | M-settings source/widget evidence; production KYC revision blocked AUD-01. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-settings; M-service_area; N-vendor-settings; J06/J10; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/settings/vendor_settings_page.dart](apps/mobile/lib/features/settings/vendor_settings_page.dart); [apps/api/src/modules/vendors/vendors.controller.ts](apps/api/src/modules/vendors/vendors.controller.ts) |

<a id="s-v-21"></a>

### S-V-21 — Subscription settings/limits

| Aspect | Inspection result |
|---|---|
| Purpose | Set effective auto-accept and capacity. |
| Navigation | /vendor/subscription-settings |
| Fields and validation | Version; booleans; valid delivery start/end pair; positive max orders/milk capacity; explicit clear flags; AUTO_ACCEPT eligibility. |
| Buttons and actions | Toggle/save availability/pause/auto; edit/clear limits; subscription-customer paging. |
| API calls | GET/POST /vendor/subscriptions; GET/PATCH /vendor/subscriptions/:id; POST :id/approve,reject,pause,resume,skip,cancel; subscription-settings routes |
| Database/local operations | subscriptions/revisions/pauses/skips/requests and customer/product refs; worker outbox/job scheduling; settings/holiday/order snapshots. |
| Authentication/authorization | VENDOR ownership; SUBSCRIPTIONS entitlement on creation/eligible edits, AUTO_ACCEPT separately; version/cutoff. |
| Expected behavior | Settings persist, gates affect creation/generation, reduce-activity exceptions preserved. |
| Actual behavior / limits | M-subscriptions/N-subscription-settings/N-generation cover policy/data paths; all UI toggle combinations not manually run. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-subscriptions; N-subscriptions; N-subscription-settings; N-subscription-generation; J07/J08; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/subscriptions/vendor_subscriptions_pages.dart](apps/mobile/lib/features/subscriptions/vendor_subscriptions_pages.dart); [apps/api/src/modules/subscriptions/subscriptions.controller.ts](apps/api/src/modules/subscriptions/subscriptions.controller.ts) |

<a id="s-v-22"></a>

### S-V-22 — Availability and holidays

| Aspect | Inspection result |
|---|---|
| Purpose | Pause supply and manage dated exceptions. |
| Navigation | /vendor/availability |
| Fields and validation | Version; date≥today; nonblank reason≤100; unique holiday; only future holiday removable; impact confirmation. |
| Buttons and actions | Accept today/pause/resume; add/delete holiday; confirm affected orders. |
| API calls | GET/PATCH /vendor/availability; GET availability/impact; GET/POST /vendor/holidays; GET holidays/impact; DELETE /vendor/holidays/:id |
| Database/local operations | vendor_settings/holidays; eligible orders cancelled with timeline/notices/audit, operation replay; no financial reversal. |
| Authentication/authorization | Owned VENDOR; plan history/reduction exceptions; resume/new business requires active plan. |
| Expected behavior | Suppress generation/cancel eligible pre-delivery orders; keep completed/history and no resurrection. |
| Actual behavior / limits | M-availability/N-availability cover state/data assertions; actual customer receipt of notice NOT_RUN. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-availability; N-availability; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/availability/availability_page.dart](apps/mobile/lib/features/availability/availability_page.dart); [apps/api/src/modules/availability/availability.controller.ts](apps/api/src/modules/availability/availability.controller.ts) |

<a id="s-v-23"></a>

### S-V-23 — Khata accounts

| Aspect | Inspection result |
|---|---|
| Purpose | Review customer dues and settlements. |
| Navigation | /vendor/khata |
| Fields and validation | All/receivable/paid filter and name/mobile search; paise exact. |
| Buttons and actions | Open customer ledger, add customer/opening, record payment, collections/claims. |
| API calls | GET /vendor/khata, /vendor/khata/:id/entries, /vendor/khata/collections; POST /vendor/khata/:id/opening; POST /vendor/ledger-entries/:id/reverse; POST /vendor/payments; payment-claims confirm/reject |
| Database/local operations | ledger_entries/balances, payments/claims, replay/audit; opening/reversal append, never ordinary financial UPDATE/DELETE. |
| Authentication/authorization | Owned VENDOR + KHATA/payment operation; exact amounts/source integrity and restricted ledger runtime. |
| Expected behavior | Owned balances reflect same underlying Customer ledger. |
| Actual behavior / limits | M-khata/N-khata and UAT shared-balance parity; local runtime permission blocker remains. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-khata; N-khata; N-payments; N-ledger; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/khata/vendor_khata_page.dart](apps/mobile/lib/features/khata/vendor_khata_page.dart); [apps/api/src/modules/khata/khata.controller.ts](apps/api/src/modules/khata/khata.controller.ts) |

<a id="s-v-24"></a>

### S-V-24 — Customer ledger detail

| Aspect | Inspection result |
|---|---|
| Purpose | Inspect entries and correct via reversal. |
| Navigation | /vendor/khata/:vendorCustomerId |
| Fields and validation | Owned relationship, month, version/source for claim/reversal; reason required. |
| Buttons and actions | Month/paging; record payment; opening; reverse eligible entry; confirm/reject claims. |
| API calls | GET /vendor/khata, /vendor/khata/:id/entries, /vendor/khata/collections; POST /vendor/khata/:id/opening; POST /vendor/ledger-entries/:id/reverse; POST /vendor/payments; payment-claims confirm/reject |
| Database/local operations | ledger_entries/balances, payments/claims, replay/audit; opening/reversal append, never ordinary financial UPDATE/DELETE. |
| Authentication/authorization | Owned VENDOR + KHATA/payment operation; exact amounts/source integrity and restricted ledger runtime. |
| Expected behavior | Append-only history; no direct edit/delete of real ledger entry. |
| Actual behavior / limits | N-khata/N-payments and UAT; ledger operator-specific assertion mismatch retained in native results. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-khata; N-khata; N-payments; N-ledger; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/khata/vendor_khata_page.dart](apps/mobile/lib/features/khata/vendor_khata_page.dart); [apps/api/src/modules/khata/khata.controller.ts](apps/api/src/modules/khata/khata.controller.ts) |

<a id="s-v-25"></a>

### S-V-25 — Record payment / opening / reversal form

| Aspect | Inspection result |
|---|---|
| Purpose | Append authorized external collection or correction. |
| Navigation | Khata → _KhataForm dialog |
| Fields and validation | Positive paise; method/date; owned customer; opening/reversal reason; exact source/idempotency; no negative/overflow. |
| Buttons and actions | Submit/cancel; retry exact saved request. |
| API calls | GET /vendor/khata, /vendor/khata/:id/entries, /vendor/khata/collections; POST /vendor/khata/:id/opening; POST /vendor/ledger-entries/:id/reverse; POST /vendor/payments; payment-claims confirm/reject |
| Database/local operations | ledger_entries/balances, payments/claims, replay/audit; opening/reversal append, never ordinary financial UPDATE/DELETE. |
| Authentication/authorization | Owned VENDOR + KHATA/payment operation; exact amounts/source integrity and restricted ledger runtime. |
| Expected behavior | One immutable posting and materialized balance; invalid input no partial write. |
| Actual behavior / limits | M-khata/N-payments cover existing cases; UAT confirms claim credit, not every form field/native keyboard. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-khata; N-khata; N-payments; N-ledger; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/khata/vendor_khata_page.dart](apps/mobile/lib/features/khata/vendor_khata_page.dart); [apps/api/src/modules/khata/khata.controller.ts](apps/api/src/modules/khata/khata.controller.ts) |

<a id="s-v-26"></a>

### S-V-26 — Payments, collections and claim decisions

| Aspect | Inspection result |
|---|---|
| Purpose | Review external receipts and decide Customer claims. |
| Navigation | /vendor/payments; Khata pending claims |
| Fields and validation | Month/status/page; claim version/due and reason on rejection; vendor owns relationship. |
| Buttons and actions | Record payment; list receipts; confirm/reject claim; open customer. |
| API calls | GET /vendor/khata, /vendor/khata/:id/entries, /vendor/khata/collections; POST /vendor/khata/:id/opening; POST /vendor/ledger-entries/:id/reverse; POST /vendor/payments; payment-claims confirm/reject |
| Database/local operations | ledger_entries/balances, payments/claims, replay/audit; opening/reversal append, never ordinary financial UPDATE/DELETE. |
| Authentication/authorization | Owned VENDOR + KHATA/payment operation; exact amounts/source integrity and restricted ledger runtime. |
| Expected behavior | Pending claim does not credit; confirmation exactly once synchronizes both accounts. |
| Actual behavior / limits | UAT runtime claim/replay/dues/report parity passed; M-khata/N-payments. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-khata; N-khata; N-payments; N-ledger; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/khata/vendor_khata_page.dart](apps/mobile/lib/features/khata/vendor_khata_page.dart); [apps/api/src/modules/khata/khata.controller.ts](apps/api/src/modules/khata/khata.controller.ts) |

<a id="s-v-27"></a>

### S-V-27 — SaaS plan catalog

| Aspect | Inspection result |
|---|---|
| Purpose | Read offered tiers/caps/prices. |
| Navigation | /vendor/plans |
| Fields and validation | Duration/display selection, server catalog/current assignment; no purchase form. |
| Buttons and actions | Switch duration/view tier/features/current plan; refresh. |
| API calls | GET /vendor/plans, /vendor/plan; no mobile plan purchase/payment/invoice API |
| Database/local operations | Read plans/prices and audited vendor_plan_assignments/current limits; no checkout writes. |
| Authentication/authorization | Active owned VENDOR; plan entitlement resolved by server assignment/date/audit, not selected card. |
| Expected behavior | Do not fake purchase or entitlement from selected tier. |
| Actual behavior / limits | M-plans/N-plans; actual Admin assignment in J05/J07; automated purchase intentionally absent. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-plans; N-plans; N-plan-admin; J05/J07; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/plans/plans_page.dart](apps/mobile/lib/features/plans/plans_page.dart); [apps/api/src/modules/plans/plans.controller.ts](apps/api/src/modules/plans/plans.controller.ts) |

<a id="s-v-28"></a>

### S-V-28 — Current plan / validity / renewal guidance

| Aspect | Inspection result |
|---|---|
| Purpose | Explain assignment and expiry restrictions. |
| Navigation | /vendor/plans current-assignment section |
| Fields and validation | Server ACTIVE/EXPIRED/SCHEDULED/UNASSIGNED, customer cap, dates/features. |
| Buttons and actions | Refresh and support guidance; no in-app payment/invoice. |
| API calls | GET /vendor/plans, /vendor/plan; no mobile plan purchase/payment/invoice API |
| Database/local operations | Read plans/prices and audited vendor_plan_assignments/current limits; no checkout writes. |
| Authentication/authorization | Active owned VENDOR; plan entitlement resolved by server assignment/date/audit, not selected card. |
| Expected behavior | Expired plan blocks new operations while retaining allowed history/settlement. |
| Actual behavior / limits | N-plans/N-plan-assignments/N-plan-admin plus J07 expiry fixture; real wait/store payment NOT_RUN. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-plans; N-plans; N-plan-admin; J05/J07; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/plans/plans_page.dart](apps/mobile/lib/features/plans/plans_page.dart); [apps/api/src/modules/plans/plans.controller.ts](apps/api/src/modules/plans/plans.controller.ts) |

<a id="s-v-29"></a>

### S-V-29 — Vendor Help/FAQ

| Aspect | Inspection result |
|---|---|
| Purpose | Read published support answers and legal documents. |
| Navigation | /account/help |
| Fields and validation | FAQ topic/offset; published-only content; cached stale state. |
| Buttons and actions | Expand/search topic/paginate/refresh/legal; call/email disabled. |
| API calls | Public FAQ/legal endpoints under /content; see exact controller suffix inventory |
| Database/local operations | Read published app_config CMS FAQ/legal versions; bounded encrypted FAQ cache; no ticket data. |
| Authentication/authorization | Public published legal/FAQ; signed-in route where reached; no private account access through CMS. |
| Expected behavior | Real support contact path alongside help. |
| Actual behavior / limits | FAQs source/widget supported; AUD-08 verified contacts missing, no active ticket/chat subsystem. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-help; M-profile; N-content; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/help/help_page.dart](apps/mobile/lib/features/help/help_page.dart); [apps/api/src/modules/content/content.controller.ts](apps/api/src/modules/content/content.controller.ts) |

<a id="s-v-30"></a>

### S-V-30 — Service area

| Aspect | Inspection result |
|---|---|
| Purpose | Maintain delivery coverage radius OR pincodes. |
| Navigation | /vendor/service-area |
| Fields and validation | Radius null or integer 1–20 km; unique six-digit pincodes; at least radius or pincode; radius needs shop coordinates. |
| Buttons and actions | Save/cancel/refresh; add/remove coverage entries. |
| API calls | GET /vendor/settings/profile; PUT /vendor/settings/business,delivery,service-area; GET /vendor/settings/service-area; PUT /vendor/kyc for revision |
| Database/local operations | vendors/settings/pincodes, KYC revision on business-name change, audit/replay; separate payment UPI publication. |
| Authentication/authorization | Owned VENDOR, suspension/version checks; relevant KYC edits require re-review and pause discovery. |
| Expected behavior | Discovery and checkout use same authoritative geo coverage. |
| Actual behavior / limits | M-service_area/N-discovery; native Vendor settings suite blocked by hardcoded test DB guard. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-settings; M-service_area; N-vendor-settings; J06/J10; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/settings/vendor_settings_page.dart](apps/mobile/lib/features/settings/vendor_settings_page.dart); [apps/api/src/modules/vendors/vendors.controller.ts](apps/api/src/modules/vendors/vendors.controller.ts) |

<a id="s-v-31"></a>

### S-V-31 — Delivery configuration

| Aspect | Inspection result |
|---|---|
| Purpose | Set charges/minimum/slots/same-day rules. |
| Navigation | /vendor/settings/delivery |
| Fields and validation | Version; integer paise≥0≤2147483647; ≤12 unique HH:mm-HH:mm slots, no overlap/overnight; cutoff required if accepting today. |
| Buttons and actions | Save; enable today/cutoff; add/edit slots. |
| API calls | GET /vendor/settings/profile; PUT /vendor/settings/business,delivery,service-area; GET /vendor/settings/service-area; PUT /vendor/kyc for revision |
| Database/local operations | vendors/settings/pincodes, KYC revision on business-name change, audit/replay; separate payment UPI publication. |
| Authentication/authorization | Owned VENDOR, suspension/version checks; relevant KYC edits require re-review and pause discovery. |
| Expected behavior | Persist and quote/place against actual slots/time/charges. |
| Actual behavior / limits | J06 actual HTTP setup; N-orders uses resulting settings. No invented default checkout slots. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-settings; M-service_area; N-vendor-settings; J06/J10; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/settings/vendor_settings_page.dart](apps/mobile/lib/features/settings/vendor_settings_page.dart); [apps/api/src/modules/vendors/vendors.controller.ts](apps/api/src/modules/vendors/vendors.controller.ts) |

<a id="s-v-32"></a>

### S-V-32 — Notification preferences

| Aspect | Inspection result |
|---|---|
| Purpose | Choose optional role/account push categories. |
| Navigation | /common/notifications preferences section |
| Fields and validation | Boolean orders/payments/delivery/system; mandatory security/KYC not optional. |
| Buttons and actions | Save switches/enable permission/clear inbox. |
| API calls | GET/DELETE /notifications; POST /notifications/read; GET/PUT /me/notification-prefs; PUT /me/devices/current |
| Database/local operations | notifications/read/clear timestamps/preferences/devices; notification_pushes/outbox worker; no financial posting. |
| Authentication/authorization | Owned user/held role; role-switch confirmation, current session/device; server category/preference checks. |
| Expected behavior | Preference save and worker recheck; inbox visibility independent of optional push. |
| Actual behavior / limits | M-notifications/N-notifications; no live FCM proof. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-notifications; N-notifications; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/notifications/notifications_page.dart](apps/mobile/lib/features/notifications/notifications_page.dart); [apps/api/src/modules/notifications/notifications.controller.ts](apps/api/src/modules/notifications/notifications.controller.ts) |

<a id="s-v-33"></a>

### S-V-33 — Profile / business / KYC edit

| Aspect | Inspection result |
|---|---|
| Purpose | Update public profile and sensitive business evidence. |
| Navigation | /account/profile/edit; /vendor/settings/business; /vendor/settings/kyc |
| Fields and validation | Profile name/email/photo; business fields/version; KYC expectedSubmissionId and full validated evidence. |
| Buttons and actions | Save; confirm re-verification; upload/revise; refresh status. |
| API calls | GET /vendor/settings/profile; PUT /vendor/settings/business,delivery,service-area; GET /vendor/settings/service-area; PUT /vendor/kyc for revision |
| Database/local operations | vendors/settings/pincodes, KYC revision on business-name change, audit/replay; separate payment UPI publication. |
| Authentication/authorization | Owned VENDOR, suspension/version checks; relevant KYC edits require re-review and pause discovery. |
| Expected behavior | Relevant changes PENDING and pause discovery until approval; historical evidence retained. |
| Actual behavior / limits | J10 actual business re-review; production guard AUD-01; native settings fixture suite blocked on exact DB name. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-settings; M-service_area; N-vendor-settings; J06/J10; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/settings/vendor_settings_page.dart](apps/mobile/lib/features/settings/vendor_settings_page.dart); [apps/api/src/modules/vendors/vendors.controller.ts](apps/api/src/modules/vendors/vendors.controller.ts) |

<a id="s-v-34"></a>

### S-V-34 — Sync queue

| Aspect | Inspection result |
|---|---|
| Purpose | Explain and recover queued delivery/POS writes. |
| Navigation | /vendor/sync-queue; POS pending queue |
| Fields and validation | Immutable payload/key, per-order version, FIFO/dependencies, owner and environment scoped. |
| Buttons and actions | Retry pending, inspect conflict, discard/reconcile under existing controls. |
| API calls | GET /vendor/deliveries; POST /vendor/orders/:id/transitions; background retries use same authorized endpoint |
| Database/local operations | Read orders/items/customer snapshots; delivery updates status, financial records and local encrypted queue; FIFO/conflicts. |
| Authentication/authorization | VENDOR ownership/state/version, plan and ledger privilege checks; native shared session lease. |
| Expected behavior | No duplicate stock/ledger, no silent optimistic delivered acknowledgement. |
| Actual behavior / limits | M-deliveries/M-sales queue tests; N delivery replay/UAT; actual WorkManager process death/device NOT_RUN. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-deliveries; N-deliveries; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/deliveries/deliveries_pages.dart](apps/mobile/lib/features/deliveries/deliveries_pages.dart); [apps/api/src/modules/orders/orders.controller.ts](apps/api/src/modules/orders/orders.controller.ts) |

<a id="s-v-35"></a>

### S-V-35 — Stock adjustment

| Aspect | Inspection result |
|---|---|
| Purpose | Record inventory pack changes. |
| Navigation | Products → StockAdjustmentDialog |
| Fields and validation | Nonzero integer delta±2147483647; reason nonblank≤200; final stock nonnegative; paid stock feature. |
| Buttons and actions | Adjust/cancel; retry saved key. |
| API calls | GET/POST /vendor/products; GET/PATCH/DELETE /vendor/products/:id; GET /vendor/products/options; POST /vendor/products/:id/stock-adjustments; media upload/content |
| Database/local operations | products, media_files, stock_movements, product_subscription_links and idempotency keys; soft delete retains history. |
| Authentication/authorization | Active owned VENDOR; STOCK_MANAGEMENT for positive initial stock/changes; subscription deletion guards. |
| Expected behavior | Movement+stock update atomic; alerts where entitled. |
| Actual behavior / limits | J05 lower-tier gate and J09 missing low-stock consumer reproduce AUD-05/AUD-04. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-products; N-catalog; J05/J06/J09; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/products/products_page.dart](apps/mobile/lib/features/products/products_page.dart); [apps/api/src/modules/catalog/catalog.controller.ts](apps/api/src/modules/catalog/catalog.controller.ts) |

<a id="s-c-01"></a>

### S-C-01 — Customer home

| Aspect | Inspection result |
|---|---|
| Purpose | Entry to local supply and today deliveries. |
| Navigation | /customer/home |
| Fields and validation | Selected valid location; server date; categories are real enabled/coming-soon rows. |
| Buttons and actions | Location/search/categories/browse; today order; link prompt; notifications. |
| API calls | GET /customer/home; GET /customer/addresses; /customer/link-requests; discovery entry |
| Database/local operations | Read categories, owned linked today orders/items, saved addresses; encrypted selected discovery location; no role grant. |
| Authentication/authorization | Active CUSTOMER; accepted linkage required for offline commercial history. |
| Expected behavior | Only accepted-link-owned current-day deliveries. |
| Actual behavior / limits | M-home/N-home and J06 linkage; no live driver location promise. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-home; N-home; J06; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/home/home_page.dart](apps/mobile/lib/features/home/home_page.dart); [apps/api/src/modules/home/home.controller.ts](apps/api/src/modules/home/home.controller.ts) |

<a id="s-c-02"></a>

### S-C-02 — Location picker

| Aspect | Inspection result |
|---|---|
| Purpose | Choose discovery location. |
| Navigation | /customer/location |
| Fields and validation | Manual address/city nonblank bounds, six-digit pincode, lat/lng ranges; choose owned saved address; GPS permission. |
| Buttons and actions | Use saved/manual/GPS, save/cancel. |
| API calls | GET /customer/home; GET /customer/addresses; /customer/link-requests; discovery entry |
| Database/local operations | Read categories, owned linked today orders/items, saved addresses; encrypted selected discovery location; no role grant. |
| Authentication/authorization | Active CUSTOMER; accepted linkage required for offline commercial history. |
| Expected behavior | Persist scoped location and discover eligible Vendors; never invent coordinates. |
| Actual behavior / limits | M-home/N-addresses; native permission/GPS NOT_RUN. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-home; N-home; J06; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/home/home_page.dart](apps/mobile/lib/features/home/home_page.dart); [apps/api/src/modules/home/home.controller.ts](apps/api/src/modules/home/home.controller.ts) |

<a id="s-c-03"></a>

### S-C-03 — Search

| Aspect | Inspection result |
|---|---|
| Purpose | Find eligible Vendors/products by name. |
| Navigation | /customer/search; optional category query |
| Fields and validation | Bounded query, category UUID/location; cursor scoped to search context. |
| Buttons and actions | Search, clear, open Vendor/product, favorite. |
| API calls | GET /customer/vendors,search,favorites; GET /customer/vendors/:id,products,products/:productId,media/:mediaId/content; PUT/DELETE /customer/favorites/:id |
| Database/local operations | Read verified/eligible vendors, audited active plan, PostGIS coverage, products, delivered popularity; favorite/replay writes only. |
| Authentication/authorization | CUSTOMER; vendor KYC VERIFIED + unsuspended + enabled category + effective plan + radius OR pincode; self order denied later. |
| Expected behavior | Current eligibility enforced on every result/read. |
| Actual behavior / limits | M-home/M-discovery/N-discovery; full input/state native journey NOT_RUN. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-discovery; N-discovery; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/discovery/discovery_page.dart](apps/mobile/lib/features/discovery/discovery_page.dart); [apps/api/src/modules/discovery/discovery.controller.ts](apps/api/src/modules/discovery/discovery.controller.ts) |

<a id="s-c-04"></a>

### S-C-04 — Services directory

| Aspect | Inspection result |
|---|---|
| Purpose | Browse supported supply categories. |
| Navigation | /customer/services |
| Fields and validation | No bill provider form; category state from home response. |
| Buttons and actions | Open enabled category; show unavailable state; refresh. |
| API calls | GET /customer/home; GET /customer/addresses; /customer/link-requests; discovery entry |
| Database/local operations | Read categories, owned linked today orders/items, saved addresses; encrypted selected discovery location; no role grant. |
| Authentication/authorization | Active CUSTOMER; accepted linkage required for offline commercial history. |
| Expected behavior | No action implying an implemented deferred utility purchase. |
| Actual behavior / limits | M-services and home/category source; labels do not prove every named vertical. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-home; N-home; J06; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/home/home_page.dart](apps/mobile/lib/features/home/home_page.dart); [apps/api/src/modules/home/home.controller.ts](apps/api/src/modules/home/home.controller.ts) |

<a id="s-c-05"></a>

### S-C-05 — Vendor discovery list

| Aspect | Inspection result |
|---|---|
| Purpose | Nearby/Popular/favorite-first results. |
| Navigation | /customer/vendors; category query |
| Fields and validation | Location/category/query; Nearby/Popular enum; signed bounded cursor; favorite priority. |
| Buttons and actions | Sort/search/filter/open/favorite/more/refresh. |
| API calls | GET /customer/vendors,search,favorites; GET /customer/vendors/:id,products,products/:productId,media/:mediaId/content; PUT/DELETE /customer/favorites/:id |
| Database/local operations | Read verified/eligible vendors, audited active plan, PostGIS coverage, products, delivered popularity; favorite/replay writes only. |
| Authentication/authorization | CUSTOMER; vendor KYC VERIFIED + unsuspended + enabled category + effective plan + radius OR pincode; self order denied later. |
| Expected behavior | VERIFIED + active plan + coverage + category + unsuspended; stable ranking. |
| Actual behavior / limits | M-discovery/N-discovery test real data/ownership; Ratings not active. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-discovery; N-discovery; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/discovery/discovery_page.dart](apps/mobile/lib/features/discovery/discovery_page.dart); [apps/api/src/modules/discovery/discovery.controller.ts](apps/api/src/modules/discovery/discovery.controller.ts) |

<a id="s-c-06"></a>

### S-C-06 — Vendor details

| Aspect | Inspection result |
|---|---|
| Purpose | Review Products/Subscription/About. |
| Navigation | /customer/home/vendors/:id |
| Fields and validation | Eligible Vendor UUID/current location; server badges, distance, fees/minimum. |
| Buttons and actions | Tabs; favorite; view product; subscription options; cart. |
| API calls | GET /customer/vendors,search,favorites; GET /customer/vendors/:id,products,products/:productId,media/:mediaId/content; PUT/DELETE /customer/favorites/:id |
| Database/local operations | Read verified/eligible vendors, audited active plan, PostGIS coverage, products, delivered popularity; favorite/replay writes only. |
| Authentication/authorization | CUSTOMER; vendor KYC VERIFIED + unsuspended + enabled category + effective plan + radius OR pincode; self order denied later. |
| Expected behavior | No stale unavailable Vendor purchase path; no fabricated ratings/verified-provider results. |
| Actual behavior / limits | M-discovery/N-discovery; Vendor re-review removes eligibility; reviews deferred. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-discovery; N-discovery; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/discovery/discovery_page.dart](apps/mobile/lib/features/discovery/discovery_page.dart); [apps/api/src/modules/discovery/discovery.controller.ts](apps/api/src/modules/discovery/discovery.controller.ts) |

<a id="s-c-07"></a>

### S-C-07 — Vendor products

| Aspect | Inspection result |
|---|---|
| Purpose | Browse selectable catalog within Vendor detail. |
| Navigation | Vendor detail Products tab |
| Fields and validation | Active undeleted products/units/prices/MOQ/stock. |
| Buttons and actions | Add/quantity/open product; cart. |
| API calls | GET /customer/vendors,search,favorites; GET /customer/vendors/:id,products,products/:productId,media/:mediaId/content; PUT/DELETE /customer/favorites/:id |
| Database/local operations | Read verified/eligible vendors, audited active plan, PostGIS coverage, products, delivered popularity; favorite/replay writes only. |
| Authentication/authorization | CUSTOMER; vendor KYC VERIFIED + unsuspended + enabled category + effective plan + radius OR pincode; self order denied later. |
| Expected behavior | Only eligible Vendor catalog and one-vendor cart. |
| Actual behavior / limits | Shared Vendor page component, not a separate standalone route; source and M-discovery coverage. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-discovery; N-discovery; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/discovery/discovery_page.dart](apps/mobile/lib/features/discovery/discovery_page.dart); [apps/api/src/modules/discovery/discovery.controller.ts](apps/api/src/modules/discovery/discovery.controller.ts) |

<a id="s-c-08"></a>

### S-C-08 — Product detail

| Aspect | Inspection result |
|---|---|
| Purpose | Inspect product and choose quantity. |
| Navigation | /customer/home/vendors/:id/products/:productId |
| Fields and validation | Owned eligible Vendor product; pack quantity≥MOQ and current stock for one-time flow; exact prices. |
| Buttons and actions | +/-; Add to cart; Subscribe; image. |
| API calls | GET /customer/vendors,search,favorites; GET /customer/vendors/:id,products,products/:productId,media/:mediaId/content; PUT/DELETE /customer/favorites/:id |
| Database/local operations | Read verified/eligible vendors, audited active plan, PostGIS coverage, products, delivered popularity; favorite/replay writes only. |
| Authentication/authorization | CUSTOMER; vendor KYC VERIFIED + unsuspended + enabled category + effective plan + radius OR pincode; self order denied later. |
| Expected behavior | Safe product/cart linkage and current validation. |
| Actual behavior / limits | M-discovery + N discovery/orders; subscription MOQ path separately deficient AUD-10. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-discovery; N-discovery; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/discovery/discovery_page.dart](apps/mobile/lib/features/discovery/discovery_page.dart); [apps/api/src/modules/discovery/discovery.controller.ts](apps/api/src/modules/discovery/discovery.controller.ts) |

<a id="s-c-09"></a>

### S-C-09 — Subscription options

| Aspect | Inspection result |
|---|---|
| Purpose | Choose pack-derived recurring arrangement. |
| Navigation | /customer/vendors/:id/subscription-plans |
| Fields and validation | Owned address/coverage; actual product units/prices; integral 500/1000/2000 ml pack options; available slots. |
| Buttons and actions | Address selection; standard/custom option; continue. |
| API calls | GET /customer/vendors/:id/subscription-plans; GET/POST /customer/subscriptions; GET/PATCH :id; POST pause,resume,skip,cancel; GET :id/statement |
| Database/local operations | subscriptions/revisions/exceptions/replay, accepted relationship/owned address, queued generation; delivered-order statement plus ledger. |
| Authentication/authorization | CUSTOMER; address ownership/coverage/active plan; pending Vendor approval unless effective auto-accept; cutoff/version. |
| Expected behavior | Options reflect Vendor prices/fees and plan, no fabricated popularity or universal free delivery. |
| Actual behavior / limits | M-subscriptions/N-subscriptions; derived CUSTOM qty1 ignores MOQ AUD-10. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-subscriptions; N-subscriptions; N-subscription-generation; J07/J08; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/subscriptions/customer_subscriptions_pages.dart](apps/mobile/lib/features/subscriptions/customer_subscriptions_pages.dart); [apps/api/src/modules/subscriptions/subscriptions.controller.ts](apps/api/src/modules/subscriptions/subscriptions.controller.ts) |

<a id="s-c-10"></a>

### S-C-10 — Customer subscription setup/edit

| Aspect | Inspection result |
|---|---|
| Purpose | Request or amend recurring delivery. |
| Navigation | Subscription options/list/detail → CustomerSubscriptionEditor |
| Fields and validation | Packs≥1, unique weekdays, start/end, actual slot, owned address and version; backend effective cutoff. |
| Buttons and actions | Submit/edit/save/cancel. |
| API calls | GET /customer/vendors/:id/subscription-plans; GET/POST /customer/subscriptions; GET/PATCH :id; POST pause,resume,skip,cancel; GET :id/statement |
| Database/local operations | subscriptions/revisions/exceptions/replay, accepted relationship/owned address, queued generation; delivered-order statement plus ledger. |
| Authentication/authorization | CUSTOMER; address ownership/coverage/active plan; pending Vendor approval unless effective auto-accept; cutoff/version. |
| Expected behavior | PENDING_APPROVAL unless effective Vendor auto-accept; no prepaid charge. |
| Actual behavior / limits | J07 request/approval; J08 MOQ acceptance; M/N subscription tests. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-subscriptions; N-subscriptions; N-subscription-generation; J07/J08; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/subscriptions/customer_subscriptions_pages.dart](apps/mobile/lib/features/subscriptions/customer_subscriptions_pages.dart); [apps/api/src/modules/subscriptions/subscriptions.controller.ts](apps/api/src/modules/subscriptions/subscriptions.controller.ts) |

<a id="s-c-11"></a>

### S-C-11 — Cart and checkout

| Aspect | Inspection result |
|---|---|
| Purpose | Quote and place one-time order. |
| Navigation | /customer/cart |
| Fields and validation | Single Vendor cart; quantities/MOQ/stock; owned address; server valid date≤7 days/slot; POD_CASH/POD_UPI only; expected total. |
| Buttons and actions | Replace cart confirmation; +/-/remove; select address/date/slot; quote/place/retry; add address. |
| API calls | POST /customer/orders/quote; GET /customer/orders/options; POST /customer/orders; addresses/discovery lookup |
| Database/local operations | orders/items/address-price snapshots/status timeline and permanent order_requests; may create linked vendor_customers under cap; no stock reservation/debit yet. |
| Authentication/authorization | CUSTOMER, own address, eligible Vendor, current product/MOQ/stock/slot/date/capacity; unlinked same mobile requires consent; self order denied. |
| Expected behavior | One NEW APP order/replay ID; reject price changes/self/unlinked/capacity/holiday/slot errors. |
| Actual behavior / limits | M-checkout/N-orders/UAT pass covered mutations; no coupon, wallet or gateway transaction. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-checkout; N-orders; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/checkout/checkout_page.dart](apps/mobile/lib/features/checkout/checkout_page.dart); [apps/api/src/modules/orders/orders.controller.ts](apps/api/src/modules/orders/orders.controller.ts) |

<a id="s-c-12"></a>

### S-C-12 — Place new order

| Aspect | Inspection result |
|---|---|
| Purpose | Build one-time cart from Vendor products. |
| Navigation | /customer/new-order/:vendorId |
| Fields and validation | Category/product units and packs; same backend checkout gates; Water-specific features depend on catalog. |
| Buttons and actions | Choose items/frequency entry; add to cart; proceed. |
| API calls | POST /customer/orders/quote; GET /customer/orders/options; POST /customer/orders; addresses/discovery lookup |
| Database/local operations | orders/items/address-price snapshots/status timeline and permanent order_requests; may create linked vendor_customers under cap; no stock reservation/debit yet. |
| Authentication/authorization | CUSTOMER, own address, eligible Vendor, current product/MOQ/stock/slot/date/capacity; unlinked same mobile requires consent; self order denied. |
| Expected behavior | Real order or actual recurring request, not just navigating success screen. |
| Actual behavior / limits | M-checkout and order source; no guarantee dedicated Milk/Water split UI matches original collage exactly. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-checkout; N-orders; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/checkout/checkout_page.dart](apps/mobile/lib/features/checkout/checkout_page.dart); [apps/api/src/modules/orders/orders.controller.ts](apps/api/src/modules/orders/orders.controller.ts) |

<a id="s-c-13"></a>

### S-C-13 — My orders

| Aspect | Inspection result |
|---|---|
| Purpose | Filter and reopen own orders. |
| Navigation | /customer/orders |
| Fields and validation | All/ongoing/delivered/cancelled; owned link/page. |
| Buttons and actions | Filter/more/refresh/view; My subscriptions/cart. |
| API calls | GET /customer/orders and :id; POST :id/cancel and :id/reorder |
| Database/local operations | Read accepted-link-owned orders/items/timeline; cancel writes status/version/event/notices/replay; reorder preview does not place. |
| Authentication/authorization | Active CUSTOMER, linked ownership; NEW-only cancel/version; frozen recurring cutoff interaction AUD-09. |
| Expected behavior | Only linked identity history, accurate status/amount. |
| Actual behavior / limits | M-orders/N-orders/UAT; card has less Vendor information than OG detail expectation. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-orders; N-orders; UAT; J08; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/orders/customer_orders_pages.dart](apps/mobile/lib/features/orders/customer_orders_pages.dart); [apps/api/src/modules/orders/orders.controller.ts](apps/api/src/modules/orders/orders.controller.ts) |

<a id="s-c-14"></a>

### S-C-14 — Order tracking/detail

| Aspect | Inspection result |
|---|---|
| Purpose | Review snapshots and next allowed action. |
| Navigation | /customer/orders/:id |
| Fields and validation | Owned UUID/version/state; cancellation NEW-only; reorder current products/quantity preview. |
| Buttons and actions | Call Vendor; cancel/confirm; reorder; refresh. |
| API calls | GET /customer/orders and :id; POST :id/cancel and :id/reorder |
| Database/local operations | Read accepted-link-owned orders/items/timeline; cancel writes status/version/event/notices/replay; reorder preview does not place. |
| Authentication/authorization | Active CUSTOMER, linked ownership; NEW-only cancel/version; frozen recurring cutoff interaction AUD-09. |
| Expected behavior | Timeline and real server acknowledgement, no GPS/driver fiction. |
| Actual behavior / limits | UAT own/foreign reads and parity; J08 generic recurring cancellation inconsistency AUD-09. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-orders; N-orders; UAT; J08; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/orders/customer_orders_pages.dart](apps/mobile/lib/features/orders/customer_orders_pages.dart); [apps/api/src/modules/orders/orders.controller.ts](apps/api/src/modules/orders/orders.controller.ts) |

<a id="s-c-15"></a>

### S-C-15 — My subscriptions

| Aspect | Inspection result |
|---|---|
| Purpose | List own recurring relationships. |
| Navigation | /customer/subscriptions |
| Fields and validation | Owned accepted links; page/date/status snapshots. |
| Buttons and actions | Open/manage; browse new Vendor; refresh/more. |
| API calls | GET /customer/vendors/:id/subscription-plans; GET/POST /customer/subscriptions; GET/PATCH :id; POST pause,resume,skip,cancel; GET :id/statement |
| Database/local operations | subscriptions/revisions/exceptions/replay, accepted relationship/owned address, queued generation; delivered-order statement plus ledger. |
| Authentication/authorization | CUSTOMER; address ownership/coverage/active plan; pending Vendor approval unless effective auto-accept; cutoff/version. |
| Expected behavior | PENDING/ACTIVE/PAUSED/CANCELLED/COMPLETED reflect actual revisions/effective date. |
| Actual behavior / limits | M/N subscription tests; future-effective latest-versus-current display is targeted follow-up, not blanket verified. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-subscriptions; N-subscriptions; N-subscription-generation; J07/J08; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/subscriptions/customer_subscriptions_pages.dart](apps/mobile/lib/features/subscriptions/customer_subscriptions_pages.dart); [apps/api/src/modules/subscriptions/subscriptions.controller.ts](apps/api/src/modules/subscriptions/subscriptions.controller.ts) |

<a id="s-c-16"></a>

### S-C-16 — Subscription manage / statement

| Aspect | Inspection result |
|---|---|
| Purpose | Amend schedule and inspect delivered month. |
| Navigation | /customer/orders/subscriptions/:id |
| Fields and validation | Version, skip/pause dates, cutoff; statement month/page; source snapshots. |
| Buttons and actions | Pause/resume/skip/cancel/edit; statement paging/month. |
| API calls | GET /customer/vendors/:id/subscription-plans; GET/POST /customer/subscriptions; GET/PATCH :id; POST pause,resume,skip,cancel; GET :id/statement |
| Database/local operations | subscriptions/revisions/exceptions/replay, accepted relationship/owned address, queued generation; delivered-order statement plus ledger. |
| Authentication/authorization | CUSTOMER; address ownership/coverage/active plan; pending Vendor approval unless effective auto-accept; cutoff/version. |
| Expected behavior | Frozen dates respected; delivered total distinct from estimate; no prepaid invoice. |
| Actual behavior / limits | N-subscriptions/N-generation and J07/J08; generic order cancel alternate path still AUD-09. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-subscriptions; N-subscriptions; N-subscription-generation; J07/J08; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/subscriptions/customer_subscriptions_pages.dart](apps/mobile/lib/features/subscriptions/customer_subscriptions_pages.dart); [apps/api/src/modules/subscriptions/subscriptions.controller.ts](apps/api/src/modules/subscriptions/subscriptions.controller.ts) |

<a id="s-c-17"></a>

### S-C-17 — Customer Khata

| Aspect | Inspection result |
|---|---|
| Purpose | Read commercial + private balance overview. |
| Navigation | /customer/khata |
| Fields and validation | All/Customers/Vendors/search; exact signed balance. |
| Buttons and actions | Open ledger/contact, add entry/contact; settlement entry. |
| API calls | GET /customer/khata/summary; vendors/:id/entries,claims,settlement-options; POST claims; personal-contacts/entries CRUD |
| Database/local operations | Read accepted Vendor ledgers and private personal contacts/entries; claim pending until Vendor confirmation; personal CRUD separate from immutable Vendor ledger. |
| Authentication/authorization | CUSTOMER ownership; claim due/amount/Vendor plan/current account; client cannot credit own commercial ledger. |
| Expected behavior | Correct receivable/payable/net without leaking other user records. |
| Actual behavior / limits | M-khata/N-khata/UAT tests source/ownership/balance parity. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-khata; N-khata; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/khata/customer_khata_page.dart](apps/mobile/lib/features/khata/customer_khata_page.dart); [apps/api/src/modules/khata/khata.controller.ts](apps/api/src/modules/khata/khata.controller.ts) |

<a id="s-c-18"></a>

### S-C-18 — Vendor ledger

| Aspect | Inspection result |
|---|---|
| Purpose | Read linked commercial entries. |
| Navigation | /customer/khata/:vendorId |
| Fields and validation | Owned accepted relationship; month/page; readonly immutable Vendor financial data. |
| Buttons and actions | Month/more; settlement options; claim history. |
| API calls | GET /customer/khata/summary; vendors/:id/entries,claims,settlement-options; POST claims; personal-contacts/entries CRUD |
| Database/local operations | Read accepted Vendor ledgers and private personal contacts/entries; claim pending until Vendor confirmation; personal CRUD separate from immutable Vendor ledger. |
| Authentication/authorization | CUSTOMER ownership; claim due/amount/Vendor plan/current account; client cannot credit own commercial ledger. |
| Expected behavior | Same source balance as Vendor; no direct customer credit or historical rewrite. |
| Actual behavior / limits | UAT pending/confirmed claim readbacks and N-khata ownership tests. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-khata; N-khata; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/khata/customer_khata_page.dart](apps/mobile/lib/features/khata/customer_khata_page.dart); [apps/api/src/modules/khata/khata.controller.ts](apps/api/src/modules/khata/khata.controller.ts) |

<a id="s-c-19"></a>

### S-C-19 — Personal contact/entry editor

| Aspect | Inspection result |
|---|---|
| Purpose | Maintain private GAVE/TOOK records. |
| Navigation | Khata → _PersonalEditor; /customer/personal-khata/:contactId |
| Fields and validation | Name/mobile optional format; owned contact; direction GAVE/TOOK, positive exact amount/date/note; optimistic version. |
| Buttons and actions | Add/edit/delete personal contact/entry; save/cancel. |
| API calls | GET /customer/khata/summary; vendors/:id/entries,claims,settlement-options; POST claims; personal-contacts/entries CRUD |
| Database/local operations | Read accepted Vendor ledgers and private personal contacts/entries; claim pending until Vendor confirmation; personal CRUD separate from immutable Vendor ledger. |
| Authentication/authorization | CUSTOMER ownership; claim due/amount/Vendor plan/current account; client cannot credit own commercial ledger. |
| Expected behavior | Private lending bookkeeping only; never changes Vendor balances. |
| Actual behavior / limits | M/N Khata existing cases, not a working Money/expense module. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-khata; N-khata; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/khata/customer_khata_page.dart](apps/mobile/lib/features/khata/customer_khata_page.dart); [apps/api/src/modules/khata/khata.controller.ts](apps/api/src/modules/khata/khata.controller.ts) |

<a id="s-c-20"></a>

### S-C-20 — Settle payment / claim / UPI QR

| Aspect | Inspection result |
|---|---|
| Purpose | Record statement of external payment. |
| Navigation | Vendor ledger → _SettlementEditor / KhataPaymentQr |
| Fields and validation | Owned positive due; selected linked account; amount≤due; Cash/UPI; VPA must be separately published; optional bounded UPI ref. |
| Buttons and actions | Pay externally via UPI intent/QR/copy; submit Cash/UPI claim; cancel. |
| API calls | GET /customer/khata/summary; vendors/:id/entries,claims,settlement-options; POST claims; personal-contacts/entries CRUD |
| Database/local operations | Read accepted Vendor ledgers and private personal contacts/entries; claim pending until Vendor confirmation; personal CRUD separate from immutable Vendor ledger. |
| Authentication/authorization | CUSTOMER ownership; claim due/amount/Vendor plan/current account; client cannot credit own commercial ledger. |
| Expected behavior | PENDING claim leaves dues; Vendor confirmation posts one credit. |
| Actual behavior / limits | UAT real Cash claim/confirm/replay; N-khata UPI validation; actual UPI app/fund movement NOT_RUN. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-khata; N-khata; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/khata/customer_khata_page.dart](apps/mobile/lib/features/khata/customer_khata_page.dart); [apps/api/src/modules/khata/khata.controller.ts](apps/api/src/modules/khata/khata.controller.ts) |

<a id="s-c-21"></a>

### S-C-21 — Money overview

| Aspect | Inspection result |
|---|---|
| Purpose | Original independent finance/utility/recognition module. |
| Navigation | No active route |
| Fields and validation | No active form/provider. |
| Buttons and actions | No active transaction. |
| API calls | GET /customer/khata/summary; vendors/:id/entries,claims,settlement-options; POST claims; personal-contacts/entries CRUD |
| Database/local operations | Read accepted Vendor ledgers and private personal contacts/entries; claim pending until Vendor confirmation; personal CRUD separate from immutable Vendor ledger. |
| Authentication/authorization | CUSTOMER ownership; claim due/amount/Vendor plan/current account; client cannot credit own commercial ledger. |
| Expected behavior | Approved post-delivery SR-01/SR-02. |
| Actual behavior / limits | Not implemented; intentionally absent from active navigation, not verified or passed. |
| Loading, empty, success, error | No implemented screen or current API/data lifecycle; loading/empty/success/error therefore NOT_APPLICABLE. Generic error/placeholder or an original mockup is not this screen. |
| Verification status | DEFERRED; relevant evidence M-khata; N-khata; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/khata/customer_khata_page.dart](apps/mobile/lib/features/khata/customer_khata_page.dart); [apps/api/src/modules/khata/khata.controller.ts](apps/api/src/modules/khata/khata.controller.ts) |

<a id="s-c-22"></a>

### S-C-22 — Add income/expense transaction

| Aspect | Inspection result |
|---|---|
| Purpose | Original independent finance/utility/recognition module. |
| Navigation | No active route |
| Fields and validation | No active form/provider. |
| Buttons and actions | No active transaction. |
| API calls | GET /customer/khata/summary; vendors/:id/entries,claims,settlement-options; POST claims; personal-contacts/entries CRUD |
| Database/local operations | Read accepted Vendor ledgers and private personal contacts/entries; claim pending until Vendor confirmation; personal CRUD separate from immutable Vendor ledger. |
| Authentication/authorization | CUSTOMER ownership; claim due/amount/Vendor plan/current account; client cannot credit own commercial ledger. |
| Expected behavior | Approved post-delivery SR-01/SR-02. |
| Actual behavior / limits | Not implemented; intentionally absent from active navigation, not verified or passed. |
| Loading, empty, success, error | No implemented screen or current API/data lifecycle; loading/empty/success/error therefore NOT_APPLICABLE. Generic error/placeholder or an original mockup is not this screen. |
| Verification status | DEFERRED; relevant evidence M-khata; N-khata; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/khata/customer_khata_page.dart](apps/mobile/lib/features/khata/customer_khata_page.dart); [apps/api/src/modules/khata/khata.controller.ts](apps/api/src/modules/khata/khata.controller.ts) |

<a id="s-c-23"></a>

### S-C-23 — Bill payments categories

| Aspect | Inspection result |
|---|---|
| Purpose | Original independent finance/utility/recognition module. |
| Navigation | No active route |
| Fields and validation | No active form/provider. |
| Buttons and actions | No active transaction. |
| API calls | GET /customer/khata/summary; vendors/:id/entries,claims,settlement-options; POST claims; personal-contacts/entries CRUD |
| Database/local operations | Read accepted Vendor ledgers and private personal contacts/entries; claim pending until Vendor confirmation; personal CRUD separate from immutable Vendor ledger. |
| Authentication/authorization | CUSTOMER ownership; claim due/amount/Vendor plan/current account; client cannot credit own commercial ledger. |
| Expected behavior | Approved post-delivery SR-01/SR-02. |
| Actual behavior / limits | Not implemented; intentionally absent from active navigation, not verified or passed. |
| Loading, empty, success, error | No implemented screen or current API/data lifecycle; loading/empty/success/error therefore NOT_APPLICABLE. Generic error/placeholder or an original mockup is not this screen. |
| Verification status | DEFERRED; relevant evidence M-khata; N-khata; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/khata/customer_khata_page.dart](apps/mobile/lib/features/khata/customer_khata_page.dart); [apps/api/src/modules/khata/khata.controller.ts](apps/api/src/modules/khata/khata.controller.ts) |

<a id="s-c-24"></a>

### S-C-24 — Bill payment transaction

| Aspect | Inspection result |
|---|---|
| Purpose | Original independent finance/utility/recognition module. |
| Navigation | No active route |
| Fields and validation | No active form/provider. |
| Buttons and actions | No active transaction. |
| API calls | GET /customer/khata/summary; vendors/:id/entries,claims,settlement-options; POST claims; personal-contacts/entries CRUD |
| Database/local operations | Read accepted Vendor ledgers and private personal contacts/entries; claim pending until Vendor confirmation; personal CRUD separate from immutable Vendor ledger. |
| Authentication/authorization | CUSTOMER ownership; claim due/amount/Vendor plan/current account; client cannot credit own commercial ledger. |
| Expected behavior | Approved post-delivery SR-01/SR-02. |
| Actual behavior / limits | Not implemented; intentionally absent from active navigation, not verified or passed. |
| Loading, empty, success, error | No implemented screen or current API/data lifecycle; loading/empty/success/error therefore NOT_APPLICABLE. Generic error/placeholder or an original mockup is not this screen. |
| Verification status | DEFERRED; relevant evidence M-khata; N-khata; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/khata/customer_khata_page.dart](apps/mobile/lib/features/khata/customer_khata_page.dart); [apps/api/src/modules/khata/khata.controller.ts](apps/api/src/modules/khata/khata.controller.ts) |

<a id="s-c-25"></a>

### S-C-25 — Grocery voice/image recognition

| Aspect | Inspection result |
|---|---|
| Purpose | Original independent finance/utility/recognition module. |
| Navigation | No active route |
| Fields and validation | No active form/provider. |
| Buttons and actions | No active transaction. |
| API calls | GET /customer/khata/summary; vendors/:id/entries,claims,settlement-options; POST claims; personal-contacts/entries CRUD |
| Database/local operations | Read accepted Vendor ledgers and private personal contacts/entries; claim pending until Vendor confirmation; personal CRUD separate from immutable Vendor ledger. |
| Authentication/authorization | CUSTOMER ownership; claim due/amount/Vendor plan/current account; client cannot credit own commercial ledger. |
| Expected behavior | Approved post-delivery SR-01/SR-02. |
| Actual behavior / limits | Not implemented; intentionally absent from active navigation, not verified or passed. |
| Loading, empty, success, error | No implemented screen or current API/data lifecycle; loading/empty/success/error therefore NOT_APPLICABLE. Generic error/placeholder or an original mockup is not this screen. |
| Verification status | DEFERRED; relevant evidence M-khata; N-khata; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/khata/customer_khata_page.dart](apps/mobile/lib/features/khata/customer_khata_page.dart); [apps/api/src/modules/khata/khata.controller.ts](apps/api/src/modules/khata/khata.controller.ts) |

<a id="s-c-26"></a>

### S-C-26 — Customer notifications

| Aspect | Inspection result |
|---|---|
| Purpose | Read operational Customer inbox. |
| Navigation | /common/notifications while CUSTOMER |
| Fields and validation | All/Orders/Payments/System; no marketing Offers producer; role ownership. |
| Buttons and actions | Read/open/clear; preferences; enable push permission. |
| API calls | GET/DELETE /notifications; POST /notifications/read; GET/PUT /me/notification-prefs; PUT /me/devices/current |
| Database/local operations | notifications/read/clear timestamps/preferences/devices; notification_pushes/outbox worker; no financial posting. |
| Authentication/authorization | Owned user/held role; role-switch confirmation, current session/device; server category/preference checks. |
| Expected behavior | Re-fetch notification target and confirm role switch; safe normalized subscription navigation. |
| Actual behavior / limits | M/N notifications; no live FCM/Offers/Tiffin receipt claim. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-notifications; N-notifications; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/notifications/notifications_page.dart](apps/mobile/lib/features/notifications/notifications_page.dart); [apps/api/src/modules/notifications/notifications.controller.ts](apps/api/src/modules/notifications/notifications.controller.ts) |

<a id="s-c-27"></a>

### S-C-27 — Customer profile

| Aspect | Inspection result |
|---|---|
| Purpose | Identity and account menu. |
| Navigation | /customer/profile |
| Fields and validation | Read current name/mobile/email/photo; identity immutable except editable profile fields. |
| Buttons and actions | Edit; orders/subscriptions/addresses/Khata/notifications/settings/help/legal/about/logout. |
| API calls | GET/PUT /me/profile; POST /media purpose PROFILE; media content; account session/legal routes |
| Database/local operations | users name/email/photo/version, media_files, profile request/audit; authenticated phone/roles/status immutable here. |
| Authentication/authorization | Current active account, owner media; vendor/customer entry points share identity, no Admin permission. |
| Expected behavior | Retained destinations work; deferred Money/referral/payment manager not exposed. |
| Actual behavior / limits | M-profile and routes source; no complete physical-device menu walk. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-profile; N-profile; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/profile/profile_pages.dart](apps/mobile/lib/features/profile/profile_pages.dart); [apps/api/src/modules/profile/profile.controller.ts](apps/api/src/modules/profile/profile.controller.ts) |

<a id="s-c-28"></a>

### S-C-28 — Saved addresses

| Aspect | Inspection result |
|---|---|
| Purpose | Maintain delivery locations. |
| Navigation | /customer/addresses |
| Fields and validation | Owned IDs and one valid default among remaining addresses. |
| Buttons and actions | Add/edit/default/delete; refresh. |
| API calls | GET/POST /customer/addresses; GET/PATCH/DELETE /customer/addresses/:id |
| Database/local operations | addresses, default selection/soft deletion and idempotency records; snapshots in existing orders/subscriptions not retroactively replaced. |
| Authentication/authorization | CUSTOMER + owned address; serialized default changes; foreign IDs hidden. |
| Expected behavior | Default survives concurrent changes/delete; foreign IDs denied. |
| Actual behavior / limits | M-addresses/N-addresses/J06; order snapshots remain historical. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-addresses; N-addresses; J06; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/addresses/addresses_page.dart](apps/mobile/lib/features/addresses/addresses_page.dart); [apps/api/src/modules/addresses/addresses.controller.ts](apps/api/src/modules/addresses/addresses.controller.ts) |

<a id="s-c-29"></a>

### S-C-29 — Address add/edit

| Aspect | Inspection result |
|---|---|
| Purpose | Capture valid delivery location. |
| Navigation | /customer/addresses/new; /customer/addresses/:id/edit |
| Fields and validation | Label 1–50; line1/line2 1–200; optional landmark≤200; city/state1–100; six-digit pincode; lat±90/lng±180; default boolean. |
| Buttons and actions | GPS/manual entry; save/cancel; choose default. |
| API calls | GET/POST /customer/addresses; GET/PATCH/DELETE /customer/addresses/:id |
| Database/local operations | addresses, default selection/soft deletion and idempotency records; snapshots in existing orders/subscriptions not retroactively replaced. |
| Authentication/authorization | CUSTOMER + owned address; serialized default changes; foreign IDs hidden. |
| Expected behavior | Persist owned valid data and return to list/checkout choices. |
| Actual behavior / limits | M-addresses/N-addresses and J06 actual create; native GPS prompt NOT_RUN. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-addresses; N-addresses; J06; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/addresses/addresses_page.dart](apps/mobile/lib/features/addresses/addresses_page.dart); [apps/api/src/modules/addresses/addresses.controller.ts](apps/api/src/modules/addresses/addresses.controller.ts) |

<a id="s-c-30"></a>

### S-C-30 — Payment methods manager

| Aspect | Inspection result |
|---|---|
| Purpose | Original optional customer module. |
| Navigation | No active route |
| Fields and validation | No active form. |
| Buttons and actions | No active operation. |
| API calls | GET /customer/khata/summary; vendors/:id/entries,claims,settlement-options; POST claims; personal-contacts/entries CRUD |
| Database/local operations | Read accepted Vendor ledgers and private personal contacts/entries; claim pending until Vendor confirmation; personal CRUD separate from immutable Vendor ledger. |
| Authentication/authorization | CUSTOMER ownership; claim due/amount/Vendor plan/current account; client cannot credit own commercial ledger. |
| Expected behavior | Approved post-delivery SR-01/SR-02. |
| Actual behavior / limits | Not implemented; direct Vendor UPI/Cash and Vendor reports are different existing features. |
| Loading, empty, success, error | No implemented screen or current API/data lifecycle; loading/empty/success/error therefore NOT_APPLICABLE. Generic error/placeholder or an original mockup is not this screen. |
| Verification status | DEFERRED; relevant evidence M-khata; N-khata; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/khata/customer_khata_page.dart](apps/mobile/lib/features/khata/customer_khata_page.dart); [apps/api/src/modules/khata/khata.controller.ts](apps/api/src/modules/khata/khata.controller.ts) |

<a id="s-c-31"></a>

### S-C-31 — Invite and earn

| Aspect | Inspection result |
|---|---|
| Purpose | Original optional customer module. |
| Navigation | No active route |
| Fields and validation | No active form. |
| Buttons and actions | No active operation. |
| API calls | GET/PUT /me/profile; POST /media purpose PROFILE; media content; account session/legal routes |
| Database/local operations | users name/email/photo/version, media_files, profile request/audit; authenticated phone/roles/status immutable here. |
| Authentication/authorization | Current active account, owner media; vendor/customer entry points share identity, no Admin permission. |
| Expected behavior | Approved post-delivery SR-01/SR-02. |
| Actual behavior / limits | Not implemented; direct Vendor UPI/Cash and Vendor reports are different existing features. |
| Loading, empty, success, error | No implemented screen or current API/data lifecycle; loading/empty/success/error therefore NOT_APPLICABLE. Generic error/placeholder or an original mockup is not this screen. |
| Verification status | DEFERRED; relevant evidence M-profile; N-profile; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/profile/profile_pages.dart](apps/mobile/lib/features/profile/profile_pages.dart); [apps/api/src/modules/profile/profile.controller.ts](apps/api/src/modules/profile/profile.controller.ts) |

<a id="s-c-32"></a>

### S-C-32 — Customer reports and insights

| Aspect | Inspection result |
|---|---|
| Purpose | Original optional customer module. |
| Navigation | No active route |
| Fields and validation | No active form. |
| Buttons and actions | No active operation. |
| API calls | GET/PUT /me/profile; POST /media purpose PROFILE; media content; account session/legal routes |
| Database/local operations | users name/email/photo/version, media_files, profile request/audit; authenticated phone/roles/status immutable here. |
| Authentication/authorization | Current active account, owner media; vendor/customer entry points share identity, no Admin permission. |
| Expected behavior | Approved post-delivery SR-01/SR-02. |
| Actual behavior / limits | Not implemented; direct Vendor UPI/Cash and Vendor reports are different existing features. |
| Loading, empty, success, error | No implemented screen or current API/data lifecycle; loading/empty/success/error therefore NOT_APPLICABLE. Generic error/placeholder or an original mockup is not this screen. |
| Verification status | DEFERRED; relevant evidence M-profile; N-profile; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/profile/profile_pages.dart](apps/mobile/lib/features/profile/profile_pages.dart); [apps/api/src/modules/profile/profile.controller.ts](apps/api/src/modules/profile/profile.controller.ts) |

<a id="s-c-33"></a>

### S-C-33 — Customer app settings

| Aspect | Inspection result |
|---|---|
| Purpose | Session, role, notifications/cache and legal options. |
| Navigation | /account/settings; /common/settings for auth session controls |
| Fields and validation | Confirmation for cache clear/logout/delete; selected held role. |
| Buttons and actions | Preferences; switch role; clear cache; legal/about/help; logout/delete. |
| API calls | GET/PUT /me/profile; POST /media purpose PROFILE; media content; account session/legal routes |
| Database/local operations | users name/email/photo/version, media_files, profile request/audit; authenticated phone/roles/status immutable here. |
| Authentication/authorization | Current active account, owner media; vendor/customer entry points share identity, no Admin permission. |
| Expected behavior | Do not wipe pending work silently or retain previous-account private cache. |
| Actual behavior / limits | M-profile/M-auth/router and storage tests; native all-action journey NOT_RUN. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-profile; N-profile; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/profile/profile_pages.dart](apps/mobile/lib/features/profile/profile_pages.dart); [apps/api/src/modules/profile/profile.controller.ts](apps/api/src/modules/profile/profile.controller.ts) |

<a id="s-c-34"></a>

### S-C-34 — Customer Help/FAQ

| Aspect | Inspection result |
|---|---|
| Purpose | Read published answers and reach support. |
| Navigation | /account/help |
| Fields and validation | Topic/page/published text; no fabricated support details. |
| Buttons and actions | FAQ expand/paginate/refresh/legal; disabled phone/email. |
| API calls | Public FAQ/legal endpoints under /content; see exact controller suffix inventory |
| Database/local operations | Read published app_config CMS FAQ/legal versions; bounded encrypted FAQ cache; no ticket data. |
| Authentication/authorization | Public published legal/FAQ; signed-in route where reached; no private account access through CMS. |
| Expected behavior | FAQs plus available verified contact path. |
| Actual behavior / limits | Source/widget FAQ coverage; contact route incomplete AUD-08; ticket/chat removed. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-help; M-profile; N-content; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/help/help_page.dart](apps/mobile/lib/features/help/help_page.dart); [apps/api/src/modules/content/content.controller.ts](apps/api/src/modules/content/content.controller.ts) |

<a id="s-c-35"></a>

### S-C-35 — Write/read review

| Aspect | Inspection result |
|---|---|
| Purpose | Original ratings/review flow. |
| Navigation | No active route |
| Fields and validation | No active rating/review form or schema. |
| Buttons and actions | No review submit. |
| API calls | GET /customer/vendors,search,favorites; GET /customer/vendors/:id,products,products/:productId,media/:mediaId/content; PUT/DELETE /customer/favorites/:id |
| Database/local operations | Read verified/eligible vendors, audited active plan, PostGIS coverage, products, delivered popularity; favorite/replay writes only. |
| Authentication/authorization | CUSTOMER; vendor KYC VERIFIED + unsuspended + enabled category + effective plan + radius OR pincode; self order denied later. |
| Expected behavior | Post-delivery SR-05. |
| Actual behavior / limits | Not implemented; no Reviews tab, Rating sort or fake counts. |
| Loading, empty, success, error | No implemented screen or current API/data lifecycle; loading/empty/success/error therefore NOT_APPLICABLE. Generic error/placeholder or an original mockup is not this screen. |
| Verification status | DEFERRED; relevant evidence M-discovery; N-discovery; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/discovery/discovery_page.dart](apps/mobile/lib/features/discovery/discovery_page.dart); [apps/api/src/modules/discovery/discovery.controller.ts](apps/api/src/modules/discovery/discovery.controller.ts) |

<a id="s-c-36"></a>

### S-C-36 — Edit profile

| Aspect | Inspection result |
|---|---|
| Purpose | Update shared contact presentation. |
| Navigation | /account/profile/edit |
| Fields and validation | Name nonblank≤120; valid nullable email≤254; owned READY PROFILE image; exact expectedUpdatedAt. |
| Buttons and actions | Upload/remove photo; save/cancel. |
| API calls | GET/PUT /me/profile; POST /media purpose PROFILE; media content; account session/legal routes |
| Database/local operations | users name/email/photo/version, media_files, profile request/audit; authenticated phone/roles/status immutable here. |
| Authentication/authorization | Current active account, owner media; vendor/customer entry points share identity, no Admin permission. |
| Expected behavior | Update only allowed fields; reject identity/role/status mutation/stale version. |
| Actual behavior / limits | M-profile existing tests; native profile suite exact DB-name guard blocked initial run. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-profile; N-profile; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/profile/profile_pages.dart](apps/mobile/lib/features/profile/profile_pages.dart); [apps/api/src/modules/profile/profile.controller.ts](apps/api/src/modules/profile/profile.controller.ts) |

<a id="s-c-37"></a>

### S-C-37 — Favorites

| Aspect | Inspection result |
|---|---|
| Purpose | List favorite eligible Vendors. |
| Navigation | /customer/favorites |
| Fields and validation | Owned Vendor IDs/current discovery context; idempotency. |
| Buttons and actions | Toggle/open/more/refresh. |
| API calls | GET /customer/vendors,search,favorites; GET /customer/vendors/:id,products,products/:productId,media/:mediaId/content; PUT/DELETE /customer/favorites/:id |
| Database/local operations | Read verified/eligible vendors, audited active plan, PostGIS coverage, products, delivered popularity; favorite/replay writes only. |
| Authentication/authorization | CUSTOMER; vendor KYC VERIFIED + unsuspended + enabled category + effective plan + radius OR pincode; self order denied later. |
| Expected behavior | No stale favorite bypass of current KYC/plan/coverage. |
| Actual behavior / limits | M-discovery/N-discovery actual favorite/eligibility checks. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-discovery; N-discovery; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/discovery/discovery_page.dart](apps/mobile/lib/features/discovery/discovery_page.dart); [apps/api/src/modules/discovery/discovery.controller.ts](apps/api/src/modules/discovery/discovery.controller.ts) |

<a id="s-c-38"></a>

### S-C-38 — Link Vendor account prompt

| Aspect | Inspection result |
|---|---|
| Purpose | Consent to previously offline commercial history. |
| Navigation | Customer home → Link vendor accounts |
| Fields and validation | Authenticated mobile match; accept/decline enum; current vendor/record ownership; exact replay key. |
| Buttons and actions | Accept/decline/retry/refresh; expand prompt. |
| API calls | GET /customer/link-requests; POST :id/accept or :id/decline |
| Database/local operations | vendor_customers.user_id updated only on accept; customer_link_decisions + replay; no merge solely by mobile. |
| Authentication/authorization | CUSTOMER verified mobile match, vendor/record scope and current decision; other users denied. |
| Expected behavior | Attach user only after explicit acceptance; decline grants no history. |
| Actual behavior / limits | J06 actual HTTP/link row readback; native linkage assertions and M-customers. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-customers; N-customers; J06; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/customers/customer_links_prompt.dart](apps/mobile/lib/features/customers/customer_links_prompt.dart); [apps/api/src/modules/customers/customers.controller.ts](apps/api/src/modules/customers/customers.controller.ts) |

<a id="s-a-01"></a>

### S-A-01 — Admin login / TOTP enrollment and verify

| Aspect | Inspection result |
|---|---|
| Purpose | Authenticate privileged browser account. |
| Navigation | /login → /totp → / |
| Fields and validation | Email format/≤254; password12–128; six-digit authenticator code; expiring challenge; TOTP replay protection. |
| Buttons and actions | Sign in; reveal enrollment setup where needed; submit code; logout. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | No session before TOTP; forbidden routes/default-deny roles hidden and denied. |
| Actual behavior / limits | A14 and N-admin-auth passed; J02 actual password/TOTP with synthetic preprovisioned Admins; no real password/secret shared. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: POST /admin/auth/login, /totp/verify; GET challenge,me; BFF /auth/*. DB: admin_users/challenges/sessions/auth_events; hashed password and encrypted TOTP secret. Authorization: Public login/challenge + mandatory TOTP, exact origin/CSRF and HttpOnly/SameSite cookies. |

<a id="s-a-02"></a>

### S-A-02 — Admin dashboard

| Aspect | Inspection result |
|---|---|
| Purpose | Read real platform operational totals. |
| Navigation | /dashboard |
| Fields and validation | No writable fields; backend numeric/string totals and server timestamp. |
| Buttons and actions | Navigation and metric presentation. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | Consistent pending-KYC queue count and correctly scoped GMV. |
| Actual behavior / limits | N-dashboard passed its existing assertions; AUD-06 omits PENDING and AUD-11 excludes POS from displayed GMV. No fabricated plan revenue. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: GET /admin/dashboard. DB: Read vendors/users/orders/plan_assignments. Authorization: dashboard.read (SUPER_ADMIN). |

<a id="s-a-03"></a>

### S-A-03 — KYC queue

| Aspect | Inspection result |
|---|---|
| Purpose | List oldest pending manual review cases. |
| Navigation | /kyc |
| Fields and validation | Validated cursor/beforeId; statuses MANUAL_REVIEW/PENDING. |
| Buttons and actions | Open case; next page; reload. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | Both original and re-verification work visible; no private docs for SUPPORT. |
| Actual behavior / limits | Native KYC relevant cases and J04/J10; source private-read restrictions; no automatic provider approval. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: GET /admin/kyc. DB: Read vendor_kyc. Authorization: kyc.review (OPS/SUPER_ADMIN). |

<a id="s-a-04"></a>

### S-A-04 — KYC case / document viewer / decision

| Aspect | Inspection result |
|---|---|
| Purpose | Review evidence and decide latest case. |
| Navigation | /kyc/:id; BFF private-document route |
| Fields and validation | Owned case UUID; VERIFIED/REJECTED enum; reason3–500 nonblank; current submission; CSRF/key. |
| Buttons and actions | Read masked details; document preview/download restrictions; approve/reject; return queue. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | Review records and customer discovery update atomically; retain provider NOT_RUN. |
| Actual behavior / limits | J04 reject/resubmit/approve test-env pass; production guard AUD-01; rollback-injection native test blocked by test role DDL permission. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: GET /admin/kyc/:id; GET /admin/media/:id/content; POST /admin/kyc/:id/decision. DB: vendor_kyc/vendor status, audited media reads/audit/kyc_notices/inbox/outbox. Authorization: kyc.review plus kyc.documents for files. |

<a id="s-a-05"></a>

### S-A-05 — Vendor management list

| Aspect | Inspection result |
|---|---|
| Purpose | Find Vendor account and state. |
| Navigation | /vendors |
| Fields and validation | Bounded search/offset; server ownership/permissions. |
| Buttons and actions | Search/page/open detail. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | Permission-scoped list without private KYC leakage. |
| Actual behavior / limits | N-management native/BFF checks passed; complete GUI sort/keyboard not exercised. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: GET /admin/vendors. DB: Read vendors/users/category/current plan. Authorization: vendors.read. |

<a id="s-a-06"></a>

### S-A-06 — Vendor management detail

| Aspect | Inspection result |
|---|---|
| Purpose | Read account/history and manage state/badges. |
| Navigation | /vendors/:id |
| Fields and validation | Vendor UUID; suspension/reinstatement reason; expected timestamp/version; badge allowlist. |
| Buttons and actions | Suspend/reinstate/edit badges; KYC/plan link if permitted; account order history. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | No SUPPORT writes; suspended Vendor cannot continue unauthorized business. |
| Actual behavior / limits | N-management passed selected real Next/BFF/API/DB assertions; full multi-tab browser journey NOT_RUN. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: GET /admin/vendors/:id; POST suspend/reinstate; PATCH badges. DB: vendors/user/session/device state and management_requests/audit; history reads. Authorization: vendors.read; writes vendors.manage; independent KYC/plan permissions. |

<a id="s-a-07"></a>

### S-A-07 — Customer management list/detail

| Aspect | Inspection result |
|---|---|
| Purpose | Read registered Customer identities and restrict access. |
| Navigation | /customers; /customers/:id |
| Fields and validation | Search/offset/UUID; reason and expected state for block/unblock. |
| Buttons and actions | Find/page/open; block/unblock where authorized; inspect linked/order summaries. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | Only authorized changes; vendor offline record is not a registered account. |
| Actual behavior / limits | N-management passed; native browser all transitions not run. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: GET /admin/customers,/:id; POST block/unblock. DB: users, sessions/devices revocation, linked data read, audit/replay. Authorization: customers.read; customers.manage for write. |

<a id="s-a-08"></a>

### S-A-08 — Categories

| Aspect | Inspection result |
|---|---|
| Purpose | Maintain allowed supply categories/types. |
| Navigation | /categories |
| Fields and validation | Code/name/type/status/order/product-type allowlist; strict body; concurrency/version semantics per controller. |
| Buttons and actions | Create/edit/status/save; reload. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | Only enabled categories usable; no fake utility integration. |
| Actual behavior / limits | Native category functional assertions passed but cleanup/suite result must be read from evidence; no blanket full-screen PASS. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: /admin/categories CRUD per categories.controller.ts. DB: categories and audit/replay behavior. Authorization: categories.manage (OPS/SUPER_ADMIN). |

<a id="s-a-09"></a>

### S-A-09 — Plans catalog editor

| Aspect | Inspection result |
|---|---|
| Purpose | Maintain display prices/names without changing fixed policy. |
| Navigation | /plans |
| Fields and validation | Name/status/popular; three unique monthly/half-yearly/yearly integer prices; expectedUpdatedAt; reason. |
| Buttons and actions | Save/retry; assignment vendor search. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | No forged entitlement or stale overwrite; prices not revenue. |
| Actual behavior / limits | N-plan-admin passed including production BFF forms; A plans unit assertions. Native GUI affordances not all tested. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: GET/PUT /admin/plans(/:id). DB: plans/plan_prices, plan_assignment_requests and audit; fixed caps/features outside body. Authorization: plans.manage (FINANCE/SUPER_ADMIN). |

<a id="s-a-10"></a>

### S-A-10 — Vendor plan assignment / extension / history

| Aspect | Inspection result |
|---|---|
| Purpose | Activate manual SaaS entitlement. |
| Navigation | /plans/vendors/:id |
| Fields and validation | Plan UUID; ISO startsAt/endsAt ordered future end; reason nonblank≤500; current assignment ID for extend; key. |
| Buttons and actions | Assign/extend; history paging; retry same operation. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | Assignment controls commerce at DB time; no fabricated purchase/invoice. |
| Actual behavior / limits | N-plan-admin/N-plan-assignments/N-plans and J05/J07; expiry manipulated as synthetic fixture not elapsed live month. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: GET plan-vendors; vendor plan/history; POST vendor plan-assignments and extension. DB: audited vendor_plan_assignments + current cap, outbox reminders and replay. Authorization: plans.manage. |

<a id="s-a-11"></a>

### S-A-11 — Banners and coupons

| Aspect | Inspection result |
|---|---|
| Purpose | Original/later optional Admin marketing feature. |
| Navigation | No active route |
| Fields and validation | No active form. |
| Buttons and actions | No active write. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | Post-delivery SR-05. |
| Actual behavior / limits | Not implemented; not counted verified. |
| Loading, empty, success, error | No implemented screen or current API/data lifecycle; loading/empty/success/error therefore NOT_APPLICABLE. Generic error/placeholder or an original mockup is not this screen. |
| Verification status | DEFERRED; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |

<a id="s-a-14"></a>

### S-A-14 — Broadcast marketing notifications

| Aspect | Inspection result |
|---|---|
| Purpose | Original/later optional Admin marketing feature. |
| Navigation | No active route |
| Fields and validation | No active form. |
| Buttons and actions | No active write. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | Post-delivery SR-05. |
| Actual behavior / limits | Not implemented; not counted verified. |
| Loading, empty, success, error | No implemented screen or current API/data lifecycle; loading/empty/success/error therefore NOT_APPLICABLE. Generic error/placeholder or an original mockup is not this screen. |
| Verification status | DEFERRED; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |

<a id="s-a-15"></a>

### S-A-15 — Review moderation

| Aspect | Inspection result |
|---|---|
| Purpose | Original/later optional Admin marketing feature. |
| Navigation | No active route |
| Fields and validation | No active form. |
| Buttons and actions | No active write. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | Post-delivery SR-05. |
| Actual behavior / limits | Not implemented; not counted verified. |
| Loading, empty, success, error | No implemented screen or current API/data lifecycle; loading/empty/success/error therefore NOT_APPLICABLE. Generic error/placeholder or an original mockup is not this screen. |
| Verification status | DEFERRED; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |

<a id="s-a-12"></a>

### S-A-12 — CMS / FAQ / legal versions

| Aspect | Inspection result |
|---|---|
| Purpose | Publish English help and immutable legal versions. |
| Navigation | /cms |
| Fields and validation | Topic slug; question1–200; answer1–10000; published boolean; immutable legal version/type/title/text and expected version. |
| Buttons and actions | Create/update/publish FAQ; publish Terms/Privacy; history. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | Safe text rendering and concurrency; no invented legal publication. |
| Actual behavior / limits | Native CMS suite exact test DB guard blocked; source/UI evidence and custom checks if listed; consent freshness AUD-12 is separate. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: GET/PUT /admin/faqs and /admin/legal via content.controller.ts; public content reads. DB: app_config versioned CMS rows; audit/replay. Authorization: cms.manage (OPS/SUPER_ADMIN). |

<a id="s-a-13"></a>

### S-A-13 — App configuration / flags

| Aspect | Inspection result |
|---|---|
| Purpose | Set Android minimum version and bool config. |
| Navigation | /config |
| Fields and validation | Version syntax; ≤50 bounded safe-key boolean flags; expectedUpdatedAt. |
| Buttons and actions | Save; reload. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | Saved flag/min-version policy has defined consumer. |
| Actual behavior / limits | Minimum version consumed by ConfigGate; feature/maintenance flag consumers not found AUD-13. Native suite guard blocked; do not mark flags as behaviorally verified. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: GET/PUT /admin/config; GET /config. DB: app_config mobile policy + audit/replay. Authorization: config.manage (SUPER_ADMIN). |

<a id="s-a-16"></a>

### S-A-16 — Audit log viewer

| Aspect | Inspection result |
|---|---|
| Purpose | Review allowed redacted operation history. |
| Navigation | /audit-logs |
| Fields and validation | Uppercase action ≤64 characters; actorId UUID; beforeId UUID cursor. No date/entity filter implemented. |
| Buttons and actions | Filter/clear/paginate/read; no mutation. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | Default deny other roles, no general KYC/bank free-text leakage. |
| Actual behavior / limits | Native audit suite blocked during Windows private upload-root setup; J12 tests actual authorized list and SUPPORT 403; browser opens list, not every filter/redaction case. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: GET /admin/audit-logs. DB: Read audit_logs with documented redaction. Authorization: audit.read (SUPER_ADMIN). |

<a id="s-a-17"></a>

### S-A-17 — Admin account management

| Aspect | Inspection result |
|---|---|
| Purpose | Create/change privileged account role/state. |
| Navigation | /admins |
| Fields and validation | Email; password12–128 with policy/breach checks; role enum; status; expectedUpdatedAt; reason3–500. |
| Buttons and actions | Create/update role/disable; inspect TOTP enrolled state. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | No privilege escalation, unsafe last-SUPER_ADMIN removal or private export abuse. |
| Actual behavior / limits | Native suite exact DB-name guard blocked initial run; Admin unit/source coverage; J02 fixtures are not account-creation UI acceptance. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: /admin/admins per admin-accounts.controller.ts. DB: admin_users/session revoke and audit/request replay. Authorization: admins.manage (SUPER_ADMIN). |

<a id="s-a-18"></a>

### S-A-18 — Privacy requests / holds / exports

| Aspect | Inspection result |
|---|---|
| Purpose | Operate approved data-subject retention workflow. |
| Navigation | /privacy |
| Fields and validation | User/request UUID; reason; hold/release/export action and exact version; bounded pages. |
| Buttons and actions | List/preview/export/download/place/release hold. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | Only authorized requester/export; hold safety, no ordinary financial delete privilege. |
| Actual behavior / limits | Native suite hardcoded DB guard blocked; source and selected underlying privacy assertions only. No existing subject data exported or deleted. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: /admin/data-requests and its hold/export routes. DB: account_deletions/privacy_exports, guarded retention functions/audit. Authorization: privacy.manage (SUPER_ADMIN). |

<a id="s-a-19"></a>

### S-A-19 — Platform CSV export

| Aspect | Inspection result |
|---|---|
| Purpose | Download aggregate snapshot. |
| Navigation | /reports |
| Fields and validation | Kind PLATFORM_SUMMARY; CSRF/key; bounded existing export contract. |
| Buttons and actions | Export/download; retry same 24-hour snapshot. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | Exact aggregate paise without personal data; no fabricated plan revenue. |
| Actual behavior / limits | N-management/Admin export logic tests where reported; physical browser download not individually exercised. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: POST /admin/reports/exports. DB: Read orders + POS/accounts/KYC/plans; retained request snapshot/audit where implemented. Authorization: reports.export. |

<a id="x-com-01"></a>

### X-COM-01 — Auth session settings

| Aspect | Inspection result |
|---|---|
| Purpose | Switch roles/logout/recover signed-in identity. |
| Navigation | /common/settings |
| Fields and validation | Held role, fresh identity; confirm logout/all sessions. |
| Buttons and actions | Switch/add role; logout/all; deletion entry. |
| API calls | POST /auth/otp/send, /auth/otp/verify, /auth/refresh, /auth/logout; GET /me; POST /me/roles; PUT /me/active-role |
| Database/local operations | users/user_roles, consents, auth_abuse_state, devices, sessions. Server derives identity; refresh rotation/revocation. |
| Authentication/authorization | OTP public; role/session actions authenticated; current account status rechecked. |
| Expected behavior | Session mutations and guards preserve no stale-account link. |
| Actual behavior / limits | M-auth/M-router/N-sessions actual assertions; not every UI lifecycle native tested. |
| Loading, empty, success, error | No independent data-mutation success/empty state. Parent/session/config fetch can still load/fail. Navigation/disabled actions must be distinguished from a backend result. |
| Verification status | SOURCE; relevant evidence M-auth; M-router; N-sessions; J01; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/auth/auth_pages.dart](apps/mobile/lib/features/auth/auth_pages.dart); [apps/api/src/modules/auth/sessions.controller.ts](apps/api/src/modules/auth/sessions.controller.ts) |

<a id="x-v-01"></a>

### X-V-01 — Vendor recurring list/detail/request approval

| Aspect | Inspection result |
|---|---|
| Purpose | Browse schedules and approve Customer requests. |
| Navigation | /vendor/subscriptions; /vendor/customers/subscriptions/:id |
| Fields and validation | Owned subscription version/status/customer filter; rejection reason. |
| Buttons and actions | Open/create/edit/approve/reject/pause/resume/skip/cancel. |
| API calls | GET/POST /vendor/subscriptions; GET/PATCH /vendor/subscriptions/:id; POST :id/approve,reject,pause,resume,skip,cancel; subscription-settings routes |
| Database/local operations | subscriptions/revisions/pauses/skips/requests and customer/product refs; worker outbox/job scheduling; settings/holiday/order snapshots. |
| Authentication/authorization | VENDOR ownership; SUBSCRIPTIONS entitlement on creation/eligible edits, AUTO_ACCEPT separately; version/cutoff. |
| Expected behavior | Pending request activates only with authorized Vendor approval/effective auto. |
| Actual behavior / limits | J07 actual API + M/N subscription coverage. |
| Loading, empty, success, error | Loading: feature busy/progress or skeleton; empty: no matching/available rows and relevant entry CTA; success: backend rows/cached snapshot; error: localized inline failure with refresh/retry as implemented. Offline cache is marked stale, not fresh. Full native lifecycle not exercised for every row. |
| Verification status | SOURCE; relevant evidence M-subscriptions; N-subscriptions; N-subscription-settings; N-subscription-generation; J07/J08; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/subscriptions/vendor_subscriptions_pages.dart](apps/mobile/lib/features/subscriptions/vendor_subscriptions_pages.dart); [apps/api/src/modules/subscriptions/subscriptions.controller.ts](apps/api/src/modules/subscriptions/subscriptions.controller.ts) |

<a id="x-v-02"></a>

### X-V-02 — Vendor payment UPI publication

| Aspect | Inspection result |
|---|---|
| Purpose | Publish customer-facing VPA separately from KYC. |
| Navigation | Khata/payment details editor |
| Fields and validation | Version; publish boolean; VPA required only when publish true; valid VPA; active payment entitlement. |
| Buttons and actions | Publish/unpublish/cancel; show/copy separate details. |
| API calls | GET /vendor/khata, /vendor/khata/:id/entries, /vendor/khata/collections; POST /vendor/khata/:id/opening; POST /vendor/ledger-entries/:id/reverse; POST /vendor/payments; payment-claims confirm/reject |
| Database/local operations | ledger_entries/balances, payments/claims, replay/audit; opening/reversal append, never ordinary financial UPDATE/DELETE. |
| Authentication/authorization | Owned VENDOR + KHATA/payment operation; exact amounts/source integrity and restricted ledger runtime. |
| Expected behavior | No leakage/reuse of verification-only UPI; cash fallback if not published. |
| Actual behavior / limits | M/N Khata cover publication/options; physical UPI app not tested. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-khata; N-khata; N-payments; N-ledger; UAT; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/khata/vendor_khata_page.dart](apps/mobile/lib/features/khata/vendor_khata_page.dart); [apps/api/src/modules/khata/khata.controller.ts](apps/api/src/modules/khata/khata.controller.ts) |

<a id="x-v-03"></a>

### X-V-03 — Document masking / preview

| Aspect | Inspection result |
|---|---|
| Purpose | Prepare already-masked synthetic KYC image. |
| Navigation | Onboarding upload → MaskDocument dialog / attachment preview |
| Fields and validation | File size/type; manual mask rectangle/bytes; no server promise of automated Aadhaar detection. |
| Buttons and actions | Mask/preview/confirm/cancel; replace upload. |
| API calls | GET /vendor/onboarding/categories, /vendor/onboarding; POST /vendor/onboarding/category; PUT /vendor/onboarding/business; POST/GET /vendor/kyc; POST /media |
| Database/local operations | vendors/settings; vendor_kyc revisions; media_files/private files; audit; kyc_notices/notifications on decision. |
| Authentication/authorization | Active held VENDOR; owner-only media; category enabled; review does not grant plan/discovery. |
| Expected behavior | No unmasked real Aadhaar fixture; preserve supplied masking before upload. |
| Actual behavior / limits | Only synthetic previews/widget paths; physical document/masking/device screenshots NOT_RUN. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-onboarding; N-vendors; N-kyc; J03/J04; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/onboarding/onboarding_pages.dart](apps/mobile/lib/features/onboarding/onboarding_pages.dart); [apps/api/src/modules/vendors/vendors.controller.ts](apps/api/src/modules/vendors/vendors.controller.ts) |

<a id="x-v-04"></a>

### X-V-04 — Dashboard product/customer filtered lists

| Aspect | Inspection result |
|---|---|
| Purpose | Preserve selected metric filter/date navigation. |
| Navigation | /vendor/dashboard-milk; /vendor/dashboard-customers; /vendor/dashboard-orders |
| Fields and validation | Date and filter allowlists; current product/customer source. |
| Buttons and actions | Open/edit/back/refresh. |
| API calls | GET /vendor/dashboard; GET /vendor/plan; scoped product/customer/order destinations |
| Database/local operations | Read orders/sales/products/vendor_customers/vendor identity and audited plan state; no business mutation for dashboard. |
| Authentication/authorization | Active VENDOR, owned vendor not suspended; basic dashboard allowed before plan assignment. |
| Expected behavior | Metric link reaches meaningful filtered data, not stale placeholder. |
| Actual behavior / limits | M-dashboard/M-router; module data source checks. No full native tab sequence. |
| Loading, empty, success, error | Loading: submit/upload busy disables conflicting input/actions; empty: initial form, not an empty-list state; success: acknowledge/update model and return or show result; validation/error: field messages plus service failure; ambiguous writes retain exact pending key where controller supports it. All paths require the stated evidence; not every field has a fresh interaction test. |
| Verification status | SOURCE; relevant evidence M-dashboard; N-vendor-dashboard; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/dashboard/dashboard_page.dart](apps/mobile/lib/features/dashboard/dashboard_page.dart); [apps/api/src/modules/dashboard/vendor-dashboard.controller.ts](apps/api/src/modules/dashboard/vendor-dashboard.controller.ts) |

<a id="x-com-02"></a>

### X-COM-02 — About application

| Aspect | Inspection result |
|---|---|
| Purpose | Show build/legal/help identity. |
| Navigation | /account/about |
| Fields and validation | Readonly app identity/version; no user mutation. |
| Buttons and actions | Legal/help links/back. |
| API calls | GET/PUT /me/profile; POST /media purpose PROFILE; media content; account session/legal routes |
| Database/local operations | users name/email/photo/version, media_files, profile request/audit; authenticated phone/roles/status immutable here. |
| Authentication/authorization | Current active account, owner media; vendor/customer entry points share identity, no Admin permission. |
| Expected behavior | Accurate role-neutral app information. |
| Actual behavior / limits | Source/widget profile assertions; no backend feature implied. |
| Loading, empty, success, error | No independent data-mutation success/empty state. Parent/session/config fetch can still load/fail. Navigation/disabled actions must be distinguished from a backend result. |
| Verification status | SOURCE; relevant evidence M-profile; N-profile; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/mobile/lib/features/profile/profile_pages.dart](apps/mobile/lib/features/profile/profile_pages.dart); [apps/api/src/modules/profile/profile.controller.ts](apps/api/src/modules/profile/profile.controller.ts) |

<a id="x-a-01"></a>

### X-A-01 — Admin workspace / permission menu

| Aspect | Inspection result |
|---|---|
| Purpose | Choose authorized Admin operation. |
| Navigation | / |
| Fields and validation | No free-form fields; viewer permissions. |
| Buttons and actions | Navigate/logout; responsive menu. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | No unauthorized nav/action grants; URLs still API-protected. |
| Actual behavior / limits | A14 + native Admin/BFF assertions; not all browser responsive dimensions tested now. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: GET /admin/auth/me. DB: Read admin session/live role. Authorization: Authenticated Admin with nonempty default-deny permissions. |

<a id="x-a-02"></a>

### X-A-02 — Admin authentication redirect/expired state

| Aspect | Inspection result |
|---|---|
| Purpose | Recover missing/expired challenge or session. |
| Navigation | BFF /auth/* redirect states |
| Fields and validation | Origin, credentials, CSRF challenge/session binding. |
| Buttons and actions | Retry sign-in; re-enroll only when allowed. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | No credential on query string/browser API response; meaningful expired/error state. |
| Actual behavior / limits | N-admin-auth production BFF checks + A14; full visual error interaction not run. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: Admin login/challenge/TOTP/logout/me. DB: Admin sessions/challenges and auth events. Authorization: Public entry + server cookie/session checks. |

<a id="x-a-03"></a>

### X-A-03 — Management mutation retry

| Aspect | Inspection result |
|---|---|
| Purpose | Preserve exact Admin operation through ambiguous outcome. |
| Navigation | /management/retry |
| Fields and validation | Server-stored/sealed operation identity and scope; CSRF. |
| Buttons and actions | Retry/cancel/return detail. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | No duplicate or replay after revoked permission. |
| Actual behavior / limits | N-management selected BFF/API/DB retry assertions; no blanket route visual PASS. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: Admin vendor/customer management mutation. DB: management_requests + audit; same key must not apply twice. Authorization: Original management permission rechecked on replay. |

<a id="x-a-04"></a>

### X-A-04 — Plan mutation retry

| Aspect | Inspection result |
|---|---|
| Purpose | Retry exact manual/catalog plan operation. |
| Navigation | /plans/retry |
| Fields and validation | Original sealed payload/key/reason; CSRF/live session. |
| Buttons and actions | Retry/back to plans/assignment. |
| API calls | Admin endpoint declarations and route inventory below; BFF server-side fetch/cookies |
| Database/local operations | Separate admin auth/session/permissions plus domain tables; all domain writes include explicit operation data/reason/audit. |
| Authentication/authorization | AdminGuard default-deny, session, explicit permission, CSRF + exact BFF origin for mutation; hidden nav is not authorization. |
| Expected behavior | Ambiguous response replay does not duplicate assignment or bypass auth. |
| Actual behavior / limits | N-plan-admin production forms/replay coverage. |
| Loading, empty, success, error | Server-rendered fetch; route-specific loading exists only where loading.tsx is provided (dashboard/plans). Empty data rendered by page/list; success read view or BFF result/redirect; errors render service/permission/input feedback. A complete keyboard/browser lifecycle was not run on every Admin page. |
| Verification status | SOURCE; relevant evidence A14; N-admin-auth and related native suites; see individual outcomes, not blanket screen PASS. |
| Source evidence | [apps/admin/src/app](apps/admin/src/app); [apps/api/src/modules/admin-auth/admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) |
| Specific overrides / notes | API: Admin catalog/assignment/extend endpoints. DB: plan_assignment_requests/audit/assignments. Authorization: plans.manage rechecked. |

## Coverage and limitations

The canonical requirement inventory includes 10 common IDs (including the retired language ID), 35 Vendor IDs, 38 Customer IDs and 19 Admin IDs. Additional entries explicitly account for concrete route/dialog/retry pages. All IDs are retained even when removed or deferred; no absent screen receives fabricated API or DB behavior. Public/default API examples are source-traced; where a specific Admin entry lists exact overrides, those override the module overview.

Source state handling is recorded separately from exercised state coverage: widget tests assert selected loading/error/empty/success behavior, but every state on every screen was not manually opened. No native Android emulator/device walkthrough, TalkBack run, actual store/UPI/phone/GPS interaction, live SMS/WhatsApp/FCM, production hosted mutation, automatic KYC provider or SaaS payment was claimed. iOS remains deferred under ADR-025.

The end-to-end journey ledger, exact assertion counts, failed-suite triage, defect reproductions and priorities follow in the Phase 2 sections of SOFTWARE_AUDIT_REPORT.md and the final evidence section below.

## Source-derived exact API method/path inventory

Inherited subscription routes apply to both Vendor and Customer controllers. Controller suffixes below come directly from source declarations; test-only declarations are labeled by source location and are not asserted publicly deployed.

| Controller source | Prefix | Declared method / suffix |
|---|---|---|
| [addresses.controller.ts](apps/api/src/modules/addresses/addresses.controller.ts) | `customer/addresses` | GET `/`; GET `:id`; POST `/`; PATCH `:id`; DELETE `:id` |
| [admin-accounts.controller.ts](apps/api/src/modules/admin-accounts/admin-accounts.controller.ts) | `admin` | GET `admins`; POST `admins`; PATCH `admins/:id`; POST `reports/exports` |
| [admin-auth.controller.ts](apps/api/src/modules/admin-auth/admin-auth.controller.ts) | `admin/auth` | POST `login`; GET `challenge`; POST `totp/verify`; GET `me`; POST `logout` |
| [audit.controller.ts](apps/api/src/modules/audit/audit.controller.ts) | `admin/audit-logs` | GET `/` |
| [otp.controller.ts](apps/api/src/modules/auth/otp.controller.ts) | `auth/otp` | POST `send` |
| [sessions.controller.ts](apps/api/src/modules/auth/sessions.controller.ts) | `auth`, `me` | POST `otp/verify`; POST `refresh`; POST `logout`; GET `.well-known/jwks.json`; GET `/`; POST `roles`; PUT `active-role` |
| [availability.controller.ts](apps/api/src/modules/availability/availability.controller.ts) | `vendor` | GET `availability`; GET `availability/impact`; PATCH `availability`; GET `holidays`; GET `holidays/impact`; POST `holidays`; DELETE `holidays/:id` |
| [catalog.controller.ts](apps/api/src/modules/catalog/catalog.controller.ts) | `vendor/products` | GET `/`; GET `options`; GET `:id`; POST `/`; PATCH `:id`; DELETE `:id`; POST `:id/stock-adjustments` |
| [categories.controller.ts](apps/api/src/modules/categories/categories.controller.ts) | `admin/categories` | GET `/`; POST `/`; PUT `:id` |
| [content.controller.ts](apps/api/src/modules/content/content.controller.ts) | `content`, `admin` | GET `faqs`; GET `legal/:type`; GET `faqs`; GET `legal`; GET `legal/:type`; GET `config`; PUT `faqs/:id`; PUT `legal/:type`; PUT `config` |
| [customers.controller.ts](apps/api/src/modules/customers/customers.controller.ts) | `vendor/customers`, `customer/link-requests` | GET `/`; GET `:id`; POST `/`; PATCH `:id`; GET `/`; POST `:id/accept`; POST `:id/decline` |
| [dashboard.controller.ts](apps/api/src/modules/dashboard/dashboard.controller.ts) | `admin/dashboard` | GET `/` |
| [vendor-dashboard.controller.ts](apps/api/src/modules/dashboard/vendor-dashboard.controller.ts) | `vendor/dashboard` | GET `/` |
| [discovery.controller.ts](apps/api/src/modules/discovery/discovery.controller.ts) | `customer` | GET `vendors`; GET `search`; GET `favorites`; GET `vendors/:id`; GET `vendors/:id/products`; GET `vendors/:id/products/:productId`; GET `vendors/:id/media/:mediaId/content`; PUT `favorites/:id`; DELETE `favorites/:id` |
| [home.controller.ts](apps/api/src/modules/home/home.controller.ts) | `customer/home` | GET `/` |
| [idempotency-test.controller.ts](apps/api/src/modules/idempotency/idempotency-test.controller.ts) | `test/idempotency` | POST `orders` |
| [khata.controller.ts](apps/api/src/modules/khata/khata.controller.ts) | `customer`, `vendor` | GET `khata/vendors/:id/settlement-options`; GET `khata/summary`; GET `khata/vendors/:id/entries`; GET `khata/vendors/:id/claims`; POST `khata/vendors/:id/claims`; GET `personal-contacts`; GET `personal-contacts/:id`; POST `personal-contacts`; PATCH `personal-contacts/:id`; DELETE `personal-contacts/:id`; GET `personal-entries`; GET `personal-entries/:id`; POST `personal-entries`; PATCH `personal-entries/:id`; DELETE `personal-entries/:id`; GET `khata`; GET `khata/collections`; POST `khata/:id/opening`; POST `ledger-entries/:id/reverse`; GET `khata/payment-details`; PATCH `khata/payment-details`; GET `khata/:id/entries`; GET `payment-claims`; POST `payment-claims/:id/confirm`; POST `payment-claims/:id/reject` |
| [kyc.controller.ts](apps/api/src/modules/kyc/kyc.controller.ts) | `vendor/kyc`, `admin/kyc` | PUT `/`; GET `/`; GET `notices`; POST `/`; GET `/`; GET `:id`; POST `:id/decision` |
| [payments.controller.ts](apps/api/src/modules/ledger/payments.controller.ts) | `vendor/payments` | POST `/`; GET `summary`; GET `/` |
| [management.controller.ts](apps/api/src/modules/management/management.controller.ts) | `admin` | GET `vendors`; GET `vendors/:id`; GET `customers`; GET `customers/:id`; POST `vendors/:id/suspend`; POST `vendors/:id/reinstate`; PATCH `vendors/:id`; POST `customers/:id/block`; POST `customers/:id/unblock` |
| [media.controller.ts](apps/api/src/modules/media/media.controller.ts) | `media`, `admin/media` | POST `/`; GET `:id/content`; GET `:id/content` |
| [notifications.controller.ts](apps/api/src/modules/notifications/notifications.controller.ts) | `/` | GET `notifications`; POST `notifications/read`; DELETE `notifications`; GET `me/notification-prefs`; PUT `me/notification-prefs`; PUT `me/devices/current` |
| [orders.controller.ts](apps/api/src/modules/orders/orders.controller.ts) | `customer/orders`, `vendor/orders`, `vendor/deliveries` | GET `options`; POST `quote`; POST `/`; POST `:id/reorder`; GET `/`; GET `:id`; POST `:id/cancel`; GET `/`; GET `:id`; POST `:id/transitions`; GET `/` |
| [plans.controller.ts](apps/api/src/modules/plans/plans.controller.ts) | `vendor`, `admin` | GET `plans`; GET `plan`; GET `plans`; PUT `plans/:id`; GET `plan-vendors`; GET `vendors/:id/plan-history`; GET `vendors/:id/plan`; POST `vendors/:id/plan-assignments`; POST `vendors/:id/plan-assignments/:assignmentId/extend` |
| [account-deletion.controller.ts](apps/api/src/modules/privacy/account-deletion.controller.ts) | `me/deletion` | GET `/`; POST `otp`; POST `/` |
| [admin-privacy.controller.ts](apps/api/src/modules/privacy/admin-privacy.controller.ts) | `admin/data-requests` | GET `/`; POST `/`; POST `:id/hold`; GET `:id/export` |
| [profile.controller.ts](apps/api/src/modules/profile/profile.controller.ts) | `me/profile` | GET `/`; PUT `/` |
| [report-exports.controller.ts](apps/api/src/modules/reports/report-exports.controller.ts) | `vendor/reports/exports` | POST `/`; GET `:id`; GET `:id/download` |
| [reports.controller.ts](apps/api/src/modules/reports/reports.controller.ts) | `vendor/reports` | GET `summary`; GET `sales-daily`; GET `products` |
| [sales.controller.ts](apps/api/src/modules/sales/sales.controller.ts) | `vendor/sales` | POST `/`; GET `/`; GET `:id` |
| [subscription-settings.controller.ts](apps/api/src/modules/subscriptions/subscription-settings.controller.ts) | `vendor/settings` | GET `/`; PATCH `/`; GET `subscription-customers` |
| [subscriptions.controller.ts](apps/api/src/modules/subscriptions/subscriptions.controller.ts) | `vendor/subscriptions`, `customer/subscriptions`, `customer/vendors` | GET `/`; GET `:id`; PATCH `:id`; POST `:id/pause`; POST `:id/resume`; POST `:id/cancel`; POST `:id/skip`; POST `/`; POST `:id/approve`; POST `:id/reject`; GET `:id/statement`; POST `/`; GET `:id/subscription-plans` |
| [vendors.controller.ts](apps/api/src/modules/vendors/vendors.controller.ts) | `vendor` | GET `settings/profile`; PUT `settings/business`; PUT `settings/delivery`; GET `settings/service-area`; PUT `settings/service-area`; GET `onboarding/categories`; GET `onboarding`; POST `onboarding/category`; PUT `onboarding/business` |

## Initial Phase 2 per-module evidence ledger

This table preserves the initial run; rerun and additional probe outcomes below supersede only explicitly repeated assertions. Failed tests are not silently dropped.

| Evidence ID | Outcome | Assertion detail |
|---|---|---|
| M-accessibility_test | widget/fixture assertions | `[["accessibility_test.dart", "success", 9]]` |
| M-addresses | widget/fixture assertions | `[["addresses_test.dart", "success", 10]]` |
| M-auth | widget/fixture assertions | `[["session_controller_test.dart", "success", 12], ["auth_pages_test.dart", "success", 4]]` |
| M-availability | widget/fixture assertions | `[["availability_test.dart", "success", 11]]` |
| M-checkout | widget/fixture assertions | `[["checkout_test.dart", "success", 9]]` |
| M-customers | widget/fixture assertions | `[["customers_test.dart", "success", 12], ["customer_links_disposal_test.dart", "success", 1], ["customer_links_test.dart", "success", 8]]` |
| M-dashboard | widget/fixture assertions | `[["dashboard_test.dart", "success", 13]]` |
| M-deliveries | widget/fixture assertions | `[["deliveries_test.dart", "success", 14]]` |
| M-discovery | widget/fixture assertions | `[["discovery_test.dart", "success", 11]]` |
| M-help | widget/fixture assertions | `[["help_test.dart", "success", 9]]` |
| M-home | widget/fixture assertions | `[["home_test.dart", "success", 11]]` |
| M-khata | widget/fixture assertions | `[["customer_khata_test.dart", "success", 15], ["vendor_khata_test.dart", "success", 9]]` |
| M-notifications | widget/fixture assertions | `[["notifications_test.dart", "success", 8], ["order_notifications_test.dart", "success", 5]]` |
| M-onboarding | widget/fixture assertions | `[["onboarding_test.dart", "success", 10]]` |
| M-orders | widget/fixture assertions | `[["customer_orders_test.dart", "success", 9], ["orders_test.dart", "success", 9]]` |
| M-plans | widget/fixture assertions | `[["plans_test.dart", "success", 11]]` |
| M-privacy | widget/fixture assertions | `[["account_deletion_test.dart", "success", 4]]` |
| M-products | widget/fixture assertions | `[["products_test.dart", "success", 12]]` |
| M-profile | widget/fixture assertions | `[["profile_test.dart", "success", 10]]` |
| M-reports | widget/fixture assertions | `[["reports_test.dart", "success", 8]]` |
| M-router | widget/fixture assertions | `[["deep_links_test.dart", "success", 2], ["guards_test.dart", "success", 7], ["app_router_test.dart", "success", 6]]` |
| M-sales | widget/fixture assertions | `[["sales_test.dart", "success", 10]]` |
| M-service_area | widget/fixture assertions | `[["service_area_test.dart", "success", 4]]` |
| M-services | widget/fixture assertions | `[["services_test.dart", "success", 8]]` |
| M-settings | widget/fixture assertions | `[["vendor_settings_test.dart", "success", 7]]` |
| M-subscriptions | widget/fixture assertions | `[["customer_subscriptions_test.dart", "success", 8], ["vendor_subscriptions_test.dart", "success", 10]]` |
| N-account-deletion | failed | `["failed", {"failed": 6}]` |
| N-addresses | passed | `["passed", {"passed": 7}]` |
| N-admin-accounts | failed | `["failed", {"failed": 7}]` |
| N-admin-auth | passed | `["passed", {"passed": 9}]` |
| N-admin-privacy | failed | `["failed", {"failed": 9}]` |
| N-audit | failed | `["failed", {"failed": 6}]` |
| N-availability | passed | `["passed", {"passed": 8}]` |
| N-catalog | passed | `["passed", {"passed": 10}]` |
| N-categories | focused | `["focused", {"passed": 6, "pending": 1}]` |
| N-content | failed | `["failed", {"failed": 7}]` |
| N-customers | failed | `["failed", {"passed": 7, "failed": 1}]` |
| N-dashboard | passed | `["passed", {"passed": 4}]` |
| N-deliveries | passed | `["passed", {"passed": 10}]` |
| N-discovery | passed | `["passed", {"passed": 5}]` |
| N-home | passed | `["passed", {"passed": 6}]` |
| N-khata | passed | `["passed", {"passed": 17}]` |
| N-kyc | failed | `["failed", {"passed": 8, "failed": 1, "pending": 1}]` |
| N-ledger | failed | `["failed", {"passed": 10, "failed": 1}]` |
| N-management | passed | `["passed", {"passed": 6}]` |
| N-media | failed | `["failed", {"failed": 9}]` |
| N-notifications | passed | `["passed", {"passed": 13}]` |
| N-orders | passed | `["passed", {"passed": 17}]` |
| N-otp | failed | `["failed", {"failed": 8, "passed": 1}]` |
| N-payments | passed | `["passed", {"passed": 7}]` |
| N-plan-admin | passed | `["passed", {"passed": 4}]` |
| N-plan-assignments | passed | `["passed", {"passed": 9}]` |
| N-plans | passed | `["passed", {"passed": 12}]` |
| N-profile | failed | `["failed", {"failed": 5}]` |
| N-report-exports | passed | `["passed", {"passed": 7}]` |
| N-reports | passed | `["passed", {"passed": 8}]` |
| N-sales | passed | `["passed", {"passed": 10}]` |
| N-sessions | passed | `["passed", {"passed": 8}]` |
| N-subscription-generation | passed | `["passed", {"passed": 11}]` |
| N-subscription-settings | passed | `["passed", {"passed": 8}]` |
| N-subscriptions | passed | `["passed", {"passed": 13}]` |
| N-vendor-dashboard | passed | `["passed", {"passed": 7}]` |
| N-vendor-settings | failed | `["failed", {"failed": 7}]` |
| N-vendors | failed | `["failed", {}]` |

## Final Phase 2 execution ledger

Executed on 9 December 2026. This extends the Phase 1 source analysis. **No application source, existing tests, schema, existing environment configuration or task status was edited.** Audit-only scripts/logs are ignored under `build/software-audit/phase2/`. An empty, separately named PostgreSQL database, synthetic users/businesses and dedicated test-only roles/grants were created for connected verification; existing application database rows/grants were not changed. The operator URL came from the existing ignored operator configuration and was not published. Test credentials remain in an ignored access-restricted state file.

Screen coverage: **102 canonical screen IDs plus 10 concrete dialogs/routes/sections = 112 inspection records**, including explicit removed/deferred/absent entries. The inspection records above document every screen's purpose, navigation, fields/validation, actions, API/data operations, auth boundaries, expected/actual behavior and states. SOURCE means inspected implementation, not a manually completed screen. Each test below covers its asserted behavior only.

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

## Actual Admin browser observations

The table concerns navigation/content/denial only. Screenshot names correspond to each row; authenticated mutations and error-state submissions are not inferred.

| Screenshot | Viewer | Requested route | Observed path | Expected state | Result | Horizontal overflow |
|---|---|---|---|---|---|---|
| `admin-browser/01.png` | ANONYMOUS | `/login` | `/login` | content | PASS | False |
| `admin-browser/02.png` | ANONYMOUS | `/totp` | `/login` | login | PASS | False |
| `admin-browser/03.png` | ANONYMOUS | `/dashboard` | `/login` | login | PASS | False |
| `admin-browser/04.png` | SUPER_ADMIN | `/` | `/` | content | PASS | False |
| `admin-browser/05.png` | SUPER_ADMIN | `/dashboard` | `/dashboard` | content | PASS | False |
| `admin-browser/06.png` | SUPER_ADMIN | `/kyc` | `/kyc` | content | PASS | False |
| `admin-browser/07.png` | SUPER_ADMIN | `/kyc/:caseId` | `/kyc/:caseId` | content | PASS | False |
| `admin-browser/08.png` | SUPER_ADMIN | `/vendors` | `/vendors` | content | PASS | False |
| `admin-browser/09.png` | SUPER_ADMIN | `/vendors/:vendorId` | `/vendors/:vendorId` | content | PASS | False |
| `admin-browser/10.png` | SUPER_ADMIN | `/customers` | `/customers` | content | PASS | False |
| `admin-browser/11.png` | SUPER_ADMIN | `/customers/:customerId` | `/customers/:customerId` | content | PASS | False |
| `admin-browser/12.png` | SUPER_ADMIN | `/categories` | `/categories` | content | PASS | False |
| `admin-browser/13.png` | SUPER_ADMIN | `/plans` | `/plans` | content | PASS | False |
| `admin-browser/14.png` | SUPER_ADMIN | `/plans/vendors/:vendorId` | `/plans/vendors/:vendorId` | content | PASS | False |
| `admin-browser/15.png` | SUPER_ADMIN | `/reports` | `/reports` | content | PASS | False |
| `admin-browser/16.png` | SUPER_ADMIN | `/cms` | `/cms` | content | PASS | False |
| `admin-browser/17.png` | SUPER_ADMIN | `/config` | `/config` | content | PASS | False |
| `admin-browser/18.png` | SUPER_ADMIN | `/admins` | `/admins` | content | PASS | False |
| `admin-browser/19.png` | SUPER_ADMIN | `/privacy` | `/privacy` | content | PASS | False |
| `admin-browser/20.png` | SUPER_ADMIN | `/audit-logs` | `/audit-logs` | content | PASS | False |
| `admin-browser/21.png` | SUPER_ADMIN | `/management/retry` | `/management/retry` | recovery | PASS | False |
| `admin-browser/22.png` | SUPER_ADMIN | `/plans/retry` | `/plans/retry` | recovery | PASS | False |
| `admin-browser/23.png` | SUPPORT | `/vendors` | `/vendors` | content | PASS | False |
| `admin-browser/24.png` | SUPPORT | `/kyc` | `/kyc` | denied | PASS | False |
| `admin-browser/25.png` | SUPPORT | `/admins` | `/admins` | denied | PASS | False |
| `admin-browser/26.png` | SUPPORT_MOBILE | `/vendors` | `/vendors` | content | PASS | False |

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
