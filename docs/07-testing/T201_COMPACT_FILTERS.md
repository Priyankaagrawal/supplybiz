# T-201 Compact reusable filter menus

READY_FOR_VERIFY, 2026-12-15. User screenshot highlights Entries/Upcoming plus four
source chips wrapping into too many rows, with the same pattern on other screens.
ADR-048 records the shared menu replacement and scope.

## Change

SbFilterBar wraps compact SbFilterMenu controls; SbFilterOption carries a typed,
localized label/value pair. Each control shows its current selection and chevron.
Native menus retain all options, selected checkmark and counts. Preserve theme
colors, 48dp minimum control/option targets, group/selection semantics and full
text scaling. Long values wrap without truncation; empty/temporarily absent choices
do not crash or display a fabricated selection. Native popup keyboard/focus behavior
is retained. Loading/pending states use each caller's existing enabled condition.

- Expenses: one View + Source bar replaces both wrapping groups. Entries and
  Upcoming orders (count), plus All sources/App orders/Subscriptions/Outside entries.
  Selecting either leaves the other intact; request queries and upcoming help stay.
- Notifications: category menu preserves role-allowed categories, busy/pending
  guards and model.load callbacks. Role reloads safely tolerate a stale selection.
- Deliveries: status menu keeps all six statuses, exact model counts and local select.
- Sales: product-type menu preserves available/current types, query and page reset.
- Help: topic menu preserves current/known topics, page reset and All -> null behavior.

No changes to controllers, APIs, role checks, business rules, amounts, navigation,
form choices, multi-select weekdays or already-horizontal status strips. Existing
SbFilterChips remains available for compatibility; no dependency/codegen needed
apart from generating the new English localization labels.

## Validation

Artifacts: build/compact-filters-20261215/ (ignored).
- 56 focused mobile checks pass (mobile-final.log) across the five feature areas.
  Includes a new Expenses menu journey proving View/Source independence, correct
  upcoming count/rows, manual-source empty upcoming state, reset to All, unchanged
  HTTP filters and zero mutations. Existing order-link test uses the new source
  menu, preserving its actual route assertion. The earning/expense form toggle
  and validation remain covered at 200% text.
- 19 UI-kit checks pass (ui-kit-final.log): nine new filter-menu cases plus ten
  existing components/accessibility cases. Test 320/390/840/1280dp at normal/200%,
  a 48dp default bar, full options/counts, >=48dp targets, callbacks, semantics and
  disabled/empty state. New cases map to TC-610/613 and T-201.
- Mobile and UI-kit analyses clean. Final Expenses/render recheck passes nine cases
  (one overlapping visual render plus eight feature cases).
- Real-font synthetic overview/menu renders reviewed. At the same 366dp width,
  labels/font/theme, old groups are 160dp and new bar 48dp: 70% less vertical space.
  comparison.json records this structural benchmark; no screenshot baseline was
  created/refreshed. filter-bar.png is a focused render of the actual Expenses bar,
  overview.png and filter-menu.png show context and complete source options.
- Initial feature run failed the stale FilterChip finder; updated it to select the
  same option via the menu. Initial new test semantics handles and visual shadow
  flags were restored too late for framework checks; cleanup now occurs before
  invariant verification. No test, semantics or production safety check was disabled.
  The preview enables normal native shadows only while rendering and restores the
  framework setting before finishing. Sales format-only changes were removed after
  verifying complete Dart-formatted source equivalence.

## Review limits

Current APK version 2003, API, database, tunnel and previous features remain intact.
No APK build/install, active backend change, migration or production deployment.
Physical Android/TalkBack and manual acceptance remain pending; not DONE.
