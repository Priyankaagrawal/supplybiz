# T-186 icon-label readability follow-up

13 December 2026. User's Dashboard screenshot showed Customers and collection
splitting mid-word, oversized action rows and a lowered label under the raised
Products navigation icon. This remains a source-only UI task: no APK build,
packaging, export or install is authorized or performed.

## Changes and reviewed sections

| Section | Change |
|---|---|
| Vendor Dashboard quick actions | Shorten `Payments & collection` to `Payments` for the shortcut only; retain the full screen heading and existing destination. Use actual label/font measurements instead of a fixed four-column grid, allowing Add product, Customers and Quick Sale to remain whole. |
| Customer Home categories | Use the same responsive grid with a two-line allowance for compound category/availability labels. Size cells to complete words; do not shorten API category names or remove coming-soon states. |
| Customer Services categories | Replace the fixed two-column width with the shared measured grid, capped at two columns. Existing availability/disabled checks and category links remain identical. |
| Vendor bottom navigation | Show `Catalog` for Products and `Clients` for Customers. Full original Products/Customers names remain in tooltips and accessibility labels; page headings and destinations are unchanged. |
| Both role bottom navigation | Reserve the same 56dp icon slot for every tab so the raised product icon does not push its label down. Measure labels at the user's font scale, keep them single-line, and reflow into balanced extra rows when they cannot fit. Keep all five destinations visible and preserve their order and selected-tab behavior. |
| Other icon sections | Reviewed metric tiles, icon menu rows, product action rails, state icons and form controls. Their existing word-wrapping/expanded text or icon-only tooltips are appropriate; no unrelated redesign. |

The grid switches to horizontal icon/label tiles when only one column fits at
large text. No ellipsis, FittedBox or font-scale clamping is added to solve the
reported labels. No action or destination is removed. Branding, outlined icons, colors,
Manrope and minimum touch targets are retained.

## Validation and limits

- 40 affected mobile tests pass: Vendor dashboard/drill-down/add-product,
  Customer Home/location/search/link refresh, Services/category availability,
  role/deep-link guards and navigation stacks. HTTP remains synthetic.
- 25 shared-component tests pass, including nine new Vendor/grid label-fit cases at
  320/360/840dp and 100/130/200% text. Rendered paragraph line boxes verify
  complete one-line shortcut/tab labels, common normal-size label baselines,
  callback delivery and selected destination behavior. Existing touch-target,
  labeling and contrast checks remain enabled. Two explicit Customer navigation
  cases also verify Home/Orders/Khata/Services/Profile at normal and 200% text.
- One-off actual Dashboard/real-router renders with dummy data reviewed at
  normal, 130% and 200% text. These are source-widget review artifacts, not
  native screenshots, mockups or screenshot baselines.
- Mobile and UI-kit static analysis report no issues; final render/component
  checks pass. Evidence is under `build/icon-labels-20261213/`.

Preview: [normal Dashboard](../../build/icon-labels-20261213/vendor-1.0x.png),
[130% Dashboard](../../build/icon-labels-20261213/vendor-1.3x.png),
[200% Dashboard](../../build/icon-labels-20261213/vendor-2.0x.png).

Only labels, layout widgets and generated localization output change. All
callbacks, eligibility rules, role permissions, route destinations, branches,
data fields, controllers, APIs and backend/database behavior remain unchanged.
The existing router test now expects the new visible `Catalog` label; it still
tests the same role/branch behavior. No tests or accessibility checks disabled.

The earlier no-APK restriction remains in effect. Existing APKs do not contain
these changes. Physical-device/TalkBack and user visual acceptance remain
pending; source is READY_FOR_VERIFY, not DONE/manual PASS.
