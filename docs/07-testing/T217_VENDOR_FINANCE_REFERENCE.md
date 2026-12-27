# T-217 Vendor Khata Book and Quick Sale reference styling

Status: READY_FOR_VERIFY, 2026-12-24; manual Android visual review pending.

The current implementation follows the supplied Vendor references in structure,
including white brand headers, black navigation icons, an outlined milk-bottle
mark, the Khata orange wave, divided summary strips, compact customer balance
rows, peach initials, phone glyphs, and red Due/green Advance pills. Customer and
Admin screens are unchanged. The earlier review was rejected for visual mismatch;
the corrected review supersedes it.

Khata search and its filter icon share a row with an inline orange Add Customer
button. The original All/Receivable/Settled choices remain in the filter menu.
Debit/credit/net-payment metadata is retained in existing Customer Details rather
than increasing every list row's height. Record Payment, Opening Balance and
Collections remain below the root list and in the relevant detail/payment views,
with original permission, archive, pending and offline guards.

Quick Sale now has one divided product list with inline minus/quantity/plus
controls, existing catalog-type choices, editable rates/removal for selected rows,
an aligned sale summary, visible Cash/UPI/Other options and an orange Save Sale
button. The button still enters the existing review/confirmation step. The milk
and UPI marks are small code-native vector drawings matching the reference style.
Existing walk-in/customer selection, search, rate/whole-pack/stock constraints,
full/partial payment, disclaimers, durable queue, retry/discard and receipts remain.
Availability remains accessible on product tooltips and selected-row details.

Only existing metrics are shown: total receivable, this month's net received and
customer count. No lifetime received, net-balance, new aggregate calculation,
discount, Card method, new customer shortcut or category is invented. Native
Vendor bottom navigation keeps its approved labels/routes. Controllers, API
contracts, business methods, exact paise parsing/totals, validators, idempotency,
data handling, permissions and storage are unchanged.

Validation: 38 focused checks pass (20 existing sale/Khata cases, 16 responsive
checks in the actual Vendor RoleShell and two narrow selected-row checks).
320/390/840/1280px and 200% text are covered. New inline steppers retain 48dp
targets, minimum-one behavior and exact editable-rate totals. Existing checks
retain confirmation, partial walk-in blocking, stock/plan constraints, offline
replay, claims, append-only reversal and exact financial limits. Analysis is clean.
AST comparison confirms all original callback expressions/guards remain in the
new enclosing UI branches, and original non-build business methods plus named
validation/total expressions are unchanged.

Evidence: build/t217-vendor-finance/tests-v2.log, analysis-v2.log,
ui-preservation-v2.json and review.html. The revision-2 PNGs are actual Flutter
captures with synthetic data and the existing Vendor navigation shell. They are
review artifacts, not screenshot baselines. The Quick Sale review includes both
the product section and a selected-product/payment/Save Sale state.

Manual Android review: compare both screens with the supplied images, then check
Khata search/filter/Add Customer, account details, payment/opening/reversal/claim
actions; Quick Sale customer/product selection, quantity/rate/removal, payment,
review/confirm, receipt and sync states. Check narrow screens and large text.
Keep READY_FOR_VERIFY until manual PASS. Source-only: no APK, backend, runtime,
tunnel, database or dependency changes.
