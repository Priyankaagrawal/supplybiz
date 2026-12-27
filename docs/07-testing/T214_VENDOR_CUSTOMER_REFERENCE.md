# T-214 Vendor customer reference design

Status: READY_FOR_VERIFY (2026-12-23); manual Android review pending.

Scope: the user supplied Vendor Add Customer, Customer Listing and Customer Search
screens. Extend the approved T-208/T-210 Vendor design language to the existing
customer list/search, Add/Edit Customer and Customer Details views. Customer-role
and Admin screens are excluded. Existing Vendor Dashboard/Product reference work,
shared design tokens and bottom-tab destinations/order are retained.

## Presentation

- Reuse the Vendor brand header and orange page band with people/search glyphs.
- Add responsive summary cards backed by loaded customer/status/subscription data:
  Total, Active, Subscribed, Inactive. Each reuses its corresponding existing filter.
  The reference's unsupported "On Order" metric is not fabricated.
- Share rounded customer cards, deterministic pastel initial avatars, outlined
  phone/location icons, real status/subscription badges and a View Customer chevron.
  Linked/offline account information remains visible.
- Keep inline name/mobile search and all four existing filters, with a compact
  filter menu, selected-filter chip, clear control, real result count and existing
  subscription-management action. Loading, empty, error, cached, retry and paging
  remain available.
- Apply a peach people illustration banner, outlined icons and fields to Add/Edit;
  retain email, payment options, required fields, validation limits, focus behavior,
  linked-mobile lock, saved-request retry, save and cancel.
- Retain status changes and their confirmation in Customer Details. The reference's
  unsupported Note/type form fields and Active switch are not introduced.
- Bound desktop content widths, preserve text wrapping, scrolling and 48dp controls.
  Code-native people icons/initial avatars match the supplied artwork style; no
  unrelated stock images, emojis, placeholder dues or sample subscription products.

## Approved shortcut

The user explicitly approved "Add the existing-order shortcut" on search results.
It pushes the existing `/vendor/customers/:id/order/new` form, uses the same
`canEdit && ACTIVE` guard and explanatory tooltip as Customer Details, then refreshes
existing activity after return with the existing provider-identity/mounted guards.
No order mutation is performed by tapping the shortcut. All order validation,
address handling, server pricing, permissions and idempotency stay in the old flow.

## Preservation and verification

Evidence: `build/t214-vendor-customers-reference/` (ignored, synthetic fixtures).
`baseline.json` records the current workspace including earlier approved changes;
the original customer sources/ARB are captured separately. Check protected source
hashes, existing ARB values and editor method token preservation. API/controller,
schema, contracts/generated API clients, role routes, shared UI kit and Customer
application code must remain unchanged from this task's baseline.

Run existing customer-management regressions and focused shortcut/filter tests;
check list/search/create/edit/detail at 320/200%, 390/100%, 840/200%, 1280/100%.
Actual Flutter page captures are review artifacts, not screenshot baselines.
The runtime app retains its existing shell/bottom navigation; isolated page captures
do not add a second navigation bar. No APK, runtime, tunnel, backend or real-account
data changes are part of this UI request.

Results: 35 focused checks passed (13 existing customer-management regressions,
2 shortcut/filter behavior tests and 20 responsive page checks). Final analysis of
the changed pages, presentation helpers and tests is clean. The editor's text,
initialization, disposal, validation, save and completion methods are token-identical
to the captured original. Existing localization values are retained; new English
labels use generated localization output. Review: the ignored `review.html` links
five actual Flutter renders. Phone/tablet/desktop scrolling and 200% text checks
passed; no device/manual PASS is claimed.
Final preservation comparison checked 995 protected source files with zero changes;
all existing localization values are unchanged.

## Approved compact-actions follow-up (2026-12-23)

The user reviewed the preview and explicitly requested implementation plus a new
APK. Move search-result Add Order into the card's trailing action column as a cart
icon; place Call and Add Order icons in the Customer Details card. Both icon actions
retain localized tooltips/labels and 48dp targets, with visibly disabled styling.
Align Edit Customer and Mark Inactive/Active as equal-width outlined buttons in one
row; keep their existing callbacks/confirmation. Add 12dp gaps before/between Order
History, Current Subscription and Payments dropdowns. No activity read, pager,
mutation, route or permission changes.

36 focused checks pass, including icon placement/target size, dialer dispatch,
paired-button geometry, dropdown spacing, navigation/return, inactive restriction,
existing CRUD/offline rules and all 20 responsive checks. Analysis is clean.
AST comparison proves every callback/validator in `customers_page.dart` and
`customer_activity.dart` is identical to the pre-follow-up source. Updated actual
Flutter renders are in the review artifact. APK build/verification evidence is in
`build/testing-20261223-customers-v2024`; manual Android review remains pending.
APK 2024 build and archive/URL/UI markers/artwork, package/version, signature/update
certificate and 16KB alignment verification pass. Final local/public readiness and
authentication restrictions plus worker heartbeat pass; existing runtime retained.

## One-line address follow-up (2026-12-23)

Customer list/search cards now display addresses on one line with an ellipsis.
Customer Details explicitly opts into unrestricted wrapping, preserving the full
original address, including line breaks. The underlying address and all actions
remain unchanged. Only card/contact presentation and the Details opt-in changed.

23 focused checks pass with long, multi-line synthetic addresses across phone,
tablet, desktop and 200% text. Render assertions confirm ellipsis in list/search
and full, unclipped address text in Details. Final analysis is clean. Evidence:
`build/t214-address-ellipsis/final-tests.log` and `analysis.log`. Source-only change;
the previously delivered APK 2025 is unchanged. Manual Android review pending.

APK follow-up (2026-12-24): requested ARM64 testing APK 2026 now packages this
address fix and a new verified Cloudflare URL. Build/archive/embedded address and
UI markers/URL/assets, version/signature/update certificate and 16KB alignment
checks pass. Existing API and worker retained and healthy; final local/public
readiness and private-endpoint protection checked. Source unchanged during build.
Evidence: `build/testing-20261224-address-v2026/README.md`. Device review pending.

Manual Android review: open Vendor Customers; compare list/search/form to the
references, filter/clear, open customer details, verify inactive/offline restrictions,
open the approved Add Order shortcut and return, edit linked mobile, validate/save
and cancel, and review large-text/keyboard behavior. Do not mark DONE before PASS.
