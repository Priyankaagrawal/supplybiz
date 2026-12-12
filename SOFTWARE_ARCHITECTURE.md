# Supply Biz — existing software architecture

Analysis date: 9 December 2026. Scope: existing implementation and original requirements, with no application-code changes. Companion files: [audit findings](SOFTWARE_AUDIT_REPORT.md), [Vendor workflow](VENDOR_WORKFLOW.md), [Customer workflow](CUSTOMER_WORKFLOW.md), [requirement checklist](REQUIREMENT_CHECKLIST.md).

## 1. What this product actually is

Supply Biz has **one Flutter application for both Vendors and Customers**, plus a separate browser-based Admin application. A mobile user can hold both roles and explicitly switch the active role without another login. Vendor and Customer are not separate installed applications, databases, or authentication systems. Admin identities have a separate password/TOTP/session system and permission model.

The original source is [SupplyBiz_Milk_Vendor_Customer_App_Project_Document.docx](SupplyBiz_Milk_Vendor_Customer_App_Project_Document.docx), v1.0, October 2026, with 304 nonempty Word paragraphs, including table-cell paragraphs. Its SHA-256 is `9a3b1201c71dce607829ebe527977321c62b6eefe89ef9174f74bec0094c83e3`. [Wireframe.png](Wireframe.png) supplies twelve customer reference screens. The current HTML design references are under [docs/mockups](docs/mockups).

The OG describes a larger product than the approved delivery. [DECISIONS](docs/05-ai-development/DECISIONS.md), [DELIVERY_SCOPE](docs/05-ai-development/DELIVERY_SCOPE.md), [SRS](docs/02-requirements/SRS.md), [USER_STORIES](docs/02-requirements/USER_STORIES.md), and [SCOPE](docs/01-business/SCOPE.md) resolve how it was subsequently changed. This audit preserves the OG feature inventory rather than silently deleting deferred requirements.

## 2. Runtime structure

```mermaid
flowchart LR
    V[Vendor role] --> M[Single Flutter app]
    C[Customer role] --> M
    M <--> L[Encrypted local SQLite and secure token storage]
    M -->|HTTPS JSON /api/v1| A[NestJS API]
    U[Admin browser] --> N[Next.js server / BFF]
    N -->|Admin session + CSRF| A
    A <--> P[(PostgreSQL + PostGIS)]
    A <--> F[Private persistent server files]
    W[NestJS worker process] <--> P
    W --> G[FCM HTTP v1]
    G --> M
    A --> S[SMSGatewayHub SMS provider]
```

The worker is a separate process, not implied by starting the API. It dispatches the transactional outbox, generates subscription orders, schedules ledger reconciliation and performs cleanup/retention work. An API readiness response checks database/storage, not all worker jobs or external providers.

### Repository and tools

| Area | Existing source | Actual technology / responsibility |
|---|---|---|
| Mobile | `apps/mobile` | Flutter/Dart, Riverpod, go_router, Dio, generated Dart API models, English ARB/intl |
| Shared UI | `packages/ui_kit` | Manrope, theme/tokens, reusable buttons/forms/cards/navigation/state widgets |
| Device coordination | `packages/device_coordination` | Android coordination of foreground/background session/storage operations |
| Backend | `apps/api` | NestJS 10 modular monolith, Prisma 5, PostgreSQL/PostGIS, class-validator DTOs |
| Worker | `apps/api/src/worker.ts` | Same module graph, separate application context and durable job consumers |
| Admin | `apps/admin` | Next.js 16 App Router, React 19, TypeScript, Tailwind; server pages and narrow client forms |
| Contract | `contracts/openapi.yaml` | API contract generated from Nest Swagger metadata |
| API clients | `packages/api_client`, `packages/ts-client` | Generated Dart/Dio client and TypeScript OpenAPI types; Admin uses openapi-fetch |
| Tooling | `tools`, root manifests | pnpm/Turborepo for JS, Dart workspace/melos, code generation, focused/native test runners |
| Specifications | `docs/01-business` through `docs/08-deployment-operations` | Requirements, decisions, screen behavior, architecture, tests and operational evidence |

Installed/package versions and prior toolchain evidence are not a fresh dependency-security assessment. The declared mobile version remains `0.1.0+1`; a debug APK is not a production release.

## 3. Frontend architecture and screen inventory

`bootstrap.dart` validates environment/flavor settings, initializes dates and encrypted storage, optionally initializes Firebase, and starts `SupplyBizApp(enableAuth:true, enableConfig:true)`. The root session bridge loads API config and restores/revalidates authentication. `ConfigGate` provides the actual blocking update screen; the existence of a routing placeholder for an update destination alone does not mean this flow is missing.

Navigation is in [routes.dart](apps/mobile/lib/core/router/routes.dart), [app_router.dart](apps/mobile/lib/core/router/app_router.dart), [guards.dart](apps/mobile/lib/core/router/guards.dart) and `routing_controller.dart`. A stateful shell preserves role-tab navigation. Some editors and action sheets are imperative modal navigation rather than distinct named routes.

| Role/module | Existing screens and actions | Main source |
|---|---|---|
| Common auth | Startup/splash, mobile + consent, OTP, change number, role selection/switch, session settings/logout | `features/auth`, `core/router`, `core/config` |
| Vendor onboarding | Category, business/address/photo, masked-document handling, KYC/bank submission, status and re-verification | `features/onboarding` |
| Vendor dashboard | Identity/verification header, date selector, orders/sales/stock/customer totals, quick actions | `features/dashboard` |
| Vendor products | Search/filter list, add/edit, image, active state, stock adjustment, soft delete | `features/products` |
| Vendor customers | Search/filter, add/edit, contact and activation state, linkage indication; activity integration incomplete | `features/customers` |
| Vendor orders | List/filter/search/date, detail, reject/accept/preparing/out/deliver/fail, collection input | `features/orders` |
| Vendor delivery | Date/status list, contact/action controls, offline sync queue/conflict handling | `features/deliveries` |
| Vendor POS | Walk-in/customer sale, product/quantity/rate, paid/balance, persisted retry queue | `features/sales` |
| Vendor subscriptions | List, create existing/new customer, detail/edit, approve/reject, pause/resume/skip/cancel, settings | `features/subscriptions` |
| Vendor availability | Same-day availability, impact confirmation, pause/resume, holiday create/list/delete | `features/availability` |
| Vendor Khata | Accounts/dues, customer ledger, opening/reversal, collections, payment records and claim decisions | `features/khata` |
| Vendor reports | Range summary, daily/product tables, CSV request/download/share | `features/reports` |
| Vendor plans | Catalog, tier/features/cap/validity, renewal guidance; no in-app SaaS purchase | `features/plans` |
| Vendor settings | Business, KYC re-verification, delivery charges/minimum/slots/cutoff, separate published payment UPI | `features/settings`, `features/service_area` |
| Customer home | Location, category/search entry, today's deliveries, vendor-link consent | `features/home`, `features/customers` |
| Customer discovery | Nearby/Popular, favorites, vendor Products/Subscription/About, product details | `features/discovery` |
| Customer shopping | Single-vendor cart, replace-cart confirmation, new order, saved address/date/slot/POD checkout | `features/checkout`, `features/discovery/cart_controller.dart` |
| Customer orders | Ongoing/delivered/cancelled lists, details/timeline/contact, NEW-only cancellation, reorder preview | `features/orders` |
| Customer subscriptions | Vendor options, request/create, manage pause/skip/quantity/days/slot/cancel, delivered statement | `features/subscriptions` |
| Customer Khata | Combined/vendor/personal summary, vendor ledger, personal contacts/entries, cash/UPI claims | `features/khata` |
| Customer addresses | List/add/edit/default/delete, coordinate/GPS capture | `features/addresses` |
| Customer services | Supply category directory and unavailable-category treatment | `features/services` |
| Shared support | Profile/photo/email, account settings, legal versions, FAQs, notifications/preferences, deletion | `features/profile`, `help`, `notifications`, `privacy` |

Vendor tabs: Home / Orders / Products / Customers / More. Customer tabs: Home / Orders / Khata / Services / Profile. The OG Money tab was intentionally removed from the current delivery. Twenty-six mobile feature directories exist. Named-route inventory is included below; screens such as stock adjustment, payment claim and subscription editors may instead be dialogs or pushed widgets.

## 4. API architecture and boundaries

The global prefix is `/api/v1`, set in `apps/api/src/bootstrap.ts`. Root `/` returning 404 is not an API health failure. Global validation enables transform, whitelist and rejection of unknown fields. Problems map to redacted error codes/request IDs. Public OTP/config/legal reads differ from session-authorized business endpoints. Admin routes are protected by an explicit default-deny permission guard, with CSRF on writes.

| Domain | Endpoint families (prefix `/api/v1`) | Business and persistence implementation |
|---|---|---|
| Identity | `/auth/otp/send`, `/auth/otp/verify`, `/auth/refresh`, `/auth/logout`, `/me`, role endpoints | `modules/auth` → users, roles, consents, devices, sessions, abuse state |
| Profile/privacy | `/me/profile`, `/me/deletion` and `/me/deletion/otp` | `profile`, `privacy` → users, media, deletion queue; see controller inventory for exact deletion suffixes |
| Onboarding/KYC | `/vendor/*` onboarding/profile/service-area, `/vendor/kyc*`, `/admin/kyc*` | `vendors`, `kyc`, `media` → vendors/settings, KYC revisions, notices/audit/files |
| Products | `/vendor/products`, `/:id`, `/:id/stock-adjustments`, `/options` | `catalog` → products, stock_movements, product subscription references |
| Customers/linking | `/vendor/customers`, `/customer/link-requests*` | `customers` → vendor_customers, customer_link_decisions |
| Customer location/discovery | `/customer/addresses`, `/customer/home`, `/customer/vendors*`, favorites | `addresses`, `home`, `discovery` → addresses, PostGIS/vendor eligibility, favorites |
| Orders | `/customer/orders/{options,quote}`, placement/list/detail/cancel/reorder; `/vendor/orders/:id/transitions` | `orders`, `delivery-effects` → orders/items/timeline/requests; delivery transaction also stock + ledger + receipt |
| Delivery | `/vendor/deliveries` | Order-derived delivery list; no separate delivery-driver/GPS subsystem |
| Recurring supply | `/vendor/subscriptions*`, `/customer/subscriptions*`, vendor subscription settings | `subscriptions` → schedules/revisions/pauses/skips/references + generated orders |
| Availability | Vendor availability/holiday routes | `availability` → vendor_settings, vendor_holidays, cancellations/timeline/notices |
| POS | `/vendor/sales*` | `sales` → sales/items, stock movements, linked-customer debit/credit |
| Khata/payments | Vendor Khata/ledger/payment/claim endpoints; customer Khata/personal-contact/entry/claim endpoints | `khata`, `ledger` → immutable ledger, balances, payments, claims, personal records |
| Reports | Vendor report summaries/daily/products/exports; `/admin/reports/export` | SQL-derived exact totals and retained CSV snapshot |
| Plans | Vendor plans/current plan; admin catalog/assignment/extension/history | `plans` → catalog/prices, audited assignments, request identities, reminders |
| Notifications | `/notifications`, `/notifications/read`, `/me/devices/current`, `/me/notification-prefs` | `notifications` → role inbox, pushes and outbox jobs |
| Administration | `/admin/auth*`, vendors/customers, categories, CMS/config, admins, privacy, audit | Separate authorization and audit boundaries across Admin services |

There are 35 controller source files and 188 HTTP method decorators, including inherited routes and test-only controller code. These numbers are source inventory, **not a claim that 188 production endpoints were individually exercised**. The controller-prefix appendix below is the exact source-derived grouping; abbreviated examples in the table are not new endpoint definitions.

## 5. Database design and financial integrity

The authoritative schema is [schema.prisma](apps/api/src/prisma/schema.prisma); raw SQL migrations add constraints, indexes, geo maintenance and protected financial/retention functions beyond Prisma models. There are **65 models and 49 migrations**. A read-only metadata transaction against the credentials in `apps/api/.env` confirmed all 65 model tables, all 572 mapped scalar columns, all 49 applied migrations and PostGIS. No rows containing customer/KYC data were read for that probe.

| Data group | Important tables | Relationship / rule |
|---|---|---|
| Mobile identity | users, user_roles, consents, sessions, devices, auth_abuse_state, user_preferences | One identity may hold both roles. `active_role` lives on the user, so it is account state, not a separate role per token/device. |
| Admin identity | admin_users, admin_auth_challenges, admin_sessions, admin_auth_events | Separate identity namespace, Argon2id password, encrypted TOTP secret, opaque sessions |
| Vendor identity | vendors, vendor_kyc, kyc_notices, vendor_settings, vendor_service_pincodes, vendor_holidays | One vendor profile per user; each KYC revision retains review state and document references |
| Vendor/customer bridge | vendor_customers, customer_link_decisions, customer_subscription_links | Vendor-owned offline record can exist without a registered user; accepted linkage grants account access |
| Address/discovery | addresses, favorites, categories | Saved addresses are customer-owned; PostGIS geography supports distance/radius checks |
| Catalog/inventory | products, stock_movements, product_subscription_links | Pack stock, decimal unit size, MOQ and active/deleted state; audit stock movements |
| Orders | orders, order_items, order_status_events, order_requests | Vendor/customer-scoped snapshot of prices/items/address, status/version, permanent mutation replay identity |
| Subscriptions | subscriptions, subscription_revisions, subscription_pauses, subscription_skips, subscription_requests | Effective-date revisions plus calendar exceptions; generated orders refer to subscription |
| Generation/jobs | subscription_generation_runs, subscription_schedule_state, job_runs, outbox_events | Durable leased retry/catch-up; no in-memory-only schedule assumption |
| Financial sources | sales, sale_items, payments, payment_claims | POS receipts, external payment records, customer claims requiring vendor decision |
| Ledger | ledger_entries, ledger_balances, ledger_reconciliation_findings | Append-only debit/credit and reversals; materialized balances and reconciliation |
| Personal Khata | personal_contacts, personal_entries, khata_requests | Private lending/borrowing records, not authority to modify a vendor ledger |
| Plans | plans, plan_prices, vendor_plan_assignments, plan_assignment_requests | Actual audited assignment controls entitlement, not displayed price or a fabricated default tier |
| Files/content/audit | media_files, media_access_events, app_config, audit_logs, management_requests | Private file metadata/access audit; CMS/config; reasoned admin operations |
| Notifications | notifications, notification_pushes | Role-scoped inbox, deduplicated source keys, device push attempts |
| Privacy/export | account_deletions, privacy_exports, report_exports | Deadline/holds, export metadata or bounded expiring CSV content |

Money uses integer paise: `BigInt`/PostgreSQL BIGINT for aggregate financial sources, with decimal-string transport where necessary. Product prices use bounded integers; quantities are integer packs, while unit size/milk volume uses decimal arithmetic. Device date is not the authority for business cutoffs; backend uses IST dates and server/DB time.

Delivery completion is one transaction: validate version/status → verify ledger privileges → decrement product stock and append movement → post full order DEBIT → optionally record collected external payment and CREDIT → update status/timeline → enqueue operational notice. Linked POS similarly posts debit/paid credit; anonymous POS must be fully paid. A payment claim alone never credits the ledger. Corrections append reversals instead of editing financial history.

**Operational finding:** the configured local database account currently has permissions that `LedgerService.assertPrivileges` rejects (`can_insert=true`, `unsafe=true`). Table existence/migrations therefore do not establish a working financial workflow. See AUD-02.

## 6. Authentication, authorization and sensitive information

### Mobile authentication

1. Indian mobile format, consent and installation/device ID accompany an OTP request.
2. OTP challenges are purpose-bound, HMAC-protected and persisted in PostgreSQL abuse/challenge state. Send/attempt/expiry controls are enforced server-side.
3. Login consumes OTP, creates or retrieves the user, records initial consent for a new account, creates a device/session, and issues a 15-minute Ed25519 JWT plus a rotating 30-day opaque refresh token.
4. Backend authentication checks current user/session state, not only JWT signature. Reuse of a refresh token revokes its family.
5. Role selection adds a permitted mobile role or selects one already held. Feature services recheck active role, ownership, suspension and entitlement. Client route guards provide UX, not security authority.
6. Access tokens stay in memory; refresh token and encryption keys use secure storage. Logout fences late requests, revokes session/device push state and wipes local user data.

Development fixed OTP mode exists only for explicit development configuration (ADR-036); it is not real SMS evidence. SMSGatewayHub has a production/staging adapter but live approved DLT/handset delivery is not established by this audit. WhatsApp's provider explicitly throws unavailable, although a button exists.

### Admin authentication/authorization

Admin login uses email/password, mandatory six-digit authenticator TOTP and replay-protected TOTP steps; it is not the mobile SMS OTP. The Next BFF stores HttpOnly/SameSite cookies, validates its exact configured origin and CSRF, and calls the API with server-held credentials. API-side permissions are default-deny:

| Admin role | Active permissions |
|---|---|
| SUPER_ADMIN | All active admin operations: accounts, config, audit, privacy, KYC, vendor/customer management, orders read, catalog/CMS, plans and reports |
| OPS | KYC/document review, vendor/customer management, categories and CMS |
| SUPPORT | Vendor/customer/order read-only; no KYC documents, management writes or personal exports |
| FINANCE | Plan management and report read/export |

KYC document files require owner or authorized document reviewer access. Admin access is audited/watermarked by the viewer. PAN/account values are encrypted with AES-GCM; masked details are returned. **The KYC encryption method currently rejects staging/production, even with a valid key (AUD-01).** Masked Aadhaar is required from the uploader; automatic server-side masking verification and malware scanning were explicitly removed from current acceptance, not silently supplied by the upload service.

## 7. Offline, retries and notifications

The local database uses encrypted Drift/SQLite with a securely stored random key. Caches/pending writes are scoped to environment, identity and role/feature. Foreground/background engines coordinate through the native device package. Lost keys fail closed instead of silently discarding data. Delivery and POS use queues with immutable request payload/key, FIFO/conflict handling and Android WorkManager; other editors persist a request for explicit retry rather than claiming a universal offline sync system.

FCM push and the operational inbox are different capabilities. Domain services enqueue role-specific inbox rows and push jobs transactionally. A worker then checks device ownership, session, preferences and token state before sending through FCM OAuth/HTTP v1. Mobile routes re-fetch inbox items and confirm role switches; older customer subscription notification paths are explicitly normalized by `notificationLocation`, so that path difference alone is not a broken-navigation finding.

API reads/push-triggered refresh provide status visibility. No general WebSocket/live-driver tracking implementation was found. Push delivery can fail or duplicate after a crash around an external send; an inbox record is not proof of handset receipt. Low-stock events currently lack a registered consumer (AUD-04).

## 8. Third-party and platform integrations

| Integration | Implementation found | Actual readiness / boundary |
|---|---|---|
| SMSGatewayHub | Backend HTTPS POST, timeouts, approved-template configuration and response validation | Adapter exists; live DLT/handset delivery not tested here |
| WhatsApp OTP | Explicit unavailable provider | Not integrated; visible mobile action does not make it functional |
| Firebase/FCM | Conditional mobile Firebase initialization/messaging; backend OAuth + FCM v1 | Requires native config, credentials, permission, registration and worker; current dev config disables Firebase |
| UPI applications | Native intent/copy/QR path to a separately published vendor VPA | External payment only; intent return is not receipt verification; vendor confirms claims |
| GPS/dialer/share/files | Android/native platform channels plus WorkManager/storage coordination | Platform behavior requires device checks; not a maps/routing or provider-verification service |
| KYC providers/DigiLocker/penny drop | No active automated provider flow | Approved manual review replacement, provider checks explicitly NOT_RUN |
| Razorpay/Cashfree/store SaaS billing | No active purchase/receipt-verification flow | Deferred; admin manually assigns plans |
| Maps/geocoding | Manual coordinates/pincode and optional device GPS | Provider maps/routes/places deferred; PostGIS coverage remains real server logic |
| Object storage | Persistent private server filesystem | S3/Cloudinary suggestion superseded by ADR-023 |
| Analytics/crash | Basic redacted diagnostics; operational SQL reports | Advanced funnels/analytics/performance exporters deferred; no fresh third-party delivery claim |
| Cloudflare tunnel | Local preview infrastructure/build-time API override | Ephemeral development access, not permanent hosting or a production deployment |

## 9. Admin and supporting workflows

Admin can provision accounts, sign in/enroll TOTP, review a KYC queue and private documents, decide with a reason, assign/extend a plan, manage categories and vendor/customer account state, inspect account order history, publish FAQs/legal versions, change allowlisted app config, export aggregate reports and operate privacy holds/exports/retention. General audit viewing is SUPER_ADMIN-only. Route presence and source implementations do not establish completed manual admin UAT.

The original document does not define this full Admin product. These are later requirements under FR-400–FR-413 and ADR-026, inventoried separately in the checklist rather than attributed to the OG.

Account deletion requires fresh purpose-bound OTP and an outstanding-receivable warning. It deactivates the whole identity, revokes sessions/push, schedules personal erasure within 30 days and preserves necessary financial history under the approved eight-financial-year/three-year-audit retention policy and legal holds. Worker execution, function grants and consistent DB/files backup restoration remain operational prerequisites. No deletion/export/retention action was executed in this audit.

## 10. Evidence limits

This is source tracing plus a read-only local schema/permission probe and isolated in-memory checks, not a production certification or exhaustive live UAT. Existing test reports were reviewed as historical evidence and are not relabelled as new test passes. Manual role journeys, external providers, release signing, backup restore, current dependency vulnerabilities and post-release iOS testing are not proven here. No production services were started/stopped or data/grants modified. The five requested root Markdown files are the audit deliverables; ignored build output contains supporting extraction/probe data.

## Appendix A. Source-derived route and model inventory

### Mobile declared paths

Root-relative paths are full paths; other entries are nested suffixes and inherit the parent route. This is not a count of standalone screens.

- `/account/delete`
- `/customer/cart`
- `/customer/new-order/:id`
- `/customer/vendors`
- `/customer/favorites`
- `/customer/location`
- `/customer/search`
- `/customer/addresses`
- `new`
- `:id/edit`
- `/splash`
- `/login`
- `/otp`
- `/role`
- `/common/:page`
- `/vendor/onboarding/:step`
- `/vendor/home`
- `/vendor/orders`
- `:id`
- `/vendor/products`
- `/vendor/customers`
- `edit`
- `subscriptions/:id`
- `/vendor/more`
- `/vendor/service-area`
- `/customer/home`
- `vendors/:id`
- `products/:productId`
- `/customer/orders`
- `/customer/khata`
- `/customer/services`
- `/customer/profile`
- `/:kind/:id`
- `/account/help`
- `/account/profile`
- `/account/profile/edit`
- `/account/settings`
- `/account/about`
- `/account/legal/:type`
- `/vendor/settings`
- `/vendor/settings/business`
- `/vendor/settings/delivery`
- `/vendor/settings/kyc`
- `/vendor/reports`
- `/vendor/plans`
- `/vendor/products/new`
- `/vendor/dashboard-milk`
- `/vendor/dashboard-customers`
- `/vendor/dashboard-orders`
- `/customer/personal-khata/:id`
- `/vendor/khata`
- `/vendor/khata/:id`
- `/vendor/payments`
- `/vendor/sales`
- `/vendor/availability`
- `/customer/subscriptions`
- `/customer/vendors/:id/subscription-plans`
- `/vendor/subscriptions`
- `/vendor/subscription-settings`
- `/vendor/deliveries`
- `/vendor/sync-queue`

### Admin page files

- `apps/admin/src/app/admins/page.tsx`
- `apps/admin/src/app/audit-logs/page.tsx`
- `apps/admin/src/app/categories/page.tsx`
- `apps/admin/src/app/cms/page.tsx`
- `apps/admin/src/app/config/page.tsx`
- `apps/admin/src/app/customers/[id]/page.tsx`
- `apps/admin/src/app/customers/page.tsx`
- `apps/admin/src/app/dashboard/page.tsx`
- `apps/admin/src/app/kyc/[id]/page.tsx`
- `apps/admin/src/app/kyc/page.tsx`
- `apps/admin/src/app/login/page.tsx`
- `apps/admin/src/app/management/retry/page.tsx`
- `apps/admin/src/app/page.tsx`
- `apps/admin/src/app/plans/page.tsx`
- `apps/admin/src/app/plans/retry/page.tsx`
- `apps/admin/src/app/plans/vendors/[id]/page.tsx`
- `apps/admin/src/app/privacy/page.tsx`
- `apps/admin/src/app/reports/page.tsx`
- `apps/admin/src/app/totp/page.tsx`
- `apps/admin/src/app/vendors/[id]/page.tsx`
- `apps/admin/src/app/vendors/page.tsx`

### API controller prefixes

| Source | Declared prefix(es), without global `/api/v1` |
|---|---|
| `apps/api/src/health/health.controller.ts` | `health` |
| `apps/api/src/modules/addresses/addresses.controller.ts` | `customer/addresses` |
| `apps/api/src/modules/admin-accounts/admin-accounts.controller.ts` | `admin` |
| `apps/api/src/modules/admin-auth/admin-auth.controller.ts` | `admin/auth` |
| `apps/api/src/modules/audit/audit.controller.ts` | `admin/audit-logs` |
| `apps/api/src/modules/auth/otp.controller.ts` | `auth/otp` |
| `apps/api/src/modules/auth/sessions.controller.ts` | `auth`, `me` |
| `apps/api/src/modules/availability/availability.controller.ts` | `vendor` |
| `apps/api/src/modules/catalog/catalog.controller.ts` | `vendor/products` |
| `apps/api/src/modules/categories/categories.controller.ts` | `admin/categories` |
| `apps/api/src/modules/content/content.controller.ts` | `content`, `admin` |
| `apps/api/src/modules/customers/customers.controller.ts` | `vendor/customers`, `customer/link-requests` |
| `apps/api/src/modules/dashboard/dashboard.controller.ts` | `admin/dashboard` |
| `apps/api/src/modules/dashboard/vendor-dashboard.controller.ts` | `vendor/dashboard` |
| `apps/api/src/modules/discovery/discovery.controller.ts` | `customer` |
| `apps/api/src/modules/home/home.controller.ts` | `customer/home` |
| `apps/api/src/modules/idempotency/idempotency-test.controller.ts` | `test/idempotency` |
| `apps/api/src/modules/khata/khata.controller.ts` | `customer`, `vendor` |
| `apps/api/src/modules/kyc/kyc.controller.ts` | `vendor/kyc`, `admin/kyc` |
| `apps/api/src/modules/ledger/payments.controller.ts` | `vendor/payments` |
| `apps/api/src/modules/management/management.controller.ts` | `admin` |
| `apps/api/src/modules/media/media.controller.ts` | `media`, `admin/media` |
| `apps/api/src/modules/notifications/notifications.controller.ts` | `/` |
| `apps/api/src/modules/orders/orders.controller.ts` | `customer/orders`, `vendor/orders`, `vendor/deliveries` |
| `apps/api/src/modules/plans/plans.controller.ts` | `vendor`, `admin` |
| `apps/api/src/modules/privacy/account-deletion.controller.ts` | `me/deletion` |
| `apps/api/src/modules/privacy/admin-privacy.controller.ts` | `admin/data-requests` |
| `apps/api/src/modules/profile/profile.controller.ts` | `me/profile` |
| `apps/api/src/modules/reports/report-exports.controller.ts` | `vendor/reports/exports` |
| `apps/api/src/modules/reports/reports.controller.ts` | `vendor/reports` |
| `apps/api/src/modules/sales/sales.controller.ts` | `vendor/sales` |
| `apps/api/src/modules/subscriptions/subscription-settings.controller.ts` | `vendor/settings` |
| `apps/api/src/modules/subscriptions/subscriptions.controller.ts` | `vendor/subscriptions`, `customer/subscriptions`, `customer/vendors` |
| `apps/api/src/modules/vendors/vendors.controller.ts` | `vendor` |
| `apps/api/src/version.controller.ts` | `version` |

### All Prisma models

- `auth_abuse_state`
- `users`
- `addresses`
- `user_roles`
- `consents`
- `sessions`
- `devices`
- `user_preferences`
- `admin_users`
- `categories`
- `plans`
- `vendor_plan_assignments`
- `plan_assignment_requests`
- `management_requests`
- `plan_prices`
- `idempotency_keys`
- `outbox_events`
- `job_runs`
- `subscription_generation_runs`
- `subscription_schedule_state`
- `app_config`
- `admin_auth_challenges`
- `admin_sessions`
- `admin_auth_events`
- `media_files`
- `media_access_events`
- `vendors`
- `vendor_customers`
- `ledger_entries`
- `ledger_balances`
- `ledger_reconciliation_findings`
- `customer_link_decisions`
- `customer_subscription_links`
- `products`
- `stock_movements`
- `product_subscription_links`
- `vendor_service_pincodes`
- `vendor_settings`
- `audit_logs`
- `vendor_kyc`
- `kyc_notices`
- `notifications`
- `notification_pushes`
- `favorites`
- `vendor_holidays`
- `vendor_operation_requests`
- `orders`
- `order_items`
- `order_requests`
- `subscriptions`
- `subscription_revisions`
- `subscription_pauses`
- `subscription_skips`
- `subscription_requests`
- `order_status_events`
- `payments`
- `report_exports`
- `sales`
- `sale_items`
- `payment_claims`
- `personal_contacts`
- `personal_entries`
- `khata_requests`
- `account_deletions`
- `privacy_exports`

## Phase 3 architecture delta (2026-12-09)

Original Phase 1/2 inventory above is historical. T-187 adds no database schema or dependency. Vendor customer activity is a tenant-scoped repeatable-read snapshot over existing orders, sales, payment receipts, confirmed claims, subscriptions/revisions and immutable ledger. Vendor on-behalf placement uses the existing pricing/order transaction with server-derived Vendor and owned customer; a supplied delivery snapshot does not modify the Customer address book or impersonate the Customer. Three new paths plus POST on existing /vendor/orders are generated into both clients. Encrypted per-environment/user/role/customer mobile drafts preserve the frozen body/key after uncertain commit. Stock alerts consume existing transactional events and current plan entitlements. BASIC/STANDARD fulfil without stock movements; BUSINESS/PREMIUM retain tracked inventory. Published legal versions drive consent; unpublished documents do not grant consent. Cashfree PAN/hosted DigiLocker and paid activation remain restored scope awaiting secure provider/channel configuration, not deployed integrations. See the Phase 3 audit for executed verification and local operational credential repair.
