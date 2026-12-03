# T-186 — Mockup presentation refresh

Requested 2026-12-02. Task acceptance/status remains in TASKS; manual visual and functional acceptance is pending for all three roles.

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
