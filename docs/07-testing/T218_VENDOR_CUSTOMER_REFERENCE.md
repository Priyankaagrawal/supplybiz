# T-218 Vendor and Customer management references

Status: READY_FOR_VERIFY for existing-screen UI, 2026-12-25. Manual visual and
Android verification pending. New functionality described below awaits approval.

## Implemented scope

Customer: vendor discovery/favourites, selected-vendor/product ordering, cart and
checkout, Orders and order details, Khata and its existing personal/settlement
editors, monthly earnings/expenses and the existing earning/expense editor, plus
the adjacent service catalogue/product views. Shared presentation follows the
orange gradient/white brand header, rounded white cards, bold dark typography,
orange section markers, compact product/order rows and pastel financial summaries.
Primary three-metric summaries share one row; large text retains horizontal access.

The earning/expense editor remains the existing modal flow, styled as a responsive
page. Its kind toggle, exact amount/date/category/note fields, limits, validations,
save payload and write guards remain. The category remains free text and the date
remains a calendar date: the references do not authorize category restrictions,
time storage or a different data model. Customer navigation remains the previously
approved Home, Khatabook, Expenses, Services, Profile. Existing order filters, quote
review, address/date/slot choices, payment methods, cart/MOQ/stock rules, ownership,
reorder review, cancellation, claims, personal entries and receipts are retained.

Vendor: customer list cards/totals/search, Business Settings hub and existing
Receive Payment form. Customer cards show the existing active/subscription status,
one-line address and original linked/offline information, with actual signed
Due/Advance values where available. The display provider reuses the owned Khata
accounts API through the existing customer client's session. It paginates reads,
refreshes with the source, skips offline/not-ready states and never invents zero
when a balance is unavailable. No financial mutation or controller is introduced.

Business Settings uses the white brand header, peach wave, existing uploaded
shop/account image, orange icon tiles and original menu routes/fields. Extra
existing legal, plan, subscription, service-area and account actions remain.
Receive Payment uses the existing dialog/form/submit flow with reference framing,
selected-customer balance card, amount input and visible Cash/UPI/Bank/Wallet
choices. All original methods, date/note inputs, disclosures, current due prefill,
positive-amount validation, pending/permission/archive guards and submit payload
remain. Opening/reversal/rejection forms and append-only ledger behavior remain.

Real uploaded images take priority. Existing supplied category artwork is reused
when relevant; unknown categories retain a neutral storefront rather than an
unrelated product. No stock photos, emojis, fixed metrics or fictional customer
data are introduced into application code. Review captures use synthetic fixtures.

## Approval-dependent items

The user explicitly disallows new features without approval. Three questions were
sent while implementing independent UI work and have not been answered:

- Vendor Income Entry/Expense Entry do not exist in the current Vendor app.
  Only labelled design concepts are provided; no new routes, APIs or data model.
- Add Order remains in its approved customer-search position and inside Details.
  Showing the shortcut on every list row awaits approval.
- Vendor UTR, Pay Full and preset-amount controls are not present in the original
  payment form. These have not been added without approval.

The Customer references also do not introduce pickup, WhatsApp integration,
unsupported status/category counts, different bottom tabs, a new financial report,
or additional Customer Khata roles/actions. Existing APIs and business semantics
determine displayed fields and values. No backend, schema or API contract changes.

## Verification

132 focused tests pass: existing checkout/discovery/order/ledger/expense/customer/
settings behavior, approved inline headers, 20 phone/200% render checks and two
representative tablet/desktop checks. Tests include existing confirmation,
idempotent/offline recovery, exact paise limits, MOQ/stock, permissions, personal
entry validation, corrections/claims, large-text editing and navigation behavior.
Rendered checks use the real role shells. Artwork decoding/native shadows are
allowed to finish before capture; debug painting state is restored before each
test ends. No screenshot baseline creation or dependencies.

Analysis is clean. AST comparison retains all original callbacks/validators and
non-build business methods across 16 existing Dart files, including local Save.
926 source files were protected: the only derived changes are the two generated
English localization files. Controllers, API/backend, Admin, routes, permission
logic and generated API clients remain unchanged.

Evidence: build/t218-vendor-management/final-tests.log, analysis.log,
ui-preservation.json, scope.json and review.html. Design-only Vendor concepts are
in vendor-entry-concepts.html. Source only; APK 2029 has not been rebuilt with
these changes and no runtime/tunnel/data changes were made for this UI task.

Manual review: compare each supplied reference with the gallery, then exercise
search/filter/favourites, current Add Order entry points, cart quantities and quote
review, checkout, order details/reorder/cancel, both Khata scopes/forms and claims,
earning/expense create/edit/delete and monthly summaries, settings menus and
Receive Payment. Repeat important paths on Android with large text and inspect
actual uploaded images. Keep READY_FOR_VERIFY until manual PASS.

## Approved compact-action follow-up (2026-12-25)

View Vendor and Order/Subscription now use labelled 48dp upper-right icons inside
discovery cards. Favourite remains on the card's side. Product cards similarly
place their existing View Product/Add to Cart actions beside the upper details,
removing the old button-only footer. Native tooltips/accessibility names and all
original callbacks/loading/coverage/stock/MOQ/cart/routing guards remain. Icons
stack within their side slot on narrow or 200% layouts. The separate full product
page primary action and checkout Remove/error fields remain as before.

43 focused checks pass (nine geometry/target cases, 27 existing discovery/checkout
cases, seven actual reference renders), analysis clean, preservation/scope checks
pass. Native action finders use the same localized labels for text/icon variants
without weakening disabled, quantity, route or server-review assertions. Source
only; manual review pending. Updated review: build/t218-compact-actions/review.html.
