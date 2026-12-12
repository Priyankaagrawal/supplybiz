# T-186 — Mockup presentation refresh

Requested 2026-12-02. Task acceptance/status remains in TASKS; manual visual and functional acceptance is pending for all three roles.

## Partner walkthrough videos - 2026-12-09

Created shareable narrated English MP4 walkthroughs in ignored `build/partner-video/`: `Supply-Biz-Partner-Walkthrough.mp4` (3:40, 5.1 MiB), `Supply-Biz-Vendor-Demo.mp4` (2:28, 3.4 MiB), and `Supply-Biz-Customer-Demo.mp4` (2:13, 3.1 MiB). Each includes selectable English subtitles; matching SRT files and a narration transcript are alongside the videos. They play offline without the API/tunnel.

These are explanatory screen-preview videos, using current Flutter widgets and synthetic fixture data, rather than recordings of live account transactions. Existing review fixtures were used through an ignored capture harness, with realistic sample dashboard/Khata totals and one saved demo address. Capture check passes; all three exports pass full video/audio decoding, with H.264 1920x1080 video, AAC narration and English mov_text subtitles. Encoded-frame layout reviewed; narration level is present without clipping (peak -2.0 dB). Isolated Pillow/imageio-ffmpeg rendering tools remain in ignored build output; no application dependency or logic changes. This evidence does not replace device journeys or manual visual/functional PASS.

## Connected preview tunnel - 2026-12-09

Created a new Quick Tunnel at `https://distributor-fin-lou-reproduce.trycloudflare.com`, forwarding to the existing local API on port 3000. Local and public `/api/v1/health/ready` checks report database and storage UP. The existing API listener remains in use; no database or application logic changes were required. Tunnel PID 9000 and log paths are stored in ignored `build/tunnel-runtime/active.json`.

Android ARM64 dev/debug APK build PASS (132.4s Gradle). Artifact: `apps/mobile/build/app/outputs/flutter-apk/app-dev-debug.apk` (168,979,239 bytes). Build log: `apps/mobile/build/t186-tunnel-20261209-apk.log`. The compiled APK kernel contains the exact new `/api/v1` URL; receipt and SHA-256 are in ignored `build/tunnel-runtime/apk-20261209.json`. The URL was supplied at build time without changing tracked dev configuration. This supersedes the December 5 tunnel/build. Keep the PC, API, database and tunnel running for handset testing. Device journeys/manual acceptance remain pending; T-186 stays READY_FOR_VERIFY in its existing roadmap slot.

## Connected preview tunnel - 2026-12-05

User requested a replacement tunnel and APK. Local API readiness confirmed PostgreSQL and storage UP. Cloudflare's official Windows 2026.12.0 executable was downloaded into ignored `build/tunnel-tools/` and checked against the release asset checksum. A Quick Tunnel was started for `http://127.0.0.1:3000`; public `/api/v1/health/ready` confirms both dependencies UP at `https://initial-ray-wider-responsible.trycloudflare.com`.

The user-requested tunnel remains running for manual testing. Process ID, current API URL and log paths are stored in ignored `build/tunnel-runtime/active.json`. Keep the PC, API, database and tunnel running. Restarting a Quick Tunnel can change its hostname and require another APK build. No production service or database configuration was changed.

The connected Android ARM64 dev build uses `--dart-define=API_BASE_URL=https://initial-ray-wider-responsible.trycloudflare.com/api/v1` after the existing dev configuration flag. Build log: `apps/mobile/build/t186-tunnel-20261205-apk.log`. APK: `apps/mobile/build/app/outputs/flutter-apk/app-dev-debug.apk`. This supersedes the offline-tunnel limitation for the 2026-12-04 artifact. Native/manual account journey acceptance remains pending.

Build PASS (111.2s Gradle, 161.2 MB). The compiled APK kernel was checked for the exact new API URL. Final public health check reports UP with database/storage up and tunnel process 26176 running. Only runtime/build configuration and handoff documentation changed; the redesigned source was preserved.

## Screen layout reconciliation - 2026-12-04

The user rejected the previous styling-led result. This revision starts with the actual Login composition and maps every reference in [the screen audit](T186_SCREEN_AUDIT.md): 116 Vendor and 120 Customer frames, plus existing Admin routes. All three HTML files were read and rendered for comparison. Open the ignored offline gallery `build/t186-layout-review.html` to compare approved references with actual widgets/browser renders using synthetic data. This supersedes the previous claim that shared styling alone established layout coverage.

Structural changes:

- Login/OTP: centered circular illustration and introduction, compact input/action hierarchy; consent, legal documents, SMS/WhatsApp, resend/change-number and verification retained. Startup has a centered brand/progress composition.
- Vendor: business identity/photo in the header; sales hero, metric and quick-action grids; compact product/customer/subscription rows; labeled edit/stock/delete icons; pinned list creation actions; header shortcuts; icon menu rows; onboarding category/upload panels; paired report totals.
- Customer: header location, search followed by a four-column category grid, compact delivery rows, profile identity/menu cards and existing order/item/amount/timeline panels. Account-link consent remains visible when action is needed. Long figures receive enough width instead of splitting digits across narrow cards.
- Admin: split branded auth without the extra card; permission-filtered icon sidebar and toolbar; reusable page headers; four primary metrics and real-data overview panels; search/table/pagination composition; status badges; grouped category/CMS/config/account forms; two-column private-document/KYC panels.
- Shared: floating navigation with a raised, labeled Vendor product action; responsive content width; mounted finite forms and lazy lists. Dark navy small CTA text preserves AA contrast and original 48dp targets/200% text behavior.

No backend, endpoint, contract, controller, schema, entitlement, route destination or business rule changed. Existing form attributes, callbacks, frozen request keys, CSRF and permissions remain. Existing tests use the current labeled controls and scroll where needed. The isolated profile-route test now supplies its missing synthetic profile fixture. No business assertion or accessibility threshold was removed. The auth cooldown assertion checks the existing 30-second window and disabled resend action while allowing elapsed render time; the UI rounds remaining milliseconds up, avoiding a transient 31-second label without changing the deadline. The final four auth checks passed (`apps/mobile/build/t186-layout-auth-final.log`). English localizations were regenerated with the existing generator.

Executed checks: **306** mobile feature/routing/accessibility cases pass (`apps/mobile/build/t186-layout-tests.log`); **10** component checks pass (`packages/ui_kit/build/t186-layout-checks.log`); analysis and whitespace checks pass. Admin typecheck/lint/production build and **14** existing security/metric cases pass. Final production browser smoke passed desktop/mobile login, dashboard, vendor/KYC tables, fonts and restricted navigation using a synthetic API; its own services/browser were stopped. The actual-widget harness captured **25** review images across all principal modules, including 320dp/200% Login, under `apps/mobile/build/t186-layout-review/`. These are review artifacts, not baselines.

Android ARM64 dev APK built successfully (`apps/mobile/build/t186-layout-apk.log`, 50.5s final Gradle build). Install `apps/mobile/build/app/outputs/flutter-apk/app-dev-debug.apk` over Supply Biz Dev. The previous Cloudflare API URL was unreachable during final checks; this APK retains it. Restore that tunnel or provide a replacement for a connected build. Fixture evidence does not establish live account/device acceptance. No production account/data was changed. Native Android/TalkBack/manual role-by-role PASS remains pending; iOS is deferred. T-186 remains READY_FOR_VERIFY in its existing Day 12/G5 roadmap slot.

Manual review:

1. Open the offline gallery, beginning with Login/OTP, then compare Vendor, Customer and Admin modules with their references.
2. With the API/tunnel running, install the APK and exercise existing auth, onboarding, customer/product CRUD, order, subscription, delivery, sale and Khata actions.
3. Check narrow Android/200% text, header wrapping, labeled icon actions, pinned CTAs, aligned dropdowns and every required form field.
4. Review Admin at desktop/390px with permitted/restricted roles; verify filters, fields, pagination and confirmations.
5. Record screen-specific discrepancies before manual PASS. The audit documents adaptations for deferred examples and unavailable data; those examples were not added as new functionality.

## Recovery controls correction - 2026-12-03

Startup now shows progress while the session is loading. Retry and Logout appear only after session restoration fails, and disappear during a retry. Dashboard, availability, help, plans, reports, Khata and customer subscription lists show recovery controls for failed/stale reads rather than successful reads. Pull-to-refresh remains available. Quick Sale, legal content and customer subscription choices retain an explicit secondary Refresh action for successful reads and Retry for recovery. Existing pending-write retries keep the same request/key and callbacks.

The vendor subscription form now keeps its finite set of fields mounted in one scrolling column, so required fields are validated even after scrolling to Save at 200% text size. No API, authorization, entitlement, pricing or subscription state rule changes. Existing tests scroll to lazy controls before inspecting them; their validation, sale receipt and permission assertions remain intact.

Validation: 118 focused cases pass across auth, dashboard, profile, sales, subscriptions, plans, reports, Khata, help and availability (`apps/mobile/build/t186-recovery-controls-tests.log`). This includes delayed startup, failed startup, retry/loading and recovered sign-in states, healthy/offline dashboard controls and 200% subscription validation. Mobile analysis and diff whitespace checks pass. Android tunnel APK build evidence: `apps/mobile/build/t186-recovery-apk.log`. Manual Android verification remains pending; T-186 stays READY_FOR_VERIFY in the existing Day 12/G5 roadmap slot.

Vendor guidance: Customers > Add customer; Customers > Subscriptions > Create subscription. Subscription creation requires an eligible plan (STANDARD or higher), active customer/product and configured delivery slots. Dashboard Quick Sale > Customer Sale records an immediate sale for a selected customer. A vendor-created one-time scheduled delivery order is not currently implemented; Quick Sale is a separate existing flow.

The updated Android ARM64 dev APK built successfully (56.8s Gradle build); its compiled kernel was checked for the supplied Cloudflare API URL. Install `apps/mobile/build/app/outputs/flutter-apk/app-dev-debug.apk` over Supply Biz Dev. Keep API/database/tunnel running. No APK install, real account journey or native TalkBack PASS is claimed by the automated run.

## Current mockup font confirmation - 2026-12-03

The latest user reference explicitly confirms **Manrope** for vendor, customer and admin, overriding the intermediate Noto Sans trial below. Manrope 400-800 is active in all three applications. Body text uses 400-500, labels/badges 600-700 and headings 700-800. Compact card titles use 15sp/700; large screen headings use 21sp/800. Browser body text matches the mockup's 14px/1.5 sizing. The body is not globally bold.

Admin uses the original Google Fonts Manrope variable face through next/font/local (declared 400 800), followed by `Manrope, Inter, system-ui, -apple-system, "Segoe UI", Roboto, sans-serif`. The primary CSS variable resolves to the bundled Manrope face. Mobile uses equivalent native fallbacks after its bundled static Manrope faces. Noto Sans is no longer registered as an active app font; source files remain historical assets. Static mockup/inventory reference pages were not restyled.

The Flutter static faces now include raster hints for small text. Temporary build tooling: `python -m pip install --target build/font-tools ttfautohint-py` (0.6.1), then `ttfautohint(in_buffer=original_bytes, no_info=True)` for each static weight. A fontTools comparison verified every simple glyph's coordinates, composite component positions, all advance widths and OS/2 weight metadata remain unchanged. This is the same Manrope design/spacing/weight, with raster instructions; no font family substitution, accessibility-test weakening or new application dependency. The existing OFL notice remains bundled. Admin retains the original variable file.

Retain the previous dropdown alignment fix, including field-width rounded popup bounds and 320dp/200% checks. Existing flows, requests, permissions, validation and monetary calculations remain unchanged. Current previews: apps/mobile/build/t186-manrope-review and build/t186-admin-manrope-review. These supersede the intermediate font-review artifacts and use synthetic data only.

Current checks: UI-kit `test --no-pub test/src/components_test.dart` passed 10 cases; mobile `test --no-pub test/accessibility/accessibility_test.dart test/features/orders/customer_orders_test.dart` passed 18 cases. Final mobile command `test --no-pub test/features/auth/auth_pages_test.dart test/features/orders/orders_test.dart test/features/orders/customer_orders_test.dart test/features/dashboard/dashboard_test.dart test/accessibility/accessibility_test.dart` passed 43 cases (log: apps/mobile/build/t186-manrope-final.log). UI-kit was rerun after removing Noto Sans registration: 10 passed. Analysis, admin typecheck/lint/production build and the final Android dev APK passed (log: apps/mobile/build/t186-manrope-apk.log). Root `node build/t186-admin-preview.mjs` passed production desktop/mobile rendering and verified that the loaded primary FontFace has weight range `400 800`, body size is `14px`, and Inter/Segoe UI are in the computed fallback stack. Its synthetic API/browser/Next processes were stopped afterward. Current widget preview capture passed and the rendered customer order/OTP hierarchy was inspected. No screenshot baselines were generated or refreshed. Native device/TalkBack/live API/DB and manual PASS remain pending; iOS remains deferred. Exact SDK, pnpm and APK command forms remain documented in the previous evidence sections.

## Superseded Noto Sans font trial - 2026-12-03

The user rejected the heavy Manrope typography. Active mobile/admin typography is now bundled **Noto Sans**: regular body text, semibold labels/selected values and bold headings/amounts. Legacy Manrope source files remain in the repository, but are no longer registered in Flutter or imported by admin. The app bundles the existing Noto OFL notice; no network font dependency or application package was added.

Customer-order history now uses a full-width status dropdown instead of the horizontally scrolling filter row. Explicit directional padding, start alignment, expanded width and flexible item heights keep selected text and the arrow centered at 320dp and 100%/200% scale. The shared alignedDropdown theme also keeps popup edges inside the field bounds; the menu has rounded corners. All four statuses and the same controller/API filter callback remain unchanged. Two added tests measure text/arrow center alignment and field/popup bounds, open the menu, select Delivered and verify the same server tab parameter and matching results.

Order-list amounts and customer-order totals use a subtle tint with bold tabular amounts. Cached/offline notes and unreached timeline states use italics; substantive body text and financial values remain straightforward and readable. Existing controls, navigation, permissions, validation and monetary calculations are unchanged.

Executed checks for this correction:

- UI-kit: the existing SDK command `test --no-pub test/src/components_test.dart` passed 10 cases, including rendered contrast and 320dp/200% layouts.
- Mobile: `test --no-pub test/features/orders/customer_orders_test.dart test/accessibility/accessibility_test.dart` passed 18 cases, including both new filter-alignment/selection cases. Log: apps/mobile/build/t186-font-filter.log.
- Final affected-flow command: `test --no-pub test/features/orders/customer_orders_test.dart test/features/auth/auth_pages_test.dart test/features/orders/orders_test.dart test/features/dashboard/dashboard_test.dart`; 34 passed; existing auth/order/dashboard flows retained. Log: apps/mobile/build/t186-font-final-flows.log.
- Root: `C:/flutter/bin/cache/dart-sdk/bin/dart.exe analyze apps/mobile/lib packages/ui_kit/lib apps/mobile/test/features/orders/customer_orders_test.dart` passed. Formatting and `git diff --check` passed.
- Admin: existing local pnpm executable/environment documented below ran `--filter @supplybiz/admin typecheck`, `lint` and `build`; all passed; production browser smoke also passed with the synthetic API, including desktop/mobile layouts and restricted navigation. Own helper services/browser stopped afterward. Local Noto Sans files are bundled through next/font/local.
- Final Android build passed using the same APK command documented below; log: apps/mobile/build/t186-font-apk.log. APK: apps/mobile/build/app/outputs/flutter-apk/app-dev-debug.apk.
- One-off current widget previews: `test --no-pub build/t186_design_preview_test.dart`, saved under apps/mobile/build/t186-font-review, including customer order history with the filter closed/open. Preview capture passed and the revised menu/typography renders were inspected. These are synthetic-data renders, not baseline generation or native-device acceptance.

Manual review: compare the current font hierarchy and highlighted amounts; open the customer-order status menu at normal/200% text; select each status and verify the same results; check both roles and the admin at narrow widths. Native device/TalkBack/live API/DB and task-specific manual PASS remain pending; iOS remains deferred. The 2026-12-02 evidence below is historical and does not claim the prior font is still active.

## Previous layout correction - 2026-12-02

The initial theme-only implementation was rejected in user visual review. This revision rebuilds actual screen composition against rendered HTML references: rounded decorated coral headers, Manrope typography, grouped white summary cards, pastel icon/product rows, compact order cards, connected horizontally scrollable status steps with readable, unbroken labels, navy metric panels, quick-action/category tiles and consistent spacing. OTP now uses the mockups' single numeric input while preserving six-digit validation, autofill, resend limits and verification behavior. Vendor/customer order screens retain all existing fields, status actions, confirmations and polling. Long order lists remain lazy slivers.

Admin now uses the mockup's persistent navy sidebar and white toolbar, a split coral sign-in layout, four-column pastel metrics and native data tables for management/KYC. Sidebar links use the existing permission-to-destination mapping. Identity remains server-side; the shell/workspace share a request-scoped cached GET of the existing auth/me endpoint, never a cross-session cache. No token enters client props. Existing forms, CSRF, BFF actions, authorization and all business mutations are retained. No API/schema/contract/generated-client or package dependency changes; no iOS source changes.

Fresh rendered previews are in `apps/mobile/build/t186-revised/` (OTP/order detail/order list) and `build/t186-admin-revised/` (login/dashboard/vendors/KYC/mobile/restricted navigation). The HTML vendor references A02/D01/D03/B01 were rendered into `build/t186-references/`. These are one-off review artifacts using synthetic data, not screenshot baselines or device/live-provider acceptance.

## Coverage checklist

Each row covers the existing screens in the listed source, including its loading/empty/error/offline/locked states where implemented. Shared styles apply to those states; this inventory is not a claim of completed visual review. Check each screen and state during manual review and record exceptions before manual PASS. Screen IDs and behavior remain defined by SCREEN_SPECIFICATIONS; HTML sample values/actions are visual references only.

| Existing screen source under apps/mobile/lib | Mockup reference | Applied pattern | Manual visual/functional review |
|---|---|---|---|
| features/auth/auth_pages.dart; features/onboarding/onboarding_pages.dart | vendor-app.html / customer-app.html, common auth and vendor onboarding | Shared header, inputs, cards, CTA | [ ] Pending |
| core/config/config_pages.dart; features/privacy/account_deletion.dart; features/help/help_page.dart; features/notifications/notifications_page.dart | Respective role mockup; common/legal/help/notification pattern | Shared typography, header, forms and state surfaces | [ ] Pending |
| features/dashboard/dashboard_page.dart (S-V-05/19) | vendor-app.html, dashboard/More | Pastel metrics, white cards, coral header/CTA | [ ] Pending |
| features/products/products_page.dart (S-V-06/07/35) | vendor-app.html, catalog/product editors | Shared cards, input and button shapes | [ ] Pending |
| features/customers/customers_page.dart; customer_editor.dart (S-V-12/14) | vendor-app.html, customers | Shared list/editor surfaces and controls | [ ] Pending |
| features/orders/orders_pages.dart; features/deliveries/deliveries_pages.dart (S-V-08/16/34) | vendor-app.html, orders/delivery | Header, order cards, status and controls | [ ] Pending |
| features/subscriptions/vendor_subscriptions_pages.dart; features/availability/availability_page.dart (S-V-15/21/22) | vendor-app.html, subscriptions/settings/holiday | Cards, forms, selections and state surfaces | [ ] Pending |
| features/sales/sales_page.dart; features/khata/vendor_khata_page.dart; features/reports/reports_page.dart (S-V-11/23/17) | vendor-app.html, POS/Khata/reports | Shared forms/cards, navy amounts, retained status colors | [ ] Pending |
| features/settings/vendor_settings_page.dart; features/service_area/service_area_page.dart; features/plans/plans_page.dart (S-V-20/30/27) | vendor-app.html, settings/service area/plans | Shared headers, cards and controls | [ ] Pending |
| features/home/home_page.dart; location_page.dart; search_page.dart (S-C-01/02/03) | customer-app.html, Home/location/search | Shared header, input, category/card and CTA patterns | [ ] Pending |
| features/discovery/discovery_page.dart; vendor_page.dart; product_page.dart (S-C-05/37/06/08) | customer-app.html, discovery/vendor/product | Shared cards, search/filter/quantity controls | [ ] Pending |
| features/checkout/checkout_page.dart; new_order_page.dart; features/orders/customer_orders_pages.dart (S-C-11/12/13) | customer-app.html, checkout/order states | Shared header, summary cards, forms and CTA | [ ] Pending |
| features/subscriptions/customer_subscriptions_pages.dart; features/khata/customer_khata_page.dart (S-C-09/17 and related detail screens) | customer-app.html, subscriptions/Khata | Shared forms/cards, retained money/status semantics | [ ] Pending |
| features/addresses/addresses_page.dart; address_editor.dart; features/profile/profile_pages.dart; features/services/services_page.dart (S-C-28/27/04) | customer-app.html, addresses/profile/services | Shared header, forms/cards and unavailable states | [ ] Pending |
| core/router/route_widgets.dart (vendor/customer five-tab shells) | vendor-app.html / customer-app.html, bottom navigation | Rounded white surface, tinted selected icon; same destinations/callbacks | [ ] Pending |

| Existing admin routes under apps/admin/src/app | Mockup reference | Applied pattern | Manual visual/functional review |
|---|---|---|---|
| /login; /totp; error.tsx and loading.tsx states | admin-panel.html, authentication/global states | Navy brand header, rounded white forms, coral CTA/focus | [ ] Pending |
| / workspace; /dashboard | admin-panel.html, navigation/dashboard | Responsive navy workspace links, shared headings/sections | [ ] Pending |
| /kyc; /kyc/[id]; authorized document viewer | admin-panel.html, manual review | Shared table/form/action styles; document response unchanged | [ ] Pending |
| /vendors; /vendors/[id]; /customers; /customers/[id]; /management/retry | admin-panel.html, management lists/details | Shared tables, forms, actions and retry presentation | [ ] Pending |
| /categories; /plans; /plans/vendors/[id]; /plans/retry | admin-panel.html, categories/plans | Rounded forms/tables, coral actions and focus | [ ] Pending |
| /audit-logs; /admins; /reports; /privacy | admin-panel.html, audit/accounts/reports/privacy | Shared readable tables/forms/actions; permissions unchanged | [ ] Pending |
| /cms; /config | admin-panel.html, content/configuration | Shared sections, editor controls and actions | [ ] Pending |

## Visual references and retained behavior

- Vendor A02/D01/D03/B01 and customer A04/order screens supply composition, spacing, white panels, pastel icons, chips, gradients and typography. The OTP visual specification now explicitly follows the single field in both HTML mockups, as requested by the user's visual correction; six-digit validation, auto-submit, autofill and attempt/cooldown logic remain unchanged.
- Mobile header gradients use #DF6141/#E36545/#D8573A and lower-opacity decorative circles so white titles pass rendered contrast. Small labels use stronger weights; timeline labels remain readable at 14sp. Primary buttons use coral gradients with large bold labels; secondary actions remain outlined white buttons. Status semantics remain unchanged.
- Manrope is bundled locally from the [Google Fonts source](https://github.com/google/fonts/tree/main/ofl/manrope), with its SIL OFL notice. Flutter uses generated static 400/500/600/700/800 weight files; admin uses the original variable font through next/font/local. Noto Sans stays available as fallback. No runtime font fetch or application dependency was added. Font conversion used `python -m pip install --target build/font-tools fonttools` (4.69.1) and `fontTools.varLib.instancer.instantiateVariableFont` for each weight; build tooling is ignored and is not an app dependency. The OFL text is bundled with Flutter assets and stored beside the admin font.
- Existing destinations and business steps remain intact. Mockup call shortcuts are shown only where the existing screen has a phone/action; no customer data or controls are fabricated for list responses. No sample charts, trend comparisons, ratings, new destinations, theme switches, or deferred features were implemented. Table/CSV reports, manual KYC/plans and approved scope reductions remain authoritative.
- Tests for offscreen product/profile controls now scroll before inspection, and the 500-order test scrolls to the actual last card after the estimated jump. The same disabled-action, validation, financial, selection/search and replay assertions remain enabled.

## Executed checks for this revision

SDK commands use `$env:FLUTTER_ROOT='C:/flutter'` and `C:/flutter/bin/cache/dart-sdk/bin/dart.exe C:/flutter/bin/cache/flutter_tools.snapshot` as the Flutter executable. This avoids the intermittent Windows batch-wrapper startup stall and requires access to the installed SDK lockfile; no checks were disabled. Run from apps/mobile unless another directory is named.

- Final mobile command: `test --no-pub test/features/auth/auth_pages_test.dart test/features/orders/orders_test.dart test/features/orders/customer_orders_test.dart test/features/dashboard/dashboard_test.dart test/features/discovery/discovery_test.dart test/accessibility/accessibility_test.dart test/features/products/products_test.dart test/features/home/home_test.dart test/features/profile/profile_test.dart test/features/services/services_test.dart test/core/router/app_router_test.dart`. 99 passed; final status-rail refinement additionally passed 16 affected customer-order/accessibility cases. Log: apps/mobile/build/t186-all-focused-final.log and t186-timeline-final.log. Existing synthetic HTTP/storage fixtures only; no live API/DB acceptance claim.
- UI-kit command (packages/ui_kit): `test --no-pub test/src/components_test.dart`. 10 passed, including labels/targets/rendered contrast, bounded callbacks and 320dp/200% layouts.
- Root: `C:/flutter/bin/cache/dart-sdk/bin/dart.exe analyze apps/mobile/lib packages/ui_kit/lib` passed. `gen-l10n` regenerated accessors from the single added English Filters label; generated accessors were not hand-edited.
- Final APK command: `build apk --debug --target-platform android-arm64 --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/dev.json --no-pub --android-project-arg=kotlin.incremental=false --no-android-gradle-daemon`. Final build passed; APK: `apps/mobile/build/app/outputs/flutter-apk/app-dev-debug.apk`. Log: apps/mobile/build/t186-final-apk.log.
- Root PowerShell: `$env:npm_config_manage_package_manager_versions='false'`; existing `C:/Users/DELL/AppData/Local/pnpm/.tools/pnpm/10.28.0/bin/pnpm.cmd --filter @supplybiz/admin typecheck`, then `lint`, then `build` all passed. Same environment/executable with `--filter @supplybiz/admin exec tsx --test test/security.test.ts test/management.test.ts test/kyc.test.ts test/dashboard.test.ts` passed 9 checks. Default pnpm still cannot fetch/verify the pinned version in this environment; no install, lockfile change or signature-verification bypass.
- Root: `node build/t186-admin-preview.mjs` passed on the production Next build with a read-only synthetic HTTP API: desktop login/dashboard/vendors/KYC, active navigation, metric values, native tables, 390px page overflow and restricted navigation. Real forms, data-loading code and permission-filtered shell render; API authorization/database operations are not exercised by this visual harness. Own Next/browser/API processes stopped afterward.
- One-off Flutter preview: `test --no-pub build/t186_design_preview_test.dart`. Passed: actual OTP, vendor order detail/list and customer order widgets with synthetic fixtures, Manrope and production shadow rendering. Preview harness restores renderer debug settings before completing. No golden/baseline generation or refresh.
- No attached Android device: native runtime/TalkBack and live UI/API/DB journeys remain NOT_RUN. iOS validation remains deferred under ADR-025. Manual screen-by-screen acceptance and G5 remain pending.

## Manual verification

1. On Android, sign in with a synthetic vendor, compare each vendor checklist screen/state with vendor-app.html, and run product/customer editing, order delivery, subscription approval, POS/Khata and reports. Confirm the same actions, amounts and results persist after reload.
2. Switch to a synthetic customer, compare each customer checklist screen/state with customer-app.html, and run discovery/cart/Cash-or-UPI checkout, order history, subscriptions, payment claims, profile/addresses and Services. Verify back/tab navigation and offline/retry behavior remain intact.
3. In the browser, compare the admin checklist against admin-panel.html at desktop/narrow widths; use each authorized role to exercise KYC review, plan assignment, management, CMS/config/privacy and CSV/retry actions. Confirm identical permission boundaries and stored results.
4. Check Android TalkBack and 200% text scaling; check admin keyboard focus, zoom and horizontally scrollable tables. Record visual adaptations/defects per checklist row, then provide task-specific manual PASS only when all required role journeys and visual reviews pass.
