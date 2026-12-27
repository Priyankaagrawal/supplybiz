# T-215 Vendor Orders and My Profile reference design

Status: READY_FOR_VERIFY, 2026-12-24. Manual Android review pending.

The supplied Orders and My Profile screenshots extend the approved Vendor visual
language. The existing Vendor business/settings hub (`/vendor/settings`, already
used by the dashboard profile action) becomes My Profile. Orders, order details,
the hub and its business/delivery forms reuse the Vendor brand frame, orange
section bands, rounded white cards and outlined icons. Customer-role/Admin UI,
tab destinations/order and shared account-profile screens remain unchanged.

## Presentation and preserved behavior

- Orders retain Orders/Subscriptions tabs and independent state, all nine status
  filters, exact server counts, existing name/order search, date input/validation,
  refresh, cached/error/retry states, paging and existing typed detail navigation.
  Status cards use matching cart/receipt/truck/check icons; summaries use server
  totals, never the size of the loaded page. Customer initials/name/mobile,
  order number, actual status, delivery date/time slot and amount remain factual.
  Older cached rows lacking display fields still show the real order number.
- The user explicitly approved the New Order shortcut. It uses typed branch `go`
  to the existing customer selection page. Creation, identity/address selection,
  restrictions, pricing, Review Bill and confirmation remain in the existing flow.
- Profile shows owned business/account details and existing uploaded shop/account
  media through the existing Dashboard/Profile controllers, plus real KYC and
  assigned-plan information. Existing IST plan validity formatting is reused.
  Business information, KYC/bank, service area, delivery, notification/subscription
  settings, plans, legal pages, help, role switch, logout and deletion stay reachable.
  Refresh moves to a labeled 48dp toolbar icon. Edit opens the existing business
  editor; personal account/photo editing remains in the existing account entry.
- Reference-only sample business-since/service-type values, payout features and a
  new camera workflow are not fabricated or introduced. Uploaded images are used
  when available; no unrelated stock imagery or sample shop image is substituted
  for a vendor's real identity.
- Native controls retain labels and 48dp targets. Large text uses more space for
  labels and fewer decorative glyphs. Header actions reflow; constrained large-text
  viewports omit the decorative subtitle to avoid overflow while retaining actions.

## Additive existing API projection

The existing order-list payload lacked the contact fields needed by the reference.
`OrderResult.customerDisplayName` and `customerDisplayMobile` are optional display
fields. Only the authenticated Vendor owned-order list emits them, from the related
vendor-customer record. The transaction, ownership scope, filters, ordering, paging,
totals, money, state changes and all other service methods are unchanged. Customer
list responses omit these fields. Existing required `OrderDetail.customerName` and
`customerMobile` fields are unchanged, and old cache/client compatibility is retained.

OpenAPI was generated from DTO source; the two affected Dart models/serializers,
matching TypeScript types and normalized docs were regenerated. No database or
input-contract changes. The local development API was compiled and its confirmed
process replaced with `build/t215-vendor-orders-profile/start-api.cjs` (PID 25620).
Existing database, subscription worker and Cloudflare tunnel retained. Final local
and public readiness/authentication restrictions and worker heartbeat checks pass.

## Verification

- 46 focused mobile checks pass: existing orders/transitions, 500-row lazy-list
  selection/search, detail/accept/Back, confirmation with delayed responses and
  320px/200% text, tab state/counts, business/delivery validation and reference renders.
- 16 existing Vendor Dashboard/Product/Create/Edit layout checks pass with the
  shared header. Two API projection tests verify Vendor-only fields, unchanged
  Customer responses, ownership, filters and paging. API build/typecheck/lint pass;
  mobile analysis is clean. Total focused checks: 64.
- All original page callbacks and business/validation/save methods are preserved;
  the approved shortcut and existing business-edit entry are the added UI delegates.
  Other service methods are identical after Windows line-ending normalization.
  API paths are identical; only the two order response schemas gain optional fields.
  Required detail fields remain required. 987 protected files have no unexpected
  changes; all pre-existing localization values are retained.
- The long-list test now models the actual nested order route structure and retains
  its end-of-list selection, Back and search assertions. Changed card controls are
  located by their accessible labels. No tests/checks are disabled or suppressed.

Evidence: `build/t215-vendor-orders-profile/`: `final-ui.log`, `frame-final.log`,
`analysis-clean.log`, `api-presentation-final.log`, `api-types-final.log`,
`api-lint.log`, `api-build.log`, `ui-preservation.json`, `scope-preservation.json`,
and actual Flutter page renders in `review.html`. These are review captures, not
screenshot baselines. No new APK or device/manual PASS is claimed.

Manual review: compare Orders/Profile on Android; search/filter/date/page through
orders, switch both tabs, open/accept/reject and return, use New Order through
customer selection, verify actual media/contact/KYC/plan data, edit business and
delivery settings, refresh and review offline/large-text/keyboard states. Retain
READY_FOR_VERIFY until manual PASS.
