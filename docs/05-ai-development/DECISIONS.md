# DECISIONS — Architecture Decision Records

| Field | Value |
|---|---|
| Status | Draft v0.1 |
| Owner | Technical Architect |
| Last updated | 2026-10-29 |
| Related | [ARCHITECTURE](../04-architecture/ARCHITECTURE.md), [SCOPE](../01-business/SCOPE.md) |

> **Source of truth for technical decisions.** If any document conflicts with an ADR marked *Accepted*, the ADR wins; fix the other document. New decisions are appended (never renumber). Status: *Proposed* → *Accepted* → (*Superseded by ADR-xxx*).

## Index
| ADR | Title | Status |
|---|---|---|
| ADR-039 | Tracked BUSINESS+ and untracked BASIC/STANDARD inventory | Accepted (user, 2026-12-09) |
| ADR-037 | Phase 3 recurring cancellation/MOQ clarification | Accepted (user delegated recommendation, 2026-12-09) |
| ADR-038 | Restore automatic KYC and paid plan activation alongside manual paths | Accepted scope; provider/billing-channel details pending (2026-12-09) |
| ADR-033 | Subscription generation, cutoff and postpaid billing | Accepted (user, 2026-11-16) |
| ADR-001 | Flutter for the mobile app | Accepted (stakeholder) |
| ADR-002 | Single app with role-based shells | Accepted (stakeholder) |
| ADR-003 | Monorepo (melos + pnpm/Turborepo) | Accepted (stakeholder: one monorepo) / tooling Proposed |
| ADR-004 | NestJS + PostgreSQL (PostGIS) + Prisma modular monolith | Accepted (stack) / Prisma Proposed |
| ADR-005 | Riverpod + go_router | Proposed |
| ADR-006 | drift + SQLCipher local DB with outbox for vendor offline writes | Proposed |
| ADR-007 | OTP-only authentication; JWT access + rotating opaque refresh | Accepted (OTP-only) / token design Proposed |
| ADR-008 | Off-platform customer payments; app records only | Accepted (stakeholder) |
| ADR-009 | Money as integer paise | Proposed |
| ADR-010 | Firebase services | Basic push/crash retained; advanced portions superseded by ADR-024 |
| ADR-011 | Prior decision (historical only) | Superseded by ADR-023 |
| ADR-012 | Next.js admin panel | Proposed |
| ADR-013 | OpenAPI-first contract with generated clients | Proposed |
| ADR-014 | KYC and masked Aadhaar | Provider automation superseded for delivery by ADR-024; manual review/security retained |
| ADR-015 | Vendor SaaS plan billing channel | **Open — needs decision (Q-03)** |
| ADR-016 | Status-based delivery tracking; no live GPS in v1 | Accepted (stakeholder) |
| ADR-017 | Prior decision (historical only) | Superseded by ADR-023 |
| ADR-018 | Prior decision (historical only) | Superseded by ADR-023 |
| ADR-019 | Prior decision (historical only) | Superseded by ADR-023 |
| ADR-020 | Certificate pinning (SPKI, intermediate + backups) | Deferred by ADR-024 |
| ADR-021 | Append-only ledger with materialized balances | Proposed |
| ADR-022 | Single brand "Supply Biz" | Accepted (stakeholder) |
| ADR-023 | 15-day delivery baseline | Accepted (user instruction, 2026-10-29) |
| ADR-024 | Apply approved SR-01–SR-06 delivery scope | Accepted (user approval, 2026-10-29) |
| ADR-025 | Android-only execution until Android release | Accepted (user instruction, 2026-10-29) |
| ADR-026 | Approved admin roles and default-deny permissions (Q-25) | Accepted (user, 2026-11-04) |
| ADR-027 | T-020 document validation scope | Accepted (user, 2026-11-04) |
| ADR-028 | Pre-assignment active customer limit | Accepted (user, 2026-11-11) |
| ADR-029 | Day-4 plan feature/lifecycle policy (Q-04) | Accepted (user, 2026-11-11) |

---

### ADR-001 Flutter for the mobile app
- **Context:** Android + iOS, small team/AI agents, consistent UI, low-end Android performance.
- **Decision:** Flutter (stable channel, version pinned with FVM).
- **Alternatives:** React Native (good, but stakeholder chose Flutter); native ×2 (cost).
- **Consequences:** Single Dart codebase; platform channels for FLAG_SECURE/UPI where plugins insufficient; must watch APK size.

### ADR-002 Single app with role-based shells
- **Context:** Stakeholder chose one store listing; users may be both vendor and customer.
- **Decision:** One app; `active_role` on user; separate `VendorShell`/`CustomerShell`; role switch without re-login; API namespaces `/vendor` & `/customer`.
- **Consequences:** Store listing must describe both audiences; larger binary; role-mismatch handling for deep links/notifications (R-12). Separate apps can be split later because features are role-scoped.

### ADR-003 Monorepo
- **Decision:** One repo: `apps/{mobile,api,admin}`, `packages/*`, `contracts/`. Dart workspace via **melos**; TS via **pnpm workspaces + Turborepo**. CI uses path filters.
- **Consequences:** Atomic contract changes across API and clients; two toolchains to maintain.

### ADR-004 NestJS + PostgreSQL + Prisma modular monolith
- **Decision:** One NestJS codebase with API & worker entry points; PostgreSQL 16 + PostGIS; Prisma ORM (raw SQL allowed for geo/reporting via `$queryRaw` with parameters only).
- **Alternatives:** TypeORM/Drizzle (viable); microservices (premature).
- **Consequences:** Simple deployment; module boundaries enforced by lint rules (eslint-plugin-boundaries).

### ADR-005 Riverpod + go_router
- **Decision:** Riverpod 2 with code generation for state/DI; go_router with typed routes and StatefulShellRoute.
- **Alternatives:** Bloc (more boilerplate), Provider (less capable).
- **Consequences:** Consistent patterns for agents; documented in CODING_STANDARDS.

### ADR-006 drift + SQLCipher + outbox
- **Context:** Vendors deliver in areas with poor connectivity (NFR-007).
- **Decision:** drift (SQLite) encrypted with SQLCipher; client outbox with idempotency keys; server-authoritative conflicts.
- **Alternatives:** Hive/Isar (less relational querying), full CRDT sync (overkill).
- **Consequences:** Idempotency required server-side for all offline-capable endpoints.

### ADR-007 OTP-only authentication
- **Decision:** Mobile + OTP (SMS/WhatsApp) for vendors and customers; no passwords; access JWT 15 min; opaque rotating refresh 30 days with reuse detection. "Change Password" removed from vendor settings.
- **Consequences:** Dependent on SMS deliverability (R-05); account recovery = OTP to same number; number change flow TBD.

### ADR-008 Off-platform customer payments
- **Decision:** Customers pay vendors directly (cash/UPI/bank/wallet). The platform records payments and payment claims; it never holds customer funds. UPI via intent to vendor VPA.
- **Consequences:** No PA/PG licensing for customer payments; disputes handled by vendor confirmation (R-06). "Settle to Bank", "take-rate" and Premium "Wallet/Settlement" undefined (Q-05).

### ADR-009 Money as integer paise
- **Decision:** All amounts `BIGINT`/`int` paise; formatting only at UI; no floating point.
- **Consequences:** Unit conversions explicit; rounding rule: per-line `unit_price × qty` (exact).

### ADR-010 Firebase services
> ADR-024 controls current applicability: advanced/provider/billing/pinning portions below are POST-DELIVERY; preserved security, push/basic crash and manual-review behavior remain active.
- **Decision:** FCM (with APNs), Analytics, Crashlytics, Performance, Remote Config, App Check. Mixpanel not used.
- **Consequences:** Google dependency; DPA required; consent gating for analytics.

### ADR-011 Prior decision — superseded
- Superseded by ADR-023 on 2026-10-29 at the user’s explicit direction. Previous text is available in Git history and is not an implementation requirement.

### ADR-012 Next.js admin panel
- **Context:** Stakeholder requires fully documented admin panel; stack not specified.
- **Decision:** Next.js (App Router) + TypeScript + shadcn/ui + TanStack Query, consuming the same API via generated TS client; BFF route handlers hold session cookie.
- **Alternatives:** React + Vite SPA; Refine/React-Admin (faster CRUD, less control).
- **Consequences:** TS shared tooling with API.

### ADR-013 OpenAPI-first contract
- **Decision:** NestJS Swagger decorators produce `contracts/openapi.yaml`; CI fails if generated spec differs from committed; Dart client generated via `openapi-generator` (dart-dio) into `packages/api_client`; TS client via `openapi-typescript`.
- **Consequences:** No hand-written DTOs on clients.

### ADR-014 KYC verification
> ADR-024 controls current applicability: advanced/provider/billing/pinning portions below are POST-DELIVERY; preserved security, push/basic crash and manual-review behavior remain active.
- **Decision:** Verify PAN and bank (penny-drop) via third-party API; Aadhaar method TBD (Q-08); mismatches/failures go to manual admin review. Store masked Aadhaar images and last-4 only; PAN/bank encrypted at field level.
- **Consequences:** Provider adapter interface; manual review SLA needed.

### ADR-015 Vendor SaaS plan billing channel — **OPEN**
> ADR-024 controls current applicability: advanced/provider/billing/pinning portions below are POST-DELIVERY; preserved security, push/basic crash and manual-review behavior remain active.
- **Context:** Plans unlock in-app digital features. Apple guideline 3.1.1 and Google Play Payments policy generally require store billing for digital features sold in-app; exceptions are narrow. Using store billing costs 15–30% and complicates GST invoicing.
- **Options:** (A) Store billing (StoreKit 2 / Play Billing) with server receipt validation; (B) Sell plans only outside the app (web/admin/sales team) with no in-app purchase links/prompts on iOS; (C) Hybrid: Android user-choice billing where eligible + iOS per (A) or (B).
- **Required:** Product Owner + legal decision before M4. Implementation stays behind `BillingProvider` interface.

### ADR-016 Status-based tracking
- **Decision:** Order tracking via status timeline + push; no maps/live location in v1.
- **Consequences:** WF-10 map and delivery partner card replaced by vendor contact card.

### ADR-017 Prior decision — superseded
- Superseded by ADR-023 on 2026-10-29 at the user’s explicit direction. Previous text is available in Git history and is not an implementation requirement.

### ADR-018 Prior decision — superseded
- Superseded by ADR-023 on 2026-10-29 at the user’s explicit direction. Previous text is available in Git history and is not an implementation requirement.

### ADR-019 Prior decision — superseded
- Superseded by ADR-023 on 2026-10-29 at the user’s explicit direction. Previous text is available in Git history and is not an implementation requirement.

### ADR-020 Certificate pinning
> ADR-024 controls current applicability: advanced/provider/billing/pinning portions below are POST-DELIVERY; preserved security, push/basic crash and manual-review behavior remain active.
- **Decision (proposed):** SPKI pin intermediate CA + 2 backup pins for API host in release builds; disabled in dev. Pins reviewed before every CA rotation; force-update used if pins must change.
- **Risk:** Mis-rotation can brick old clients — requires DevOps checklist.

### ADR-021 Append-only ledger
- **Decision:** `ledger_entries` insert-only (DB role lacks UPDATE/DELETE); corrections via reversal entries; `ledger_balances` updated in the same transaction; nightly reconciliation job compares sums and alerts on drift.

### ADR-022 Single brand
- **Decision:** App and store name "Supply Biz"; "SupplyMate" from mockups is not used.

### ADR-023 15-day delivery baseline — Accepted, 2026-10-29
- **Authority:** Explicit user instruction to revise documentation/planning only. Supersedes ADR-011, ADR-017 infrastructure constraints, ADR-018 and ADR-019. Existing business invariants and other accepted decisions remain in force.
- **Decision:** English only using existing ARB/intl tooling; native Node processes and PostgreSQL/PostGIS; uploaded files on a persistent local server filesystem; PostgreSQL-backed OTP/rate limits, scheduled jobs and transactional outbox. Remove Hindi support, Redis/BullMQ, Docker/container tooling, cloud image buckets and golden-image generation/refresh requirements from the delivery baseline.
- **Testing:** lightweight build/typecheck, lint/analyze and smoke after every task; focused critical-logic checks where changed; comprehensive integration, regression and end-to-end suites at every module completion and again for the release candidate. No screenshot baseline refresh tooling or visual snapshot gate.
- **Delivery:** prioritize complete UI → API → database → UI flows. ROADMAP defines module gates, staffing assumptions and the 15-day schedule; SCOPE records the reductions subsequently approved under ADR-024. The deadline does not authorize additional business-feature removals.
- **Implementation gap:** existing source, lockfiles, environment examples, generated contracts and scripts are deliberately unchanged in this documentation-only revision. T-180–T-184 own reconciliation; old implementation behavior is not the new specification. Do not hand-edit generated clients.
- **Tradeoffs:** one persistent application host is a failure domain. Back up files and DB consistently, test restore, enforce disk quotas and alert on capacity. Horizontal app replicas require shared-file design and are outside this initial topology.

### ADR-024 Approved SR-01–SR-06 — Accepted, 2026-10-29
- **Authority:** User: “All additional reductions are approved do further changes in documents”. Apply all six proposals from SCOPE §9. This request remains documentation/planning only.
- **Decision:** Defer extended finance, recognition, BBPS, referrals, coupons, undefined saved payment methods, automated SaaS billing/invoices, automated KYC provider checks, reviews/moderation, banner marketing and bulk broadcasts. Simplify location to forms/GPS coordinates with server coverage validation, reports to tables/CSV and diagnostics/infrastructure to the SR-06 baseline.
- **Preserve:** Authentication, TOTP/RBAC/tenant isolation, masking/encryption, manual KYC with audited decisions, admin-assigned plans and server entitlements, order/subscription/delivery/POS/Khata flows including personal entries and payment claims, operational notifications, privacy, core admin, financial integrity, module tests and DB/file restore.
- **Precedence:** For this delivery, supersedes ADR-014's mandatory provider automation, ADR-010's advanced telemetry/Remote Config/App Check portions and ADR-020's proposed pinning additions; ADR-023 remains accepted. Original provider designs remain future reference, not launch prerequisites. Q-23 is resolved to CSV-only; Q-32 provider choice and automated Q-08 are deferred, not unresolved blockers for manual flows.
- **Consequences:** TASKS explicitly labels deferred work; DELIVERY_SCOPE maps FR/US/screens/tests; ROADMAP removes future integrations from gates and schedules manual plan assignment before discovery. Deferred features have no active routes, navigation, credentials, dependencies or test gates. No fake provider verification, payments, invoices or revenue.
- **Open decisions:** Active plan/expiry/visibility, legal/retention, hosting, OTP delivery and core business-rule questions remain open where not already approved. This approval is not permission to invent their values, deploy production or submit stores.

### ADR-025 Android-only execution until Android release — Accepted, 2026-10-29
- **Authority:** User: “run app on Android only now for testing iOS we will do it later after Android is released”. This steers the documentation revision; no application code is changed.
- **Decision:** All current mobile builds, runs, smoke/native/device/accessibility/E2E tests, signing, CI distribution and release preparation target Android only. iOS testing begins **after actual Android production release T-179**, not merely after Day 15 or an internal demo.
- **Preserve:** Shared Flutter behavior and iOS source/configuration/platform security design. Do not delete iOS files or claim iOS checks passed. No Xcode/CocoaPods/Apple account/signing secrets/macOS runner requirement blocks Android delivery.
- **Follow-up:** T-185 is explicitly deferred until Android release. Then validate iOS toolchain/signing, simulator/device builds, OTP autofill, encrypted storage/logout, APNs, Universal Links, UPI fallback, snapshot privacy, VoiceOver/E2E and iOS store disclosures, fixing actual platform defects before iOS release.
- **Precedence:** Supersedes earlier cross-platform verification/release scheduling portions of ADR-001/ADR-023 and project docs, not the choice of Flutter or eventual iOS support. Android security, accessibility, financial and restore/module gates remain mandatory.

### ADR-026 Admin roles and default-deny permissions — Accepted, 2026-11-04
- **Authority:** User approved the proposed four-role policy and explicit permission boundaries in this session. This records the policy; it does not implement T-150 or authorize deployment.
- **Decision:** SUPER_ADMIN has all active admin functions, including managing admin accounts/permissions. OPS manages manual KYC review, vendors/customers, categories and CMS content. SUPPORT has read-only vendor/customer/order access. FINANCE manages plan catalog, manual plan assignments/extensions and reports (including report CSV exports). Deferred reviews, campaigns and automated billing remain excluded under ADR-024.
- **Boundaries:** SUPPORT cannot modify records, view private KYC documents or export personal data. Admin-account/permission management, basic app configuration, audit-log viewing and privacy/data-subject requests (including deletion and subject data export) initially remain SUPER_ADMIN-only. OPS may view private KYC documents for authorized manual review with the existing masking, watermark and access-audit requirements; it cannot use the general audit viewer.
- **Enforcement:** Deny permissions not explicitly granted to a role; SUPER_ADMIN retains access to all active admin functions. Enforce permissions on the API and hide unauthorized admin UI pages/actions. Existing password, mandatory TOTP, session, CSRF and audit requirements remain in force. Do not infer additional role permissions from job titles or visible navigation.
- **Resolution:** Q-25 permissions are resolved. The production admin domain remains undecided under Q-33; configurable localhost development can proceed without that production-domain decision. T-150's recorded T-015/T-180 dependencies remain subject to normal task-status/module-gate rules.
- **Implementation evidence:** None from this approval; T-150 remains TODO and downstream tasks retain their current statuses.

### ADR-027 T-020 document validation scope — Accepted, 2026-11-04
- **Authority:** User explicitly requested removal of required document malware scanning and pre-persistence Aadhaar validation from T-020.
- **Decision:** Neither document malware scanning nor automated server-side pre-persistence Aadhaar validation is required for T-020. These mechanisms do not block its implementation or verification; clear the recorded prerequisite blocker.
- **Preserve:** Masked-Aadhaar-only storage remains the requirement for supplied documents. Uploaders must supply already-masked Aadhaar; T-020 does not automatically verify that masking. Retain type/magic-byte/size/pixel/decode validation, EXIF stripping, private storage, idempotency, resource authorization, audited admin KYC access and attachment-only PDF responses.
- **Precedence:** Supersedes T-020 scanner and automated pre-persistence Aadhaar-validation requirements in LOCAL_FILE_STORAGE, AUTH_SECURITY and FR-013. Earlier accepted ADRs remain unchanged.
- **Evidence:** Documentation-only scope correction; T-020 returns to TODO. No implementation, manual PASS or module-gate evidence is supplied by this decision.

### ADR-028 Pre-assignment active customer limit — Accepted, 2026-11-11
- **Authority:** User: “Allow up to 50 active customers before assignment and keep Plan related assignment values as before”.
- **Decision:** Before any plan assignment, a vendor may have up to 50 active customers. Inactive customers do not count. Creating or reactivating a customer must enforce the cap atomically. This allowance does not assign a plan or grant plan features/discovery eligibility.
- **Preserve:** Assigned-plan customer limits remain BASIC 100, STANDARD 250, BUSINESS 500, PREMIUM 1000. No plan catalog values change. T-084/T-103/T-156 remain responsible for real audited assignments and server entitlements.
- **Resolution:** Clears T-028's pre-assignment policy blocker. Q-04 trial, grace, expiry/downgrade and final feature mapping remain open; an expired assignment must not silently be treated as never assigned. This decision supplies no manual PASS or module-gate evidence.

### ADR-029 Day-4 plan feature/lifecycle policy — Accepted, 2026-11-11
- **Authority:** User selected all three recommended options: all four assigned plans for the proposed capabilities, no automatic trial/grace with the stated expiry restrictions, and retaining records while restricting additions after an over-limit downgrade. ADR-028 remains accepted and unchanged.
- **Already settled:** 50 active customers before any assignment; assigned BASIC 100 / STANDARD 250 / BUSINESS 500 / PREMIUM 1000; inactive customers excluded; no default plan or paid-feature/discovery entitlement from the allowance. Manual assignment/extension requires the existing authorized admin role, reason, valid dates, idempotency and atomic audit. Automated billing, invoices and wallet/settlement remain outside active delivery.
- **Decision 1 — feature rows:** Quick Sale, Khata/payment records and basic report summaries are included on every assigned plan. Retain the other PRD §5 gates and existing customer caps. This does not grant paid features before assignment.
- **Decision 2 — trial/expiry:** No automatic trial and no automatic grace period; the 50-customer setup allowance is not a timed trial. At expiry, retain history and allow payment recording/claim decisions and completion/cancellation of existing orders only where normal authorization/state rules permit. Block new orders, POS sales, subscriptions/generation and customer additions/reactivations until renewed. Retain records; do not reset to the pre-assignment allowance, delete customers, or fabricate a BASIC assignment. Existing order cancellation/cutoff rules remain unchanged.
- **Decision 3 — downgrade over limit:** Retain every customer/history record, enforce the new feature gates and block additions/reactivations while active count is at or above the new cap. Existing customers can continue permitted business under the new active tier. Do not reject the downgrade solely because the current count exceeds the new limit, and do not automatically deactivate/delete customers.
- **Visibility boundary:** Retain the existing A-04 baseline for discovery: verified KYC plus effective active-plan eligibility. The 50-customer allowance grants no discovery eligibility. Q-18 is not a prerequisite for implementing the Day-4 manual assignment service; it does not justify skipping that workstream.
- **Resolution/precedence:** Q-04 is resolved for active delivery. This decision replaces the proposed PRD rows and open trial/grace/expiry/downgrade clauses in the owning requirements. Other documented feature gates remain; wallet/settlement and automated billing are not enabled. Accepted historical ADRs remain unchanged.
- **Implementation sequence:** T-084 → T-103 → T-156 under the existing dependency/status rules. These policy questions no longer justify skipping Day-4 plan work. READY_FOR_VERIFY dependencies permit provisional implementation, not a G0/G1 gate pass. T-084's T-028/T-015 prerequisites are READY_FOR_VERIFY; downstream tasks still wait for their declared dependencies.
- **Evidence:** User policy approval and documentation reconciliation only. Tasks remain unimplemented/TODO; no manual PASS or module-gate result is supplied by this decision.

### ADR-030 READY_FOR_VERIFY permits downstream implementation — Accepted, 2026-11-12
- **Authority:** User: “Change that rule to if Tasks are in READY_FOR_VERIFY then can proceed should not remain BLOCKED”.
- **Decision:** DONE or READY_FOR_VERIFY prerequisite tasks permit downstream implementation against stable contracts. Pending manual verification or a prior module gate alone must not block selection or implementation. For gate-only dependencies, constituent prerequisite tasks must be DONE or READY_FOR_VERIFY. Genuine missing decisions, unavailable contracts, unresolved defects and unmet prerequisites still block.
- **Precedence:** Replaces ROADMAP Day-5's requirement to wait for G1/manual-plan PASS before implementation, and any equivalent implementation-only gate interpretation in agent workflows. TASKS dependency readiness governs implementation; roadmap/module gates govern integrated acceptance.
- **Preserve:** READY_FOR_VERIFY is not manual PASS or DONE. Task finalization, comprehensive module checks, prior-gate acceptance, security/financial rules, actual platform prerequisites and production/release authorization remain required. No task or gate is marked passed by this policy change.
- **Application:** T-040 returns from BLOCKED to TODO because T-015 and the manual-plan tasks are READY_FOR_VERIFY. No application code or migration is supplied by this documentation change.

### ADR-031 Discovery Popular ranking — Accepted, 2026-11-12
- **Authority:** User approved the recommendation: completed orders in the last 30 days, highest first, distance breaking ties; favorites remain first and existing eligibility checks remain enforced.
- **Decision:** For POPULAR, eligible favorites precede eligible non-favorites. Within each group, sort by the vendor's count of completed (DELIVERED) orders in the preceding 30 days descending, then distance ascending. Count completion time, not creation time; NEW/ACCEPTED/rejected/cancelled/failed orders, POS sales, plan grants, reviews and ratings do not contribute. Vendors with no qualifying orders have a count of zero. Use a stable vendor-ID tie-breaker after equal distance for deterministic pagination.
- **Preserve:** NEARBY keeps distance ascending within favorite/non-favorite groups. Every result must satisfy RULE-13: verified KYC, not suspended, effective active assigned plan and serviceable location. Do not fabricate popularity from fixtures, grants, customers or favorites counts.
- **Application:** Resolves T-041's missing ranking definition. T-041 remains TODO pending implementation and checks; this approval supplies no test, manual PASS or module-gate evidence.

### ADR-032 Order delivery settings, cancellation and checkout payment — Accepted, 2026-11-13
- **Authority:** User selected vendor-controlled delivery settings, cancellation only while NEW with no fee, and “Pay on delivery only for this release” in the T-045 clarification questions.
- **Delivery settings (Q-13 resolved):** Each vendor controls delivery charge, minimum order value, delivery slots and same-day cutoff. Initial delivery charge and minimum are ₹0. Same-day ordering requires the vendor to enable it and configure a cutoff; server IST time determines whether the cutoff has passed. Do not invent an unset cutoff or slot.
- **Customer cancellation (Q-16 resolved):** Customers may cancel only while NEW, without a cancellation fee. Reject cancellation after ACCEPTED or any other status. Vendor rejection and holiday/pause cancellations retain their separately documented rules.
- **Checkout payment:** New customer checkout orders support pay on delivery by Cash or UPI only. Hide Add to Khata and reject KHATA server-side even if a legacy vendor credit flag is enabled. This release does not expose a setting enabling checkout credit.
- **Preserve:** Existing Khata dues/history, payment recording/claims and existing-order financial handling remain accessible under their normal authorization and plan rules. POS and subscription billing are separate flows; this checkout decision does not resolve Q-05 or Q-19, move customer funds through the platform, or require prepayment. An unpaid delivery still follows RULE-10's financial posting.
- **Precedence:** Replaces FR-223's proposed checkout credit default and resolves Q-13/Q-16. Earlier accepted ADR text is unchanged; related requirements/tests now follow this decision.
- **Evidence:** Policy approval/documentation only. No application implementation, task verification or module-gate pass is supplied by this decision.

### ADR-033 Subscription generation, cutoff and postpaid billing — Accepted, 2026-11-16
- **Authority:** User explicitly selected "Confirm these rules and proceed" for Q-15/Q-19 and Day-8 T-072.
- **Decision:** Generate tomorrow's subscription orders at 22:00 IST. The customer pause/skip/modify cutoff for date D is 21:00 IST on D-1. Before cutoff, changes affect D; after cutoff, changes affect D+1. An explicit customer skip of a frozen date returns PAST_CUTOFF. Preserve the documented vendor exception for skipping an already-generated NEW/ACCEPTED order after cutoff.
- **Billing:** Subscriptions are postpaid through Khata. Each delivered subscription order posts its ledger debit through the existing transactional delivery flow. Monthly amounts are estimates under RULE-16, not prepaid charges, invoices or platform-held funds.
- **Application:** Resolves Q-15 and Q-19, confirming A-05/A-06. T-072 may proceed against READY_FOR_VERIFY T-045 under ADR-030. T-073 owns actual scheduled generation; T-076/T-078 own mobile screens. Manual PASS and module gates remain separate.

### ADR-034 Re-verification pauses discovery - Accepted, 2026-11-19
- **Authority:** User explicitly selected "Pause discovery until approval" when asked about editing verified business/KYC/bank details for T-106.
- **Decision:** Editing business-name, PAN, bank or Aadhaar fields that require re-verification sets the vendor to PENDING and pauses customer discovery until authorized approval. Do not continue advertising prior approved details while the edit awaits review.
- **Precedence:** Replaces FR-131's proposed continued discovery with prior verified data, and retains the verified-KYC discovery boundary in ADR-029. Existing orders, ledger/settlement access and subscription generation retain their established authorization/business rules; this decision does not authorize cancelling or deleting records.
- **Implementation:** T-106 owns the actual editing/re-verification flow. Recording this decision does not implement or verify T-106 and does not change its task status.

### ADR-035 Account deletion and retention - Accepted, 2026-11-24
- **Authority:** User approved the proposed Q-20 retention policy and proceeding with T-019.
- **Access:** After fresh OTP confirmation, immediately deactivate the entire account and revoke every session/device push token. Warn vendors about outstanding receivables; dues do not silently erase financial history or prevent the user's deletion request.
- **Personal data:** Erase profile and KYC documents within 30 days of confirmation, except documented legal holds. Retain minimal pseudonymous identity/FK tombstones to preserve counterparties' financial integrity; a later registration must never regain the old account/history.
- **Financial records:** Retain orders, sales and Khata for eight completed Indian financial years; restrict retained personal details to authorized record access. Retention must not mutate totals, balances or reverse real entries. Audit logs have a three-year retention period. Existing append-only protections remain for ordinary application operations; retention needs a separate guarded/audited path.
- **Backups:** Expire within 90 days; reapply deletion records before serving a restored backup. T-175 owns backup/restore execution and evidence. Legal holds override scheduled deletion; hold reason/actor/time must be recorded and access restricted. This product decision is not a legal-compliance certification.
- **Scope:** Resolves retention scheduling in Q-20. Grievance/support details remain unpublished TBD per the prior user decision (Q-30); production legal/contact/backup readiness remains a release check. T-019 implements self-service confirmation/deactivation and retention scheduling; T-161 owns admin privacy review/holds and privacy job operations. Neither task is DONE by this decision.

### ADR-036 Development OTP and production SMS - Accepted, 2026-12-02
- **Authority:** User supplied SMSGatewayHub and requested API implementation, then corrected the development code to `123456`.
- **Decision:** `NODE_ENV=development` plus `OTP_DELIVERY_MODE=development` uses fixed six-digit `123456` without contacting an SMS provider. It still requires a prior request, hashed purpose-bound challenges, expiry, send/attempt limits and atomic single-use consumption. This is not a verification bypass.
- **Production:** Explicit `smsgatewayhub` mode on staging/production uses cryptographically random six-digit codes and the approved SMSGatewayHub sender, entity/template IDs and exact registered message. Only the backend holds the API key; do not store panel login/password as API credentials. Development mode is rejected outside development; no fallback to fixed codes when production configuration or delivery fails.
- **Preserve:** Existing six-digit API/mobile validation, session/consent/privacy rules and financial authorization remain unchanged. Console simulation remains available only in development/test. WhatsApp remains unavailable pending its own provider/template decision; no provider delivery, manual PASS or module-gate acceptance is implied.


### ADR-037 Recurring cancellation and MOQ ? Accepted, 2026-12-09
- **Authority:** In Phase 3, the user delegated the AUD-09/AUD-10 conflicts with ?do what is recommended?; the agent stated the recommended rules before implementation.
- **Decision:** Customer generic cancellation of a NEW SUBSCRIPTION-source order follows the same 21:00 IST D-1 cutoff as an explicit skip. This narrows ADR-032 only for recurring orders; ordinary APP-source NEW cancellation stays fee-free and unchanged. Preserve the Vendor exception for NEW/ACCEPTED recurring orders under ADR-033.
- **MOQ:** Apply product MOQ to Vendor/Customer subscription creation and edit, approval/resume validation. Subscription plan choices start at MOQ and omit smaller predefined packs. Do not rewrite existing revisions or historical/generated orders merely because MOQ changes. Generation of existing revisions remains unchanged; this decision does not invent automatic customer quantity/price changes.
- **Verification:** T-187 owns code and test evidence; policy acceptance is not manual/device PASS.

### ADR-038 Manual and automatic verification/paid plans ? scope accepted, details pending, 2026-12-09
- **Authority:** The user explicitly requested both manual approval/allotment and automatic KYC/paid plans in Phase 3.
- **Scope:** Restore the automatic KYC and paid vendor-plan activation portions of SR-03 alongside existing manual review/assignment/extension. Preserve manual decisions, rejection/resubmission, role controls, audit and current paid-entitlement boundaries. Other SR-01?SR-06 deferrals and removed functionality remain as previously approved; this response did not restore bills, Money, reviews or other unrelated deferred modules.
- **Required details:** KYC provider/methods and authorized credentials/configuration, payment provider, and Android Play Billing versus external web/admin checkout remain unanswered. Do not invent a provider or resolve ADR-015's billing-channel question silently. Production KYC also requires the documented KMS envelope provider/key reference; do not disable encryption guards.
- **Stock clarification:** The user requires orders on all plans and stock management restricted to BUSINESS+. Whether BASIC/STANDARD operate without tracked stock was explicitly asked and remains pending. Do not guess this inventory/fulfilment rule or silently bypass negative-stock safeguards.
- **Integrity:** No fabricated payment, verified status, webhook receipt or plan revenue. Automatic paths need real provider integration, authenticated/replay-safe callbacks, persisted audit and actual sandbox/provider verification before acceptance. Direct Customer-to-Vendor payments remain separate; this decision does not authorize platform-held customer funds or deployment.


### ADR-039 Orders on every plan; BUSINESS+ inventory ? Accepted, 2026-12-09
- **Authority:** User requires orders on every plan, stock management restricted to BUSINESS, and explicitly confirmed ?untracked stock on BASIC/STANDARD?.
- **Decision:** BASIC/STANDARD order placement, reorder, POS and delivery do not limit quantities by stored stock or decrement/create stock movements. Existing quantities and immutable stock history are retained. BUSINESS/PREMIUM continue enforcing stock limits and atomic deductions; only those active tiers may manage stock and receive stock alerts. Existing plan/role/ownership/date/MOQ/financial validations remain required.
- **Transitions:** Inventory policy follows the current audited assignment tier, including its tier for allowed expiry completion. Downgrading never fabricates balances, deletes movements or treats a historical quantity as current availability. After upgrading, real inventory must be entered/reconciled through existing authorized stock controls before tracked fulfilment; there is no invented opening balance.
- **Compatibility/UI:** ProductResponse adds optional stockTracked; omitted/null means tracked for older-server/cache compatibility. New servers return the policy explicitly in Vendor and discovery/reorder product reads. Untracked quantity controls retain integer bounds and show an untracked label rather than a fictional available-stock count. Older APKs need updating to consume the new presentation hint; server authorization remains authoritative.
- **Verification:** T-187 owns four-tier real HTTP/DB/ledger/replay tests and mobile cache/quantity/POS checks; no task/device acceptance is implied by this decision.

### Phase 3 provider answers ? 2026-12-09, continuation of ADR-038
- Cashfree selected as payment-provider reference by the user: https://www.cashfree.com/docs/api-reference/payments/previous/v2023-08-01/overview . Official page currently recommends v2026-01-01 for new integrations; no credentials/provider call or version-specific implementation has been claimed.
- User requires PAN and Aadhaar for automatic KYC. Aadhaar method (recommended hosted DigiLocker versus OTP) is pending explicit selection; do not treat image OCR/upload as verified identity. Cashfree payment APIs are distinct from verification APIs.
- External Cashfree web/admin checkout versus Android Play Billing remains unanswered. KMS provider/key and support contacts are currently unknown, not implicitly approved placeholders. Manual KYC/allotment remain intact; no real/synthetic paid verification is manufactured.

### ADR-040 Subscription MOQ compatibility - Accepted recommendation, 2026-12-09
- Authority: Phase 3 user delegated the MOQ recommendation and explicitly requires preservation of existing functionality/data. This clarifies ADR-037 without rewriting its historical text.
- Apply current product MOQ to new subscriptions and explicit quantity changes by either role. Display only qualifying plan quantities. Non-quantity edits, approval and resume retain the existing agreed quantity if the Vendor subsequently raises MOQ; otherwise a paused existing subscription becomes impossible to resume without an unsolicited purchase increase. Generation and historical revisions are unchanged. No automatic quantity/price rewrite.
- A native regression covers pause, MOQ increase, resume at the existing quantity, rejection of a below-MOQ quantity edit, and acceptance at MOQ. T-187 owns evidence; manual acceptance remains pending.

### Phase 3 resolved provider and legal-screen answers - 2026-12-09
- User selected Cashfree-hosted DigiLocker for Aadhaar alongside PAN verification. Supply Biz must not collect/store the full Aadhaar number or unmasked document. Earlier method-pending entries are historical; the method is now settled.
- Cashfree is the supplied payment/verification provider reference. Real account configuration and sandbox evidence remain unavailable; Android Play Billing versus external Cashfree web/admin checkout still needs resolution under ADR-015. KMS provider/key is unknown; production encryption remains fail-closed. Manual review/allotment remain available.
- User asked for linked Terms/Privacy screens now and will supply approved content later. Reuse existing public legal/CMS viewers; show an honest unpublished state, do not invent legal text or consent versions. T-189 is TODO in TASKS/ROADMAP. New/current required consent remains unavailable until both approved versions are published; this is an explicitly tracked limitation, not a successful live signup claim.

### ADR-041 Vendor-owned delivery-slot cutoffs - Accepted, 2026-12-12
See [ADR-041_VENDOR_SLOT_CUTOFFS.md](ADR-041_VENDOR_SLOT_CUTOFFS.md). User selected separate cutoffs editable by each Vendor; legacy shared settings and recurring D-1 rules are preserved. T-192 owns implementation and verification.



### ADR-042 Source-only Vendor/Customer location UX ? Accepted, 2026-12-13
See [ADR-042_LOCATION_UX.md](ADR-042_LOCATION_UX.md). The explicit UX request
extends forms/GPS with device geocoding and installed-map review, retaining
manual coordinates, server coverage checks and all existing save confirmations.
No paid provider, dependency, API/schema change, live tracking or APK is authorized.


### ADR-043 Multi-product Customer subscriptions ? Accepted, 2026-12-13
The explicit user request extends the single-product setup to a single
subscription with revisioned per-product quantities and one generated order per
date. See [ADR-043_MULTI_PRODUCT_SUBSCRIPTIONS.md](ADR-043_MULTI_PRODUCT_SUBSCRIPTIONS.md).
Existing business/security rules remain; APK packaging is prohibited for T-194.


ADR-044 (2026-12-14): user-approved Customer Expenses extension and explicit delivered/upcoming/manual-entry semantics. See [ADR-044](ADR-044_CUSTOMER_EXPENSES.md).


ADR-045 (2026-12-14): screenshot-based Customer dashboard and explicit supported action mapping. See [ADR-045](ADR-045_CUSTOMER_DASHBOARD_REFERENCE.md).

ADR-046 (2026-12-15): user-approved combined Customer earnings/expense entries and monthly balance. See [ADR-046](ADR-046_CUSTOMER_EARNINGS_EXPENSES.md).

ADR-047 (2026-12-15): user-approved compact spacing across shared mobile and Admin UI. See [ADR-047](ADR-047_COMPACT_UI_DENSITY.md).

ADR-048 (2026-12-15): reusable compact single-choice filter menus replace wrapping list chip groups. See [ADR-048](ADR-048_COMPACT_FILTER_MENUS.md).

ADR-049 (2026-12-21): accepted city-aware discovery, compact actions and consistent role navigation per explicit user request. See [ADR-049](ADR-049_CITY_SEARCH_COMPACT_ROLE_NAVIGATION.md).

ADR-050 (2026-12-22): explicit user-approved pincode-assisted city/state and approximate coordinate autofill extends ADR-042. See [ADR-050](ADR-050_PINCODE_LOCATION_AUTOFILL.md). Existing GPS/manual values, save confirmations and serviceability rules remain.

ADR-051 (2026-12-22): user-approved application-wide visual redesign using supplied Dashboard/Product/Editor references, preserving all functionality and existing flows. See [ADR-051](ADR-051_REFERENCE_APPLICATION_DESIGN.md).

### ADR-052 Registration Basic plan and verification-independent discovery - Accepted, 2026-12-22
- Authority: user requests one month of default Basic after registration and same-city discovery without KYC. Follow-up explicitly allows unverified orders and requires outside-area listing warning with disabled Order/Subscription actions.
- Supersedes the no-default/manual-only portions of ADR-029 and KYC/coverage hiding of RULE-13/ADR-031. Preserve all existing Basic caps/features, server coverage enforcement, suspension/account/category locks, idempotency and audited admin grants.
- One-time SYSTEM registration grant when the business profile first becomes complete; database clock, calendar month in IST with month-end clamping; no payment/revenue fabrication or renewal by editing/retry. No automatic backfill/overwrite of existing assignments.
- Details: [ADR-052](ADR-052_REGISTRATION_PLAN_DISCOVERY.md).

### ADR-053 Vendor registration/trial/optional profile — Accepted, 2026-12-26
User approved implementation after the existing unchanged mobile/OTP screens.
Atomic registration, exact 30-day Basic trial, optional resumable profile and
independent KYC/plan/admin statuses. See [ADR-053](ADR-053_VENDOR_REGISTRATION_TRIAL_PROFILE.md).

ADR-054 (2026-12-28): approved Admin-managed category Vendor dashboard banners. See [ADR-054](ADR-054_CATEGORY_DASHBOARD_BANNERS.md).
