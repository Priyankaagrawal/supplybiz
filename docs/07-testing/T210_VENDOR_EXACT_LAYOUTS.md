# T-210 ? Vendor reference layouts

Status: READY_FOR_VERIFY; Android/device visual review pending.

## Scope

User narrowed the work to Vendor Dashboard, Products and Create/Edit Product,
and explicitly approved adding the product-card Active switch using the existing
API. Customer and Admin are excluded. T-209 stays deferred and its unfinished
Customer changes were restored before this task's baseline.

## Implementation

- Vendor-only presentation frame: white Supply Biz header, existing notification
  and help destinations, orange page bands, rounded white content, responsive
  cards, actual product images first and existing matching water artwork.
- Dashboard uses existing server identity, verification, dates and exact metrics;
  four compact summary cards, illustrated banner, original quick actions and
  compact existing order shortcut. All original drill-downs and Details remain.
- Products retain search, category filtering, stock adjustment, editing/deletion,
  permissions and offline/retry states; counted category tabs, search/filter row,
  thumbnails, stock labels and compact visible actions match the reference.
- Create/Edit keep all fields, presets, input limits and validations. Reference
  photo controls, paired fields, stock controls, Active and delete/save actions
  retain existing behavior. Concise labels align the price fields.
- Approved card toggle calls existing ProductsController.save with only isActive.
  The existing durable idempotency, error/retry and read-only guards are reused.
  No new controller, endpoint, contract, permission, route or data rule.

Reference-only MRP, estimated profit, assignment and QR features are not added.
Current metrics remain accurately named (pending is not relabeled in-delivery;
lifetime sales are not presented as monthly). File uploads retain the existing
5 MB limit, not the reference's 2 MB. Existing navigation destinations remain.

## Verification

- 26 focused Products/Dashboard checks pass, including existing photo upload,
  exact-paise save, stock preservation, confirmations/guards and drill-downs.
- Card-toggle test checks the bool-only payload, Idempotency-Key, interrupted
  committed PATCH replay with the same key, single version increment, unchanged
  price/stock, resulting switch state and disabled cached/offline mutation.
- 16 Vendor layout cases pass: Dashboard/Products/Create/Edit at 320 px + 200%,
  390 px + 100%, 840 px + 200% and 1280 px + 100%; full-page scrolling checked.
- Mobile analysis clean. No lint/test disabling or screenshot baseline refresh.
- A Windows default-encoding write truncated the ARB during final currency-label
  editing. Restored all 1,157 messages from the last passing compiled source,
  retained original metadata and regenerated normally. The regenerated English
  implementation is identical to the passing snapshot except the intended rupee
  glyph correction (recovery-proof.diff). Re-ran the scoped tests and analysis.
- All 27 Customer baseline files and 841 protected controller/API/router/client/
  contract files unchanged (SHA256). All 15 existing business methods identical
  by Dart syntax tokens. Existing callbacks retained/delegated; the toggle,
  duplicate category-filter menu and existing order shortcut are explicit additions.
- build/t210-vendor-exact contains logs, preservation/method/callback reports,
  actual Flutter PNG captures and review.html. Captures use synthetic data and
  omit the surrounding navigation shell; no phone-frame/mock image added.

## Manual review

Open Vendor Home, Products, Create/Edit on Android. Check existing bottom
navigation/menu, search/filter/category counts, image selection/removal, validation,
stock adjustment, confirmation dialogs, card activation and interruption/retry.
Review long labels and amounts at increased text size. Customer must look and
behave as before this task. No handset/manual PASS, APK, runtime/tunnel changes,
real account mutations or production deployment claimed.
