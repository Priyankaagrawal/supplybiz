# SCREEN SPECIFICATIONS

> Active delivery: ADR-024/DELIVERY_SCOPE applies approved reductions. ADR-025 limits all mobile build/run/testing/signing/distribution to Android until after actual Android production release; iOS-specific columns/design below are preserved future reference for T-185, never current gate requirements.

> Delivery baseline (2026-10-29): [ADR-023](../05-ai-development/DECISIONS.md#adr-023-15-day-delivery-baseline--accepted-2026-10-29) and [ROADMAP](../05-ai-development/ROADMAP.md) govern execution priority and testing cadence. SR-01–SR-06 are approved by the user on 2026-10-29; [SCOPE §9](../01-business/SCOPE.md#9-15-day-baseline-and-approved-scope-reductions) and [release applicability](../05-ai-development/DELIVERY_SCOPE.md) distinguish active, simplified and post-delivery requirements. This is a documentation-only replan; current source/contracts are reconciled by T-180–T-184.

| Field | Value |
|---|---|
| Status | Draft v0.1 |
| Owner | UX Designer + Business Analyst |
| Last updated | 2026-10-29 |
| Related | [USER_FLOWS](USER_FLOWS.md), [UI_UX_GUIDELINES](UI_UX_GUIDELINES.md), [SRS](../02-requirements/SRS.md), `Wireframe.png` (customer screens 1–12) |

## 1. Purpose
Inventory of every screen with behaviour, validation and states. Visual tokens/components are in [UI_UX_GUIDELINES](UI_UX_GUIDELINES.md). Mockup references: **WF-n** = panel *n* of `Wireframe.png`; **DOC §x** = source document section.

## 2. Global State Patterns
Every data screen implements these states using shared components (`SbLoading`, `SbEmpty`, `SbError`, `SbOfflineBanner`).

| State | Behaviour |
|---|---|
| Loading (first) | Skeleton placeholders matching layout; no spinners for > 300 ms content |
| Loading (refresh) | Pull-to-refresh indicator; keep stale content visible |
| Empty | Illustration + one-line message + primary action (e.g., "Add your first product") |
| Error (recoverable) | Inline message + Retry; keep cached data if any |
| Offline | Top banner "You're offline — showing saved data (updated hh:mm)"; write actions either queued (vendor outbox list, NFR-007) or disabled with tooltip |
| Locked by plan | Content blurred/greyed + lock icon + "Available on BUSINESS plan" + Upgrade CTA |
| Permission denied | Rationale + "Open Settings" |
| Session expired | Silent refresh; if fails → logout to S-COM-03 with message |
| Validation | Inline under field on blur and on submit; first invalid field focused and announced |
| Destructive action | Confirmation dialog naming the object ("Delete Cow Milk 1 L?") |
| Success | Snackbar (4 s) ; critical successes (order placed, sale completed) use a success screen/sheet |

Lists: paginated (cursor, 20 per page), infinite scroll with footer loader, pull-to-refresh.

## 3. Screen Inventory

### 3.1 Common
| ID | Screen | FR | Notes |
|---|---|---|---|
| S-COM-01 | Splash | — | Checks config (force update), session, role; ≤ 1 s beyond native splash |
| S-COM-02 | Retired screen ID | FR-007 | English is the only supported locale; route first launch directly to auth/consent |
| S-COM-03 | Mobile number | FR-001, FR-009 | +91 fixed prefix; numeric keyboard; "Send OTP" + "Continue with WhatsApp"; consent checkbox with Terms/Privacy links; trust messages (Secure Registration • Quick & Easy Setup • Start Supplying Today) |
| S-COM-04 | OTP | FR-003, FR-004 | Single six-digit numeric field matching the HTML mockups (user visual correction, 2026-12-02), autofill; resend timer 30 s; "Change number"; errors: wrong OTP (remaining attempts), expired, too many requests (show wait time) |
| S-COM-05 | Role select | FR-005 | Two cards: "I want to buy" (Customer) / "I sell / supply" (Vendor) |
| S-COM-06 | Force update | FR-408 | Blocking; "Update" opens store |
| S-COM-07 | Maintenance / no service | — | Basic API-config driven message |
| S-COM-08 | Legal/FAQ webview | FR-134 | Rendered CMS markdown, not external browser |
| S-COM-09 | Notification permission pre-prompt | FR-101 | Shown after first meaningful action, not at launch |
| S-COM-10 | Account deletion | FR-008 | Consequences list, OTP confirmation |

### 3.2 Vendor
| ID | Screen | FR | Source |
|---|---|---|---|
| S-V-01 | Business category | FR-010 | DOC §3.1 step 3 |
| S-V-02 | Business information | FR-011, FR-012 | DOC §3.1 step 4 |
| S-V-03 | KYC & bank details | FR-013, FR-014 | DOC §3.1 step 5 |
| S-V-04 | Verification status | FR-015, FR-017 | Badges Not Verified/Pending/Verified/Rejected |
| S-V-05 | Dashboard | FR-020–FR-023 | DOC §3.2 |
| S-V-06 | Product list | FR-031, FR-034 | DOC §3.3 |
| S-V-07 | Add/Edit product | FR-030, FR-032, FR-035 | DOC §3.3 |
| S-V-08 | Order list | FR-040 | DOC §3.4 |
| S-V-09 | Order details | FR-041–FR-045 | DOC §3.4 |
| S-V-10 | Reject reason sheet | FR-043 | DOC §3.4 |
| S-V-11 | Quick Sale (POS) | FR-050–FR-054 | DOC §3.5 |
| S-V-12 | Customer list | FR-060 | DOC §3.6 |
| S-V-13 | Add/Edit customer | FR-061 | — |
| S-V-14 | Customer detail | FR-062, FR-063 | DOC §3.6 |
| S-V-15 | Create/Edit subscription | FR-070–FR-073 | DOC §3.7 |
| S-V-16 | Deliveries | FR-080, FR-081 | DOC §3.8 |
| S-V-17 | Reports | FR-090–FR-095 | DOC §3.9 |
| S-V-18 | Notifications | FR-100–FR-102 | DOC §3.10 |
| S-V-19 | More menu | — | DOC §3.13 (Staff hidden, Q-29) |
| S-V-20 | Settings | FR-130 | DOC §3.11 |
| S-V-21 | Subscription settings | FR-075 | DOC §3.11 |
| S-V-22 | Availability & holidays | FR-082–FR-085 | DOC §3.11 |
| S-V-23 | Khata list | FR-110 | DOC §3.12 |
| S-V-24 | Customer ledger detail | FR-110, FR-116 | — |
| S-V-25 | Record payment / opening balance sheet | FR-112, FR-113 | — |
| S-V-26 | Payments & collection (incl. claims) | FR-114, FR-115 | DOC §3.12 |
| S-V-27 | Plans | FR-120 | DOC §3.13 |
| S-V-28 | Assigned plan status & validity (checkout/invoices deferred SR-03) | FR-121, FR-124, FR-126 | — |
| S-V-29 | Help & FAQ | FR-133 | DOC §3.11 |
| S-V-30 | Service area | FR-018 | DOC §3.13 |
| S-V-31 | Delivery settings | FR-132 | — |
| S-V-32 | Notification settings | FR-103 | — |
| S-V-33 | Profile / business / KYC edit | FR-131 | — |
| S-V-34 | Sync queue (pending offline actions) | NFR-007 | — |
| S-V-35 | Stock adjustment sheet | FR-035 | — |

### 3.3 Customer
| ID | Screen | FR | Source |
|---|---|---|---|
| S-C-01 | Home | FR-200–FR-203 | WF-1, DOC §4.1 |
| S-C-02 | Location picker | FR-200 | — |
| S-C-03 | Search | FR-202 | — |
| S-C-04 | Services | FR-270 | DOC §4.4 |
| S-C-05 | Vendor list | FR-210, FR-214 | WF-2 |
| S-C-06 | Vendor details | FR-211 | WF-3, DOC §4.6 |
| S-C-07 | Vendor products | FR-211 | WF-4 |
| S-C-08 | Product details | FR-212 | WF-5 |
| S-C-09 | Subscription plans | FR-230 | WF-6 |
| S-C-10 | Subscription setup / custom | FR-231 | — |
| S-C-11 | Cart & checkout | FR-220–FR-223, FR-225 | WF-7 |
| S-C-12 | Place new order | FR-224 | WF-8, DOC §4.7 |
| S-C-13 | My orders | FR-240 | WF-9 |
| S-C-14 | Order tracking / details | FR-241–FR-243 | WF-10 (map removed) |
| S-C-15 | My subscriptions | FR-232 | — |
| S-C-16 | Subscription manage / statement | FR-232, FR-233 | — |
| S-C-17 | Khata | FR-250 | DOC §4.2 |
| S-C-18 | Vendor ledger | FR-251 | WF-11 |
| S-C-19 | Add personal entry / contact | FR-252 | — |
| S-C-20 | Settle payment sheet | FR-253 | WF-11 |
| S-C-21 | POST-DELIVERY (SR-01): Money | FR-260–FR-262 | DOC §4.3; absent from active navigation/routes |
| S-C-22 | POST-DELIVERY (SR-01): Add transaction | FR-261 | —; absent from active navigation/routes |
| S-C-23 | POST-DELIVERY (SR-02): Bill payments | FR-271 | DOC §4.8; absent from active navigation/routes |
| S-C-24 | POST-DELIVERY (SR-02): Bill pay flow | FR-272 | — (TBD Q-07); absent from active navigation/routes |
| S-C-25 | POST-DELIVERY (SR-01): Grocery voice/image order | FR-280–FR-283 | DOC §4.8; absent from active navigation/routes |
| S-C-26 | Notifications | FR-100–FR-102 | DOC §4.8 |
| S-C-27 | Profile | FR-290 | WF-12, DOC §4.5 |
| S-C-28 | Addresses | FR-291 | DOC §4.8 |
| S-C-29 | Add/Edit address | FR-291 | — |
| S-C-30 | POST-DELIVERY (SR-02): Payment methods | FR-292 | (Q-22); absent from active navigation/routes |
| S-C-31 | POST-DELIVERY (SR-02): Invite & earn | FR-293 | (Q-14); absent from active navigation/routes |
| S-C-32 | POST-DELIVERY (SR-01): Reports & insights | FR-294 | —; absent from active navigation/routes |
| S-C-33 | App settings | FR-295, FR-103 | — |
| S-C-34 | Help & support | FR-296 | — |
| S-C-35 | POST-DELIVERY (SR-05): Write review | FR-213 | —; absent from active navigation/routes |
| S-C-36 | Edit profile | FR-290 | — |
| S-C-37 | Favorites | FR-214 | — |
| S-C-38 | Link vendor account prompt | FR-064 | — |

### 3.4 Admin (web, desktop ≥ 1280 px; tablet ≥ 768 px read-only acceptable)
| ID | Screen | FR |
|---|---|---|
| S-A-01 | Login + TOTP (+ TOTP enrolment) | FR-400 |
| S-A-02 | Dashboard | FR-401 |
| S-A-03 | KYC queue | FR-402 |
| S-A-04 | KYC case detail | FR-402 |
| S-A-05 | Vendors list | FR-403 |
| S-A-06 | Vendor detail (profile, KYC, plan, badges, suspend) | FR-403 |
| S-A-07 | Customers list/detail | FR-404 |
| S-A-08 | Categories | FR-405 |
| S-A-09 | Plans | FR-406 |
| S-A-10 | Vendor plan assignments & audit (billing deferred SR-03) | FR-406 |
| S-A-11 | POST-DELIVERY (SR-05): Banners & coupons | FR-407; absent from active navigation/routes |
| S-A-12 | CMS (FAQ, legal) | FR-408 |
| S-A-13 | App config & feature flags | FR-408 |
| S-A-14 | POST-DELIVERY (SR-05): Broadcast notifications | FR-409; absent from active navigation/routes |
| S-A-15 | POST-DELIVERY (SR-05): Review moderation | FR-410; absent from active navigation/routes |
| S-A-16 | Audit log | FR-411 |
| S-A-17 | Admin users & roles | FR-400 |
| S-A-18 | Data-subject requests | FR-412 |
| S-A-19 | Reports export | FR-413 |

## 4. Detailed Specifications (key screens)

### S-COM-03 / S-COM-04 Login
| Element | Rule |
|---|---|
| Mobile field | `^[6-9]\d{9}$`; strips spaces; paste supported |
| Send OTP | Enabled when valid + consent checked; shows loader; errors: `RATE_LIMITED` → "Try again in mm:ss" |
| OTP boxes | Auto-advance, paste 6 digits, auto-submit on 6th digit |
| Accessibility | OTP field exposed as single text field to screen readers |

### S-V-02 Business information
| Field | Type | Validation |
|---|---|---|
| Shop/Business Name* | text | 2–80 chars |
| GST Number | text, uppercase | optional; `^\d{2}[A-Z]{5}\d{4}[A-Z][1-9A-Z]Z[0-9A-Z]$` |
| Address* | multiline | 5–200 chars |
| City* / State* | text / dropdown | required |
| Pincode* | numeric | `^[1-9]\d{5}$` |
| Shop location* | map pin | lat/lng required; "Use current location" |
| Shop photo | file | JPG/PNG/PDF ≤ 5 MB; preview; replace |
Stepper header shows step 2 of 4. Primary CTA "Save & Continue" (saves draft server-side).

### S-V-03 KYC & bank
Sections: Aadhaar (front/back upload; app shows mask guidance and applies auto-masking where detectable — manual masking tool fallback), PAN (upload + PAN number `^[A-Z]{5}\d{4}[A-Z]$`), Bank (holder name, IFSC validation and manual bank/branch fields, account no. + confirm, masked display after save), UPI ID (`^[\w.\-]{2,256}@[a-zA-Z]{2,64}$`). Security note: "Used only for verification". Screenshots blocked on this screen (Android FLAG_SECURE; iOS blur on app switcher). CTA "Submit for verification".

### S-V-05 Dashboard
Header (photo, shop name, location, Verified badge), date chip (Today ▾), 4 primary metric tiles (pastel backgrounds) in 2×2 grid, 3 secondary tiles, quick-action grid, KYC/plan banners when applicable. Tiles are tappable → filtered lists. States: offline cached; unverified banner; plan expired banner.

### S-V-07 Add/Edit product
Fields per FR-030. Unit chips: 250 ml / 500 ml / 1 L / Other (reveals value + unit dropdown). Price fields with ₹ prefix, numeric with 2 decimals. "Milk Type" visible only when type = Milk. Save disabled until valid. Edit mode shows Delete (RULE-17) and "Adjust stock".

T-225 (2026-12-28): keep the existing create/update Save action in a persistent
footer below the scrolling form fields and above the keyboard. Use the existing
short Save label when the resized content area is very short. Existing validity,
offline/busy/owner guards, payloads, Delete and stock adjustment remain unchanged.

### S-V-09 Order details
Sections: status stepper (New → Accepted → Out for Delivery → Delivered), customer card (Call), items table (Product, Price, Qty, Total), bill summary, payment method/status, source badge. Bottom actions by status: NEW → [Reject] [Accept]; ACCEPTED → [Mark Packed] [Start Delivery]; OUT_FOR_DELIVERY → [Failed] [Mark Delivered]. Mark Delivered opens sheet: "Payment collected?" Yes (method, amount, default = total) / No (added to Khata).

### S-V-11 Quick Sale
Segmented control: Sale on POS | Customer Sale (search field appears). Product picker (search, chips). Table rows: Product, Qty (−/+), Rate (editable), Amount, Delete. Footer: Total Items, Total Amount; Payment Status (Paid/Not Paid); Method (Cash/UPI/Other); Paid Amount; Balance (read-only). Validation RULE-11. CTA "Complete Sale" → success sheet with "New sale" / "Share receipt" (receipt share TBD).

T-080 uses an explicit Paid-in-full switch and exact decimal rate/paid fields.
Confirmed offline intent is labeled Pending sync, reserves provisional local stock
and freezes the saved key/body. Only server acknowledgement produces a receipt;
known rejections show review, uncertain sends retain identity and cannot be
discarded. New sale is explicit; sharing remains absent while TBD. The existing
encrypted store/native lease, shared Android worker and off-screen foreground
sync handle delivery and sale queues. Cached eligibility is rechecked by the
server; there is no local ledger posting, payment verification or funds transfer.

### S-V-15 Create subscription
Customer selector (search + "New"), product (with price), qty/day stepper + unit display, delivery days chips (Mon–Sun, "Daily" shortcut), start date, end date (optional), slot, payment method, status (edit mode: Active/Pause/Cancel). Live summary: Daily ₹, Monthly ₹ (estimate per RULE-16). Locked below STANDARD.

### S-V-16 Deliveries
Date selector (default today), status tabs with counts, cards sorted by slot then address. Card actions per status; Call. Pending-sync chip on cards modified offline. Empty: "No deliveries for this date".

### S-V-22 Availability & holidays
Toggle "Accepting deliveries today"; "Pause deliveries" (open-ended per FR-084, with explicit "Resume deliveries"); "Mark Holiday" (server IST date picker ≥ today, reason ≤ 100 chars) → confirm dialog shows affected order count; Upcoming holidays list with strictly future-only delete. T-077 uses the T-074 impact preview and rechecked server mutation count. A legacy finite pause end is displayed read-only; new pause/resume clears it. Turning accepting-today off retains existing orders/subscriptions. Resume/removal restores future eligibility without resurrecting cancelled orders. Expired-plan history/reducing controls remain; enabling/resume/removal needs the server canResume flag. Cached data is labeled and cannot authorize new writes; uncertain mutations retry the exact encrypted account-scoped saved request/key.

### S-V-23–S-V-26 Vendor Khata / payments (T-081)
More opens Customer Khata and Payments & collection. Account tabs are All,
positive Receivable and zero Paid/settled; advances remain visible in All. Each
row shows debit, credit, net payments and signed due/advance. Customer detail
has month paging and distinct opening/reversal entries; corrections retain originals.
Record-payment and opening sheets require an owned customer and exact positive
amount; opening note/reversal/rejection reason is mandatory. Payments accept a
received date and external method/note. Collections show value date, recorded IST
time, method and signed net receipt/correction; opening credits are not payments.
Claims explicitly say unverified customer statement and require Confirm or a
rejection reason. Archived history is read-only. New opening/reversal requires
active Khata; existing payment/claim expiry rules remain. Encrypted saved financial
requests retry the same key/body; cached data cannot authorize another write.
Settle to Bank, wallet balance and later payment-UPI-setting UI remain absent.

### S-C-01 Home (WF-1)
Header: logo, location selector, bell. Search bar. Category grid (8 tiles: Milk & Dairy, Water Can, Tiffin, Laundry, Grocery, Fruits & Veg, Food & Restaurant, More). Milk sub-grid (Cow Milk, Buffalo Milk, Toned Milk, Curd, Paneer, Ghee) as in WF-1. "Today's Delivery" list (product, vendor, slot, status chip) + View All. Empty: "No deliveries today — Order now".

### S-C-06 Vendor details (WF-3)
Cover, name, distance, approved badges and Products/Subscription/About tabs. No ratings/review counts, Rating sort, Reviews tab or review CTA. Product quantities/cart/subscription actions remain wired to real API state (SR-05).

### S-C-09 Subscription plans (WF-6)
Radio cards: 1 L Daily (₹/month, ₹/day, "Most Popular"), 500 ml Daily, 2 L Daily, Custom Plan. Feature list (Free delivery*, Pause or skip anytime, Monthly billing, Manage from app). CTA "Continue" → S-C-10. *Shown only if delivery charge = 0.

### S-C-11 Cart & checkout (WF-7)
Vendor name in title; item rows with steppers and line totals; Apply Coupon row (hidden while flag off); Bill details (Item total, Delivery charge or "₹0 (Free)", Total); address selector; date & vendor-configured slot; payment mode radio (Pay on delivery – Cash/UPI only; no Add to Khata, ADR-032). Today is available only when the vendor enables same-day orders and server IST time is before its configured cutoff. CTA "Place Order". Errors from FR-225 mapped to messages next to affected items. Customer cancellation is available only while NEW, without a fee (ADR-032).

### S-C-12 Place new order (WF-8)
Tabs One Time | Subscription; category tabs Milk & Dairy | Water Can; product rows with steppers + unit; Delivery Date (date field); Delivery Time chips (7–8 AM, 8–9 AM, 9–10 AM from vendor settings); CTA "Add to Cart".

### S-C-14 Order tracking (WF-10)
Order no., product, date, status chip; 4-step timeline Confirmed → Packed → Out for Delivery → Delivered (timestamps); vendor card with Call (replaces "Delivery partner" in WF-10); delivery address. Map omitted (F-D3). Cancel button when NEW; Rate button when DELIVERED.

T-051 active implementation: S-C-13 uses All/Ongoing/Delivered/Cancelled server
tabs, snapshot item summaries, paise/date/status cards and pagination. S-C-14
renders only persisted step timestamps (unreached steps have no invented times),
bill/address/vendor contact and rejection/cancellation/failure reasons. Rate is
absent under SR-05. NEW cancellation is confirmed as fee-free (ADR-032), with a
durable same-key retry after uncertain delivery. Pull refresh and trusted owned
foreground order notices refresh current detail/list; cached offline data is
labeled and cannot authorize actions. Past-order reorder reviews current prices
and unavailable items, confirms replacing another vendor's cart, respects the
checkout lock and writes the reviewed batch atomically to the local cart.

### S-C-18 Vendor ledger (WF-11)
Month selector; summary tiles Total Payable (red tint) / Total Paid (green tint); entries grouped by date (product, qty, amount, Pending/Paid). CTA "Settle Payment" → S-C-20 (amount default = payable, editable per RULE-18).

### S-C-25 Grocery voice/image — POST-DELIVERY (SR-01)
Future design reference only; no active route, navigation or speech/OCR permissions.
Top segmented: Search | Voice Order | Image to Order. Voice: large mic button, waveform, live transcript, English transcript. Image: camera/gallery. Detected Items list: name, matched product, qty stepper, remove; unmatched rows with "Find" action. CTA "Add All to Cart (n)".

## 5. Edge Cases Checklist
- [ ] Vendor suspended while customer on vendor page → order placement returns `VENDOR_UNAVAILABLE`.
- [ ] Price changed between cart and placement → server re-prices; app shows "Prices updated" and requires re-confirm.
- [ ] Order cancelled by customer while vendor viewing → action returns 409; UI refreshes.
- [ ] Role switch with pending vendor outbox → sync continues in background; switch allowed.
- [ ] Very long English strings → wrap to 2 lines, never truncate amounts.
- [ ] Device date/time wrong → server time used for cutoffs; app displays server-provided cutoff.
- [ ] Notification for other role → confirm role switch.

## 6. Open Questions
Q-10, Q-22, Q-35; CTA wording "Place Order" vs "Proceed to Pay"; receipt sharing for Quick Sale.

## 7. Approved simplified screens
- S-V-30, S-C-02 and S-C-29: manual address/pincode and numeric coordinate inputs, optional GPS fill, validation/error states; no interactive maps/places/autocomplete provider (SR-04).
- S-V-17: accurate summary and daily/product-wise tables with authorized CSV download/share. No PDF selector or chart-polish requirement (SR-04).
- S-V-27/S-V-28: catalog/current assignment, validity, limits and support-assisted change guidance; no checkout, purchase link or invoice button. S-A-09/S-A-10 assign/extend plans with permission checks, reason, dates and audit (SR-03).
- S-A-03/S-A-04 and S-V-04: manual-review queue/status, provider checks NOT_RUN, audited reviewer decision, rejection reason/resubmission, private document access. No automated-verification claim (SR-03).
- S-C-04: supply categories open discovery; unsupported categories may show unavailable text with no bill-payment action. S-C-27 profile hides Money, insights, saved payment methods and referral entries. S-C-11 has no coupon CTA (SR-01/SR-02).
- S-A-13/S-COM-06 use basic API config/min-version behavior; no advanced Remote Config campaigns (SR-06).
All unmarked retained screens remain active. POST-DELIVERY screens and their future detail sections are excluded from acceptance and navigation; no implementation stubs are required.


## T-193 UX amendment (user request, 2026-12-13; source only)

S-COM-03/04 use the existing Login introduction on both screens. OTP entry now
has six individually labeled boxes, focus movement, hardware/soft backspace and
complete-code paste; existing autofill/API/cooldown/verification remains. Verify
is primary; resend/change number/alternate login are text actions. Narrow widths
use two rows of three without reducing 48dp targets.

S-C-01 adds Your vendors from owned order history, deduplicated by vendor ID,
with vendor and latest relevant order links and explicit older-history paging.
Canceled/rejected/failed-only attempts are omitted. Errors/retry and role/account
scoping remain visible and safe. S-C-09/11/12 clarify the next step while retaining
all subscription/quote/payment/business validation and existing routes.

S-V-02/30/settings, S-C-02/29 and Vendor on-behalf order address entry reuse the
location bridge for optional address search and GPS. Candidate selection fills
coordinates; installed Maps can review them, and manual fields allow adjustment
before existing save/confirmation. No interactive embedded map or live tracking
is introduced. Errors explain permission denial, unavailable search/GPS or missing
map handlers. ADR-042 records this explicit extension of the simplified scope.

Both roles use padded selects and shared compact expanded-section styling.
Host evidence/manual device checklist: ../07-testing/T193_APPLICATION_UX.md.


## T-194 Customer ordering amendment (2026-12-13, source only)

The explicit Customer Order & Subscription Flow request replaces the previous
Products/Subscription/About button layout and separate plan-selection step.
S-C-06/09/10/12 now share two real tabs, **Order** and **Subscription**.
Switching retains each mounted draft. Vendor details (address, pricing/coverage
information, badges, photo and holidays) remain in an expandable section; product
detail, quantity bounds and the one-time server-quoted cart remain accessible.

Subscription shows each CUSTOM product once instead of repeated volume-plan
radios. Check products, change whole-pack quantities or remove them, then choose
one address, weekday set, date range, slot and payment preference. The review
summarizes all products/quantities and the shared delivery/payment details. Cash
remains available when optional settlement metadata is temporarily unavailable;
permission failures still fail closed. Product MOQ and exact rates come from the
server. Estimates are advisory; recurring billing remains postpaid.

Confirmation uses one atomic request with durable retry/idempotency protection.
On success, typed go navigation opens the saved subscription in the existing
Orders shell, preventing duplicate Navigator GlobalKeys. A committed save whose
list refresh fails remains identified as saved with recovery, rather than
inviting another creation. Schedule controls stay mounted through long/large-text
review so validation cannot disappear when scrolled out of view.

Home has a heart opening Favourite Vendors. Existing server-backed vendor hearts
mark/unmark favourites; list cards retain profile access and add a direct Order
action. There are no product favourites. Customer/Vendor subscription summaries
show all saved line quantities; existing Vendor approval and lifecycle actions
apply to the complete subscription. No unrelated Vendor UI is redesigned.


### S-C-01 reference design follow-up (T-195, 2026-12-13)

Customer Home adopts the user-provided peach/orange dashboard layout: white
brand/location/notification header, personalized welcome, search, rounded supply
category cards, an Explore Services banner, compact quick actions, Your vendors
and actual dated delivery statuses. Category availability remains server-owned.
Quick actions use Place Order, My Orders, Favorites and Addresses; the reference's
wallet/add-money/member/spend examples do not introduce unsupported features or
invent financial figures. Existing Customer shell navigation is retained.
Illustrations use local Flutter vector glyphs; no remote images or new packages.

Show Link vendor accounts only while request rows are waiting or an unresolved
saved accept/decline decision needs recovery. No empty-state expansion tile, or
loading/error-only link panel. Home retains account/role-safe lifecycle and pull
refresh so a new request can appear while the panel is unmounted. Existing
confirmation, consent, durable retry and pagination semantics remain.


### S-V-08/15 Vendor Orders and Subscriptions management (T-196, 2026-12-14)

Vendor Orders has two tabs, Orders and Subscriptions. They retain independent
search/filter/scroll state. Tab labels show refreshed totals; each section has
status filters with counts. Orders use server list totals under the current
search/date and existing server status groupings (including Pending and Cancelled).
Subscriptions use the complete paginated owned list. Unknown/failed order counts
are omitted with a refresh message; they do not disable existing order actions.

Subscriptions default to All and expose Pending approval, Active, Paused,
Cancelled, Rejected and Completed filters with counts. Creation remains available
under the existing plan permissions; in the embedded tab its action scrolls with
the list to preserve content space on narrow screens/large text. Settings,
deliveries, list pagination, details, edit/pause/resume/skip/cancel remain.

Canonical Vendor subscription details live at /vendor/orders/subscriptions/:id.
Legacy /vendor/subscriptions opens the subscription tab; legacy
/vendor/customers/subscriptions/:id redirects to canonical details. Notification
subscription links resolve to the Orders branch. Detail opens use typed go
navigation to avoid stacking a second keyed Vendor shell. Back returns to the
Subscriptions tab. Existing confirmation, rejection reason, role/plan/cutoff,
version, durable retry and Idempotency-Key rules are unchanged. Dialog text
controllers remain alive until the closing route transition finishes.


### Customer Expenses (T-197, 2026-12-14 / ADR-044)

Dashboard Expenses menu and Profile Expenses entry open /customer/orders/expenses
inside the existing Customer Orders branch. Customer bottom navigation is retained.
Month selector defaults to database IST month. Show full-month total expenses and
App orders / Subscriptions / Outside expenses breakdown, with upcoming amount
separate. Explain these are delivered purchase costs, not confirmed payment totals
or Khata balances. Source filters refine the list, not the full-month summary.

Expenses and Upcoming orders views stay separate. Upcoming lists existing
scheduled orders only, not future plan estimates. Delivered purchase cards open
existing order details; one subscription delivery is counted once. Outside entries
have amount, date, category and optional note, Edit expense and confirmed Delete.
Create/edit shows the saved entry's month and Outside expenses after success.

Keep forms mounted while scrolling at 200% text. A background refresh disables
Save without discarding typed fields; error/retry is shown inside the editor.
Pending writes persist exact body/key in encrypted account/environment/role scope;
retry never mints another key. Separate known-save feedback from list refresh
failure. Offline/stale/authorization states do not authorize new mutations. Use
existing components, 48dp targets and responsive phone/tablet layout; no new package.


### S-C-01 reference implementation (T-198 / ADR-045)

Follow the supplied image: brand/location/notifications header, peach greeting,
search/Favourite Vendors, eight illustrated categories, shopper promotion, four
pastel metrics, four shortcuts, compact deliveries and five Customer tabs. Use
Add Vendor and Add Subscription for the approved quick-action replacements and
Outside Expenses for the approved metric replacement. Payments labels the existing
Khata branch. All-time delivered/manual spend, monthly spend/manual spend and all
scheduled upcoming counts are owned server values; show unknown/stale states and
retry. Preserve unavailable categories, pending-only vendor linking and drawer access
to ordered vendors/settings. Normal mobile uses four columns (three deliveries);
narrow/200% layouts reflow, desktop is bounded/scrollable, targets remain >=48dp.
Artwork provenance, action destinations and manual acceptance are in the T-198 report.


### S-C-Expenses combined earnings and expenses (T-199 / ADR-046)

Title: Earnings & Expenses. Show selected-month Earnings, Expenses and Balance
cards, with Balance = earnings minus expenses; upcoming orders stay separate.
Keep app/subscription/manual expense breakdown and existing month/source filters.
The Entries view includes earnings and expenses together. Add entry/Edit entry
opens the existing form with an Expense/Earning toggle, amount, neutral Date,
category and optional note. Default to Expense; edits restore saved kind. Every
card shows a textual Earning (green) or Expense (orange) chip with a directional
icon, including app purchase cards. App rows stay read-only; manual entries retain
versioned edit/delete/retry. Preserve 48dp targets and 200% wrapping/scrolling.


### Shared compact spacing across screens (T-200 / ADR-047)

Apply shared screen/card/list/form spacing to Customer and Vendor dashboards,
orders/subscriptions, transactions/Khata, reports, profile/settings, forms and
remaining feature pages. Keep all data, actions, colors, navigation and state
handling; group related metadata and retain intrinsic heights. Admin shared panels,
tables, toolbar and dashboard metrics use the same density intent. Normal-width
layouts display more records; narrow/200% content wraps and scrolls as needed,
with readable unchanged text and >=48dp interactive targets. This request changes
presentation only. Physical-device/manual review remains required.


### Shared compact filter menus (T-201 / ADR-048)

Expenses View and Source share a single compact bar rather than wrapping chip
rows; dropdowns keep all selections/counts. Reuse this in Notifications category,
Deliveries status/counts, Sales product type and Help topic filters. Controller
callbacks, scope, reset rules, source/view independence and counts remain. Long
values/large text may reflow to a second row instead of clipping. Existing form
choices, weekdays, navigation and already-horizontal status strips stay intact.
<!-- T-202 subscription navigation clarification, 2026-12-15 -->
Customer subscription list/details share the Customer Orders navigator. Legacy
`/customer/subscriptions` redirects to `/customer/orders/subscriptions`; detail
URLs stay `/customer/orders/subscriptions/:id`. Detail status includes the API
effective date. An unfiltered empty Deliveries list explains existing next-day
generation at 22:00 IST on the previous day and checking the selected delivery and
effective dates. No calendar, approval, generation cutoff or billing change.

### T-203 city discovery and role navigation (ADR-049, 2026-12-21)

Discovery/Search/Favourites share city and vendor/product query inputs. Initialize
city from the selected saved/manual delivery location; changing city/query/sort
resets pagination. Clear city for all serviceable vendors. Explain delivery-area
eligibility and empty states. Mobile inputs stack; wider screens group related
fields. No remote city's results bypass a vendor's service area.

Customer bottom tabs supersede earlier labels: Home, Khatabook, Expenses, Services,
Profile. Orders remains in Home/menu/deep-link flows. Canonical Expenses is
/customer/expenses; old /customer/orders/expenses redirects. Its source-order
details stay in the Expenses navigator at /customer/expenses/orders/:id and Back
returns to Expenses. Original Orders/subscription routes remain supported.

Vendor Home shares the branded header, drawer/menu rows and rounded bottom-tab
style, retaining Vendor destinations and compact business identity. Shared compact
controls use content-sized buttons and 48dp targets; primary/frequent mutations
remain buttons. Selected view/history/edit/legal actions become underlined links
with original guards/disabled states and responsive reflow.

### T-204 reference-inspired Vendor presentation (2026-12-21)

Home, Plans, Payments, Notifications, Availability and Reports use compact white
sections, grouped status/actions and tighter typography/spacing inspired by the
user's six-screen HTML reference. Home quick actions precede secondary metrics;
trial/access, dashboard-metric and collection-basis explanations remain available
in Details. Long report values receive wider rows without changing formatting.
Pair month/date controls only at readable widths; narrow/large-text views stack.
All existing information, state guards, callbacks, validations, confirmation
flows, role-specific inbox content, routes and business/API behavior remain intact.
No disabled reference state or sample business value is hardcoded. See
T204_VENDOR_REFERENCE_UI.md for evidence and manual review.

### T-205 compact Search vendors presentation (2026-12-21)

Customer Search vendors uses compact inline Find/City labels, full-width Search,
secondary Choose location/Browse all links, a result count and compact vendor
cards with distance and View vendor. Existing recent searches, loading, retry,
empty and pagination states remain. Wide layouts pair fields; narrow/large-text
layouts stack. Accessible field labels, input limits and all existing callbacks
are retained. Shared discovery/favourites fields keep their default presentation.

### T-206 inline Vendor Details links (2026-12-21)

User approved the title with a right-aligned bold underlined Details link on the
same row. Shared presentation applies to Home Overview, Plans Support, Payments
Recorded collections, Availability delivery status, Notifications Push alerts,
and Reports Period/Export. Tapping opens a scrollable Details dialog with the
original information and localized Close action. Title text wraps at narrow
widths/200% scale, retaining the inline link and 48dp target. Security notices,
warnings, action guards, confirmations and all business actions stay visible and
unchanged. Home's Date expansion retains its existing form behavior.

### T-207 pincode-assisted location drafts (2026-12-22)

Vendor business registration/settings, Customer address editor and Choose
location share pincode autofill in LocationAssist. A newly entered valid Indian
six-digit pincode triggers one lookup after 650ms. The existing Android Geocoder
must return the exact postal code, IN country and a locality. A unique result
fills empty or previously autofilled city/state and coordinate fields. Coordinate
pairs are preserved together; existing precise/manual values are not silently
replaced. An explicit area selection can replace values; ambiguous results require
selection. Prefilled saved PINs trigger no automatic lookup; Fill from pincode
allows an explicit request. Multiple candidates have 48dp selection targets.

Show approximate-area guidance with Maps/GPS review. Keep forms editable after
lookup failure, with Retry/manual/GPS fallback. In-flight lookups disable form
save using the existing locating state. Ignore old PIN results and cancel on
leaving; keep the helper alive through form scrolling. Autofill changes only the
editable draft; existing Save/Use location actions and server coverage rules apply.

### T-208 app-wide reference presentation (2026-12-22)

Customer and Vendor app only; Admin excluded by explicit user answer. Shared theme
updates all 46 presentation sources: orange/white/cream palette, dark typography,
rounded bordered cards, white compact shortcut tiles, outlined icons/fields,
semantic status colors and rounded navigation. Existing routes/tabs remain.

Vendor Dashboard uses the existing identity/photo with matching water illustration
where applicable and a responsive summary of existing order/completed/pending/
sales metrics. Preserve date, updated time, all secondary exact metrics and taps.
Products puts its existing Add action in the reference banner, uses larger real
photos or matching water category illustrations, and compacts existing edit/stock/
delete controls. Search/filter/state guards are unchanged. Product Editor places
existing photo actions first, pairs supported fields when readable and uses
outlined field icons. Keep subscription price, stock adjustment, unit presets,
500-character description and 5MB image limit; do not introduce reference MRP or
alter activation, saving or deletion confirmations. Narrow/large-text layouts stack.

Customer Home retains its categories, figures and actions with shared brand
accents and matching water category art. Other pages inherit common header/card/
button/form/menu/status styling. T-206 Details dialogs and T-207 pincode helper
remain intact. Handoff: T208_APPLICATION_REFERENCE_DESIGN.md.


### Registration and discovery update (2026-12-22)

T-211 / ADR-052: Customer vendor Search/Discovery/Favorites cards show Verified or Unverified. Same-city out-of-area vendors remain visible; show the coverage warning at the bottom and disable Order/Subscription. Vendor/product details remain browsable, with cart/subscription creation disabled when not covered. All server coverage checks remain.

### S-V-08/09/20 Vendor Orders and My Profile reference (T-215, 2026-12-24)

Apply the supplied Vendor reference's brand header, orange section band, rounded
white surfaces, outlined icons, contact initials and compact figures to Orders,
order details and the existing business/settings hub (My Profile), including its
business/delivery editors. Retain both Orders/Subscriptions tabs and independent
state, every status/search/date filter and validation, exact counts, paging,
refresh/cached/error/retry states, creation/approval/rejection and detail actions.

The explicitly approved New Order shortcut opens existing customer selection;
all subsequent creation guards and steps remain. Profile uses owned account and
business data, uploaded media, actual KYC status and current-plan validity, with
all existing account/business/settings/legal/help/logout/deletion entries kept.
Do not invent reference sample values or add unsupported payout/camera workflows.
Maintain current bottom-tab routes/order and Customer-role UI. Labels and 48dp
targets remain; reflow large-text headers and use compact decorative elements to
avoid constrained-view overflow. Manual Android verification remains required.

### T-222 / ADR-053 onboarding revision
Keep existing mobile/OTP and role selection. Replace required category/business/KYC
sequence with one registration form, real ID/trial success, optional profile and
Skip to Dashboard. Dashboard completion card resumes missing photo/owner/bank
sections. KYC is a separate secure task. Trial/paid/KYC/profile badges are factual
and independent; expiry routes to existing plan flow. See ADR-053.

### T-224 Vendor Reports, Help and profile-menu references (2026-12-27)
Apply supplied orange/white wave headings, compact metric cards, grouped FAQs,
existing topic tiles, contact/legal cards and identity/menu presentation. Keep
actual amounts/business dates, advanced tables and CSV export/recovery. Reference
PDF/Excel, sample contacts/hours, payout activation and different bottom tabs are
not new functionality. Q-30 contacts remain unavailable. Preserve existing role
chooser, bank/KYC/profile/settings flows and all additional menu destinations.
Help restyling is Vendor-only; preserve Customer presentation and all routes.

### T-227 category dashboard banner management (2026-12-28)
Admin Categories exposes Dashboard banners for each supply category. Welcome and
Promotion cards show current previews, upload/description, enabled state and restore
approved default actions. Vendor Home uses its registered category's images while
keeping shop name/greeting live. Disabled promotion is hidden; failed image loading
uses existing local presentation. Customer screens and existing navigation remain
unchanged. See docs/04-architecture/CATEGORY_DASHBOARD_BANNERS.md.

### T-228 remaining-screen reference presentation (2026-12-29)
User approved all designs in build/design-previews-20261229/review.html after the
27-view audit. Apply the shared orange/white style to Vendor delivery/queue,
subscriptions/list/detail/editor/settings/approval, customer-order creation,
availability/plans/coverage/More/KYC/business/delivery forms; Customer Home Search,
location/addresses/editor/Help; shared profile/edit/settings/role/notifications/
About/legal/deletion. Existing fields, data, calculations, permissions, confirmations,
routes and workflows remain authoritative where mockup sample content differs.
Keep mobile-number/OTP screens unchanged. Preserve secure document handling and
all deletion safeguards. This is UI-only; no API/schema or business-rule change.
