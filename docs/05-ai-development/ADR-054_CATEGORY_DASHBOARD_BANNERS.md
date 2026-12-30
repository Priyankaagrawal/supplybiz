# ADR-054 Category dashboard banners

Accepted by explicit user request, 2026-12-28; T-227.

Admin category managers may upload Welcome artwork and Promotion images per
SUPPLY category, enable/disable each slot and restore its default. Reuse existing
categories.manage permission, server-side admin sessions/CSRF/idempotency/audit
and bounded local image upload validation. No external image URLs or arbitrary
links. Other admin roles and mobile users cannot write banner configuration.

Persist banner configuration on the category. Store uploads privately outside
source using the established local storage architecture. Vendor reads resolve
only the authenticated vendor's actual category. Default artwork is the five
approved preview images retained byte-for-byte in API assets. Present artwork
and banner regions through crop metadata without changing those originals.
Welcome business name/greeting remain live app text. Promotion displays its image.
Use authenticated content routes and same-origin admin image proxies. Existing
KYC, entitlements, totals, orders and navigation remain unchanged; Customer UI
is outside this task.

Admin controls show previews, current/default source, image guidance and
accessible alternative text. Failed uploads preserve current banners. Missing
images/service failures retain the local dashboard fallback. No new dependency,
campaign scheduler, marketing links or notifications are required.
