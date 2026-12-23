# SRS — Software Requirements Specification

> Delivery baseline (2026-10-29): [ADR-023](../05-ai-development/DECISIONS.md#adr-023-15-day-delivery-baseline--accepted-2026-10-29) and [ROADMAP](../05-ai-development/ROADMAP.md) govern execution priority and testing cadence. SR-01–SR-06 are approved by the user on 2026-10-29; [SCOPE §9](../01-business/SCOPE.md#9-15-day-baseline-and-approved-scope-reductions) and [release applicability](../05-ai-development/DELIVERY_SCOPE.md) distinguish active, simplified and post-delivery requirements. This is a documentation-only replan; current source/contracts are reconciled by T-180–T-184.

| Field | Value |
|---|---|
| Status | Draft v0.1 |
| Owner | Business Analyst + Technical Architect |
| Last updated | 2026-10-29 |
| Related | [PRD](../01-business/PRD.md), [USER_STORIES](USER_STORIES.md), [SCREEN_SPECIFICATIONS](../03-ux/SCREEN_SPECIFICATIONS.md), [API_SPECIFICATION](../04-architecture/API_SPECIFICATION.md), [TEST_CASES](../07-testing/TEST_CASES.md) |

## 1. Purpose and Conventions
**Source of truth for functional (`FR-xxx`) and non-functional (`NFR-xxx`) requirements.** Business rules (`RULE-xx`) live in [USER_STORIES §2](USER_STORIES.md#2-business-rules). Screens are `S-COM-xx` (common), `S-V-xx` (vendor), `S-C-xx` (customer), `S-A-xx` (admin).

- "shall" = mandatory. Priority per [PRD §3](../01-business/PRD.md#3-priority-definitions).
- `TBD (Q-xx)` = blocked by an open question in [SCOPE §8](../01-business/SCOPE.md#8-open-questions).
- All money values are integer **paise**; quantities are integer packs (A-07).

## 2. Actors
| Actor | Description |
|---|---|
| Guest | Installed app, not logged in |
| Customer | Logged-in user with active role CUSTOMER |
| Vendor | Logged-in user with active role VENDOR (business owner) |
| Offline customer | Vendor-created customer record without app account (may later link) |
| Admin | Platform staff with an admin role (SUPER_ADMIN, OPS, SUPPORT, FINANCE — approved ADR-026/Q-25) |
| System | Scheduled jobs, notification dispatcher, KYC webhook handler |

## 3. Functional Requirements

### 3.1 Authentication, Roles, Session (F-01)
| ID | Requirement | Pri |
|---|---|---|
| FR-001 | The app shall accept an Indian mobile number (+91 fixed, 10 digits, first digit 6–9). | P0 |
| FR-002 | The system shall send a 6-digit OTP via SMS (default) or WhatsApp (user choice). | P0 |
| FR-003 | OTP shall expire in 5 min; resend enabled after 30 s; max 5 sends per number per hour; max 5 wrong attempts per OTP, then OTP invalidated. Android shall auto-read OTP (SMS Retriever); iOS one-time-code autofill is preserved design, with build/run/test acceptance only after Android release (ADR-025). | P0 |
| FR-004 | The OTP screen shall allow changing the mobile number (returns to S-COM-03, keeps input). | P0 |
| FR-005 | After first login the user shall choose a role (Customer / Vendor). A user may hold both roles and switch via Profile/More without re-login. The active role determines the navigation shell. | P0 |
| FR-006 | Sessions shall use short-lived access tokens (15 min) and rotating refresh tokens (30 days, single-use, reuse detection). Users can log out and log out of all devices. | P0 |
| FR-007 | The app shall use English only with externalized strings, INR formatting and IST dates; no language selection screen. | P0 |
| FR-008 | The user shall request account deletion in-app; system confirms by OTP, deactivates immediately and purges/anonymizes per retention policy (Q-20). Vendors with outstanding receivables are warned. | P0 |
| FR-009 | The user shall accept Terms and Privacy Policy (versioned) before account creation; consent with version & timestamp is stored. | P0 |

### 3.2 Vendor Onboarding & KYC (F-02)
| ID | Requirement | Pri |
|---|---|---|
| FR-010 | Vendor shall select one business category: Dairy/Milk Supplier, Water Supplier, Tiffin & Restaurant, Flower Supplier, Grocery Supplier, Fruit & Vegetable Supplier, Laundry Supplier, Others (A-15). Categories are admin-managed. | P0 |
| FR-011 | Vendor enters business name, optional validated GSTIN, address/city/state/pincode and shop latitude/longitude via numeric form or optional GPS coordinates; no interactive map, places or reverse-geocoding provider (SR-04). | P0 |
| FR-012 | Vendor shall upload a shop photo (JPG/PNG/PDF, ≤ 5 MB). Images are compressed client-side; PDFs uploaded as-is. Authenticated multipart upload persists validated files in configurable local server storage; authorized API reads enforce owner/tenant access (LOCAL_FILE_STORAGE, TC-503/508). | P0 |
| FR-013 | Vendor shall upload Aadhaar (front/back) and PAN images (JPG/PNG/PDF, ≤ 5 MB each). Uploaders must supply masked Aadhaar images (first 8 digits hidden, A-10); automated pre-persistence Aadhaar validation is excluded from T-020 (ADR-027); private local directory access is authorized and audited for admin review. | P0 |
| FR-014 | Vendor shall enter bank details: Account Holder Name, Bank Name, Account Number (9–18 digits, entered twice), IFSC (`^[A-Z]{4}0[A-Z0-9]{6}$`), and UPI ID (VPA, optional but required for customer UPI settlement, A-11). | P0 |
| FR-015 | KYC submission enters MANUAL_REVIEW (PENDING may be a transient submission state). Authorized admin reviews masked documents and bank details and approves VERIFIED or rejects REJECTED with reason, audit and notification. Record verification method MANUAL_REVIEW; automated PAN/penny-drop/Aadhaar checks remain NOT_RUN and deferred (SR-03); resubmission is allowed. | P0 |
| FR-016 | Onboarding progress shall be saved per step and resumable after app restart. | P0 |
| FR-017 | Unverified vendors shall be hidden from customer discovery (A-04) and see a status banner with next steps. | P0 |
| FR-018 | Vendor shall configure a service area as radius (1–20 km, default 3 km) from shop location and/or a list of pincodes. | P0 |

### 3.3 Vendor Dashboard (F-03)
| ID | Requirement | Pri |
|---|---|---|
| FR-020 | Header shall show vendor photo, shop name, city, and Verified badge (if VERIFIED). | P0 |
| FR-021 | Dashboard shall show, for selected date (default Today, IST): Today's Orders, Pending Orders, Completed Orders, Today's Sales (₹); and Total Earnings (lifetime recorded sales), Milk Stock (L, sum of active milk products' stock × pack size), Active Customers. | P0 |
| FR-022 | Quick actions: Add Product, Orders, Customers, Earnings (Payments), Reports, Quick Sale. | P0 |
| FR-023 | Vendor bottom navigation: Home · Orders · Products · Customers · More. | P0 |

### 3.4 Products & Stock (F-04)
| ID | Requirement | Pri |
|---|---|---|
| FR-030 | Vendor shall add a product: image, name (required), product type (Milk/Paneer/Curd/Ghee/Other — list per category, admin-managed), milk type (Cow/Buffalo/Toned/Double Toned/Full Cream/Other; milk only), unit (250 ml / 500 ml / 1 L / Other: value + unit ml/L/g/kg/pcs), selling price (required, > 0), subscription price (optional, ≤ selling price), stock quantity (packs, ≥ 0), minimum order quantity (≥ 1, default 1), description (≤ 500 chars), Active toggle. | P0 |
| FR-031 | Product list shall support search by name and filters All/Milk/Paneer/Curd/Other; each item shows image, name, price, stock, active status, Edit and Delete. | P0 |
| FR-032 | Vendor shall edit any product field; price changes apply to future orders only (RULE-15). | P0 |
| FR-033 | Delete shall be a soft delete with confirmation; blocked while active subscriptions reference the product (RULE-17). | P0 |
| FR-034 | Inactive products are hidden from customers and from new order/POS selection. | P0 |
| FR-035 | Stock shall decrement when an order is marked DELIVERED or a quick sale completes, and increment on reversal; vendor may adjust stock manually with reason. When stock crosses from above 10 packs to ≤ 10 packs, a Low Stock notification is sent once per crossing (BUSINESS+). The threshold is fixed at 10 packs for this delivery, with no vendor/admin configuration (Q-34 resolved by user, 2026-11-10). | P0 |
| FR-036 | One-time orders use selling price; subscription orders use subscription price if set, else selling price. MOQ is enforced on one-time orders and subscriptions. | P0 |

### 3.5 Vendor Orders (F-05)
| ID | Requirement | Pri |
|---|---|---|
| FR-040 | Order list with filters All/New/Accepted/Out for Delivery/Delivered/Cancelled (Cancelled includes Rejected), search by customer name or order number, sorted newest first, paginated. | P0 |
| FR-041 | Order details: customer (name, phone, address), items (product, price, qty, total), subtotal, delivery charge, discount, total, payment mode, payment status, status timeline, source (APP/SUBSCRIPTION/VENDOR). | P0 |
| FR-042 | Vendor shall accept a NEW order → ACCEPTED; customer notified. | P0 |
| FR-043 | Vendor shall reject a NEW order with a reason (Customer not available, Product out of stock, Area not serviceable, Customer requested to cancel, Other + text) → REJECTED; customer notified. | P0 |
| FR-044 | Status transitions shall follow §4.1; invalid transitions return `409 INVALID_STATE_TRANSITION`. | P0 |
| FR-045 | Vendor shall call the customer from order/delivery cards (OS dialer). | P0 |
| FR-046 | When Maximum Daily Orders or Daily Milk Capacity (FR-075) is reached for a date, new customer orders for that date are blocked with a clear message. | P1 |

### 3.6 Quick Sale / POS (F-06)
| ID | Requirement | Pri |
|---|---|---|
| FR-050 | Mode "Sale on POS": walk-in sale without customer. | P0 |
| FR-051 | Mode "Customer Sale": search and select a linked customer (name/mobile). | P0 |
| FR-052 | Vendor adds active products; per line: quantity (+/−), rate (prefilled selling price, editable), amount; delete line. Summary: total items, total amount. | P0 |
| FR-053 | Payment status Paid/Not Paid; method Cash/UPI/Other; Paid Amount (0–total); Balance = Total − Paid (auto). Walk-in sales require Paid = Total (RULE-11). For customer sales, a balance > 0 is posted to Khata. | P0 |
| FR-054 | "Complete Sale" creates a sale record, ledger entries and stock decrements atomically; works offline via outbox (NFR-007). | P0 |

### 3.7 Vendor Customers (F-07)
| ID | Requirement | Pri |
|---|---|---|
| FR-060 | Customer list: search by name/mobile; filters All/Active/Subscription/Inactive; card shows photo, name, mobile, address, status, total orders, subscription type, total purchase. | P0 |
| FR-061 | Vendor shall add/edit an offline customer: name (required), mobile (required, unique per vendor), email, address, preferred payment method. Create/reactivate must respect 50 active customers before any assignment (ADR-028), or the assigned cap (RULE-12); no additions/reactivations after assignment expiry until renewed. Downgrade preserves over-limit records and restricts growth rather than deleting/deactivating them. Assigned caps remain BASIC 100 / STANDARD 250 / BUSINESS 500 / PREMIUM 1000. | P0 |
| FR-062 | Customer detail: Call, Edit, Add Order; stats (total orders, total purchase, pending amount); subscription summary; info; tabs Order History / Current Subscription / Payments. | P0 |
| FR-063 | Vendor shall mark a customer Inactive (keeps history; excluded from limit count). | P1 |
| FR-064 | When a person registers as Customer with a mobile matching a vendor's offline customer, the system links them after the customer accepts a link prompt; the ledger becomes visible to the customer. | P0 |

### 3.8 Subscriptions (F-08, vendor side)
| ID | Requirement | Pri |
|---|---|---|
| FR-070 | Vendor shall create a subscription for an existing or new customer: product, quantity per day (packs), delivery days (Mon–Sun multi-select), start date (≥ tomorrow), optional end date, time slot, payment method (Cash/UPI/Wallet), payment status note. | P0 |
| FR-071 | Daily amount = qty × unit subscription price; Monthly amount (estimate) = daily amount × number of selected delivery days in the current calendar month (RULE-16). | P0 |
| FR-072 | Subscription status: `PENDING_APPROVAL → ACTIVE ⇄ PAUSED → CANCELLED` and `ACTIVE → COMPLETED` at end date. Pause may be open-ended or with a resume date. | P0 |
| FR-073 | Vendor shall edit quantity/days/slot; changes apply from the next ungenerated date. | P0 |
| FR-074 | System job shall, at 22:00 IST daily (A-05), generate orders for the next day for each ACTIVE subscription where the date is a delivery day, within start/end, not paused, not skipped, not a vendor holiday, and vendor delivery not paused (RULE-07). Generation is idempotent (one order per subscription per date). | P0 |
| FR-075 | Subscription settings: Auto-accept subscription orders (BUSINESS+), Delivery availability toggle with start/end time, Maximum daily orders, Daily milk capacity (L), Pause all subscriptions toggle, summary and subscription-customer list. | P0 |
| FR-076 | Customer-initiated subscriptions start as PENDING_APPROVAL; vendor accepts/rejects; auto-accepted if Auto-accept is on. | P0 |
| FR-077 | Customer or vendor may skip a single date before cutoff (A-05). Skips after generation cancel the generated order if still NEW/ACCEPTED (vendor only after cutoff). | P0 |

### 3.9 Delivery, Availability, Holidays (F-09)
| ID | Requirement | Pri |
|---|---|---|
| FR-080 | Delivery list for a selected date with tabs All/Pending (ACCEPTED)/Preparing/Out for Delivery/Delivered/Failed; card shows order no., slot, customer, address, products, qty, amount, Call. | P0 |
| FR-081 | Actions: Mark Preparing (optional), Start Delivery (→ OUT_FOR_DELIVERY), Mark Delivered (with payment collected? Yes/No + method + amount), Mark Failed (reason). Supported offline (NFR-007). | P0 |
| FR-082 | Today's Delivery Availability toggle; when off, no new one-time orders accepted for today. | P0 |
| FR-083 | Mark Holiday (date ≥ today, reason): suppresses subscription generation; already generated orders for that date are cancelled; affected customers notified. | P0 |
| FR-084 | Pause Delivery / Resume Delivery (open-ended) with the same effects as holidays for every day while paused. | P0 |
| FR-085 | Upcoming holidays list; vendor may delete a future holiday (subscriptions resume if before generation). | P0 |

### 3.10 Reports (F-10)
| ID | Requirement | Pri |
|---|---|---|
| FR-090 | Date range: Today/Weekly/Monthly/Custom (max 366 days). | P1 |
| FR-091 | Summary cards: Total Sales, Total Orders, Delivered, Cancelled, Total Milk Sold (L), Total Earnings (payments received), Pending Payments (Khata receivable), Active Customers. | P1 |
| FR-092 | Sales overview by day (by week if range > 62 days) is an accurate SQL-derived table. Chart polish/advanced visualization is deferred (SR-04). | P1 |
| FR-093 | Product-wise table: quantity sold, sales amount. | P1 |
| FR-094 | Generate a server-authorized CSV report for the selected range and share/download it; PDF is deferred. Preserve integer-paise calculations, IST dates, safe CSV text encoding and tenant access control (SR-04; Q-23 resolved). | P1 |
| FR-095 | FR-092–FR-094 gated to BUSINESS+; FR-091 available to all plans (proposed). | P1 |

### 3.11 Notifications (F-11)
| ID | Requirement | Pri |
|---|---|---|
| FR-100 | In-app notification center; vendor tabs All/Orders/Payments/Delivery/System; customer tabs All/Orders/Payments/System; each item shows title, body, relative timestamp, read state. | P0 |
| FR-101 | Push events — Vendor: New Order, Order Cancelled by customer, Subscription request, Payment claim, Low Stock, Plan expiring, KYC status. Customer: Order Accepted/Rejected, Out for Delivery, Delivered, Delivery Failed, Payment recorded, Subscription approved/renewed/paused by vendor, Vendor holiday, Offers are deferred (SR-05). | P0 |
| FR-102 | Mark read on open; Mark all read; Clear all. Retained 90 days. | P0 |
| FR-103 | Notification preferences per category (Orders, Payments, Delivery, System); transactional KYC/security cannot be disabled. | P1 |
| FR-104 | Tapping a notification deep-links to the target screen and switches active role if needed (with confirmation). | P0 |

### 3.12 Vendor Khata & Payments (F-12)
| ID | Requirement | Pri |
|---|---|---|
| FR-110 | Khata list tabs All/Receivable/Paid (settled); per customer: total debit, total paid, due; search. | P0 |
| FR-111 | System posts DEBIT on order DELIVERED and on customer quick sale; posts CREDIT on payment recorded/confirmed (RULE-10). | P0 |
| FR-112 | Vendor records a payment: customer, amount (> 0), method (Cash/UPI/Bank/Wallet), date, note → CREDIT. | P0 |
| FR-113 | "Add Customer Khata": opening balance entry for a new or existing customer (DEBIT or CREDIT, note required). | P0 |
| FR-114 | Payments screen: Total Receivable, This Month Received, recent payments (amount, time, method). "Settle to Bank": **TBD (Q-05)**, hidden in v1. | P0 |
| FR-115 | Vendor confirms or rejects customer payment claims (FR-253); confirmation posts CREDIT; rejection notifies customer with reason. | P0 |
| FR-116 | Ledger entries are immutable; corrections via reversal entries with reason; all changes audit-logged. | P0 |

### 3.13 Vendor SaaS Plans (F-13)
| ID | Requirement | Pri |
|---|---|---|
| FR-120 | Show admin-managed plan catalog, features/limits and current assigned plan with start/end dates and expiry/locked state. Support-assisted assignment replaces in-app purchase: no checkout, external payment link, receipt verification or invoice CTA (SR-03). | P1 |
| FR-121 | **POST-DELIVERY — SR-03**. Future requirement: Vendor purchases/renews/upgrades a plan through the billing channel decided in ADR-015 (Q-03); entitlement activated only after server-verified payment. | DEFERRED |
| FR-122 | Customer-limit enforcement (RULE-12). | P1 |
| FR-123 | Feature gating per [PRD §5](../01-business/PRD.md#5-plan-feature-gating), enforced server-side (`403 PLAN_FEATURE_LOCKED`). | P1 |
| FR-124 | Expiry reminders at 7, 3, 1 days and on expiry; no automatic grace. After expiry retain history, payment recording/claim decisions and completion/cancellation of existing orders under normal authorization/state rules. Block new orders, POS sales, subscriptions/generation and customer additions/reactivations until renewal; do not revert to the pre-assignment allowance (ADR-029, RULE-26). | P1 |
| FR-125 | No automatic free trial. The 50-active-customer allowance before any assignment is setup access, not a timed trial, paid-feature grant or discovery entitlement (ADR-028/ADR-029). | P1 |
| FR-126 | **POST-DELIVERY — SR-03**. Future requirement: Plan invoices (GST treatment TBD Q-24) downloadable by vendor. | DEFERRED |

### 3.14 Vendor Settings & Help (F-14)
| ID | Requirement | Pri |
|---|---|---|
| FR-130 | Settings menu: Profile, Business Information, KYC & Bank Details, Service Area, Delivery Settings, Notification Settings, Subscription Settings, Plan & Entitlements, Privacy Policy, Terms, Help & Support, Switch to Customer, Logout, Delete Account. ("Security / Change Password" removed — OTP-only.) | P1 |
| FR-131 | Editing verified fields (business name, PAN, bank, Aadhaar) sets KYC to PENDING for re-verification; customer discovery pauses until authorized approval (ADR-034; user confirmed 2026-11-19). | P1 |
| FR-132 | Vendor-controlled delivery settings: delivery charge (₹, initial 0), minimum order value (initial 0), time slots (default choices 7–8, 8–9, 9–10 AM), same-day enablement and cutoff (A-16; ADR-032). Same-day ordering is unavailable until enabled with a configured cutoff; server IST time applies. Unconfigured slots are not invented by checkout. No setting enables Add to Khata at checkout in this release. | P1 |
| FR-133 | Help Center: FAQs (admin CMS) by topic (Orders, Payments, Delivery, Account/KYC), Call Support (number Q-30), email. Tickets/chat deferred. | P1 |
| FR-134 | Legal pages (Terms, Privacy) rendered from CMS, versioned. | P0 |

### 3.15 Customer Home, Location, Search (F-15)
| ID | Requirement | Pri |
|---|---|---|
| FR-200 | Select location using manual address/city/pincode and validated latitude/longitude fields or optional device GPS. Permission denial leaves forms usable; no map/places/reverse-geocoding provider. Radius/pincode coverage remains server-enforced (SR-04). | P0 |
| FR-201 | Home shows location selector, notification bell/unread dot, search, admin-managed supply categories and today’s delivery statuses. Marketing banners and their CTA are deferred (SR-05). Unsupported categories may show unavailable text without transaction actions. | P0 |
| FR-202 | Search vendors and products by keyword within serviceable area; recent searches stored locally. | P0 |
| FR-203 | Customer bottom navigation per A-17 (Q-10). | P0 |

### 3.16 Discovery & Vendor Details (F-16, F-24)
| ID | Requirement | Pri |
|---|---|---|
| FR-210 | Vendor list includes only VERIFIED, non-suspended vendors with an effective active assigned plan serving the location; image/name/distance/badges/quick add, favorites and pagination remain. Favorites appear first in both sorts. Nearby sorts each group by distance ascending. Popular sorts each group by completed (DELIVERED) orders in the preceding 30 days descending, then distance ascending; use completion time, with zero for no qualifying orders and vendor ID as the final deterministic tie-breaker (ADR-031). Rating sort, ratings and review counts are absent (SR-05). | P0 |
| FR-211 | Vendor details show cover/name/distance/badges and Products, Subscription and About tabs (address/hours/delivery charge/holidays). Reviews/rating UI is absent (SR-05). | P0 |
| FR-212 | Product details: image, name, price, description, attributes, qty stepper (≥ MOQ), Add to Cart, Subscribe & Save. | P0 |
| FR-213 | **POST-DELIVERY — SR-05**. Future requirement: After a DELIVERED order, customer may rate the vendor 1–5 with optional text (≤ 500 chars); one review per order; vendor rating = average of published reviews. | DEFERRED |
| FR-214 | Customer may favorite/unfavorite vendors (heart icon) and see favorites first in lists. | P1 |

### 3.17 Cart, Checkout, Place Order (F-17)
| ID | Requirement | Pri |
|---|---|---|
| FR-220 | Cart holds items from one vendor (A-09); adding from another vendor prompts to replace. Cart persists locally. | P0 |
| FR-221 | Bill details show item total, vendor delivery charge and server-calculated total. Coupon entry/discount functionality is deferred; any compatibility discount field is zero for this release and cannot be supplied by the client (SR-02). | P0 |
| FR-222 | **POST-DELIVERY — SR-02**. Future requirement: Apply Coupon: TBD (Q-06); feature-flagged off until defined. | DEFERRED |
| FR-223 | Checkout: delivery address (saved/new), delivery date (today only when vendor enables same-day orders and configures a future cutoff, else from tomorrow; max +7 days), time slot (vendor slots), payment mode: Pay on Delivery (Cash/UPI) only for this release (ADR-032). Add to Khata is absent and rejected server-side for new checkout orders; existing dues and payment records remain accessible. "Place Order" creates NEW. | P0 |
| FR-224 | Place New Order screen: tabs Milk & Dairy / Water Can; One Time / Subscription toggle; product rows with qty steppers; date; time slot; Add to Cart (one-time) or continue to subscription setup. | P0 |
| FR-225 | Server validation at placement: vendor active & serving address, product active, qty ≥ MOQ and ≤ stock, date not holiday/paused, capacity (FR-046), price re-computed server-side; client shows specific errors. Idempotency-Key required. | P0 |

### 3.18 Customer Subscriptions (F-08, customer side)
| ID | Requirement | Pri |
|---|---|---|
| FR-230 | Subscription tab shows plans derived from vendor products: 1 L Daily, 500 ml Daily, 2 L Daily (computed monthly ₹ and per-day ₹), and Custom Plan (choose product, qty, days). "Most Popular" marker per vendor config. Features list: free delivery (if charge 0), pause or skip anytime, monthly billing, manage from app. | P0 |
| FR-231 | Start subscription: product, qty, days, start date (≥ tomorrow), slot, address, payment method → PENDING_APPROVAL (FR-076). | P0 |
| FR-232 | Manage: pause (range or open), resume, skip date, modify qty/days/slot (effective after cutoff), cancel (with confirmation). | P0 |
| FR-233 | Monthly statement per subscription: delivered days, qty, amount, paid, due (from ledger). | P1 |

### 3.19 My Orders & Tracking (F-18)
| ID | Requirement | Pri |
|---|---|---|
| FR-240 | My Orders tabs All/Ongoing/Delivered/Cancelled; card: order no., product icon, item summary, date, amount, status badge. | P0 |
| FR-241 | Order tracking: timeline Confirmed (ACCEPTED) → Packed (PREPARING) → Out for Delivery → Delivered; delivery address; vendor name & Call button. No live map (F-D3). Auto-refresh via push + pull-to-refresh. | P0 |
| FR-242 | Customer may cancel only while NEW, without a cancellation fee. After ACCEPTED or any other status cancellation is rejected (ADR-032; Q-16 resolved). Vendor rejection and holiday/pause cancellations follow their separate rules. | P0 |
| FR-243 | Reorder a past order (adds available items to cart at current prices). | P1 |

### 3.20 Customer Khata (F-19)
| ID | Requirement | Pri |
|---|---|---|
| FR-250 | Khata summary: Total Receivable, Total Payable, Net Balance; tabs All / Customers (personal contacts) / Vendors; each row shows balance and status (Receivable/Payable/Settled). | P0 |
| FR-251 | Vendor ledger (read-only, synced from vendor Khata): month selector, Total Payable, Total Paid, entries with date, product, amount, Pending/Paid. | P0 |
| FR-252 | Personal entries: add contact (name, optional mobile — manual or OS contact picker), entry "You gave"/"You got", amount, date, note; edit/delete own personal entries. | P0 |
| FR-253 | Settle Payment (vendor ledger): opens UPI intent to vendor VPA with amount (editable ≤ due) and note; on return user confirms "I've paid" → payment claim PENDING; fallback shows VPA + QR + copy (Android no-app fallback active; iOS validation after Android release, ADR-025); cash option records claim only. | P0 |

### 3.21 Money (F-20)
| ID | Requirement | Pri |
|---|---|---|
| FR-260 | **POST-DELIVERY — SR-01**. Future requirement: Month selector; overview Total Income, Total Expense, Net Saving. | DEFERRED |
| FR-261 | **POST-DELIVERY — SR-01**. Future requirement: Add/edit/delete income or expense: amount, category (Food, Transport, Home, Shopping, Bills, Others; Income: Salary, Business, Other), date, note. | DEFERRED |
| FR-262 | **POST-DELIVERY — SR-01**. Future requirement: Expense breakdown pie chart by category; recent transactions list. | DEFERRED |
| FR-263 | **POST-DELIVERY — SR-01**. Future requirement: Auto-import confirmed Supply Biz payments as expenses: TBD (Q-21). | DEFERRED |

### 3.22 Services & Bill Payments (F-21)
| ID | Requirement | Pri |
|---|---|---|
| FR-270 | Services directory shows enabled supply categories linking to vendor lists; unsupported categories may be labeled unavailable without payment or recognition actions. Bill-payment routes and promo banners are absent (SR-02/SR-05). | P1 |
| FR-271 | **POST-DELIVERY — SR-02**. Future requirement: Bill payment categories: Mobile Recharge, DTH, Electricity, Gas Cylinder, Water, Broadband, Landline, Insurance, Credit Card, Loan EMI, Municipal Tax, FASTag, Education Fees, Hospital, Recurring Bills — provider, payment rails and availability TBD (Q-07). Feature flag `bill_payments`. | DEFERRED |
| FR-272 | **POST-DELIVERY — SR-02**. Future requirement: Flow: choose biller → enter consumer number → fetch bill → pay → receipt & history. Details TBD with partner (Q-07). | DEFERRED |

### 3.23 Grocery Voice & Image Order (F-22)
| ID | Requirement | Pri |
|---|---|---|
| FR-280 | **POST-DELIVERY — SR-01**. Future requirement: Voice order: tap-and-speak (English), live transcript, stop/retry; microphone & speech permission requested in context. | DEFERRED |
| FR-281 | **POST-DELIVERY — SR-01**. Future requirement: Image to order: capture or pick photo of a list (printed/handwritten, Latin) → text extraction. | DEFERRED |
| FR-282 | **POST-DELIVERY — SR-01**. Future requirement: Parsed items (name + qty) matched against selected grocery vendor's catalog; list shows matched items with qty steppers, unmatched items flagged with "search" action; user can edit/remove. | DEFERRED |
| FR-283 | **POST-DELIVERY — SR-01**. Future requirement: "Add All to Cart" adds matched items (RULE-05 applies). Raw audio/images are not stored server-side (proposed; Q-28). | DEFERRED |

### 3.24 Profile & Account (F-23)
| ID | Requirement | Pri |
|---|---|---|
| FR-290 | Profile: photo, name, mobile (read-only), email; edit name/email/photo. | P1 |
| FR-291 | Addresses support list/add/edit/delete/default with label, house/flat, street/area, landmark, city/state/pincode and validated numeric lat/lng or optional device GPS. No interactive map/places provider; preserve serviceability checks and one-default invariant (SR-04). | P0 |
| FR-292 | **POST-DELIVERY — SR-02**. Future requirement: Payment Methods: TBD (Q-22); proposed: preferred method (Cash/UPI) + saved UPI ID for display only. | DEFERRED |
| FR-293 | **POST-DELIVERY — SR-02**. Future requirement: Invite & Earn: share referral link/code; reward rules TBD (Q-14); feature flag `referral`. | DEFERRED |
| FR-294 | **POST-DELIVERY — SR-01**. Future requirement: Reports & Insights: monthly spend by vendor/category, milk consumed (L) from orders and Money data. | DEFERRED |
| FR-295 | App Settings: notification preferences, switch role, clear cache, about, logout, delete account. | P1 |
| FR-296 | Help & Support: FAQs (CMS), call/email support. | P1 |
| FR-297 | About Supply Biz: version, licenses, legal links. | P1 |

### 3.25 Admin Panel (F-25)
| ID | Requirement | Pri |
|---|---|---|
| FR-400 | Admin login: email + password (≥ 12 chars) + mandatory TOTP 2FA; RBAC roles SUPER_ADMIN/OPS/SUPPORT/FINANCE with explicit default-deny permissions per AUTH_SECURITY §3.1 / ADR-026 (Q-25 resolved); session timeout 30 min idle. | P0 |
| FR-401 | Admin dashboard shows real vendor/KYC/customer counts, orders, recorded customer GMV and delivery success. Audited plan assignments are visible; automated plan revenue is unavailable until billing is implemented, never inferred from grants or synthetic purchases (SR-03). | P0 |
| FR-402 | Manual KYC queue lists PENDING/MANUAL_REVIEW cases with masked private documents, watermark/access audit, explicit provider checks NOT_RUN, approve/reject with reason, verificationMethod=MANUAL_REVIEW and notification (SR-03). | P0 |
| FR-403 | Vendor management: search, view, suspend/reinstate (suspended = hidden + cannot accept orders), assign badges, view plan. | P0 |
| FR-404 | Customer management: search, view, block/unblock. | P0 |
| FR-405 | Category management: create/edit, icon, order, enabled/coming soon, type (SUPPLY/BILL). | P0 |
| FR-406 | Admin manages plan catalog/limits/features and assigns or extends a vendor plan with valid dates, permission check, idempotency and required reason; assignment and effective entitlement changes are audited atomically. Existing/new business flows enforce server entitlements and limits. Apply ADR-029 expiry/no-trial policy and preserve over-limit customers on downgrade while restricting additions/reactivations and applying the new feature gates. Automated purchases, payment receipts and invoices remain deferred (SR-03). | P1 |
| FR-407 | **POST-DELIVERY — SR-05**. Future requirement: Banners (image, deep link, schedule, city) and coupons (Q-06). | DEFERRED |
| FR-408 | CMS manages English FAQs and versioned Terms/Privacy. Basic API-backed app config exposes min supported version and simple feature flags with audit; no Remote Config campaign/personalization or advanced experimentation work (SR-06). | P0 |
| FR-409 | **POST-DELIVERY — SR-05**. Future requirement: Broadcast push to segment (role, city, category) with schedule. | DEFERRED |
| FR-410 | **POST-DELIVERY — SR-05**. Future requirement: Review moderation: hide/restore reviews (policy Q-26). | DEFERRED |
| FR-411 | Audit log viewer (actor, action, entity, before/after, IP, time); read-only. | P0 |
| FR-412 | Data-subject requests: account deletion queue, data export (DPDP). | P0 |
| FR-413 | Export platform reports (CSV). | P1 |

## 3.26 Release applicability
Rows marked POST-DELIVERY are future backlog; their former priority and “shall” wording do not create an active acceptance gate. Mixed rows above have been rewritten to the approved reduced behavior. Do not introduce future adapters, navigation, permissions or feature stubs. [DELIVERY_SCOPE](../05-ai-development/DELIVERY_SCOPE.md) supplies the mapping.

## 4. State Machines

### 4.1 Order
```mermaid
stateDiagram-v2
    [*] --> NEW: customer places / subscription generated
    NEW --> ACCEPTED: vendor accepts / auto-accept
    NEW --> REJECTED: vendor rejects (reason)
    NEW --> CANCELLED: customer cancels / holiday / skip
    ACCEPTED --> PREPARING: vendor marks packed (optional)
    ACCEPTED --> OUT_FOR_DELIVERY: start delivery
    PREPARING --> OUT_FOR_DELIVERY: start delivery
    ACCEPTED --> CANCELLED: vendor cancels (holiday/skip, reason)
    OUT_FOR_DELIVERY --> DELIVERED: mark delivered
    OUT_FOR_DELIVERY --> FAILED: mark failed (reason)
    DELIVERED --> [*]
    REJECTED --> [*]
    CANCELLED --> [*]
    FAILED --> [*]
```
Quick sales are separate `sale` records (no state machine).

### 4.2 KYC
`NOT_SUBMITTED → PENDING → (API ok) VERIFIED | (API fail/mismatch) MANUAL_REVIEW → VERIFIED | REJECTED → (resubmit) PENDING`.

### 4.3 Payment claim
`PENDING → CONFIRMED (CREDIT posted) | REJECTED (reason)`.

## 5. Non-Functional Requirements
| ID | Category | Requirement |
|---|---|---|
| NFR-001 | Performance | Cold start to interactive ≤ 2.5 s p90 on reference Android (4 GB RAM, Android 10); iPhone target ≤ 1.5 s is post-Android-release validation (ADR-025) |
| NFR-002 | Performance | Scrolling/animations at 60 fps; janky frames < 1% on reference device |
| NFR-003 | Performance | API p95 ≤ 500 ms (reads) / ≤ 800 ms (writes) at target load |
| NFR-004 | Availability | API 99.5% monthly (proposed; SLA TBD) |
| NFR-005 | Scalability | Design target (assumption, Q-27): future scale ambition 10k vendors/1M customers/300k orders/day (Q-27), POST-DELIVERY under SR-06; current acceptance is measured representative load on the agreed single-host capacity, not a claim of that scale |
| NFR-006 | Reliability | Subscription generation completes for all vendors within 30 min, idempotent, with alerting on failure |
| NFR-007 | Offline | Cached read for dashboard, orders, deliveries, customers, Khata; vendor delivery status, payment record and quick sale queued offline and synced with idempotency |
| NFR-008 | Security | OWASP MASVS L1 baseline (L2 controls for KYC/financial data), OWASP ASVS L2 for API/admin, TLS 1.2+ |
| NFR-009 | Privacy | DPDP Act 2023 compliance; data in India; Aadhaar masking; PII minimization |
| NFR-010 | Accessibility | WCAG 2.1 AA equivalent; TalkBack labels now; VoiceOver after Android release; text scale up to 200% without loss; touch targets ≥ 48dp/44pt |
| NFR-011 | Localization | English; all strings externalized; Indian number grouping (₹1,20,000); IST display |
| NFR-012 | Compatibility | Android 7.0+ (API 24), iOS 13+ design preserved, validation after Android release (A-13, ADR-025); phones 320–480 dp width; portrait only |
| NFR-013 | Size | Android download ≤ 40 MB per ABI; iOS ≤ 60 MB target validated after Android release |
| NFR-014 | Battery | No continuous background location; background work only via OS-sanctioned schedulers |
| NFR-015 | Stability | Crash-free sessions ≥ 99.5%, ANR rate < 0.47% |
| NFR-016 | Observability | Structured redacted logs/request IDs, health checks, job/backlog/disk/backup alerts and existing basic crash reporting; custom metrics/traces/product analytics and exporter infrastructure deferred (SR-06) |
| NFR-017 | DR | Target RPO ≤ 15 min, RTO ≤ 4 h; verify paired DB/files restore and obtain hosting/backup target agreement under Q-02. SR-06 defers multi-zone automation, not backups, restore or agreed targets |
| NFR-018 | Maintainability | Per-task build/lint/smoke; module-completion integration/regression/E2E and risk-based business-rule coverage; no per-task percentage gate |
| NFR-019 | Network | Usable on 3G (≥ 400 kbps); image uploads compressed to ≤ 300 KB (KYC docs ≤ 1.5 MB after compression) |
| NFR-020 | Auditability | All ledger, KYC, plan and admin actions audit-logged, retained per Q-20 |

## 6. Traceability
FR → US → TC mapping lives in [USER_STORIES](USER_STORIES.md) (FR column) and [TEST_CASES](../07-testing/TEST_CASES.md) (FR/US columns). Tasks reference FR IDs in [TASKS](../05-ai-development/TASKS.md).

### Approved location-entry extension (2026-12-22, ADR-050 / T-207)

FR-011/FR-018/FR-200/FR-291 forms may populate city/state and approximate area
coordinates from a newly entered Indian pincode using the existing Android
Geocoder. Exact postal/country/locality matching, choice for ambiguity, no silent
replacement of existing precise values, timeout/cancellation and manual/GPS
fallback are required. This assists a draft; all existing validation, explicit
save/confirmation, account ownership and delivery eligibility rules remain.


### Registration and discovery update (2026-12-22)

T-211 / ADR-052: first business registration atomically assigns one calendar month of Basic once with SYSTEM audit. Same-city discovery no longer requires KYC or delivery coverage. Show truthful verification/coverage labels; disable orders/subscriptions outside coverage. Unverified vendors may receive orders/subscriptions subject to existing plan features and server delivery validation.
