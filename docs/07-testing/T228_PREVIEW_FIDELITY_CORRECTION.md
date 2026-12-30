# T-228 — Preview fidelity correction

Follow-up requested 2026-12-29; handoff 2026-12-30.
Status: READY_FOR_VERIFY for the corrected UI; manual Android/visual PASS pending.

The previous implementation retained too much of the old structure. Comparing
all 27 audited views and the subscription approval variation against the
approved previews showed missing subtitles, oversized single-column forms,
actions on separate rows, incomplete card grouping and mismatched footers.
The earlier gallery also compared an Edit subscription state against a Create
subscription concept. The corrected gallery uses the matching Create state.

## Corrected presentation

- Match the preview's white Vendor/account branding, orange Customer header,
  rounded orange headings, exact heading/subtitle copy, Manrope typography,
  card borders, spacing and compact labelled form controls. Check actual header
  paint and filter-label contrast visually as well as testing layout.
- Pair related city/state, date/slot, charge/minimum and limit/window fields.
  Keep original controllers, keys, field limits, validators and save payloads.
  Coordinate fields remain in their original Form and automatically stay visible
  while invalid; valid coordinates can be expanded through Location details.
- Separate business information/address and charges/slots into the preview's
  cards. Keep both service-area saves separate. Compact existing location help
  without altering PIN selection, GPS permission handling or manual coordinates.
- Restore reference action placement: Add Address, Profile Save, Logout and
  Review Bill footers; inline address edit/delete, holiday deletion and document
  upload/preview icons; same-line Add Customer/Daily links; quantity stepper;
  one paired Reject/Approve footer, with no duplicate approval controls.
- Keep subscription identities, schedule, server amounts, existing count strip
  and management actions compact. The original confirmation/action method is
  retained unchanged. Original cutoff, postpaid, plan and settings guidance stays
  accessible through Details.
- Group account menus, role choices/sessions, app/version/legal content and
  notification preferences. Remove a duplicate profile avatar. Customer Help
  uses the preview's three-column topic layout and grouped contact information;
  unpublished support contacts remain unavailable.
- Reuse existing artwork, selected category information and uploaded photos.
  All existing asset files remain unchanged. Unknown vendor categories use a
  semantic storefront fallback instead of unrelated grocery artwork.

No API, Admin, schema, controller, route, permission, financial calculation or
business-rule change is included. Mobile number/OTP branches and the existing
Customer Profile tab remain in their approved flows. Scoped component options
retain their defaults for other screens.

## Verification

- **255 focused Flutter tests pass**, including 84 responsive render checks of
  all 28 views at 390dp/100%, 320dp/200% text and 768dp/100%.
- **28 additional matching-viewport captures pass** at 390 × 844, with lower
  sections captured where pages scroll. The Create subscription example selects
  customer/product/slot through the real controls using existing synthetic
  fixtures; it sends no server mutation.
- Analysis of application code and the affected test groups is clean.
- Original action expressions and non-presentation operations pass AST
  comparisons. Equivalent button `onPressed` to menu `onTap` bindings are
  normalized in the check; expression bodies remain identical. Two explicitly
  presentation-only bag-painter methods add the white Customer-header variant;
  their original default drawing remains intact.
- **949 protected files remain unchanged**, including 32 controllers, eight
  routing files and existing API/Admin/generated-client/asset sources.
- Gallery role/search filters, all 56 comparison images, mobile width and page
  errors are checked in headless Chrome. Current render artifacts are not golden
  baseline replacements.
- Updated UI selectors retain the original tests' save payload, disabled-action,
  permission-prompt, validation, OTP/deletion and financial assertions. Tests
  now target the intended vertical scroller when horizontal filters also exist.

Evidence under `build/t228-preview-correction/`: `final-tests.log`,
`matching-mobile.log`, `analyze-final.log`, `preservation.json`, `scope.json`,
`gallery-verification.json` and `audit.json`.

## Review and Android handoff

[Actual corrected screens and approved previews](../../build/t228-preview-correction/review.html).
The gallery includes all views, mobile/large-text/tablet captures, lower-page
captures and the previous APK 2040 layouts for comparison. Live names, amounts,
dates, eligibility and CMS content legitimately differ from illustrative sample
content. Native Flutter captures omit the decorative OS clock/status bar.

APK 2041 packaging and connection status:
`build/testing-20261229-preview-correction-v2041/README.md`.
No handset installation, manual visual acceptance, store publication or
production deployment is claimed. Confirm the real-device appearance and the
existing actions before marking T-228 DONE.

## Delivery price alignment follow-up (2026-12-30)

Place the unchanged order total beside the product details, aligned to the right
and vertically centered as in the approved card. Multiple products retain one
order total. Narrow cards and large text retain a stacked fallback for readability.
All 14 existing delivery tests and four actual captures (mobile, tablet, 200% text
and matching mobile viewport) pass. Updated preview:
`build/t228-preview-correction/mobile/vendor-deliveries-390-100.png`.
This follow-up is source/preview only; no new APK or manual acceptance is claimed.

## Subscription controls and Orders header follow-up (2026-12-30)

Selected subscription status chips explicitly use white labels. The quantity
control now has peach ends, a flat white editable center and pack size beside
the Quantity label; original bounds, validation and callbacks remain intact.
Orders uses the reference orange gradient, title/subtitle together and an inline
New Order action. The current implementation retains the white brand bar plus
orange title banner shown in the Orders comparison; the alternative single
orange branded header remains a pending user preference.

Six mobile/large-text/tablet renders and two matching-viewport captures pass.
All 16 subscription, Orders tab and approval/rejection navigation checks pass;
the older navigation selector now targets the existing View order icon tooltip
and the vertical scroller. No operational assertions were removed. Source and
preview only; T-228 remains READY_FOR_VERIFY.
