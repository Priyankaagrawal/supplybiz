# T-216 Mobile list header actions and customer totals

Status: READY_FOR_VERIFY, 2026-12-24; manual Android review pending.

The user approved applying the Add Customer/Add Product button changes and keeping
the four customer totals on one row in the actual mobile app.

## Changes

- Both list headers opt into a single horizontal icon/label button. The header
  reserves its natural width instead of giving the action half the available row.
  If the title and button cannot fit, the whole button moves below the title; its
  icon and complete label stay together. Exceptionally large labels can scroll as
  a whole control rather than wrapping or shrinking the text. Targets remain 48dp.
- Customer totals (Total, Active, Subscribed, Inactive) use four equally sized
  cards on one row at normal/intermediate mobile text sizes. Compact captions and
  fitted numeric figures avoid the former three-plus-one wrap. At 200% text, the
  same row scrolls horizontally to retain readable labels and full values.
- Horizontal summary-scroll notifications are contained so they cannot trigger the
  existing vertical customer-list paging handler. Tapping each total still invokes
  its original filter with the original value/count; no new API reads or writes.
- Shared components provide opt-in options. Other callers retain the original
  default wrapping/adaptive summary behavior. Customer-role UI, controllers, APIs,
  validation, save/retry guards, product actions and navigation are unchanged.

## Checks

45 focused checks pass: 18 actual Customer/Product render geometry checks at
320/360/390px and 100/130/200% text; one horizontal-scroll/paging regression; the
existing 13 customer-management and 13 product checks. They verify icon/label
alignment, all four totals sharing one row/equal heights, 48dp targets, existing
offline/save/stock behavior and no unintended paging/API calls. Analysis is clean.
AST comparison confirms all original callbacks and business methods are retained.

Evidence: `build/t216-inline-actions/verified.log`, `analysis-verified.log`,
`ui-preservation.json` and actual Flutter page captures in `review.html`. These are
review artifacts, not screenshot baselines. The offline header test keeps its
disabled-action assertion and now locates the reused VendorAction component.

Source-only change; no APK, backend, runtime, data or dependency updates. Manual
Android review should check both Add actions, all summary filters, narrow screens,
larger text and vertical list paging. Do not mark DONE before manual PASS.

Heading alignment follow-up (2026-12-24): the user explicitly requested Add Customer
on the same line as the Customers heading. Customer list/search now opt into a
compact heading row with the full inline Add action beside the title. Decorative
glyphs adapt to width/text size; exceptionally large text can scroll the whole
header horizontally instead of wrapping or shrinking its labels. The four-card
summary row and all existing action guards remain unchanged. 55 focused checks
pass, including heading/button geometry at 320/360/390px and 100/130/200% text,
customer management and the existing long-address/reference cases. Analysis clean.
Evidence: `heading-row.log`, `heading-analysis.log`; updated actual captures in the
same review artifact. No new APK or device/manual PASS.
