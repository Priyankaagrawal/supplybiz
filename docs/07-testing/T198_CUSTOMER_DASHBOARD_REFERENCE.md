# T-198 Customer dashboard reference implementation

Status: READY_FOR_VERIFY; manual/device PASS pending. Source only, 2026-12-14.

Reference and explicit action choices are recorded in ADR-045. Screenshot-specific
raster categories, grocery greeting, shopper promotion, brand, search capsule,
pastel metrics/actions, delivery cards and Customer bottom bar replace the earlier
approximation. Keep normal mobile section order; large text reflows rather than
clipping. Desktop content is centered/bounded and scrollable. Original artwork
was unavailable: bundled transparent recreations and prompt set are documented in
apps/mobile/assets/dashboard/README.md. No pixel-identical original-asset claim.

## Functional integration

- Header: existing drawer, saved location editor and authenticated notifications.
- Search: existing location/category-aware search; heart opens Favourite Vendors.
- Categories: existing server category IDs/availability; coming-soon explanation for
  unsupported categories; More Services and Explore Services open service directory.
- Total Spend: all-time owned delivered purchase costs plus nondeleted manual entries.
  This Month: owned delivered/manual month total. Outside Expenses: manual month total.
  All three open Customer Expenses. Upcoming Orders uses all dates from database IST
  today, existing nonterminal generated orders only; opens ongoing order history.
- Add Vendor/Place Order: existing discovery. Add Subscription: discovery subscription
  mode, then existing vendor subscription plans. Repeat Order: delivered history.
- Quick See All opens drawer, retaining addresses/settings/ordered-vendor access.
  Delivery See All opens all orders; each delivery opens existing owned details.
- Customer bar retains five branches; Payments displays existing Khata. Vendor bar
  keeps its default presentation. Pending vendor links retain their existing guard.

Additive optional API fields: ExpenseSummary.allTimeTotalPaise/allUpcomingCount and
HomeDeliveryItem.unitValue/unitType/imageMediaId. Contract and Dart/TS clients were
regenerated. Monetary values remain integer strings/BigInt; no mutation or changed
approval/payment/order eligibility logic. T-198 needs no new migration/dependency.

## Validation

Artifacts: build/customer-dashboard-reference-20261214/ (ignored).
- 65 focused mobile Home/discovery/customer-order/expense/router checks passed.
  This includes 320/390/840/1280dp layouts at normal and 200% text.
- Three additional shortcut/privacy checks pass: all seven mapped destinations and
  offline retention followed by authorization purge, plus subscription-mode vendor
  selection through to the selected vendor plans. Harness retains Home to match
  the production stateful shell and tests rendered destinations for push navigation.
- Four Customer bottom-navigation checks pass at 320/1280dp, normal/200% text,
  including each callback and 48dp targets. Existing ten component checks pass.
- Twelve isolated native PostgreSQL/HTTP Home/Expenses cases pass, covering owner
  filtering, IST boundaries, all-time/month distinctions and all upcoming dates.
- Backend strict TypeScript build and changed-module ESLint pass. Mobile and UI-kit
  analyses pass. Generated clients compile through backend/mobile checks.
- Real-font mobile and desktop render smoke passes; phone.png and desktop.png were
  inspected. Synthetic preview values/name are test-only, never product defaults.
  No screenshot baselines were generated or refreshed.

## Runtime and review

Active development backend/database and previous APK were preserved. The matching
T-197 expense-table migration/runtime grants and updated backend must be deployed to
the intended development target before device use; source UI alone cannot make that
older runtime expose Expenses. No APK was built or tunnel started in this task.
Existing APK does not include T-196/T-197/T-198. Physical Android/TalkBack, live account
journeys, actual media permissions on a device and user manual PASS remain pending.


Authorized APK/tunnel follow-up (2026-12-15), READY_FOR_VERIFY: the user requested
"create apk with tunnel" after T-198. Built the latest ARM64 dev/debug APK with
T-196 approval/navigation fixes, T-197 Expenses and T-198 reference dashboard.
Protected local test DB backup/catalog verified, only the tested expense-table
migration and runtime grants applied, matching API restarted, expired tunnel
replaced under prior explicit exposure approval. Build, ZIP/ABI/artwork/current URL,
manifest version 2002, signature/update certificate and 16KB alignment pass. Local
restricted-role Home/Expenses reads and final public readiness/auth checks pass.
62,278,253 bytes; SHA-256 8b070bdfdb167e30ea97b7e87f2495cc3a160d10291e7950b35b631fc4ea10f6.
No handset installation, manual PASS, production deployment or new worker.
Handoff: build/testing-20261215-dashboard-cloudflare/README.md.
