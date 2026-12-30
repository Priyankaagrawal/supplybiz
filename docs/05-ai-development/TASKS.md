# TASKS — Implementation Plan

| Field | Value |
|---|---|
| Status | Draft v0.1 |
| Owner | Technical Architect + Product Manager |
| Last updated | 2026-10-29 |
| Related | [ROADMAP](ROADMAP.md), [AGENTS](AGENTS.md), [SRS](../02-requirements/SRS.md), [TEST_CASES](../07-testing/TEST_CASES.md) |

## 1. How to Use
- **Default delivery cycle:** `TODO → IN_PROGRESS → READY_FOR_VERIFY → DONE`; `DEFERRED (SR-xx)` means approved post-delivery backlog, not completion; use `BLOCKED (Q-xx)` when required decisions are unresolved.
- **FAST implementation:** follow [PROMPTS.md](PROMPTS.md) §1; implement the smallest runnable slice and run targeted checks only. Do not mark DONE until manual verification and required DoD checks.
- **RUN / VERIFY:** follow PROMPTS §4 to start the affected service/app; verify the task's `Done when` behavior manually. Fix defects with PROMPTS §5.
- **Temporary mobile verification scope (2026-10-29):** run and verify mobile tasks on Android only. iOS builds, runs, runtime/device/simulator testing, signing, TestFlight, VoiceOver and E2E are deferred until after Android production release and do not block current task completion. Preserve iOS implementation/configuration; record iOS checks as deferred, never as passed. Other acceptance criteria and manual verification gates still apply.
- **FINALIZE:** after manual PASS, follow PROMPTS §6 for task-level checks, docs and DONE status; run PROMPTS §13 comprehensive checks only at module completion.
- **Dependency policy (ADR-030):** prerequisite tasks in DONE or READY_FOR_VERIFY permit downstream implementation against stable contracts. Pending manual verification or a prior module gate alone must not cause BLOCKED status or prevent selecting/implementing an otherwise eligible task. For a gate-only dependency, check its constituent prerequisite tasks are DONE or READY_FOR_VERIFY before implementation. Genuine missing decisions, unavailable contracts, unresolved defects and unmet prerequisites still block. Required prior module gates must pass before claiming integrated completion; module gates cannot pass until prerequisite tasks have manual PASS/DONE and their module gates pass. READY_FOR_VERIFY does not count as manual PASS or DONE.
- **Agent efficiency:** inspect only the selected row, direct dependencies and linked requirement sections; avoid loading the entire documentation set.

- Pick the highest-priority eligible task in ROADMAP daily order. Task IDs are stable references, not execution order. Update **Status** as work progresses (`TODO → IN_PROGRESS → READY_FOR_VERIFY → DONE`, or `BLOCKED (Q-xx)`).
- **Done when** criteria are in addition to the global Definition of Done in [AGENTS §6](AGENTS.md#6-definition-of-done-every-task).
- Layers: API = backend, MOB = Flutter, ADM = admin, OPS = infra/CI.
- Number ranges are reserved per milestone; gaps are intentional for later insertion.

## 2. M0 — Foundations
| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-001 | Create monorepo skeleton per FOLDER_STRUCTURE; melos, pnpm, turbo, .fvmrc, .nvmrc, editorconfig, bootstrap & codegen scripts | OPS | ADR-003 | — | `tools/bootstrap.sh` works on clean macOS; README commands verified | DONE |
| T-002 | Local native PostgreSQL/PostGIS setup and persistent upload directory | OPS | ENVIRONMENT_SETUP | T-001 | Native DB connects; root writable with restricted permissions; no container services required | READY_FOR_VERIFY (native PostgreSQL 17.11 host, PostGIS 3.6.4 enabled, authenticated/spatial queries and private persistent storage check pass; local host differs from CI PostgreSQL 16 baseline; manual PASS pending) |
| T-003 | CI pipelines (lint, test, build) with path filters | OPS | GIT_CICD §4 | T-001 | PR checks run for mobile/api/admin | DONE |
| T-004 | NestJS app skeleton: config validation, pino, OTel, Problem Details filter, health endpoints, request-id, rate limiter | API | ARCHITECTURE §7, QUALITY §2–3 | T-001 | `/health/ready` OK; error format test passes | DONE |
| T-005 | Prisma schema v1 for identity tables + migrations + seed (categories, plans) | API | DATA_DESIGN §3.1, §3.8, §7 | T-004 | Migration applies; seed idempotent | DONE |
| T-006 | Idempotency interceptor + `idempotency_keys` + outbox_events dispatcher | API | ARCHITECTURE §7 | T-005 | TC-500, TC-501 pass | DONE |
| T-007 | OpenAPI generation + CI diff + Dart & TS client generation | OPS/API | ADR-013 | T-004 | `tools/codegen.sh` produces clients; CI fails on drift | DONE |
| T-008 | Flutter app skeleton: flavors (dev/staging/prod), bootstrap, error zones, Firebase per flavor | MOB | MOBILE_STRATEGY §2 | T-001 | App runs on Android for all 3 flavors; iOS verification deferred | READY_FOR_VERIFY (targeted checks pass; Android runs and real Firebase configuration verification pending; iOS verification deferred) |
| T-009 | `ui_kit`: tokens, English fonts and core accessible components | MOB | UI_UX_GUIDELINES, DESIGN | T-008 | Focused widget/accessibility checks and representative screen smoke pass | READY_FOR_VERIFY (8 focused English widget/Android semantics/contrast/200% scale checks pass on pinned Flutter 3.35.7; English-only removal follows T-183; manual UI verification pending) |
| T-010 | English ARB strings, formatters (INR, IST dates) | MOB | ADR-019, RULE-01 | T-008 | Unit tests for `formatInr` (TC-502) | READY_FOR_VERIFY (formatter checks retained; T-183 English-only cleanup and English/IST fallback checks pass; manual PASS pending) |
| T-011 | Core network: dio, auth interceptor single-flight refresh, idempotency header, error mapping | MOB | MODULE_DESIGN §3.1, QUALITY §2.1 | T-007, T-008 | Unit tests for refresh race & mapping | READY_FOR_VERIFY (focused network/localization checks pass; live session integration belongs to T-015) |
| T-012 | Secure storage + drift DB with SQLCipher + migrations framework | MOB | ADR-006 | T-008 | DB opens encrypted; wipe on logout | READY_FOR_VERIFY (6 earlier focused storage tests plus Android native SQLCipher persistence/wrong-key/logout-wipe test pass; manual logout UI verification awaits auth; iOS deferred) |
| T-013 | Router with guards, shells placeholders, deep-link parser | MOB | MOBILE_STRATEGY §3–4 | T-008 | Guard unit tests; deep link test routes | READY_FOR_VERIFY (20 focused router/app-shell tests and targeted analysis pass; provisional A-17 customer tabs approved; native link registration awaits Q-33) |
| T-014 | OTP providers adapters (console, SMS, WhatsApp) + OTP service + rate limits | API | FR-001–FR-003, AUTH_SECURITY §2.1 | T-005, T-180 | TC-001–TC-006 pass (API) | IN_PROGRESS (2026-12-02: SMSGatewayHub production adapter and development-only fixed 123456 implemented under ADR-036; existing six-digit validation retained. Bounded HTTPS POST, exact-origin/no-redirect policy, sanitized provider errors, strict acceptance acknowledgement and fail-closed configuration. Thirty-three focused provider/OTP/session HTTP checks and one real PostgreSQL fixed-code/single-use/purpose-bound case pass; API typecheck/focused lint/build and regenerated client checks pass. Local dev environment enabled without logging credentials. Approved SMS environment values, live handset delivery/manual PASS and G0 remain pending; WhatsApp provider/template still TBD in Q-09. API README records commands and four manual steps.) |
| T-015 | Sessions: tokens, refresh rotation, reuse detection, logout/all, `/me`, roles, active role, consent | API | FR-005, FR-006, FR-009 | T-014 | TC-007–TC-010 pass | READY_FOR_VERIFY (development/test OTP dependency exception approved by user 2026-11-04; 24 focused checks pass, including 8 native PostgreSQL HTTP/session checks for consent, role persistence, rotation/reuse, concurrent refresh/logout and isolation; API lint/typecheck/build and 4 task-runner guards pass; prior Day 1 client compatibility retained; manual PASS and G0 pending; live T-014/Q-09 remains blocked; API README T-015 handoff) |
| T-016 | Mobile auth flow S-COM-01, S-COM-03–S-COM-05, consent; no language selector | MOB | US-001–US-005, US-007 | T-009–T-015, T-180, T-183 | Login → role switch → refresh/logout UI/API smoke; full auth E2E at G0 | READY_FOR_VERIFY (stable T-015 contracts/test-only OTP approach; 55 focused mobile + 8 UI-kit checks, clean mobile/UI-kit analysis, Android dev APK and 1 emulator auth/role/logout native-storage smoke pass; smoke uses simulated API, not live delivery; debugger-only real-DB manual harness supplied/static checks pass, not started; manual PASS, live T-014/Q-09, production legal config and G0 pending; mobile README T-016 handoff) |
| T-017 | Basic API `/config`, min-version force update and simple flags; no Remote Config campaigns | MOB/API | FR-408 | T-016 | Config persists/loads; min-version blocks unsupported Android app; no experimentation dependency | READY_FOR_VERIFY (4 focused API/version/native PostgreSQL HTTP checks, 31 focused mobile checks, clean API lint/typecheck/build and mobile analysis, Android dev APK and 1 native emulator cache/version/update smoke pass; mobile API responses simulated, separate API/DB evidence; manual PASS, TalkBack/store listing and module gates pending; iOS deferred; API/mobile README T-017 handoffs) |
| T-018 | Basic crash diagnostics using existing configuration and redacted logs; advanced analytics/performance telemetry deferred | MOB/API | QUALITY | T-008, T-004 | Android test diagnostic captured when configured; no PII; basic errors available; unavailable checks explicit | READY_FOR_VERIFY (2026-11-24: bounded local main-isolate framework/platform/zone/startup diagnostics with allowlisted Android build/environment identity and explicit nonfatal dev-only self-test; raw exceptions/stacks/account/request data omitted. API unhandled errors use sanitized Pino metadata with generic Problem Details preserved. All 14 focused mobile/flavor and 3 loopback API cases, clean API/mobile static checks/builds and self-test-enabled Android dev APK pass. No dependency/remote backend/schema/contract/iOS change. No attached device: native metadata/logcat/error capture, manual PASS/G5 pending; remote crash capture unavailable, not PASS. API/mobile README handoffs record commands/four steps.) |
| T-019 | Account deletion (API + S-COM-10) | API/MOB | FR-008, US-006, ADR-035 | T-016 | TC-012 pass | READY_FOR_VERIFY (2026-11-24: Q-20 approved; purpose-bound OTP confirmation, exact receivables warning, immediate account-wide session/push revocation and Android confirmation/local cleanup; durable 30-day deadline and bounded crash-safe personal/KYC/media erasure honoring recorded holds. 44 unique focused native/OTP/mobile checks pass across final runs; API checks/build, mobile/client analysis, shared admin typecheck and Android APK pass. Two additive migrations only on isolated test DB; no financial backfill/dependency/iOS change. No attached device: live OTP/native storage/TalkBack/manual PASS/G4 pending. Admin holds and long-term financial/audit operations remain T-161; backup/restore T-175. Mobile README has exact commands/four steps.) |

## 3. M1 — Vendor Core + Admin KYC
| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-020 | Local media multipart upload, validation/quarantine and authorized file stream | API | ADR-023, LOCAL_FILE_STORAGE, FR-012 | T-005, T-015, T-182 | TC-503/508; upload → metadata → attachment → authorized display; no raw paths or public KYC | READY_FOR_VERIFY (ADR-027 scope; 9 native HTTP/PostgreSQL/private-file checks pass for validation, inclusive limits, owner/admin isolation, immutable read audit, concurrent/restarted replay, rollback and cleanup; API lint/typecheck/build/schema, regenerated TS/Dart clients, client compile/analysis and 4 runner guards pass; manual PASS, full-disk drill, owning-task attachment/UI integration and G1 pending; API README T-020 handoff) |
| T-021 | Vendors module: category, business info, onboarding step, settings defaults | API | FR-010, FR-011, FR-016 | T-015 | TC-020–TC-022 | READY_FOR_VERIFY (8 native PostgreSQL HTTP checks pass for category/business validation, persisted step/restart, PostGIS location, real photo attachment/display, role/owner isolation, concurrent replay and rollback; API lint/typecheck/build/schema, TS/Dart codegen/client checks and 2 runtime + 4 runner checks pass; test DB migration only; manual API PASS, T-024 UI checks and G0/G1 pending; API README T-021 handoff) |
| T-022 | Manual KYC submission/review state machine, encrypted bank data, method and audit; automated providers deferred | API | FR-013–FR-015, ADR-024, TC-509 | T-020, T-021, T-152 | Submission → MANUAL_REVIEW → authorized VERIFIED/REJECTED with reason/audit/notification; automated checks NOT_RUN | READY_FOR_VERIFY (local API: 9 focused native PostgreSQL/HTTP/upload checks, 2 runtime smoke checks and 4 runner guards pass; API lint/typecheck/build/schema, regenerated TS/Dart clients, client checks and admin typecheck pass; test DB migration only; manual API PASS, T-024/T-151 UI, G0/G1 pending; in-app notices persisted, push NOT_RUN; staging/production KYC writes fail closed pending KMS; API README T-022 handoff) |
| T-023 | Service area (radius + pincodes) with PostGIS | API | FR-018 | T-021 | TC-028 | READY_FOR_VERIFY (2026-11-10 Windows ACL startup/media blocker fixed; 11 native HTTP/PostGIS service-area/onboarding checks, 6 storage/ACL checks, 2 runtime smoke checks and 4 runner guards pass; API lint/typecheck/build/schema and generated TS/Dart checks pass; local Node 23 differs from pinned 20; manual PASS and G0/G1 pending; API README T-023 handoff) |
| T-024 | Mobile onboarding S-V-01–S-V-04 with resumable drafts, uploads, FLAG_SECURE | MOB | US-010–US-013 | T-016, T-021, T-022 | TC-020–TC-027 (UI) | READY_FOR_VERIFY (22 focused onboarding/auth/router/storage checks, clean analysis, Android dev APK and 1 native encrypted-draft/migration/FLAG_SECURE smoke pass; generated-client HTTP responses simulated; manual live API/DB, SAF picker/PDF preview, TalkBack/200% full-flow PASS and G0/G1 pending; iOS deferred; mobile README T-024 handoff) |
| T-025 | Service area address/coordinate form with optional GPS; radius/pincode validation | MOB | US-014, SR-04 | T-016, T-023 | Valid coordinates/pincodes persist; invalid/outside coverage handled; no maps provider | READY_FOR_VERIFY (2026-11-10: clean mobile analysis, 9 focused checks, dev Android APK build/install, 2 native emulator encrypted-retry/form/200%-text/location-channel smoke checks and 4 runner guards pass; dependency downloads/build blocker resolved without source/dependency changes; mobile HTTP responses simulated; live API/DB, successful GPS fix/permission prompts, TalkBack/manual PASS and G0/G1 pending; mobile README T-025 handoff; iOS deferred) |
| T-026 | Catalog API: products CRUD, soft delete rule, stock movements, low-stock event | API | FR-030–FR-036 | T-021, T-020 | TC-035–TC-041 | READY_FOR_VERIFY (2026-11-10: 9 focused native PostgreSQL/HTTP/private-image checks, 2 native runtime checks and 4 runner guards pass; API lint/typecheck/build/schema, regenerated TS/Dart clients, TS compile and Dart analysis pass. Two additive migrations applied to isolated test DB only; Q-34 fixed at 10 packs. Subscription deletion/selection/financial hooks supplied; actual subscription/order/POS integration and BUSINESS+ inbox/push consumer remain downstream tasks, NOT_RUN here. Manual API PASS and G0/G1 pending; API README T-026 handoff.) |
| T-027 | Mobile products S-V-06, S-V-07, S-V-35 + cache | MOB | US-030–US-032 | T-026 | Screen build/lint/smoke; comprehensive widget/E2E at module gate | READY_FOR_VERIFY (2026-11-10: 17 focused mobile/router checks, clean analysis, final Android dev APK build/install, 1 native encrypted-cache/retry/200%-screen smoke, 10 native catalog API checks and 4 runner guards pass; API lint/typecheck/build and regenerated TS/Dart client checks pass. Added owned category product-options read. Mobile HTTP responses simulated; live UI/API/DB, SAF picker, TalkBack/manual PASS and G0/G1 pending; mobile README T-027 handoff; iOS deferred.) |
| T-028 | Customers API: vendor_customers CRUD, limits hook, link requests | API | FR-060–FR-064 | T-021 | TC-060–TC-064 | READY_FOR_VERIFY (2026-11-11: ADR-028 50-active pre-assignment allowance; assigned 100/250/500/1000 caps unchanged. Eight native PostgreSQL/HTTP customer checks, two runtime smoke checks, four runner guards, API lint/typecheck/build/schema and regenerated TS/Dart client checks pass. Additive migration applied only to isolated test DB. Owned CRUD/search/filter, atomic create/reactivation capacity, assignment/subscription hooks and consent-based link decisions implemented. Actual audited assignment, downstream order/subscription/ledger histories/statistics and accepted-link reader integration remain owning tasks; TC-063/full TC-064, mobile T-029/T-053, manual PASS and G0/G1 pending. See API README T-028 handoff.) |
| T-029 | Mobile vendor customers S-V-12–S-V-14 (tabs stubbed until M2/M3) | MOB | US-060–US-062 | T-028 | Widget tests | READY_FOR_VERIFY (2026-11-11: 23 focused customer/router checks, clean mobile analysis, one native Android encrypted-snapshot/retry/200%-detail/dialer-channel smoke, dev APK build and four runner guards pass. Typed list/detail/add/edit, complete cached search/status/subscription filters, normalized mobile validation, email clearing, confirmed inactivation/reactivation, linked-mobile protection, plan-limit guidance and explicit durable retries implemented. HTTP simulated; live UI/API/DB, valid dialer launch, manual TalkBack/PASS and G0/G1 pending. Activity tabs/Add Order unavailable until M2/M3; no fake stats. No API/client/dependency changes; see mobile README T-029 handoff; iOS deferred.) |
| T-030 | Dashboard API (direct SQL metrics; no cache service) | API | FR-020–FR-022 | T-026, T-028 | TC-030 | READY_FOR_VERIFY (2026-11-19: authenticated vendor dashboard/header with selected IST date, scheduled all/pending/completed counts, exact delivered/POS sales and lifetime recorded earnings, current milk L/ML volume/unknown-unit disclosure and active customers. Repeatable direct SQL snapshot/no-store, role/tenant/status/date guards, basic pre-assignment/expiry read; no cache/migration/dependency/backfill/grant change. Seven focused API cases on isolated PostgreSQL including injected failure/recovery, one generated Dart transport smoke, API/TS build/typecheck/lint and Dart analysis pass. OpenAPI/TS/Dart regenerated: one path/one schema added, zero changed existing. T-031 UI/cache/actions, manual PASS and G4 pending; iOS deferred. API README records commands/four verification steps.) |
| T-031 | Mobile vendor shell, bottom nav, dashboard S-V-05, More S-V-19 | MOB | US-020 | T-030 | TC-030–TC-031 | READY_FOR_VERIFY (2026-11-19: vendor Home metrics/header/date selection, bounded encrypted account/role/environment/date cache with server IST last-updated state, verification/plan guidance and operational More menu implemented within five-tab shell. Pending maps to existing ONGOING query/date; active milk/customer lists and product editor reused. Future reports/plan/settings/help UI disabled under owning tasks, deferred items absent. Twenty-one focused mobile cases plus one native HTTP/PostgreSQL pending-count parity case, clean analysis and final Android dev APK pass. No API/contract/schema/dependency changes; English l10n regenerated. Native storage/OS restart/TalkBack/private-photo/live UI-API-DB/manual PASS/G4 NOT_RUN: no attached device; iOS deferred. Mobile README records exact commands/five manual steps.) |
| T-032 | Vendor notifications infra: push tokens, FCM adapter, inbox API, prefs | API | FR-100–FR-103 | T-015, T-181 | TC-100–TC-102 | READY_FOR_VERIFY (2026-11-11: 13 native notification/worker/session checks, 5 simulated FCM adapter checks, 9 KYC regression cases, 2 runtime smoke checks and 4 runner guards pass; API lint/typecheck/build/schema and regenerated TS/Dart client checks pass. Additive migration applied only to isolated test DB; owned device tokens, preferences, role inbox, retention, transactional KYC jobs and logout/token-rotation races checked. Real FCM/Android delivery, T-033 UI, remaining domain producers/entitlement-gated STOCK_LOW consumption, manual PASS and module gates pending; API README T-032 handoff.) |
| T-033 | Mobile notifications center + push handling + permission pre-prompt | MOB | US-100, US-101 | T-032 | TC-100–TC-104 | READY_FOR_VERIFY (2026-11-11: 13 focused mobile/router checks, one native Android inbox/permission/200%/encrypted-consent smoke and analysis pass; normal dev APK rebuilt/installed. Role inbox/read/clear/preferences and owned warm/cold push navigation with confirmed role switching implemented. HTTP/FCM simulated; real provider/OS delivery, live UI/API/DB, manual TalkBack/PASS, remaining domain fan-out/destinations and module gates pending; iOS deferred. See mobile README T-033 handoff.) |
| T-150 | Admin app skeleton, login + TOTP, RBAC, session | ADM/API | FR-400, ADR-026 (Q-25 permissions approved; production domain Q-33 does not block localhost) | T-015, T-180 | Real Next.js checks; admin login/TOTP/RBAC/session smoke; comprehensive tests at G1 | READY_FOR_VERIFY (12 focused API/password/PostgreSQL checks, 2 admin CSRF/cookie checks and 2 native-runtime checks pass; production Next.js → BFF → API → DB enrolment/login/permissions/logout smoke passes; API/admin lint/typecheck/build, generated TS/Dart clients, Dart analysis and 4 runner guards pass; manual browser/accessibility/HTTPS, live provisioning, hosted CI and G1 pending; admin README T-150 handoff; 2026-12-11 user-requested public Admin preview and browser origin/CSRF checks pass, separate runtime and URL in build/admin-tunnel-20261211/README.md; real account login not attempted) |
| T-151 | Admin manual KYC queue/review with document audit and explicit provider NOT_RUN state | ADM/API | FR-402 | T-022, T-150, T-152 | TC-402/403/509; only permitted reviewers decide with reason/method/audit; no simulated provider verification | READY_FOR_VERIFY (10 focused native KYC/API/production Next.js checks, 4 admin security checks, 2 native runtime checks and 4 runner guards pass; API/admin lint/typecheck/build pass; manual queue/case review, watermarked private viewer, audited reads and CSRF/idempotent decisions wired; browser PDF/keyboard/200%/manual PASS, deployed HTTPS and G0/G1 pending; provider checks/push NOT_RUN; admin README T-151 handoff) |
| T-152 | Audit module + viewer S-A-16 | API/ADM | FR-411 | T-150 | TC-408 | READY_FOR_VERIFY (6 focused native PostgreSQL/HTTP audit checks including production Next.js viewer smoke, 2 CSRF/cookie checks, 2 native runtime checks and 4 runner guards pass; API/admin lint/typecheck/build, regenerated TS/Dart clients and Dart analysis pass; additive migration applied to isolated test DB only; manual browser/accessibility/PASS, deployed HTTPS and G1 pending; retention remains Q-20; admin README T-152 handoff) |
| T-153 | Admin categories S-A-08 | ADM/API | FR-405 | T-150 | CRUD tests | READY_FOR_VERIFY (7 native PostgreSQL/HTTP/production Next.js checks, 4 admin security checks, 2 native runtime checks and 4 runner guards pass; API lint/typecheck/build, admin lint/TypeScript/build, regenerated TS/Dart clients and Dart analysis pass; prior permission blocker resolved by user approval; manual browser/keyboard/200%/PASS, deployed HTTPS and G0/G1 pending; admin README T-153 handoff) |

## 4. M2 — Ordering Loop
| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-040 | Addresses API: validated address/pincode/coordinates; no geo-provider adapter | API | FR-291 | T-015 | TC-290 | READY_FOR_VERIFY (2026-11-12: ADR-030; 7 focused native PostgreSQL/PostGIS/HTTP address checks, 2 native runtime smokes and 5 runner guards pass. Owned CRUD, strict numeric/pincode validation, one-default concurrency, soft delete/promotion, 24-hour user-scoped atomic replay and API-restart recovery implemented. API lint/typecheck/build/schema, regenerated TS/Dart clients and client compile/analysis pass. Additive migration applied only to isolated test DB; Windows ACL/network permissions required for checks/codegen. T-047 UI, downstream discovery/checkout integration, manual PASS and G0/G1/G2 pending; live OTP NOT_RUN and iOS deferred. See API README T-040 handoff.) |
| T-041 | Discovery API: geo coverage, Nearby/Popular, verified vendor details, products, search and favorites; no ratings | API | FR-202, FR-210–FR-212, FR-214, ADR-031 | T-023, T-026, T-022, T-084, T-103 | TC-200–TC-210 active cases only; no rating sort/reviews dependency | READY_FOR_VERIFY (2026-11-12: five native PostgreSQL/PostGIS/HTTP/media cases, two runtime smokes, five runner guards and API lint/typecheck/build/schema plus regenerated TS/Dart client checks pass. RULE-13 eligibility, literal vendor/product search, paise/MOQ details, attached-image isolation, favorite-first Nearby/30-day completion Popular, signed bounded keyset pagination and transactional favorite replay implemented. Additive favorites/holiday/order read foundations migrated only to isolated test DB. Actual T-045/T-049 order/delivery/financial writers, T-074 holidays, configured business hours, T-044 UI, manual PASS and G0/G1/G2 pending; no live provider or iOS pass claimed. See API README T-041 handoff.) |
| T-042 | Customer home API: categories and today’s deliveries; marketing banners deferred | API | FR-201 | T-041 | TC-201 | READY_FOR_VERIFY (2026-11-12: six native PostgreSQL/HTTP cases, two runtime smokes, five runner guards and API lint/typecheck/build/schema plus regenerated TS/Dart client checks pass. English enabled/coming-soon supply categories, DB-time IST date, accepted-link-owned current statuses/snapshot items, scoped 20-row keyset pagination and private-data minimization implemented. Existing owned orders remain readable after suspension/expiry/inactivation; no mobile-match authorization. Additive item read foundation migrated only to isolated test DB. Synthetic DB order fixtures used; T-045/T-049 actual writers, T-043 UI, manual PASS and G0/G1/G2 remain pending; no live OTP/iOS claim. API README T-042 handoff.) |
| T-043 | Mobile customer shell + Home S-C-01, location S-C-02, search S-C-03 | MOB | US-200–US-202 | T-042, T-016, T-047 | TC-200–TC-203 | READY_FOR_VERIFY (2026-11-12: 22 focused mobile/router checks, clean analysis, one final native Android encrypted-location/recent-search/restart/logout/200%-Home smoke, normal dev APK build/install and five runner guards pass. Generated-client Home feed, responsive category grid/Coming soon, snapshot/status pagination with IST-day recovery, notification bell, manual/GPS/saved location and serviceable category/keyword search with encrypted account-scoped recent queries implemented. HTTP simulated; live UI/API/DB, actual GPS/OS dialogs, manual TalkBack/PASS and module gates pending; iOS deferred. Vendor details/cart remain T-044/T-046; no API/schema/dependency changes. Mobile README T-043 handoff.) |
| T-044 | Mobile discovery S-C-05–S-C-08, S-C-37 | MOB | US-210, US-211 | T-041, T-016 | TC-204–TC-210 | READY_FOR_VERIFY (2026-11-12: 32 focused discovery/Home/router checks, clean analysis, one final native Android encrypted-cart/favorite-restart/exact-replay/logout/200%-product smoke, normal dev APK build/install and five runner guards pass. Generated-client Nearby/Popular and Favorites lists, authenticated vendor/product details, Products/Subscription/About tabs, durable favorite replay/expiry guard, MOQ/stock controls and encrypted account-scoped single-vendor local cart/badge implemented. HTTP simulated; live UI/API/DB, manual TalkBack/PASS and module gates pending; iOS deferred. Checkout remains T-046, subscription creation T-078 and configured hours unavailable in T-041. No API/schema/dependency changes; see mobile README T-044 handoff.) |
| T-045 | Orders API: quote, place (FR-225 validations), state machine, history, capacity | API | FR-040–FR-046, FR-220–FR-225, ADR-032 | T-026, T-028, T-006, T-015, T-040, T-022, T-084, T-103 | TC-045–TC-051, TC-220–TC-232; ADR-032 vendor settings, NEW-only fee-free customer cancellation, POD Cash/UPI-only checkout | READY_FOR_VERIFY (2026-11-13: 11 focused native HTTP/PostgreSQL cases, 1 targeted transition recheck, 2 runtime smokes and 5 runner guards pass; API lint/typecheck/build/schema, regenerated OpenAPI/TS/Dart clients, TS compile and Dart analysis pass. ADR-032 POD Cash/UPI-only quote/place, server paise/address/coverage/date/stock/capacity validation, consent-safe customer creation, permanent actor-scoped replay, versioned transitions through OUT_FOR_DELIVERY, NEW-only fee-free cancellation, owned history/timeline and transactional inbox/outbox implemented. Additive migration applied only to isolated test DB. Configured vendor slots required; T-106 settings UI, T-046/T-048 mobile, T-049 financial delivery, T-051 reorder, T-052 remaining event integration, live OTP/push, manual PASS and module gates pending; iOS deferred. See API README T-045 handoff.) |
| T-046 | Mobile cart & checkout S-C-11, place new order S-C-12 | MOB/API | US-220, US-221 | T-045, T-040, T-016, T-047 | TC-220–TC-232 | READY_FOR_VERIFY (2026-11-13: 27 focused mobile/discovery/router checks, one native PostgreSQL/HTTP checkout-options case, five runner guards, clean mobile/API/client checks, one native Android encrypted restart/retry/cart-lock/200% confirmation/logout smoke and normal dev APK build/install pass. Typed cart and one-time Milk/Water order entry, owned addresses, server dates/slots and quotes, POD Cash/UPI, price reconfirmation, product errors and durable account-scoped same-key recovery implemented. Supporting read contract/clients/l10n/routes regenerated; no migration/dependency. Mobile HTTP simulated; live UI/API/DB, manual TalkBack/PASS and module gates pending. Subscription creation remains T-078, tracking T-051; iOS deferred. See mobile README T-046 handoff.) |
| T-047 | Mobile addresses S-C-28/29 | MOB | US-290 | T-040, T-016 | TC-290 | READY_FOR_VERIFY (2026-11-12: 21 focused mobile/router checks, clean analysis, one native Android encrypted-retry/restart/200%/delete smoke, final dev APK build/install and five runner guards pass. Profile-linked typed list/add/edit, validated manual/GPS coordinates, default switching, confirmed deletion, explicit encrypted account-scoped retries, 24-hour retry guard and accepted-write/failed-refresh recovery implemented. HTTP simulated; live UI/API/DB, actual GPS fix/permissions, manual TalkBack/PASS and G0/G1/G2 pending; iOS deferred. No API/schema/dependency changes; mobile README T-047 handoff.) |
| T-048 | Mobile vendor orders S-V-08–S-V-10 | MOB | US-040–US-042 | T-045, T-016 | TC-045–TC-050 | READY_FOR_VERIFY (2026-11-13: 19 focused order/router checks, one targeted permission-cache recheck, five runner guards, clean mobile analysis, one native Android encrypted offline/restart/replay/200%/logout smoke and normal dev APK build/install pass. Generated-client list/detail/reject UI, combined filters/pagination, owned contact/snapshots/bill/payment/source/IST timeline, versioned accept/reject/packed/start-delivery, normalized dialer channel, bounded encrypted cache and permanent explicit retry/conflict refresh wired. No API/schema/dependency change; English l10n regenerated. HTTP/dialer-channel responses simulated; live UI/API/DB/FCM, actual OS dialer, manual TalkBack/PASS and module gates pending. Delivery completion/payment collection remain T-049/T-050; iOS deferred. Mobile README T-048 handoff.) |
| T-049 | Deliveries API + transactional delivered side effects (ledger debit and stock) | API | FR-080, FR-081 | T-045, T-070 | Delivery replay creates exactly one stock movement/debit; full flow at G2 | READY_FOR_VERIFY (2026-11-14: nine native HTTP/PostgreSQL delivery cases, three targeted order/catalog regressions, two runtime smokes, five runner guards and eight mobile order compatibility tests pass. API lint/typecheck/build/schema, regenerated OpenAPI/TS/Dart clients and client checks pass. Owned delivery tabs/cards, versioned DELIVERED/FAILED, atomic snapshot debit/stock/optional immutable off-platform receipt-credit/history/notice and permanent replay implemented. Additive migration applied only to isolated test DB; no ledger grant changes or historical financial backfill. T-050 delivery UI/offline queue, T-071 remaining payment integration, live FCM, manual PASS and G2 remain pending; iOS deferred. API README T-049 handoff records commands and manual steps.) |
| T-050 | Mobile deliveries S-V-16 with outbox + sync queue S-V-34 | MOB | US-080 | T-049, T-012 | TC-086–TC-088, TC-504 | READY_FOR_VERIFY (2026-11-14: delivery forms/cards and durable FIFO queue completed with network-constrained Android WorkManager, shared native engine leases, snapshot/key/session/logout fencing, stable retry/audit identity and authoritative conflict rollback. Optional validated clientCreatedAt stored separately from server event/financial time; additive migration applied only to isolated test DB, OpenAPI/TS/Dart clients regenerated. 44 focused mobile checks, ten native delivery/audit cases, two runtime smokes, five runner guards, API/mobile/client checks, two native Android scenarios and actual process-kill/two-headless-worker replay smoke pass; mobile/probe HTTP simulated, separate API/DB evidence real. Normal dev APK rebuilt/restored; test jobs/fixture storage cleaned. Three pre-existing customer-router placeholder failures remain outside this task. Live UI/API/DB/FCM, manual TalkBack/PASS and G2 pending; iOS deferred. Mobile/API README T-050 handoffs contain exact commands and five manual steps.) |
| T-051 | Customer my orders & tracking S-C-13/14, cancel, reorder | MOB/API | US-240, US-241 | T-045, T-049, T-016 | TC-240–TC-245 | READY_FOR_VERIFY (2026-11-14: seven focused mobile cases, four targeted native PostgreSQL/HTTP cases, five runner guards, API build/lint/typecheck, mobile/client analysis and one native Android encrypted restart/cancel replay/200%/logout smoke pass. Customer history/tracking, owned vendor dialer, persisted timeline/reasons, NEW-only confirmed cancellation with permanent retry, trusted-notice refresh and current-price reorder with unavailable items/atomic cart replacement implemented. OpenAPI/TS/Dart/English l10n regenerated; no migration/dependency. Broader compatibility command declined, NOT_RUN; first Android install lost the emulator, retry passed. Mobile HTTP/dialer simulated; live UI/API/DB/FCM, actual OS dialer/process restart, manual TalkBack/PASS and G2 pending; iOS deferred. Mobile README T-051 handoff records exact commands/manual steps.) |
| T-052 | Order notifications fan-out (all FR-101 order events) + deep links | API/MOB | FR-101, FR-104 | T-032, T-045 | TC-103–TC-104 | READY_FOR_VERIFY (2026-11-14: seven order event paths verified; trusted owned notices refresh already-active customer Home/orders and vendor orders, with cold/warm role-confirmed navigation. Three real HTTP/PostgreSQL cases cover 12 inbox rows/17 multi-device jobs, replay/restart/concurrent dispatch, rollback and preferences. 39 mobile/router checks, one native Android SQLCipher/200% smoke, static/build checks and five runner guards pass. Mobile HTTP/FCM transport simulated; live FCM disabled in dev, manual TalkBack/PASS and G2 pending; iOS deferred. No contract/migration/dependency changes. See API/mobile README handoffs.) |
| T-053 | Link offline customer flow S-C-38 | MOB/API | FR-064 | T-028 | TC-064 | READY_FOR_VERIFY (2026-11-16: customer Home owned link prompts, confirmed accept/decline, paginated refresh/resume and encrypted account/environment-scoped same-choice/key retry implemented. 26 mobile/Home/router checks, nine native HTTP/PostgreSQL checks, clean analysis, normal Android APK build, one native Android consent/cache/recreation/logout/200% smoke and five runner guards pass. Mobile HTTP simulated; real API evidence separately proves consent/ownership and checkout linking. Temporary read-only emulator used after existing emulator/SDK discovery issues; normal APK output restored. No API/schema/dependency/router changes; English l10n regenerated. Customer ledger readers/UI remain T-082/T-083; live OTP/UI/API/DB journey, manual TalkBack/PASS and G2 pending, iOS deferred. See mobile/API README handoffs; 2026-12-11 Home-level resume refresh fixes initially empty/collapsed link prompt for already registered Customers. New pre-fix reproduction, 22 mobile and nine real isolated API/DB customer cases, analysis/test lint and verified universal debug APK pass; manual combined native check remains pending. build/testing-20261211/CUSTOMER_LINK_FIX.md.) |

## 5. M3 — Daily Operations
| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-070 | Ledger module: entries, balances, reversal, reconciliation job, DB grants | API | FR-110–FR-116, ADR-021 | T-005, T-028 | Append-only ledger, reversal, atomic balance and reconciliation; no order dependency cycle | READY_FOR_VERIFY (2026-11-11: 17 focused checks pass: 6 boundary/IST-clock unit and 11 native PostgreSQL financial/grant/reconciliation cases; 2 native runtime checks, 5 runner guards, API lint/typecheck/build/schema and CLI static compile pass. Runtime-only CLI reconciles 3 durable batches. Additive migration and separate ownership/grants applied only to isolated supplybiz_service_area_test; operator credentials kept outside runtime .env. Internal append/reversal, permanent replay identity, atomic balance/audit triggers, scoped locks, table/column privilege denial and bounded durable 00:15 IST reconciliation implemented. No public financial routes or entitlement policy added; actual order/POS/payment/claim wiring, manual PASS and G2 remain pending; API README T-070 handoff.) |
| T-071 | Wire DEBIT/CREDIT side effects for delivered orders & payments | API | RULE-10 | T-070, T-049 | TC-087, TC-111 | READY_FOR_VERIFY (2026-11-14: 16 native payment/delivery cases, two targeted delivery-to-payment read rechecks, two runtime smokes and five runner guards pass; API lint/typecheck/build/schema and regenerated TS/Dart client checks pass. Owned standalone external payment recording atomically creates immutable receipt/PAYMENT CREDIT with permanent replay; owned list/month/positive-receivable summary includes real T-049 delivery receipts. Exact paise, date/scope/role/plan/expiry guards, concurrency/recreation replay and rollback implemented. Nullable replay-hash migration applied only to isolated test DB; no ledger grant changes or historical financial backfill. Manual PASS, full mobile journey, actual process-restart verification, live providers and G2 pending; iOS deferred. See API README T-071 handoff.) |
| T-072 | Subscriptions API: CRUD, approval, pause/resume/skip, cutoff logic | API | FR-070–FR-073, FR-076, FR-077, FR-230–FR-232 | T-045 | TC-070–TC-079 | READY_FOR_VERIFY (2026-11-16: ADR-033 resolves Q-15/Q-19. Owned vendor/customer CRUD, approval/rejection, BUSINESS+ auto-accept, exact plan estimates, effective-date revisions, pause/resume/skip/cancel and transactional references/notices implemented; setup creates no stock/ledger/receipt effects. 16 focused policy/native HTTP/PostgreSQL checks, one cutoff-message recheck, API lint/typecheck/build/schema, regenerated TS/Dart client checks and five runner guards pass. Two additive migrations applied only to isolated test DB, including index-name normalization; no financial backfill or grant/dependency changes. Seeded generated orders exercise skip boundaries, not the actual T-073 job. T-073 generation/reference retirement, T-075 settings/TC-078, T-076/T-078 mobile/statements, configured popularity, live FCM/manual PASS and G3 pending; iOS deferred. See API README handoff.) |
| T-073 | PostgreSQL-backed generation job at 22:00 IST, idempotency, restart catch-up and alerts | API | FR-074, NFR-006, ADR-023 | T-072, T-181 | TC-080–TC-084 | READY_FOR_VERIFY (2026-11-16: durable 100-row scan/25-subscription vendor batches, atomic first-date/late-enrolment jobs, persisted catch-up/progress, T-181 leases/retries and deduplicated deadline SYSTEM audit/log alerts implemented. Current plan/settings/calendar/caps/prices create immutable NEW or BUSINESS+ ACCEPTED KHATA orders without generation money/stock; actual positive/zero deliveries and reference retirement included. 13 generation checks plus 25 subscription/settings compatibility and two delivery regressions pass, including real HTTP/PostgreSQL, 101-subscription paging and actual child-process kill/restart. API build/typecheck/lint/schema pass; additive migration applied only to isolated test DB, no contract/dependency/grant changes. Manual PASS/G3, deployed capacity/external alert routing and live FCM pending; iOS deferred. Exact commands and five manual steps in API README.) |
| T-074 | Holidays / pause / availability API + order cancellation side effects | API | FR-082–FR-085, RULE-20 | T-073 | TC-089–TC-091 | READY_FOR_VERIFY (2026-11-17: owned holiday/availability/impact APIs with shared settings version, server IST dates and expiry-aware reducing controls. Atomic RULE-20 cancellation preserves progressed/past/foreign orders and financial history; timelines, customer/subscriber notices, USER audit and permanent replay commit together. Eight native HTTP/PostgreSQL cases including actual generation/race/app recreation plus two checkout/transition regressions pass; six generated-client/mobile notice checks, API/client static checks, schema and Android dev build pass. Additive replay-table migration applied only to isolated test DB; OpenAPI/TS/Dart regenerated with exact string date requests. No dependency/grant changes or new services/devices. T-077 UI, live FCM/manual PASS and G3 pending; iOS deferred. Exact commands and five manual steps in API/mobile READMEs.) |
| T-075 | Subscription settings API (auto-accept, caps, pause all) | API | FR-075 | T-072 | TC-078 | READY_FOR_VERIFY (2026-11-16: owned versioned settings, BUSINESS+ auto-accept, availability/window, pause-all, exact shared order/milk caps, summary and paginated customers implemented. Atomic USER audit/24-hour replay, expired-cache version fencing and typed clear flags included. 25 targeted API/policy checks, one generated Dart transport smoke, API lint/typecheck/build/schema, regenerated TS/Dart client checks and five runner guards pass. Additive migration applied only to isolated test DB; no grant/dependency/financial-history changes. Persisted settings gate candidates and actual checkout caps; actual T-073 generation/TC-078 E2E, T-076 UI/a11y/manual PASS and G3 pending; iOS deferred. API/mobile README handoffs include exact commands and five manual steps.) |
| T-076 | Mobile vendor subscriptions S-V-15, S-V-21 | MOB | US-070–US-073 | T-072, T-075 | Screen build/lint/smoke; full E2E at module gate | READY_FOR_VERIFY (2026-11-17: owned vendor list/detail/create/edit/approval, pause/resume/skip/cancel, exact calendar estimates and plan-aware settings/cap/window clears implemented. Encrypted account/environment-scoped cache and saved same-key/version retries include local acknowledgement, expiry/conflict and permission/disposal guards. Generated APIs retained with feature-owned calendar-date wire adapter; English l10n regenerated, no API/migration/dependency changes. 21 focused controller/widget/router checks, clean analysis, normal Android dev APK and one native SQLCipher/recreation/replay/logout/200% scenario pass. HTTP simulated; normal APK restored, temporary emulator shut down and original offline emulator preserved. Live UI/API/DB/FCM, manual TalkBack/PASS and G3 pending; iOS deferred. Exact commands and five manual steps in mobile README.) |
| T-077 | Mobile availability & holidays S-V-22 | MOB | US-081 | T-074 | TC-089–TC-091 | READY_FOR_VERIFY (2026-11-18: More → availability/holidays uses generated T-074 owned APIs for accepting-today, open-ended pause/resume, server IST holiday picker/reason, impact-count confirmation and future-only deletion. Server plan/version/role guards, cached-write fencing and encrypted account/environment saved body/key recovery preserve cancellation integrity. Eighteen focused controller/widget/transport/router checks, clean analysis and normal Android dev APK build pass; includes 200% pause, picker/dialog lifetime and local acknowledgement-write recovery. No API/schema/dependency/financial-history changes or API client regeneration. Device/native storage/OS-kill/TalkBack/live UI–API–DB/FCM NOT_RUN: no connected Android device/emulator; discovery-only adb daemon stopped. Manual PASS/G3 pending, iOS deferred. Exact commands and five manual steps in mobile README.) |
| T-078 | Mobile customer subscriptions S-C-09, S-C-10, S-C-15, S-C-16 (+ statement) | MOB | US-074–US-076 | T-072, T-082, T-016 | TC-070–TC-077 | READY_FOR_VERIFY (2026-11-18: generated customer plans/setup/list/manage, confirmed create/cancel, versioned edit/pause/resume/skip and monthly statement implemented. Address-owned server plans, cash-only unset payment UPI, exact paise/negative advances, encrypted account/environment saved-key recovery and cutoff/effective-date feedback preserve scope. Statement reads actual delivered snapshots plus shared vendor ledger without invented payment allocation. 32 focused mobile/vendor/router/notice tests, two native HTTP/PostgreSQL statement/parity/reversal/ownership/expiry cases, clean API/client/mobile checks, five runner guards and normal Android dev APK build pass. OpenAPI/TS/Dart regenerated: one path/two schemas added, existing semantics unchanged; no migration/dependency/grant changes. Device/native SQLCipher/OS-kill/TalkBack/live UI–API–DB/FCM NOT_RUN: no connected Android device. Manual PASS/G3 pending; iOS deferred. Exact commands and five manual steps in API/mobile READMEs.) |
| T-079 | Quick sale API | API | FR-050–FR-054 | T-070, T-026, T-028 | TC-055–TC-059 | READY_FOR_VERIFY (2026-11-17: owned complete/list/detail APIs, immutable POS receipts/items, exact vendor-editable rate snapshots and atomic stock/gross SALE debit/paid SALE credit implemented. Anonymous walk-ins require full payment and create no customer/ledger; CASH/UPI/OTHER records external payment only. Permanent replay, DB scope/immutability/bill checks forced before side effects, current plan/role/stock guards and untrusted offline audit time protect writes. Ten final native HTTP/PostgreSQL financial/concurrency/recreation/rollback cases and one generated-Dart transport smoke pass; API/client build/typecheck/lint/schema/analysis pass. Additive sales migration applied only to isolated test DB; OpenAPI/TS/Dart regenerated, no dependency/grant/backfill changes. T-080 UI/native offline TC-059, T-100 reports, manual PASS and G3 pending; iOS deferred. Exact commands/five manual steps in API/mobile READMEs.) |
| T-080 | Mobile quick sale S-V-11 with outbox | MOB | US-050, US-051 | T-079, T-050 | TC-055–TC-059 | READY_FOR_VERIFY (2026-11-18: More → Quick Sale implements walk-in/customer modes, product/customer search, qty/rate edits, exact totals/full/partial payment, pending queue and server-only receipts. Encrypted native-leased FIFO/cache, provisional stock, stable draft key/body/audit time, bounded retry/review, acknowledgement recovery and shared Android/off-screen sync preserve financial identity. Thirty-one focused POS/transport/delivery/router checks, clean analysis and normal Android dev APK build pass; HTTP simulated, T-079 native money evidence separate. No API/schema/dependency/ledger changes or API client regeneration. Native smoke supplied/analyzed but NOT_RUN: no physical device and two task-owned read-only API-34 emulator boots remained unstable/offline; both instances/adb stopped. Actual SQLCipher/worker/OS-kill TC-059, live UI–API–DB, TalkBack/manual PASS/G3 pending; iOS deferred. Exact commands and five manual steps in mobile README.) |
| T-081 | Mobile vendor Khata S-V-23–S-V-26 (payments, claims, opening, reversal) | MOB | US-110–US-114 | T-070, T-082, T-016 | TC-110–TC-116 | READY_FOR_VERIFY (2026-11-18: vendor accounts/search/tabs/month ledger, net collections, payment/opening/reversal sheets and claim confirmation/rejection implemented. Added owned account/collection reads and active-KHATA public opening/reversal routes; append/balance/audit/minimal permanent replay commit together. Recursive correction roots preserve exact net receipts/product history; existing settlement expiry remains. Encrypted account/environment uncertain financial key/body, fresh-write and role/plan/current-due guards protect retries. Twenty-five mobile/client/router/notice checks, 17 native HTTP/PostgreSQL + six ledger unit checks, API/client/mobile build/typecheck/lint/analysis and normal Android dev APK pass. OpenAPI/TS/Dart regenerated: four paths/seven schemas added, existing semantics unchanged. No schema/dependency/grant/backfill changes. Native Android storage/recreation/TalkBack/live UI–API–DB/FCM NOT_RUN: no attached device; manual PASS/G3 pending, iOS deferred. Commands/five manual steps in API/mobile READMEs.) |
| T-082 | Customer Khata API (summary, vendor entries, claims) + personal contacts/entries API | API | FR-250–FR-253 | T-070 | TC-250–TC-255 | READY_FOR_VERIFY (2026-11-17: accepted-link summary/month ledger parity, exact signed totals, owned/versioned personal CRUD/soft deletion and pending/confirmed/rejected claim APIs implemented. Current-due rechecks, unique CLAIM credit, source/audit/notice/replay transaction and expiry settlement guards protect money; minimal immutable acknowledgements retain no personal text. Payment UPI is separate/unpublished by default, explicitly vendor-published to linked customers; KYC is never reused. Thirteen native HTTP/PostgreSQL cases, two Dart transport smokes, API/client build/typecheck/lint/schema/analysis and semantic contract comparison pass (13 new paths/24 schemas, zero changed existing). Additive migration applied only to isolated test DB; OpenAPI/TS/Dart regenerated with no dependency/grant/backfill changes. T-078/T-081/T-083 UI/Android UPI TC-254, live FCM/manual PASS and G3 pending; iOS deferred. Exact commands/five manual steps in API/mobile READMEs.) |
| T-083 | Mobile customer Khata S-C-17–S-C-20 with Android UPI intent and no-UPI-app fallback; iOS validation after Android release | MOB | US-250–US-252 | T-082, T-016 | TC-250–TC-256 | READY_FOR_VERIFY (2026-11-19: customer summary/tabs/monthly vendor ledger and personal contact/Gave/Got CRUD wired to generated APIs. Android validates UPI intent and ignores provider results; encrypted pre-launch review never auto-launches or claims on return/recreation, explicit paid submits PENDING only, cash-only unset VPA and exact immutable retry preserve approved rules. Offline QR/VPA/Copy fallback uses justified pure-Dart BSD-3-Clause qr 3.0.3. Thirty focused customer/transport/router checks, clean analysis and normal Android dev APK pass. No API/schema changes. Native UPI/no-handler/QR scan/SQLCipher/OS-kill/TalkBack/live UI–API–DB/manual PASS/G3 NOT_RUN: no attached device; HTTP/storage/UPI test responses simulated. TC-256/iOS deferred. Mobile README records exact commands/five manual steps.) |
| T-084 | Plan gating guard and customer-limit hook using audited manual assignments; default plans for test fixtures only | API | FR-122, FR-123, ADR-029 | T-028, T-015 | TC-120–TC-121, TC-125–TC-126 policy guards | READY_FOR_VERIFY (2026-11-11: 30 focused native PostgreSQL/HTTP plan/customer/catalog checks, 2 runtime smokes, 5 runner guards and API lint/typecheck/build/schema pass. Additive audited-assignment foundation applied only to isolated test DB; DB-time validity, tier allowlist, expiry-operation hooks, 50 setup allowance, assigned caps, downgrade retention and existing stock mutation gates implemented. No default production assignment or client changes. T-103/T-156 grant workflow, downstream order/POS/subscription/payment/report wiring, manual PASS and G0/G1 pending; API README T-084 handoff.) |

## 6. M4 — Business Features & Admin Completion
| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-100 | Reports API: SQL summary, daily-sales table and product-wise data; chart polish deferred | API | FR-090–FR-093, FR-095 | T-079, T-070 | TC-095–TC-096 reduced table scope; paise/IST totals reconcile | READY_FOR_VERIFY (2026-11-19: SQL summary/daily-weekly/product report APIs with inclusive max-366-day IST ranges, exact gross sales/net receipt roots and reversals, current positive Khata dues and active customers, stable product snapshot pagination and reconciliation. BASIC/STANDARD summaries and active BUSINESS+ tables enforce server plans/role/tenant/suspension. Additive POS/order milk metadata preserves future snapshots and flags legacy unknowns without financial backfill. Eight native report cases plus two targeted checkout/generation regressions and one Dart transport smoke, API/client build/typecheck/lint/schema/analysis pass. OpenAPI/TS/Dart regenerated: three paths/five schemas added, existing contracts unchanged. Migration applied only to isolated test DB; no dependency/grant change. CSV/T-101, UI/T-102, manual PASS/G4 pending; iOS deferred. API README has exact commands/four manual steps.) |
| T-101 | CSV-only server-authorized report export/share; PDF deferred | API | FR-094, SR-04, TC-512 | T-100 | CSV matches reports, tenant authorization and safe cell encoding; download/share works | READY_FOR_VERIFY (2026-11-19: CSV-only authenticated report create/status/download with exact summary/daily-weekly/all-product snapshot parity, safe quoted text, paise/IST preservation, live BUSINESS+ role/tenant/suspension checks on replay/status/download and immutable bytes. Transient PostgreSQL artifact/audit commit together; same-key concurrency retry, capacity limits and 24-hour expiry/bounded worker cleanup do not change source financial retention. Seven native export, four CSV unit, eight native report regression and one Dart transport checks pass across focused run/corrected auth rerun; API/client build/typecheck/lint/schema/analysis pass. Three paths/three schemas regenerated, existing semantics unchanged. Additive migration only on isolated test DB; no dependency/grant/backfill change. T-102 share UI, spreadsheet/worker timer/manual PASS/G4 pending; iOS deferred. API README records commands/four steps.) |
| T-102 | Mobile report summaries/tables and CSV download/share | MOB | US-090, US-091, SR-04 | T-100, T-101 | Summary/daily/product tables render; CSV shares; locked tier enforced; no chart/PDF requirement | READY_FOR_VERIFY (2026-11-19: server-date Today/week/month/custom summary, exact paise/receipts/milk/current dues, daily-weekly tables and product pagination connected to dashboard/More. Server BUSINESS+ table/CSV locks, encrypted scoped stale summary and durable frozen export retries; authenticated original CSV bytes pass bounded UUID/date/size/SHA-256 Android FileProvider sharing. Temporary export cleanup joins logout wipe. Thirty-four focused report/transport/storage/dashboard/router checks, clean analysis and final Android dev APK pass. English l10n regenerated; no API/schema/dependency changes. No attached device: native chooser/save, storage restart/TalkBack/live journey, manual PASS/G4 pending; iOS deferred. Mobile README records commands/four manual steps.) |
| T-103 | Plan catalog, audited manual assignment service, server entitlements and expiry reminders | API | FR-120, FR-122–FR-125, FR-406, ADR-024, ADR-029 | T-084, T-181, T-152 | Admin grant/extension with reason/dates/idempotency changes entitlements atomically and audits; approved ADR-029 trial/expiry/downgrade policy; no purchase prerequisite | READY_FOR_VERIFY (2026-11-11: 30 focused native PostgreSQL/HTTP checks: 9 assignment/reminder, 12 entitlement and 9 admin-auth including production Next.js BFF; 2 runtime smokes, 5 runner guards, API lint/typecheck/build/schema, regenerated TS/Dart clients and client/admin consumer checks pass. Permission/CSRF/session rechecked through atomic audited assignment/extension, permanent replay, cap projection and durable 7/3/1/expiry jobs. Expiry/downgrade/history rules retained; no default plan or billing writes. Additive migration applied only to isolated test DB. T-156 catalog editing/admin screens, T-105 mobile UI, downstream domain wiring, live push, manual PASS and G0/G1 pending; API README T-103 handoff.) |
| T-104 | POST-DELIVERY: Billing provider implementation per ADR-015 | API/MOB | FR-121, FR-126 | T-103 | Future acceptance only; excluded from G0–G6 by SR-03. TC-122 | DEFERRED (SR-03; user approved 2026-10-29) |
| T-105 | Mobile plan catalog/current assignment/validity and locked-feature guidance; no checkout or invoice UI | MOB | US-120, US-121, SR-03 | T-103, T-016 | Assigned plan and limits reflect DB; support-assisted guidance; no payment-link/checkout/invoice CTA | READY_FOR_VERIFY (2026-11-19: mobile catalog/current assignment, server status/IST validity/caps/features and reference duration prices with support-assisted change, no trial/grace, expiry and retained over-cap guidance. More/dashboard/owned plan-reminder navigation wired; encrypted environment/account/role cache and separate partial-failure freshness preserve authoritative server state without local grants or purchase/invoice flow. Nineteen focused mobile cases, clean analysis and normal Android dev APK pass. No API/contract/schema/dependency change; English l10n regenerated. Native storage/restart/TalkBack/live UI-API-DB/admin refresh/provider reminder delivery/manual PASS/G4 NOT_RUN: no device attached; iOS deferred. Mobile README records exact commands/five manual steps.) |
| T-106 | Vendor settings S-V-20, S-V-31–S-V-33 incl. re-verification rule | MOB/API | FR-130–FR-132, RULE-22 | T-021, T-022, T-016 | TC-130–TC-131 | READY_FOR_VERIFY (2026-11-19: owned vendor settings/business/delivery editors, secure masked-document KYC re-verification, working account/service-area/notification/subscription/plan/role/logout links and explicit unavailable legal/help/deletion entries for owning tasks. ADR-034 warning and fresh PENDING name/bank reviews hide discovery until latest authorized approval; old/superseded evidence stays DB-immutable. Exact paise/IST configuration, shared versions, scope/role/suspension checks and encrypted frozen retry recovery preserve old bills and financial records. Seven new native plus nine legacy KYC and 23 focused mobile checks pass across final focused runs; API/admin checks/builds, mobile/client analysis and final Android APK pass. OpenAPI/TS/Dart generated: three new paths plus KYC PUT, three schemas, optional response additions; existing operations unchanged. Two additive migrations applied only to isolated test DB; no dependency/grant/backfill changes. No attached device: live secure picker/storage restart/TalkBack journey, admin pending-review browser/manual PASS/G4 remain pending; optional legacy admin smoke skipped, iOS deferred. Mobile README has commands/four steps.) |
| T-107 | Help/FAQ/legal (content module + S-V-29, S-C-34, S-COM-08) | MOB/API | FR-133, FR-134, FR-296 | T-017 | TC-132 | READY_FOR_VERIFY (2026-11-19: read-only published English FAQ topic filters, 20-row pagination, expandable plaintext and bounded encrypted scoped offline pages; vendor/customer/settings Help and legal links connected. Shared CMS reader binds selected document type, displays exact version, uses public requests without account-auth side effects and is available signed out via S-COM-08; legal navigation preserves pending sign-in links and force-update priority. User-approved Q-30 contacts remain unpublished TBD with code/SCOPE TODO and disabled call/email actions; no fake contacts or intents. Thirty-four unique focused mobile plus seven existing native CMS/Next-BFF/PostgreSQL checks pass across final runs; clean analysis, final Android dev APK and diff check pass. English l10n regenerated; backend/contracts/schema/dependencies unchanged, no API codegen/migration/financial/grant/consent changes. Isolated test DB only. No attached device: native cache/restart/TalkBack/live journey/manual PASS/G4 pending; contact intents intentionally deferred, iOS deferred. Mobile README records exact commands/four manual steps.) |
| T-108 | POST-DELIVERY: Reviews API + S-C-35 + vendor rating aggregation | API/MOB | FR-213 | T-045 | Future acceptance only; excluded from G0–G6 by SR-05. TC-211–TC-212 | DEFERRED (SR-05; user approved 2026-10-29) |
| T-154 | Admin dashboard S-A-02 | ADM/API | FR-401 | T-150 | Real DB values; plan grants never counted as paid revenue; unavailable billing metric explicit | READY_FOR_VERIFY (2026-11-12: four native PostgreSQL/HTTP checks including production Next.js dashboard refresh, scoped denial and real API outage/restart recovery, two exact-paise/display checks, five runner guards and API/admin lint/typecheck/build plus regenerated Dart analysis pass. Single-snapshot retained vendor/KYC/customer/order counts, delivered-order GMV component, delivery success and audited grant count implemented; no plan revenue inferred. Full PRD GMV explicitly unavailable until quick-sale data T-079/T-080; actual order/delivery writers remain T-045/T-049. OpenAPI/TS/Dart clients regenerated; no migration/dependency added. Only dedicated test DB exercised; manual browser/keyboard/200%/PASS, deployed HTTPS and module gates pending; iOS deferred. Admin README T-154 handoff.) |
| T-155 | Admin vendors & customers S-A-05–S-A-07 (suspend/block, badges) | ADM/API | FR-403, FR-404 | T-150 | TC-404–TC-405 | READY_FOR_VERIFY (2026-11-11: 14 focused native checks: 6 management incl. production Next.js/BFF/DB and API-stop/restart recovery, 8 session regressions; 10 admin security/form checks, 2 runtime smokes, 5 runner guards, API/admin lint/typecheck/build/schema and regenerated TS/Dart client checks pass. Search/detail, role-scoped mutations, stale-version/permanent replay, PII-minimized audit, vendor suspension/reinstatement, display badges and customer blocking/session revocation wired. Additive migration applied only to isolated test DB. OTP verification simulated for blocked-login check; live delivery, discovery/order acceptance integration, manual browser/accessibility/PASS and G0/G1 pending; admin README T-155 handoff.) |
| T-156 | Admin plan catalog and audited vendor assignment/extension; billing deferred | ADM/API | FR-406, SR-03, TC-406, TC-510, ADR-029 | T-103, T-150, T-152 | Authorized reason/dates/idempotency flow updates effective limits with audit; invalid/unauthorized grants denied; no payments/invoices fabricated; ADR-029 behavior | READY_FOR_VERIFY (2026-11-11: 25 focused native checks: 4 catalog/admin incl. production Next.js forms → BFF → API → PostgreSQL and API-stop/restart retry, 9 assignment/reminder, 12 entitlement; 8 admin security/form checks, 2 runtime smokes, 5 runner guards, API/admin lint/typecheck/build/schema and regenerated TS/Dart client checks pass. S-A-09/10 catalog edits with fixed policy/stale-version audit, scoped vendor lookup, grant/extension/history and session-bound stable retry wired. No migration/billing added; only isolated test DB exercised. Manual browser/keyboard/200%/PASS, deployed HTTPS, live push, downstream domain wiring and G0/G1 pending; admin README T-156 handoff.) |
| T-157 | POST-DELIVERY: Admin banners S-A-11 (coupons blocked Q-06) | ADM/API | FR-407 | T-150 | Future acceptance only; excluded from G0–G6 by SR-05. CRUD tests | DEFERRED (SR-05; user approved 2026-10-29) |
| T-158 | Admin CMS & app config S-A-12/13 | ADM/API | FR-408 | T-150 | TC-407 | READY_FOR_VERIFY (2026-11-19: permission-scoped English FAQ create/edit/hide/topic pagination, immutable Terms/Privacy versions/current/history and audited minimum-Android-version/simple-flag forms connected through Next BFF/API/PostgreSQL. Live transactional RBAC/CSRF, signed form keys, frozen explicit retries, expected timestamp/version conflicts and atomic audit/replay protect changes; plaintext previews escape HTML. Existing app_config namespaces avoid migration/dependency changes. Twenty focused API/native Next-BFF/admin/mobile-config checks, API/admin typecheck/lint/build and generated Dart analysis pass. OpenAPI/TS/Dart regenerated: seven paths/eight schemas; existing definitions unchanged. Only isolated test DB exercised/restored; no financial/grant/consent backfill. Browser JS retry/keyboard/200%/screen-reader, hosted HTTPS/manual PASS/G4 pending; iOS deferred. Admin README has exact commands/four manual steps. T-106 visibility decision recorded in ADR-034, implementation remains its own task.) |
| T-159 | POST-DELIVERY: Admin broadcasts S-A-14 | ADM/API | FR-409 | T-032, T-150 | Future acceptance only; excluded from G0–G6 by SR-05. TC-409 | DEFERRED (SR-05; user approved 2026-10-29) |
| T-160 | POST-DELIVERY: Admin review moderation S-A-15 | ADM/API | FR-410 | T-108, T-150 | Future acceptance only; excluded from G0–G6 by SR-05. TC-410 | DEFERRED (SR-05; user approved 2026-10-29) |
| T-161 | Admin data-subject requests S-A-18 + privacy jobs | ADM/API | FR-412, FR-008, ADR-035 | T-019, T-150 | TC-012 | READY_FOR_VERIFY (2026-11-24: SUPER_ADMIN privacy queue, versioned documented holds and owner-bound 24-hour structured subject exports with current authorization/CSRF, safe permanent replay and exact paise. Bounded hourly personal/financial/audit expiry honors holds and preserves balances, replay identities, counterparty history and retained grant proofs. Nine guarded migrations/operator-only narrow-function grants applied only to isolated test DB; no ordinary runtime ledger UPDATE or new dependency. All 22 focused native/policy checks including production Next/BFF/API/PostgreSQL flows, hold/worker races, erasure replay protection and IST fiscal boundaries pass; API/admin checks/builds, codegen and Dart analysis pass. Actual browser/accessibility/HTTPS/manual PASS/G4 pending; Q-30 remains TBD, backup/restore T-175. Admin README records exact commands/operator setup/four steps.) |
| T-162 | Admin users & roles S-A-17, reports export S-A-19 | ADM/API | FR-400, FR-413 | T-150 | RBAC tests | READY_FOR_VERIFY (7 focused native security/runtime checks including production Next/BFF/API/PostgreSQL account create/edit and aggregate CSV pass; API/admin typecheck/lint/build, generated clients and Dart analysis pass; fixed roles, TOTP enrollment, session revocation, self/stale-edit protection and safe audited replay; browser/accessibility/live HIBP/HTTPS/manual PASS/G4 pending; admin README T-162 handoff) |

## 7. M5 — Customer Extended
| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-120 | POST-DELIVERY: Money API + S-C-21/22 (pie + table alt) | API/MOB | FR-260–FR-262 | T-015 | Future acceptance only; excluded from G0–G6 by SR-01. TC-260–TC-262 | DEFERRED (SR-01; user approved 2026-10-29) |
| T-121 | POST-DELIVERY: Money auto-import | API | FR-263 | T-120 | Future acceptance only; excluded from G0–G6 by SR-01. — | DEFERRED (SR-01; user approved 2026-10-29) |
| T-122 | Services screen S-C-04 (category types, coming soon) | MOB | FR-270 | T-042 | TC-270 | READY_FOR_VERIFY (2026-11-24: Services tab lists existing account-scoped categories and opens the real category-filtered vendor list; unavailable/coming-soon entries are disabled, with no deferred payment/promo actions. Localized loading/empty/error/refresh and stale-offline navigation lock reuse existing controllers and selected location. All 14 focused Services/router checks, full mobile/final affected-file analysis and final Android dev APK pass. No API/schema/client/dependency/iOS-source changes. No attached device: actual Android UI/API/DB/account-switch/TalkBack/manual PASS/G5 pending. Mobile README records exact commands/four steps.) |
| T-123 | POST-DELIVERY: Bill payments module + S-C-23/24 behind flag | API/MOB | FR-271, FR-272 | T-122 | Future acceptance only; excluded from G0–G6 by SR-02. TC-271 | DEFERRED (SR-02; user approved 2026-10-29) |
| T-124 | POST-DELIVERY: Grocery parse API (text → items → catalog match, English) | API | FR-282 | T-026 | Future acceptance only; excluded from G0–G6 by SR-01. TC-280–TC-282 | DEFERRED (SR-01; user approved 2026-10-29) |
| T-125 | POST-DELIVERY: Mobile grocery voice/image S-C-25 (speech_to_text, ML Kit) behind flag | MOB | FR-280, FR-281, FR-283 | T-124 | Future acceptance only; excluded from G0–G6 by SR-01. TC-280–TC-283 | DEFERRED (SR-01; user approved 2026-10-29) |
| T-126 | Profile, edit profile, settings, about S-C-27, S-C-33, S-C-36 | MOB | FR-290, FR-295, FR-297 | T-016 | TC-291–TC-293 | READY_FOR_VERIFY (2026-11-19: owned personal profile/read-only mobile, name/optional contact email/photo editing, customer addresses/settings/role/logout links and About installed-version/licenses/CMS legal viewer. Authenticated owned PROFILE media, optimistic server timestamp, atomic audit/key replay and encrypted environment/account/role recovery protect edits; profile-cache clearing preserves frozen changes and offline queues. Five native HTTP/PostgreSQL plus 23 focused mobile tests, API checks/build, shared TS-client admin typecheck, mobile/Dart analysis and final Android dev APK pass. OpenAPI/TS/Dart regenerated: one path/two schemas, existing definitions unchanged. No migration/dependency/KYC/financial/grant change; isolated test DB only. No attached device: native picker/media round-trip/storage restart/TalkBack/live journey, manual PASS/G4 pending; iOS deferred. User requested support contacts remain TBD with TODO in SCOPE Q-30; help/deletion remain owning tasks. Mobile README records commands/four steps.) |
| T-127 | POST-DELIVERY: Insights API + S-C-32 | API/MOB | FR-294 | T-120, T-045 | Future acceptance only; excluded from G0–G6 by SR-01. TC-294 | DEFERRED (SR-01; user approved 2026-10-29) |
| T-128 | POST-DELIVERY: Payment methods S-C-30 | MOB | FR-292 | — | Future acceptance only; excluded from G0–G6 by SR-02. — | DEFERRED (SR-02; user approved 2026-10-29) |
| T-129 | POST-DELIVERY: Invite & earn S-C-31 + referral API behind flag | API/MOB | FR-293 | — | Future acceptance only; excluded from G0–G6 by SR-02. — | DEFERRED (SR-02; user approved 2026-10-29) |
| T-130 | POST-DELIVERY: Coupons | API/MOB/ADM | FR-222 | — | Future acceptance only; excluded from G0–G6 by SR-02. — | DEFERRED (SR-02; user approved 2026-10-29) |

## 8. M6 — Hardening & Launch
| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-170 | Representative Android startup/frame/memory/size checks and fixes | MOB | NFR-001, NFR-002, NFR-013 | G4 | Representative Android startup/frame/memory/size checks; defects fixed; advanced tuning deferred by approved SR-06 | READY_FOR_VERIFY (2026-11-27: lazy order rows and nonblocking diagnostic lookup implemented; both ARM64 profile builds, six Node checks, ten cold starts and native 500-order probe pass on realme 6 Pro Android 11 / ~6 GB at verified active 60 Hz. Initial-display p90 2102 ms; sign-in observation upper bound 4231 ms includes polling, not exact interactive time; idle PSS 271.20 MiB. Build/raster p90 2.794/4.847 ms, 0 build and 1/590 raster-budget misses, 0.17%. Prior focused Flutter/analysis and release/native-symbol/bundletool size evidence retained in mobile README; per-ABI estimates 11.77–12.89 MB. Exact usable-input timing and Android 10 / 4 GB reference acceptance, live-flow/memory/manual PASS and G4/G6 remain pending; no NFR or DONE claim. Invalid attempts excluded, test processes/USB mappings cleaned up; no automated device-setting changes; iOS deferred.) |
| T-171 | Representative API load and demonstrated bottleneck fixes; scale campaign deferred | API | NFR-003, NFR-005 | G4 | Representative API load within approved capacity; bottlenecks fixed; broad target-scale campaign SR-06 | READY_FOR_VERIFY (2026-11-27: bounded loopback HTTP/PostgreSQL harness, no production optimization without measured bottleneck. Three workers, 3 synthetic vendors/600 products/300 customers, 60 reads and 30 stock writes: final p95 37.35/45.13 ms, zero measured/internal errors. Exact stock/movement counts, concurrent key replay, tenant denial and unchanged 120/60s limiter exhaustion pass. Four safety/accounting cases plus one native scenario, API typecheck/build/lint and diff checks pass. Existing isolated test DB only; no reset, role/schema/contract/dependency or mobile changes. Fixtures retained/hidden; private storage and own HTTP/DB lifecycle cleaned up. Host Node 23.11.0/PostgreSQL 18.3, same-process generator, short local burst: approved capacity/canonical-runtime/staging/manual PASS and G4/G6 remain pending; full target-scale campaign deferred SR-06. API README records exact commands, numeric artifacts and four manual steps.) |
| T-172 | Android TalkBack, semantics and 200% text-scale audit; iOS after Android release | MOB | NFR-010 | G4 | Android TalkBack and 200% scale; iOS verification remains explicitly deferred | READY_FOR_VERIFY (2026-11-27: shared confirmation-message and step-label typography resolves rendered 4.19:1/4.11:1 contrast failures. Nine focused real-screen/calibration cases, two UI-kit accessibility/320dp/200% cases and one existing auth case pass; mobile/affected UI-kit analysis and native Android audit APK build pass. Eight native realme Android 11 scenarios cover onboarding/order rejection/subscription editor/cash settlement at 100%/200%; synthetic HTTP/drafts only, not live API/DB journeys. Calibrated 48dp check handles clipped/transformed scroll targets without exempting full-width small controls. TalkBack installed but disabled: TC-612 full reader journeys/manual PASS, comprehensive coverage and G4/G6 remain pending; iOS/VoiceOver deferred. Exact commands and four manual journeys in mobile README.) |
| T-173 | Focused security/dependency/tenant/input review and fixes; independent external audit scheduling deferred | ALL | AUTH_SECURITY §9 | G4 | Security/authZ/input/tenant/dependency checks; no open high/critical; independent external audit scheduling SR-06 | READY_FOR_VERIFY (2026-11-27: patch Node parser/utility/codegen advisories, migrate Zod to 4.6.6, constrain request IDs to UUIDs and reject non-HTTP(S) admin origins. Final Node audit has 0 high/critical, 3 production/5 total moderate findings retained for release review; not a clean audit. Forty-one API, seven admin and 28 mobile focused cases pass; API/admin typecheck/lint/build and native HTTP/PostgreSQL tenant/replay/rate-limit smoke pass. Dart outdated inventory captured, not advisory clearance. Canonical pnpm 9.12.0 version probe failed fetch/signature verification; frozen install and comprehensive SAST/MobSF/staging DAST/native-ledger-operator checks NOT_RUN; no verification bypass. Manual PASS/G4/G6 pending; independent audit scheduling/iOS deferred. docs/07-testing/T173_SECURITY_REVIEW.md records findings, exact commands, residual risk and four manual steps.) |
| T-174 | Retired task ID — extra-language copy review removed | MOB | ADR-023 | — | No implementation work; do not reuse this ID | REMOVED (explicit user direction 2026-10-29) |
| T-175 | Native host setup, encrypted DB/files backups and paired restore drill | OPS | NFR-017, ADR-023, LOCAL_FILE_STORAGE | T-002, T-182; Q-02 | Restore DB + files consistently; record observed RPO/RTO against agreed targets | BLOCKED (Q-02 hosting decision; local restore preparation may proceed) |
| T-176 | Alerts & dashboards per QUALITY §7 | OPS | NFR-016 | T-175, T-181 | Alerts fire in staging drill | TODO |
| T-177 | Android Play assets/listing/privacy/Data safety/review notes/demo accounts; iOS package after Android release | OPS/PM | DEPLOYMENT_OPERATIONS §4 | G5 | Android English release package ready; submission requires approval; iOS assets/signing/TestFlight do not block | TODO |
| T-178 | Closed beta (vendors + customers in launch city) & fixes | ALL | ROADMAP M6 | G5 | Internal synthetic-account UAT and defect fixes by Day 15; external closed beta scheduling separate | READY_FOR_VERIFY (2026-11-29: isolated supplybiz_uat_test with 49 existing migrations and restricted ledger/privacy grants resolves local DB blocker; prior DBs preserved. One native HTTP/PostgreSQL order→delivery→claim→Khata/report rehearsal and four CPH2661 Android 16 native scenarios pass; Android readiness uses real API/DB, encrypted checkout/delivery/POS retries use simulated HTTP. API typecheck/build/lint, targeted Flutter analysis and Android debug build pass; corrected synthetic fixtures and restored locked qr dependency, no app/schema/contract/dependency change. API/test processes, upload root and port mapping cleaned up; smoke APK force-stopped but device uninstall returned DELETE_FAILED_INTERNAL_ERROR. Manual full UI/API/DB UAT, TalkBack, provider delivery and G5/G6/external beta pending; iOS deferred. T178_INTERNAL_UAT.md records exact commands and five manual steps.) |
| T-179 | Android production release and staged rollout; iOS validation follows after Android release | OPS | DEPLOYMENT_OPERATIONS §5 | T-175, T-176, T-177, T-178 | Android release authorization/store prerequisites and monitoring green; record actual release to unlock iOS validation | TODO |

## 9. Baseline reconciliation (no application code changed by this revision)
Existing DONE tasks record prior work, not compliance with the revised architecture. Reconcile through these new tasks; preserve past evidence and rerun affected checks. New tasks are TODO until explicitly implemented.

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-180 | Move OTP, attempt counters, cooldowns, shared rate limits and session abuse controls to PostgreSQL | API | ADR-023, AUTH_SECURITY | T-005 | Atomic per-mobile/IP/device limits and single-use verification survive concurrency/restart; hashed/HMAC keys, expiry cleanup and fail-closed errors; old client dependency/config removed | READY_FOR_VERIFY (32 focused policy/HTTP/skeleton/native PostgreSQL checks pass; test DB migrations applied; concurrency, client reconnect and cleanup verified; build/typecheck/schema validation pass; real lint now supplied/passed by T-184; manual API-process restart/failure drills, PASS and G0 pending; commands in API README T-180 handoff) |
| T-181 | Reconcile worker/outbox and durable scheduling with PostgreSQL | API | ADR-023, ARCHITECTURE §8 | T-005, T-006 | Due-job uniqueness, leased row claims, bounded retries, restart catch-up and failure alerts; no broker dependency; preserve transactional financial effects | READY_FOR_VERIFY (additive migration applied to isolated native supplybiz_worker_test; 8 focused PostgreSQL worker smoke/concurrency/rollback/retry/catch-up checks pass; API lint/typecheck/build and 4 task-runner guards pass; manual process restart/PASS and G0 pending; API README T-181 handoff) |
| T-182 | Native runtime/storage configuration and obsolete infrastructure dependency cleanup | OPS/API | ADR-023, ENVIRONMENT_SETUP | T-001 | Native PostgreSQL/files baseline; deferred provider/telemetry credentials/packages excluded from active setup/CI; no removed service required; shared retained libraries preserved | READY_FOR_VERIFY (native API startup and strict readiness UP against real DB/private persistent files; 8 focused storage/readiness tests and build/typecheck pass; manual PASS pending; PostGIS provisioning tracked by T-002) |
| T-183 | English-only app/UI-kit cleanup and remove visual snapshot generation/refresh tooling | MOB | ADR-023, FR-007, TC-014 | T-008, T-009, T-010 | English-only and snapshot cleanup; deferred-feature navigation/permissions removed or omitted; iOS source/config preserved; Android build/lint/smoke pass | READY_FOR_VERIFY (English-only ARB/fonts/router cleanup; snapshots removed; 26 focused mobile + 8 UI-kit checks, clean analysis, Android APK and real emulator/API/native-storage baseline pass; manual visual/TalkBack PASS pending) |
| T-184 | Implement task checks and module-gate CI cadence | OPS | TEST_STRATEGY, GIT_CICD | T-003, T-182 | Real task checks and comprehensive module suites on native DB; mobile builds/runs/tests target Android only; no iOS signing/runner/secrets requirement | READY_FOR_VERIFY (real ESLint, focused task runner/native HTTP smoke and 4 guard checks pass; task/module workflows prepared with native DB and Android-only runs; hosted CI/manual PASS pending; G0 not run) |

## 10. Priority, dependencies and gates
ROADMAP assigns all task IDs to module/day groups; these tables remain the acceptance and status register. Do not start by numeric ID. Critical chain:

```mermaid
flowchart LR
    B[Native baseline and auth G0] --> V[Vendor catalog customers admin KYC G1]
    V --> O[Discovery checkout delivery ledger G2]
    O --> D[Subscriptions POS Khata G3]
    D --> C[Reports plans settings admin G4]
    C --> X[Approved service/config completeness and full application G5]
    X --> H[RC security restore UAT G6 Day 15]
```

- T-070 ledger foundation may proceed with vendor/customer APIs; T-049 cannot be considered delivered with a ledger stub. T-071 verifies the atomic financial wiring rather than postponing it.
- T-084 server-side entitlements precedes discovery/order access; default development plans are test fixtures, not production purchase evidence. Q-04 is resolved by ADR-029: use its feature/trial/expiry/downgrade rules. Retain A-04/RULE-13 discovery eligibility; Q-18 does not block Day-4 manual plan administration. Prioritize T-084 → T-103 → T-156 before later-day work when their declared dependencies permit.
- Each task uses build/lint/smoke plus focused critical checks. Comprehensive TC sets in `Done when` are module-gate coverage, not instructions to run the full suite on every task.
- No gate may pass with a stub on the demonstrated path. READY_FOR_VERIFY dependencies permit provisional development only. Module gates require relevant tasks DONE, manual PASS and the comprehensive module suite.
- G0–G6 are module gates defined in ROADMAP, not task statuses. Record actual gate evidence below; all are currently NOT RUN under the revised baseline.

| Gate | Status | Evidence |
|---|---|---|
| G0 Auth/baseline | NOT RUN | Pending implementation and real DB/UI checks |
| G1 Vendor/admin core | NOT RUN | Pending |
| G2 Ordering and delivery | NOT RUN | Pending |
| G3 Daily operations | NOT RUN | Pending |
| G4 Business/admin completion | NOT RUN | Pending |
| G5 Approved application scope | NOT RUN | Approved SR-01–SR-06; active-scope integration pending |
| G6 RC/UAT/restore | NOT RUN | Pending |

## 11. Approved scope selection and future platform task
SR-01–SR-06 are approved (user, 2026-10-29; ADR-024). Skip DEFERRED/REMOVED tasks in active selection and completion counts; retain their IDs/ACs as future references. Do not convert deferral to DONE or build placeholder feature routes. DELIVERY_SCOPE maps active/simplified requirements, screens and tests. T-022 is manual-review only; T-103/T-156 must provide actual audited plan grants before discovery; T-101 is CSV-only and unblocked by Q-23.

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-185 | After Android production release: validate and prepare iOS build/runtime/distribution | MOB/OPS | ADR-025, MOBILE_STRATEGY | T-179 | After documented Android release, validate shared-code changes on iOS; signing/build/native storage/OTP/APNs/deep links/UPI fallback/VoiceOver/E2E and iOS privacy/store package; record real evidence and fix platform defects | DEFERRED (ADR-025; after Android production release, outside G0–G6) |

## 12. Day 1 implementation handoff (2026-10-29)

[DAY1_HANDOFF](DAY1_HANDOFF.md) records the T-001/T-003–T-013 audits, native T-002/T-182 setup, English/Android T-183 checks, T-184 task/module CI preparation and unresolved decision-owner roles. T-002/T-009/T-182/T-183/T-184 are READY_FOR_VERIFY, not DONE. Actual Android dev entrypoint, encrypted storage and Android-to-native-API readiness pass; manual milestone acceptance, named decision owners/deadlines, hosted CI and G0 remain pending. Existing financial idempotency/worker audit limitations are explicit in the handoff; historical DONE is not a revised module pass.

## 13. Day 8 status audit (2026-11-18)

Day 8 implementation is ready: all five tasks are **READY_FOR_VERIFY**, with zero TODO and zero DONE. T-078 now supplies the customer screens and statement flow. Task-specific manual PASS and integrated acceptance remain pending; recorded focused checks do not supply a module-gate pass.

| Task | Current status | Completion evidence / remaining work |
|---|---|---|
| T-072 Subscription API | READY_FOR_VERIFY | Recorded focused API/PostgreSQL checks pass; manual PASS and integrated mobile journey pending. |
| T-075 Subscription settings API | READY_FOR_VERIFY | Recorded focused API/client checks pass; manual settings/generation journey pending. |
| T-073 Generation worker | READY_FOR_VERIFY | Recorded real child-process kill/restart, lease/retry/catch-up and both-role API reader checks pass; manual operational acceptance, deployed capacity and external alert routing pending. |
| T-076 Vendor subscription screens | READY_FOR_VERIFY | Recorded Android build, focused tests and native storage/retry smoke pass with simulated HTTP; live UI/API/DB journey, TalkBack and manual PASS pending. |
| T-078 Customer subscription screens/statements | READY_FOR_VERIFY | S-C-09/10/15/16, real API statement and generated clients implemented; 32 mobile/router/notice checks, two native API/DB cases, static checks and normal Android build pass. Device/live journey, TalkBack/manual PASS pending; see API/mobile README handoffs. |

No Day 8 implementation TODO remains. Verify the Android customer creation → vendor approval → actual scheduled generation → dated order visible to both roles journey and obtain task-specific manual PASS before finalization. G0–G3 remain NOT RUN; the recorded worker drill and focused task checks do not complete integrated Day 8 acceptance or G3. iOS verification remains deferred under ADR-025.

## 14. Vendor, customer and admin design refresh (requested 2026-12-02)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-186 | Update vendor/customer mobile and admin screen designs to the existing mockup patterns; preserve all existing logic, flows and functionality | MOB/ADM | [Vendor mockup](../mockups/vendor-app.html), [Customer mockup](../mockups/customer-app.html), [Admin mockup](../mockups/admin-panel.html), UI_UX_GUIDELINES, SCREEN_SPECIFICATIONS, ADR-023/024/025 | T-009, T-150, T-183; existing screen-owning tasks for each affected screen must be DONE or READY_FOR_VERIFY (ADR-030) | Apply the three mockup design patterns across existing active-scope screens and shared components; retain functional parity and accessibility; affected builds/lint, focused UI checks and live journey smoke pass; manual visual/functional PASS recorded per role | READY_FOR_VERIFY (2026-12-04: layout reconciliation after user rejection of styling-only parity. Auth introduction, Vendor identity/metric/action layouts, compact list rows and pinned creation actions, Customer header/category/profile layouts, onboarding/report groups, floating navigation and Admin auth/page/toolbar/table/form/KYC structures revised. Existing controllers/routes/APIs/business logic retained. All 236 mobile references mapped in T186_SCREEN_AUDIT.md; offline side-by-side gallery and 25 actual-widget previews recorded. 306 mobile, 10 component and 14 Admin cases, analysis, Admin typecheck/lint/build, production desktop/mobile/restricted-role browser smoke and Android APK pass. Native device/TalkBack/live connected journeys and manual visual/functional PASS remain pending; replacement Cloudflare API tunnel verified 2026-12-12 and connected universal debug APK rebuilt with Customer-link resume fix (build/testing-20261212/README.md; approved testing-only legal notices published under T-189); iOS deferred. Existing Day 12/G5 slot retained; T186_DESIGN_REFRESH.md handoff.) |

- **Visual scope:** align colour, typography, spacing, cards, buttons, inputs, tables, icons, surfaces and navigation styling with the respective HTML mockup. Reuse shared mobile UI-kit/admin components for consistent patterns. Map existing screen IDs to mockup references before implementation; apply the same role-specific pattern to existing screens without a direct mockup equivalent. Reconcile changed visual tokens in UI_UX_GUIDELINES/DESIGN while retaining accessibility requirements.
- **Preserve behavior:** keep current routes, navigation destinations and step order, actions, validation, confirmations, permissions, role/plan gating, state management, data binding, API calls, calculations and persistence unchanged. Keep loading, empty, error, offline and locked states and their recovery actions. Mockup sample data or interactions do not authorize changing business behavior or implementing missing/deferred features; adapt the visual pattern to the existing flow where they differ.
- **Boundaries:** presentation changes only; no backend, schema, API contract, business-rule or feature-scope changes. Retain Supply Biz branding and English localization. Preserve iOS source/configuration; mobile build/run/verification is Android-only until T-185.
- **Acceptance evidence:** maintain a screen coverage checklist for vendor/customer/admin with mockup references and any necessary accessibility adaptations. Verify representative live journeys for all three roles, including orders/delivery, subscriptions/POS/Khata and admin review/plan/config actions, using existing scenarios to establish functional parity. Check Android TalkBack, 48dp targets and 200% text scale, plus admin responsive layout, keyboard access and readable tables/forms. Record manual visual comparisons without generating or refreshing screenshot baselines. Follow normal READY_FOR_VERIFY/manual PASS gates; this task creation supplies no implementation or verification evidence.
- **Roadmap placement:** Day 12/G5, after the affected screen implementations are ready and before Day 13–14 hardening/UAT. Reforecast capacity if needed; the refresh does not waive existing gates or release approval.


## 15. Phase 3 audited stabilization and restored automation (2026-12-09)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-187 | Resolve active audit defects and missing workflows incrementally; preserve existing UI, APIs, data and both roles | API/MOB/ADM | SOFTWARE_AUDIT_REPORT, SCREEN_BY_SCREEN_AUDIT, REQUIREMENT_CHECKLIST (root), ADR-037/038 | Existing owning tasks DONE/READY_FOR_VERIFY; provider-independent changes may proceed | Every active finding tracked, targeted fixes tested through affected layers; financial/role regressions and builds/lint pass; no blanket screen/provider/device PASS | IN_PROGRESS (stock-alert consumer, pending-KYC count, recurring cancellation cutoff, subscription MOQ, published-consent handling and maintenance consumer implemented; final evidence in root audit Phase 3. Customer activity/on-behalf, four-tier stock policy, POS-inclusive core metrics and safe local runtime credentials implemented; final checks recorded in root audits. Production KMS/provider/support/legal and device acceptance remain open. Manual/device acceptance pending; not DONE.) |
| T-188 | Add real automatic KYC and paid-plan activation beside manual review/allotment | API/MOB/ADM | ADR-038, restored SR-03 portions, FR-013?015/plan billing | Provider/method, billing channel, secure configuration/KMS decisions; existing manual paths retained | Real sandbox/provider checks and callbacks, idempotent payment/verification persistence, audit, manual fallback and role/tenant regressions verified | BLOCKED (Phase3-provider / Phase3-KMS: Cashfree and PAN + hosted DigiLocker selected; billing channel, production KMS and real provider configuration/sandbox evidence pending; no fake verification/payment implementation) |

| T-189 | Publish approved Terms and Privacy content and verify current-consent login | ADM/API/MOB | User Phase 3 legal-content answer, Q-20, AUD-12 | User supplies approved text and version references; existing CMS/legal viewers | Publish both approved versions through existing audited CMS; anonymous links/current consent and renewal tested; no fabricated acceptance | IN_PROGRESS / PRODUCTION CONTENT PENDING (2026-12-11: user approved reviewed testing-only notices; version testing-only-2026-12-11-v1 published to local development supplybiz_test with SYSTEM operator audit and immutable CMS versions. Public Terms/Privacy reads return 200. Existing 18 auth/consent tests pass; actual testing APK on isolated Android confirms checkbox enabled/selectable and Send OTP enabled for valid dummy input. No OTP sent in this native check, consent bypass, application source change or rebuild. Approved production text/current-consent renewal and manual acceptance remain pending. Evidence: build/testing-20261211/.) |

## 16. Final regression before partner video (2026-12-10)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-190 | Complete final regression/e2e and report exact blockers before video | ALL | FINAL_TESTING_REPORT, REQUIREMENT_CHECKLIST (root), T-187/188/189 | Existing manual workflows; providers/content/KMS and native readiness for full acceptance | Available tests/build/lint run, cross-role/Admin ownership/status/persistence and failure/replay cases verified; critical blockers resolved before video | IN_PROGRESS (2026-12-10: 467 API assertions and 7 E2E, 389 host Flutter, 14 Admin, 15 connected journeys and 26 production browser observations pass. Native first run disconnected after 9 scenarios; retry stalled in setup beyond 180 seconds and was stopped. Full native/device acceptance remains blocked; exact evidence in final report. Legal publication, production KMS, automatic KYC/payment implementation/config and provider acceptance remain blockers. No video/DONE/manual PASS.) |

## 17. Actual-software walkthrough recording (2026-12-10)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-191 | Record actual role/complete walkthroughs and export flow documentation | DOC/VIDEO | Latest user recording request, FINAL_SOFTWARE_DOCUMENTATION, Screen_Sequence, tools/walkthrough/README | Stable native capture; protected-screen handling; actual implemented features | Real-screen footage/privacy/coverage reviewed, PDF and sequence exported; no mock substitutes or fabricated completion | READY_FOR_VERIFY / PARTIAL COVERAGE (2026-12-10: actual Vendor 33 chapters and Customer 30 chapters captured on Android, plus portrait phone exports; Admin 23 chapters retained. Ordered 17:17 actual-footage compilation and 103-page PDF with 86 actual images created. All movie decode checks, persisted linked Customer/PREPARING order/offline contact checks, and 892 tested source hashes pass. OTP entry omitted and FLAG_SECURE preserved. Native capture blocker resolved; full feature/provider/protected-screen coverage and manual acceptance remain pending. No DONE or full release certification.) |

## 18. Vendor-owned delivery-slot cutoffs (2026-12-12)

T-187 follow-up (12 December 2026), READY_FOR_VERIFY: reproduce the user-confirmed
post-creation **View order** Navigator key crash through the actual app shell;
use typed `go` to open the saved order in the existing Orders tab. Real-router
creation/detail/Back and regular/dashboard acceptance checks pass alongside
existing order recovery/navigation tests (20 cases). No backend or persistence
change. Updated APK: `build/testing-20261212/SupplyBiz-debug-order-view-fix.apk`;
signature/update certificate, embedded URL, changed kernel and archive checks
pass. Physical-handset/manual PASS pending. Evidence:
`docs/07-testing/T187_VENDOR_ORDER_NAVIGATION_FIX.md`.

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-192 | Vendor-owned same-day cutoff for each delivery slot | API/MOB | User choice, ADR-041, FR-018/130/225 | T-106, T-045, T-046 | Vendor saves own slot cutoffs; date-sensitive checkout/server enforcement; legacy settings, permissions and recurring rules preserved; generated clients/checks and APK handoff | READY_FOR_VERIFY (2026-12-12: 29 API tests, 22 affected mobile tests, 18 subscription tests and final 9 settings rechecks pass; API lint/typecheck/build, Admin typecheck, mobile/client analysis pass. Approved local Vendor slots/cutoffs applied with audit; generated contracts/clients and additive migration complete. Updated debug APK archive, feature markers, URL, metadata/signature and update-certificate checks pass; public API/Admin reachable. See docs/07-testing/T192_SLOT_CUTOFF_VERIFICATION.md. Physical-handset/TalkBack/manual PASS pending; not DONE.) |

## 19. Reference-inspired mobile visual polish (2026-12-13)

T-186 follow-up, READY_FOR_VERIFY: use the user's SupplyMate reference as inspiration
within Supply Biz branding. Improve Customer category/service visuals and search,
role-specific welcome panels, Vendor metric hierarchy, quick actions, status
icons, contextual empty states and selected navigation indicators. Local vector
glyphs and existing palettes/Manrope only; no backend, API, schema, controller,
permission, navigation-flow or feature-scope changes. Verify affected role
journeys and responsive/200% text behavior, then rebuild the requested testing
APK against a healthy replacement tunnel. Implemented with 105 affected mobile
tests, 11 component tests, mobile/UI-kit analysis and six one-off normal/200%
widget review renders passing. The universal Android APK build, embedded URL,
ZIP, package, signature and update-certificate checks pass. Handoff:
`docs/07-testing/T186_REFERENCE_ENHANCEMENT.md` and
`build/testing-20261213/SupplyBiz-debug-20261213-ui.apk`. Manual visual/device PASS remains
required; the reference does not restore deferred Money/billing features.

## 20. Application-wide compact UI audit (2026-12-13, source only)

T-186 follow-up, READY_FOR_VERIFY: review every active Vendor/Customer/shared view and
Admin layout; record proposed changes and intentional exclusions in root
`COMPACT_UI_AUDIT.md`. Improve only inefficient record/card/action arrangements,
retain 48dp targets and readable financial/form/legal content, and verify phone,
tablet and large-text fallbacks. Preserve controllers, validation, callbacks,
routes, APIs, schemas and account data. **User explicitly prohibits all APK
build/export/packaging commands for this task**, including debug/release and
testing APKs; use static analysis and host-side Flutter tests/review only. Any
later APK requires a separate user request after design review. Existing APKs
predate these source changes. Manual visual/device PASS remains pending.

Evidence: 100 reviewed screen/route-mode entries (80 mobile, 20 Admin), 41 improved
and 59 intentionally retained in COMPACT_UI_AUDIT.md. Full 396 mobile host tests,
14 component tests, final 64 alignment/role/navigation/accessibility rechecks,
mobile/UI-kit analysis and eight one-off normal/large-text/phone/tablet review
renders pass. Customer financial-summary spacing retained after a contrast
failure and clean reruns; no tests disabled. 828 protected source hashes unchanged;
prior APK unchanged. Logs: build/compact-ui-review-20261213/. No APK build/export,
package or install performed. User visual/device approval and separate later APK
request remain required; no DONE/manual PASS claim.

## 21. Screenshot-reported login layout flaws (2026-12-13, source only)

T-186 follow-up, READY_FOR_VERIFY: compact the login-only welcome graphic;
isolate consent/legal Material surfaces to remove stray white painting; center
the +91 prefix, clarify SMS/chat actions and use role-neutral footer copy.
Existing phone/consent/channel/cooldown/OTP/session/routes remain unchanged.
26 auth/session/router tests, normal/200% keyboard and geometry cases, two
actual-widget review renders and clean mobile analysis pass. See
`docs/07-testing/T186_LOGIN_LAYOUT_FIX.md`; evidence in
`build/login-layout-20261213/`. No APK build/export/package or native install.
Existing APKs unchanged; separate later APK request and manual/device PASS
remain required. This direct request supersedes the prior compact audit's
intentional exclusion of the login screen; no DONE/manual PASS claim.

## 22. Dashboard/navigation icon-label wrapping (2026-12-13, source only)

T-186 follow-up, READY_FOR_VERIFY: shorten the payments shortcut and Vendor nav
labels; retain original full destination names in nav tooltips/accessibility.
Measure quick-action/category labels at the user's font scale, adapt columns,
use horizontal tiles when only one column fits and align nav icon/label slots.
Both role navs keep the same five destinations/order/callbacks and reflow when
one line cannot fit. See docs/07-testing/T186_ICON_LABELS.md and
build/icon-labels-20261213/ for source/host-test/review evidence. No API, controller,
data or navigation-flow changes; no APK generation/export/package/install.
Manual visual/device PASS and any later APK request remain pending.

Final evidence: 40 affected mobile and 25 component tests pass, including
320/360/840dp at 100/130/200% text, explicit Customer navigation, retained
callbacks and baseline alignment. Mobile/UI-kit analysis has no issues; three
actual-widget/real-router review renders pass. No APK generated or packaged.


## 23. Compact external-label form controls (2026-12-13, source only)

T-186 follow-up, READY_FOR_VERIFY: use the supplied compact Record payment
reference across Vendor/Customer forms. Migrate 103 labeled declarations in
26 mobile and two shared component files to reusable external labels, compact
48dp-minimum controls, consistent borders/icon alignment and header counters.
Reorder the payment notice above its fields; retain the existing date picker
and use a filled Confirm. Preserve all control validation, callbacks, input
limits, keys and workflows. All 104 native control declarations pass argument
comparison; protected backend/client/router/controller source hashes unchanged.
398 mobile and 32 component host tests and both analyses pass. See
`docs/07-testing/T186_COMPACT_FORM_CONTROLS.md` and ignored evidence under
`build/form-controls-20261213/`. No APK build/export/package/install or golden
baseline update. Physical-device/manual review pending; no DONE claim.

## 24. T-170 ARM64 debug APK/build-cache optimization (2026-12-13)

READY_FOR_VERIFY: analyze the existing 206,474,811-byte universal APK before
implementation. Add an ARM64-only cached debug build wrapper, opt-in native
library compression for debug variants and local Gradle task caching/parallel
work. Retain debug runtime, logging, validation/SQLCipher libraries, assets,
dependencies and current API configuration. Current-source ARM64 builds:
93,814,782 bytes uncompressed versus 59,065,998 bytes compact; 71.39% smaller
than the historical universal APK. Compact/repeated builds pass (10.53/7.64s
end to end); identical repeated APK hash. ARM64-only/debug flags, signature,
update certificate, ZIP integrity/alignment and unchanged uncompressed payloads
verified. No UI/business/native source, API or config change; no clean/cache
deletion or release build. Latest request explicitly authorizes this APK,
superseding prior source-only packaging restrictions for this task. See
`docs/07-testing/T170_DEBUG_APK_OPTIMIZATION.md`; physical-device/manual PASS
pending, no DONE claim.


## 25. Application-wide Vendor and Customer UX (2026-12-13, source only)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-193 | Simplify existing order/subscription presentation; show ordered vendors on Home; align Login/OTP with six-box entry; compact actions/expanders/selects; reuse GPS plus explicit address geocoding/manual fallback across coordinate editors | MOB/UI | User pasted Application-Wide UX Improvements request; FR-001?004/018/019/200?203/225, US-001/002/040, S-COM-03/04, S-V-02/30, S-C-01/02/09?12/29; ADR-042 | Existing owning tasks DONE or READY_FOR_VERIFY | Requested source improvements, affected host regression/accessibility/analyze and native source checks pass; physical-device and manual flow acceptance recorded separately | READY_FOR_VERIFY (2026-12-13: 403 mobile and 40 UI-kit host tests pass, including affected orders/subscriptions/auth, GPS/manual recovery and normal/200% accessibility journeys. Both analyses and standalone Android location Kotlin compilation pass. No backend/schema/contracts/payment or business-rule change. No APK generation/build/export/package/install. See docs/07-testing/T193_APPLICATION_UX.md; actual GPS/geocoder/map/OTP delivery and manual/device PASS pending; not DONE.) |

The latest request's source-only restriction applies to T-193 even though a
previous T-170 request authorized a separate APK. Previous APKs do not contain
these changes. This task does not supply release approval or manual acceptance.


T-193 authorized packaging follow-up (2026-12-13), READY_FOR_VERIFY: the user
subsequently requested an APK using Cloudflare and explicitly approved exposing
the development API and authenticated testing data. ARM64 debug APK built with
current UX source and a verified public HTTPS API. Build, current-program/URL,
ZIP/ABI, signature/update certificate and alignment checks pass; no installation
or manual/device PASS. This specific later authorization supersedes the earlier
source-only packaging restriction. Handoff: docs/07-testing/T193_APPLICATION_UX.md
and build/testing-20261213-ux-cloudflare/README.md.


## 26. Customer order/subscription redesign (2026-12-13, source only)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-194 | Order/Subscription tabs, Vendor favourite access, end-to-end multi-product subscription and creation-error fix | API/MOB | User Customer Order & Subscription Flow request; ADR-043; FR-070/074/230-233; US-074-076 | Owning tasks READY_FOR_VERIFY/DONE | Atomic multi-product save/list/generation, existing financial/role rules and customer workflows verified; no APK; manual PASS separately | READY_FOR_VERIFY (2026-12-13: GlobalKey crash reproduced after a successful save and fixed with typed shell navigation; true two-tab flow, vendor favourites, multi-product revision persistence and one multi-line generated order implemented. 407 mobile tests, 13 final flow rechecks and 82 distinct targeted API cases pass; analyses, backend build/lint, schema and generated-client consumer checks pass. Migration tested only in isolated audit DB; active baseline API/DB and existing APK preserved. No APK operations, manual/device PASS or DONE. Handoff: docs/07-testing/T194_CUSTOMER_ORDER_SUBSCRIPTION_FLOW.md.) |


## 27. Customer dashboard reference design (2026-12-13, source only)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-195 | Customer dashboard reference styling and pending-only vendor linking | MOB | User dashboard image/request; S-C-01; FR-064/200-203 | T-043/T-053/T-193/T-194 READY_FOR_VERIFY | Reference-inspired adaptive dashboard uses live features; link panel only for waiting requests or unresolved saved decisions | READY_FOR_VERIFY (2026-12-13: white/orange header, peach banners, rounded category and quick-action tiles, current deliveries and existing navigation. Empty/loading/error-only link panel removed; resume/pull refresh and uncertain-decision recovery preserved. 31 dashboard/link/router checks and clean mobile analysis; source render reviewed. No backend, financial model, dependency or APK change; manual/device PASS pending. Handoff: docs/07-testing/T195_CUSTOMER_DASHBOARD.md.) |


T-186 card-action refinement (2026-12-13, source only), READY_FOR_VERIFY: user
requested smaller View order / View customer card actions. Shared Customer/Vendor
order cards and Vendor customer cards now use compact text actions with 48dp tap
targets. Remove the single-action grouping that expanded buttons; keep callbacks,
localized labels and narrow/200%-text wrapping. Existing focused UI/customer/order
checks updated for text actions, navigation assertions retained. Manual PASS
pending; no APK. Evidence: build/compact-view-card-*.log.


T-194/T-195 and T-186 compact-card authorized APK follow-up (2026-12-13),
READY_FOR_VERIFY: user requested "create apk with tunnel", superseding the
source-only packaging restriction for this follow-up. Latest ARM64 dev/debug APK
built and verified with a replacement approved Cloudflare tunnel (old URL expired).
Protected local test DB backup/catalog validated before applying only the tested
subscription-items migration and restricted runtime table grants. Current backend
started with matching Prisma client; public readiness 200/auth denial 401. ZIP,
embedded URL/current feature markers, signature/update certificate and alignment
pass. No production deployment, new worker, device installation or manual PASS.
Handoff: build/testing-20261213-dashboard-cloudflare/README.md.


## 28. Vendor Orders/Subscriptions management and approval navigation (2026-12-14)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-196 | Fix subscription approval red screen; Vendor Orders/Subscriptions tabs with status counts | MOB | User request and confirmed Navigator keyReservation assertion; S-V-08/15/21; FR-070-077; US-070-075 | T-048/T-072/T-076/T-194 READY_FOR_VERIFY | Existing and legacy/deep links open details in one Vendor Orders shell; approve/reject retains confirmation/validation/version/idempotency; responsive tabs and exact status totals | READY_FOR_VERIFY (2026-12-14: exact Navigator assertion reproduced; subscription list/detail moved into Orders branch with legacy redirects and typed go navigation. Rejection-dialog controller disposal waits for route removal. Real Order/Subscription tabs retain filters and expose server order totals and complete-list subscription counts. 64 focused mobile/router checks and 21 isolated native subscription API cases pass; analysis clean. No API/schema/dependency/business-rule change, runtime deployment, APK rebuild or manual/device PASS. Handoff: docs/07-testing/T196_VENDOR_ORDER_SUBSCRIPTIONS.md.) |


## 29. Customer expense management (2026-12-14)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-197 | Customer Expenses: delivered app/subscription costs and outside-expense CRUD | API/MOB | Explicit Customer-panel request and delivered/upcoming/manual-field choices; ADR-044; narrow SR-01/Q-21 extension | Customer orders/subscriptions/identity/idempotency/privacy ready | Accurate monthly totals, no subscription double-counting, upcoming separate, private external CRUD and usable Customer routes | READY_FOR_VERIFY (2026-12-14: Dashboard/Profile Expenses access; month/source filters, full-month server totals, read-only delivered order links, separate scheduled orders and versioned external CRUD with exact paise and saved-key recovery. OpenAPI/TS/Dart regenerated. 53 focused mobile/router/Home/Profile checks plus six final overlapping feature rechecks, 21 native expense/privacy API cases, strict build/lint/analysis and generated-client consumer checks pass. New table migrated/granted only in isolated audit DB; active backend/data and existing APK preserved. No APK/manual/device PASS or DONE. Handoff: docs/07-testing/T197_CUSTOMER_EXPENSES.md.) |


## 30. Customer dashboard exact-reference follow-up (2026-12-14)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-198 | Recreate supplied Customer dashboard with bundled artwork and live supported actions | API/MOB/UI | User reference and four explicit replacement choices; ADR-045; S-C-01 | T-195/T-197 READY_FOR_VERIFY | Reference presentation, live owned metrics/deliveries and supported actions, responsive/large-text checks and manual review | READY_FOR_VERIFY (2026-12-14: bundled reference artwork recreations, screenshot layout, actual account metrics and delivery metadata, subscription vendor-selection mode and delivered-history shortcut. 65 focused mobile checks plus three new shortcut/privacy checks, four reference-nav checks, ten existing component checks and twelve isolated native Home/Expenses cases pass; build/lint/analysis pass. API clients regenerated; no new schema/dependency, live deployment or APK. Original separate artwork unavailable, so no pixel-identical claim. Manual/device PASS pending. Handoff: docs/07-testing/T198_CUSTOMER_DASHBOARD_REFERENCE.md.) |


Authorized APK/tunnel follow-up (2026-12-15), READY_FOR_VERIFY: the user requested
"create apk with tunnel" after T-198. Built the latest ARM64 dev/debug APK with
T-196 approval/navigation fixes, T-197 Expenses and T-198 reference dashboard.
Protected local test DB backup/catalog verified, only the tested expense-table
migration and runtime grants applied, matching API restarted, expired tunnel
replaced under prior explicit exposure approval. Build, ZIP/ABI/artwork/current URL,
manifest version 2002, signature/update certificate and 16KB alignment pass. Local
restricted-role Home/Expenses reads and final public readiness/auth checks pass.
62,278,253 bytes; SHA-256 8b070bdfdb167e30ea97b7e87f2495cc3a160d10291e7950b35b631fc4ea10f6.
No handset installation, manual PASS, production deployment or new worker.
Handoff: build/testing-20261215-dashboard-cloudflare/README.md.


## 31. Customer earnings and expenses (2026-12-15)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-199 | Combined Customer earnings/expense management with type toggle, monthly totals/balance and card labels | API/MOB | Explicit user request; ADR-046; S-C-Expenses | T-197/T-198 READY_FOR_VERIFY | Durable owned earnings/expenses, accurate monthly signed balance and responsive editor/card labels; focused checks and manual review | READY_FOR_VERIFY (2026-12-15: additive earning/expense kind, legacy-safe APIs and regenerated clients, monthly exact earnings/expense/balance and typed entry cards/editor. 57 focused mobile checks and eight native PostgreSQL/HTTP cases pass; backend build/lint, mobile/client analyses and visual smoke pass. Migration applied only to isolated audit DB; active APK/backend/database preserved on frozen baseline client. No new APK or manual/device PASS. Handoff: docs/07-testing/T199_CUSTOMER_EARNINGS_EXPENSES.md.) |


## 32. Compact UI across screens (2026-12-15)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-200 | Consistent compact dashboards, lists, forms, transactions/orders and summary cards | MOB/UI/ADMIN | User density request; ADR-047 | Existing screens READY_FOR_VERIFY/DONE | More content visible through shared spacing and grouped metadata, with responsive/large-text checks and unchanged behavior | READY_FOR_VERIFY (2026-12-15: shared compact spacing/insets, smaller headers/control surrounds, grouped order/transaction metadata, responsive metrics and Admin Tailwind density. Representative order height 145 to 121dp and shortcut 107 to 78dp; five complete order cards fit a 390dp phone. 347 mobile feature/router cases covered with both initial stale-fixture failures fixed in focused rechecks; 53 UI-kit checks, 14 Admin cases and six browser viewport/zoom checks pass. Mobile/UI-kit analyses, Admin types/lint/CSS and real-font render smoke pass. No API/schema/business rule/navigation/color or APK change; manual/device PASS pending. Handoff: docs/07-testing/T200_COMPACT_UI.md.) |


Authorized final APK follow-up (2026-12-15), READY_FOR_VERIFY: user requested
"built final apk" after T-199/T-200. Latest ARM64 dev/debug version 2003 includes
earnings/expense management and compact mobile UI. Reused the verified approved
Cloudflare URL, verified protected local DB backup, applied only earning-kind
migration with existing-row fingerprint preservation and runtime grants, and
started the current API/client without the former baseline pin. Build, archive/
artwork/feature/URL, signature/update certificate, manifest and alignment pass;
restricted-role combined-entry/monthly balance reads and public readiness/auth pass.
Size 62,289,009 bytes; SHA-256 04ec5f1fb6cce3dee92ee568aec1473ee3df6e434d43d68438afcbe9eec97a59.
No handset installation, manual PASS, production/store deployment or new worker.
Handoff: build/testing-20261215-final-cloudflare/README.md.


## 33. Compact reusable filter controls (2026-12-15)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-201 | Replace multi-row single-choice list chips with shared compact filter menus | MOB/UI | User screenshot/request; ADR-048 | T-199/T-200 READY_FOR_VERIFY | Expenses normally one row, reusable list filters, options/counts/behavior preserved, responsive and accessible | READY_FOR_VERIFY (2026-12-15: shared single-choice filter menus replace wrapping groups on Expenses, Notifications, Deliveries, Sales and Help. Default Expenses filter height 160 to 48dp at 366dp content width; options/counts/actions and independent View/Source preserved. 56 focused mobile checks, 19 UI-kit checks and clean mobile/UI-kit analyses pass; real-font menu/bar render reviewed. No backend, navigation, business-rule or APK change; manual/device PASS pending. Handoff: docs/07-testing/T201_COMPACT_FILTERS.md.) |


## 34. Customer subscription detail crash and missing delivery generation (2026-12-15)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-202 | Fix Customer active-subscription navigation; diagnose reported calendar and restore subscription generation | MOB/RUNTIME | User named subscription report; T-078/T-073; TC-080-084; existing 22:00 IST generation rules | Existing subscription/customer/router tasks READY_FOR_VERIFY | Actual schedule explained, navigation failure reproduced/fixed, generation worker running without early/duplicate deliveries, focused checks | READY_FOR_VERIFY (2026-12-15: reproduced duplicate Navigator key and lost cold-detail read; nested list/detail under Orders and serialized loads. Effective date and empty-delivery generation guidance shown. First eligible delivery is 17 December, due for generation 16 December 22:00 IST; restored subscription-only worker without early orders or schedule changes. 80 mobile and 15 clean-isolated native cases, analysis, APK 2004 signature/archive/URL/alignment and runtime checks pass. Manual/device PASS pending. Handoff: docs/07-testing/T202_CUSTOMER_SUBSCRIPTION_NAVIGATION.md.) |

Requested tunnel replacement follow-up (2026-12-15): old endpoint HTTP 530 with
healthy local API/worker. APK 2005 built and signature/archive/artwork/route/URL/
alignment checks pass, but public connectivity remains externally blocked: new
Cloudflare hostnames are assigned and connectors registered, while public Google
and Cloudflare DNS return NXDOMAIN. Initial/retry provisioning also returned 429.
Do not treat this replacement as network ready or overwrite verified active
metadata until public readiness/auth checks pass. No source/schema/data reset or
manual PASS. Evidence: build/testing-20261215-new-tunnel/README.md.

Tunnel recovery verification (2026-12-15): after user reported health, the exact
APK 2005 endpoint passes public/local readiness 200 and protected unauthenticated
subscription/delivery reads 401, with fresh subscription worker heartbeat. Active
tunnel/APK metadata now references the verified replacement URL. Existing APK
2005 already embeds that URL; no rebuild required. Network READY_FOR_VERIFY;
handset/manual PASS pending. Initial DNS failures retained as historical evidence.

New requested tunnel/APK (2026-12-16), READY_FOR_VERIFY: created and verified a new
HTTP/2 Cloudflare URL, built ARM64 dev/debug version 2006 with that endpoint.
Build/signature/update certificate/manifest/archive/artwork/current feature and
URL/alignment checks pass; final public/local readiness 200, protected anonymous
reads 401 and subscription worker heartbeat pass. 62,296,593 bytes; SHA-256
634d7b48b86235b5b44d73bc2f90588d655ea76e2022ba7be9595c880634b6a6.
Active runtime metadata updated after verification. Existing API/worker preserved;
no source/schema/data changes, handset/manual PASS or production/store deployment.
Handoff: build/testing-20261216-cloudflare/README.md.

Repeated fresh tunnel/APK request (2026-12-16), READY_FOR_VERIFY: restored stopped
existing API/subscription-only worker, created a fresh verified HTTP/2 tunnel and
built ARM64 dev/debug APK 2007. Signature/update certificate/manifest/archive/
artwork/feature/new URL/alignment checks pass; final public/local readiness 200,
protected anonymous reads 401 and worker heartbeat pass. 62,296,601 bytes; SHA-256
ad6885eb73a74ff74990aea5ce737b6da9eafe8a945aaec1fdd4db0ceea0a641.
Runtime metadata updated; no application/schema/data reset, manual/handset PASS
or production/store deployment. Handoff: build/testing-20261216-cloudflare-v2007/README.md.

Next requested tunnel/APK (2026-12-16): APK 2008 built with another fresh HTTP/2
tunnel; archive/artwork/feature/new URL/manifest/signature/update identity/alignment
checks pass. Public access remains pending: both newly assigned hostnames return
NXDOMAIN from public DNS while local readiness is 200 and worker is healthy.
Keep embedded connector running, preserve active metadata, and promote candidate
only after public readiness/auth checks pass. No source/schema/data reset or
manual PASS. Evidence: build/testing-20261216-cloudflare-v2008/README.md.

Fresh tunnel/APK request (2026-12-17), READY_FOR_VERIFY: new verified HTTP/2
Cloudflare endpoint embedded in ARM64 dev/debug APK 2009. Build/signature/update
identity/manifest/archive/artwork/feature/URL/alignment pass; final local/public
readiness 200, protected anonymous reads 401 and subscription worker heartbeat
pass. 62,296,605 bytes; SHA-256
8f2ab64cd2709eced71df50736a6c4cc54b522e215c6183c4ab5124604edeff3.
Active metadata updated, existing API/worker preserved; no source/schema/data
reset or manual/handset PASS. Handoff: build/testing-20261217-cloudflare-v2009/README.md.

Further fresh tunnel/APK request (2026-12-17), READY_FOR_VERIFY: new verified HTTP/2
Cloudflare URL packaged in ARM64 dev/debug APK 2010. Build/archive/artwork/current
feature/URL/signature/update identity/manifest/alignment and final public/local
readiness/auth/worker checks pass. 62,296,589 bytes; SHA-256
9dca5575c00c90de60cfbd5ffed340c11c3f43ab19296713fcb60e2deacc00be.
Active metadata updated; existing API/worker preserved, no application/schema/data
reset or handset/manual PASS. Handoff: build/testing-20261217-cloudflare-v2010/README.md.

Fresh tunnel/APK request (2026-12-18), READY_FOR_VERIFY: new verified HTTP/2
Cloudflare URL embedded in ARM64 dev/debug APK 2011. Build/archive/artwork/feature/
URL/signature/update certificate/manifest/alignment and final public/local
readiness/auth/worker checks pass. 62,296,593 bytes; SHA-256
6b642ab05d54d85f177ce5315c0418bbbfe70467013fe20dd2b00fc812876f07.
Active metadata updated; existing API/worker preserved, no application/schema/data
reset or handset/manual PASS. Handoff: build/testing-20261218-cloudflare-v2011/README.md.

Repeated fresh tunnel/APK request (2026-12-18), READY_FOR_VERIFY: new verified
HTTP/2 URL embedded in ARM64 dev/debug APK 2012. Build/archive/artwork/feature/URL/
signature/update identity/manifest/alignment and final public/local readiness/auth/
worker checks pass. 62,296,589 bytes; SHA-256
bd32dbca9257e87ecd6b11119bce2fdc88b6f97d8fca2982b2eccfdad0641448.
Active metadata updated; existing API/worker preserved, no application/schema/data
reset or handset/manual PASS. Handoff: build/testing-20261218-cloudflare-v2012/README.md.

Fresh tunnel/APK request (2026-12-19), READY_FOR_VERIFY: restore the stopped
existing API, preserve existing subscription worker and package a new verified
HTTP/2 URL in ARM64 dev/debug APK 2013. Build/archive/artwork/feature/URL/signature/
update identity/manifest/alignment and final public/local readiness/auth/worker
checks pass. 62,296,597 bytes; SHA-256
3e22307f9d63581f5a5db9ab643beacd1c40ebcecb001d0dff0fc32e505719ac.
Active runtime metadata updated; no application/schema/data reset or handset/
manual PASS. Handoff: build/testing-20261219-cloudflare-v2013/README.md.

Fresh tunnel/APK request (2026-12-20), READY_FOR_VERIFY: new HTTP/2 Cloudflare URL
packaged in ARM64 dev/debug APK 2014. Initial DNS propagation delay resolved;
build/archive/artwork/feature/URL/signature/update identity/manifest/alignment and
final public/local readiness/auth/worker checks pass. 62,296,585 bytes; SHA-256
a74f7272fe4533b0a2e69ac5b81f69253317224547f6fd151140f2f88adc64d1.
Active metadata updated; existing API/worker preserved, no application/schema/data
reset or handset/manual PASS. Handoff: build/testing-20261220-cloudflare-v2014/README.md.

Repeated fresh tunnel/APK request (2026-12-20), READY_FOR_VERIFY: new verified
HTTP/2 URL embedded in ARM64 dev/debug APK 2015. Build/archive/artwork/feature/URL/
signature/update certificate/manifest/alignment and final public/local readiness/
auth/worker checks pass. 62,296,601 bytes; SHA-256
7c10b3c0ea2f93e70f0f0f728fa12bccc20f23871fc63a90e49c5ea4dd967905.
Active metadata updated; existing API/worker preserved, no application/schema/data
reset or handset/manual PASS. Handoff: build/testing-20261220-cloudflare-v2015/README.md.

Fresh tunnel/APK request (2026-12-21), READY_FOR_VERIFY: new verified HTTP/2 URL
packaged in ARM64 dev/debug APK 2016. Build/archive/artwork/feature/URL/signature/
update certificate/manifest/alignment and final public/local readiness/auth/worker
checks pass. 62,296,613 bytes; SHA-256
dc34959e7dd804aba179b5155f49f4370e69d8f3ea3d683b63ec9b2fac8c3005.
Active metadata updated; existing API/worker preserved, no application/schema/data
reset or handset/manual PASS. Handoff: build/testing-20261221-cloudflare-v2016/README.md.

Admin URL follow-up (2026-12-21), READY_FOR_VERIFY: restore stopped Admin behind
new HTTP/2 tunnel with exact public ADMIN_ORIGIN and local API. Replace obsolete
cached build with current production build; compilation/types/pages/traces complete
and public browser login/root redirect/CSRF/origin checks pass. Production runtime
metadata updated. Existing credentials/authenticator retained; no account login,
password reset, application/schema/data edit or hosted production deployment.
Handoff: build/admin-tunnel-20261221/README.md.

## 35. City search and shared role UI (2026-12-21)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-203 | City-aware vendor search, compact buttons/secondary links, shared role menu/navigation and Customer Expenses tab | API/MOB/UI | Explicit user request; ADR-049; existing discovery/expenses/role routes | T-198/T-199/T-200/T-202 READY_FOR_VERIFY | Same-city search works, routes/actions remain accessible, compact responsive actions and consistent role menus pass focused checks | READY_FOR_VERIFY (2026-12-21: additive city filter/search with regenerated clients, shared compact controls and role drawers/navigation, dedicated Customer Expenses branch and reviewed secondary links. 134 unique mobile, 31 unique UI-kit and six native discovery cases pass; analyses/build/lint and runtime/APK 2017 checks pass. Manual/device PASS pending. Handoff: docs/07-testing/T203_CITY_SEARCH_ROLE_UI.md.) |

## 36. Reference-inspired Vendor screen presentation (2026-12-21)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-204 | Restyle Vendor Home, Plans, Payments, Notifications, Availability and Reports using supplied reference | MOB/UI | Explicit user confirmation: all six; existing design system | T-203 READY_FOR_VERIFY | Compact responsive presentation with existing callbacks, validations, controllers, API/routes/permissions/data unchanged | READY_FOR_VERIFY (2026-12-21: all six confirmed Vendor screens restyled with compact sections, grouped controls/status and responsive metric layouts. 66 feature and 24 layout cases pass; clean analysis, identical 89 action/validator expressions and 841 protected files unchanged. Source-only UI update; no APK/runtime/data changes or manual PASS. Handoff: docs/07-testing/T204_VENDOR_REFERENCE_UI.md.) |

## 37. Compact Customer vendor search (2026-12-21)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-205 | Restyle Search vendors using supplied screenshot, UI only | MOB/UI | Explicit user request; T-203 search behavior retained | T-203/T-204 READY_FOR_VERIFY | Compact inline fields, clear actions/results/cards and responsive layouts; existing callbacks and protected files unchanged | READY_FOR_VERIFY (2026-12-21: compact inline search/city fields, secondary links, result count and vendor cards match supplied screenshot using existing design system. 45 focused cases and clean analysis; ten action expressions identical and 841 protected files unchanged. Source-only UI update; manual/device review pending. Handoff: docs/07-testing/T205_SEARCH_VENDOR_UI.md.) |

APK follow-up (2026-12-21), READY_FOR_VERIFY: requested ARM64 dev/debug APK 2018
packages T-204 and T-205 UI updates using the existing approved healthy tunnel.
Build, manifest/version, archive CRC, embedded URL/UI/artwork, signature/update
certificate and 16KB alignment pass. Final local/public readiness/auth and worker
checks pass. No schema/data/runtime changes or handset/manual PASS.
Handoff: build/testing-20261221-ui-v2018/README.md.

## 38. Inline Vendor details links (2026-12-21)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-206 | Replace informational dropdowns with inline Details links and dialogs across six Vendor screens | MOB/UI | User-approved inline preview; T-204 | T-204/T-205 READY_FOR_VERIFY | Bold underlined Details beside section titles, existing information in dismissible dialogs, responsive and business behavior unchanged | READY_FOR_VERIFY (2026-12-21: approved inline title/Details presentation applied across six Vendor screens using shared dialog/header. 66 feature, 24 layout and two dialog cases pass; clean analysis, 89 existing action/validator expressions identical, 841 protected files unchanged. Source-only; manual/device PASS pending. Handoff: docs/07-testing/T206_INLINE_DETAILS.md.) |

APK/Admin follow-up (2026-12-22), READY_FOR_VERIFY: new ARM64 dev/debug APK 2019
includes T-206 inline Details changes and T-204/T-205 UI. Replace expired API and
Admin tunnels; reuse API/worker, restart existing production Admin with exact new
origin. APK build/archive/URL/UI/artwork/signature/update identity/version/16KB
alignment and final readiness/auth/worker checks pass. Admin browser login/root
redirect/CSRF/origin checks pass. No application/schema/data/credential change,
store deployment or handset/manual PASS. Handoff:
build/testing-20261222-ui-v2019/README.md; build/admin-tunnel-20261222/README.md.

## 39. Pincode-assisted Vendor and Customer location (2026-12-22)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-207 | Autofill city/state and approximate coordinates from entered Indian pincode | MOB/Android | Explicit user request; ADR-050; existing location forms | T-193/T-203 READY_FOR_VERIFY | Debounced exact-pincode lookup, safe autofill/candidate selection, manual/GPS fallback, unchanged saves and delivery rules; focused host/native checks | READY_FOR_VERIFY (2026-12-22: shared exact-Indian-pincode autofill across four Vendor/Customer forms; preserve manual/GPS values and explicit saves. 70 focused cases pass, clean analysis and native Kotlin compile pass; 841 protected files unchanged. Source-only; device geocoder/manual PASS pending. Handoff: docs/07-testing/T207_PINCODE_AUTOFILL.md.) |

## 40. Application-wide reference visual design (2026-12-22)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-208 | Apply supplied Dashboard/Product/Editor reference visual language across existing app screens | MOB/UI | Explicit user request; ADR-051; three supplied screenshots | T-206/T-207 READY_FOR_VERIFY | Consistent reference-inspired shared chrome/colors/type/cards/forms/navigation, focused Dashboard/Products/Editor layouts and matching artwork; original data, callbacks, permissions, flows and validations preserved; responsive checks | READY_FOR_VERIFY (2026-12-22: shared redesign across Customer/Vendor app, 46 presentation files; focused Dashboard/Product/Editor layouts and matching water artwork. 489 mobile regression, 67 UI-kit and final 40 responsive cases pass; clean analyses, 78 business callbacks/22 methods preserved and 841 protected files unchanged. Admin excluded; source-only, manual/device PASS pending. Handoff: docs/07-testing/T208_APPLICATION_REFERENCE_DESIGN.md.) |

## 41. Customer reference design review (2026-12-22)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-209 | Complete Customer-specific reference card styling and provide Customer screen review board | MOB/UI | User correction: previous main preview only showed Vendor; ADR-051 | T-208 READY_FOR_VERIFY | Customer dashboard category/summary/quick-action cards match reference language; Dashboard/Search/Orders/Subscriptions/Khatabook/Expenses/Profile review captures and responsive checks; actions/data unchanged | DEFERRED (2026-12-22: user narrowed scope to three Vendor screens and requested no Customer changes. Unfinished Customer source edits restored to pre-T-209 snapshot; unfinished Customer preview test removed.) |

## 42. Exact Vendor reference layouts (2026-12-22)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-210 | Closely match supplied Vendor Dashboard, Products and Create/Edit Product layouts | MOB/UI | User scope correction: Vendor three screens only; supplied JPEGs | T-208 READY_FOR_VERIFY | Vendor-only reference framing, cards, artwork, forms and controls; supported data/fields/actions/validators/routes unchanged; Customer untouched; responsive and functional checks | READY_FOR_VERIFY (2026-12-22: Vendor-only reference framing/cards/forms/artwork and explicitly approved product Active switch using existing idempotent save. 26 focused and 16 responsive checks pass; clean analysis, 15 business methods identical, 27 Customer files and 841 protected files unchanged. Source-only; device/manual PASS pending. Handoff: docs/07-testing/T210_VENDOR_EXACT_LAYOUTS.md.) |


APK follow-up (2026-12-22), READY_FOR_VERIFY: requested ARM64 dev/debug APK 2020
packages T-210 Vendor reference layouts/approved Active switch plus current T-207/
T-208 work. Reuse verified healthy approved API tunnel. Build, archive, embedded
URL/UI/artwork, manifest/version, signature/update certificate and 16KB alignment
checks pass; public/local readiness/auth and subscription-worker checks pass.
No application edits, data reset, real-account mutation or device/manual PASS.
Handoff: build/testing-20261222-vendor-v2020/README.md.

## 43. Registration plan and verification-independent discovery (2026-12-22)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-211 | Assign one-month Basic plan at business registration; discover unverified vendors with status badges | API/MOB/DB | Explicit user request; ADR-052 | T-210 READY_FOR_VERIFY | Atomic one-time audited default Basic grant; new registrations discoverable by same city without KYC; truthful Verified/Unverified listing badges; preserve other approved rules and existing assignments; focused integration tests | READY_FOR_VERIFY (2026-12-22: one-time audited calendar-month Basic grant at business registration; KYC-independent same-city discovery and unverified orders/subscriptions, truthful badges/coverage flags and disabled outside-area actions. 86 unique native/unit and 53 mobile cases pass; clean API/mobile/Admin checks and additive development migration/API update. Existing plans/data retained; Android/manual PASS pending. Handoff: docs/07-testing/T211_REGISTRATION_DISCOVERY.md.) |

T-211 APK/runtime follow-up (2026-12-22), READY_FOR_VERIFY: ARM64 testing APK 2021
includes the new registration/discovery behavior and latest Vendor UI. Existing
tunnel retained, API updated with additive migration and existing worker restored.
Archive/URL/features/assets/signature/update version/16KB alignment and final
readiness/auth/worker checks pass. No handset/manual PASS or production release.
Handoff: build/testing-20261222-registration-v2021/README.md.

APK follow-up (2026-12-23), READY_FOR_VERIFY: requested ARM64 dev/debug APK 2022
packages current approved T-210/T-211 source with a fresh healthy API tunnel after
the previous hostname expired. Existing API/worker/data/assignments retained; no
source or delivery-hours change. Build/archive/feature/artwork/URL/signature/update
version/16KB alignment and final readiness/auth/worker checks pass. No device/manual
PASS; Review Bill still requires the vendor's actual configured slots. Handoff:
build/testing-20261223-cloudflare-v2022/README.md.

## 44. Vendor confirmation and Customer order visibility (2026-12-23)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-213 | Fix Vendor order confirmation navigation and refresh Customer order panels | MOB | User report; existing order/link rules | T-211 READY_FOR_VERIFY | Reproduced Navigator failure fixed, details/accept/Back work; Customer Home/Orders refresh on visibility/resume without cross-role reads | READY_FOR_VERIFY (2026-12-23: reproduced !keyReservation.contains(key) on Dashboard order drill-down; order links now re-enter existing shell with go. Exact account's saved customer-side order returned by Orders/Home; no DB repair. Customer visibility/resume refresh added. 40 scoped cases pass; analysis/build/APK checks. Client/Android manual PASS pending. Handoff: docs/07-testing/T213_VENDOR_CONFIRMATION_VISIBILITY.md.) |

T-213 APK follow-up (2026-12-23), READY_FOR_VERIFY: final ARM64 testing APK 2023
contains the reproduced Vendor order navigation fix and Customer visibility/
resume refresh. 40 scoped checks, clean analysis and final build/packaging/URL/
signature/update/16KB alignment and API/worker checks pass. Existing runtime and
data retained; client/manual PASS pending. Handoff:
build/testing-20261223-orders-v2023/README.md.

## 45. Vendor customer reference design (2026-12-23)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-214 | Match Vendor customer management to supplied list/search/add reference | MOB | User reference; FR-060–063; S-V-12–14 | T-208/T-210 READY_FOR_VERIFY | Vendor list/search/Add/Edit/Details share reference styling; existing rules/fields/routes preserved; approved existing-order shortcut works; responsive/large-text checks and manual PASS | READY_FOR_VERIFY (2026-12-23; 35 scoped cases pass, analysis clean, original editor rules preserved. Customer/Admin excluded, no backend/data changes. Manual Android PASS pending. Evidence: docs/07-testing/T214_VENDOR_CUSTOMER_REFERENCE.md.) |

T-214 approved compact-actions follow-up (2026-12-23), READY_FOR_VERIFY: search
cart action moved beside customer information; Call/cart icons inside Details
card; Edit/Status buttons aligned in one row; activity dropdowns spaced by 12dp.
36 focused checks pass and analysis is clean; original page/activity callbacks
are token-identical. Requested testing APK build evidence:
build/testing-20261223-customers-v2024. Manual Android PASS pending.

T-214 APK follow-up (2026-12-23): ARM64 dev/debug APK 2024 built and verified with
the approved compact-actions layout. Archive/features/URL/artwork, package/version,
signature/update certificate and 16KB alignment pass. Existing API/tunnel/worker
remain healthy; no data changes. See build/testing-20261223-customers-v2024/README.md.

Requested APK follow-up (2026-12-23), READY_FOR_VERIFY: ARM64 dev/debug APK 2025
uses a new verified Cloudflare HTTP/2 tunnel after the old hostname returned 530.
Application source retained from the checked T-214 compact-actions build; prior
36 checks/analysis remain applicable. Build, archive/URL/UI/assets, manifest/version,
signature/update certificate and 16KB alignment pass. API/worker retained and
healthy; no data changes or handset/manual PASS. Handoff:
build/testing-20261223-cloudflare-v2025/README.md.

T-214 address display follow-up (2026-12-23), READY_FOR_VERIFY: list/search cards
truncate long addresses to one line with ellipsis; Customer Details retains the
full address. Original address data/actions unchanged. 23 focused cases pass,
including multi-line addresses at phone/tablet/desktop and 200% text; analysis
clean. Source only; APK 2025 unchanged. Manual Android PASS pending. Evidence:
build/t214-address-ellipsis.

Requested APK follow-up (2026-12-24), READY_FOR_VERIFY: ARM64 dev/debug APK 2026
packages the approved one-line list/search address and full Details address fix.
New healthy Cloudflare HTTP/2 tunnel replaces the unreachable prior hostname;
API and worker retained. Prior 23 focused checks/clean analysis apply; source
unchanged during packaging. Build, archive/URL/address/UI/assets, manifest/version,
signature/update certificate and 16KB alignment pass. No handset/manual PASS.
Handoff: build/testing-20261224-address-v2026/README.md.

## 46. Vendor Orders and My Profile reference design (2026-12-24)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-215 | Apply supplied Vendor Orders/My Profile design to existing screens | MOB/API | User reference; FR-040/130; S-V-08/20; ADR-051 | T-214 READY_FOR_VERIFY | Reference-style Vendor order cards/filters and business/profile menu preserve existing statuses, routes, validations, fields and actions; factual data and existing uploaded images; responsive/200% checks | READY_FOR_VERIFY (2026-12-24; New Order shortcut explicitly approved. 62 mobile + 2 API checks pass, clean analysis/API lint/typecheck/build. Optional Vendor-owned list display fields; all business methods/callbacks preserved. Customer/Admin unchanged; local API updated, no DB changes or APK. Manual Android PASS pending. Evidence: docs/07-testing/T215_VENDOR_ORDERS_PROFILE_REFERENCE.md.) |

## 47. Mobile inline Add actions and customer totals (2026-12-24)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-216 | Keep Customer/Product list Add icon and label inline; customer totals in one row | MOB | User approval; S-V-06/12; ADR-051 | T-210/T-214/T-215 READY_FOR_VERIFY | Actual mobile list actions stay on one line, four totals share a row/equal heights, larger text remains readable; actions/counts/guards/paging unchanged | READY_FOR_VERIFY (2026-12-24; 45 focused cases pass, analysis clean, original callbacks/methods retained. Source only; no APK/API/data changes. Manual Android PASS pending. Evidence: docs/07-testing/T216_INLINE_ACTIONS_SUMMARY_ROW.md.) |

T-216 heading alignment follow-up (2026-12-24), READY_FOR_VERIFY: Add Customer now
shares the Customers/Search Customer heading row, retaining a single-line icon/
label and all four summary cards. Compact decoration and horizontal header access
support large text. 55 focused checks pass; analysis clean. Source only, manual
Android review pending. Evidence: build/t216-inline-actions/heading-row.log.

## 48. Vendor Khata Book and Quick Sale reference design (2026-12-24)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-217 | Apply supplied Vendor Khata Book/Quick Sale reference styling | MOB | User reference; existing POS/Khata rules; S-V-10/23–26; ADR-051 | T-208/T-215 READY_FOR_VERIFY | Compact reference-style financial summaries, account/product rows, filters and inputs preserve every existing flow/guard; responsive and 200% checks | READY_FOR_VERIFY (2026-12-24; 36 focused checks pass, analysis clean. All 58 original callbacks and financial methods/validation expressions preserved. Existing Vendor menu/components reused; no Customer/Admin, API, runtime, data or APK changes. Manual Android PASS pending. Evidence: docs/07-testing/T217_VENDOR_FINANCE_REFERENCE.md.) |

T-217 visual correction (2026-12-24), READY_FOR_VERIFY: reworked the rejected
review to follow the references structurally: white headers/milk icon/Khata wave,
compact balance rows, inline customer Add action, a single product list with
quantity steppers, visible supported payment choices and Save Sale retaining
review/confirmation. Existing extra ledger metadata remains in Customer Details;
existing financial metrics and bottom navigation retained. 38 focused checks pass,
analysis clean, original callback/guard expressions and financial methods retained.
Fresh actual-shell captures: build/t217-vendor-finance/review.html. Manual visual
PASS remains pending; no APK, backend, runtime or data changes.

T-217 requested APK follow-up (2026-12-24), READY_FOR_VERIFY: ARM64 dev/debug APK
2027 includes the corrected finance references and recent Vendor UI work. Fresh
verified Cloudflare tunnel replaces the expired endpoint; API/worker/data retained.
Prior 38 focused checks/clean analysis apply; source unchanged during packaging.
Build, ZIP/UI/assets/API URL, package/version, signature/update certificate and
16KB alignment pass. Manual Android/visual PASS pending. Handoff:
build/testing-20261224-finance-v2027/README.md.

Requested APK follow-up (2026-12-24), READY_FOR_VERIFY: ARM64 dev/debug APK 2028
uses the current healthy tunnel. Source/assets match verified APK 2027; prior 38
finance checks and clean analysis apply. Build, source stability, ZIP/UI/assets/
URL, version, signature/update certificate and 16KB checks pass. API/worker/data
retained; manual Android visual PASS pending. Handoff:
build/testing-20261224-refresh-v2028/README.md.

Requested APK follow-up (2026-12-25), READY_FOR_VERIFY: ARM64 dev/debug APK 2029
replaces an unreachable Cloudflare endpoint with a fresh verified tunnel. Source/
assets match verified APK 2028; prior 38 finance checks/clean analysis apply.
Build, source stability, ZIP/UI/assets/API URL, version, signature/update and
16KB alignment checks pass. Local API/worker/data retained. Manual Android visual
PASS pending. Handoff: build/testing-20261225-cloudflare-v2029/README.md.

## 49. Vendor and Customer management reference screens (2026-12-25)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-218 | Apply supplied Vendor/Customer management reference presentation | MOB | User references; ADR-051; existing customer/order/Khata/expense/settings rules | T-214/T-215/T-217 READY_FOR_VERIFY | Existing referenced screens and matching details/forms share reference styling; original callbacks, validations, routes, data semantics and flows retained; responsive review | READY_FOR_VERIFY for existing-screen UI (2026-12-25; 132 focused checks pass, clean analysis, original callbacks/validators/business methods retained, protected source unchanged except generated English labels. New Vendor bookkeeping, all-row Add Order and Vendor UTR/amount shortcuts await explicit approval. Source only; manual visual/Android PASS pending. Evidence: docs/07-testing/T218_VENDOR_CUSTOMER_REFERENCE.md.) |

T-218 approved card-action follow-up (2026-12-25), READY_FOR_VERIFY: Customer
discovery View Vendor/Order/Subscription and product-card View Product/Add to Cart
move into upper side slots as localized, labelled 48dp icons. All callbacks and
disabled/coverage/stock/cart/route rules retained; narrow/200% layouts remain
readable. 43 focused checks pass, analysis and preservation checks clean. No new
APK/backend/data/route changes. Manual visual PASS pending. Review:
build/t218-compact-actions/review.html.

T-218 requested APK follow-up (2026-12-25), READY_FOR_VERIFY: ARM64 dev/debug APK
2030 packages the reference UI and compact upper card icons. Fresh verified
Cloudflare tunnel replaces the expired URL; API/worker/data retained. Prior 132
reference checks and 43 latest compact-action checks/clean analysis apply. Source
stability, ZIP/UI/assets/API URL, package/version, signature/update certificate
and 16KB alignment pass. Manual Android/visual PASS pending. Handoff:
build/testing-20261225-cards-v2030/README.md.

## 50. Customer General Khata reference (2026-12-25)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-219 | Apply supplied Customer General Khata reference and approved balance filters/combined history | MOB/API | User reference and explicit functional approval; S-C-17–20; FR-250–255; ADR-051 | T-218 READY_FOR_VERIFY | Reference presentation plus balance filters and owned paginated combined history retain account-type filtering, original ledger functions and navigation; responsive/200% and access checks | READY_FOR_VERIFY (2026-12-25; 27 mobile and 19 real HTTP/PostgreSQL checks pass; analysis/API typecheck/lint/build and preservation checks pass. Generated read-only history contract/clients; no schema/mutation/route changes. Source only; manual Android/visual PASS pending. Evidence: docs/07-testing/T219_CUSTOMER_GENERAL_KHATA.md.) |

T-219 requested APK follow-up (2026-12-25), READY_FOR_VERIFY: ARM64 dev/debug APK
2031 includes the General Khata reference, approved balance filters and combined
recent history. Healthy existing Cloudflare URL retained; staged/verified local
API updated for the new read-only endpoint. Worker/data retained; no migration.
Prior 27 mobile + 19 native HTTP/PostgreSQL checks and clean analysis apply;
984 source/assets unchanged during packaging. Build, package/version/signature/
update/16KB, bundled UI/assets/API URL and runtime checks pass. Manual Android/
visual PASS pending. Handoff: build/testing-20261225-khata-v2031/README.md.

## 51. Compact Earnings & Expenses entry actions (2026-12-25)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-220 | Move manual entry Edit/Delete into right-side header icons | MOB | Approved preview; S-C-Expenses; ADR-046/051 | T-218 READY_FOR_VERIFY | Manual entry cards remove separate action row; labelled 48dp icons retain original guards, edit/delete confirmation and mutation behavior; responsive/200% layout | READY_FOR_VERIFY (2026-12-25; 14 focused checks pass, analysis clean, original callbacks/business methods retained; controller and other protected source unchanged. Source only; manual Android/visual PASS pending. Evidence: docs/07-testing/T220_EXPENSE_CARD_ICONS.md.) |

T-220 requested APK follow-up (2026-12-26), READY_FOR_VERIFY: ARM64 dev/debug APK
2032 packages approved inline entry Edit/Delete icons plus General Khata updates.
Fresh verified Cloudflare tunnel replaces the unavailable endpoint; API/worker/
data retained. Prior 14 expense + 27 Khata mobile + 19 native checks/clean analysis
apply. 984 source/assets stable through build; package/version/signature/update/
16KB/UI/assets/API URL and runtime checks pass. Manual Android review pending.
Handoff: build/testing-20261226-icons-v2032/README.md.

## 52. Customer Profile and subscription reference presentation (2026-12-26)

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-221 | Apply supplied Customer Profile/subscription/editor/skip references | MOB | User references; S-C-09/10/15/16/27/33; ADR-051 | T-218/T-220 READY_FOR_VERIFY | Reference-style identity/menu, subscription hero/action cards, existing schedule/quantity editor and skip calendar preserve original facts, fields, workflows, validation, amounts and navigation; responsive/200% checks | READY_FOR_VERIFY (2026-12-26; Reworked after rejected preview; 43 focused checks pass, analysis/preservation/scope clean. Approved Profile totals/address use existing read APIs; backend/controllers unchanged. Source only; manual Android/visual PASS pending. Evidence: docs/07-testing/T221_CUSTOMER_PROFILE_SUBSCRIPTIONS.md.) |

T-221 requested APK follow-up (2026-12-26), READY_FOR_VERIFY: ARM64 dev/debug APK
2033 packages the reworked Customer Profile/subscription screens and approved
live Profile reads. Existing healthy Cloudflare URL/API/worker/data retained.
43 focused checks and clean analysis/preservation/scope apply; source stability,
ZIP/UI/assets/API URL/package/version/signature/update/16KB and runtime checks
pass. Manual Android/visual PASS pending. Handoff:
build/testing-20261226-profile-v2033/README.md.

## 53. Vendor registration, trial and optional profile

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-222 | Implement approved post-OTP registration/trial/profile flow | API/MOB/ADMIN | ADR-053; S-V-01–05; user-approved design | T-211/T-221 READY_FOR_VERIFY | Atomic registration + one 30-day grant; optional profile/skip/resume; factual admin lifecycle; original auth screens and entitlement/KYC guards retained; focused verification | READY_FOR_VERIFY (2026-12-26; 82 focused checks pass; analysis/API build/typecheck/lint/admin typecheck/lint clean; login/OTP unchanged. Additive test migration, regenerated clients, staged API. Source only; manual Android PASS pending. Evidence: docs/07-testing/T222_VENDOR_REGISTRATION.md.) |

T-222 requested APK follow-up (2026-12-26), READY_FOR_VERIFY: ARM64 dev/debug APK
2034 includes vendor registration/30-day Basic trial/optional profile and unchanged
mobile/OTP screens. Staged T-222 API verified then activated; healthy existing
Cloudflare tunnel, worker and database retained. Migration already applied; no
backfill. Prior 82 focused checks/clean analysis apply; build/source-stability/
ZIP/UI/assets/API URL/version/signature/update/16KB and 12 runtime checks pass.
Manual Android/visual PASS pending. Handoff:
build/testing-20261226-onboarding-v2034/README.md.

T-223 runtime correction (2026-12-26): OTP verification returned 200, but the following vendor profile read failed with Prisma P2022. The active API database differed from the native-test database and lacked migration 202612260001_optional_vendor_profile. Applied only that reviewed additive migration to the active local development database using the existing operator credential; no business records or privileges changed. Profile reads pass for three active vendors; live GET /vendor/onboarding now returns 200. Added tools/check-development-api-schema.cjs and wired the active development launcher to fail before startup if migrations/profile columns are missing. APK 2034 remains valid; no rebuild or OTP/UI change required. READY_FOR_VERIFY; user retry confirmation pending.

## 54. Vendor Reports, Help and profile reference screens

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-224 | Match supplied Reports/Help/profile-menu references on existing Vendor screens | MOB | User 2026-12-27 references; ADR-051; S-V-17/29/33; FR-090–095/133; Q-30 | T-217/T-222 READY_FOR_VERIFY | Reference headings/waves, compact report cards, topic/FAQ/contact/legal cards and profile hub preserve actions, amounts, CSV, permissions, supported topics, unpublished contact state and navigation; Customer UI unchanged | READY_FOR_VERIFY (2026-12-27; 35 focused checks, analysis and preservation/scope checks pass; actual Flutter review: build/t224-vendor-reports-help-profile/review.html; manual Android/visual PASS pending) |

T-224 requested APK follow-up (2026-12-27), READY_FOR_VERIFY: ARM64 dev/debug
APK 2035 includes the latest Vendor Reports/Help/profile hub UI. Replaced the
expired Cloudflare quick tunnel; existing API/worker/database retained. Actual
runtime schema preflight passed (55 migrations, optional-profile columns present).
Source stability, bundled UI/assets/current URL, ZIP, package/version/update
signature and 16KB alignment pass; eight local/public readiness/auth checks and
worker heartbeat pass. No handset/manual visual PASS claimed. Handoff:
build/testing-20261227-vendor-ui-v2035/README.md.

Requested APK refresh (2026-12-28), READY_FOR_VERIFY: ARM64 dev/debug APK 2036
uses a verified replacement Cloudflare tunnel after the prior tunnel expired.
All 721 app/client/UI source and asset files match APK 2035 and remained stable
during packaging; prior T-224 checks apply. Schema readiness, package/version,
signature/update, ZIP/assets/UI/current URL and 16KB alignment checks pass.
Eight local/public HTTP checks and worker heartbeat pass. Existing API, database
and worker retained; no handset/manual visual PASS claimed. Handoff:
build/testing-20261228-v2036/README.md.

## 55. Product editor Save visibility

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-225 | Keep product editor Save visible outside the scrolling fields | MOB | User 2026-12-28; S-V-07; FR-030/032/035; ADR-051 | T-208 READY_FOR_VERIFY | Existing create/update Save stays visible on small screens and above keyboard; validators, permissions, payloads and delete/stock workflows unchanged | READY_FOR_VERIFY (2026-12-28; 17 product checks, analysis, callback preservation and packaging/runtime checks pass; APK 2037 handoff: build/testing-20261228-product-save-v2037/README.md; manual Android confirmation pending) |

## 56. Enable Tiffin and Laundry categories

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-226 | Enable Tiffin and Laundry in current category configuration | DATA/API seed | User 2026-12-28; FR-010/405; Q-12 generic product/order scope | T-153 READY_FOR_VERIFY | Enable Tiffin and add/enable Laundry as SUPPLY using existing product/order flow; preserve other categories and audit changes; align seed defaults | READY_FOR_VERIFY (2026-12-28; active local database updated atomically with two SYSTEM audit records; vendor/category and Customer Home service reads pass; repeat is a no-op; other categories unchanged; seed typecheck passes; app refresh/manual verification pending) |

## 57. Category dashboard banners

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-227 | Admin category banner uploads/defaults and Vendor dashboard display | API/ADMIN/MOB | User 2026-12-28; ADR-054; FR-405; S-A-08/S-V-05 | T-224/T-226 READY_FOR_VERIFY | Two category slots, approved defaults, permission/CSRF/idempotency/audit/storage guards, actual category selection and mobile fallback; focused checks | READY_FOR_VERIFY (2026-12-28; 32 focused checks and isolated Admin browser checks pass; analysis/typecheck/lint/build clean; additive migration and local API/Admin activated; APK 2038 package/signature/update/alignment/runtime checks pass; manual handset/visual PASS pending; docs/07-testing/T227_CATEGORY_BANNERS.md) |

Requested APK refresh (2026-12-29), READY_FOR_VERIFY: ARM64 dev/debug APK 2039
packages unchanged v2038 application sources/assets (1089 protected hashes), with
a fresh verified Cloudflare API tunnel. Existing development API and durable
subscription-only worker restarted; actual database schema preflight passes.
Package/version/update signature/ZIP/16KB/assets/current URL/source-stability and
eight local/public runtime checks plus worker heartbeat pass. The design audit
does not implement the remaining redesigns. Manual Android PASS pending.
Handoff: build/testing-20261229-v2039/README.md.

## 58. Apply approved remaining-screen previews

| ID | Task | Layer | Refs | Deps | Done when | Status |
|---|---|---|---|---|---|---|
| T-228 | Apply the approved 27 remaining-screen designs and subscription approval state | MOB | User approval 2026-12-29; ADR-051; existing screen IDs; build/design-previews-20261229/review.html | T-224/T-227 READY_FOR_VERIFY | Shared reference frames, compact cards/forms/actions across audited Vendor, Customer and shared routes; retain original fields, payloads, guards, navigation, confirmations and secure KYC; actual render/functional checks | READY_FOR_VERIFY (2026-12-29; 255 focused tests including 84 responsive captures; analysis, callback/operation preservation and protected-source scope checks pass; actual-screen gallery: build/t228-remaining-designs/review.html; APK 2040 package/signature/update/alignment/runtime checks pass; manual Android/visual PASS pending; docs/07-testing/T228_REMAINING_REFERENCE_SCREENS.md) |

Preview fidelity follow-up (2026-12-30), READY_FOR_VERIFY for UI: cross-check
all 27 views and approval state against the approved concepts; correct heading
copy/subtitles, density, grouped cards, paired fields, photo/menu presentation,
inline actions, readable filters and action footers. Preserve original operational
methods and actions; 949 protected files, 32 controllers and eight routing files
remain unchanged. 255 focused tests, 84 responsive renders, 28 matching-viewport
captures, analysis and preservation/gallery checks pass. Review:
build/t228-preview-correction/review.html. APK 2041 binary packaging checks pass,
but its public API connection is NOT_READY: replacement Cloudflare hostnames are
returning NXDOMAIN. No connected APK or manual Android/visual PASS is claimed.
See docs/07-testing/T228_PREVIEW_FIDELITY_CORRECTION.md and
build/testing-20261229-preview-correction-v2041/README.md.
