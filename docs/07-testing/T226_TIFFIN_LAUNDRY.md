# T-226 Enable Tiffin and Laundry

READY_FOR_VERIFY, 2026-12-28. App refresh/manual verification pending.

User explicitly requested enabling Tiffin and Laundry. Read the API's actual
configured local development database (`apps/api/.env`); Tiffin was COMING_SOON
and Laundry did not exist. The scoped operator transaction changed only Tiffin's
status to ENABLED and created LAUNDRY/Laundry with SUPPLY type, laundry icon,
sort order 5 and product type LAUNDRY. Existing Tiffin product type remains
TIFFIN. Both actions have SYSTEM audit records with the request/task reason.
No admin identity/session/privilege was created or impersonated.

The operation uses the category-management advisory lock and atomically persists
audit records. Assertions preserve every other category. Repeating it makes no
changes and adds no audits. The full seed was not run; its Tiffin default and new
Laundry row were aligned for future development setup. No plans, vendors,
customer records or historic orders changed.

Verified with actual compiled VendorsService.categories and HomeService.get,
using existing active local accounts without changing authentication or emitting
account data: both categories appear for vendor onboarding and both Customer Home
rows return ENABLED/available with their product types. Two audit records exist;
unrelated categories match the before snapshot; repeat writes zero rows.
API TypeScript check (`tsc --noEmit -p apps/api/tsconfig.json`) and diff checks pass.

Existing generic product/order flows remain in use (Q-12). No category-specific
fulfillment feature, schema/API contract, mobile source or APK change was needed.
The running API reads category metadata dynamically. Pull to refresh Customer
Home, or reopen vendor registration to load the enabled categories.

Evidence: build/t226-categories/preflight.json, applied.json, repeat.json,
verification.json. Scoped operator script: build/t226-enable-categories.cjs.
