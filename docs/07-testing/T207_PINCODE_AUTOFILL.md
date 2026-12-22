# T-207 Pincode-assisted Vendor and Customer location

READY_FOR_VERIFY, 2026-12-22. Explicit user request and ADR-050 extend the existing
Android address search with pincode-assisted draft entry. No account data changed.

## Implemented

- Shared LocationAssist/PincodeAutofill in Vendor registration and business
  settings, Customer address editor and Choose location. Helper is mounted before
  fields and kept alive when scrolled offscreen, so postal entry still works.
- New valid six-digit PIN entry is debounced 650ms; only the pincode is sent to
  the existing device Geocoder. No initial lookup for saved/preloaded forms.
  Fill from pincode supports an explicit request for a prefilled value.
- Native channel filters valid coordinates, exact postal code, IN country and
  nonempty locality; Dart verifies the structured match too. Do not substitute
  district/state for a missing city. Up to five matches; deduplicate equal results.
- One clear match fills blank or helper-owned city/state and latitude/longitude.
  Existing manual/GPS coordinates stay intact as a pair. Multiple matches or
  preserved existing values offer explicit area selection to replace fields.
- Clearly label approximate pincode coordinates and retain GPS, Maps review and
  manual correction. Use existing locating state while busy; never save or submit
  an address/business profile automatically. Existing validation and saves remain.
- PIN edits cancel old lookups; generation guards reject stale/late results.
  Native timeout is 14s; host timeout 15s cancels the request. Cancellation on
  leaving and unchanged manual entry on failures. Retry is explicit.
- No dependency, backend endpoint, schema, API contract or coverage-rule change.
  English labels generated normally; no generated API client edits.

## Executed checks

- 70 unique focused mobile cases PASS: eight dedicated lookup cases, two actual
  form integration cases and existing GPS/address/home/onboarding/settings tests.
  Covers incomplete/wrong PIN/country/locality, debounce, unique/ambiguous choices,
  200% text, preservation/manual edits, stale response, timeout, disposal and retry.
  Actual Customer/Vendor forms fill correctly after scrolling and make no business
  save request. Final candidate/fixture cleanup reruns the ten new cases.
- Existing onboarding More/Service area navigation test now ensures the target is
  fully visible before tapping. Keeps route and save assertions; no functionality
  or routes changed.
- Flutter analysis clean. Android :app:compileDevDebugKotlin PASS with no APK
  packaging; existing C:/D: Kotlin cache-root issue triggered compiler fallback,
  which completed successfully. Android Geocoder async and legacy paths compile.
- All 841 protected controller/API/router/client/contract files unchanged from
  the T-206 baseline. No private account data or pincode requests logged.
- Evidence: build/t207-pincode-autofill/{final-tests.log,autofill-final.log,
  analysis-clean.log,android-compile.log,protected-proof.json}.

## Limits and manual verification

Real-device pincode results, platform geocoder availability and exact GPS/Maps
review are pending manual Android checks. Geocoding may be unavailable or return
no exact locality for a postal area; honest fallback is intentional. Test typing
six digits, reviewing approximate location, using GPS for the actual address, and
saving through the original action on all four forms. No iOS validation, new APK,
tunnel/runtime change, business-data write or manual PASS is claimed.

Platform references: [Android Geocoder](https://developer.android.com/reference/android/location/Geocoder)
and [Address](https://developer.android.com/reference/android/location/Address).
