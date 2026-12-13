# Compact form controls ? T-186 follow-up

Status: READY_FOR_VERIFY ? 2026-12-13 ? source only. No APK build/export/package or native installation.

The attached compact Record payment image is the layout reference. All mobile Dart sources and shared field components were searched; 103 labeled control declarations in 26 mobile files and two shared component files were migrated. Repeated field helpers expand into multiple runtime fields, so these are declaration counts rather than a claim of 103 unique screens. This follow-up supersedes the earlier compact-card audit?s decision to leave form spacing unchanged.

## Shared design

- `SbFieldLabel` places the original localized label above the border, never floating into values. Normal labels and values wrap naturally at enlarged text sizes. Original child keys, controllers, validators, limits, focus behavior and callbacks remain on the original controls. Accessible editable-field names are retained.
- Input decorations use a minimum 48dp height, 12dp horizontal/vertical padding, 12dp corner radius, consistent state borders and 48dp icon slots. They grow for multiline values, errors and enlarged fonts; no fixed-height clipping.
- Controlled character limits show the existing grapheme count beside the label. Uncontrolled fields retain the native counter. Search labels stay inline as hints instead of adding another row; filled search fields retain native semantics.
- Dropdown values use the shared body style, expanded width and aligned 20dp arrows. Existing menu contents and selection callbacks are unchanged.
- Shared wrapper spacing replaces redundant per-field padding in form helpers. Labels have a 4dp gap above controls and forms use a consistent small gap. Original helper/error text remains visible.
- Dialogs use the available phone width up to a 560dp tablet maximum, scroll when needed and retain access to actions. Record payment puts the customer name and existing payment notice before the fields, retains both existing character limits, shows a decorative calendar on the existing date-picker field and uses a filled Confirm action with a 48dp minimum target.

## Source inventory

| Source | Labeled declarations updated |
|---|---:|
| `apps/mobile/lib/features/addresses/address_editor.dart` | 1 |
| `apps/mobile/lib/features/auth/auth_pages.dart` | 1 |
| `apps/mobile/lib/features/availability/availability_page.dart` | 2 |
| `apps/mobile/lib/features/checkout/checkout_page.dart` | 4 |
| `apps/mobile/lib/features/customers/customers_page.dart` | 2 |
| `apps/mobile/lib/features/customers/customer_editor.dart` | 2 |
| `apps/mobile/lib/features/customers/vendor_order_page.dart` | 6 |
| `apps/mobile/lib/features/dashboard/dashboard_page.dart` | 1 |
| `apps/mobile/lib/features/deliveries/deliveries_pages.dart` | 4 |
| `apps/mobile/lib/features/discovery/discovery_page.dart` | 1 |
| `apps/mobile/lib/features/home/location_page.dart` | 1 |
| `apps/mobile/lib/features/home/search_page.dart` | 1 |
| `apps/mobile/lib/features/khata/customer_khata_page.dart` | 12 |
| `apps/mobile/lib/features/khata/vendor_khata_page.dart` | 10 |
| `apps/mobile/lib/features/onboarding/onboarding_pages.dart` | 1 |
| `apps/mobile/lib/features/orders/customer_orders_pages.dart` | 1 |
| `apps/mobile/lib/features/orders/orders_pages.dart` | 4 |
| `apps/mobile/lib/features/privacy/account_deletion.dart` | 1 |
| `apps/mobile/lib/features/products/products_page.dart` | 6 |
| `apps/mobile/lib/features/profile/profile_pages.dart` | 2 |
| `apps/mobile/lib/features/reports/reports_page.dart` | 2 |
| `apps/mobile/lib/features/sales/sales_page.dart` | 7 |
| `apps/mobile/lib/features/service_area/service_area_page.dart` | 1 |
| `apps/mobile/lib/features/settings/vendor_settings_page.dart` | 1 |
| `apps/mobile/lib/features/subscriptions/customer_subscriptions_pages.dart` | 10 |
| `apps/mobile/lib/features/subscriptions/vendor_subscriptions_pages.dart` | 17 |
| `packages/ui_kit/lib/src/components/sb_controls.dart` | 1 |
| `packages/ui_kit/lib/src/components/sb_filters.dart` | 1 |

This covers shared sign-in, Vendor onboarding/KYC/business/bank fields, delivery settings and coverage, customer create/edit, Vendor orders, product create/edit, availability, deliveries/collections, sales, Khata/payment dialogs, reports, profile/account deletion, Customer addresses/location, discovery/search, checkout/order filters and both subscription flows.

## Reviewed without a structural form rewrite

The OTP control already has an external label and retains its existing six-digit/autofill/input-formatting behavior. Its explicit padding remains; the theme normalizes state borders. The Customer order filter retains its multiline-friendly selected-value layout at enlarged text; it uses the shared external label and state borders. Screens containing only cards/lists/actions (including notifications, help, service category tiles and home summaries) do not need new fields. Existing date-only text filters remain text inputs; calendar icons were added only where an existing date-picker callback already exists. Deferred/unrouted features were not invented. Admin web forms are outside this Vendor/Customer mobile request.

## Verification

- Complete mobile host suite: **398 passed** (`build/form-controls-20261213/mobile-final-clean.log`).
- Complete UI-kit host suite: **32 passed**, including six form cases at 320/390/840dp and normal/200% text, external-label accessibility, validation, counters and actual dropdown selection (`ui-kit-pass.log`).
- Mobile and UI-kit static analysis: **no issues** (`mobile-final-analysis.log`, `ui-kit-analysis-pass.log`).
- Actual Record payment dialog: normal and 200% text fixture render **passed** (`payment-final.log`). Review images: `payment-after-1x.png` and `payment-after-2x.png` in the same ignored evidence folder. At 200%, content scrolls while actions remain accessible.
- AST comparison: all **104 native control declarations** retain their non-appearance arguments, normalizing formatting and the four lint-required single-statement braces. Original controllers, keys, keyboard/input formatting, callbacks, limits, initial values and validators remain (`argument-parity-pass.log`).
- Session-start source hash comparison: **no API, generated client, schema, routing or controller change**. Existing prior-session changes were preserved (`source-changes.json`, `source-before.json`).
- Regression test finders now locate original fields under their visible external labels; assertions and interactions remain. One pre-existing 100ms address-retry wait was intermittently insufficient under the full suite; replace it with a bounded wait on the same controller request, preserving its persistence, routing and role assertions.
- No golden baseline refresh, APK/Android build or installation. No new dependencies. No real account, production document or payment was used. Actual-widget previews use the existing Khata page and its synthetic HTTP fixture; they are not mockup renders or device captures. Physical-device/manual approval remains pending.
