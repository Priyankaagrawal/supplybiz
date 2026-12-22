# ADR-045: Customer dashboard reference and supported action mapping

Status: Accepted by explicit user request and follow-up choices, 2026-12-14.

Recreate the supplied Customer dashboard within the existing Flutter application:
white/orange brand header, peach greeting, search, eight illustrated categories,
photo promotion, four pastel metrics, four shortcuts, delivery cards and five tabs.
The supplied phone frame, operating-system status bar and hardware are not app UI.
Keep the reference arrangement at normal mobile sizes; allow wrapping and scrolling
at narrow widths, desktop and 200% text with at least 48dp interactive targets.

The user explicitly replaces Add Member with Add Vendor, Add Money with Add
Subscription, Wallet Balance with Outside Expenses and scan with Favourite Vendors.
Add Vendor uses existing vendor discovery/favourite actions; it does not create a
Vendor account or bypass link approval. Add Subscription selects a vendor then
opens its existing subscription plans. Repeat Order opens delivered history and
retains existing reorder validation. The Payments label opens existing Khata.
No new money movement, membership, QR scanner or wallet business rules are added.

Read owned Expenses aggregates for all-time delivered/manual spending, current-month
spending, current-month manual spending and all upcoming generated orders. Upcoming
remains separate from expenses. Unknown values show an unavailable mark; offline
values are identified as stale. Auth denial clears private metrics. Preserve exact
paise arithmetic and the T-197 delivered/subscription classification.

Home adds optional immutable pack-unit metadata and current product image media ID
for owned deliveries. Use existing authorized media reads; preserve product name
snapshots and server category availability. Unavailable illustrated categories open
the existing coming-soon explanation. Vendor linking appears only for actual pending
requests or unresolved decisions. Drawer access preserves ordered vendors/settings.

Original individual screenshot artwork was unavailable. Bundled transparent artwork
was recreated using the built-in image generation tool with the screenshot as visual
reference; it is not claimed to be the original photography or a pixel-identical copy.
See the asset README for provenance and prompt descriptions. No dependency or database
schema change in T-198. Deployment, APK and manual/device acceptance are separate.
