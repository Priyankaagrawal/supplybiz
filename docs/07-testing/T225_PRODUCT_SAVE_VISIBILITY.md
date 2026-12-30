# T-225 Product editor Save visibility

Status: READY_FOR_VERIFY, 2026-12-28. Manual Android confirmation pending.

The create/update action was the last child of the long scrolling product form.
It was therefore out of the initial viewport and could be missed on a phone.
The editor now separates its scrolling fields from a full-width bottom Save
footer. The footer remains within the keyboard-resized safe content area.
When very little height is available it uses the existing localized short
“Save” label to avoid enlarged-text overflow. Normal labels remain Create/Update
Product. Delete and stock adjustment remain in their existing form workflows.

Only products_page.dart changed in application sources. No shared frame,
controller, API, permission, validator, calculation, save payload, idempotency,
upload or data handling change. All 26 original callbacks/validators and all
non-build methods match the before snapshot.

17 focused product checks pass, including four new regressions: Save is visible
without scrolling at 390×700, 320×640 with 200% text, and desktop 1280×800;
it remains hit-testable above a simulated 260px keyboard; exact-price update
succeeds and leaves stock unchanged; invalid create and cached offline edit
remain disabled without network writes. Existing product upload, nullable
fields, activation, deletion, stock adjustment, retry and authorization checks
also pass. Static analysis and diff whitespace checks are clean.

Evidence: build/t225-product-save/verified-tests.log, analyze.log,
preservation.json, before.json and protected.json. No screenshot baselines.
Updated testing APK handoff: build/testing-20261228-product-save-v2037/README.md.
