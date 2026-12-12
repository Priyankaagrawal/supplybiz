# Final software walkthrough documentation

Actual running application recordings, 10 December 2026. Mobile capture resumed successfully on the supervised Android emulator. Existing application source and business logic were not changed for recording.

## Generated videos

| File | Chapters | Evidence |
|---|---|---|
| [walkthroughs/Vendor_Workflow.mp4](walkthroughs/Vendor_Workflow.mp4) | 33 | Actual UI interactions, dummy test accounts, burned English captions |
| [walkthroughs/Customer_Workflow.mp4](walkthroughs/Customer_Workflow.mp4) | 30 | Actual UI interactions, dummy test accounts, burned English captions |
| [walkthroughs/Admin_Workflow.mp4](walkthroughs/Admin_Workflow.mp4) | 23 | Actual UI interactions, dummy test accounts, burned English captions |
| [walkthroughs/Complete_Software_Walkthrough.mp4](walkthroughs/Complete_Software_Walkthrough.mp4) | Role compilation | Existing actual role footage; limitations below apply |

[Software_Flow_Document.pdf](Software_Flow_Document.pdf) contains the actual chapter screenshots and workflow explanations. [Screen_Sequence.md](Screen_Sequence.md) includes timestamps and the full source screen inventory.

Phone-friendly 720×1600 portrait versions: [Vendor_Mobile_Walkthrough.mp4](walkthroughs/Vendor_Mobile_Walkthrough.mp4) and [Customer_Mobile_Walkthrough.mp4](walkthroughs/Customer_Mobile_Walkthrough.mp4). They contain the same role chapters and privacy omissions as the landscape versions.

## Actual actions and preparation

The shared order demonstration includes Vendor acceptance/packing, Customer visibility of PREPARING and a separately created offline customer contact. See the timestamped chapters and persisted-state evidence.

Admin footage records manual KYC approval, BUSINESS plan assignment/activation and FAQ publication. Mobile footage records sign-in/private OTP verification, product creation, explicit Customer link acceptance, cart/bill review, cash-on-delivery order submission and profile save. Other screens are tours unless their chapter states a saved action. The same dummy relationship and order are used across roles.

Dummy accounts, onboarding business data, masked documents and an initial Vendor contact were prepared through the actual API before filming. A delivery slot was configured through the actual settings API between cart and bill review. These preparations are not represented as filmed UI entry. Local test OTP delivery is used; real SMS is not claimed. No real money is collected.

## Coverage limits

Fresh account creation, protected onboarding/KYC entry, automatic PAN/DigiLocker, paid plan checkout, recurring request/approval/generation, full fulfilment and payment settlement, and every modal/failure branch are not all demonstrated. Automatic KYC/paid checkout remain unimplemented; production KMS and approved legal/support content remain pending. This is an actual-screen walkthrough, not full release or feature-completion certification.

Do not share build/software-walkthrough/private, raw logs, browser state or private runtime configuration. Share only the listed final documents, MP4/SRT files, manifests and selected dummy screenshot assets.

## Architecture and business rules

### Platform overview

One Flutter application contains Vendor and Customer roles under a shared identity. Active-role routing and server permissions control access. NestJS/PostgreSQL/PostGIS persist business state; Next.js supplies the Admin panel.

### Vendor registration and verification

Mobile number plus current legal consent → private OTP verification → Supplier role → category → business information → already-masked KYC documents and bank details → manual review → authorized approval or rejection/resubmission. Native onboarding/KYC screens are capture-protected. Production KMS remains required; automatic PAN/DigiLocker is not implemented.

### Vendor plan and payment

An authorized Admin assigns/extends a dated SaaS plan and the server activates its entitlements. This real manual path needs no Cashfree key. Automatic paid checkout/payment/cancel/webhook activation is not implemented; no payment is collected in this recording. Vendor SaaS plans and Customer recurring-product subscriptions are separate.

### Vendor daily operations

Dashboard → products/prices/units/MOQ/active status → permitted stock adjustment → Customer creation/contact edits/status/activity → orders and on-behalf checkout → recurring subscriptions → deliveries/holidays/capacity → POS → Khata/payment claims → reports/CSV → notifications/settings/help/logout.

### Customer account and shopping

Shared sign-in/private OTP → Customer role → location/dashboard → owned profile/photo/email/addresses → explicit Vendor association → discovery/vendor catalogue/cart → server quote/address/date/slot → one-time order or recurring request → tracking/history → Khata/payment claims → notifications/services/help/logout.

### Vendor–Customer interaction

A Vendor contact is not the private Customer account. Matching phone numbers prompt explicit link acceptance; no phone-only history merge is allowed. Vendor contact edits must not overwrite the owned Customer profile/address book. Demonstrate the same linked order through Vendor transitions and Customer refresh. The native recording captures explicit linking, order submission and the shared order status. See the chapter evidence for the exact actions filmed.

### Recurring subscriptions

Customer requests may require Vendor approval. Real generation runs at 22:00 IST for the next day. Customer changes/cancellation obey 21:00 IST D-1 cutoff, with documented Vendor exceptions. Current MOQ applies to creation/quantity changes; compatible approval/resume retains an agreed historical quantity. Monthly amounts are estimates, not platform-held prepaid funds.

### Inventory, expiry and financial integrity

BASIC/STANDARD fulfil without stock tracking/mutations. BUSINESS/PREMIUM manage stock and enforce tracked availability; history survives tier changes. Expiry blocks new business while preserving allowed history/settlement/completion. Server-derived ownership/prices/limits remain authoritative; idempotency prevents duplicate writes.

### Payments and Khata

Customers pay Vendors directly. The platform records external receipts and claims. A pending claim does not reduce due; confirmation posts credit. Delivered goods post the corresponding debit. Ledger entries are immutable; orders, receipts, confirmed claims and paid POS contribute to owned history according to their actual meaning.

### Admin and supporting modules

Password plus authenticator, CSRF, permission checks, version checks and audit protect Admin operations. SUPER_ADMIN, OPS, FINANCE and SUPPORT differ. Modules include KYC, Vendor/Customer management, categories, plans, reports, CMS/legal, config, staff, privacy/retention and audit. The recording uses dummy SUPER_ADMIN; not every mutation or lower-role denial is filmed.

### Legal/provider/release limitations

Only the new test database has DEMONSTRATION ONLY legal fixtures. Actual application Terms/Privacy remain unpublished (T-189). Cashfree PAN/hosted DigiLocker and automatic paid-plan flows, production KMS, actual provider delivery and complete native/manual acceptance remain open. Existing SR deferrals/removals are not restored by this video request.

## Recording and verification

The test emulator uses an isolated AVD, hardware graphics with Vulkan disabled, and short native screenrecord segments. An idle Gradle daemon was stopped to reduce memory pressure; no user browser/IDE or normal API process was stopped. This improved stability does not prove the cause of the previous emulator disconnect.

Customer OTP navigation initially failed to advance; a clean app relaunch succeeded. Failed/private-entry takes are excluded from final edits. This observation is recorded as a follow-up reliability concern rather than a repaired application bug.

Each final movie is fully decoded by FFmpeg; hashes and chapter counts are saved in walkthroughs/DELIVERABLES.json. Representative encoded frames and actual screenshots are inspected. Prior regression evidence remains in FINAL_TESTING_REPORT.md; these recording checks do not substitute for production provider verification.

Reproduction tools and privacy steps: [tools/walkthrough/README.md](tools/walkthrough/README.md).
