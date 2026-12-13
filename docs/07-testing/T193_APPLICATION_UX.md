# T-193 ? Application-wide Vendor and Customer UX

Date: 2026-12-13. Status: READY_FOR_VERIFY, source only; no manual/device PASS.
Authorization: user's pasted Application-Wide UX Improvements request.
ADR-042 records the explicitly requested extension of forms/GPS location.

## Implemented

| Requested area | Source result |
|---|---|
| Order/subscription journey | Explain product selection ? cart ? delivery choices ? server quote ? place order, and plan ? schedule/address ? subscription review. Make plan alternatives, checkout refresh and address creation secondary actions. Keep server quote/price confirmation, payment choices, cutoff, MOQ, customer-link, subscription approval, mutation/idempotency and recovery behavior. |
| Selected vendors on Home | Independent account/role-scoped reader of owned ALL order history, 20 orders per page. Group by vendor ID, newest relevant order first; keep delivered/older relationships, omit canceled/rejected/failed-only attempts. Names come from owned order detail even when discovery is unavailable. Read details in groups of at most four and reuse names on refresh. Vendor and associated order links use existing typed destinations. Existing order notices, resume/pull refresh and checkout completion refresh the panel. Denial clears data/pagination; temporary errors retain visible history with recovery. |
| Buttons | One primary Verify action above grouped resend/change-number links; alternate WhatsApp login is a text action. Keep published consent, cooldown, channel, verification, role selection and sessions. Preserve ?48dp targets and large-text stacking. |
| Expandable sections | Shared rounded collapsed outline and subtle expanded surface; compact 12/0/12/8 child padding. Vendor Orders removes redundant empty padding. Existing expanded content/actions remain. |
| Select boxes | All 36 mobile form select declarations add explicit internal horizontal padding while retaining existing decoration, aligned popup positioning, enabled/disabled state, validation and selected values across both roles. |
| OTP/Login | Both use the existing compact Login introduction/layout. Six individually labeled boxes advance focus, replace digits, handle complete-code paste, hardware and software keyboard backspace, external SMS/controller updates and numeric validation. Blank IME markers never enter the aggregate code or API. Two aligned rows of three at narrow widths keep every 48dp box visible; no text-scale clamping. |
| Location | Shared LocationAssist in Customer address/location, Vendor onboarding/business settings/service area and Vendor on-behalf order address forms. Search the entered address explicitly, choose one of up to five candidates, fill coordinates, optionally use existing GPS, review in installed Maps, edit coordinates manually and confirm with the original save. No new dependency, paid API, API contract, schema or backend change. |

The location UI has distinct denial/unavailable/no-result/map-handler errors,
permission guidance, progress, timeout/cancellation and late-result protection.
Android 33+ geocoding uses the platform asynchronous listener; older devices use
a background thread. Native search has a 14-second callback timeout. GPS retains
the existing foreground permission and 20-second fresh-fix behavior. No background
location or silent lookup is added. Existing account data is preserved.

Map review is an external geo intent. It does not return a selected/dragged pin;
manual coordinate adjustment remains available before saving. Browser/iOS
geocoding is not newly implemented; unsupported platform bridges fail gracefully
to manual entry. Android remains the current verification target (ADR-025).

## Verification evidence

- Full mobile host regression: **403 passed**, `build/ux-mobile-final.log`.
  Includes existing complete generated-client ordering/subscription scenarios,
  auth/session and role navigation, customer/vendor financial forms, service-area
  recovery, normal/200% accessibility and responsive layouts.
- Full shared UI-kit host regression: **40 passed**,
  `build/ux-components-final.log`. Includes six-box entry/paste/replacement,
  external autofill/controller synchronization, both backspace paths, visible
  48dp boxes at 320/360/840dp and 100/200% text, plus existing component checks.
- Final affected auth/vendor-history recheck: see `build/ux-final-recheck.log`.
- Mobile and UI-kit `dart analyze lib test`: **no issues** after final changes.
- Standalone Kotlin 2.1 compilation of DeviceLocation against installed Android
  36 `android.jar`, Flutter embedding and Kotlin stdlib: **exit 0**,
  `build/ux-native-compile.log`; output is class files under
  `build/ux-native-classes/`. No Gradle/Flutter Android build task was invoked.
- `git diff --check`: clean. All 36 form selects were inspected for explicit
  padding. No backend, contracts, generated API client, payment engine, router
  source, database or dependency manifest/lockfile changes.

The first host run caught real regressions and stale expectations: product
selectors displaced by long guidance, lost dropdown popup alignment, the new
secondary link type, a distinct location-denial message and new Home provider
fixture requirements. These were fixed and the full suite rerun. Onboarding now
presents location assistance before manual entry; final 100/200% scroll,
contrast and target checks pass. No accessibility test, rule or baseline was
removed or relaxed. No screenshot baseline was generated/refreshed.

## Device/manual checks still required

1. Both Vendor and Customer login: SMS/WhatsApp provider delivery, native SMS
   autofill, keyboard editing/paste, wrong/expired code and resend cooldown.
2. Real connected Customer order and subscription creation/approval/generation,
   server repricing/cutoffs, dashboard vendor updates and navigation/back behavior.
3. Current-location permission allow/deny/permanently deny, GPS disabled/no fix,
   geocoder network loss/unavailable implementation, realistic candidate accuracy,
   leaving during lookup, manual entry and existing save/reverification/coverage
   checks in all six editors.
4. Installed Maps handoff, no-handler recovery and manual coordinate adjustment.
   External map edits are not imported automatically.
5. Android TalkBack, keyboard/large-text and role-specific visual acceptance on
   physical phone/tablet. Existing APKs predate this change and are not evidence
   for its native behavior. Any new APK requires a later user request.

Host transport fixtures simulate API responses; they do not constitute real
provider, production API, device GPS/geocoder/map or physical-device acceptance.
No release, DONE, live integration or manual PASS is claimed.

## Dependencies/configuration

No new package, paid API key, service account or migration is needed. Address
search depends on the device's working Android Geocoder implementation and its
network/service availability. GPS depends on foreground location permission and
enabled device providers. Map review depends on an installed geo-intent handler.
Every unavailable path leaves manual coordinates and original validations usable.
See [platform documentation](https://developer.android.com/reference/android/location/Geocoder).

## Changed files

- `apps/mobile/android/app/src/main/kotlin/in/supplybiz/supplybiz_mobile/DeviceLocation.kt`
- `apps/mobile/android/app/src/main/kotlin/in/supplybiz/supplybiz_mobile/MainActivity.kt`
- `apps/mobile/lib/core/l10n/generated/app_localizations.dart`
- `apps/mobile/lib/core/l10n/generated/app_localizations_en.dart`
- `apps/mobile/lib/core/storage/device_location.dart`
- `apps/mobile/lib/core/widgets/location_assist.dart`
- `apps/mobile/lib/features/addresses/address_editor.dart`
- `apps/mobile/lib/features/auth/auth_pages.dart`
- `apps/mobile/lib/features/checkout/checkout_page.dart`
- `apps/mobile/lib/features/checkout/new_order_page.dart`
- `apps/mobile/lib/features/customers/customer_editor.dart`
- `apps/mobile/lib/features/customers/customers_page.dart`
- `apps/mobile/lib/features/customers/vendor_order_page.dart`
- `apps/mobile/lib/features/deliveries/deliveries_pages.dart`
- `apps/mobile/lib/features/discovery/discovery_page.dart`
- `apps/mobile/lib/features/home/home_page.dart`
- `apps/mobile/lib/features/home/location_page.dart`
- `apps/mobile/lib/features/home/ordered_vendors.dart`
- `apps/mobile/lib/features/khata/customer_khata_page.dart`
- `apps/mobile/lib/features/khata/vendor_khata_page.dart`
- `apps/mobile/lib/features/onboarding/onboarding_pages.dart`
- `apps/mobile/lib/features/orders/customer_orders_pages.dart`
- `apps/mobile/lib/features/orders/orders_pages.dart`
- `apps/mobile/lib/features/products/products_page.dart`
- `apps/mobile/lib/features/sales/sales_page.dart`
- `apps/mobile/lib/features/service_area/service_area_page.dart`
- `apps/mobile/lib/features/settings/vendor_settings_page.dart`
- `apps/mobile/lib/features/subscriptions/customer_subscriptions_pages.dart`
- `apps/mobile/lib/features/subscriptions/vendor_subscriptions_pages.dart`
- `apps/mobile/lib/l10n/app_en.arb`
- `apps/mobile/test/core/location_assist_test.dart`
- `apps/mobile/test/features/auth/auth_pages_test.dart`
- `apps/mobile/test/features/home/home_fixture.dart`
- `apps/mobile/test/features/home/home_test.dart`
- `apps/mobile/test/features/home/ordered_vendors_test.dart`
- `apps/mobile/test/features/service_area/service_area_test.dart`
- `docs/03-ux/SCREEN_SPECIFICATIONS.md`
- `docs/03-ux/UI_UX_GUIDELINES.md`
- `docs/05-ai-development/ADR-042_LOCATION_UX.md`
- `docs/05-ai-development/DECISIONS.md`
- `docs/05-ai-development/TASKS.md`
- `docs/07-testing/T193_APPLICATION_UX.md`
- `docs/08-deployment-operations/CHANGELOG.md`
- `packages/ui_kit/lib/l10n/ui_en.arb`
- `packages/ui_kit/lib/src/components/sb_controls.dart`
- `packages/ui_kit/lib/src/theme/sb_theme.dart`
- `packages/ui_kit/test/src/otp_field_test.dart`


## Authorized Cloudflare APK follow-up (2026-12-13)

The later user requests "build apk" and "create apk using cloudflaretunnel", plus
explicit approval of Cloudflare exposure of development API/authenticated testing
data, authorize this packaging step. They supersede the preceding source-only
restriction for this artifact only. No manual/device PASS or DONE is implied.

- APK: `build/testing-20261213-ux-cloudflare/SupplyBiz-dev-arm64-debug.apk`.
- ARM64 dev/debug, 84,224,430 bytes (84.22 MB),
  package `in.supplybiz.mobile.dev`, version `0.1.0` / `2001`.
- SHA-256: `3301e2d123ed2b7fa1c2c9d8fad265678aa665efd6dc7fae8289653239761993`.
- Cloudflare API: `https://com-wellington-reason-pound.trycloudflare.com/api/v1`; live/ready/legal reads 200,
  readiness rechecked 200 after build. Local API and tunnel must stay running.
- Build, embedded URL/current UX markers, ZIP/ABI/debug payload, v2 signature,
  historical update-certificate match and 16KB ZIP alignment pass. No install.
- Evidence: `build/testing-20261213-ux-cloudflare/README.md`, `verification.json`,
  build/signature/badging/archive logs. Existing APKs are retained.
