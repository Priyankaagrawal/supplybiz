# T-186 — Mockup presentation refresh

Requested 2026-12-02. Task acceptance/status remains in TASKS; manual visual and functional acceptance is pending for all three roles.

The shared mobile theme and components now use coral accents, cream backgrounds, navy text, rounded white cards/inputs/buttons, tinted dashboard metrics and a floating rounded bottom navigation surface. Admin uses the same palette through Tailwind tokens, shared heading/form/table/focus styles, a navy header and a responsive navy workspace navigation panel. Existing permission conditions, links, form fields/actions, controllers, API calls and persistent state are retained. No schema, contract, generated client, dependency or iOS source changes.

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

## Deliberate adaptations

- Use #B4492E for small text, white-label buttons and mobile headers instead of decorative #E86848 gradients. Muted text is #56636E: #5E6B76 failed the rendered 4.5:1 check on the beige Paused badge (4.49:1). Keep existing semantic success/warning/error/info colors and labels.
- Retain bundled Noto Sans and existing readable/scalable typography instead of fetching mockup web fonts. Keep 48dp controls and wrapping labels rather than copying the mockup's smaller fixed frames.
- Preserve navigation destinations and step order. The admin workspace's existing permission-filtered links become a desktop side panel and stack on narrow screens; detail screens retain existing back links. Do not add mockup menu entries or authentication/data fetching to the shared layout.
- Preserve table/CSV reports, active Services categories, manual KYC/plans and all approved deferrals. Do not add mockup charts, ratings, payments, theme switches, sample data or marketing features. Dark mode remains outside v1.

## Executed checks

Commands below are executed from the indicated directories. No screenshot baseline generation or refresh was run.

- `packages/ui_kit`: `flutter test --no-pub test/src/components_test.dart` — 10 passed, including two added five-destination 320dp checks at 100%/200% with selection callbacks, labels, targets and rendered contrast. `C:/flutter/bin/cache/dart-sdk/bin/dart.exe analyze lib` — no issues.
- `apps/mobile`: `flutter test --no-pub test/accessibility/accessibility_test.dart test/core/router/app_router_test.dart test/features/dashboard/dashboard_test.dart test/features/discovery/discovery_test.dart` — 39 passed on the final code after metric tints. These use existing synthetic fixtures, not live API/DB journeys.
- `apps/mobile`: `flutter analyze --no-pub` — no issues on final code.
- `apps/mobile`: `flutter build apk --debug --target-platform android-arm64 --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/dev.json --no-pub --android-project-arg=kotlin.incremental=false --no-android-gradle-daemon` — final build after metric tints passed; APK at apps/mobile/build/app/outputs/flutter-apk/app-dev-debug.apk.
- Root PowerShell: `$env:npm_config_manage_package_manager_versions='false'`; use `C:/Users/DELL/AppData/Local/pnpm/.tools/pnpm/10.28.0/bin/pnpm.cmd` as the executable for `--filter @supplybiz/admin typecheck`, `--filter @supplybiz/admin lint` and `--filter @supplybiz/admin build`. Final checks after the workspace-panel styling passed. Default `pnpm` was rejected by PowerShell execution policy; `pnpm.cmd` 11.10.0 could not fetch/verify the pinned 9.12.0 package. Existing installed 10.28.0 ran local scripts only; no install, lockfile change or signature-verification bypass.
- Same existing pnpm executable/environment: `--filter @supplybiz/admin exec tsx --test test/security.test.ts test/management.test.ts test/kyc.test.ts` — 7 passed outside sandbox. Inside sandbox, tsx failed before execution with `uv_os_get_passwd ENOMEM`; the outside-sandbox retry resolved that runner limitation.
- Root: `C:/Users/DELL/AppData/Local/Android/Sdk/platform-tools/adb.exe devices` — no attached devices. Native Android runtime/TalkBack and live role journeys are NOT_RUN; iOS checks remain deferred under ADR-025.

Final checks above passed. Root: `python build/t186-admin-smoke.py` (temporary local harness) passed against the production build on loopback port 3186: login HTML and unchanged field/action names, compiled cream/coral/navy/sidebar/focus CSS, and protected root/plans/privacy redirects to login. Next streams some redirects as a refresh meta tag; the smoke accepts the actual login redirect and does not mistake its HTTP 200 for authenticated content. No credentials submitted or API/database journey exercised. The harness stopped its own Next process; port 3186 has no remaining listener. `git diff --check` and final `C:/flutter/bin/cache/dart-sdk/bin/dart.exe analyze lib test/src/components_test.dart` (ui_kit) passed. The first temporary smoke assertions expected hex CSS colors and a zero-delay redirect; corrected them to the actual compiled RGB CSS and Next one-second redirect without changing application behavior. These checks do not supply manual PASS or a module-gate pass.

## Manual verification

1. On Android, sign in with a synthetic vendor, compare each vendor checklist screen/state with vendor-app.html, and run product/customer editing, order delivery, subscription approval, POS/Khata and reports. Confirm the same actions, amounts and results persist after reload.
2. Switch to a synthetic customer, compare each customer checklist screen/state with customer-app.html, and run discovery/cart/Cash-or-UPI checkout, order history, subscriptions, payment claims, profile/addresses and Services. Verify back/tab navigation and offline/retry behavior remain intact.
3. In the browser, compare the admin checklist against admin-panel.html at desktop/narrow widths; use each authorized role to exercise KYC review, plan assignment, management, CMS/config/privacy and CSV/retry actions. Confirm identical permission boundaries and stored results.
4. Check Android TalkBack and 200% text scaling; check admin keyboard focus, zoom and horizontally scrollable tables. Record visual adaptations/defects per checklist row, then provide task-specific manual PASS only when all required role journeys and visual reviews pass.
