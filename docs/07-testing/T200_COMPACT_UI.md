# T-200 Compact UI across screens

READY_FOR_VERIFY, 2026-12-15. Explicit request: display more cards/content without
excessive scrolling, consistent shared styling, no color/business/navigation changes,
responsive phone/tablet/desktop. ADR-047 records spacing precedence and safeguards.

## Implementation

Shared mobile SbSpacing/SbInsets provide 12dp screen and 10dp card insets and 8dp
list/form gaps. SbPanel internal gap is 4dp; header 64dp instead of 80dp. Forms,
menus, summary/product rows, states, welcome art, controls and quick actions use
smaller surrounding space. Text styles, colors, images, labels, error/consent/help
content and tap callbacks stay intact. Interactive targets remain at least 48dp.
No fixed card heights or text/amount truncation were introduced.

Shared order cards group order/date beside the status, preserving amount/action
alignment and progress/status details. SbMetadata wraps related noninteractive
information across Expenses and Customer/Vendor Khata. Transaction type badges
share metadata rows; only these noninteractive chips shrink, retaining Earning/
Expense text and colors. Existing edit/delete/view/retry callbacks remain.

34 feature files adopt shared screen/card spacing in addition to inherited shared
components, covering checkout, addresses, customer/catalog/order/subscription lists,
notifications, privacy, services, plans, reports, sales, profile/settings and other
forms. Vendor dashboard uses three metric columns when space permits; shared grids
use width/text scale/child count, preserving columns on wide 200% layouts. Customer
reference sections/art are preserved with a smaller greeting and capped desktop
scaling. Existing bounded content keeps reading widths manageable.

Admin CSS uses the established Tailwind components: smaller panel/section/table
spacing and toolbar surrounds, responsive dashboard cards, existing sidebar and
all actions. Metric cards use two columns from 360px, four on wide desktops, and
one on narrow/zoomed layouts. No new CSS framework, dependency, route or API.

## Measurements

Same real-font shared components at 390dp; structural measurements, not screenshot
baselines. Artifacts: build/compact-ui-20261215/before.json, after.json and
 density-summary.json. Representative content/labels remained the same.

| Component | Before | After | Reduction |
|---|---:|---:|---:|
| Order card | 145dp | 121dp | 16.6% |
| Text panel | 76dp | 64dp | 15.8% |
| Metric tile | 84dp | 72dp | 14.3% |
| Primary button | 52dp | 48dp | 7.7% |
| Shortcut tile | 107dp | 78dp | 27.1% |
| Menu row | 82dp | 52dp | 36.6% |

A focused viewport check proves five complete shared order cards fit a 390x844dp
phone frame with header and a reserved 72dp navigation area, without scrolling.
These are sample-content improvements, not fixed heights for all records.

## Validation

- Mobile feature/router run: 345 passed, two stale fixture assumptions failed.
  Focused recheck passes all ten auth/vendor-order cases, including both fixes:
  Customer Settings now opens through the already-existing drawer; Vendor order
  fixture now supplies its synthetic auth config/adapter to the address helper.
  Thus all 347 distinct feature/router cases are covered; no assertions/actions
  were removed. Evidence: mobile-features.log and mobile-recheck.log.
- 53 shared UI-kit checks pass (ui-kit-final.log): existing component/accessibility/
  forms/navigation checks plus nine density cases at 320/390/840/1280dp, normal and
  200% text. Full labels/long exact amounts, touch targets and callbacks retained.
  New checks map to TC-610/613 and T-200.
- Mobile/UI-kit analyses clean. Admin route typegen/typecheck and changed-source
  ESLint clean. Tailwind compilation passes. Fourteen Admin tests pass in a serial
  host run; initial sandbox user-info/memory error was environmental.
- Real hidden Chrome using an isolated task profile renders actual Admin shared
  header/panel/badge components with compiled CSS and synthetic rows. Six viewport/
  page-zoom-equivalent checks (390/840/1280, normal/200%) show no page overflow,
  all buttons >=48 CSS pixels and all rows retained. admin-browser.json and
  admin-390.png/admin-1280.png are evidence, not an authenticated account journey.
- Real-font Flutter Customer Home and transaction/editor renders pass and were
  inspected: customer-home.png, transactions.png, editor.png. No screenshot golden
  files or baselines were generated/refreshed. No new image generation.
- Existing source formatting was preserved where Dart-formatted comparison proved
  identical source; avoid broad formatting-only diffs. One brace-only lint fix in
  location navigation leaves behavior unchanged. git diff --check passes.

## Limits

No API/schema/generated-client/business rule, authentication/role policy, color,
font ramp or navigation destination was changed for this task. Prior uncommitted
T-198/T-199 work remains. No database migration, backend restart, new tunnel, APK
build/install or production deployment. Existing APK remains unchanged. Physical
Android/TalkBack, real-device/browser journeys and user manual PASS remain pending;
this task is not DONE and does not claim a full module/release gate.


Authorized final APK follow-up (2026-12-15), READY_FOR_VERIFY: user requested
"built final apk" after T-199/T-200. Latest ARM64 dev/debug version 2003 includes
earnings/expense management and compact mobile UI. Reused the verified approved
Cloudflare URL, verified protected local DB backup, applied only earning-kind
migration with existing-row fingerprint preservation and runtime grants, and
started the current API/client without the former baseline pin. Build, archive/
artwork/feature/URL, signature/update certificate, manifest and alignment pass;
restricted-role combined-entry/monthly balance reads and public readiness/auth pass.
Size 62,289,009 bytes; SHA-256 04ec5f1fb6cce3dee92ee568aec1473ee3df6e434d43d68438afcbe9eec97a59.
No handset installation, manual PASS, production/store deployment or new worker.
Handoff: build/testing-20261215-final-cloudflare/README.md.
