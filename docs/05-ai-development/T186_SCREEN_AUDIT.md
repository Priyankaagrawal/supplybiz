# T-186 screen reference audit - 2026-12-04

All three HTML mockups were read. All 236 mobile reference frames were rendered once for review under ignored `build/t186-layout-reference/`; these are not baselines. Existing source, routes and tests define behavior. Mockup sample values, extra workflow steps and deferred features do not become application requirements.

The rows map every mobile reference to its existing owning page or an explicit adaptation. Shared layout changes cover every existing mobile feature scaffold, including dialogs/editors. `T186_DESIGN_REFRESH.md` records executed checks. Native/manual acceptance remains pending; this audit does not assert pixel-identical or live-account acceptance.

| Role / mockup ID | Reference screen | Existing mobile source / disposition | Structural implementation / adaptation |
|---|---|---|---|
| vendor A01 | Mobile number entry | features/auth/auth_pages.dart; features/onboarding/onboarding_pages.dart | Centered auth introduction; category cards; upload surfaces; existing combined business/KYC form retained. |
| vendor A02 | OTP verification | features/auth/auth_pages.dart; features/onboarding/onboarding_pages.dart | Centered auth introduction; category cards; upload surfaces; existing combined business/KYC form retained. |
| vendor A03 | Business category | features/auth/auth_pages.dart; features/onboarding/onboarding_pages.dart | Centered auth introduction; category cards; upload surfaces; existing combined business/KYC form retained. |
| vendor A04 | Business information | features/auth/auth_pages.dart; features/onboarding/onboarding_pages.dart | Centered auth introduction; category cards; upload surfaces; existing combined business/KYC form retained. |
| vendor A05 | Shop photo upload | features/auth/auth_pages.dart; features/onboarding/onboarding_pages.dart | Centered auth introduction; category cards; upload surfaces; existing combined business/KYC form retained. |
| vendor A06 | KYC document upload | features/auth/auth_pages.dart; features/onboarding/onboarding_pages.dart | Centered auth introduction; category cards; upload surfaces; existing combined business/KYC form retained. |
| vendor A07 | Bank details | features/auth/auth_pages.dart; features/onboarding/onboarding_pages.dart | Centered auth introduction; category cards; upload surfaces; existing combined business/KYC form retained. |
| vendor A08 | Verification status | features/auth/auth_pages.dart; features/onboarding/onboarding_pages.dart | Centered auth introduction; category cards; upload surfaces; existing combined business/KYC form retained. |
| vendor A09 | Registration success | features/auth/auth_pages.dart; features/onboarding/onboarding_pages.dart | Centered auth introduction; category cards; upload surfaces; existing combined business/KYC form retained. |
| vendor A10 | Change mobile number | features/auth/auth_pages.dart; features/onboarding/onboarding_pages.dart | Existing change-number action; no extra route added. |
| vendor A11 | Wrong OTP / resend | features/auth/auth_pages.dart; features/onboarding/onboarding_pages.dart | Existing wrong-OTP state; no fake remaining-attempt count. |
| vendor B01 | Home dashboard | features/dashboard/dashboard_page.dart | Business identity in header; navy sales overview; metric grid; four-column quick actions; date form retained below overview. |
| vendor B02 | Date filter | features/dashboard/dashboard_page.dart | Business identity in header; navy sales overview; metric grid; four-column quick actions; date form retained below overview. |
| vendor B03 | Business metrics | features/dashboard/dashboard_page.dart | Business identity in header; navy sales overview; metric grid; four-column quick actions; date form retained below overview. |
| vendor B04 | Quick actions | features/dashboard/dashboard_page.dart | Business identity in header; navy sales overview; metric grid; four-column quick actions; date form retained below overview. |
| vendor B05 | Notifications preview | features/dashboard/dashboard_page.dart | Business identity in header; navy sales overview; metric grid; four-column quick actions; date form retained below overview. |
| vendor C01 | Product listing | features/products/products_page.dart | Compact image/text/action rows; pinned create action; finite edit/stock forms. |
| vendor C02 | Category filters | features/products/products_page.dart | Compact image/text/action rows; pinned create action; finite edit/stock forms. |
| vendor C03 | Add product | features/products/products_page.dart | Compact image/text/action rows; pinned create action; finite edit/stock forms. |
| vendor C04 | Edit product | features/products/products_page.dart | Compact image/text/action rows; pinned create action; finite edit/stock forms. |
| vendor C05 | Product details | features/products/products_page.dart | Compact image/text/action rows; pinned create action; finite edit/stock forms. |
| vendor C06 | Stock management | features/products/products_page.dart | Compact image/text/action rows; pinned create action; finite edit/stock forms. |
| vendor C07 | Delete confirmation | features/products/products_page.dart | Compact image/text/action rows; pinned create action; finite edit/stock forms. |
| vendor C08 | Low-stock alert | features/products/products_page.dart | Compact image/text/action rows; pinned create action; finite edit/stock forms. |
| vendor D01 | Order listing | features/orders/orders_pages.dart | Status-tag order cards; summary/item/amount/timeline panels; existing confirmations. |
| vendor D02 | Order filters | features/orders/orders_pages.dart | Status-tag order cards; summary/item/amount/timeline panels; existing confirmations. |
| vendor D03 | Order details | features/orders/orders_pages.dart | Status-tag order cards; summary/item/amount/timeline panels; existing confirmations. |
| vendor D04 | Accept confirmation | features/orders/orders_pages.dart | Status-tag order cards; summary/item/amount/timeline panels; existing confirmations. |
| vendor D05 | Reject reason | features/orders/orders_pages.dart | Status-tag order cards; summary/item/amount/timeline panels; existing confirmations. |
| vendor D06 | Order status tracking | features/orders/orders_pages.dart | Status-tag order cards; summary/item/amount/timeline panels; existing confirmations. |
| vendor E01 | Sale mode selection | features/sales/sales_page.dart | Existing POS/customer mode, product rows, quantity/payment fields and confirmation remain in a responsive scrolling composition. |
| vendor E02 | Walk-in sale | features/sales/sales_page.dart | Existing POS/customer mode, product rows, quantity/payment fields and confirmation remain in a responsive scrolling composition. |
| vendor E03 | Customer sale | features/sales/sales_page.dart | Existing POS/customer mode, product rows, quantity/payment fields and confirmation remain in a responsive scrolling composition. |
| vendor E04 | Customer selection | features/sales/sales_page.dart | Existing POS/customer mode, product rows, quantity/payment fields and confirmation remain in a responsive scrolling composition. |
| vendor E05 | Product selection | features/sales/sales_page.dart | Existing POS/customer mode, product rows, quantity/payment fields and confirmation remain in a responsive scrolling composition. |
| vendor E06 | Quantity management | features/sales/sales_page.dart | Existing POS/customer mode, product rows, quantity/payment fields and confirmation remain in a responsive scrolling composition. |
| vendor E07 | Payment details | features/sales/sales_page.dart | Existing POS/customer mode, product rows, quantity/payment fields and confirmation remain in a responsive scrolling composition. |
| vendor E08 | Sale confirmation | features/sales/sales_page.dart | Existing POS/customer mode, product rows, quantity/payment fields and confirmation remain in a responsive scrolling composition. |
| vendor E09 | Sale success | features/sales/sales_page.dart | Existing POS/customer mode, product rows, quantity/payment fields and confirmation remain in a responsive scrolling composition. |
| vendor F01 | Customer listing | features/customers/customers_page.dart; features/customers/customer_editor.dart | Avatar/contact/status card; pinned add action; subscription shortcut in header; existing profile fields and actions retained. |
| vendor F02 | Customer search and filters | features/customers/customers_page.dart; features/customers/customer_editor.dart | Avatar/contact/status card; pinned add action; subscription shortcut in header; existing profile fields and actions retained. |
| vendor F03 | Customer profile | features/customers/customers_page.dart; features/customers/customer_editor.dart | Avatar/contact/status card; pinned add action; subscription shortcut in header; existing profile fields and actions retained. |
| vendor F04 | Order history | features/customers/customers_page.dart; features/customers/customer_editor.dart | Avatar/contact/status card; pinned add action; subscription shortcut in header; existing profile fields and actions retained. |
| vendor F05 | Customer subscription | features/customers/customers_page.dart; features/customers/customer_editor.dart | Avatar/contact/status card; pinned add action; subscription shortcut in header; existing profile fields and actions retained. |
| vendor F06 | Customer payments | features/customers/customers_page.dart; features/customers/customer_editor.dart | Avatar/contact/status card; pinned add action; subscription shortcut in header; existing profile fields and actions retained. |
| vendor F07 | Add customer | features/customers/customers_page.dart; features/customers/customer_editor.dart | Avatar/contact/status card; pinned add action; subscription shortcut in header; existing profile fields and actions retained. |
| vendor F08 | Edit customer | features/customers/customers_page.dart; features/customers/customer_editor.dart | Avatar/contact/status card; pinned add action; subscription shortcut in header; existing profile fields and actions retained. |
| vendor G01 | Subscription listing | features/subscriptions/vendor_subscriptions_pages.dart | Compact customer/product/status rows; pinned create action; mounted scrolling form fields; existing date/payment/action controls retained. |
| vendor G02 | Select customer | features/subscriptions/vendor_subscriptions_pages.dart | Compact customer/product/status rows; pinned create action; mounted scrolling form fields; existing date/payment/action controls retained. |
| vendor G03 | Select products | features/subscriptions/vendor_subscriptions_pages.dart | Compact customer/product/status rows; pinned create action; mounted scrolling form fields; existing date/payment/action controls retained. |
| vendor G04 | Quantity and unit | features/subscriptions/vendor_subscriptions_pages.dart | Compact customer/product/status rows; pinned create action; mounted scrolling form fields; existing date/payment/action controls retained. |
| vendor G05 | Delivery days | features/subscriptions/vendor_subscriptions_pages.dart | Compact customer/product/status rows; pinned create action; mounted scrolling form fields; existing date/payment/action controls retained. |
| vendor G06 | Start and end dates | features/subscriptions/vendor_subscriptions_pages.dart | Compact customer/product/status rows; pinned create action; mounted scrolling form fields; existing date/payment/action controls retained. |
| vendor G07 | Payment details | features/subscriptions/vendor_subscriptions_pages.dart | Compact customer/product/status rows; pinned create action; mounted scrolling form fields; existing date/payment/action controls retained. |
| vendor G08 | Subscription details | features/subscriptions/vendor_subscriptions_pages.dart | Compact customer/product/status rows; pinned create action; mounted scrolling form fields; existing date/payment/action controls retained. |
| vendor G09 | Pause subscription | features/subscriptions/vendor_subscriptions_pages.dart | Compact customer/product/status rows; pinned create action; mounted scrolling form fields; existing date/payment/action controls retained. |
| vendor G10 | Resume subscription | features/subscriptions/vendor_subscriptions_pages.dart | Compact customer/product/status rows; pinned create action; mounted scrolling form fields; existing date/payment/action controls retained. |
| vendor G11 | Cancel subscription | features/subscriptions/vendor_subscriptions_pages.dart | Compact customer/product/status rows; pinned create action; mounted scrolling form fields; existing date/payment/action controls retained. |
| vendor H01 | Delivery dashboard | features/deliveries/deliveries_pages.dart | Rounded header; existing dated/status-filtered delivery cards, actions and confirmation sheets. |
| vendor H02 | Delivery listing | features/deliveries/deliveries_pages.dart | Rounded header; existing dated/status-filtered delivery cards, actions and confirmation sheets. |
| vendor H03 | Delivery details | features/deliveries/deliveries_pages.dart | Rounded header; existing dated/status-filtered delivery cards, actions and confirmation sheets. |
| vendor H04 | Start delivery | features/deliveries/deliveries_pages.dart | Rounded header; existing dated/status-filtered delivery cards, actions and confirmation sheets. |
| vendor H05 | Mark delivered | features/deliveries/deliveries_pages.dart | Rounded header; existing dated/status-filtered delivery cards, actions and confirmation sheets. |
| vendor H06 | Failed delivery | features/deliveries/deliveries_pages.dart | Rounded header; existing dated/status-filtered delivery cards, actions and confirmation sheets. |
| vendor H07 | Customer contact | features/deliveries/deliveries_pages.dart | Rounded header; existing dated/status-filtered delivery cards, actions and confirmation sheets. |
| vendor I01 | Reports dashboard | features/reports/reports_page.dart | Paired summary metrics; real daily/product tables; existing date controls and CSV export retained. |
| vendor I02 | Date range | features/reports/reports_page.dart | Paired summary metrics; real daily/product tables; existing date controls and CSV export retained. |
| vendor I03 | Sales overview | features/reports/reports_page.dart | Paired summary metrics; real daily/product tables; existing date controls and CSV export retained. |
| vendor I04 | Product-wise sales | features/reports/reports_page.dart | Paired summary metrics; real daily/product tables; existing date controls and CSV export retained. |
| vendor I05 | Earnings summary | features/reports/reports_page.dart | Paired summary metrics; real daily/product tables; existing date controls and CSV export retained. |
| vendor I06 | Payment summary | features/reports/reports_page.dart | Paired summary metrics; real daily/product tables; existing date controls and CSV export retained. |
| vendor I07 | Download report | features/reports/reports_page.dart | Paired summary metrics; real daily/product tables; existing date controls and CSV export retained. |
| vendor J01 | Khata dashboard | features/khata/vendor_khata_page.dart | Navy balance overview; customer ledger/payment surfaces; existing debit/credit/claims forms retained. |
| vendor J02 | Customer ledger | features/khata/vendor_khata_page.dart | Navy balance overview; customer ledger/payment surfaces; existing debit/credit/claims forms retained. |
| vendor J03 | Receivable / Paid filter | features/khata/vendor_khata_page.dart | Navy balance overview; customer ledger/payment surfaces; existing debit/credit/claims forms retained. |
| vendor J04 | Ledger details | features/khata/vendor_khata_page.dart | Navy balance overview; customer ledger/payment surfaces; existing debit/credit/claims forms retained. |
| vendor J05 | Add Khata entry | features/khata/vendor_khata_page.dart | Navy balance overview; customer ledger/payment surfaces; existing debit/credit/claims forms retained. |
| vendor J06 | Payments dashboard | features/khata/vendor_khata_page.dart | Navy balance overview; customer ledger/payment surfaces; existing debit/credit/claims forms retained. |
| vendor J07 | Payment history | features/khata/vendor_khata_page.dart | Navy balance overview; customer ledger/payment surfaces; existing debit/credit/claims forms retained. |
| vendor J08 | Collect payment | features/khata/vendor_khata_page.dart | Navy balance overview; customer ledger/payment surfaces; existing debit/credit/claims forms retained. |
| vendor J09 | Bank settlement | features/khata/vendor_khata_page.dart | Platform never moves customer money; settlement example excluded. |
| vendor K01 | Notification listing | features/notifications/notifications_page.dart | Role-specific filters, message cards, preference controls and existing clear/read confirmations. |
| vendor K02 | Notification categories | features/notifications/notifications_page.dart | Role-specific filters, message cards, preference controls and existing clear/read confirmations. |
| vendor K03 | Notification details | features/notifications/notifications_page.dart | Role-specific filters, message cards, preference controls and existing clear/read confirmations. |
| vendor K04 | Clear all confirmation | features/notifications/notifications_page.dart | Role-specific filters, message cards, preference controls and existing clear/read confirmations. |
| vendor L01 | Settings menu | features/settings/vendor_settings_page.dart; features/profile/profile_pages.dart; features/help/help_page.dart | Icon/text menu rows, grouped account cards, consistent fields and finite scrolling forms. |
| vendor L02 | Vendor profile | features/settings/vendor_settings_page.dart; features/profile/profile_pages.dart; features/help/help_page.dart | Icon/text menu rows, grouped account cards, consistent fields and finite scrolling forms. |
| vendor L03 | Business information | features/settings/vendor_settings_page.dart; features/profile/profile_pages.dart; features/help/help_page.dart | Icon/text menu rows, grouped account cards, consistent fields and finite scrolling forms. |
| vendor L04 | KYC & bank details | features/settings/vendor_settings_page.dart; features/profile/profile_pages.dart; features/help/help_page.dart | Icon/text menu rows, grouped account cards, consistent fields and finite scrolling forms. |
| vendor L05 | Delivery settings | features/settings/vendor_settings_page.dart; features/profile/profile_pages.dart; features/help/help_page.dart | Icon/text menu rows, grouped account cards, consistent fields and finite scrolling forms. |
| vendor L06 | Subscription settings | features/settings/vendor_settings_page.dart; features/profile/profile_pages.dart; features/help/help_page.dart | Icon/text menu rows, grouped account cards, consistent fields and finite scrolling forms. |
| vendor L07 | Delivery availability | features/settings/vendor_settings_page.dart; features/profile/profile_pages.dart; features/help/help_page.dart | Icon/text menu rows, grouped account cards, consistent fields and finite scrolling forms. |
| vendor L08 | Mark holiday | features/settings/vendor_settings_page.dart; features/profile/profile_pages.dart; features/help/help_page.dart | Icon/text menu rows, grouped account cards, consistent fields and finite scrolling forms. |
| vendor L09 | Upcoming holidays | features/settings/vendor_settings_page.dart; features/profile/profile_pages.dart; features/help/help_page.dart | Icon/text menu rows, grouped account cards, consistent fields and finite scrolling forms. |
| vendor L10 | Notification settings | features/settings/vendor_settings_page.dart; features/profile/profile_pages.dart; features/help/help_page.dart | Icon/text menu rows, grouped account cards, consistent fields and finite scrolling forms. |
| vendor L11 | Payment settings | features/settings/vendor_settings_page.dart; features/profile/profile_pages.dart; features/help/help_page.dart | Icon/text menu rows, grouped account cards, consistent fields and finite scrolling forms. |
| vendor L12 | Security | features/settings/vendor_settings_page.dart; features/profile/profile_pages.dart; features/help/help_page.dart | Existing OTP/session security replaces the password example; no new password flow. |
| vendor L13 | Language | features/settings/vendor_settings_page.dart; features/profile/profile_pages.dart; features/help/help_page.dart | English-only accepted scope; no language selection. |
| vendor L14 | Help & support | features/settings/vendor_settings_page.dart; features/profile/profile_pages.dart; features/help/help_page.dart | Icon/text menu rows, grouped account cards, consistent fields and finite scrolling forms. |
| vendor L15 | Support tickets | features/settings/vendor_settings_page.dart; features/profile/profile_pages.dart; features/help/help_page.dart | Advanced support ticketing is deferred. |
| vendor L16 | Raise support ticket | features/settings/vendor_settings_page.dart; features/profile/profile_pages.dart; features/help/help_page.dart | Advanced support ticketing is deferred. |
| vendor L17 | FAQs + call / chat | features/settings/vendor_settings_page.dart; features/profile/profile_pages.dart; features/help/help_page.dart | Icon/text menu rows, grouped account cards, consistent fields and finite scrolling forms. |
| vendor L18 | Privacy policy / Terms | features/settings/vendor_settings_page.dart; features/profile/profile_pages.dart; features/help/help_page.dart | Icon/text menu rows, grouped account cards, consistent fields and finite scrolling forms. |
| vendor L19 | Logout confirmation | features/settings/vendor_settings_page.dart; features/profile/profile_pages.dart; features/help/help_page.dart | Icon/text menu rows, grouped account cards, consistent fields and finite scrolling forms. |
| vendor M01 | Current plan | features/plans/plans_page.dart | Current assignment and available plan cards; comparison/eligibility information retained. |
| vendor M02 | Available plans | features/plans/plans_page.dart | Current assignment and available plan cards; comparison/eligibility information retained. |
| vendor M03 | Plan comparison | features/plans/plans_page.dart | Current assignment and available plan cards; comparison/eligibility information retained. |
| vendor M04 | Plan details | features/plans/plans_page.dart | Current assignment and available plan cards; comparison/eligibility information retained. |
| vendor M05 | Billing duration | features/plans/plans_page.dart | Automated billing is deferred; assignment information remains. |
| vendor M06 | Purchase / upgrade | features/plans/plans_page.dart | Automated checkout is deferred. |
| vendor M07 | Payment confirmation | features/plans/plans_page.dart | Automated plan purchase is deferred. |
| vendor N01 | More menu | features/dashboard/dashboard_page.dart; features/service_area/service_area_page.dart | White icon menu rows; existing pincode/radius form. |
| vendor N02 | Staff management | features/dashboard/dashboard_page.dart; features/service_area/service_area_page.dart | Staff management is outside the implemented active scope. |
| vendor N03 | Service area | features/dashboard/dashboard_page.dart; features/service_area/service_area_page.dart | White icon menu rows; existing pincode/radius form. |
| vendor N04 | Delivery boys | features/dashboard/dashboard_page.dart; features/service_area/service_area_page.dart | Delivery staff management is outside the implemented active scope. |
| vendor N05 | Add delivery boy | features/dashboard/dashboard_page.dart; features/service_area/service_area_page.dart | Delivery staff management is outside the implemented active scope. |
| customer A01 | Splash | features/auth/auth_pages.dart; features/profile/profile_pages.dart; features/home/location_page.dart | Splash identity, centered login/OTP introduction and existing account/location actions. |
| customer A02 | Welcome | features/auth/auth_pages.dart; features/profile/profile_pages.dart; features/home/location_page.dart | No welcome-carousel route exists in the current flow; introduction is integrated into Login without adding a step. |
| customer A03 | Mobile number login | features/auth/auth_pages.dart; features/profile/profile_pages.dart; features/home/location_page.dart | Splash identity, centered login/OTP introduction and existing account/location actions. |
| customer A04 | OTP verification | features/auth/auth_pages.dart; features/profile/profile_pages.dart; features/home/location_page.dart | Splash identity, centered login/OTP introduction and existing account/location actions. |
| customer A05 | User profile setup | features/auth/auth_pages.dart; features/profile/profile_pages.dart; features/home/location_page.dart | Splash identity, centered login/OTP introduction and existing account/location actions. |
| customer A06 | Location permission | features/auth/auth_pages.dart; features/profile/profile_pages.dart; features/home/location_page.dart | Splash identity, centered login/OTP introduction and existing account/location actions. |
| customer A07 | Select delivery address | features/auth/auth_pages.dart; features/profile/profile_pages.dart; features/home/location_page.dart | Splash identity, centered login/OTP introduction and existing account/location actions. |
| customer A08 | Onboarding success | features/auth/auth_pages.dart; features/profile/profile_pages.dart; features/home/location_page.dart | Splash identity, centered login/OTP introduction and existing account/location actions. |
| customer B01 | Home dashboard | features/home/home_page.dart; features/home/search_page.dart | Location in header, search entry, four-column category tiles, compact delivery rows; account-link consent retained. |
| customer B02 | Location selector | features/home/home_page.dart; features/home/search_page.dart | Location in header, search entry, four-column category tiles, compact delivery rows; account-link consent retained. |
| customer B03 | Search | features/home/home_page.dart; features/home/search_page.dart | Location in header, search entry, four-column category tiles, compact delivery rows; account-link consent retained. |
| customer B04 | Search results | features/home/home_page.dart; features/home/search_page.dart | Location in header, search entry, four-column category tiles, compact delivery rows; account-link consent retained. |
| customer B05 | Promotional banner | features/home/home_page.dart; features/home/search_page.dart | Location in header, search entry, four-column category tiles, compact delivery rows; account-link consent retained. |
| customer B06 | Category listing | features/home/home_page.dart; features/home/search_page.dart | Location in header, search entry, four-column category tiles, compact delivery rows; account-link consent retained. |
| customer B07 | Today's delivery status | features/home/home_page.dart; features/home/search_page.dart | Location in header, search entry, four-column category tiles, compact delivery rows; account-link consent retained. |
| customer B08 | All services categories | features/home/home_page.dart; features/home/search_page.dart | Location in header, search entry, four-column category tiles, compact delivery rows; account-link consent retained. |
| customer C01 | Milk & Dairy vendors | features/discovery/discovery_page.dart; features/discovery/vendor_page.dart | Vendor cover/header, compact badges and favorite action; existing sort/filter/product/about/subscription controls retained. |
| customer C02 | Water supplier listing | features/discovery/discovery_page.dart; features/discovery/vendor_page.dart | Vendor cover/header, compact badges and favorite action; existing sort/filter/product/about/subscription controls retained. |
| customer C03 | Search vendors | features/discovery/discovery_page.dart; features/discovery/vendor_page.dart | Vendor cover/header, compact badges and favorite action; existing sort/filter/product/about/subscription controls retained. |
| customer C04 | Vendor filters | features/discovery/discovery_page.dart; features/discovery/vendor_page.dart | Vendor cover/header, compact badges and favorite action; existing sort/filter/product/about/subscription controls retained. |
| customer C05 | Vendor details | features/discovery/discovery_page.dart; features/discovery/vendor_page.dart | Vendor cover/header, compact badges and favorite action; existing sort/filter/product/about/subscription controls retained. |
| customer C06 | Vendor reviews | features/discovery/discovery_page.dart; features/discovery/vendor_page.dart | SR-05 reviews are deferred. |
| customer C07 | Vendor products | features/discovery/discovery_page.dart; features/discovery/vendor_page.dart | Vendor cover/header, compact badges and favorite action; existing sort/filter/product/about/subscription controls retained. |
| customer C08 | Vendor subscription plans | features/discovery/discovery_page.dart; features/discovery/vendor_page.dart | Vendor cover/header, compact badges and favorite action; existing sort/filter/product/about/subscription controls retained. |
| customer D01 | Product details | features/discovery/product_page.dart; features/checkout/checkout_page.dart; features/checkout/new_order_page.dart; features/addresses/address_editor.dart | Consistent product/cart/checkout summaries and address forms; every existing quote, field and submission callback retained. |
| customer D02 | Product quantity | features/discovery/product_page.dart; features/checkout/checkout_page.dart; features/checkout/new_order_page.dart; features/addresses/address_editor.dart | Consistent product/cart/checkout summaries and address forms; every existing quote, field and submission callback retained. |
| customer D03 | Add to cart | features/discovery/product_page.dart; features/checkout/checkout_page.dart; features/checkout/new_order_page.dart; features/addresses/address_editor.dart | Consistent product/cart/checkout summaries and address forms; every existing quote, field and submission callback retained. |
| customer D04 | Shopping cart | features/discovery/product_page.dart; features/checkout/checkout_page.dart; features/checkout/new_order_page.dart; features/addresses/address_editor.dart | Consistent product/cart/checkout summaries and address forms; every existing quote, field and submission callback retained. |
| customer D05 | Cart item editing | features/discovery/product_page.dart; features/checkout/checkout_page.dart; features/checkout/new_order_page.dart; features/addresses/address_editor.dart | Consistent product/cart/checkout summaries and address forms; every existing quote, field and submission callback retained. |
| customer D06 | Checkout | features/discovery/product_page.dart; features/checkout/checkout_page.dart; features/checkout/new_order_page.dart; features/addresses/address_editor.dart | Consistent product/cart/checkout summaries and address forms; every existing quote, field and submission callback retained. |
| customer D07 | Delivery address selection | features/discovery/product_page.dart; features/checkout/checkout_page.dart; features/checkout/new_order_page.dart; features/addresses/address_editor.dart | Consistent product/cart/checkout summaries and address forms; every existing quote, field and submission callback retained. |
| customer D08 | Add new address | features/discovery/product_page.dart; features/checkout/checkout_page.dart; features/checkout/new_order_page.dart; features/addresses/address_editor.dart | Consistent product/cart/checkout summaries and address forms; every existing quote, field and submission callback retained. |
| customer D09 | Delivery date | features/discovery/product_page.dart; features/checkout/checkout_page.dart; features/checkout/new_order_page.dart; features/addresses/address_editor.dart | Consistent product/cart/checkout summaries and address forms; every existing quote, field and submission callback retained. |
| customer D10 | Time slot | features/discovery/product_page.dart; features/checkout/checkout_page.dart; features/checkout/new_order_page.dart; features/addresses/address_editor.dart | Consistent product/cart/checkout summaries and address forms; every existing quote, field and submission callback retained. |
| customer D11 | Payment method | features/discovery/product_page.dart; features/checkout/checkout_page.dart; features/checkout/new_order_page.dart; features/addresses/address_editor.dart | Consistent product/cart/checkout summaries and address forms; every existing quote, field and submission callback retained. |
| customer D12 | Order review | features/discovery/product_page.dart; features/checkout/checkout_page.dart; features/checkout/new_order_page.dart; features/addresses/address_editor.dart | Consistent product/cart/checkout summaries and address forms; every existing quote, field and submission callback retained. |
| customer D13 | Order confirmation | features/discovery/product_page.dart; features/checkout/checkout_page.dart; features/checkout/new_order_page.dart; features/addresses/address_editor.dart | Consistent product/cart/checkout summaries and address forms; every existing quote, field and submission callback retained. |
| customer D14 | Order success | features/discovery/product_page.dart; features/checkout/checkout_page.dart; features/checkout/new_order_page.dart; features/addresses/address_editor.dart | Consistent product/cart/checkout summaries and address forms; every existing quote, field and submission callback retained. |
| customer E01 | Subscription overview | features/subscriptions/customer_subscriptions_pages.dart | Existing server plan selection, finite quantity/day/date/payment forms and status/manage/statement controls retained. |
| customer E02 | Select subscription product | features/subscriptions/customer_subscriptions_pages.dart | Existing server plan selection, finite quantity/day/date/payment forms and status/manage/statement controls retained. |
| customer E03 | Select quantity | features/subscriptions/customer_subscriptions_pages.dart | Existing server plan selection, finite quantity/day/date/payment forms and status/manage/statement controls retained. |
| customer E04 | Select delivery frequency | features/subscriptions/customer_subscriptions_pages.dart | Existing server plan selection, finite quantity/day/date/payment forms and status/manage/statement controls retained. |
| customer E05 | Custom subscription setup | features/subscriptions/customer_subscriptions_pages.dart | Existing server plan selection, finite quantity/day/date/payment forms and status/manage/statement controls retained. |
| customer E06 | Select delivery days | features/subscriptions/customer_subscriptions_pages.dart | Existing server plan selection, finite quantity/day/date/payment forms and status/manage/statement controls retained. |
| customer E07 | Subscription start date | features/subscriptions/customer_subscriptions_pages.dart | Existing server plan selection, finite quantity/day/date/payment forms and status/manage/statement controls retained. |
| customer E08 | Subscription summary | features/subscriptions/customer_subscriptions_pages.dart | Existing server plan selection, finite quantity/day/date/payment forms and status/manage/statement controls retained. |
| customer E09 | Subscription payment | features/subscriptions/customer_subscriptions_pages.dart | Existing server plan selection, finite quantity/day/date/payment forms and status/manage/statement controls retained. |
| customer E10 | Subscription success | features/subscriptions/customer_subscriptions_pages.dart | Existing server plan selection, finite quantity/day/date/payment forms and status/manage/statement controls retained. |
| customer E11 | My subscriptions | features/subscriptions/customer_subscriptions_pages.dart | Existing server plan selection, finite quantity/day/date/payment forms and status/manage/statement controls retained. |
| customer E12 | Subscription details | features/subscriptions/customer_subscriptions_pages.dart | Existing server plan selection, finite quantity/day/date/payment forms and status/manage/statement controls retained. |
| customer E13 | Pause subscription | features/subscriptions/customer_subscriptions_pages.dart | Existing server plan selection, finite quantity/day/date/payment forms and status/manage/statement controls retained. |
| customer E14 | Resume subscription | features/subscriptions/customer_subscriptions_pages.dart | Existing server plan selection, finite quantity/day/date/payment forms and status/manage/statement controls retained. |
| customer E15 | Skip delivery | features/subscriptions/customer_subscriptions_pages.dart | Existing server plan selection, finite quantity/day/date/payment forms and status/manage/statement controls retained. |
| customer E16 | Cancel subscription | features/subscriptions/customer_subscriptions_pages.dart | Existing server plan selection, finite quantity/day/date/payment forms and status/manage/statement controls retained. |
| customer F01 | My orders dashboard | features/orders/customer_orders_pages.dart | Order cards, aligned filter, item/price/payment/timeline panels; real existing statuses and actions retained. |
| customer F02 | All orders | features/orders/customer_orders_pages.dart | Order cards, aligned filter, item/price/payment/timeline panels; real existing statuses and actions retained. |
| customer F03 | Ongoing orders | features/orders/customer_orders_pages.dart | Order cards, aligned filter, item/price/payment/timeline panels; real existing statuses and actions retained. |
| customer F04 | Delivered orders | features/orders/customer_orders_pages.dart | Order cards, aligned filter, item/price/payment/timeline panels; real existing statuses and actions retained. |
| customer F05 | Cancelled orders | features/orders/customer_orders_pages.dart | Order cards, aligned filter, item/price/payment/timeline panels; real existing statuses and actions retained. |
| customer F06 | Order details | features/orders/customer_orders_pages.dart | Order cards, aligned filter, item/price/payment/timeline panels; real existing statuses and actions retained. |
| customer F07 | Order tracking | features/orders/customer_orders_pages.dart | Maps/ETA/driver data are unavailable; existing server timeline is retained without invented events. |
| customer F08 | Delivery status | features/orders/customer_orders_pages.dart | Order cards, aligned filter, item/price/payment/timeline panels; real existing statuses and actions retained. |
| customer F09 | Order cancellation | features/orders/customer_orders_pages.dart | Order cards, aligned filter, item/price/payment/timeline panels; real existing statuses and actions retained. |
| customer G01 | Khata dashboard | features/khata/customer_khata_page.dart | Balance overview, party/entry forms and ledger rows; exact values retained and closing balance emphasized. |
| customer G02 | All transactions | features/khata/customer_khata_page.dart | Balance overview, party/entry forms and ledger rows; exact values retained and closing balance emphasized. |
| customer G03 | Customers tab | features/khata/customer_khata_page.dart | Balance overview, party/entry forms and ledger rows; exact values retained and closing balance emphasized. |
| customer G04 | Vendors tab | features/khata/customer_khata_page.dart | Balance overview, party/entry forms and ledger rows; exact values retained and closing balance emphasized. |
| customer G05 | Ledger details | features/khata/customer_khata_page.dart | Balance overview, party/entry forms and ledger rows; exact values retained and closing balance emphasized. |
| customer G06 | Add entry | features/khata/customer_khata_page.dart | Balance overview, party/entry forms and ledger rows; exact values retained and closing balance emphasized. |
| customer G07 | Transaction details | features/khata/customer_khata_page.dart | Balance overview, party/entry forms and ledger rows; exact values retained and closing balance emphasized. |
| customer H01 | Money dashboard | DEFERRED | SR-01 separate Money dashboard is outside the current application. |
| customer H02 | Monthly overview | DEFERRED | SR-01 separate Money dashboard is outside the current application. |
| customer H03 | Income details | DEFERRED | SR-01 separate Money dashboard is outside the current application. |
| customer H04 | Expense details | DEFERRED | SR-01 separate Money dashboard is outside the current application. |
| customer H05 | Expense breakdown | DEFERRED | SR-01 separate Money dashboard is outside the current application. |
| customer H06 | Recent transactions | DEFERRED | SR-01 separate Money dashboard is outside the current application. |
| customer H07 | Transaction details | DEFERRED | SR-01 separate Money dashboard is outside the current application. |
| customer I01 | Services dashboard | features/services/services_page.dart | Existing service search, category/provider rows and direct provider contact; no new promotions. |
| customer I02 | Service search | features/services/services_page.dart | Existing service search, category/provider rows and direct provider contact; no new promotions. |
| customer I03 | Service categories | features/services/services_page.dart | Existing service search, category/provider rows and direct provider contact; no new promotions. |
| customer I04 | Service provider listing | features/services/services_page.dart | Existing service search, category/provider rows and direct provider contact; no new promotions. |
| customer I05 | Service details | features/services/services_page.dart | Existing service search, category/provider rows and direct provider contact; no new promotions. |
| customer I06 | Promotional sections | features/services/services_page.dart | Existing service search, category/provider rows and direct provider contact; no new promotions. |
| customer J01 | Grocery search | DEFERRED | SR-02/approved backlog: grocery recognition screens are not implemented by this redesign. |
| customer J02 | Voice ordering | DEFERRED | SR-02/approved backlog: grocery recognition screens are not implemented by this redesign. |
| customer J03 | Voice recording | DEFERRED | SR-02/approved backlog: grocery recognition screens are not implemented by this redesign. |
| customer J04 | Recognized items | DEFERRED | SR-02/approved backlog: grocery recognition screens are not implemented by this redesign. |
| customer J05 | Edit detected items | DEFERRED | SR-02/approved backlog: grocery recognition screens are not implemented by this redesign. |
| customer J06 | Image upload | DEFERRED | SR-02/approved backlog: grocery recognition screens are not implemented by this redesign. |
| customer J07 | Image processing | DEFERRED | SR-02/approved backlog: grocery recognition screens are not implemented by this redesign. |
| customer J08 | Detected items review | DEFERRED | SR-02/approved backlog: grocery recognition screens are not implemented by this redesign. |
| customer J09 | Quantity adjustment | DEFERRED | SR-02/approved backlog: grocery recognition screens are not implemented by this redesign. |
| customer J10 | Add all to cart | DEFERRED | SR-02/approved backlog: grocery recognition screens are not implemented by this redesign. |
| customer K01 | Bill payment dashboard | DEFERRED | SR-02 bill payment provider flows are outside the current application. |
| customer K02 | Bill categories | DEFERRED | SR-02 bill payment provider flows are outside the current application. |
| customer K03 | Select bill category | DEFERRED | SR-02 bill payment provider flows are outside the current application. |
| customer K04 | Enter bill details | DEFERRED | SR-02 bill payment provider flows are outside the current application. |
| customer K05 | Bill information | DEFERRED | SR-02 bill payment provider flows are outside the current application. |
| customer K06 | Payment summary | DEFERRED | SR-02 bill payment provider flows are outside the current application. |
| customer K07 | Payment confirmation | DEFERRED | SR-02 bill payment provider flows are outside the current application. |
| customer K08 | Payment success | DEFERRED | SR-02 bill payment provider flows are outside the current application. |
| customer L01 | Customer profile | features/profile/profile_pages.dart; features/addresses/addresses_page.dart; features/help/help_page.dart | Avatar/name/contact header card, icon menu rows, existing account/address/notification/legal/help actions. |
| customer L02 | Edit profile | features/profile/profile_pages.dart; features/addresses/addresses_page.dart; features/help/help_page.dart | Avatar/name/contact header card, icon menu rows, existing account/address/notification/legal/help actions. |
| customer L03 | My addresses | features/profile/profile_pages.dart; features/addresses/addresses_page.dart; features/help/help_page.dart | Avatar/name/contact header card, icon menu rows, existing account/address/notification/legal/help actions. |
| customer L04 | Add address | features/profile/profile_pages.dart; features/addresses/addresses_page.dart; features/help/help_page.dart | Avatar/name/contact header card, icon menu rows, existing account/address/notification/legal/help actions. |
| customer L05 | Edit address | features/profile/profile_pages.dart; features/addresses/addresses_page.dart; features/help/help_page.dart | Avatar/name/contact header card, icon menu rows, existing account/address/notification/legal/help actions. |
| customer L06 | Payment methods | features/profile/profile_pages.dart; features/addresses/addresses_page.dart; features/help/help_page.dart | Current direct-to-vendor payment behavior retained; no payment-method management invented. |
| customer L07 | My Khata contacts | features/profile/profile_pages.dart; features/addresses/addresses_page.dart; features/help/help_page.dart | Avatar/name/contact header card, icon menu rows, existing account/address/notification/legal/help actions. |
| customer L08 | Reports & insights | features/profile/profile_pages.dart; features/addresses/addresses_page.dart; features/help/help_page.dart | Separate customer financial insights are deferred. |
| customer L09 | Notifications | features/profile/profile_pages.dart; features/addresses/addresses_page.dart; features/help/help_page.dart | Avatar/name/contact header card, icon menu rows, existing account/address/notification/legal/help actions. |
| customer L10 | Help & support | features/profile/profile_pages.dart; features/addresses/addresses_page.dart; features/help/help_page.dart | Avatar/name/contact header card, icon menu rows, existing account/address/notification/legal/help actions. |
| customer L11 | Invite & earn | features/profile/profile_pages.dart; features/addresses/addresses_page.dart; features/help/help_page.dart | Referral/reward functionality is deferred. |
| customer L12 | App settings | features/profile/profile_pages.dart; features/addresses/addresses_page.dart; features/help/help_page.dart | Avatar/name/contact header card, icon menu rows, existing account/address/notification/legal/help actions. |
| customer L13 | Language selection | features/profile/profile_pages.dart; features/addresses/addresses_page.dart; features/help/help_page.dart | English-only scope; no language selector. |
| customer M01 | Notification listing | features/notifications/notifications_page.dart | Role-filtered inbox/category/message cards and existing read/clear controls. |
| customer M02 | All notifications | features/notifications/notifications_page.dart | Role-filtered inbox/category/message cards and existing read/clear controls. |
| customer M03 | Orders notifications | features/notifications/notifications_page.dart | Role-filtered inbox/category/message cards and existing read/clear controls. |
| customer M04 | Payment notifications | features/notifications/notifications_page.dart | Role-filtered inbox/category/message cards and existing read/clear controls. |
| customer M05 | Offer notifications | features/notifications/notifications_page.dart | Role-filtered inbox/category/message cards and existing read/clear controls. |
| customer M06 | Notification details | features/notifications/notifications_page.dart | Role-filtered inbox/category/message cards and existing read/clear controls. |

## Admin existing routes

| Existing route / view | Mockup pattern | Implemented structure |
|---|---|---|
| /login | Auth / login | Responsive page header and retained server-owned content; split auth, toolbar/table, metric panels or grouped form composition as applicable. All existing form actions, hidden fields and permission checks remain. |
| /totp | Auth / OTP adaptation for required authenticator | Responsive page header and retained server-owned content; split auth, toolbar/table, metric panels or grouped form composition as applicable. All existing form actions, hidden fields and permission checks remain. |
| /dashboard | Dashboard / overview | Responsive page header and retained server-owned content; split auth, toolbar/table, metric panels or grouped form composition as applicable. All existing form actions, hidden fields and permission checks remain. |
| /vendors | Vendors / list | Responsive page header and retained server-owned content; split auth, toolbar/table, metric panels or grouped form composition as applicable. All existing form actions, hidden fields and permission checks remain. |
| /vendors/[id] | Vendors / profile | Responsive page header and retained server-owned content; split auth, toolbar/table, metric panels or grouped form composition as applicable. All existing form actions, hidden fields and permission checks remain. |
| /customers | Customers / list | Responsive page header and retained server-owned content; split auth, toolbar/table, metric panels or grouped form composition as applicable. All existing form actions, hidden fields and permission checks remain. |
| /customers/[id] | Customers / profile | Responsive page header and retained server-owned content; split auth, toolbar/table, metric panels or grouped form composition as applicable. All existing form actions, hidden fields and permission checks remain. |
| /kyc | Vendors / KYC queue | Responsive page header and retained server-owned content; split auth, toolbar/table, metric panels or grouped form composition as applicable. All existing form actions, hidden fields and permission checks remain. |
| /kyc/[id] | Vendors / KYC case | Responsive page header and retained server-owned content; split auth, toolbar/table, metric panels or grouped form composition as applicable. All existing form actions, hidden fields and permission checks remain. |
| /categories | Categories / editor | Responsive page header and retained server-owned content; split auth, toolbar/table, metric panels or grouped form composition as applicable. All existing form actions, hidden fields and permission checks remain. |
| /plans | Plans / catalog | Responsive page header and retained server-owned content; split auth, toolbar/table, metric panels or grouped form composition as applicable. All existing form actions, hidden fields and permission checks remain. |
| /plans/vendors/[id] | Plans / assignment | Responsive page header and retained server-owned content; split auth, toolbar/table, metric panels or grouped form composition as applicable. All existing form actions, hidden fields and permission checks remain. |
| /reports | Reports / export | Responsive page header and retained server-owned content; split auth, toolbar/table, metric panels or grouped form composition as applicable. All existing form actions, hidden fields and permission checks remain. |
| /admins | Settings / admin users | Responsive page header and retained server-owned content; split auth, toolbar/table, metric panels or grouped form composition as applicable. All existing form actions, hidden fields and permission checks remain. |
| /audit-logs | Settings / audit log | Responsive page header and retained server-owned content; split auth, toolbar/table, metric panels or grouped form composition as applicable. All existing form actions, hidden fields and permission checks remain. |
| /cms | CMS / FAQ and legal content | Responsive page header and retained server-owned content; split auth, toolbar/table, metric panels or grouped form composition as applicable. All existing form actions, hidden fields and permission checks remain. |
| /config | Settings / application configuration | Responsive page header and retained server-owned content; split auth, toolbar/table, metric panels or grouped form composition as applicable. All existing form actions, hidden fields and permission checks remain. |
| /privacy | Settings / privacy requests | Responsive page header and retained server-owned content; split auth, toolbar/table, metric panels or grouped form composition as applicable. All existing form actions, hidden fields and permission checks remain. |
| / | Admin workspace | Responsive page header and retained server-owned content; split auth, toolbar/table, metric panels or grouped form composition as applicable. All existing form actions, hidden fields and permission checks remain. |

## Required adaptations

- Mobile typography uses bundled Manrope 400-800. Small coral CTA labels use dark navy to retain AA contrast; tap targets remain at least 48dp. Icon artwork uses the existing Material icon system, rather than copying platform-dependent emoji.
- Existing Customer navigation retains Orders and excludes deferred Money. Vendor navigation retains all five destinations and the product label, with a raised product action.
- Existing combined onboarding, checkout, POS and subscription forms remain combined: mockup steps are arranged within the existing workflow, without new business stages or API calls.
- Real metrics are preserved, including very large monetary values. Long figures receive a full-width card instead of splitting digits across narrow dashboard columns. Historical charts, ratings, growth percentages, promotions, driver positions and ETA are not fabricated.
- Existing legal consent, account linking, private-document masking, permission-denial, offline and saved-request recovery remain available even where the static mockup has no equivalent.
- Existing screens without a dedicated reference inherit the owning module layout. No new route, controller, API endpoint, backend rule, schema or package dependency is introduced.
