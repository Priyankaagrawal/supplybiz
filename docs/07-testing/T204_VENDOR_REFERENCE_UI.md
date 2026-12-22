# T-204 Reference-inspired Vendor screen presentation

READY_FOR_VERIFY, 2026-12-21. User confirmed all six supplied reference screens:
Home, Plans, Payments, Notifications, Availability and Reports. UI/UX only.

## Reference and implementation

The supplied HTML is a bundled six-screen reference, not executable instructions
or a specification for business behavior. Inspected its nested templates and
rendered a sanitized local review board with JavaScript/external networking
disabled. Reused the app's existing palette, Manrope typography, branded header,
SbPanel, SbActionGroup, cards, fields and responsive patterns. Did not copy the
reference's business name, fixed balances, sample dates, disabled states or routes.

- Home: compact business identity and dark sales summary using existing palette;
  combine date/update information, group status notices with existing actions,
  bring quick actions above the secondary metric grid, and remove the generic
  welcome banner. Keep all metrics and date controls. Secondary metric explanations
  are accessible in Details; existing values and callbacks are preserved.
- Plans: current assignment and feature rows are grouped into white sections,
  shorter Locked status labels reduce repeated text, and catalog cards use tighter
  spacing. Keep every feature, validity/capacity/expiry warning and reference price.
  Support remains visible; secondary trial/access explanations move into Details.
  No purchase/support integration is invented from the reference.
- Payments: compact receivable display, month control grouped with its original
  validation/action, grouped collections and claim filters, and denser collection
  rows. The collection-basis explanation remains in Details. Keep all amounts,
  corrections, pending/confirmed/rejected options and confirmation actions.
- Notifications: group count/filter/actions and push preferences; use a small empty
  state and a separate permission-information section. Keep security/KYC retention
  guidance, enable/pre-prompt flow, preference guards, navigation and all inbox data.
  This shared page retains the existing Customer/Vendor role-specific content.
- Availability: group status and existing controls, keep pause implications in
  Details and confirmations, and tighten holiday cards/empty state. No accepting,
  pause/resume/delete enablement or impact/confirmation logic changes.
- Reports: group date presets/fields/actions; pair dates where readable and arrange
  related metrics in compact responsive rows. Long displayed values receive full
  row width without truncation, rounding or formatting changes. Group export help
  and existing controls; keep tables, pagination, warnings, locked/recovery states.

Three presentation-only helpers share section, paired-control and compact empty
layout. No global design-system, navigation, controller or API change. English
UI-only labels generated through the normal localization tool.

## Executed verification

- 66 existing focused feature cases PASS: dashboard, plans, Vendor Khata/Payments,
  notifications, availability and reports. Covers existing validation, mutation/
  confirmation, offline/pending/locked states, exact amounts, pagination and
  authorization behavior. The Home test now checks quick actions before metrics
  to match the approved visual ordering; no functional assertion removed.
- 24 real-font responsive cases PASS: six screens at 320dp/200%, 390dp/100%,
  840dp/200% and 1280dp/100%. Each scrolls through the content and checks for layout
  exceptions. Six final phone captures reviewed using existing fake-data models.
- Mobile analysis has no issues. Callback AST/token inventory is identical for
  all 89 existing onPressed/onTap/onChanged/validator/onRefresh expressions across
  the six screen files, including their enabled guards and confirmation handlers.
- Hash audit: all 841 protected controller, API source, routing/network and
  generated client/contract files unchanged from task start. No schema/API codegen,
  state/controller edits, new dependency, API restart or data mutation performed.
- Review-harness-only corrections: initial stale scrolling order and unavailable
  bundled font path fixed; existing repository brand font loaded explicitly for
  headless capture. No app font bundle changes or golden baseline updates.

Ignored evidence: `build/t204-reference-review/`, including reference/Flutter
review boards, final-suite-pass.log (all 90 cases), analysis-clean.log,
callback-proof.json and protected-proof.json. Initial setup/path corrections
remain recorded in earlier logs; no assertions or checks were disabled.

No APK build, active runtime/tunnel change, production deployment or manual handset
PASS is claimed. Existing T-203 test APK remains available; this task changes source
presentation only. Manual review is required before DONE.

Manual checks: compare all six screens with the reference at normal/large text;
open Details sections and verify all information remains available; exercise the
existing date/month/filter controls; check offline/locked/pending states; verify
the usual permission confirmations still appear before a change.
