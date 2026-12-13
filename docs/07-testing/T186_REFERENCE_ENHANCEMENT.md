# T-186 Vendor and Customer visual enhancement

13 December 2026. The user's attached SupplyMate image is visual inspiration;
Supply Biz retains its coral/cream brand, bundled Manrope and existing features.

## Screen review and implementation

| Area | Existing gap | Implemented presentation |
|---|---|---|
| Customer Home | No welcome section; search resembled an ordinary action button; most categories used a generic shop glyph | Compact role-specific welcome panel, illustrated with local home/delivery vectors; dedicated search entry with magnifier and direction cue; category-specific outlined icons on restrained tinted tiles |
| Customer Services | All categories used the same shop glyph; unnecessary nested card surfaces | Same category visuals as Home, simpler tile composition; exact existing availability, disabled state, labels and category destinations retained |
| Customer Search | Input had no search affordance | Leading magnifier on the existing input; existing submission, location, query and recent-search behavior retained |
| Vendor Dashboard | Dense three-column metrics, plain metric icons and visually identical quick actions | Two-column responsive metric layout, icon containers, subtle surfaces and existing-destination cues; distinct role welcome; purpose-based action tints |
| Both roles: order, payment and verification indicators | Shared status pills relied on text/color alone | Outlined state-specific icons plus existing labels; success/warning/error/info/paused treatments; wrapping at larger text sizes |
| Both roles: orders, Khata and subscriptions | Identical inbox empty graphic across unrelated records | Contextual receipt, wallet and recurring-calendar vectors on a restrained illustrated backdrop; existing messages/actions unchanged |
| Both role navigation shells | Selected state depended on color and icon background | Additional selected-tab underline; existing tab order, destinations, labels, role boundaries and navigation stacks retained |
| Other screens using shared quick actions/status/empty components | Inconsistent visual weight | Shared scalable spacing, larger vector glyphs and accessible label contrast apply automatically |

No new service categories, financial metrics, bills, promotional claims, payment
capabilities or navigation were copied from the reference. Existing API data
controls what appears and what is available. Unknown categories have a neutral
shop fallback. All artwork uses built-in vector icons; no remote illustration
downloads, image assets, dependencies or backend/schema/controller changes.

## Validation

- 105 affected mobile tests pass across Home/location/search, Services,
  Vendor dashboard, Customer/Vendor orders, real-router order acceptance,
  create/View order/Back, Khata, subscriptions and navigation.
- 11 shared-component tests pass, including labelled touch targets, status
  indicators, 320dp navigation and 200% text. These are automated checks, not
  Android TalkBack acceptance.
- Mobile and UI-kit analysis pass. Existing phone build/signature/URL validation
  is recorded with the new testing APK handoff.
- Six one-off widget review renders cover Customer Home and Vendor dashboard
  at 390dp, normal/200% text, including scrolled dashboard actions. Reviewed
  Manrope/icon rendering and wrapping; no overflow exceptions. These are actual
  Flutter widgets with synthetic HTTP fixtures, not native handset screenshots,
  mockups or screenshot baselines. They are not production account data.
- New public testing API readiness returns 200, unauthorized Vendor settings
  returns 401, and the actual published testing Terms/Privacy endpoints return
  200. Production legal content remains pending independently.

Evidence: `build/ui-enhancement-20261213/`; APK/runtime evidence:
`build/testing-20261213/`. No new real-account orders, subscriptions, verification
changes, plan grants or data edits were performed. No full-app regression,
production release or physical-device PASS is claimed.

APK: `build/testing-20261213/SupplyBiz-debug-20261213-ui.apk`.
Replacement API: `https://alan-growing-latino-weights.trycloudflare.com/api/v1`.
Universal ARMv7/ARM64/x86_64 dev debug APK passes ZIP, package, embedded URL,
signature and matching previous update-certificate checks. No handset install
was performed. Earlier testing APKs are preserved for rollback.

## Manual acceptance

Install the new APK as an update. Review Vendor Home metrics/actions and Customer
Home/categories/search/Services at normal and large text, including a small phone.
Check tab selection, category disablement, order states and representative empty
Orders/Khata/Subscriptions screens. Confirm existing order create > View order >
Back, accept, search, link and subscription flows still behave as expected.
Physical-handset/TalkBack and the user's visual/manual PASS remain pending before
the task can be DONE. Keep the local API/database and tunnel running for testing.
