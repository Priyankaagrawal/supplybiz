# Category dashboard banners — T-227 / ADR-054

Two slots per supply category: WELCOME artwork and PROMOTION image. Admins with
categories.manage use existing session/CSRF/idempotency/audit controls. Uploaded
JPEG/PNG images are streamed to private quarantine, fully decoded and re-encoded
by the existing media validator (5 MB / configured pixel limits), written to a
server-generated private banner filename, then atomically attached with audit
and idempotency records. Failed transactions or retries remove unpublished files.
Previous published uploads remain retained; no unrelated media cleanup is changed.

categories.dashboard_banners is an additive JSONB configuration, default {}.
Each optional slot stores active, alternative text and nullable upload metadata
(safe UUID filename, MIME, size, SHA-256 revision and dimensions). Strict server
validation rejects malformed configuration. Default images are immutable API
assets in assets/category-banners, copied exactly from the approved preview PNGs.
Default crop metadata selects welcome artwork or the promotion region. The source
images are not modified. Reset clears the upload selection, restores default
alternative text and uses the requested active state.

Admin endpoints under /api/v1/admin/categories/{id}/banners: GET metadata,
PUT /{slot} settings/reset, POST /{slot}?altText= multipart replacement, and
GET /{slot}/content?revision=. All writes use categories.manage plus CSRF and
Idempotency-Key. Slot values are WELCOME/PROMOTION. Only supply categories apply.
The same category advisory lock serializes banner and taxonomy edits. File writes
precede metadata/audit commit, preserving the existing banner on failure.

Authenticated Vendor endpoints under /api/v1/vendor/dashboard/banners resolve
the caller's active, unsuspended Vendor role and actual category. They accept no
category identity from the mobile client. Metadata omits disabled image content;
content reads check active state, revision, file type/size and digest. Never use
arbitrary image URLs, user filenames, private KYC media or unauthenticated storage.

Admin is server-rendered under Categories → Dashboard banners. Same-origin BFF
POSTs check origin, session, CSRF and signed form keys. Body buffering is bounded
even without Content-Length. Image proxies keep API credentials server-side.
Uploads, enabled state, accessible description and Restore default are separate
forms. Preview SVG viewBox selects the same original image region as Flutter.

Vendor dashboard retains live shop name/greeting, identity, metrics, KYC/plan
notices and navigation. Category artwork replaces decorative hero art; promotion
uses the configured image. Both slots refresh with the existing dashboard load.
Image bytes are deduplicated by revision and scoped to the dashboard controller's
account/role lifecycle. Missing/failed banner reads use existing local fallback
without marking valid metrics stale. Enlarged-text presentation retains readable
native identity and an accessible promotion description. Customer UI is unchanged.

Deployment must include assets/category-banners alongside compiled API output
(the normal apps/api/assets directory; staged API builds copy the same assets).
Admin supports ADMIN_BUILD_DIRECTORY for a separate build before local activation.
No new dependency, campaign scheduler, offer links or notification was introduced.
