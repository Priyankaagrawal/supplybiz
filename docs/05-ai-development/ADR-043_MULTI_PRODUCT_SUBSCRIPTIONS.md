# ADR-043 ? Customer subscription baskets

Accepted: explicit user request, 2026-12-13. T-194, FR-070/074/230?233.

A customer can create one recurring subscription with multiple products from one
vendor, per-product integer pack quantities, and a shared address, date range,
weekdays, slot and external payment preference. Each eligible date generates one
order with all lines and one existing delivery charge. Existing approval,
cutoffs, coverage, plan, customer linking, MOQ, immutable financial and retry
rules apply. No funds are collected at setup.

Retain legacy single-product input/read fields and existing subscriptions. Add
normalized product/quantity rows to each immutable subscription revision. Missing
rows on historical revisions mean the existing product/qty. Product deletion
references must support every product; expand their key to subscription/product.
Explicit quantity edits keep the product set; selection/removal is before setup.
Historical generated orders and agreed quantities remain unchanged.

Customer setup uses Order/Subscription tabs and server vendor favourites. Reuse
routes, one-time cart and favourite APIs. Correct creation/refresh/navigation
errors rather than concealing them. No APK generation/build/export/packaging is
authorized by this request; only source, backend build/code generation and host
and dedicated PostgreSQL verification. Never migrate or reset an active database
implicitly; record the additive migration and test it on an isolated test DB.
