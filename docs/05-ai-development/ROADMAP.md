# ROADMAP — 15-day integrated delivery plan

Updated 2026-10-29. Authority: ADR-023/ADR-024/ADR-025; scope decisions: SCOPE §9. Task acceptance/status: TASKS. Day numbers are consecutive working days from an agreed kickoff, not promised public-release dates.

## 1. Outcome and capacity
Day 15 target: a functional integrated Android app, NestJS API, PostgreSQL database and Next.js admin handoff on an agreed test/staging host, with real persisted UI → API → DB → UI business flows and comprehensive module/release evidence. Preserve iOS source/configuration; all iOS builds/runs/testing/signing/distribution work is deferred until after Android production release (ADR-025). Store review, production rollout, contracts and regulatory approvals have external lead times and cannot be guaranteed inside 15 days. Do not label a fake-provider demo production-ready.

Planning assumption: three experienced implementers (API/data, Flutter, admin/runtime) plus one QA/release owner, all available daily; foundations already present are reusable after verification. This offers 45 developer-days, with 6–8 reserved for integration/defects. Estimate remaining core scope at 30–38 developer-days after approved simplifications; uncertainty is high until Day 1 repository/runtime triage. These are planning estimates, not measured velocity. Full original extended scope plus unresolved integrations is not credibly committed in the same capacity. SR-01–SR-06 are approved by the user on 2026-10-29 and now define the active/simplified release scope. Deferred tasks stay outside G0–G6. Remaining delivery risk is capacity, runtime defects and unresolved active decisions; do not claim full historical scope or guarantee external release dates.

## 2. Daily milestones and safe parallel lanes
Each row ends with lightweight integrated smoke. QA prepares module scenarios during implementation and executes comprehensive integration/regression/E2E **when that module completes**. Daily demos do not substitute for module gates.

| Day | API/data lane | Flutter lane | Admin/runtime lane | Milestone / gate |
|---|---|---|---|---|
| 1 | Audit T-004–T-007; T-180 OTP/shared rate-state migration | Audit T-008–T-013; T-183 English/UI cleanup | T-002/T-182 native DB/files; audit T-001/T-003; start T-184 CI | Boot API/mobile against native DB; inspect admin scaffold; owners/contracts and active decision register fixed |
| 2 | Complete T-014/T-015, durable dispatcher T-181 | T-009–T-013 completion, T-016 auth | T-150 admin auth start; finish T-184; T-017 minimum config/force-update contract | G0 auth/baseline: login, roles, refresh/logout, concurrent abuse protection and isolation |
| 3 | T-020/T-021/T-022 media/vendor/KYC | T-024 onboarding, upload and resume | T-150/T-152 audit, T-151 review start | Upload → persisted masked document → review; no discoverable unverified vendor |
| 4 | T-023/T-026/T-028/T-084 plus T-103 manual-plan service completion | T-025/T-027/T-029 catalog/customers | T-151/T-153 KYC/categories; T-156 audited plan assignment; paired restore preparation | G1 vendor/admin core: manual KYC, assigned plan/limits, products/stock/customers, authorized media |
| 5 | With prerequisite tasks DONE or READY_FOR_VERIFY: T-040/T-041/T-042 discovery/addresses; T-070 ledger foundation; G1 pass required for integrated acceptance | T-047/T-043/T-044 address/discovery | T-154/T-155 management/dashboard start | Customer discovers only eligible vendor; prices/coverage server enforced |
| 6 | T-045 orders; T-049/T-071 atomic stock/ledger delivery | T-046 checkout, T-048 vendor orders | T-032 notification API; admin support read views | Place → accept → deliver → order status and balances reloaded from DB |
| 7 | T-051 cancel/reorder; T-052 events; T-053 linking | T-050 offline delivery; T-051/T-053 customer views; T-033 push/inbox | Finish T-154/T-155; order authorization regression fixes | G2 ordering/delivery: replay, concurrency, stock and ledger integrity; offline replay |
| 8 | T-072/T-075 subscriptions; T-073 schedule/generation | T-076/T-078 subscription creation/approval | Worker retry/catch-up operational drill | Create subscription → generated dated order visible to both roles |
| 9 | T-074 holidays; T-079 POS; T-082 Khata claims/personal entries | T-077/T-080/T-081/T-083 holiday/POS/Khata/UPI | Claims, reconciliation and audit verification | G3 daily operations: cutoffs, skip/pause, restart catch-up, POS, confirmed credit/reversal |
| 10 | T-030 metrics; T-100 reports; T-103 expiry-reminder regression | T-031/T-102/T-105 dashboard/reports/plan states | T-101 CSV-only export; T-156 admin assignment regression | Sales/deliveries/payments reconcile to reports; plan locks server enforced |
| 11 | T-106/T-107 settings/help; finish T-017 prerequisite; T-019 privacy deletion | T-106/T-107/T-126 profile/settings | T-158/T-161/T-162 CMS/config/privacy/RBAC | G4 business/admin: settings, consent/deletion, entitlement behavior and admin permissions |
| 12 | Active-scope gap fixes and service-directory API checks | T-122 service directory; T-186 vendor/customer mockup design refresh; T-185 iOS work stays deferred | T-186 admin mockup design refresh; T-018 minimal crash diagnostics; T-017 config regression; scope-boundary navigation/config checks | G5 all active/simplified scope integrated; mockup designs with existing behavior preserved; deferred routes/actions absent; no placeholders |
| 13 | Module-gate defects and cross-module regression | T-170/T-172 representative performance/accessibility fixes | T-171/T-173 security/load; T-175 restore; T-176 alerts | Release candidate; DB + files restore and security evidence recorded |
| 14 | Complete regression fixes | Full customer/vendor journeys and offline/restart checks | T-177 release package/privacy disclosures; T-178 UAT | G6 comprehensive RC suite; manual UAT; no P0/P1, high/critical security issues |
| 15 | Fix/retest final blockers, verify migration/rollback notes | Reproducible Android handoff/demo | Final backup/restore evidence, runbook, known gaps and release approval packet | Signed-off integrated application handoff; production T-179 remains approval/external-gated |

## 3. Module completion gates

Day 8 audit (2026-11-18): **incomplete** — T-072/T-073/T-075/T-076 are READY_FOR_VERIFY; T-078 is TODO. Worker kill/restart/catch-up evidence is recorded, but customer subscription screens and the live Android customer/vendor generation journey remain pending. See [TASKS §13](TASKS.md#13-day-8-status-audit-2026-11-18) for evidence and remaining acceptance work.

Implementation eligibility follows TASKS §1 and ADR-030: DONE or READY_FOR_VERIFY prerequisite tasks permit downstream implementation. Pending manual verification or an unpassed prior module gate alone must not block that work. Gate-only dependencies require their constituent prerequisite tasks to be DONE or READY_FOR_VERIFY for implementation. The gates below remain required for integrated acceptance; they do not replace real task prerequisites, manual PASS, release authorization or external prerequisites.

| Gate | Required integrated journeys and comprehensive checks | Deadline |
|---|---|---|
| G0 Baseline/auth | T-001–T-016 plus T-180–T-184; native startup, OTP send/verify/concurrency/expiry, refresh reuse, roles, secure logout/storage; build/client compatibility | Day 2 |
| G1 Vendor/admin core | T-020–T-029, T-084, T-150–T-153, T-103 manual-assignment slice, T-156; upload/read isolation, KYC approval, discovery prerequisite data, stock/customer limits; prior G0 regression | Day 4 |
| G2 Ordering/delivery | T-032/T-033, T-040–T-053, T-070/T-071; checkout quote → persisted order → accept → deliver → ledger/stock/UI; IDOR, replay, cancellation and offline recovery; G0/G1 regression | Day 7 |
| G3 Daily operations | T-072–T-083; next-date generation/cutoffs/holidays/restart, offline POS, balances, payment claim approval/reversal; G2 regression | Day 9 |
| G4 Business/admin | T-019/T-030/T-031/T-100–T-103/T-105–T-107/T-126/T-154–T-156/T-158/T-161/T-162; table/CSV reports reconcile, manual plans and limits, privacy/deletion and RBAC; billing T-104 excluded | Day 11 |
| G5 Agreed full application | T-017/T-018/T-122/T-186 and active-scope completeness; vendor/customer/admin mockup design coverage and visual/functional parity; TC-509–TC-512 verify manual KYC/plans, scope-boundary navigation and CSV parity; no deferred provider integration required | Day 12 |
| G6 RC/handoff | T-170–T-173/T-175–T-178; cross-module E2E and regression, security/financial invariants, accessibility, representative load, DB/file restore, UAT, documented release blockers | Day 15 |

T-174 is explicitly removed. T-179 is production/store rollout after release approval; it is not silently marked delivered. Existing task criteria and referenced TC IDs remain required for retained features. SR-deferred tasks do not block gates; active functionality or a required OTP/hosting/legal decision can still block them. T-185 is after T-179 and is excluded from this Android delivery.

## 4. Critical path and concurrency rules

Design refresh addition (2026-12-02): [T-186](TASKS.md#14-vendor-customer-and-admin-design-refresh-requested-2026-12-02) is TODO in Day 12/G5, using `docs/mockups/vendor-app.html`, `customer-app.html` and `admin-panel.html` as visual references. Start after its shared-component and affected screen prerequisites are DONE or READY_FOR_VERIFY under ADR-030; finish before Day 13–14 hardening/UAT. Update presentation patterns while preserving existing logic, navigation flows, functionality and active scope. Include manual visual/functional acceptance for each role. Reforecast remaining capacity for this added work rather than treating the original estimate as a new delivery commitment.
Critical path: native DB + secure auth → verified vendor/catalog/customer/entitlements → discovery/checkout → transactional delivery/ledger → subscription generation/POS/claims → reports/privacy/admin completion → active application completeness → RC/UAT.

One API/data owner serializes schema migrations, financial-state changes, OpenAPI and generated clients. Agree DTOs/error behavior before Flutter/admin work; mocks allow temporary parallel development, never gate completion. Admin auth/audit and media/KYC can proceed beside Flutter auth after API contracts stabilize. Address/discovery UI can proceed beside ledger foundations. Notification fan-out runs through the durable outbox; financial debits/stock changes occur atomically, not eventually. Assign explicit file ownership, merge daily, and smoke shared flows before dependent merges.

If a gate slips, use the reserved defect capacity and reforecast daily. Reduce work-in-progress before adding features. Do not compensate by removing authZ, integrity, module tests, backup evidence or business functionality without approval.

## 5. Remaining decisions and external prerequisites
Scope reductions SR-01–SR-06 are approved; do not ask again. Q-23 is resolved to CSV-only. Provider choices for maps Q-32, automated KYC Q-08, billing Q-03, BBPS Q-07, coupons Q-06, referrals Q-14, auto-import Q-21, saved payment methods Q-22, automated plan invoices/tax Q-24, reviews Q-26 and speech/OCR Q-28 are POST-DELIVERY and do not block G0–G6.

Q-04 was resolved by user approval on 2026-11-11 (ADR-029): approved PRD feature rows, no automatic trial/grace, preserved history/settlement/existing-order operations at expiry with new business blocked, and retained over-limit customers with restricted growth on downgrade. Implement Day-4 T-084 → T-103 → T-156 in dependency order; do not skip them for these settled policy questions. This supplies no implementation, manual PASS or G0/G1 gate evidence.

By Day 1 assign owners/deadlines for Q-02 host/backup targets, Q-09 SMS/DLT and retained WhatsApp delivery, Q-18 visibility behavior (retain A-04/RULE-13 baseline; not a Day-4 manual-assignment prerequisite), Q-13/Q-15/Q-16/Q-19 core order/subscription rules, Q-20 legal/retention, Q-30 support and Q-33 domains. Review approved assumptions before asking; do not invent unresolved policies. Lack of a real active provider still blocks production readiness; labeled local test simulation alone is not a live login pass.

Q-25 admin permissions were approved by the user on 2026-11-04 (ADR-026). T-150 may proceed locally against that policy when its task dependencies permit; production admin-domain selection remains Q-33. This decision does not supply task verification or module-gate evidence.

By Day 3 prove retained OTP/push configuration; by Day 4 prove manual KYC/plan administration, or record the affected gate at risk. Hosting/restore/signing/legal decisions must support the Day 10 release packet; Android Play requirements only. Production release T-179 requires separate approval and store/distribution readiness. T-185 begins only after Android production release: iOS toolchain/signing/builds, simulator/device tests, storage/APNs/deep-link/UPI/VoiceOver validation and store package. No iOS secrets, Apple account, build, test or TestFlight requirement blocks the Android handoff/release. Preserve iOS source/configuration now; report all unrun iOS checks as deferred.

## 6. Deferred task inventory

Q-15/Q-19 were resolved by user confirmation on 2026-11-16 (ADR-033): 22:00 IST
next-day generation, 21:00 IST customer change cutoff, and postpaid Khata on
delivery. These decisions unblock Day-8 T-072; scheduled generation, settings
and mobile flows remain their respective tasks, not policy-approval evidence.
T-104/T-108/T-120/T-121/T-123–T-125/T-127–T-130/T-157/T-159/T-160 are approved SR backlog. T-174 is removed by ADR-023. T-185 is the after-Android-release iOS phase. These IDs are retained for traceability, excluded from current scheduling and never counted as completed. Further scope changes require a new decision; these approvals do not waive authentication, authorization, money/data integrity, privacy, module tests or backup/restore.


## Phase 3 follow-up ? 2026-12-09

T-187 is an active stabilization follow-up to the Phase 1/2 audits, ahead of release acceptance. Work prioritizes production security/financial readiness, commerce dead ends, missing Vendor customer/order flows, event consumption and validation/metrics/consent fixes. Preserve T-186's pending visual/manual verification status. T-188 restores automatic KYC/paid plans alongside manual paths under ADR-038; provider/channel/KMS details are pending. Other SR backlog stays deferred. Neither task is complete; full root audit/checklist and screen records retain unresolved findings and NOT_RUN device/provider checks.

### Phase 3 legal content follow-up (T-189)
T-189 is TODO: user will supply approved Terms/Privacy content later. Public linked legal screens and an unpublished state are implemented; publication through existing CMS and current-version consent verification precede live signup/release acceptance. No placeholder publication or fake consent. T-188 provider/method is now Cashfree PAN + hosted DigiLocker; billing channel, KMS/configuration and actual sandbox acceptance remain pending.

### T-190 final regression / partner-video gate (2026-12-10)
Run final role, combined and Admin regression and document all outcomes in root FINAL_TESTING_REPORT.md before partner video. Latest per-suite automated results pass; full native/manual/provider acceptance remains separate. Video stays on HOLD while T-188 automatic integration/channel/KMS, T-189 approved legal publication and other critical live prerequisites remain unresolved. Do not reinterpret passing manual allotment as paid checkout success or test KYC as production encryption readiness.

### T-191 actual-screen recording handoff (2026-12-10)
The user requested actual recordings after regression and authorized the mobile retry. Native capture is now available: 33 Vendor chapters, 30 Customer chapters, separate phone-friendly portrait exports, the existing 23 Admin chapters, and a 17:17 ordered compilation with an actual-dashboard introduction. The root PDF contains 103 pages and 86 real screenshots. Final media decode, dummy relationship/order state, and all 892 tested application source hashes pass verification. Delivery is ready for user review with explicit coverage gaps; this is not full feature/release acceptance. Automatic KYC/payment, protected onboarding entry, fresh registration and exhaustive recurring/settlement/action branches are not all demonstrated. Preserve FLAG_SECURE and credential privacy. See FINAL_SOFTWARE_DOCUMENTATION.md, Screen_Sequence.md and walkthroughs/DELIVERABLES.json.

### T-192 Vendor-owned delivery-slot cutoffs (2026-12-12)
READY_FOR_VERIFY: separately editable same-day cutoff per Vendor delivery slot is implemented, retaining shared legacy fallback and recurring D-1 rules. Contract/schema, Vendor Settings, Customer/on-behalf checkout, boundary/isolation checks and updated testing APK are complete. The approved example Vendor configuration is saved with audit. See docs/07-testing/T192_SLOT_CUTOFF_VERIFICATION.md. ADR-041 is the accepted decision; physical-handset, TalkBack and manual acceptance remain pending.

### T-186 reference-inspired mobile enhancement (2026-12-13)
User-priority presentation follow-up: modernize Vendor and Customer dashboard,
category/service, search, status, empty-state and navigation visuals using the
supplied SupplyMate image as inspiration, retaining Supply Biz branding and all
existing behavior. Keep the existing visual/manual gate; supply a refreshed
testing APK after affected-layer checks. Admin and deferred feature scope are
unchanged.

READY_FOR_VERIFY: reference-inspired mobile updates implemented; 105 affected
mobile and 11 component tests, both analysis checks and normal/200% widget
review pass. New tunnel-connected universal debug APK built and verified on
13 December. Visual/device/manual acceptance remains pending; no DONE claim.

### T-186 compact layout audit: source-only review (2026-12-13)

Current user priority supersedes earlier APK handoffs: audit all existing mobile
roles and active Admin layouts; implement genuine card/action/spacing savings
with responsive and accessible fallbacks. Root COMPACT_UI_AUDIT.md lists every
reviewed entry, specific improvements and deliberate exclusions. **Do not build,
export or package any APK for this task.** Only source/static/host-widget review
is authorized; a later testing APK requires a separate user request after review.

READY_FOR_VERIFY: 100 active entries reviewed, 41 improved and 59 retained;
396 mobile and 14 component tests plus final alignment/accessibility checks
pass. Full per-screen decisions, intentional exclusions and source-only review
evidence are in COMPACT_UI_AUDIT.md. Existing APKs are unchanged; no new APK may
be produced until separately requested. Physical-device/manual PASS pending.

### T-186 icon-label wrapping follow-up (2026-12-13, source only)

READY_FOR_VERIFY: shorter Vendor shortcut/nav labels, measured Vendor/Customer
icon grids and aligned single-line navigation labels implemented. Keep full
original destination names in nav tooltips/accessibility; routes and actions
unchanged. 40 mobile and 25 component tests, mobile/UI-kit analysis and normal/
130%/200% widget/real-router review pass. See docs/07-testing/T186_ICON_LABELS.md.
No APK build/export/packaging/install; separate later user request required.


### T-186 compact form controls (2026-12-13, source only)

READY_FOR_VERIFY: apply the compact Record payment reference to 103 labeled
control declarations across Vendor/Customer forms through shared external
labels and compact input/dialog tokens. Keep validators, callbacks and
business behavior intact. 398 mobile and 32 component host tests and both
analyses pass. Evidence and inventory:
`docs/07-testing/T186_COMPACT_FORM_CONTROLS.md`. Existing APKs unchanged;
no APK generation until separately requested. Device/manual PASS pending.

### T-170 ARM64 debug packaging optimization (2026-12-13)

READY_FOR_VERIFY: explicit APK-build request handled after prior source-only
UI changes. Historical universal debug 206.47 MB -> ARM64 debug 93.81 MB ->
compact ARM64 debug 59.07 MB. Cached repeat build 7.64s; signature, native
payloads, debug flags and unchanged app/API source verified. No clean or
functional changes. Reusable command and limitations in
`docs/07-testing/T170_DEBUG_APK_OPTIMIZATION.md`. Device/manual PASS pending.
