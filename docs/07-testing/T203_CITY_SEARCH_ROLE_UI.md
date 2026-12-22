# T-203 City search, compact actions and shared role navigation

READY_FOR_VERIFY, 2026-12-21. Implements the user's five UI/functionality requests.
ADR-049 records the accepted interaction changes and retained delivery rules.

## Delivered behavior

- Customer search and vendor/favourite lists share editable city and name/product
  search controls. Default city comes from the selected saved/manual delivery
  location; location changes recreate the scoped controller. Requests trim inputs,
  preserve category/sort, reset pagination on filter changes and keep paging in the
  same city. Clearing the city lists all vendors serving the chosen delivery area.
- Discovery accepts optional `city` (0–100 chars), compares trimmed exact city
  names case-insensitively, and includes vendor city in free-text matching. Cursor
  context includes normalized city. Existing radius/pincode, verified/active user,
  category and active-plan gates remain enforced. ID-based reads ignore search
  filters while retaining eligibility; selecting another city never expands a
  vendor's delivery area. API DTO/OpenAPI/TypeScript/Dart clients regenerated.
- Shared buttons default to medium/content width, with tighter padding, 13dp
  labels, 18dp action icons and smaller shadows. Native controls use matching
  compact styles. Retain >=48dp padded targets, disabled/busy/loading callbacks,
  colors and 200% wrapping. Explicit large controls and navigation tiles remain
  available. The wrapper uses bounded content height so footers do not consume
  the page. Action groups stack at narrow/large-text sizes.
- Vendor Home now uses the same brand header, drawer/menu-row presentation and
  rounded bottom-navigation style as Customer Home. Business photo/name/city and
  verification remain visible. Vendor tabs retain Home/Orders/Catalog/Clients/More
  and existing business actions. Both drawers reuse RoleMenuDrawer with guarded,
  role-specific routes; Customer's ordered-vendor section remains present.
- Customer tabs: Home, Khatabook, Expenses, Services, Profile. Orders remains in
  the drawer and existing Home/order/deep-link flows. Expenses is its own branch
  at `/customer/expenses`; the old `/customer/orders/expenses` redirects there.
  Expense source-order drilldowns reuse CustomerOrderPage under
  `/customer/expenses/orders/:id`, retaining one navigator and Back to Expenses.
  Original order and subscription detail URLs remain valid.
- Reviewed action groups across forms, lists, contact, finance, report, legal,
  order and subscription screens. 24 explicit secondary view/edit/contact/legal/
  history buttons across 15 screens become identifiable underlined text links.
  Subscription edit/skip/cancel links and pause/resume secondary buttons reduce
  action competition; approvals/rejections, order/reorder/cart, payment claims,
  delivery transitions, primary saves and critical retries remain buttons with
  their original permission checks and confirmation dialogs. No count-based
  automatic button conversion was introduced. Audit: ignored action-review.json.

## Executed checks

- 130 affected mobile tests PASS (router, Home/search, discovery, dashboard,
  subscriptions/approval, Orders and Expenses). Four additional real-font search
  layout/interaction cases PASS at 320dp/100%, 320dp/200%, 840dp/200% and
  1280dp/100% (134 unique mobile cases). Shared Customer/Vendor drawer tests at
  200% and hidden-Orders/legacy Expenses routing are included in the 130.
- 31 unique UI-kit cases PASS: 30-case focused shared layout/control run plus
  the new bounded-footer case, rechecked with the five-case compact-actions file.
  Includes >=48dp targets, link callbacks/disabled/underline state, narrow/200%
  reflow, five visible order cards, existing density and navigation checks.
- Six real PostgreSQL/HTTP discovery cases PASS in the isolated synthetic DB:
  city case/trim matching, name/product/city search, paging/filter cursor scope,
  eligibility, ownership/role failures, favourites and published-data access.
  New city fixtures initially preceded an existing exact-count eligibility test;
  moved them after it, without weakening assertions or production checks.
- API build and changed-file ESLint PASS. Fresh isolated API compilation PASS.
  Mobile, UI-kit and regenerated Dart-client analyses have no issues. Generated
  Dart formatting removes raw generator whitespace. Real-font/icon city-search
  render inspected; output is an ignored review artifact, not a golden baseline.
- Initial mobile failures exposed a footer wrapper expanding under bounded
  constraints, two stale route/visibility expectations, and an Expense route test
  requiring the actual enabled-auth fixture. Fixed wrapper sizing, preserved
  legacy redirects and used actual order-detail fixtures in the Expense branch;
  full affected rerun passes. Existing approval/mutation tests remain included.
- Read-only local runtime city query PASS: existing Customer default location
  returns one same-city vendor, missing city returns zero, no business-data writes
  or names/contact/address values logged. Final local/public readiness 200,
  protected anonymous reads 401 and subscription-worker heartbeat PASS.

Evidence: `build/t203-city-role-ui/` and clean native results under
`build/subscription-delivery-fix-20261215/t203-city-final-*` (ignored).

## Android/runtime handoff

APK 2017: `build/testing-20261221-city-ui-v2017/SupplyBiz-v2017-dev-arm64-debug.apk`.
62,310,773 bytes; SHA-256:
`7794bc2711dc92013f0e3a21e60bebd99248f09bb389b7600d8bb29baf555d4c`.
ARM64 dev/debug, package `in.supplybiz.mobile.dev`; same update certificate, version
increased from 2016. Build (75s), archive CRC/ABI/artwork/current feature/new route/
city markers, URL, signature v2, manifest and 16KB alignment PASS.

Reused the approved healthy tunnel. Replaced only the identified development API
with the tested fresh compiled city-search artifact. Kept the subscription-only
worker, database and existing authentication/business rules. No schema migration,
new dependency, data reset, production/store deployment or handset/manual PASS.
Runtime metadata and rollback entrypoint are preserved in the evidence folder.

Manual review pending: install 2017 as an update; choose the Customer location and
verify same-city vendors; change/clear city and combine with name/product search;
exercise Khatabook/Expenses and Orders from the drawer; open an expense's source
order and go back; compare both role menus; check primary operations and secondary
links on a phone with large text. Manual confirmation is required before DONE.
