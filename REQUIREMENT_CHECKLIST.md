# Supply Biz — original requirement checklist

> Latest status: see the [final regression record](#final-regression-status--10-december-2026) and [FINAL_TESTING_REPORT.md](FINAL_TESTING_REPORT.md). Earlier Phase 1/2/3 counts below are historical.

> Native recording follow-up (10 December 2026): actual Vendor/Customer OTP access, product creation, explicit account linking, quoted cash-on-delivery order, Vendor acceptance/packing and Customer PREPARING visibility, offline contact creation and Customer profile persistence were exercised against the isolated recording API/database. See [Screen_Sequence.md](Screen_Sequence.md) and [walkthroughs/verification.json](walkthroughs/verification.json). This adds evidence for those actions only; it does not promote mixed OG clauses or unimplemented automatic KYC/payment to fully verified status.





Analysis date: 9 December 2026. Source: [SupplyBiz_Milk_Vendor_Customer_App_Project_Document.docx](SupplyBiz_Milk_Vendor_Customer_App_Project_Document.docx), v1.0 October 2026. Related: [architecture](SOFTWARE_ARCHITECTURE.md), [audit findings](SOFTWARE_AUDIT_REPORT.md), [Vendor](VENDOR_WORKFLOW.md), [Customer](CUSTOMER_WORKFLOW.md).

## How to read this checklist

`OG-Pnnn` identifies the nth nonempty Word paragraph (including table cells), in document order. The extraction contains 304 paragraphs. Every bullet/feature clause, original platform/audience clause, plan row, stated flow, design/stack recommendation and KPI family is represented below; repeated summary flows intentionally remain separate traceability rows. Decorative titles, section headings, table labels and document-control metadata are not features. Plan pricing cells P184–187/P189–192/P194–197/P199–202 are consolidated in their BASIC/STANDARD/BUSINESS/PREMIUM rows respectively. Introductory prose which only restates these features is mapped through the summary rows and module sections.

Status is one of the five requested values. **Implemented is a source-trace judgment, not a blanket runtime/manual PASS. Phase 2 evidence is recorded separately below; it covers only the stated assertions.** Buggy is reserved for direct behavior/config contradiction. Partially Implemented identifies mixed clauses or unproven integrations. Not Implemented features can be explicitly approved Post-delivery; that is different from an active omission. Not Applicable is used for removed/superseded requirements, not to hide future work. Scope decisions are retained alongside the OG; this audit does not reapprove or implement them. Source references identify relevant implementation/evidence; each role workflow documents frontend → API → tables in more detail. AUD IDs refer to the findings report.

The read-only local DB check confirmed 65 model tables, 572 mapped scalar columns, 49 migrations and PostGIS. Constraint names/counts were inspected; this is not exhaustive proof of every trigger/type/index invariant. It also found unsafe ledger runtime privileges (AUD-02); therefore even an Implemented row must not be read as proof that local financial writes currently succeed. Similarly all source-covered KYC operations inherit the production blocker AUD-01. Deferred provider/device checks are not automatically classified Buggy merely because they were not run.

## Counts for primary OG clauses

| Classification | Rows |
|---|---:|
| Implemented | 120 |
| Partially Implemented | 54 |
| Not Implemented | 16 |
| Buggy | 5 |
| Not Applicable | 8 |
| Total primary OG rows | 203 |

These are overlapping original clauses, not weighted requirements or release-completion percentages. The expanded component rows and later-Admin supplement below are additional detail, excluded from these counts.

## 1. Product scope and goals — OG §§1–2

Primary evidence: [docs/01-business/PRD.md](docs/01-business/PRD.md).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P009 | Android / iOS Mobile Application | Partially Implemented | Android active; iOS deferred ADR-025 | Android implementation/build paths exist; iOS source preserved but execution deferred until Android release. |
| OG-P011 | 1. Vendor App (Milk Vendor / Seller)   2. Customer App (Buyer) | Implemented | Adapted ADR-002 | Single app has two role shells and a shared user identity, rather than two installed apps. |
| OG-P013 | Dairy / Milk Supplier (also supports Water, Grocery, Tiffin, etc.) | Partially Implemented | Active | Admin-managed categories/product types support expansion; operational non-dairy inventory depends on enabled category/vendor setup. |
| OG-P020 | Supply Biz (also referred as SupplyMate in some screens) is a two-sided mobile marketplace platform designed for local milk vendors and their customers. The Vendor App empowers dairy suppliers to manage registration, KYC, products, orders, daily/monthly subscriptions, deliveries, payments, ledger (Khata), and analytics. The Customer App allows end-users to discover nearby vendors, place one-time or subscription orders for milk & dairy products, manage addresses, track deliveries, maintain personal Khata, and access additional local services. | Partially Implemented | Active | Real core commerce/KYC/ledger/report paths; production KYC, Vendor detail and integrations have audit findings. Some original adjunct modules deferred. |
| OG-P021 | The platform starts with a strong focus on the Dairy / Milk Supplier vertical while supporting expansion into Water, Tiffin, Grocery, Flowers, Laundry and other local supply categories. | Partially Implemented | Active | Category framework exists; not evidence that every named supply vertical has a live vendor/fulfilled journey. |
| OG-P024 | Digitize the traditional milk-vendor business in India by providing a complete digital toolkit for vendors (orders, subscriptions, delivery, payments, stock, KYC) and a seamless ordering & subscription experience for households. | Partially Implemented | Active | Most core toolkit implemented; see AUD-01–05 and deferred original modules. |
| OG-P026 | Enable milk vendors to onboard quickly with mobile + OTP + KYC + bank details | Partially Implemented | Active | OTP, business/KYC/bank forms exist; WhatsApp unavailable and staging/production KYC blocked (AUD-01/07). |
| OG-P027 | Support both walk-in POS (Quick Sale) and customer-linked orders | Partially Implemented | Active | Walk-in and linked POS exist; ordinary Vendor Add Order on behalf is missing (AUD-03). |
| OG-P028 | Handle daily / monthly milk subscriptions with flexible delivery days and pause/holiday controls | Implemented | Active | Weekdays/date periods and pause/holiday controls exist through subscriptions/revisions/exceptions and worker generation. |
| OG-P029 | Provide real-time order, delivery and payment tracking | Partially Implemented | Active | Order statuses, ledger and inbox/push paths exist; no universal real-time socket/provider receipt guarantee; stock-alert integration missing. |
| OG-P030 | Offer Khata (ledger) management for credit sales common in local dairy businesses | Implemented | Active | Immutable vendor ledger, credit sales/dues, records and confirmation claims exist; local runtime grant blocker AUD-02 applies. |
| OG-P031 | Give vendors actionable reports & analytics on sales, stock and customers | Partially Implemented | Active | SQL summaries/daily/product/CSV exist; advanced charts/KPIs deferred and stock alerts incomplete. |
| OG-P032 | Offer customers a unified app for milk, water, tiffin, grocery and bill payments | Partially Implemented | Active supply; SR-02 bill payments deferred | One role-based app and supply directory exist; bill payments deferred and non-dairy service readiness not established. |

## 2. Registration, OTP and onboarding — OG §3.1

Primary evidence: [apps/mobile/lib/features/onboarding/onboarding_pages.dart](apps/mobile/lib/features/onboarding/onboarding_pages.dart).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P036 | Multi-step registration designed for quick and secure onboarding of local sellers. | Partially Implemented | Active | Resumable encrypted multi-step onboarding is connected; production KYC currently fails. |
| OG-P038 | Enter mobile number with +91 country code | Implemented | Active | Fixed +91 display and Indian mobile validation; OTP login creates/retrieves account. |
| OG-P039 | Send OTP / Continue with WhatsApp option | Partially Implemented | Active | Both actions present; SMS adapter exists, WhatsApp always unavailable. No live delivery verified (AUD-07). |
| OG-P040 | Security messaging: Secure Registration • Quick & Easy Setup • Start Supplying Today | Implemented | Active | Auth/onboarding pages contain trust/consent messaging; wording follows current approved presentation. |
| OG-P042 | 6-digit OTP entry | Implemented | Active | Six-digit field, validation and backend expiring single-use challenge. |
| OG-P043 | Resend OTP timer | Implemented | Active | Resend cooldown UI and server budget/lockout; mutable device time is not the server enforcement. |
| OG-P044 | Change mobile number option | Implemented | Active | Change-number returns to number entry without granting verification. |
| OG-P046 | Dairy / Milk Supplier (primary focus) | Implemented | Active | MILK is prioritized and enabled-category selection is backend-validated. |
| OG-P047 | Water Supplier, Tiffin & Restaurant, Flower Supplier | Partially Implemented | Active | Admin can configure these categories; only enabled SUPPLY rows enter onboarding, not all original names guaranteed active. |
| OG-P048 | Grocery Supplier, Fruit & Vegetable Supplier, Laundry Supplier, Others | Partially Implemented | Active | Generic enabled-category framework exists; category listing is not proof of complete vertical-specific operations. |
| OG-P050 | Shop / Business Name (required) | Implemented | Active | Trimmed required business name, 2–80 chars, persisted to vendor profile. |
| OG-P051 | GST Number (optional) | Implemented | Active | Optional GSTIN with format validation and nullable clearing. |
| OG-P052 | Address, City, State, Pincode | Implemented | Active | Address/city/state/pincode persisted, with required valid coordinates in actual implementation. |
| OG-P053 | Shop Photo upload (JPG/PNG/PDF, max 5 MB) | Implemented | Active | Owned SHOP_PHOTO upload, JPG/PNG/PDF, 5 MB maximum and content validation. |
| OG-P055 | Aadhaar Card upload + PAN Card upload | Partially Implemented | Active | Distinct owned Aadhaar front/back and PAN uploads exist; already-masked Aadhaar required; production submission blocked (AUD-01). |
| OG-P056 | Bank details: Account Holder Name, Bank Name, Account Number, IFSC Code | Buggy | Active | Account-confirmation and IFSC/PAN validation plus encryption exist, but saving KYC is impossible in staging/production (AUD-01). |
| OG-P057 | Security note: information used only for verification | Implemented | Active | Verification purpose text and restricted/masked responses; verification UPI is separate from published payment VPA. |
| OG-P058 | Status badges: Not Verified → Verified | Buggy | Active | Manual review/status persistence and Admin decision exist, but production mutation guard blocks verification (AUD-01). |

## 3. Vendor dashboard — OG §3.2

Primary evidence: [apps/api/src/modules/dashboard/vendor-dashboard.service.ts](apps/api/src/modules/dashboard/vendor-dashboard.service.ts).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P060 | Central command center showing real-time business health. | Partially Implemented | Active | SQL-backed current metrics/date reads exist; no general websocket transport or completed live acceptance claim. |
| OG-P061 | Profile Header: Vendor photo, Shop name (e.g. Rohit Milk Center), Location, Verified badge | Implemented | Active | Vendor photo/shop/city and manually verified badge derived from backend profile. |
| OG-P062 | Date Selector: Today / custom date for filtering metrics | Implemented | Active | Selected date and server IST business date are exposed; dashboard links preserve date where supported. |
| OG-P063 | Key Metrics Cards: Today’s Orders, Pending Orders, Completed Orders, Today’s Sales | Implemented | Active | Order/pending/completed counts and recorded sales from real order/POS sources. |
| OG-P064 | Secondary Metrics: Total Earnings, Milk Stock (Ltr), Active Customers | Implemented | Active | Lifetime recorded sales, measured milk stock and active-customer counts; sales are not received cash. |
| OG-P065 | Quick Actions: Add Milk Product, Orders, Customers, Earnings, Reports | Implemented | Active | Actual product/order/customer/report and related dashboard destinations; plan gates still apply. |
| OG-P066 | Bottom Navigation: Home / Orders / Products / Customers / More | Implemented | Active | Vendor stateful Home/Orders/Products/Customers/More shell. |

## 4. Products — OG §3.3

Primary evidence: [apps/api/src/modules/catalog/catalog.service.ts](apps/api/src/modules/catalog/catalog.service.ts).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P069 | Product image upload | Implemented | Active | Owned PRODUCT_IMAGE upload/read wired into editor. |
| OG-P070 | Product Name, Product Type (Milk / Paneer / Curd / Other) | Implemented | Active | Required name/type; category-maintained product-type options. |
| OG-P071 | Milk Type (Cow Milk, Buffalo, Toned, Full Cream etc.) | Implemented | Active | Milk requires milk type; non-milk cannot keep an inappropriate milk type. |
| OG-P072 | Unit / Quantity options: 250 ml, 500 ml, 1 Litre, Other | Implemented | Active | Numeric unit value/type supports standard and custom packs without hardcoding all quantities. |
| OG-P073 | Selling Price & Subscription Price | Implemented | Active | Selling/subscription prices persist as bounded paise; subscription price cannot exceed selling price. |
| OG-P074 | Stock Quantity & Minimum Order Quantity | Buggy | Active | Stock/MOQ fields and movements exist; stock entry gate makes new lower-tier commerce unusable (AUD-05); subscription MOQ gap AUD-10. |
| OG-P075 | Product Description + Active/Inactive toggle | Implemented | Active | Description and active/inactive state persist and affect selectable products. |
| OG-P077 | Search & category filters (All, Milk, Paneer, Curd, Other) | Implemented | Active | Search and backend/local product-type filters. |
| OG-P078 | Each product shows: image, name, price, stock, Active status, Edit & Delete actions | Implemented | Active | Image/name/price/stock/status/edit/delete controls exist; soft delete protects historical data and active references. |

## 5. Orders — OG §3.4

Primary evidence: [apps/api/src/modules/orders/orders.service.ts](apps/api/src/modules/orders/orders.service.ts).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P081 | Filters: All, New, Accepted, Out for Delivery, Delivered, Cancelled | Implemented | Active | Order filters cover requested statuses; additional preparing/rejected/failed semantics exist. |
| OG-P082 | Search by customer name or Order ID | Implemented | Active | Backend query matches order number or customer name in Vendor scope. |
| OG-P083 | Order card shows: Order ID, customer, address, items summary, amount, status badge | Partially Implemented | Active | List response contains order/status/amount/date/item summary; full customer name/address are detail data, not all OG card fields. |
| OG-P085 | Customer information with call button | Implemented | Active | Owned detail returns customer information and native call action. |
| OG-P086 | Order items table (Product, Price, Qty, Total) | Implemented | Active | Snapshot item name/unit/price/packs/line amount; not repriced when historical order is viewed. |
| OG-P087 | Subtotal, Delivery Charge, Total Amount | Implemented | Active | Subtotal/charge/discount/total displayed from authoritative snapshots. |
| OG-P088 | Payment Method & Payment Status | Implemented | Active | Payment mode/status persisted; separate ledger grant blocker affects completion, not existence of these fields. |
| OG-P089 | Order Status progress: New → Accepted → Out for Delivery → Delivered | Implemented | Active | Versioned state graph includes accepted/preparing/out/delivered and rejection/cancellation/failure. |
| OG-P090 | Actions: Reject Order (with reasons) / Accept Order | Implemented | Active | Owned accept/reject with reason validation and idempotent transition. |
| OG-P092 | Customer not available, Product out of stock, Area not serviceable, Customer requested to cancel, Other | Implemented | Active | Allowed rejection enums; OTHER requires bounded explanatory text. |

## 6. Quick Sale / POS — OG §3.5

Primary evidence: [apps/api/src/modules/sales/sales.service.ts](apps/api/src/modules/sales/sales.service.ts).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P094 | Instant walk-in or customer-linked sale without creating a full order flow. | Implemented | Active | Dedicated sales/items path bypasses ordinary order flow; stock and linked ledger effects transactional. |
| OG-P095 | Two modes: Sale on POS (Walk-in, no customer) / Customer Sale (search & select customer) | Implemented | Active | Walk-in anonymous or owned active customer selection. |
| OG-P096 | Select Products table: Product, Quantity (+/-), Rate, PCS, Amount, Delete | Implemented | Active | Product/packs/rate/amount/removal UI and server totals; exact vendor rate override is intentional. |
| OG-P097 | Total Items & Total Amount summary | Implemented | Active | Items/amount summary derives from line items. |
| OG-P098 | Payment Status: Paid / Not Paid | Implemented | Active | Paid/unpaid derived from paid versus total; anonymous walk-in must be fully paid. |
| OG-P099 | Payment Method: Cash / UPI / Other | Implemented | Active | Cash/UPI/Other external-payment recording, not provider collection. |
| OG-P100 | Paid Amount & Balance Amount fields | Implemented | Active | Paid/balance values validated server-side; paid cannot exceed total. |
| OG-P101 | Complete Sale button | Partially Implemented | Active | Completion endpoint and offline retry exist; local ledger grants and lower-tier stock gate block affected journeys (AUD-02/05). |

## 7. Vendor customers — OG §3.6

Primary evidence: [apps/mobile/lib/features/customers/customers_page.dart](apps/mobile/lib/features/customers/customers_page.dart).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P104 | Search by name or mobile number | Implemented | Active | Name/mobile search over complete fetched customer snapshots and backend query. |
| OG-P105 | Filters: All, Active, Subscription, Inactive | Implemented | Active | All/active/inactive/subscription membership filters; membership tables maintained by subscriptions. |
| OG-P106 | Each card: photo, name, mobile, address, status badge, Total Orders, Subscription type, Total Purchase | Partially Implemented | Active | Contact/address/status/initial avatar exist; actual customer photo/order/purchase/subscription-type card statistics missing. |
| OG-P108 | Contact actions: Call, Edit, Add Order | Partially Implemented | Active | Call and Edit work; Add Order explicitly disabled and Vendor placement endpoint absent (AUD-03). |
| OG-P109 | Stats: Total Orders, Total Purchase, Pending Amount | Not Implemented | Active | Customer detail aggregate order/purchase/pending fields are not returned/integrated (AUD-03). |
| OG-P110 | Subscription Details: Status, Products, Next Delivery, Subscription Amount | Partially Implemented | Active | Separate subscription modules exist, but required summary is not integrated into customer detail (AUD-03). |
| OG-P111 | Customer Information: Name, Mobile, Email, Address, Preferred Payment | Implemented | Active | Vendor-owned name/mobile/email/address/preferred external payment; linked phone immutable. |
| OG-P112 | Tabs: Order History / Current Subscription / Payments | Not Implemented | Active | Expansion headers exist but only render unavailability text; no working history/subscription/payment tabs (AUD-03). |

## 8. Recurring subscriptions — OG §3.7

Primary evidence: [apps/api/src/modules/subscriptions/subscriptions.service.ts](apps/api/src/modules/subscriptions/subscriptions.service.ts).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P114 | Core feature for recurring milk delivery – the heart of traditional dairy business digitization. | Implemented | Active | Persistent subscriptions/calendar revisions and durable daily generation implement recurring supply. |
| OG-P115 | Select existing customer or create New | Implemented | Active | Exactly one existing owned customer or inline new-customer input; atomic cap enforcement. |
| OG-P116 | Product selection with price | Implemented | Active | Owned selectable product and subscription-price fallback used in estimate/generation. |
| OG-P117 | Quantity Per Day + Unit (500 ml / 1 Litre) | Partially Implemented | Active | Integer pack quantity and product unit exist; no product-MOQ comparison for create/edit (AUD-10). |
| OG-P118 | Delivery Days multi-select (Mon–Sun) | Implemented | Active | Unique ISO weekdays persisted as mask and used by generation. |
| OG-P119 | Subscription Period: Start Date – End Date | Implemented | Active | Start/end date validation, future start and effective-dated amendments. |
| OG-P120 | Daily Amount & Monthly Amount (auto-calculated) | Implemented | Active | Exact daily/monthly schedule estimates; actual delivered statements separate from estimate. |
| OG-P121 | Payment Method (Cash / UPI / Wallet) & Payment Status | Partially Implemented | Adapted ADR-008/033 | Cash/UPI/Wallet external preference stored; postpaid Khata and delivery/payment status replace prepaid collection. No platform wallet. |
| OG-P122 | Subscription Status: Active / Pause / Cancel | Implemented | Active | Activation/approval, pause/resume/cancel states and retained revisions/exceptions. |
| OG-P123 | Create Subscription CTA | Implemented | Active | Vendor creation endpoint/CTA commits subscription/references/notices/generation scheduling. |

## 9. Delivery — OG §3.8

Primary evidence: [apps/mobile/lib/features/deliveries/deliveries_pages.dart](apps/mobile/lib/features/deliveries/deliveries_pages.dart).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P125 | Date selector for today’s deliveries | Implemented | Active | Date-controlled Vendor delivery API and page. |
| OG-P126 | Status tabs: All, Pending, Preparing, Out for Delivery, Delivered, Failed | Implemented | Active | All/pending/preparing/out/delivered/failed; pending corresponds to accepted orders. |
| OG-P127 | Each delivery card: Order ID, time slot, customer, address, product, qty, amount | Implemented | Active | Order snapshot, slot, customer/contact/address/items/amount in delivery detail cards. |
| OG-P128 | Actions: Start Delivery / Mark Delivered | Partially Implemented | Active | Start/deliver actions and server state logic exist; configured local ledger account blocks completion (AUD-02). |
| OG-P129 | Call customer button on every card | Implemented | Active | Native call intent with failure handling; not an in-app telephony service. |

## 10. Vendor reports — OG §3.9

Primary evidence: [apps/api/src/modules/reports/reports.service.ts](apps/api/src/modules/reports/reports.service.ts).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P131 | Date range: Today / Weekly / Monthly / Custom | Implemented | Active | Date range presets/custom, strict date validation and bounded span. |
| OG-P132 | Summary cards: Total Sales, Total Orders, Delivered Orders, Cancelled Orders, Total Milk Sold, Total Earnings, Pending Payments, Active Customers | Implemented | Active | SQL summary includes order/sale/quantity/receipt/dues/customer metrics with exact paise/IST handling. |
| OG-P133 | Sales Overview bar chart (daily) | Not Implemented | Post-delivery SR-04; table replacement active | Daily sales data exists as SQL-derived tables; original bar-chart polish deferred. |
| OG-P134 | Product-wise Sales table (Quantity Sold + Sales Amount) | Implemented | Active | Product-group quantities/amounts include delivered order lines and POS; advanced-tier gate. |
| OG-P135 | Download Report button | Implemented | Active | CSV create/status/download/share with expiring snapshot and authorization; no PDF required by current scope. |

## 11. Vendor notifications — OG §3.10

Primary evidence: [apps/api/src/modules/notifications/notifications.service.ts](apps/api/src/modules/notifications/notifications.service.ts).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P137 | Tabs: All, Orders, Payments, Delivery, System | Implemented | Active | Role inbox All/Orders/Payments/Delivery/System filtering and preferences. |
| OG-P138 | Notification types: New Order Received, Order Accepted, Order Cancelled, Out for Delivery, Delivery Completed, Payment Received, Subscription Renewal, Low Milk Stock | Partially Implemented | Active | Order/subscription/payment-claim/KYC/plan notices exist; STOCK_LOW lacks consumer, several templates lack producers, real push not established (AUD-04). |
| OG-P139 | Clear All + timestamp for each notification | Implemented | Active | Clear/read controls and persisted creation/read timestamps; 90-day inbox visibility. |

## 12. Help, settings and availability — OG §3.11

Primary evidence: [apps/mobile/lib/features/help/help_page.dart](apps/mobile/lib/features/help/help_page.dart).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P142 | Help Center, FAQs, Order Support, Payment Support, Delivery Support, Account/KYC | Implemented | Active | Published FAQ topics include order/payment/delivery/account/KYC; cached read-only help. |
| OG-P143 | Call Support, Chat Support, Raise Ticket | Partially Implemented | Retained contact blocked Q-30; chat/ticket removed | Call/email actions disabled pending verified contacts; chat/ticket deselected (AUD-08). |
| OG-P144 | My Support Tickets list with status (Open / Resolved / In Progress) | Not Applicable | Removed: ticketing | No ticket model/list/workflow; explicit stakeholder deselection, PRD F-D2. |
| OG-P146 | Profile, Business Information, KYC & Bank Details | Partially Implemented | Active | Profile/business/KYC/bank editing exists; staging/production KYC edits blocked (AUD-01). |
| OG-P147 | Delivery Settings, Notification Settings, Subscription Settings | Implemented | Active | Delivery configuration, operational-notification preferences and recurring controls wired. |
| OG-P148 | Payment Settings, Security, Change Password, Language | Partially Implemented | Mixed active / SR-02 / OTP-only English | Published Vendor UPI/session security implemented; saved payment-method module deferred, password/language superseded. |
| OG-P149 | Privacy Policy, Terms & Conditions, Help & Support, Logout | Implemented | Active | Legal CMS, FAQs and logout paths; support contact availability remains AUD-08. |
| OG-P151 | Auto Accept Daily Subscription Orders (toggle) | Implemented | Active | Saved auto-accept toggle with effective BUSINESS/PREMIUM server gating. |
| OG-P152 | Delivery Availability toggle + Start/End Time | Implemented | Active | Recurring availability/start/end controls; configured slots validated and used with settings. |
| OG-P153 | Maximum Daily Orders & Daily Milk Capacity | Implemented | Active | Daily count/milk-volume caps use exact conversion and generation/checkout enforcement. |
| OG-P154 | Pause Subscription toggle | Implemented | Active | Pause-all flag affects subscription calendar generation without deleting history. |
| OG-P155 | Current Subscription Summary + list of subscription customers | Implemented | Active | Summary and actual subscription-customer list via subscription-settings module, separate from unwired customer detail. |
| OG-P157 | Today’s Delivery Availability toggle | Implemented | Active | Today-acceptance/availability persisted; same-day cutoff must be configured. |
| OG-P158 | Mark Holiday (date + reason) | Implemented | Active | Holiday date/reason, impact and duplicate/past-date validation. |
| OG-P159 | Pause Delivery / Resume Delivery | Implemented | Active | Pause/resume update settings, suppress generation and cancel eligible pre-delivery orders; no resurrection. |
| OG-P160 | Upcoming Holidays list | Implemented | Active | Owned future holiday list/delete with date constraints. |

## 13. Khata and collection — OG §3.12

Primary evidence: [apps/api/src/modules/khata/vendor-khata.service.ts](apps/api/src/modules/khata/vendor-khata.service.ts).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P163 | Tabs: All / Receivable / Paid | Implemented | Active | Vendor Khata account filters for balances/receivables/paid state. |
| OG-P164 | Customer-wise balance: Total, Paid, Due amount | Implemented | Active | Customer debit/credit/paid/due from immutable ledger and protected balances. |
| OG-P165 | Add Customer Khata | Implemented | Active | Create vendor customer plus reasoned opening balance; not arbitrary editing of ledger totals. |
| OG-P167 | Total Receivable & This Month Received | Implemented | Active | Receivables and month collections derived from persisted financial sources. |
| OG-P168 | Collect via: UPI / Bank / Cash / Wallet | Partially Implemented | Adapted direct-payment model ADR-008 | External payment recording and separate published UPI settlement/claims; no platform wallet or bank transfer processing. |
| OG-P169 | Recent Payments list with amount & time | Implemented | Active | Actual collection/history records with amount/date/time; paid POS and claims are distinct sources. |
| OG-P170 | Settle to Bank button | Not Applicable | Removed/current N/A ADR-008; future Q-05 | Platform bank settlement is incompatible with active direct-payment model; no payout endpoint. |

## 14. More and SaaS plans — OG §3.13

Primary evidence: [apps/api/src/modules/plans/plan-policy.ts](apps/api/src/modules/plans/plan-policy.ts).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P173 | Customers, Orders, Products, Khata, Reports, Staff | Partially Implemented | Staff deselected; retained menus active | Customers/orders/products/Khata/reports available; Staff deliberately absent. |
| OG-P174 | Service Area, Subscription, Payments, Notifications, Settings, Help & Support | Implemented | Active | Service area, plans/recurring entries, payments, inbox, settings/help destinations exist; each retains feature/role gates. |
| OG-P175 | Optional: Delivery Boys management (Add Boy, Active/Inactive) | Not Applicable | Removed PRD F-D1 | No delivery-boy CRUD/role; optional feature explicitly deselected. |
| OG-P177 | Vendors pay a monthly/half-yearly/yearly plan to use the platform. Plans scale by customer limit and feature set. | Partially Implemented | Manual assignment active; automated purchase SR-03 | Catalog/durations/limits and assigned validity implemented; no in-app billing/payment/automatic plan activation. |
| OG-P183 | BASIC | Implemented | Active | BASIC catalog: ₹99 monthly / ₹499 six-month / ₹999 yearly, cap 100; policy fixed caps, Admin-editable catalog prices. |
| OG-P188 | STANDARD | Implemented | Active | STANDARD catalog: ₹199 / ₹999 / ₹1,499, cap 250; active recurring/delivery features. |
| OG-P193 | BUSINESS ★ | Implemented | Active | BUSINESS catalog: ₹299 / ₹1,499 / ₹1,999, cap 500; auto-accept/stock/advanced-report features; popular flag configurable. |
| OG-P198 | PREMIUM | Implemented | Active | PREMIUM catalog: ₹499 / ₹1,999 / ₹3,499, cap 1,000; no active wallet/settlement entitlement. |
| OG-P203 | Feature progression: Basic Order Management → Customer Subscription + Delivery Management → Auto-Accept + Stock + Advanced Reports → Wallet/Settlement + Priority Support + Complete Management. | Partially Implemented | Adapted ADR-029; wallet not active | Approved gates implemented in policy; stock alert missing, lower-tier stock dead end, wallet/priority-support/complete-management promises not delivered (AUD-04/05). |

## 15. Customer home — OG §4.1

Primary evidence: [apps/mobile/lib/features/home/home_page.dart](apps/mobile/lib/features/home/home_page.dart).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P205 | The Customer App (SupplyMate) is the buyer-facing application. It allows households to discover local vendors, place milk/water/tiffin/grocery orders, manage subscriptions, track deliveries, maintain personal Khata, and access utility services. | Partially Implemented | Active | Core discovery/cart/subscription/tracking/Khata exists; utility/recognition/extended vertical features deferred or configuration-dependent. |
| OG-P207 | Location selector (e.g. Bhopal) | Implemented | Active | Saved/manual location selection with validated coordinates and optional GPS; no automatic Bhopal fallback. |
| OG-P208 | Search bar for milk, water, grocery etc. | Implemented | Active | Search opens eligible Vendor/product discovery by name and current location. |
| OG-P209 | Hero banner: “Your Local Needs – One App” with Order Now CTA | Not Implemented | Post-delivery SR-05 marketing | Original promotional hero/marketing banner absent; active home has browse/search/delivery actions. |
| OG-P210 | Category grid: Milk & Dairy, Water Can, Tiffin, Laundry, Grocery, Fruits & Veg, Food & Restaurant, More | Partially Implemented | Active | Dynamic enabled/coming-soon supply-category grid; not every OG category operational or enabled. |
| OG-P211 | Today’s Delivery / Service list with status (Delivered / On the way / Scheduled) | Implemented | Active | Owned today-order delivery cards with persisted statuses and slot/items. |
| OG-P212 | Bottom Nav: Home / Khata / Money / Services / Profile | Partially Implemented | Money post-delivery SR-01 | Actual Home/Orders/Khata/Services/Profile shell; original Money destination intentionally absent. |

## 16. Customer Khata — OG §4.2

Primary evidence: [apps/api/src/modules/khata/khata-read.service.ts](apps/api/src/modules/khata/khata-read.service.ts).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P214 | Summary: Total Receivable, Total Payable, Net Balance | Implemented | Active | Receivable/payable/net computed from linked vendor balances and private personal entries. |
| OG-P215 | Tabs: All / Customers / Vendors | Implemented | Active | All/Customers/Vendors distinguishes personal contacts versus vendor accounts. |
| OG-P216 | List of vendors/customers with balance (Receivable / Payable / Settled) | Implemented | Active | Owned grouped balances classified receivable/payable/settled; foreign IDs denied. |
| OG-P217 | Add Entry button | Implemented | Active | Personal GAVE/TOOK entry CRUD is implemented; cannot directly alter Vendor ledger. |

## 17. Money tracker — OG §4.3

Primary evidence: [docs/05-ai-development/DELIVERY_SCOPE.md](docs/05-ai-development/DELIVERY_SCOPE.md).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P219 | Month selector | Not Implemented | Post-delivery SR-01 | No active Money tracker month view; Khata month selector is not this module. |
| OG-P220 | Overview: Total Income, Total Expense, Net Saving | Not Implemented | Post-delivery SR-01 | No income/expense/net-saving tracker implementation. |
| OG-P221 | Expense Breakdown pie chart (Food, Transport, Home, Shopping, Bills, Others) | Not Implemented | Post-delivery SR-01 | No expense-category pie chart; not supplied by Vendor sales reporting. |
| OG-P222 | Recent Transactions list | Not Implemented | Post-delivery SR-01 | No Money transaction feed; order/payment/Khata history is a separate implemented function. |

## 18. Services — OG §4.4

Primary evidence: [apps/mobile/lib/features/services/services_page.dart](apps/mobile/lib/features/services/services_page.dart).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P224 | Search services or vendors | Implemented | Active | Supply category directory links to text Vendor discovery/search. |
| OG-P225 | Service categories: Milk & Dairy, Water Can, Tiffin, Laundry, Grocery, Fruits & Veg, Food & Restaurant, Medicines, Flowers, Newspaper, Home Services, Electricity, Gas & Fuel, Mobile Recharge, DTH Recharge, More | Partially Implemented | Supply active; BBPS post-delivery SR-02 | Supply categories configurable; utility/recharge/bill transactions not implemented. A directory label is not a working service. |
| OG-P226 | Promotional banner for local services | Not Implemented | Post-delivery SR-05 | Promotional service banner system not implemented. |

## 19. Customer profile — OG §4.5

Primary evidence: [apps/mobile/lib/features/profile/profile_pages.dart](apps/mobile/lib/features/profile/profile_pages.dart).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P228 | User photo, name, mobile, email | Implemented | Active | Owned photo/name/mobile/email; name/email/photo edits, authenticated mobile read-only. |
| OG-P229 | Menu: My Orders, My Subscriptions, My Addresses, Payment Methods, My Khata Contacts, Reports & Insights, Notifications, Help & Support, Invite & Earn, App Settings, Language | Partially Implemented | Mixed SR-01/02 and English-only ADR-023 | Orders/subscriptions/addresses/Khata/notifications/help/settings present; payment-methods/insights/referrals deferred and language removed. |

## 20. Customer Vendor details and recurring offers — OG §4.6

Primary evidence: [apps/mobile/lib/features/discovery/vendor_page.dart](apps/mobile/lib/features/discovery/vendor_page.dart).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P231 | Vendor card: name, rating, distance, On-Time Delivery / Trusted badges | Partially Implemented | Ratings post-delivery SR-05 | Name/distance/favorite and server-managed badges exist; reviews/ratings removed. Trust wording is not automated certification. |
| OG-P232 | Tabs: Products / Subscription / Reviews | Partially Implemented | Reviews post-delivery SR-05 | Products/Subscription/About implemented; Reviews intentionally absent. |
| OG-P233 | Product list with Add to Cart | Implemented | Active | Selectable products add to single-Vendor cart and respect one-time quantity rules. |
| OG-P234 | Subscription plans: 1 Litre Daily, 500 ml Daily, 2 Litre Daily, Custom Plan | Implemented | Active | 500 ml/1 L/2 L options derived only where pack quantities are integral; Custom option, actual subscription pricing. |
| OG-P235 | Features: Free delivery, Pause or skip anytime, Monthly billing, Manage from app | Partially Implemented | Adapted ADR-032/033 | Pause/skip and statements implemented under cutoff; free delivery conditional, monthly totals estimates/postpaid, not unlimited promises. |
| OG-P236 | Start Subscription CTA | Implemented | Active | Customer subscription request endpoint/CTA; PENDING_APPROVAL or effective auto-accept, not a prepaid payment. |

## 21. My Orders / place order — OG §4.7

Primary evidence: [apps/api/src/modules/orders/orders.service.ts](apps/api/src/modules/orders/orders.service.ts).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P239 | Filters: All / Ongoing / Delivered / Cancelled | Implemented | Active | All/ongoing/delivered/cancelled customer list via owned account links. |
| OG-P240 | Order cards with product icons, vendor, date, amount, status | Partially Implemented | Active | Order/item/date/amount/status displayed; full Vendor information mainly in detail rather than every list-card field. |
| OG-P242 | Tabs: Milk & Dairy / Water Can | Partially Implemented | Active | Category-aware product flow supports configured vendor types; no guaranteed two-tab Milk/Water specialized experience. |
| OG-P243 | Select Water Type / Quantity | Partially Implemented | Active | Generic product/pack quantity selection exists; dedicated Water-type UI depends on configured category catalog. |
| OG-P244 | Delivery Frequency: One Time / Subscription | Implemented | Active | One-time route and distinct real recurring subscription entry; not one shared payment transaction. |
| OG-P245 | Select Date & Time slot | Implemented | Active | Owned address, server date ≤+7, same-day cutoff and Vendor-provided time slots. |
| OG-P246 | Add to Cart | Implemented | Active | Cart and quote/placement wired; authoritative price/stock/MOQ/minimum/capacity/service checks. |

## 22. Customer notifications, addresses, bills and grocery — OG §4.8

Primary evidence: [apps/mobile/lib/features/notifications/notifications_page.dart](apps/mobile/lib/features/notifications/notifications_page.dart).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P249 | Tabs: All / Orders / Payments / Offers | Partially Implemented | Offers post-delivery SR-05 | Operational All/Orders/Payments/System exists; Offers deferred. |
| OG-P250 | Types: Delivery on the way, Order delivered, Payment received, Upcoming Tiffin, Special Offer, Subscription renewed | Partially Implemented | Active | Order/delivery/payment-claim/subscription notices exist; no Offers/Tiffin automation or universal renewal producer, no live push acceptance. |
| OG-P252 | List of saved addresses (Home, Office, Parents Home) with Edit | Implemented | Active | Saved labels/addresses list, owner-only edit/default/delete. |
| OG-P253 | Add New address | Implemented | Active | Add address validates address/pincode/coordinates and default behavior. |
| OG-P255 | Categories: Mobile Recharge, DTH Recharge, Electricity Bill, Gas Cylinder, Water Bill, Broadband, Landline, Insurance, Credit Card, Loan EMI, Municipal Tax, FASTag, Education Fees, Hospital, Recurring Bills, More | Not Implemented | Post-delivery SR-02 | All listed bill/recharge categories lack active payment workflows; expanded category-by-category rows below. |
| OG-P257 | Search / Voice Order / Image to Order | Partially Implemented | Recognition post-delivery SR-01 | Catalog/text search exists; voice/image-to-order absent. |
| OG-P258 | Voice: Tap and speak grocery list (multi-language support) | Not Implemented | Post-delivery SR-01; English-only baseline | No active speech recognition or multi-language grocery input. |
| OG-P259 | Detected Items list with quantity adjusters | Not Implemented | Post-delivery SR-01 | No recognised/detected grocery-item confirmation workflow; ordinary cart steppers are different. |
| OG-P260 | Add All to Cart | Not Implemented | Post-delivery SR-01 | No recognition-result Add All flow; ordinary cart is implemented separately. |

## 23. OG critical-flow cross-check — §5

Primary evidence: [SOFTWARE_AUDIT_REPORT.md](SOFTWARE_AUDIT_REPORT.md).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P263 | Registration → OTP → Category → Business Info → KYC + Bank → Dashboard | Buggy | Active | Source onboarding is real; production KYC blocks the complete registration-to-approval flow (AUD-01). |
| OG-P264 | Add Product → Product List → Stock management | Buggy | Active | Catalog and movements exist; BASIC/STANDARD stock setup dead end (AUD-05). |
| OG-P265 | Receive Order → Accept / Reject → Start Delivery → Mark Delivered | Partially Implemented | Active | State flow exists; local financial privileges block delivery completion under configured connection (AUD-02). |
| OG-P266 | Create Subscription for customer → Auto daily orders | Implemented | Active | Vendor schedule creation plus durable worker generates recurring orders; separate worker required. |
| OG-P267 | Quick Sale (POS) for walk-in customers | Partially Implemented | Active | Real walk-in POS path; local financial grant blocker/lower-tier stock limitation remain. |
| OG-P268 | Mark Holiday / Pause Delivery → Auto-stop subscription orders | Implemented | Active | Holiday/pause cancel eligible orders and suppress generation; no financial history rewrite. |
| OG-P269 | View Reports → Download | Implemented | Active | SQL reports/CSV download/share, with active plan gates and accurate sources. |
| OG-P270 | Collect Payment → Settle to Bank | Not Applicable | Direct payments ADR-008 | Records/claims implemented, platform bank settlement not an active permitted flow. |
| OG-P272 | Home → Select Category (Milk) → Vendor List → Vendor Details → Add to Cart / Start Subscription | Implemented | Active | Location/category → eligible Vendor → details/product/cart or subscription request paths exist. |
| OG-P273 | Place One-time Order or Subscription | Implemented | Active | Actual one-time placement and recurring request/approval/data models, with normal gates. |
| OG-P274 | Track Today’s Delivery status on Home | Implemented | Active | Owned today delivery cards and order status timeline, not live driver GPS. |
| OG-P275 | View My Orders & Notifications | Implemented | Active | Owned orders and operational inbox; external push delivery remains configuration/provider dependent. |
| OG-P276 | Manage Addresses & Payment Methods | Partially Implemented | Payment methods post-delivery SR-02 | Address CRUD implemented; saved payment-method module deliberately deferred. |
| OG-P277 | Khata – track payable/receivable with vendors | Implemented | Active | Linked commercial dues plus private personal lending/borrowing summary/entries. |
| OG-P278 | Bill Payments & Grocery Voice/Image Order | Not Implemented | Post-delivery SR-01/02 | No BBPS or voice/image grocery transactions. |

## 24. Original design guidance — OG §6

Primary evidence: [docs/05-ai-development/T186_SCREEN_AUDIT.md](docs/05-ai-development/T186_SCREEN_AUDIT.md).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P280 | Primary Brand Color: Blue (#1E88E5 range) with Green accent for CTAs and success states | Not Applicable | Superseded visual reference T-186 | Original blue/green palette superseded by later user-approved current HTML/mockup coral/navy design direction. |
| OG-P281 | Header style: Gradient blue/green with milk bottle & cow illustrations | Not Applicable | Superseded visual reference T-186 | Original blue/green illustrated-header prescription superseded; current rounded gradient/header patterns applied. |
| OG-P282 | Cards: Soft rounded corners, light pastel background colors for metric tiles | Implemented | Active | Shared rounded cards/pastel metric panels exist; manual all-screen visual fidelity still pending. |
| OG-P283 | Status badges: Green (Active/Verified/Delivered), Orange (Pending/New), Red (Cancelled/Inactive) | Implemented | Active | Active/verified/delivered versus pending/cancelled status styles implemented through shared labels/badges. |
| OG-P284 | Bottom navigation consistent across both apps | Implemented | Active | Consistent shared navigation components, with different role destinations. |
| OG-P285 | Typography: Clean sans-serif, clear hierarchy for mobile readability | Implemented | Active | Bundled Manrope, explicit hierarchy and shared theme; does not certify every device alignment. |
| OG-P286 | Icons: Line + filled style, color-coded by function | Implemented | Active | Shared Material icon and colored action/status pattern; visual acceptance remains manual. |

## 25. Original suggested technology — OG §7

Primary evidence: [SOFTWARE_ARCHITECTURE.md](SOFTWARE_ARCHITECTURE.md).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P288 | Mobile: Flutter or React Native (cross-platform) | Implemented | Suggested choice resolved | Flutter/Dart chosen; React Native is an alternative, not a second required client. |
| OG-P289 | Backend: Node.js / NestJS or Laravel + PostgreSQL | Implemented | Suggested choice resolved | Node/NestJS + PostgreSQL/PostGIS + Prisma chosen, rather than Laravel. |
| OG-P290 | Real-time: Firebase Cloud Messaging / WebSockets for order & delivery updates | Partially Implemented | Active | FCM push/inbox/read refresh implemented; no general WebSockets/live delivery service; handset delivery not established. |
| OG-P291 | Payments: Razorpay / Cashfree (UPI, Cash, Wallet) | Not Applicable | ADR-008 / SR-03 | Razorpay/Cashfree collection is not active customer-payment model; direct UPI/cash and records, SaaS billing deferred. |
| OG-P292 | KYC: Aadhaar & PAN verification APIs (DigiLocker / third-party) | Not Implemented | Post-delivery SR-03 | No automated Aadhaar/PAN/DigiLocker/penny-drop integration; active manual review is separate. |
| OG-P293 | Maps & Delivery: Google Maps / MapmyIndia for address & routing | Not Implemented | Post-delivery SR-04 | No Google Maps/MapmyIndia address/routing integration; manual/GPS + PostGIS retained. |
| OG-P294 | Storage: AWS S3 / Cloudinary for product & document images | Not Applicable | ADR-023 local storage | S3/Cloudinary suggestion superseded by private persistent server filesystem. |
| OG-P295 | Analytics: Mixpanel / Firebase Analytics + custom reporting dashboard | Partially Implemented | Post-delivery SR-06 advanced analytics | Custom operational SQL reports/basic diagnostics exist; advanced Mixpanel/Firebase analytics deferred. |

## 26. Original success metrics — OG §8

Primary evidence: [apps/api/src/modules/dashboard/dashboard.service.ts](apps/api/src/modules/dashboard/dashboard.service.ts).

| OG reference | Original feature / clause | Classification | Current applicability | Actual implementation / gap |
|---|---|---|---|---|
| OG-P297 | Vendor: Number of active vendors, Average orders per vendor/day, Subscription conversion rate, Stock-out incidents, Plan upgrade rate | Partially Implemented | Advanced analytics SR-06 | Vendor/order/customer/plan counts and operational reports exist; conversion/stock-out/upgrade analytics not complete (AUD-11). |
| OG-P298 | Customer: DAU/MAU, Subscription retention, Order frequency, Khata usage, NPS / App rating | Partially Implemented | Advanced analytics/reviews SR-05/06 | Customer role/order/subscription/ledger records exist; DAU/MAU/retention/NPS/app-rating metric product not implemented. |
| OG-P299 | Platform: GMV, Take-rate, Delivery success rate, Payment settlement time | Partially Implemented | Mixed active and N/A ADR-008 | Delivered-order GMV component and separate POS-aware export exist; full dashboard GMV incomplete. Take-rate/platform settlement metrics inapplicable to direct-payment model (AUD-11). |

## 27. Expanded components of multi-feature OG clauses

These rows make the largest composite clauses explicit. Their parent OG paragraphs remain in the primary checklist above; no new scope is introduced.

| Parent clause | Individual feature | Classification | Applicability / evidence |
|---|---|---|---|
| P106/P109 | Customer photo in Vendor customer card | Not Implemented | Initials avatar exists; vendor_customers has no per-record photo field; registered profile photo is not integrated here. |
| P106/P109 | Customer total orders | Not Implemented | Required customer-detail/card aggregate integration absent, AUD-03. |
| P106/P109 | Customer total purchase | Not Implemented | Required aggregate not supplied by CustomerResponse, AUD-03. |
| P109 | Customer pending amount in customer detail | Not Implemented | Available separately in Khata, not integrated into this detail, AUD-03. |
| P110 | Next delivery and subscription amount in customer detail | Not Implemented | Separate recurring module does not satisfy required detail integration. |
| P112 | Customer detail Order History tab | Not Implemented | Unavailability text only. |
| P112 | Customer detail Current Subscription tab | Not Implemented | Unavailability text only. |
| P112 | Customer detail Payments tab | Not Implemented | Unavailability text only. |
| P138 | New order / accepted / cancelled | Implemented | Domain services enqueue operational notifications. |
| P138 | Out-for-delivery / delivery completed | Implemented | Transition events enqueue customer order updates. |
| P138 | Payment received notification coverage | Partially Implemented | Payment/claim notices exist; not every POS/delivery-collection path emits a distinct payment event. |
| P138 | Subscription renewal notification | Partially Implemented | Template exists; SaaS expiry reminders implemented, but that is not a complete household subscription-renewal producer. |
| P138 | Low milk stock notification | Buggy | STOCK_LOW event has no consumer; AUD-04. |
| P143 | Call/email support | Partially Implemented | Disabled until verified contacts, AUD-08/Q-30. |
| P143/P144 | Chat support | Not Applicable | Stakeholder-deselected PRD F-D2. |
| P143/P144 | Raise ticket / list / status | Not Applicable | Stakeholder-deselected PRD F-D2; no ticket system. |
| P148 | Payment settings for published Vendor VPA | Implemented | Separate payment publication/settlement options; verification UPI is not reused. |
| P148 | Security/session logout controls | Implemented | Server revocation and local wipe; Admin password/TOTP separate. |
| P148 | Change mobile password | Not Applicable | OTP-only authentication, ADR-007. |
| P148/P229 | Language selector | Not Applicable | English-only delivery, ADR-023. |
| P173/P175 | Staff / Delivery Boys management | Not Applicable | Stakeholder-deselected PRD F-D1. |
| P203 | Premium priority support workflow | Not Implemented | No distinct premium support channel/SLA enforcement found; Q-30 contact path also unavailable. |
| P203 | Premium complete-management label | Partially Implemented | Descriptive umbrella, not a separately testable completed feature; active modules and gaps enumerated here. |
| P229 | My Orders | Implemented | Owned order list/detail/tracking/reorder. |
| P229 | My Subscriptions | Implemented | Owned recurring list/detail/manage/statement. |
| P229 | My Addresses | Implemented | Address CRUD/default/location. |
| P229 | Payment Methods manager | Not Implemented | Post-delivery SR-02; external UPI/cash settlement is different. |
| P229 | My Khata Contacts | Implemented | Private personal contacts/entries plus linked Vendor Khata. |
| P229 | Customer Reports & Insights | Not Implemented | Post-delivery SR-01; Vendor reports are a different role feature. |
| P229 | Notifications | Implemented | Operational inbox/preference/read/clear; actual handset delivery unverified. |
| P229 | Help & Support | Partially Implemented | FAQs/legal implemented, contact actions unavailable. |
| P229 | Invite & Earn | Not Implemented | Post-delivery SR-02; no reward ledger/provider. |
| P229 | App Settings | Implemented | Profile/session/preferences/cache/legal/about paths. |
| P231/P232 | Rating / Reviews tab | Not Implemented | Post-delivery SR-05. |
| P231 | Distance / configured trust badges | Implemented | Server geo distance and Admin-maintained badges; not fabricated ratings. |
| P234 | 500 ml daily | Implemented | Derived only where integer packs permit; not universal product promise. |
| P234 | 1 L daily | Implemented | Same actual pack-based option derivation. |
| P234 | 2 L daily | Implemented | Same actual pack-based option derivation. |
| P234 | Custom recurring plan | Implemented | Quantity/weekdays/date/slot selection. |
| P235 | Free delivery | Partially Implemented | Conditional on actual Vendor charge, not guaranteed for every Vendor. |
| P235 | Pause/skip anytime | Partially Implemented | Controls exist but server cutoff applies; original unrestricted phrase superseded. |
| P235 | Monthly billing | Partially Implemented | Postpaid Khata/statements, not automated invoice/payment collection. |
| P250 | Delivery on the way / delivered | Implemented | Order transition notices. |
| P250 | Payment recorded/claim result | Implemented | Domain payment/claim notices; claim needs Vendor confirmation. |
| P250 | Upcoming Tiffin notification | Not Implemented | No dedicated Tiffin scheduler/producer established. |
| P250 | Special Offer notification | Not Implemented | Post-delivery SR-05 marketing. |
| P250 | Household subscription-renewed notice | Partially Implemented | Template alone is not producer coverage; do not substitute SaaS expiry reminder evidence. |

### Every original Bill Payments category — OG-P255

| Category | Classification | Applicability / actual implementation |
|---|---|---|
| Mobile Recharge | Not Implemented | Post-delivery SR-02; no active bill-provider/payment workflow. |
| DTH Recharge | Not Implemented | Post-delivery SR-02; no active bill-provider/payment workflow. |
| Electricity Bill | Not Implemented | Post-delivery SR-02; no active bill-provider/payment workflow. |
| Gas Cylinder | Not Implemented | Post-delivery SR-02; no active bill-provider/payment workflow. |
| Water Bill | Not Implemented | Post-delivery SR-02; no active bill-provider/payment workflow. |
| Broadband | Not Implemented | Post-delivery SR-02; no active bill-provider/payment workflow. |
| Landline | Not Implemented | Post-delivery SR-02; no active bill-provider/payment workflow. |
| Insurance | Not Implemented | Post-delivery SR-02; no active bill-provider/payment workflow. |
| Credit Card | Not Implemented | Post-delivery SR-02; no active bill-provider/payment workflow. |
| Loan EMI | Not Implemented | Post-delivery SR-02; no active bill-provider/payment workflow. |
| Municipal Tax | Not Implemented | Post-delivery SR-02; no active bill-provider/payment workflow. |
| FASTag | Not Implemented | Post-delivery SR-02; no active bill-provider/payment workflow. |
| Education Fees | Not Implemented | Post-delivery SR-02; no active bill-provider/payment workflow. |
| Hospital | Not Implemented | Post-delivery SR-02; no active bill-provider/payment workflow. |
| Recurring Bills | Not Implemented | Post-delivery SR-02; no active bill-provider/payment workflow. |
| More bill categories | Not Implemented | Post-delivery SR-02; no active bill-provider/payment workflow. |

### Every broad original supply/services category — OG-P047/P048/P210/P225

| Category | Classification | Actual coverage / limitation |
|---|---|---|
| Milk & Dairy | Implemented | Core product/discovery/order/subscription backend exists; audit blockers still apply. |
| Water Can | Partially Implemented | Category/product framework can support it; dedicated water-specific UI/journey not fully established. |
| Tiffin / Restaurant / Food | Partially Implemented | Category infrastructure; no separate meal/menu/tiffin notification lifecycle established. |
| Flowers | Partially Implemented | Configurable supply category, not a validated vertical journey. |
| Grocery | Partially Implemented | Generic text/product ordering; recognition explicitly deferred. |
| Fruits & Vegetables | Partially Implemented | Generic category/product framework; specialized operations not established. |
| Laundry | Partially Implemented | Category/directory infrastructure; no service-job-specific lifecycle established. |
| Medicines | Partially Implemented | Directory/category configuration only; no specialized medicine flow established. |
| Newspaper | Partially Implemented | Generic category framework, no separate validated vertical journey. |
| Home Services | Partially Implemented | Directory infrastructure; no service booking/job execution subsystem found. |
| Electricity / Gas & Fuel / Mobile Recharge / DTH Recharge | Not Implemented | Utility/bill payment actions deferred SR-02; not made functional by directory labels. |
| Others / More | Partially Implemented | Generic Admin-managed category framework, not every unspecified future feature. |

## 28. Later requirements / Admin and supporting-module supplement

The OG has no complete Admin module specification. These rows track later approved requirements without falsely attributing them to the Word document. Their implementation is source evidence and inherits the audit environment/acceptance limits.

| Later requirement | Classification | Source trace and limitation |
|---|---|---|
| Single app, dual held roles, explicit active role | Implemented | SessionController → SessionsService → users/user_roles; ADR-002. |
| Admin password + mandatory TOTP/session | Implemented | Next auth routes → AdminAuthService → admin auth tables; actual provisioning/operator prerequisites remain. |
| SUPER_ADMIN/OPS/SUPPORT/FINANCE RBAC | Implemented | admin-policy + default-deny AdminGuard + UI permission-filtered navigation. |
| Manual KYC queue/documents/decisions | Buggy | Real protected workflow exists; production KYC guard AUD-01, pending metric AUD-06. |
| Admin account management | Implemented | admins page → admin-accounts service → admin_users, session revoke/audit. |
| Vendor suspend/reinstate/badges | Implemented | Admin management form → ManagementService → vendor state/audit; changes not executed in audit. |
| Customer block/unblock | Implemented | Admin management → users/sessions/devices with audit. |
| Support read-only account/order history | Implemented | Permission-bound vendor/customer detail reads; no standalone all-order Admin page claimed. |
| Manual plan assignment/extension/history | Implemented | Admin forms → PlansService → audited assignments/replay/reminders; not an actual purchase. |
| Catalog plan name/prices/status | Implemented | Admin editor; fixed caps/features remain server policy. |
| Server plan entitlements/expiry/downgrade | Buggy | Policy/locks/limits implemented, but lower-tier stock/commerce interaction AUD-05. |
| Categories, enabled state/product-type allowlist | Implemented | Categories controller → categories; no guarantee every OG category is enabled. |
| CMS legal versions/FAQ publishing | Implemented | Admin CMS → ContentService → versioned app_config rows; published legal text not invented. |
| Minimum version/config flags | Partially Implemented | Config persistence and min-version ConfigGate work; feature/maintenance flag consumers not located (AUD-13). J11 round-trip and M-core gate tests are separate evidence. |
| Admin dashboard/aggregate exports | Partially Implemented | Real SQL/CSV; pending-KYC undercount and delivered-only dashboard GMV AUD-06/11. |
| Audit viewer | Implemented | SUPER_ADMIN-only audited data projection; sensitive free text excluded where designed. |
| Personal account deletion / deactivation | Implemented | Fresh purpose-bound OTP → account_deletions, account/session/device disable; J13 synthetic own-account deactivation/session denial tested; erasure worker not run. |
| Personal erasure/holds/financial retention | Partially Implemented | Worker/guarded SQL/privacy operations exist; deployment grants/backup restoration/deadline acceptance not established here. |
| Privacy Admin export/hold operations | Implemented | Admin privacy → authorized export/hold services and metadata; J12 synthetic subject export tested; hold/deadline/purge acceptance not run. |
| Immutable ledger privilege boundary | Buggy | Guard correctly fails closed; local configured runtime credential unsafe (AUD-02). |
| Postgres outbox/leases/retries | Partially Implemented | Durable implementation, but STOCK_LOW missing consumer; live worker readiness not established. |
| Role inbox and Android FCM | Partially Implemented | Infrastructure exists; consumer gaps/provider/device validation pending. |
| Offline cache/idempotent replay | Implemented | Encrypted Drift, exact request keys, scoped cache, delivery/POS queues; not universal offline business acceptance. |
| Android background delivery/POS coordination | Implemented | WorkManager + device_coordination; no current handset run in this audit. |
| Complete connected manual acceptance | Partially Implemented | Historical bounded rehearsal/native checks exist; Phase 2 restricted-runtime financial rehearsal and J01–J14 executed; no full handset/provider/manual PASS asserted. |
| Backup/restore/production hosting/store release | Partially Implemented | Operational design/tooling/evidence exists; selected host/store/restore/release gates still pending in roadmap/tasks. |
| iOS execution/release | Not Implemented | Source preserved, execution deferred until actual Android release ADR-025. |

## 29. Evidence register

| Area | Frontend | Backend | Persisted entities / supporting evidence |
|---|---|---|---|
| Auth/role | `features/auth`, `core/router` | `modules/auth`, `admin-auth` | users/roles/consents/devices/sessions/abuse state; admin auth tables |
| Onboarding | `features/onboarding`, `settings` | `vendors`, `kyc`, `media` | vendors/settings/service area, KYC revisions/files/notices/audit |
| Catalog/customers | `features/products`, `customers` | `catalog`, `customers` | products/stock movements, vendor_customers/link decisions |
| Shopping/orders | `features/home`, `discovery`, `checkout`, `orders` | `addresses`, `home`, `discovery`, `orders` | addresses/favorites/orders/items/events/requests |
| Recurring/delivery | `features/subscriptions`, `availability`, `deliveries` | `subscriptions`, generation, `availability`, delivery effects | subscription revisions/pauses/skips/references/jobs, orders, holidays |
| POS/Khata | `features/sales`, `khata` | `sales`, `khata`, `ledger` | sales/items, ledger/balances/payments/claims, personal contacts/entries |
| Reports/notifications | `features/reports`, `notifications` | `reports`, `notifications`, `outbox` | report_exports, inbox/push/job/outbox tables |
| Admin/support/privacy | `apps/admin/src/app`, mobile profile/help/privacy | management/content/categories/privacy/admin-accounts/audit | config/CMS/admin/audit/deletion/export state; private files |

Detailed state transitions, endpoint/data traces, restrictions and next acceptance checks are in the two workflow files. All 65 schema models and source route inventories appear in SOFTWARE_ARCHITECTURE.md. The root audit findings are analytical recommendations only; no feature or approval status was changed by producing this checklist.

## 30. Phase 2 per-requirement verification overlay

The 203 primary OG classifications above remain their requirement-level judgments and counts; no row is promoted merely because a widget or route renders. Phase 2 changes evidence strength, not approved scope. Expanded Admin/config row is now Partially Implemented because stored flags lack located behavior consumers (AUD-13). Every primary OG clause remains in its original row; the complete screen-to-API/data/state inventory is [SCREEN_BY_SCREEN_AUDIT.md](SCREEN_BY_SCREEN_AUDIT.md). Exact failures, reruns, synthetic fixtures and priorities are in [SOFTWARE_AUDIT_REPORT.md](SOFTWARE_AUDIT_REPORT.md#phase-2--executed-evidence-and-remaining-limits).

| OG / requirement family | Phase 2 evidence | Classification implications / exact remaining gap |
|---|---|---|
| Registration, OTP, role, identity/consent (OG §3.1 / Vendor and Customer flows) | M-auth/router, N-otp/sessions, J01/J02 | SMS adapter delivery not proven; WhatsApp provider unavailable AUD-07. Unpublished consent versions accepted AUD-12. Shared identity/role is implemented, not two separate apps. |
| Business setup, documents, rejection/retry/approval (OG §3.1) | J03/J04 real API/private uploads/DB; N-kyc rerun 9 passed/1 pending | Manual test-mode path works. Production/staging 503 blocker AUD-01 remains Buggy. Automatic KYC is SR-03 deferred, not a manual-PASS substitute. |
| Plans, prices, purchase, renewal, entitlement (OG plan table / onboarding flow) | N-plans/plan-admin/plan-assignments; J05–J07 | Manual assignments/renewal/fixture-expiry tested. Paid checkout/invoice/automatic provider activation not implemented under SR-03. BASIC stock gap AUD-05 reproduced; STANDARD same source policy. |
| Customer creation, account association and detail (OG §3.6) | N-customers 8/8 rerun, M-customers, J06 explicit link acceptance | Association works through consent. Disabled Add Order/activity tabs and missing aggregate detail/on-behalf endpoint AUD-03 remain incomplete. |
| Catalog, MOQ and stock (OG products/subscriptions) | N-catalog; M-products; J05/J08/J09 | Positive initial stock/adjustment denied BASIC; qty 1 subscription accepted for MOQ 5; STOCK_LOW consumer missing. Existing partial/Buggy clauses are not upgraded. MOQ policy still requires reconciliation. |
| Customer discovery/address/cart/checkout | N-home/discovery/addresses/orders, M-feature suites, UAT | Selected real API/DB and widget assertions; native GPS and all empty/error layouts not manually accepted. Discovery requires eligible verified Vendor/plan. |
| Orders, deliveries, dues/claims, synchronization | UAT actual HTTP + restricted runtime; N-orders/deliveries/khata/sales/ledger; M-features | Stock 12→10, single posting/replay, both-role due zero/report parity observed. Existing configured DB unsafe ledger privilege AUD-02 still blocks that connection. No payment transfer performed. |
| Recurring subscriptions, skips, pauses, holidays, generation | N-subscriptions/generation/settings/availability; M-subscriptions/availability; J07/J08 | API lifecycle and selected worker assertions run. Strict skip cutoff vs accepted generic cancellation of seeded recurring order reproduced AUD-09; business-policy conflict remains explicit. |
| Notifications, navigation, Help | N-notifications; M-notifications/router/help; J09 | Inbox/selected destinations implemented. Low-stock dispatch missing, live FCM not run, call/email contacts disabled; do not mark delivered push from a queued event. |
| Reports, analytics, CSV and dashboards | N-reports/report-exports; UAT parity; J10/J12; Admin browser | CSV/selected parity work; pending-review undercount reproduced, delivered-only GMV/full KPI gap source-traced. Advanced charts/PDF remain SR-04/SR-06 deferred. |
| Admin management/CMS/config/audit/security | A-unit 14/14; native selected suites; J02/J04/J10–J12; browser 26/26 | Actual selected role denials/MFA, manual review/plan/CMS/account create-disable/export/audit tested. Not all role×endpoint cases. Flags persistence differs from feature consumers AUD-13; min-version gate implemented. |
| Profile/privacy/account deletion | M-profile/privacy; J11–J13 | Own profile and forged-role rejection; synthetic subject export; fresh deletion OTP/deactivation/revocation tested. Holds, purge/deadlines/restore not executed; guarded native suites remain blocked. |
| Offline/native integrations, production release | M-storage/network plus selected feature/native test assertions | No physical Android background WorkManager, full native offline sync, real SMS/FCM/UPI/provider run or backup restore. Do not promote deployment/readiness rows. |
| Other original adjunct modules / technology suggestions | Original rows + source/deferred/removed screen entries | Money, bills, reviews/marketing, charts/PDF, automatic KYC/SaaS checkout remain approved deferred; staff/driver/chat and platform fund flows remain removed/inapplicable per decisions. iOS release remains deferred. |

Execution totals: 354 Flutter assertions passed across the two nonoverlapping selections; 14 Admin unit tests passed; initial PostgreSQL run 248 passed/67 failed/2 pending, targeted overlapping rerun 35 passed/2 fixture failures/1 pending; financial UAT 1 passed; 14 audit probes passed their assertions (including defect reproductions); 26 Admin browser route observations passed. These totals are not a unique count of verified requirements. Test setup failures and NOT_RUN provider/device/deadline cases remain visible in the audit report. No application code was modified and no task status was advanced.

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

### Phase 3 status for every primary OG clause

Historical classifications above are retained for traceability. Pending Verification does not mean broken or accepted; it means the whole clause has not received Phase 3 end-to-end acceptance. Compound clauses retain Partial even where one audited defect is fixed. Approved removed/deferred clauses remain explicitly excluded or deferred; recording Not Implemented does not restore them to current scope. Expanded component/screen records inherit these verification boundaries and the finding table; no blanket acceptance is granted.

| OG reference | Phase 3 classification | Scope / evidence disposition |
|---|---|---|
| OG-P009 | Partially Implemented | Android active; iOS deferred ADR-025 |
| OG-P011 | Pending Verification | Adapted ADR-002 |
| OG-P013 | Partially Implemented | Active |
| OG-P020 | Partially Implemented | Active |
| OG-P021 | Partially Implemented | Active |
| OG-P024 | Blocked / Requires Clarification | Active; production KMS pending; manual test-mode path retained. |
| OG-P026 | Blocked / Requires Clarification | Active; production KMS pending; manual test-mode path retained. |
| OG-P027 | Partially Implemented | Active; owned activity/on-behalf implemented with native security/replay and mobile recovery checks; manual acceptance pending. |
| OG-P028 | Pending Verification | Active |
| OG-P029 | Partially Implemented | Active |
| OG-P030 | Pending Verification | Active; local runtime credential/grants repaired with private backup; readiness passes; isolated restricted-runtime financial test passes; production deployment still pending. |
| OG-P031 | Partially Implemented | Active |
| OG-P032 | Partially Implemented | Active supply; SR-02 bill payments deferred |
| OG-P036 | Partially Implemented | Active |
| OG-P038 | Pending Verification | Active |
| OG-P039 | Partially Implemented | Active |
| OG-P040 | Pending Verification | Active |
| OG-P042 | Pending Verification | Active |
| OG-P043 | Pending Verification | Active |
| OG-P044 | Pending Verification | Active |
| OG-P046 | Pending Verification | Active |
| OG-P047 | Partially Implemented | Active |
| OG-P048 | Partially Implemented | Active |
| OG-P050 | Pending Verification | Active |
| OG-P051 | Pending Verification | Active |
| OG-P052 | Pending Verification | Active |
| OG-P053 | Pending Verification | Active |
| OG-P055 | Blocked / Requires Clarification | Active; production KMS pending; manual test-mode path retained. |
| OG-P056 | Blocked / Requires Clarification | Active; production KMS pending; manual test-mode path retained. |
| OG-P057 | Pending Verification | Active |
| OG-P058 | Blocked / Requires Clarification | Active; production KMS pending; manual test-mode path retained. |
| OG-P060 | Partially Implemented | Active |
| OG-P061 | Pending Verification | Active |
| OG-P062 | Pending Verification | Active |
| OG-P063 | Pending Verification | Active |
| OG-P064 | Pending Verification | Active |
| OG-P065 | Pending Verification | Active |
| OG-P066 | Pending Verification | Active |
| OG-P069 | Pending Verification | Active |
| OG-P070 | Pending Verification | Active |
| OG-P071 | Pending Verification | Active |
| OG-P072 | Pending Verification | Active |
| OG-P073 | Pending Verification | Active |
| OG-P074 | Partially Implemented | Active; ADR-039 implemented; four-tier isolated HTTP/DB and mobile regression passed; device acceptance pending. |
| OG-P075 | Pending Verification | Active |
| OG-P077 | Pending Verification | Active |
| OG-P078 | Pending Verification | Active |
| OG-P081 | Pending Verification | Active |
| OG-P082 | Pending Verification | Active |
| OG-P083 | Partially Implemented | Active |
| OG-P085 | Pending Verification | Active |
| OG-P086 | Pending Verification | Active |
| OG-P087 | Pending Verification | Active |
| OG-P088 | Pending Verification | Active |
| OG-P089 | Pending Verification | Active |
| OG-P090 | Pending Verification | Active |
| OG-P092 | Pending Verification | Active |
| OG-P094 | Pending Verification | Active |
| OG-P095 | Pending Verification | Active |
| OG-P096 | Pending Verification | Active |
| OG-P097 | Pending Verification | Active |
| OG-P098 | Pending Verification | Active |
| OG-P099 | Pending Verification | Active |
| OG-P100 | Pending Verification | Active |
| OG-P101 | Partially Implemented | Active; local runtime credential/grants repaired with private backup; readiness passes; isolated restricted-runtime financial test passes; production deployment still pending. |
| OG-P104 | Pending Verification | Active |
| OG-P105 | Pending Verification | Active |
| OG-P106 | Partially Implemented | Active |
| OG-P108 | Partially Implemented | Active; owned activity/on-behalf implemented with native security/replay and mobile recovery checks; manual acceptance pending. |
| OG-P109 | Not Implemented | Active; owned activity/on-behalf implemented with native security/replay and mobile recovery checks; manual acceptance pending. |
| OG-P110 | Partially Implemented | Active; owned activity/on-behalf implemented with native security/replay and mobile recovery checks; manual acceptance pending. |
| OG-P111 | Pending Verification | Active |
| OG-P112 | Not Implemented | Active; owned activity/on-behalf implemented with native security/replay and mobile recovery checks; manual acceptance pending. |
| OG-P114 | Pending Verification | Active |
| OG-P115 | Pending Verification | Active |
| OG-P116 | Pending Verification | Active |
| OG-P117 | Partially Implemented | Active |
| OG-P118 | Pending Verification | Active |
| OG-P119 | Pending Verification | Active |
| OG-P120 | Pending Verification | Active |
| OG-P121 | Partially Implemented | Adapted ADR-008/033 |
| OG-P122 | Pending Verification | Active |
| OG-P123 | Pending Verification | Active |
| OG-P125 | Pending Verification | Active |
| OG-P126 | Pending Verification | Active |
| OG-P127 | Pending Verification | Active |
| OG-P128 | Partially Implemented | Active; local runtime credential/grants repaired with private backup; readiness passes; isolated restricted-runtime financial test passes; production deployment still pending. |
| OG-P129 | Pending Verification | Active |
| OG-P131 | Pending Verification | Active |
| OG-P132 | Pending Verification | Active |
| OG-P133 | Not Implemented | Post-delivery SR-04; table replacement active |
| OG-P134 | Pending Verification | Active |
| OG-P135 | Pending Verification | Active |
| OG-P137 | Pending Verification | Active |
| OG-P138 | Partially Implemented | Active; consumer/inbox verified; real FCM/device acceptance pending. |
| OG-P139 | Pending Verification | Active |
| OG-P142 | Pending Verification | Active |
| OG-P143 | Partially Implemented | Retained contact blocked Q-30; chat/ticket removed |
| OG-P144 | Not Implemented | Excluded by existing approved decision; historical Not Applicable; not an active implementation gap. |
| OG-P146 | Blocked / Requires Clarification | Active; production KMS pending; manual test-mode path retained. |
| OG-P147 | Pending Verification | Active |
| OG-P148 | Partially Implemented | Mixed active / SR-02 / OTP-only English |
| OG-P149 | Pending Verification | Active |
| OG-P151 | Pending Verification | Active |
| OG-P152 | Pending Verification | Active |
| OG-P153 | Pending Verification | Active |
| OG-P154 | Pending Verification | Active |
| OG-P155 | Pending Verification | Active |
| OG-P157 | Pending Verification | Active |
| OG-P158 | Pending Verification | Active |
| OG-P159 | Pending Verification | Active |
| OG-P160 | Pending Verification | Active |
| OG-P163 | Pending Verification | Active |
| OG-P164 | Pending Verification | Active |
| OG-P165 | Pending Verification | Active |
| OG-P167 | Pending Verification | Active |
| OG-P168 | Partially Implemented | Adapted direct-payment model ADR-008 |
| OG-P169 | Pending Verification | Active |
| OG-P170 | Not Implemented | Excluded by existing approved decision; historical Not Applicable; not an active implementation gap. |
| OG-P173 | Partially Implemented | Staff deselected; retained menus active |
| OG-P174 | Pending Verification | Active |
| OG-P175 | Not Implemented | Excluded by existing approved decision; historical Not Applicable; not an active implementation gap. |
| OG-P177 | Blocked / Requires Clarification | Manual allotment retained; automatic Cashfree payment scope restored; billing channel/config/provider acceptance pending. |
| OG-P183 | Pending Verification | Active |
| OG-P188 | Pending Verification | Active |
| OG-P193 | Pending Verification | Active |
| OG-P198 | Pending Verification | Active |
| OG-P203 | Partially Implemented | Adapted ADR-029; wallet not active; consumer/inbox verified; real FCM/device acceptance pending. |
| OG-P205 | Partially Implemented | Active |
| OG-P207 | Pending Verification | Active |
| OG-P208 | Pending Verification | Active |
| OG-P209 | Not Implemented | Post-delivery SR-05 marketing |
| OG-P210 | Partially Implemented | Active |
| OG-P211 | Pending Verification | Active |
| OG-P212 | Partially Implemented | Money post-delivery SR-01 |
| OG-P214 | Pending Verification | Active |
| OG-P215 | Pending Verification | Active |
| OG-P216 | Pending Verification | Active |
| OG-P217 | Pending Verification | Active |
| OG-P219 | Not Implemented | Post-delivery SR-01 |
| OG-P220 | Not Implemented | Post-delivery SR-01 |
| OG-P221 | Not Implemented | Post-delivery SR-01 |
| OG-P222 | Not Implemented | Post-delivery SR-01 |
| OG-P224 | Pending Verification | Active |
| OG-P225 | Partially Implemented | Supply active; BBPS post-delivery SR-02 |
| OG-P226 | Not Implemented | Post-delivery SR-05 |
| OG-P228 | Pending Verification | Active |
| OG-P229 | Partially Implemented | Mixed SR-01/02 and English-only ADR-023 |
| OG-P231 | Partially Implemented | Ratings post-delivery SR-05 |
| OG-P232 | Partially Implemented | Reviews post-delivery SR-05 |
| OG-P233 | Pending Verification | Active |
| OG-P234 | Pending Verification | Active |
| OG-P235 | Partially Implemented | Adapted ADR-032/033 |
| OG-P236 | Pending Verification | Active |
| OG-P239 | Pending Verification | Active |
| OG-P240 | Partially Implemented | Active |
| OG-P242 | Partially Implemented | Active |
| OG-P243 | Partially Implemented | Active |
| OG-P244 | Pending Verification | Active |
| OG-P245 | Pending Verification | Active |
| OG-P246 | Pending Verification | Active |
| OG-P249 | Partially Implemented | Offers post-delivery SR-05 |
| OG-P250 | Partially Implemented | Active |
| OG-P252 | Pending Verification | Active |
| OG-P253 | Pending Verification | Active |
| OG-P255 | Not Implemented | Post-delivery SR-02 |
| OG-P257 | Partially Implemented | Recognition post-delivery SR-01 |
| OG-P258 | Not Implemented | Post-delivery SR-01; English-only baseline |
| OG-P259 | Not Implemented | Post-delivery SR-01 |
| OG-P260 | Not Implemented | Post-delivery SR-01 |
| OG-P263 | Blocked / Requires Clarification | Active; production KMS pending; manual test-mode path retained. |
| OG-P264 | Partially Implemented | Active; ADR-039 implemented; four-tier isolated HTTP/DB and mobile regression passed; device acceptance pending. |
| OG-P265 | Partially Implemented | Active; local runtime credential/grants repaired with private backup; readiness passes; isolated restricted-runtime financial test passes; production deployment still pending. |
| OG-P266 | Pending Verification | Active |
| OG-P267 | Partially Implemented | Active |
| OG-P268 | Pending Verification | Active |
| OG-P269 | Pending Verification | Active |
| OG-P270 | Not Implemented | Excluded by existing approved decision; historical Not Applicable; not an active implementation gap. |
| OG-P272 | Pending Verification | Active |
| OG-P273 | Pending Verification | Active |
| OG-P274 | Pending Verification | Active |
| OG-P275 | Pending Verification | Active |
| OG-P276 | Partially Implemented | Payment methods post-delivery SR-02 |
| OG-P277 | Pending Verification | Active |
| OG-P278 | Not Implemented | Post-delivery SR-01/02 |
| OG-P280 | Not Implemented | Excluded by existing approved decision; historical Not Applicable; not an active implementation gap. |
| OG-P281 | Not Implemented | Excluded by existing approved decision; historical Not Applicable; not an active implementation gap. |
| OG-P282 | Pending Verification | Active |
| OG-P283 | Pending Verification | Active |
| OG-P284 | Pending Verification | Active |
| OG-P285 | Pending Verification | Active |
| OG-P286 | Pending Verification | Active |
| OG-P288 | Pending Verification | Suggested choice resolved |
| OG-P289 | Pending Verification | Suggested choice resolved |
| OG-P290 | Partially Implemented | Active |
| OG-P291 | Not Implemented | Excluded by existing approved decision; historical Not Applicable; not an active implementation gap. |
| OG-P292 | Not Implemented | Post-delivery SR-03 |
| OG-P293 | Not Implemented | Post-delivery SR-04 |
| OG-P294 | Not Implemented | Excluded by existing approved decision; historical Not Applicable; not an active implementation gap. |
| OG-P295 | Partially Implemented | Post-delivery SR-06 advanced analytics |
| OG-P297 | Partially Implemented | Advanced analytics SR-06 |
| OG-P298 | Partially Implemented | Advanced analytics/reviews SR-05/06 |
| OG-P299 | Partially Implemented | Mixed active and N/A ADR-008 |

### Final validation addendum - 9 December 2026

- API: typecheck, lint and build pass. Isolated actual HTTP/PostgreSQL runs: 107 unit assertions, 27 auth, 64 focused catalog/dashboard/notification/order/subscription, 40 stock/delivery/POS/discovery/generation, and 1 complete order-to-settlement rehearsal passed. These overlap and are not unique feature counts. The last UAT checks pending claims excluded and confirmed claims included as CLAIM receipts with signed due zero. The focused set includes compatible legacy-MOQ resume and actual POS/Admin production BFF assertions.
- Mobile: full Flutter suite passed 389 visible, non-skipped assertions. Following the additive CLAIM source regeneration, 30 affected customer/auth/order checks passed; final analysis has no issues and Android dev debug APK builds. Tests use synthetic HTTP/storage; real Android manual/TalkBack/provider/background verification is NOT_RUN. Initial failed tests/style findings are preserved; final successful artifacts supersede them.
- Admin: 14 tests, typecheck, lint and production build passed; native focused tests also exercised the production dashboard BFF, authorization and outage recovery. Installed tooling was used because the pinned pnpm launcher could not fetch/verify its version; integrity checks were not disabled.
- Contract compatibility: no previous path/method/schema/property removed, no existing schema required-field sets changed. Three new paths and a new POST operation on existing /vendor/orders; eight new schemas; optional ProductResponse stockTracked and Admin metrics. TS/Dart clients/serializers and localization are generated.
- Local API refreshed with tested code and restricted runtime login; GET /api/v1/health/ready returns 200. Both public legal documents return 404, intentionally pending user-supplied approved content (T-189 TODO). No real signup requiring that consent is claimed to work yet. Existing business rows were not deleted; no schema migration/new dependency. Private backup and environment files remain ignored.
- APK: apps/mobile/build/app/outputs/flutter-apk/app-dev-debug.apk uses the development emulator API (10.0.2.2), not a new public tunnel or production distribution build.
- T-187 remains IN_PROGRESS and T-188 BLOCKED; no task marked DONE. Real Cashfree PAN/DigiLocker/payment implementation and provider acceptance still require account configuration, billing-channel resolution and production KMS/key. WhatsApp/support/legal publication and manual/device/release acceptance remain explicit blockers. Other approved deferred features stay deferred.




<!-- FINAL-TESTING-RECORD -->

## Final regression status — 10 December 2026

Authoritative latest verification overlay; earlier classifications and counts are retained as historical audit evidence. All 203 original primary clauses remain accounted for. **Implemented describes code availability; PASS describes only the named executed assertions.** Compound/provider/visual/manual clauses are not promoted to complete merely because related unit tests passed. See [final report](FINAL_TESTING_REPORT.md) for exact scenarios, failures, native boundaries and blockers.

| OG reference | Feature / clause | Final implementation classification | Final verification | Evidence / limitation |
|---|---|---|---|---|
| OG-P009 | Android / iOS Mobile Application | Partially Implemented | PARTIAL — Android only | Android build/host tests and attempted native emulator run; iOS explicitly deferred ADR-025. |
| OG-P011 | 1. Vendor App (Milk Vendor / Seller)   2. Customer App (Buyer) | Implemented | NOT VERIFIED (no complete directly mapped journey) | Adapted ADR-002 |
| OG-P013 | Dairy / Milk Supplier (also supports Water, Grocery, Tiffin, etc.) | Partially Implemented | PARTIAL — related tests only | Active Compound clause/integration gaps retained. |
| OG-P020 | Supply Biz (also referred as SupplyMate in some screens) is a two-sided mobile marketplace platform designed for local milk vendors and their customers. The Vendor App empowers dairy suppliers to manage registration, KYC, products, orders, daily/monthly subscriptions, deliveries, payments, ledger (Khata), and analytics. The Customer App allows end-users to discover nearby vendors, place one-time or subscription orders for milk & dairy products, manage addresses, track deliveries, maintain personal Khata, and access additional local services. | Partially Implemented | PARTIAL — related tests only | Active Compound clause/integration gaps retained. |
| OG-P021 | The platform starts with a strong focus on the Dairy / Milk Supplier vertical while supporting expansion into Water, Tiffin, Grocery, Flowers, Laundry and other local supply categories. | Partially Implemented | PARTIAL — related tests only | Active Compound clause/integration gaps retained. |
| OG-P024 | Digitize the traditional milk-vendor business in India by providing a complete digital toolkit for vendors (orders, subscriptions, delivery, payments, stock, KYC) and a seamless ordering & subscription experience for households. | Partially Implemented | PARTIAL — related tests only | Active Compound clause/integration gaps retained. |
| OG-P026 | Enable milk vendors to onboard quickly with mobile + OTP + KYC + bank details | Partially Implemented | PARTIAL / production KMS blocked | Active Compound clause/integration gaps retained. Manual development/test path exercised; production KMS and automatic provider remain unverified. |
| OG-P027 | Support both walk-in POS (Quick Sale) and customer-linked orders | Partially Implemented | PARTIAL — related tests only | Active Compound clause/integration gaps retained. |
| OG-P028 | Handle daily / monthly milk subscriptions with flexible delivery days and pause/holiday controls | Implemented | NOT VERIFIED (no complete directly mapped journey) | Active |
| OG-P029 | Provide real-time order, delivery and payment tracking | Partially Implemented | PARTIAL — related tests only | Active Compound clause/integration gaps retained. |
| OG-P030 | Offer Khata (ledger) management for credit sales common in local dairy businesses | Implemented | NOT VERIFIED (no complete directly mapped journey) | Active |
| OG-P031 | Give vendors actionable reports & analytics on sales, stock and customers | Partially Implemented | PARTIAL — related tests only | Active Compound clause/integration gaps retained. |
| OG-P032 | Offer customers a unified app for milk, water, tiffin, grocery and bill payments | Partially Implemented | PARTIAL / DEFERRED portions | Active supply; SR-02 bill payments deferred Approved deferred parts are not restored or counted PASS. |
| OG-P036 | Multi-step registration designed for quick and secure onboarding of local sellers. | Partially Implemented | PARTIAL / production KMS blocked | Active Compound clause/integration gaps retained. Manual development/test path exercised; production KMS and automatic provider remain unverified. |
| OG-P038 | Enter mobile number with +91 country code | Implemented | PASS (bounded related assertions) | 64 related API assertions passed / 0 failed; sessions.postgres.spec.ts, otp.http.spec.ts, otp.postgres.spec.ts, sessions.http.spec.ts, otp.providers.spec.ts, otp.service.spec.ts, sessions.service.spec.ts; full per-clause manual acceptance pending. |
| OG-P039 | Send OTP / Continue with WhatsApp option | Partially Implemented | PARTIAL / provider delivery unverified | 64 related API assertions passed / 0 failed; sessions.postgres.spec.ts, otp.http.spec.ts, otp.postgres.spec.ts, sessions.http.spec.ts, otp.providers.spec.ts, otp.service.spec.ts, sessions.service.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. Real SMS/WhatsApp delivery not tested. |
| OG-P040 | Security messaging: Secure Registration • Quick & Easy Setup • Start Supplying Today | Implemented | PASS (bounded related assertions) | 64 related API assertions passed / 0 failed; sessions.postgres.spec.ts, otp.http.spec.ts, otp.postgres.spec.ts, sessions.http.spec.ts, otp.providers.spec.ts, otp.service.spec.ts, sessions.service.spec.ts; full per-clause manual acceptance pending. |
| OG-P042 | 6-digit OTP entry | Implemented | PASS (bounded related assertions) | 64 related API assertions passed / 0 failed; sessions.postgres.spec.ts, otp.http.spec.ts, otp.postgres.spec.ts, sessions.http.spec.ts, otp.providers.spec.ts, otp.service.spec.ts, sessions.service.spec.ts; full per-clause manual acceptance pending. |
| OG-P043 | Resend OTP timer | Implemented | PASS (bounded related assertions) | 64 related API assertions passed / 0 failed; sessions.postgres.spec.ts, otp.http.spec.ts, otp.postgres.spec.ts, sessions.http.spec.ts, otp.providers.spec.ts, otp.service.spec.ts, sessions.service.spec.ts; full per-clause manual acceptance pending. |
| OG-P044 | Change mobile number option | Implemented | PASS (bounded related assertions) | 64 related API assertions passed / 0 failed; sessions.postgres.spec.ts, otp.http.spec.ts, otp.postgres.spec.ts, sessions.http.spec.ts, otp.providers.spec.ts, otp.service.spec.ts, sessions.service.spec.ts; full per-clause manual acceptance pending. |
| OG-P046 | Dairy / Milk Supplier (primary focus) | Implemented | PASS (bounded related assertions) | 30 related API assertions passed / 0 failed; media.postgres.spec.ts, vendors.postgres.spec.ts, kyc.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P047 | Water Supplier, Tiffin & Restaurant, Flower Supplier | Partially Implemented | PARTIAL — related tests only | 30 related API assertions passed / 0 failed; media.postgres.spec.ts, vendors.postgres.spec.ts, kyc.postgres.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P048 | Grocery Supplier, Fruit & Vegetable Supplier, Laundry Supplier, Others | Partially Implemented | PARTIAL — related tests only | 30 related API assertions passed / 0 failed; media.postgres.spec.ts, vendors.postgres.spec.ts, kyc.postgres.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P050 | Shop / Business Name (required) | Implemented | PASS (bounded related assertions) | 30 related API assertions passed / 0 failed; media.postgres.spec.ts, vendors.postgres.spec.ts, kyc.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P051 | GST Number (optional) | Implemented | PASS (bounded related assertions) | 30 related API assertions passed / 0 failed; media.postgres.spec.ts, vendors.postgres.spec.ts, kyc.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P052 | Address, City, State, Pincode | Implemented | PASS (bounded related assertions) | 30 related API assertions passed / 0 failed; media.postgres.spec.ts, vendors.postgres.spec.ts, kyc.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P053 | Shop Photo upload (JPG/PNG/PDF, max 5 MB) | Implemented | PASS (bounded related assertions) | 30 related API assertions passed / 0 failed; media.postgres.spec.ts, vendors.postgres.spec.ts, kyc.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P055 | Aadhaar Card upload + PAN Card upload | Partially Implemented | PARTIAL / production KMS blocked | 30 related API assertions passed / 0 failed; media.postgres.spec.ts, vendors.postgres.spec.ts, kyc.postgres.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. Manual development/test path exercised; production KMS and automatic provider remain unverified. |
| OG-P056 | Bank details: Account Holder Name, Bank Name, Account Number, IFSC Code | Partially Implemented | PARTIAL / production KMS blocked | 30 related API assertions passed / 0 failed; media.postgres.spec.ts, vendors.postgres.spec.ts, kyc.postgres.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. Manual development/test path exercised; production KMS and automatic provider remain unverified. |
| OG-P057 | Security note: information used only for verification | Implemented | PARTIAL / production KMS blocked | 30 related API assertions passed / 0 failed; media.postgres.spec.ts, vendors.postgres.spec.ts, kyc.postgres.spec.ts; full per-clause manual acceptance pending. Manual development/test path exercised; production KMS and automatic provider remain unverified. |
| OG-P058 | Status badges: Not Verified → Verified | Partially Implemented | PARTIAL / production KMS blocked | 30 related API assertions passed / 0 failed; media.postgres.spec.ts, vendors.postgres.spec.ts, kyc.postgres.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. Manual development/test path exercised; production KMS and automatic provider remain unverified. |
| OG-P060 | Central command center showing real-time business health. | Partially Implemented | PARTIAL — related tests only | 7 related API assertions passed / 0 failed; vendor-dashboard.postgres.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P061 | Profile Header: Vendor photo, Shop name (e.g. Rohit Milk Center), Location, Verified badge | Implemented | PASS (bounded related assertions) | 7 related API assertions passed / 0 failed; vendor-dashboard.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P062 | Date Selector: Today / custom date for filtering metrics | Implemented | PASS (bounded related assertions) | 7 related API assertions passed / 0 failed; vendor-dashboard.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P063 | Key Metrics Cards: Today’s Orders, Pending Orders, Completed Orders, Today’s Sales | Implemented | PASS (bounded related assertions) | 7 related API assertions passed / 0 failed; vendor-dashboard.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P064 | Secondary Metrics: Total Earnings, Milk Stock (Ltr), Active Customers | Implemented | PASS (bounded related assertions) | 7 related API assertions passed / 0 failed; vendor-dashboard.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P065 | Quick Actions: Add Milk Product, Orders, Customers, Earnings, Reports | Implemented | PASS (bounded related assertions) | 7 related API assertions passed / 0 failed; vendor-dashboard.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P066 | Bottom Navigation: Home / Orders / Products / Customers / More | Implemented | PASS (bounded related assertions) | 7 related API assertions passed / 0 failed; vendor-dashboard.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P069 | Product image upload | Implemented | PASS (bounded related assertions) | 16 related API assertions passed / 0 failed; catalog.postgres.spec.ts, stock-policy.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P070 | Product Name, Product Type (Milk / Paneer / Curd / Other) | Implemented | PASS (bounded related assertions) | 16 related API assertions passed / 0 failed; catalog.postgres.spec.ts, stock-policy.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P071 | Milk Type (Cow Milk, Buffalo, Toned, Full Cream etc.) | Implemented | PASS (bounded related assertions) | 16 related API assertions passed / 0 failed; catalog.postgres.spec.ts, stock-policy.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P072 | Unit / Quantity options: 250 ml, 500 ml, 1 Litre, Other | Implemented | PASS (bounded related assertions) | 16 related API assertions passed / 0 failed; catalog.postgres.spec.ts, stock-policy.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P073 | Selling Price & Subscription Price | Implemented | PASS (bounded related assertions) | 16 related API assertions passed / 0 failed; catalog.postgres.spec.ts, stock-policy.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P074 | Stock Quantity & Minimum Order Quantity | Implemented | PASS (bounded related assertions) | 16 related API assertions passed / 0 failed; catalog.postgres.spec.ts, stock-policy.postgres.spec.ts; full per-clause manual acceptance pending. ADR-039: BASIC/STANDARD untracked commerce; BUSINESS/PREMIUM inventory; previous dead end fixed. |
| OG-P075 | Product Description + Active/Inactive toggle | Implemented | PASS (bounded related assertions) | 16 related API assertions passed / 0 failed; catalog.postgres.spec.ts, stock-policy.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P077 | Search & category filters (All, Milk, Paneer, Curd, Other) | Implemented | PASS (bounded related assertions) | 16 related API assertions passed / 0 failed; catalog.postgres.spec.ts, stock-policy.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P078 | Each product shows: image, name, price, stock, Active status, Edit & Delete actions | Implemented | PASS (bounded related assertions) | 16 related API assertions passed / 0 failed; catalog.postgres.spec.ts, stock-policy.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P081 | Filters: All, New, Accepted, Out for Delivery, Delivered, Cancelled | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; orders.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P082 | Search by customer name or Order ID | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; orders.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P083 | Order card shows: Order ID, customer, address, items summary, amount, status badge | Partially Implemented | PARTIAL — related tests only | 17 related API assertions passed / 0 failed; orders.postgres.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P085 | Customer information with call button | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; orders.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P086 | Order items table (Product, Price, Qty, Total) | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; orders.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P087 | Subtotal, Delivery Charge, Total Amount | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; orders.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P088 | Payment Method & Payment Status | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; orders.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P089 | Order Status progress: New → Accepted → Out for Delivery → Delivered | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; orders.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P090 | Actions: Reject Order (with reasons) / Accept Order | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; orders.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P092 | Customer not available, Product out of stock, Area not serviceable, Customer requested to cancel, Other | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; orders.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P094 | Instant walk-in or customer-linked sale without creating a full order flow. | Implemented | PASS (bounded related assertions) | 10 related API assertions passed / 0 failed; sales.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P095 | Two modes: Sale on POS (Walk-in, no customer) / Customer Sale (search & select customer) | Implemented | PASS (bounded related assertions) | 10 related API assertions passed / 0 failed; sales.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P096 | Select Products table: Product, Quantity (+/-), Rate, PCS, Amount, Delete | Implemented | PASS (bounded related assertions) | 10 related API assertions passed / 0 failed; sales.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P097 | Total Items & Total Amount summary | Implemented | PASS (bounded related assertions) | 10 related API assertions passed / 0 failed; sales.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P098 | Payment Status: Paid / Not Paid | Implemented | PASS (bounded related assertions) | 10 related API assertions passed / 0 failed; sales.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P099 | Payment Method: Cash / UPI / Other | Implemented | PASS (bounded related assertions) | 10 related API assertions passed / 0 failed; sales.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P100 | Paid Amount & Balance Amount fields | Implemented | PASS (bounded related assertions) | 10 related API assertions passed / 0 failed; sales.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P101 | Complete Sale button | Partially Implemented | PARTIAL — related tests only | 10 related API assertions passed / 0 failed; sales.postgres.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P104 | Search by name or mobile number | Implemented | PASS (bounded related assertions) | 12 related API assertions passed / 0 failed; customers.postgres.spec.ts, stock-policy.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P105 | Filters: All, Active, Subscription, Inactive | Implemented | PASS (bounded related assertions) | 12 related API assertions passed / 0 failed; customers.postgres.spec.ts, stock-policy.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P106 | Each card: photo, name, mobile, address, status badge, Total Orders, Subscription type, Total Purchase | Partially Implemented | PARTIAL — related tests only | 12 related API assertions passed / 0 failed; customers.postgres.spec.ts, stock-policy.postgres.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P108 | Contact actions: Call, Edit, Add Order | Implemented | PASS (bounded related assertions) | 12 related API assertions passed / 0 failed; customers.postgres.spec.ts, stock-policy.postgres.spec.ts; full per-clause manual acceptance pending. Phase 3 real owned activity, exact totals/receipts/confirmed claims/POS and order-on-behalf; encrypted mobile recovery tested. No stale placeholder-only completion claim. |
| OG-P109 | Stats: Total Orders, Total Purchase, Pending Amount | Implemented | PASS (bounded related assertions) | 12 related API assertions passed / 0 failed; customers.postgres.spec.ts, stock-policy.postgres.spec.ts; full per-clause manual acceptance pending. Phase 3 real owned activity, exact totals/receipts/confirmed claims/POS and order-on-behalf; encrypted mobile recovery tested. No stale placeholder-only completion claim. |
| OG-P110 | Subscription Details: Status, Products, Next Delivery, Subscription Amount | Partially Implemented | PARTIAL — related tests only | 12 related API assertions passed / 0 failed; customers.postgres.spec.ts, stock-policy.postgres.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P111 | Customer Information: Name, Mobile, Email, Address, Preferred Payment | Implemented | PASS (bounded related assertions) | 12 related API assertions passed / 0 failed; customers.postgres.spec.ts, stock-policy.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P112 | Tabs: Order History / Current Subscription / Payments | Implemented | PASS (bounded related assertions) | 12 related API assertions passed / 0 failed; customers.postgres.spec.ts, stock-policy.postgres.spec.ts; full per-clause manual acceptance pending. Phase 3 real owned activity, exact totals/receipts/confirmed claims/POS and order-on-behalf; encrypted mobile recovery tested. No stale placeholder-only completion claim. |
| OG-P114 | Core feature for recurring milk delivery – the heart of traditional dairy business digitization. | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; subscriptions.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P115 | Select existing customer or create New | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; subscriptions.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P116 | Product selection with price | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; subscriptions.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P117 | Quantity Per Day + Unit (500 ml / 1 Litre) | Partially Implemented | PARTIAL — related tests only | 17 related API assertions passed / 0 failed; subscriptions.postgres.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P118 | Delivery Days multi-select (Mon–Sun) | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; subscriptions.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P119 | Subscription Period: Start Date – End Date | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; subscriptions.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P120 | Daily Amount & Monthly Amount (auto-calculated) | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; subscriptions.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P121 | Payment Method (Cash / UPI / Wallet) & Payment Status | Partially Implemented | PARTIAL — related tests only | 17 related API assertions passed / 0 failed; subscriptions.postgres.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P122 | Subscription Status: Active / Pause / Cancel | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; subscriptions.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P123 | Create Subscription CTA | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; subscriptions.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P125 | Date selector for today’s deliveries | Implemented | PASS (bounded related assertions) | 10 related API assertions passed / 0 failed; deliveries.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P126 | Status tabs: All, Pending, Preparing, Out for Delivery, Delivered, Failed | Implemented | PASS (bounded related assertions) | 10 related API assertions passed / 0 failed; deliveries.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P127 | Each delivery card: Order ID, time slot, customer, address, product, qty, amount | Implemented | PASS (bounded related assertions) | 10 related API assertions passed / 0 failed; deliveries.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P128 | Actions: Start Delivery / Mark Delivered | Partially Implemented | PARTIAL — related tests only | 10 related API assertions passed / 0 failed; deliveries.postgres.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P129 | Call customer button on every card | Implemented | PASS (bounded related assertions) | 10 related API assertions passed / 0 failed; deliveries.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P131 | Date range: Today / Weekly / Monthly / Custom | Implemented | PASS (bounded related assertions) | 15 related API assertions passed / 0 failed; report-exports.postgres.spec.ts, reports.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P132 | Summary cards: Total Sales, Total Orders, Delivered Orders, Cancelled Orders, Total Milk Sold, Total Earnings, Pending Payments, Active Customers | Implemented | PASS (bounded related assertions) | 15 related API assertions passed / 0 failed; report-exports.postgres.spec.ts, reports.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P133 | Sales Overview bar chart (daily) | Not Implemented | NOT IMPLEMENTED | Post-delivery SR-04; table replacement active; no execution claimed. |
| OG-P134 | Product-wise Sales table (Quantity Sold + Sales Amount) | Implemented | PASS (bounded related assertions) | 15 related API assertions passed / 0 failed; report-exports.postgres.spec.ts, reports.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P135 | Download Report button | Implemented | PASS (bounded related assertions) | 15 related API assertions passed / 0 failed; report-exports.postgres.spec.ts, reports.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P137 | Tabs: All, Orders, Payments, Delivery, System | Implemented | PASS (bounded related assertions) | 18 related API assertions passed / 0 failed; notifications.postgres.spec.ts, fcm.service.spec.ts; full per-clause manual acceptance pending. |
| OG-P138 | Notification types: New Order Received, Order Accepted, Order Cancelled, Out for Delivery, Delivery Completed, Payment Received, Subscription Renewal, Low Milk Stock | Partially Implemented | PARTIAL — related tests only | 18 related API assertions passed / 0 failed; notifications.postgres.spec.ts, fcm.service.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P139 | Clear All + timestamp for each notification | Implemented | PASS (bounded related assertions) | 18 related API assertions passed / 0 failed; notifications.postgres.spec.ts, fcm.service.spec.ts; full per-clause manual acceptance pending. |
| OG-P142 | Help Center, FAQs, Order Support, Payment Support, Delivery Support, Account/KYC | Implemented | PASS (bounded related assertions) | 23 related API assertions passed / 0 failed; content.postgres.spec.ts, vendor-settings.postgres.spec.ts, profile.postgres.spec.ts, app-config.spec.ts; full per-clause manual acceptance pending. |
| OG-P143 | Call Support, Chat Support, Raise Ticket | Partially Implemented | PARTIAL — related tests only | 23 related API assertions passed / 0 failed; content.postgres.spec.ts, vendor-settings.postgres.spec.ts, profile.postgres.spec.ts, app-config.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P144 | My Support Tickets list with status (Open / Resolved / In Progress) | Not Applicable | EXCLUDED / SUPERSEDED | Removed: ticketing; original approved decision retained, not counted PASS. |
| OG-P146 | Profile, Business Information, KYC & Bank Details | Partially Implemented | PARTIAL / production KMS blocked | 23 related API assertions passed / 0 failed; content.postgres.spec.ts, vendor-settings.postgres.spec.ts, profile.postgres.spec.ts, app-config.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. Manual development/test path exercised; production KMS and automatic provider remain unverified. |
| OG-P147 | Delivery Settings, Notification Settings, Subscription Settings | Implemented | PASS (bounded related assertions) | 23 related API assertions passed / 0 failed; content.postgres.spec.ts, vendor-settings.postgres.spec.ts, profile.postgres.spec.ts, app-config.spec.ts; full per-clause manual acceptance pending. |
| OG-P148 | Payment Settings, Security, Change Password, Language | Partially Implemented | PARTIAL / DEFERRED portions | 23 related API assertions passed / 0 failed; content.postgres.spec.ts, vendor-settings.postgres.spec.ts, profile.postgres.spec.ts, app-config.spec.ts; full per-clause manual acceptance pending. Approved deferred parts are not restored or counted PASS. |
| OG-P149 | Privacy Policy, Terms & Conditions, Help & Support, Logout | Partially Implemented | BLOCKED legal publication | Public viewers/links and absent-content handling tested. User will supply approved Terms/Privacy later (T-189 TODO); local fresh required-consent login remains blocked until publication. |
| OG-P151 | Auto Accept Daily Subscription Orders (toggle) | Implemented | PASS (bounded related assertions) | 9 related API assertions passed / 0 failed; subscription-settings.postgres.spec.ts, subscription-settings.spec.ts; full per-clause manual acceptance pending. |
| OG-P152 | Delivery Availability toggle + Start/End Time | Implemented | PASS (bounded related assertions) | 9 related API assertions passed / 0 failed; subscription-settings.postgres.spec.ts, subscription-settings.spec.ts; full per-clause manual acceptance pending. |
| OG-P153 | Maximum Daily Orders & Daily Milk Capacity | Implemented | PASS (bounded related assertions) | 9 related API assertions passed / 0 failed; subscription-settings.postgres.spec.ts, subscription-settings.spec.ts; full per-clause manual acceptance pending. |
| OG-P154 | Pause Subscription toggle | Implemented | PASS (bounded related assertions) | 9 related API assertions passed / 0 failed; subscription-settings.postgres.spec.ts, subscription-settings.spec.ts; full per-clause manual acceptance pending. |
| OG-P155 | Current Subscription Summary + list of subscription customers | Implemented | PASS (bounded related assertions) | 9 related API assertions passed / 0 failed; subscription-settings.postgres.spec.ts, subscription-settings.spec.ts; full per-clause manual acceptance pending. |
| OG-P157 | Today’s Delivery Availability toggle | Implemented | PASS (bounded related assertions) | 8 related API assertions passed / 0 failed; availability.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P158 | Mark Holiday (date + reason) | Implemented | PASS (bounded related assertions) | 8 related API assertions passed / 0 failed; availability.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P159 | Pause Delivery / Resume Delivery | Implemented | PASS (bounded related assertions) | 8 related API assertions passed / 0 failed; availability.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P160 | Upcoming Holidays list | Implemented | PASS (bounded related assertions) | 8 related API assertions passed / 0 failed; availability.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P163 | Tabs: All / Receivable / Paid | Implemented | PASS (bounded related assertions) | 41 related API assertions passed / 0 failed; ledger.postgres.spec.ts, khata.postgres.spec.ts, payments.postgres.spec.ts, ledger.service.spec.ts; full per-clause manual acceptance pending. |
| OG-P164 | Customer-wise balance: Total, Paid, Due amount | Implemented | PASS (bounded related assertions) | 41 related API assertions passed / 0 failed; ledger.postgres.spec.ts, khata.postgres.spec.ts, payments.postgres.spec.ts, ledger.service.spec.ts; full per-clause manual acceptance pending. |
| OG-P165 | Add Customer Khata | Implemented | PASS (bounded related assertions) | 41 related API assertions passed / 0 failed; ledger.postgres.spec.ts, khata.postgres.spec.ts, payments.postgres.spec.ts, ledger.service.spec.ts; full per-clause manual acceptance pending. |
| OG-P167 | Total Receivable & This Month Received | Implemented | PASS (bounded related assertions) | 41 related API assertions passed / 0 failed; ledger.postgres.spec.ts, khata.postgres.spec.ts, payments.postgres.spec.ts, ledger.service.spec.ts; full per-clause manual acceptance pending. |
| OG-P168 | Collect via: UPI / Bank / Cash / Wallet | Partially Implemented | PARTIAL — related tests only | 41 related API assertions passed / 0 failed; ledger.postgres.spec.ts, khata.postgres.spec.ts, payments.postgres.spec.ts, ledger.service.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P169 | Recent Payments list with amount & time | Implemented | PASS (bounded related assertions) | 41 related API assertions passed / 0 failed; ledger.postgres.spec.ts, khata.postgres.spec.ts, payments.postgres.spec.ts, ledger.service.spec.ts; full per-clause manual acceptance pending. |
| OG-P170 | Settle to Bank button | Not Applicable | EXCLUDED / SUPERSEDED | Removed/current N/A ADR-008; future Q-05; original approved decision retained, not counted PASS. |
| OG-P173 | Customers, Orders, Products, Khata, Reports, Staff | Partially Implemented | PARTIAL — related tests only | Staff deselected; retained menus active Compound clause/integration gaps retained. |
| OG-P174 | Service Area, Subscription, Payments, Notifications, Settings, Help & Support | Implemented | NOT VERIFIED (no complete directly mapped journey) | Active |
| OG-P175 | Optional: Delivery Boys management (Add Boy, Active/Inactive) | Not Applicable | EXCLUDED / SUPERSEDED | Removed PRD F-D1; original approved decision retained, not counted PASS. |
| OG-P177 | Vendors pay a monthly/half-yearly/yearly plan to use the platform. Plans scale by customer limit and feature set. | Partially Implemented | PARTIAL / automatic payment blocked | Manual allotment/extension and four-tier entitlements tested. Cashfree checkout/activation unimplemented; billing channel/configuration unresolved (T-188). |
| OG-P183 | BASIC | Implemented | PASS (bounded related assertions) | 25 related API assertions passed / 0 failed; plan-assignments.postgres.spec.ts, plan-admin.postgres.spec.ts, plans.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P188 | STANDARD | Implemented | PASS (bounded related assertions) | 25 related API assertions passed / 0 failed; plan-assignments.postgres.spec.ts, plan-admin.postgres.spec.ts, plans.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P193 | BUSINESS ★ | Implemented | PASS (bounded related assertions) | 25 related API assertions passed / 0 failed; plan-assignments.postgres.spec.ts, plan-admin.postgres.spec.ts, plans.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P198 | PREMIUM | Implemented | PASS (bounded related assertions) | 25 related API assertions passed / 0 failed; plan-assignments.postgres.spec.ts, plan-admin.postgres.spec.ts, plans.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P203 | Feature progression: Basic Order Management → Customer Subscription + Delivery Management → Auto-Accept + Stock + Advanced Reports → Wallet/Settlement + Priority Support + Complete Management. | Partially Implemented | PARTIAL — related tests only | 25 related API assertions passed / 0 failed; plan-assignments.postgres.spec.ts, plan-admin.postgres.spec.ts, plans.postgres.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P205 | The Customer App (SupplyMate) is the buyer-facing application. It allows households to discover local vendors, place milk/water/tiffin/grocery orders, manage subscriptions, track deliveries, maintain personal Khata, and access utility services. | Partially Implemented | PARTIAL — related tests only | Active Compound clause/integration gaps retained. |
| OG-P207 | Location selector (e.g. Bhopal) | Implemented | PASS (bounded related assertions) | 11 related API assertions passed / 0 failed; discovery.postgres.spec.ts, home.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P208 | Search bar for milk, water, grocery etc. | Implemented | PASS (bounded related assertions) | 11 related API assertions passed / 0 failed; discovery.postgres.spec.ts, home.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P209 | Hero banner: “Your Local Needs – One App” with Order Now CTA | Not Implemented | NOT IMPLEMENTED | Post-delivery SR-05 marketing; no execution claimed. |
| OG-P210 | Category grid: Milk & Dairy, Water Can, Tiffin, Laundry, Grocery, Fruits & Veg, Food & Restaurant, More | Partially Implemented | PARTIAL — related tests only | 11 related API assertions passed / 0 failed; discovery.postgres.spec.ts, home.postgres.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P211 | Today’s Delivery / Service list with status (Delivered / On the way / Scheduled) | Implemented | PASS (bounded related assertions) | 11 related API assertions passed / 0 failed; discovery.postgres.spec.ts, home.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P212 | Bottom Nav: Home / Khata / Money / Services / Profile | Partially Implemented | PARTIAL / DEFERRED portions | Money post-delivery SR-01 Approved deferred parts are not restored or counted PASS. |
| OG-P214 | Summary: Total Receivable, Total Payable, Net Balance | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; khata.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P215 | Tabs: All / Customers / Vendors | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; khata.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P216 | List of vendors/customers with balance (Receivable / Payable / Settled) | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; khata.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P217 | Add Entry button | Implemented | PASS (bounded related assertions) | 17 related API assertions passed / 0 failed; khata.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P219 | Month selector | Not Implemented | NOT IMPLEMENTED | Post-delivery SR-01; no execution claimed. |
| OG-P220 | Overview: Total Income, Total Expense, Net Saving | Not Implemented | NOT IMPLEMENTED | Post-delivery SR-01; no execution claimed. |
| OG-P221 | Expense Breakdown pie chart (Food, Transport, Home, Shopping, Bills, Others) | Not Implemented | NOT IMPLEMENTED | Post-delivery SR-01; no execution claimed. |
| OG-P222 | Recent Transactions list | Not Implemented | NOT IMPLEMENTED | Post-delivery SR-01; no execution claimed. |
| OG-P224 | Search services or vendors | Implemented | PASS (bounded related assertions) | 5 related API assertions passed / 0 failed; discovery.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P225 | Service categories: Milk & Dairy, Water Can, Tiffin, Laundry, Grocery, Fruits & Veg, Food & Restaurant, Medicines, Flowers, Newspaper, Home Services, Electricity, Gas & Fuel, Mobile Recharge, DTH Recharge, More | Partially Implemented | PARTIAL / DEFERRED portions | 5 related API assertions passed / 0 failed; discovery.postgres.spec.ts; full per-clause manual acceptance pending. Approved deferred parts are not restored or counted PASS. |
| OG-P226 | Promotional banner for local services | Not Implemented | NOT IMPLEMENTED | Post-delivery SR-05; no execution claimed. |
| OG-P228 | User photo, name, mobile, email | Implemented | PASS (bounded related assertions) | 5 related API assertions passed / 0 failed; profile.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P229 | Menu: My Orders, My Subscriptions, My Addresses, Payment Methods, My Khata Contacts, Reports & Insights, Notifications, Help & Support, Invite & Earn, App Settings, Language | Partially Implemented | PARTIAL / DEFERRED portions | 5 related API assertions passed / 0 failed; profile.postgres.spec.ts; full per-clause manual acceptance pending. Approved deferred parts are not restored or counted PASS. |
| OG-P231 | Vendor card: name, rating, distance, On-Time Delivery / Trusted badges | Partially Implemented | PARTIAL / DEFERRED portions | 49 related API assertions passed / 0 failed; subscription-generation.postgres.spec.ts, subscriptions.postgres.spec.ts, discovery.postgres.spec.ts, subscription-settings.postgres.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. Approved deferred parts are not restored or counted PASS. |
| OG-P232 | Tabs: Products / Subscription / Reviews | Partially Implemented | PARTIAL / DEFERRED portions | 49 related API assertions passed / 0 failed; subscription-generation.postgres.spec.ts, subscriptions.postgres.spec.ts, discovery.postgres.spec.ts, subscription-settings.postgres.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. Approved deferred parts are not restored or counted PASS. |
| OG-P233 | Product list with Add to Cart | Implemented | PASS (bounded related assertions) | 49 related API assertions passed / 0 failed; subscription-generation.postgres.spec.ts, subscriptions.postgres.spec.ts, discovery.postgres.spec.ts, subscription-settings.postgres.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. |
| OG-P234 | Subscription plans: 1 Litre Daily, 500 ml Daily, 2 Litre Daily, Custom Plan | Implemented | PASS (bounded related assertions) | 49 related API assertions passed / 0 failed; subscription-generation.postgres.spec.ts, subscriptions.postgres.spec.ts, discovery.postgres.spec.ts, subscription-settings.postgres.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. |
| OG-P235 | Features: Free delivery, Pause or skip anytime, Monthly billing, Manage from app | Partially Implemented | PARTIAL — related tests only | 49 related API assertions passed / 0 failed; subscription-generation.postgres.spec.ts, subscriptions.postgres.spec.ts, discovery.postgres.spec.ts, subscription-settings.postgres.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P236 | Start Subscription CTA | Implemented | PASS (bounded related assertions) | 49 related API assertions passed / 0 failed; subscription-generation.postgres.spec.ts, subscriptions.postgres.spec.ts, discovery.postgres.spec.ts, subscription-settings.postgres.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. |
| OG-P239 | Filters: All / Ongoing / Delivered / Cancelled | Implemented | PASS (bounded related assertions) | 61 related API assertions passed / 0 failed; subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, subscriptions.postgres.spec.ts, subscription-settings.postgres.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. |
| OG-P240 | Order cards with product icons, vendor, date, amount, status | Partially Implemented | PARTIAL — related tests only | 61 related API assertions passed / 0 failed; subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, subscriptions.postgres.spec.ts, subscription-settings.postgres.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P242 | Tabs: Milk & Dairy / Water Can | Partially Implemented | PARTIAL — related tests only | 61 related API assertions passed / 0 failed; subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, subscriptions.postgres.spec.ts, subscription-settings.postgres.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P243 | Select Water Type / Quantity | Partially Implemented | PARTIAL — related tests only | 61 related API assertions passed / 0 failed; subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, subscriptions.postgres.spec.ts, subscription-settings.postgres.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P244 | Delivery Frequency: One Time / Subscription | Implemented | PASS (bounded related assertions) | 61 related API assertions passed / 0 failed; subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, subscriptions.postgres.spec.ts, subscription-settings.postgres.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. |
| OG-P245 | Select Date & Time slot | Implemented | PASS (bounded related assertions) | 61 related API assertions passed / 0 failed; subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, subscriptions.postgres.spec.ts, subscription-settings.postgres.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. |
| OG-P246 | Add to Cart | Implemented | PASS (bounded related assertions) | 61 related API assertions passed / 0 failed; subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, subscriptions.postgres.spec.ts, subscription-settings.postgres.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. |
| OG-P249 | Tabs: All / Orders / Payments / Offers | Partially Implemented | PARTIAL / DEFERRED portions | 18 related API assertions passed / 0 failed; notifications.postgres.spec.ts, fcm.service.spec.ts; full per-clause manual acceptance pending. Approved deferred parts are not restored or counted PASS. |
| OG-P250 | Types: Delivery on the way, Order delivered, Payment received, Upcoming Tiffin, Special Offer, Subscription renewed | Partially Implemented | PARTIAL — related tests only | 18 related API assertions passed / 0 failed; notifications.postgres.spec.ts, fcm.service.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P252 | List of saved addresses (Home, Office, Parents Home) with Edit | Implemented | PASS (bounded related assertions) | 7 related API assertions passed / 0 failed; addresses.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P253 | Add New address | Implemented | PASS (bounded related assertions) | 7 related API assertions passed / 0 failed; addresses.postgres.spec.ts; full per-clause manual acceptance pending. |
| OG-P255 | Categories: Mobile Recharge, DTH Recharge, Electricity Bill, Gas Cylinder, Water Bill, Broadband, Landline, Insurance, Credit Card, Loan EMI, Municipal Tax, FASTag, Education Fees, Hospital, Recurring Bills, More | Not Implemented | NOT IMPLEMENTED | Post-delivery SR-02; no execution claimed. |
| OG-P257 | Search / Voice Order / Image to Order | Partially Implemented | PARTIAL / DEFERRED portions | Recognition post-delivery SR-01 Approved deferred parts are not restored or counted PASS. |
| OG-P258 | Voice: Tap and speak grocery list (multi-language support) | Not Implemented | NOT IMPLEMENTED | Post-delivery SR-01; English-only baseline; no execution claimed. |
| OG-P259 | Detected Items list with quantity adjusters | Not Implemented | NOT IMPLEMENTED | Post-delivery SR-01; no execution claimed. |
| OG-P260 | Add All to Cart | Not Implemented | NOT IMPLEMENTED | Post-delivery SR-01; no execution claimed. |
| OG-P263 | Registration → OTP → Category → Business Info → KYC + Bank → Dashboard | Partially Implemented | PARTIAL / production KMS blocked | 121 related API assertions passed / 0 failed; vendors.postgres.spec.ts, subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, kyc.postgres.spec.ts, subscriptions.postgres.spec.ts, deliveries.postgres.spec.ts, sales.postgres.spec.ts, report-exports.postgres.spec.ts, subscription-settings.postgres.spec.ts, reports.postgres.spec.ts, report-csv.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. Manual development/test path exercised; production KMS and automatic provider remain unverified. |
| OG-P264 | Add Product → Product List → Stock management | Implemented | PASS (bounded related assertions) | 121 related API assertions passed / 0 failed; vendors.postgres.spec.ts, subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, kyc.postgres.spec.ts, subscriptions.postgres.spec.ts, deliveries.postgres.spec.ts, sales.postgres.spec.ts, report-exports.postgres.spec.ts, subscription-settings.postgres.spec.ts, reports.postgres.spec.ts, report-csv.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. ADR-039: BASIC/STANDARD untracked commerce; BUSINESS/PREMIUM inventory; previous dead end fixed. |
| OG-P265 | Receive Order → Accept / Reject → Start Delivery → Mark Delivered | Partially Implemented | PARTIAL — related tests only | 121 related API assertions passed / 0 failed; vendors.postgres.spec.ts, subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, kyc.postgres.spec.ts, subscriptions.postgres.spec.ts, deliveries.postgres.spec.ts, sales.postgres.spec.ts, report-exports.postgres.spec.ts, subscription-settings.postgres.spec.ts, reports.postgres.spec.ts, report-csv.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P266 | Create Subscription for customer → Auto daily orders | Implemented | PASS (bounded related assertions) | 121 related API assertions passed / 0 failed; vendors.postgres.spec.ts, subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, kyc.postgres.spec.ts, subscriptions.postgres.spec.ts, deliveries.postgres.spec.ts, sales.postgres.spec.ts, report-exports.postgres.spec.ts, subscription-settings.postgres.spec.ts, reports.postgres.spec.ts, report-csv.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. |
| OG-P267 | Quick Sale (POS) for walk-in customers | Partially Implemented | PARTIAL — related tests only | 121 related API assertions passed / 0 failed; vendors.postgres.spec.ts, subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, kyc.postgres.spec.ts, subscriptions.postgres.spec.ts, deliveries.postgres.spec.ts, sales.postgres.spec.ts, report-exports.postgres.spec.ts, subscription-settings.postgres.spec.ts, reports.postgres.spec.ts, report-csv.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. Compound clause/integration gaps retained. |
| OG-P268 | Mark Holiday / Pause Delivery → Auto-stop subscription orders | Implemented | PASS (bounded related assertions) | 121 related API assertions passed / 0 failed; vendors.postgres.spec.ts, subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, kyc.postgres.spec.ts, subscriptions.postgres.spec.ts, deliveries.postgres.spec.ts, sales.postgres.spec.ts, report-exports.postgres.spec.ts, subscription-settings.postgres.spec.ts, reports.postgres.spec.ts, report-csv.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. |
| OG-P269 | View Reports → Download | Implemented | PASS (bounded related assertions) | 121 related API assertions passed / 0 failed; vendors.postgres.spec.ts, subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, kyc.postgres.spec.ts, subscriptions.postgres.spec.ts, deliveries.postgres.spec.ts, sales.postgres.spec.ts, report-exports.postgres.spec.ts, subscription-settings.postgres.spec.ts, reports.postgres.spec.ts, report-csv.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. |
| OG-P270 | Collect Payment → Settle to Bank | Not Applicable | EXCLUDED / SUPERSEDED | Direct payments ADR-008; original approved decision retained, not counted PASS. |
| OG-P272 | Home → Select Category (Milk) → Vendor List → Vendor Details → Add to Cart / Start Subscription | Implemented | PASS (bounded related assertions) | 106 related API assertions passed / 0 failed; subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, subscriptions.postgres.spec.ts, discovery.postgres.spec.ts, khata.postgres.spec.ts, deliveries.postgres.spec.ts, addresses.postgres.spec.ts, subscription-settings.postgres.spec.ts, home.postgres.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. |
| OG-P273 | Place One-time Order or Subscription | Implemented | PASS (bounded related assertions) | 106 related API assertions passed / 0 failed; subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, subscriptions.postgres.spec.ts, discovery.postgres.spec.ts, khata.postgres.spec.ts, deliveries.postgres.spec.ts, addresses.postgres.spec.ts, subscription-settings.postgres.spec.ts, home.postgres.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. |
| OG-P274 | Track Today’s Delivery status on Home | Implemented | PASS (bounded related assertions) | 106 related API assertions passed / 0 failed; subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, subscriptions.postgres.spec.ts, discovery.postgres.spec.ts, khata.postgres.spec.ts, deliveries.postgres.spec.ts, addresses.postgres.spec.ts, subscription-settings.postgres.spec.ts, home.postgres.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. |
| OG-P275 | View My Orders & Notifications | Implemented | PASS (bounded related assertions) | 106 related API assertions passed / 0 failed; subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, subscriptions.postgres.spec.ts, discovery.postgres.spec.ts, khata.postgres.spec.ts, deliveries.postgres.spec.ts, addresses.postgres.spec.ts, subscription-settings.postgres.spec.ts, home.postgres.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. |
| OG-P276 | Manage Addresses & Payment Methods | Partially Implemented | PARTIAL / DEFERRED portions | 106 related API assertions passed / 0 failed; subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, subscriptions.postgres.spec.ts, discovery.postgres.spec.ts, khata.postgres.spec.ts, deliveries.postgres.spec.ts, addresses.postgres.spec.ts, subscription-settings.postgres.spec.ts, home.postgres.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. Approved deferred parts are not restored or counted PASS. |
| OG-P277 | Khata – track payable/receivable with vendors | Implemented | PASS (bounded related assertions) | 106 related API assertions passed / 0 failed; subscription-generation.postgres.spec.ts, orders.postgres.spec.ts, subscriptions.postgres.spec.ts, discovery.postgres.spec.ts, khata.postgres.spec.ts, deliveries.postgres.spec.ts, addresses.postgres.spec.ts, subscription-settings.postgres.spec.ts, home.postgres.spec.ts, subscription-generation.policy.spec.ts, subscription-settings.spec.ts, subscription-policy.spec.ts; full per-clause manual acceptance pending. |
| OG-P278 | Bill Payments & Grocery Voice/Image Order | Not Implemented | NOT IMPLEMENTED | Post-delivery SR-01/02; no execution claimed. |
| OG-P280 | Primary Brand Color: Blue (#1E88E5 range) with Green accent for CTAs and success states | Not Applicable | PARTIAL / manual visual acceptance pending | Flutter UI/accessibility assertions and Android build exist; this regression does not prove every mockup/screen visual match. |
| OG-P281 | Header style: Gradient blue/green with milk bottle & cow illustrations | Not Applicable | PARTIAL / manual visual acceptance pending | Flutter UI/accessibility assertions and Android build exist; this regression does not prove every mockup/screen visual match. |
| OG-P282 | Cards: Soft rounded corners, light pastel background colors for metric tiles | Implemented | PARTIAL / manual visual acceptance pending | Flutter UI/accessibility assertions and Android build exist; this regression does not prove every mockup/screen visual match. |
| OG-P283 | Status badges: Green (Active/Verified/Delivered), Orange (Pending/New), Red (Cancelled/Inactive) | Implemented | PARTIAL / manual visual acceptance pending | Flutter UI/accessibility assertions and Android build exist; this regression does not prove every mockup/screen visual match. |
| OG-P284 | Bottom navigation consistent across both apps | Implemented | PARTIAL / manual visual acceptance pending | Flutter UI/accessibility assertions and Android build exist; this regression does not prove every mockup/screen visual match. |
| OG-P285 | Typography: Clean sans-serif, clear hierarchy for mobile readability | Implemented | PARTIAL / manual visual acceptance pending | Flutter UI/accessibility assertions and Android build exist; this regression does not prove every mockup/screen visual match. |
| OG-P286 | Icons: Line + filled style, color-coded by function | Implemented | PARTIAL / manual visual acceptance pending | Flutter UI/accessibility assertions and Android build exist; this regression does not prove every mockup/screen visual match. |
| OG-P288 | Mobile: Flutter or React Native (cross-platform) | Implemented | NOT VERIFIED (no complete directly mapped journey) | Suggested choice resolved |
| OG-P289 | Backend: Node.js / NestJS or Laravel + PostgreSQL | Implemented | NOT VERIFIED (no complete directly mapped journey) | Suggested choice resolved |
| OG-P290 | Real-time: Firebase Cloud Messaging / WebSockets for order & delivery updates | Partially Implemented | PARTIAL — related tests only | Active Compound clause/integration gaps retained. |
| OG-P291 | Payments: Razorpay / Cashfree (UPI, Cash, Wallet) | Not Applicable | EXCLUDED / SUPERSEDED | ADR-008 / SR-03; original approved decision retained, not counted PASS. |
| OG-P292 | KYC: Aadhaar & PAN verification APIs (DigiLocker / third-party) | Not Implemented | NOT IMPLEMENTED / BLOCKED | Restored active scope under ADR-038: Cashfree PAN + hosted DigiLocker selected. Not deferred now; provider integration/configuration/KMS and real sandbox checks pending (T-188). |
| OG-P293 | Maps & Delivery: Google Maps / MapmyIndia for address & routing | Not Implemented | NOT IMPLEMENTED | Post-delivery SR-04; no execution claimed. |
| OG-P294 | Storage: AWS S3 / Cloudinary for product & document images | Not Applicable | EXCLUDED / SUPERSEDED | ADR-023 local storage; original approved decision retained, not counted PASS. |
| OG-P295 | Analytics: Mixpanel / Firebase Analytics + custom reporting dashboard | Partially Implemented | PARTIAL / DEFERRED portions | Post-delivery SR-06 advanced analytics Approved deferred parts are not restored or counted PASS. |
| OG-P297 | Vendor: Number of active vendors, Average orders per vendor/day, Subscription conversion rate, Stock-out incidents, Plan upgrade rate | Partially Implemented | PARTIAL / DEFERRED portions | Advanced analytics SR-06 Approved deferred parts are not restored or counted PASS. |
| OG-P298 | Customer: DAU/MAU, Subscription retention, Order frequency, Khata usage, NPS / App rating | Partially Implemented | PARTIAL / DEFERRED portions | Advanced analytics/reviews SR-05/06 Approved deferred parts are not restored or counted PASS. |
| OG-P299 | Platform: GMV, Take-rate, Delivery success rate, Payment settlement time | Partially Implemented | PARTIAL — related tests only | Mixed active and N/A ADR-008 Compound clause/integration gaps retained. |

Final implementation classifications (not a completion percentage): Implemented: 124, Not Applicable: 8, Not Implemented: 14, Partially Implemented: 57. Total: 203.

Video gate: HOLD. Required legal publication, production KMS and unimplemented automatic KYC/paid-plan paths remain critical blockers; real provider and full physical/manual acceptance are not certified. Existing manual operations do not require Cashfree keys in development/test, but that is not production KYC readiness.
