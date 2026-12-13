# Application-wide compact layout audit

13 December 2026. Scope: existing active Vendor, Customer, shared mobile and Admin views. No APK was built, exported or packaged for this task. Earlier APKs predate these source changes.

**100 screen/route-mode entries reviewed: 80 mobile and 20 Admin. 41 entries improved; 59 intentionally left unchanged.** The count follows the existing canonical screen IDs plus concrete route/dialog extensions; it includes shared screens listed per role and grouped route modes, not 100 unique widget classes or 100 live-device PASS results. Nine deferred Customer entries, three deferred Admin entries and the retired language screen are excluded. The new Vendor-on-behalf order page is included.

## Review method and limits

Subsequent direct login-screenshot follow-up supersedes this audit's earlier
S-COM-03 "Unchanged" decision. See
[login layout fix](docs/07-testing/T186_LOGIN_LAYOUT_FIX.md). The totals above
remain the dispositions of the compact-audit task, rather than cumulative
counts for later requests. Both phases remain source-only with no new APK.

Audited current route/page/component source against the existing screen inventory and the user-provided spacing example. Compared padding, gaps, repeated metadata, button sizing, card structure and responsive fallbacks. Source review is application-wide; runtime coverage is reported separately in the validation section. Existing controllers, callbacks, validators, permissions, state handling and data remain authoritative. Income/expense and bill-payment screens without active routes remain deferred; personal Khata and recorded collections are reviewed instead.

## Shared improvements

- `SbActionGroup`: related actions wrap inline on ordinary screens, stack at large text/narrow widths, retain loading/disabled states and minimum 48dp targets.
- `SbAdaptiveRow` / `SbCompactCard`: information and actions share a row when readable, with a vertical fallback and no field truncation.
- Order cards: number/status header, amount/View action inline, 12dp padding, 6dp internal gaps, smaller decorative progress and reduced outer gap.
- Record pages explicitly opt into 8dp item rhythm; default list/form spacing is unchanged.
- Compact welcome/hero/metric surfaces; preserve all unique data and merge duplicate Vendor sales display into its existing clickable summary.
- Notifications/financial lists keep full text and labels while reducing row padding; related date/type/amount metadata wraps inline.

## Screen-by-screen dispositions

| ID | Screen / mode | Result | Layout decision |
|---|---|---|---|
| S-COM-01 | Startup / splash | Unchanged | Startup and recovery are intentionally simple; no repeated record cards. |
| S-COM-03 | Mobile login / registration | Unchanged | Login/consent form spacing supports input, legal text and primary action. |
| S-COM-04 | OTP | Unchanged | OTP entry/resend uses necessary touch and validation space. |
| S-COM-05 | Choose role / switch role | Unchanged | Role choices and role-confirmation screen retain clear separate actions. |
| S-COM-06 | Force update | Unchanged | Force-update safety gate is a readable single-purpose state. |
| S-COM-07 | Maintenance / no service | Unchanged | Maintenance/loading/retry gate is a readable single-purpose state. |
| S-COM-08 | Legal document / FAQ entry | Improved | Group legal Terms/Privacy selectors and Help pagination/contact actions; document/FAQ text remains readable. |
| S-COM-09 | Notification permission explanation | Unchanged | Permission explanation and native enablement confirmation need readable copy. |
| S-COM-10 | Account deletion | Unchanged | Destructive account deletion retains confirmation, warning and validation space. |
| S-V-01 | Business category | Unchanged | Category onboarding choices already use compact selectable controls. |
| S-V-02 | Business information | Unchanged | Business input form preserves labels, validation and keyboard space. |
| S-V-03 | KYC and bank details | Unchanged | KYC/upload/bank form and masking previews require readable safety space. |
| S-V-04 | Verification status | Unchanged | Verification status/warnings and retry are meaningful state information. |
| S-V-05 | Vendor dashboard | Improved | Compact welcome and sales summaries; 12dp metric padding, 88dp minimum; merge duplicate sales tile into existing clickable sales summary; 8dp record rhythm. |
| S-V-06 | Products list | Unchanged | Existing thumbnail/detail row and labelled 48dp edit/stock/delete rail are already compact; no added action row. |
| S-V-07 | Add/edit product | Unchanged | Product editor fields/validation and primary save are adequately spaced. |
| S-V-08 | Vendor orders list | Improved | Order number/status header; amount and View order inline; 3dp progress; 12dp card padding and 6dp internal gaps. |
| S-V-09 | Vendor order detail | Improved | Related status actions inline with 48dp targets; narrower section rhythm; all bill/contact/timeline data retained. |
| S-V-10 | Reject/fail/collection sheets | Unchanged | Reject/fail/collection modal inputs retain validation and accessible confirmation actions. |
| S-V-11 | Quick Sale / POS | Improved | POS product details and Add inline; retain quantity/rate/payment form fields and receipt/outbox behavior. |
| S-V-12 | Customers list | Improved | Status/link information and View customer inline; compact list panels and record gaps. |
| S-V-13 | Add/edit customer | Unchanged | Customer editor form preserves optional fields, validation and primary save. |
| S-V-14 | Customer detail | Improved | Call/Edit/status controls use adaptive action group; reduce unnecessary gap before existing order creation action. |
| S-V-15 | Create/edit recurring subscription | Unchanged | Recurring setup/edit needs readable quantity/date/weekday/payment controls. |
| S-V-16 | Delivery list and detail | Improved | Call/pack/start/delivered/failure actions share an adaptive group; all address/product/payment data remains. |
| S-V-17 | Vendor reports | Improved | Compact metric surfaces; date presets and pagination inline; CSV actions and readable tables preserved. |
| S-V-18 | Vendor notifications | Improved | Read-all/Clear inline; notification row padding 16 to 8dp and body gaps 8 to 4dp. |
| S-V-19 | More menu | Unchanged | Existing icon menu rows are already compact and consistent. |
| S-V-20 | Vendor settings menu | Unchanged | Existing settings menu rows are already compact and accessible. |
| S-V-21 | Subscription settings/limits | Unchanged | Subscription policy/limit inputs need readable labels and entitlement warnings. |
| S-V-22 | Availability and holidays | Improved | Pause/Resume inline; 8dp record rhythm; holiday forms/confirmations unchanged. |
| S-V-23 | Khata accounts | Improved | 12/8dp compact summary/list rhythm, account row padding 16 to 8dp; labelled financial balances wrap inline. |
| S-V-24 | Customer ledger detail | Improved | Entry date/type/amount wrap together; retain original notes, reversal references and permissions. |
| S-V-25 | Record payment / opening / reversal form | Unchanged | Payment/opening/reversal forms preserve money/date/reason validation and confirmation. |
| S-V-26 | Payments, collections and claim decisions | Improved | Collection row padding reduced; pending claim Confirm/Reject grouped; all audit/payment references retained. |
| S-V-27 | SaaS plan catalog | Unchanged | Plan catalog needs readable tier/duration/entitlement information; no decorative media to remove. |
| S-V-28 | Current plan / validity / renewal guidance | Unchanged | Current-plan validity/limits/features are distinct policy information, not redundant metrics. |
| S-V-29 | Vendor Help/FAQ | Improved | Help pagination/contact actions grouped; FAQ expansion and support availability unchanged. |
| S-V-30 | Service area | Unchanged | Coverage/radius/location form preserves validity hints and field space. |
| S-V-31 | Delivery configuration | Unchanged | Per-slot cutoff and charge fields preserve 48dp inputs and validation messages. |
| S-V-32 | Notification preferences | Unchanged | Notification preference switch rows already have correct touch targets. |
| S-V-33 | Profile / business / KYC edit | Improved | Shared profile-photo Choose/Remove actions grouped only; business/KYC inputs, warnings and spacing preserved. |
| S-V-34 | Sync queue | Improved | Delivery queue inherits 8dp page rhythm; pending/rejected/retry/discard behavior retained; POS queue unchanged. |
| S-V-35 | Stock adjustment | Unchanged | Stock adjustment quantity/reason form has no unnecessary record layout. |
| S-C-01 | Customer home | Improved | Compact welcome panel and delivery panels; 8dp record rhythm; category/search/link behavior retained. |
| S-C-02 | Location picker | Unchanged | Location form/GPS fallback preserves coordinate/pincode validation. |
| S-C-03 | Search | Improved | Search-result information and Open vendor inline on a 12dp compact surface. |
| S-C-04 | Services directory | Unchanged | Recently simplified category tiles are already compact; no nested-card regression. |
| S-C-05 | Vendor discovery list | Improved | Replace repeated 84dp decorative strip with a 40dp inline shop icon; retain favorite, distance, badges and Open vendor. |
| S-C-06 | Vendor details | Improved | 8dp page rhythm; existing Products/Subscription tab contents use compact records; About text preserved. |
| S-C-07 | Vendor products | Improved | Name/price/pack and Open product aligned using the responsive compact-card component. |
| S-C-08 | Product detail | Unchanged | Product image, pack/MOQ and quantity controls are useful detail content; no compression needed. |
| S-C-09 | Subscription options | Unchanged | Plan price/quantity choices remain readable; no duplicate decorative header. |
| S-C-10 | Customer subscription setup/edit | Unchanged | Recurring quantity/weekday/date/payment editor fields retain their readable layout. |
| S-C-11 | Cart and checkout | Improved | Quantity controls stay together; Remove shares adaptive action area; all checkout fields, totals and submission review preserved. |
| S-C-12 | Place new order | Improved | Product/price/quantity controls and Add to cart inline in compact cards; limits/replacement confirmation unchanged. |
| S-C-13 | My orders | Improved | Shared compact order cards retain number, date/slot, status, amount, progress and View action. |
| S-C-14 | Order tracking/detail | Improved | Compact page rhythm and existing conditional action group; contact, total, tracking and cancellation/reorder preserved. |
| S-C-15 | My subscriptions | Improved | Subscription list vertical padding 16 to 8dp and 8dp record rhythm. |
| S-C-16 | Subscription manage / statement | Improved | Edit/pause/resume/skip/cancel grouped adaptively; statements retain all amounts/dates. |
| S-C-17 | Customer Khata | Improved | Compact account row padding; preserve original financial-summary page spacing after accessibility checks; retain all filters/payment behavior. |
| S-C-18 | Vendor ledger | Improved | Entry date/type/amount wrap together; payment-claim row padding reduced; original summary spacing, provenance and notes preserved. |
| S-C-19 | Personal contact/entry editor | Improved | Personal entry Edit/Delete inline; editor fields and deletion confirmation unchanged. |
| S-C-20 | Settle payment / claim / UPI QR | Improved | Copy/Paid/Not-paid review actions grouped; QR size, UPI text, claim form and payment semantics unchanged. |
| S-C-26 | Customer notifications | Improved | Shared compact notification controls and rows; preference switches retain their touch targets. |
| S-C-27 | Customer profile | Unchanged | Existing profile summary and icon menu rows are already balanced. |
| S-C-28 | Saved addresses | Improved | 12dp address cards with grouped Edit/Default/Delete; full address/coordinates remain visible. |
| S-C-29 | Address add/edit | Unchanged | Address form preserves all fields, validation and keyboard behavior. |
| S-C-33 | Customer app settings | Unchanged | Account/app settings retain readable switches, legal and destructive controls. |
| S-C-34 | Customer Help/FAQ | Improved | Help pagination/contact actions inline; existing FAQ expansion and text retained. |
| S-C-36 | Edit profile | Improved | Choose/Remove photo actions grouped; name/email/photo validations and save flow unchanged. |
| S-C-37 | Favorites | Improved | Same compact vendor cards as discovery, preserving favorite removal and cursor pagination. |
| S-C-38 | Link Vendor account prompt | Improved | Accept/Decline grouped per Vendor; consent text, confirmation, pending retry and current-role guards preserved. |
| S-A-01 | Admin login / TOTP enrollment and verify | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| S-A-02 | Admin dashboard | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| S-A-03 | KYC queue | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| S-A-04 | KYC case / document viewer / decision | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| S-A-05 | Vendor management list | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| S-A-06 | Vendor management detail | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| S-A-07 | Customer management list/detail | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| S-A-08 | Categories | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| S-A-09 | Plans catalog editor | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| S-A-10 | Vendor plan assignment / extension / history | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| S-A-12 | CMS / FAQ / legal versions | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| S-A-13 | App configuration / flags | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| S-A-16 | Audit log viewer | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| S-A-17 | Admin account management | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| S-A-18 | Privacy requests / holds / exports | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| S-A-19 | Platform CSV export | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| X-COM-01 | Auth session settings | Unchanged | Session/role/logout/retry controls retain safe separation and existing navigation. |
| X-V-01 | Vendor recurring list/detail/request approval | Improved | 12dp/6dp recurring-list cards; grouped detail approval/rejection/reducing actions; editor inputs unchanged. |
| X-V-02 | Vendor payment UPI publication | Unchanged | UPI publication is a financial input form; readable validation retained. |
| X-V-03 | Document masking / preview | Unchanged | Document masking/preview dimensions serve a privacy function and are unchanged. |
| X-V-04 | Dashboard product/customer filtered lists | Improved | Filtered order/customer views inherit their compact owning pages; existing product row retained. |
| X-COM-02 | About application | Unchanged | About/version/legal information has no repeated oversized cards. |
| X-A-01 | Admin workspace / permission menu | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| X-A-02 | Admin authentication redirect/expired state | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| X-A-03 | Management mutation retry | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| X-A-04 | Plan mutation retry | Unchanged | Existing responsive Admin table/form/toolbar layout is already compact; no mobile-style compression or source edits. |
| X-V-05 | Vendor creates order for Customer / receipt | Improved | Successful receipt View order/Start another grouped; address/items/review fields and typed go navigation unchanged. |

## Source traceability

| ID | Navigation | Owning source evidence |
|---|---|---|
| S-COM-01 | `Launch → /splash` | [apps/mobile/lib/core/config/config_pages.dart](apps/mobile/lib/core/config/config_pages.dart) |
| S-COM-03 | `/login` | [apps/mobile/lib/features/auth/auth_pages.dart](apps/mobile/lib/features/auth/auth_pages.dart) |
| S-COM-04 | `/otp` | [apps/mobile/lib/features/auth/auth_pages.dart](apps/mobile/lib/features/auth/auth_pages.dart) |
| S-COM-05 | `/role; /common/switch-role` | [apps/mobile/lib/features/auth/auth_pages.dart](apps/mobile/lib/features/auth/auth_pages.dart) |
| S-COM-06 | `ConfigGate over /common/update` | [apps/mobile/lib/core/config/config_pages.dart](apps/mobile/lib/core/config/config_pages.dart) |
| S-COM-07 | `No dedicated implemented maintenance route` | [apps/mobile/lib/core/config/config_pages.dart](apps/mobile/lib/core/config/config_pages.dart) |
| S-COM-08 | `/common/legal; /account/legal/:type; /account/help` | [apps/mobile/lib/features/help/help_page.dart](apps/mobile/lib/features/help/help_page.dart) |
| S-COM-09 | `Notifications → Enable → confirmation dialog` | [apps/mobile/lib/features/notifications/notifications_page.dart](apps/mobile/lib/features/notifications/notifications_page.dart) |
| S-COM-10 | `/account/delete` | [apps/mobile/lib/features/privacy/account_deletion.dart](apps/mobile/lib/features/privacy/account_deletion.dart) |
| S-V-01 | `Vendor selected → /vendor/onboarding/category` | [apps/mobile/lib/features/onboarding/onboarding_pages.dart](apps/mobile/lib/features/onboarding/onboarding_pages.dart) |
| S-V-02 | `/vendor/onboarding/business` | [apps/mobile/lib/features/onboarding/onboarding_pages.dart](apps/mobile/lib/features/onboarding/onboarding_pages.dart) |
| S-V-03 | `/vendor/onboarding/kyc` | [apps/mobile/lib/features/onboarding/onboarding_pages.dart](apps/mobile/lib/features/onboarding/onboarding_pages.dart) |
| S-V-04 | `/vendor/onboarding/status; Dashboard status link` | [apps/mobile/lib/features/onboarding/onboarding_pages.dart](apps/mobile/lib/features/onboarding/onboarding_pages.dart) |
| S-V-05 | `/vendor/home` | [apps/mobile/lib/features/dashboard/dashboard_page.dart](apps/mobile/lib/features/dashboard/dashboard_page.dart) |
| S-V-06 | `/vendor/products` | [apps/mobile/lib/features/products/products_page.dart](apps/mobile/lib/features/products/products_page.dart) |
| S-V-07 | `Products → ProductEditor modal; /vendor/products/new wrapper` | [apps/mobile/lib/features/products/products_page.dart](apps/mobile/lib/features/products/products_page.dart) |
| S-V-08 | `/vendor/orders; /vendor/dashboard-orders?filter=&date=` | [apps/mobile/lib/features/orders/orders_pages.dart](apps/mobile/lib/features/orders/orders_pages.dart) |
| S-V-09 | `/vendor/orders/:id` | [apps/mobile/lib/features/orders/orders_pages.dart](apps/mobile/lib/features/orders/orders_pages.dart) |
| S-V-10 | `Order or delivery detail → modal/bottom sheet` | [apps/mobile/lib/features/orders/orders_pages.dart](apps/mobile/lib/features/orders/orders_pages.dart) |
| S-V-11 | `/vendor/sales` | [apps/mobile/lib/features/sales/sales_page.dart](apps/mobile/lib/features/sales/sales_page.dart) |
| S-V-12 | `/vendor/customers` | [apps/mobile/lib/features/customers/customers_page.dart](apps/mobile/lib/features/customers/customers_page.dart) |
| S-V-13 | `/vendor/customers/new; /vendor/customers/:id/edit` | [apps/mobile/lib/features/customers/customers_page.dart](apps/mobile/lib/features/customers/customers_page.dart) |
| S-V-14 | `/vendor/customers/:id` | [apps/mobile/lib/features/customers/customers_page.dart](apps/mobile/lib/features/customers/customers_page.dart) |
| S-V-15 | `/vendor/subscriptions → editor; customer-specific recurring detail → edit` | [apps/mobile/lib/features/subscriptions/vendor_subscriptions_pages.dart](apps/mobile/lib/features/subscriptions/vendor_subscriptions_pages.dart) |
| S-V-16 | `/vendor/deliveries` | [apps/mobile/lib/features/deliveries/deliveries_pages.dart](apps/mobile/lib/features/deliveries/deliveries_pages.dart) |
| S-V-17 | `/vendor/reports; optional initial date` | [apps/mobile/lib/features/reports/reports_page.dart](apps/mobile/lib/features/reports/reports_page.dart) |
| S-V-18 | `/common/notifications while VENDOR` | [apps/mobile/lib/features/notifications/notifications_page.dart](apps/mobile/lib/features/notifications/notifications_page.dart) |
| S-V-19 | `/vendor/more` | [apps/mobile/lib/features/dashboard/dashboard_page.dart](apps/mobile/lib/features/dashboard/dashboard_page.dart) |
| S-V-20 | `/vendor/settings` | [apps/mobile/lib/features/settings/vendor_settings_page.dart](apps/mobile/lib/features/settings/vendor_settings_page.dart) |
| S-V-21 | `/vendor/subscription-settings` | [apps/mobile/lib/features/subscriptions/vendor_subscriptions_pages.dart](apps/mobile/lib/features/subscriptions/vendor_subscriptions_pages.dart) |
| S-V-22 | `/vendor/availability` | [apps/mobile/lib/features/availability/availability_page.dart](apps/mobile/lib/features/availability/availability_page.dart) |
| S-V-23 | `/vendor/khata` | [apps/mobile/lib/features/khata/vendor_khata_page.dart](apps/mobile/lib/features/khata/vendor_khata_page.dart) |
| S-V-24 | `/vendor/khata/:vendorCustomerId` | [apps/mobile/lib/features/khata/vendor_khata_page.dart](apps/mobile/lib/features/khata/vendor_khata_page.dart) |
| S-V-25 | `Khata → _KhataForm dialog` | [apps/mobile/lib/features/khata/vendor_khata_page.dart](apps/mobile/lib/features/khata/vendor_khata_page.dart) |
| S-V-26 | `/vendor/payments; Khata pending claims` | [apps/mobile/lib/features/khata/vendor_khata_page.dart](apps/mobile/lib/features/khata/vendor_khata_page.dart) |
| S-V-27 | `/vendor/plans` | [apps/mobile/lib/features/plans/plans_page.dart](apps/mobile/lib/features/plans/plans_page.dart) |
| S-V-28 | `/vendor/plans current-assignment section` | [apps/mobile/lib/features/plans/plans_page.dart](apps/mobile/lib/features/plans/plans_page.dart) |
| S-V-29 | `/account/help` | [apps/mobile/lib/features/help/help_page.dart](apps/mobile/lib/features/help/help_page.dart) |
| S-V-30 | `/vendor/service-area` | [apps/mobile/lib/features/settings/vendor_settings_page.dart](apps/mobile/lib/features/settings/vendor_settings_page.dart) |
| S-V-31 | `/vendor/settings/delivery` | [apps/mobile/lib/features/settings/vendor_settings_page.dart](apps/mobile/lib/features/settings/vendor_settings_page.dart) |
| S-V-32 | `/common/notifications preferences section` | [apps/mobile/lib/features/notifications/notifications_page.dart](apps/mobile/lib/features/notifications/notifications_page.dart) |
| S-V-33 | `/account/profile/edit; /vendor/settings/business; /vendor/settings/kyc` | [apps/mobile/lib/features/settings/vendor_settings_page.dart](apps/mobile/lib/features/settings/vendor_settings_page.dart) |
| S-V-34 | `/vendor/sync-queue; POS pending queue` | [apps/mobile/lib/features/deliveries/deliveries_pages.dart](apps/mobile/lib/features/deliveries/deliveries_pages.dart) |
| S-V-35 | `Products → StockAdjustmentDialog` | [apps/mobile/lib/features/products/products_page.dart](apps/mobile/lib/features/products/products_page.dart) |
| S-C-01 | `/customer/home` | [apps/mobile/lib/features/home/home_page.dart](apps/mobile/lib/features/home/home_page.dart) |
| S-C-02 | `/customer/location` | [apps/mobile/lib/features/home/home_page.dart](apps/mobile/lib/features/home/home_page.dart) |
| S-C-03 | `/customer/search; optional category query` | [apps/mobile/lib/features/discovery/discovery_page.dart](apps/mobile/lib/features/discovery/discovery_page.dart) |
| S-C-04 | `/customer/services` | [apps/mobile/lib/features/home/home_page.dart](apps/mobile/lib/features/home/home_page.dart) |
| S-C-05 | `/customer/vendors; category query` | [apps/mobile/lib/features/discovery/discovery_page.dart](apps/mobile/lib/features/discovery/discovery_page.dart) |
| S-C-06 | `/customer/home/vendors/:id` | [apps/mobile/lib/features/discovery/discovery_page.dart](apps/mobile/lib/features/discovery/discovery_page.dart) |
| S-C-07 | `Vendor detail Products tab` | [apps/mobile/lib/features/discovery/discovery_page.dart](apps/mobile/lib/features/discovery/discovery_page.dart) |
| S-C-08 | `/customer/home/vendors/:id/products/:productId` | [apps/mobile/lib/features/discovery/discovery_page.dart](apps/mobile/lib/features/discovery/discovery_page.dart) |
| S-C-09 | `/customer/vendors/:id/subscription-plans` | [apps/mobile/lib/features/subscriptions/customer_subscriptions_pages.dart](apps/mobile/lib/features/subscriptions/customer_subscriptions_pages.dart) |
| S-C-10 | `Subscription options/list/detail → CustomerSubscriptionEditor` | [apps/mobile/lib/features/subscriptions/customer_subscriptions_pages.dart](apps/mobile/lib/features/subscriptions/customer_subscriptions_pages.dart) |
| S-C-11 | `/customer/cart` | [apps/mobile/lib/features/checkout/checkout_page.dart](apps/mobile/lib/features/checkout/checkout_page.dart) |
| S-C-12 | `/customer/new-order/:vendorId` | [apps/mobile/lib/features/checkout/checkout_page.dart](apps/mobile/lib/features/checkout/checkout_page.dart) |
| S-C-13 | `/customer/orders` | [apps/mobile/lib/features/orders/customer_orders_pages.dart](apps/mobile/lib/features/orders/customer_orders_pages.dart) |
| S-C-14 | `/customer/orders/:id` | [apps/mobile/lib/features/orders/customer_orders_pages.dart](apps/mobile/lib/features/orders/customer_orders_pages.dart) |
| S-C-15 | `/customer/subscriptions` | [apps/mobile/lib/features/subscriptions/customer_subscriptions_pages.dart](apps/mobile/lib/features/subscriptions/customer_subscriptions_pages.dart) |
| S-C-16 | `/customer/orders/subscriptions/:id` | [apps/mobile/lib/features/subscriptions/customer_subscriptions_pages.dart](apps/mobile/lib/features/subscriptions/customer_subscriptions_pages.dart) |
| S-C-17 | `/customer/khata` | [apps/mobile/lib/features/khata/customer_khata_page.dart](apps/mobile/lib/features/khata/customer_khata_page.dart) |
| S-C-18 | `/customer/khata/:vendorId` | [apps/mobile/lib/features/khata/customer_khata_page.dart](apps/mobile/lib/features/khata/customer_khata_page.dart) |
| S-C-19 | `Khata → _PersonalEditor; /customer/personal-khata/:contactId` | [apps/mobile/lib/features/khata/customer_khata_page.dart](apps/mobile/lib/features/khata/customer_khata_page.dart) |
| S-C-20 | `Vendor ledger → _SettlementEditor / KhataPaymentQr` | [apps/mobile/lib/features/khata/customer_khata_page.dart](apps/mobile/lib/features/khata/customer_khata_page.dart) |
| S-C-26 | `/common/notifications while CUSTOMER` | [apps/mobile/lib/features/notifications/notifications_page.dart](apps/mobile/lib/features/notifications/notifications_page.dart) |
| S-C-27 | `/customer/profile` | [apps/mobile/lib/features/profile/profile_pages.dart](apps/mobile/lib/features/profile/profile_pages.dart) |
| S-C-28 | `/customer/addresses` | [apps/mobile/lib/features/addresses/addresses_page.dart](apps/mobile/lib/features/addresses/addresses_page.dart) |
| S-C-29 | `/customer/addresses/new; /customer/addresses/:id/edit` | [apps/mobile/lib/features/addresses/addresses_page.dart](apps/mobile/lib/features/addresses/addresses_page.dart) |
| S-C-33 | `/account/settings; /common/settings for auth session controls` | [apps/mobile/lib/features/profile/profile_pages.dart](apps/mobile/lib/features/profile/profile_pages.dart) |
| S-C-34 | `/account/help` | [apps/mobile/lib/features/help/help_page.dart](apps/mobile/lib/features/help/help_page.dart) |
| S-C-36 | `/account/profile/edit` | [apps/mobile/lib/features/profile/profile_pages.dart](apps/mobile/lib/features/profile/profile_pages.dart) |
| S-C-37 | `/customer/favorites` | [apps/mobile/lib/features/discovery/discovery_page.dart](apps/mobile/lib/features/discovery/discovery_page.dart) |
| S-C-38 | `Customer home → Link vendor accounts` | [apps/mobile/lib/features/customers/customer_links_prompt.dart](apps/mobile/lib/features/customers/customer_links_prompt.dart) |
| S-A-01 | `/login → /totp → /` | [apps/admin/src/app/login/page.tsx](apps/admin/src/app/login/page.tsx), [apps/admin/src/app/totp/page.tsx](apps/admin/src/app/totp/page.tsx) |
| S-A-02 | `/dashboard` | [apps/admin/src/app/dashboard/page.tsx](apps/admin/src/app/dashboard/page.tsx) |
| S-A-03 | `/kyc` | [apps/admin/src/app/kyc/page.tsx](apps/admin/src/app/kyc/page.tsx) |
| S-A-04 | `/kyc/:id; BFF private-document route` | [apps/admin/src/app/kyc/[id]/page.tsx](apps/admin/src/app/kyc/[id]/page.tsx) |
| S-A-05 | `/vendors` | [apps/admin/src/app/vendors/page.tsx](apps/admin/src/app/vendors/page.tsx), [apps/admin/src/app/management-ui.tsx](apps/admin/src/app/management-ui.tsx) |
| S-A-06 | `/vendors/:id` | [apps/admin/src/app/vendors/[id]/page.tsx](apps/admin/src/app/vendors/[id]/page.tsx), [apps/admin/src/app/management-ui.tsx](apps/admin/src/app/management-ui.tsx) |
| S-A-07 | `/customers; /customers/:id` | [apps/admin/src/app/customers/page.tsx](apps/admin/src/app/customers/page.tsx), [apps/admin/src/app/customers/[id]/page.tsx](apps/admin/src/app/customers/[id]/page.tsx) |
| S-A-08 | `/categories` | [apps/admin/src/app/categories/page.tsx](apps/admin/src/app/categories/page.tsx) |
| S-A-09 | `/plans` | [apps/admin/src/app/plans/page.tsx](apps/admin/src/app/plans/page.tsx) |
| S-A-10 | `/plans/vendors/:id` | [apps/admin/src/app/plans/vendors/[id]/page.tsx](apps/admin/src/app/plans/vendors/[id]/page.tsx) |
| S-A-12 | `/cms` | [apps/admin/src/app/cms/page.tsx](apps/admin/src/app/cms/page.tsx) |
| S-A-13 | `/config` | [apps/admin/src/app/config/page.tsx](apps/admin/src/app/config/page.tsx) |
| S-A-16 | `/audit-logs` | [apps/admin/src/app/audit-logs/page.tsx](apps/admin/src/app/audit-logs/page.tsx) |
| S-A-17 | `/admins` | [apps/admin/src/app/admins/page.tsx](apps/admin/src/app/admins/page.tsx) |
| S-A-18 | `/privacy` | [apps/admin/src/app/privacy/page.tsx](apps/admin/src/app/privacy/page.tsx) |
| S-A-19 | `/reports` | [apps/admin/src/app/reports/page.tsx](apps/admin/src/app/reports/page.tsx) |
| X-COM-01 | `/common/settings` | [apps/mobile/lib/features/auth/auth_pages.dart](apps/mobile/lib/features/auth/auth_pages.dart) |
| X-V-01 | `/vendor/subscriptions; /vendor/customers/subscriptions/:id` | [apps/mobile/lib/features/subscriptions/vendor_subscriptions_pages.dart](apps/mobile/lib/features/subscriptions/vendor_subscriptions_pages.dart) |
| X-V-02 | `Khata/payment details editor` | [apps/mobile/lib/features/khata/vendor_khata_page.dart](apps/mobile/lib/features/khata/vendor_khata_page.dart) |
| X-V-03 | `Onboarding upload → MaskDocument dialog / attachment preview` | [apps/mobile/lib/features/onboarding/onboarding_pages.dart](apps/mobile/lib/features/onboarding/onboarding_pages.dart) |
| X-V-04 | `/vendor/dashboard-milk; /vendor/dashboard-customers; /vendor/dashboard-orders` | [apps/mobile/lib/features/dashboard/dashboard_page.dart](apps/mobile/lib/features/dashboard/dashboard_page.dart) |
| X-COM-02 | `/account/about` | [apps/mobile/lib/features/profile/profile_pages.dart](apps/mobile/lib/features/profile/profile_pages.dart) |
| X-A-01 | `/` | [apps/admin/src/app/page.tsx](apps/admin/src/app/page.tsx), [apps/admin/src/app/admin-ui.tsx](apps/admin/src/app/admin-ui.tsx) |
| X-A-02 | `BFF /auth/* redirect states` | [apps/admin/src/app/login/page.tsx](apps/admin/src/app/login/page.tsx), [apps/admin/src/app/totp/page.tsx](apps/admin/src/app/totp/page.tsx) |
| X-A-03 | `/management/retry` | [apps/admin/src/app/management/retry/page.tsx](apps/admin/src/app/management/retry/page.tsx) |
| X-A-04 | `/plans/retry` | [apps/admin/src/app/plans/retry/page.tsx](apps/admin/src/app/plans/retry/page.tsx) |
| X-V-05 | `/vendor/customers/:id/order/new` | [apps/mobile/lib/features/customers/vendor_order_page.dart](apps/mobile/lib/features/customers/vendor_order_page.dart) |

## Validation status

Source implementation and host verification are complete; ready for design review.

| Check | Actual result | Status |
|---|---|---|
| Full mobile host regression | 396 unit/widget/accessibility tests pass | PASS |
| Shared components | 14 tests pass, including new compact record/action geometry at 320/390/840dp, 200% text, disabled actions and 48dp targets | PASS |
| Final badge/amount alignment refinement | 64 focused Home/dashboard/order/navigation/accessibility tests pass after the last alignment change | PASS |
| Final static analysis | Mobile and UI-kit analysis: no issues | PASS |
| Visual source review | Eight one-off actual-widget renders: Vendor/Customer normal and 200% text plus Orders at 390/840dp; synthetic HTTP/data only, no overflow exceptions | PASS for these rendered states |
| Compact order-card bound | Under 190dp high at 390dp/100% text with number, status, date/slot, amount, progress and a 48dp View action retained | PASS |
| Protected implementation | Task-start hashes of 828 controller/core/backend/contract/schema/client sources checked; none changed | PASS |
| APK restriction | No debug/release APK command, export, packaging or native install; prior APK hash unchanged | HONORED |
| Physical handset, TalkBack and every live account journey | Not performed; requires separate device/design acceptance and, if requested later, a new APK | PENDING |

The first full run passed 395 tests and found one Customer Khata contrast failure
after reducing page gaps. The financial-summary page's original spacing was
restored; all nine accessibility checks then passed, followed by the clean full
396-test run. Tests were not weakened or disabled. Initial and final logs remain
under `build/compact-ui-review-20261213/`.

Final renders are **actual source widgets with synthetic fixtures**, not native
screenshots or screenshot baselines. They do not assert that every inventory
entry has been opened on a handset. Manual visual review remains required.

Review examples:
[Vendor Orders, phone](build/compact-ui-review-20261213/vendor-orders-390dp.png),
[Vendor Orders, tablet](build/compact-ui-review-20261213/vendor-orders-840dp.png),
[Customer Home](build/compact-ui-review-20261213/customer-1x.png),
[Vendor Home](build/compact-ui-review-20261213/vendor-1x.png).

No backend/API/database, real-account data, navigation, controller, permission,
validation or financial-policy changes were made. Existing action callbacks,
conditional availability, confirmations, idempotency and offline/retry paths
remain covered by source inspection and the passing host suites. Production
provider, legal-content and device blockers from the existing audit are not
resolved by this layout change.

**Existing APKs do not contain these new compact layouts.** They are deliberately
unchanged. APK generation requires a separate user request after this source/UI
review; the task is READY_FOR_VERIFY, not DONE/manual PASS.
