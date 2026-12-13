# ADR-042 ? Source-only Vendor and Customer location UX

Status: Accepted by the user's explicit application-wide UX request, 2026-12-13.
Task: T-193. References: FR-001?004, FR-018/019, FR-200?203, FR-225,
US-001/002/040, S-COM-03/04, S-V-02/30, S-C-01/02/11/12/29.

The request authorizes address search/geocoding and map review beside existing
GPS/manual entry. This narrowly extends ADR-024's forms/GPS-only location
simplification. It does not restore live delivery tracking, paid Places/maps,
background location, or change serviceability rules.

Use the existing Android MethodChannel and platform Geocoder. Android 33+
uses the asynchronous listener; older versions use a background thread. Return
at most five candidates, validate coordinates, bound callback lifetime to
14 seconds and ignore results after cancellation/disposal. Search is explicit;
selecting a candidate fills coordinates without saving a profile/address/order.
An installed map application may review those coordinates through a geo intent.
Map handoff does not return a dragged pin: adjustments remain in the editable
coordinate fields before the existing save/confirmation action.

No package, provider account, paid API key, backend endpoint, database change or
API contract change is required. Devices without a working geocoder, GPS or map
handler retain manual entry, specific errors, and the same server validation.
Only addresses explicitly searched and coordinates explicitly opened are handed
to the device geocoder/map implementation; no logging or silent lookup is added.

Platform behavior/availability reference:
[Android Geocoder](https://developer.android.com/reference/android/location/Geocoder).
The platform does not guarantee availability or accuracy; users review the result.

The current user request prohibits APK generation/build/export/packaging. Host
Flutter checks and a standalone Kotlin source compilation are permitted evidence;
real device permissions, geocoder results and map handoff remain manual checks.
