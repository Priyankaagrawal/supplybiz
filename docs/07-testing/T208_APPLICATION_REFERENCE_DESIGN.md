# T-208 Application reference visual design

READY_FOR_VERIFY, 2026-12-22. User confirmed Customer and Vendor app only; Admin
is unchanged. Reference JPEGs are visual data, not functional instructions.

## Implementation and coverage

- Shared UI kit provides orange/white/cream tokens, bold dark headings, rounded
  white cards and shortcuts, outlined icons/fields, readable contrast, consistent
  native switches/dialogs/menus and reference navigation treatment. 48dp targets,
  field limits, real text scaling, states and component callbacks are retained.
- Existing 46 presentation files inherit the shared system. Detailed mapping:
  build/t208-reference-design/SCREEN_COVERAGE.md and screen-inventory.json.
- Dashboard identity uses actual business data/photo, with matching water category
  art where applicable. Existing order/completed/pending/sales metrics become
  responsive summary cards; date/updated text, all secondary exact metrics and
  tap destinations remain. Long values wrap without losing digits.
- Products: brand header and orange section banner with original guarded Add
  action, larger real photos, matching can/bottle illustration when no upload,
  compact edit/adjust/delete controls and original search/type filtering.
- Editor: brand/banner, original photo actions first, paired supported fields,
  outlined field icons, bold labels, compact numeric fields with limits intact,
  description counter, original active switch and save/delete flows.
- Preserve actual 5MB image limit, 500-character description, subscription price,
  stock tracking/adjustment, units/presets, validations and guards. Reference MRP,
  estimated profit, QR/assignment features and tab changes are not introduced.
- Customer Home shares accents and matching water category art; other packaged
  category/greeting/promotional artwork is retained. Actual uploads are primary.
- Three transparent PNG illustrations created with the imagegen skill/tool from
  supplied reference images: water-cans, water-can and water-bottles. No random
  stock images, new dependency/provider or backend/schema/API change.
- Existing native location buttons own their semantics directly; remove the
  redundant outer semantics tap delegate while preserving label/keyboard/action.
  Location permission guidance uses more readable text. All GPS/search/pincode
  functions, callbacks and explicit saves remain.

## Executed checks

- Complete mobile suite: 489 cases PASS (mobile-final-tests.log), including real
  router subscription approval/rejection at narrow/large-text sizes, Customer
  order/subscription/expense/Khatabook flows, role/session/logout, product upload/
  price/stock/save/delete validation, offline/pending/locked/error states.
- UI-kit suite: 67 cases PASS; clean UI-kit analysis. Covers controls, labels,
  navigation, compact layouts, field semantics, contrast and 200% text.
- Final 40 real-font responsive cases PASS: Customer Home/Search and Vendor
  Dashboard/Products/Editor/Plans/Payments/Notifications/Availability/Reports at
  320dp/200%, 390dp/100%, 840dp/200% and 1280dp/100%, scrolling through content.
  Eight additional Customer cases extend the earlier full-suite coverage; final
  Products/editor targeted checks also pass after compact-action refinement.
- Mobile analysis clean after final changes (analysis-clean-final.log). No tests,
  lints or security checks disabled; no golden baseline generation/refresh.
- Accessibility audit retained every check. The target-measurement helper now
  measures actual semantics/tap RenderBox owners rather than 2px clipped scroll
  fragments; the existing calibration still rejects 24dp and accepts 48dp.
  All eight journey/scale audits pass. Orange-on-peach contrast corrected.
- Product cached-list test scrolls to its repositioned search/action; auth menu
  test scrolls to Settings before tapping. Assertions remain; no route/auth logic
  changed. Render harness suppresses debug banners and preloads existing atlas
  before captures to avoid test-zone image decode timing artifacts.
- AST token comparison: 78 existing business callbacks and existing business
  methods identical. Normalize Dashboard tile tap delegation to onTap with the
  same expressions; explicitly account for removed duplicate semantics delegate.
  See callback-proof.json, business-method-proof.json, preservation-final.log.
- All 841 protected controller/API/router/client/contract files unchanged from
  task start. No account/business-data writes, backend/runtime/tunnel changes.

## Review and remaining manual checks

Final actual Flutter page captures and design-review.png/html are under
build/t208-reference-design. Synthetic fixture data; no fake device chrome or
phone frame. Captures show page content; existing shell navigation is verified
through the router/UI-kit tests. Final review includes Customer artwork.

Manual Android checks pending: open both roles and menus, view catalog/filter,
edit photo/fields, adjust stock and exercise existing confirmations; review long
text and exact amounts on tablets/desktop, Details dialogs, location/pincode and
subscription order approval. No handset/manual PASS, APK rebuild, production
publication or Admin redesign claimed. APK 2019 predates T-207/T-208 source work.
