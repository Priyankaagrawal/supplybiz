# ADR-050 Pincode-assisted location autofill

Accepted by explicit user request, 2026-12-22. T-207.

Extend ADR-042 with automatic, debounced lookup after entry of a valid six-digit
Indian pincode. Reuse the Android platform Geocoder and existing MethodChannel;
no dependency, paid provider, backend/schema or delivery eligibility change.
Provide structured exact-pincode/country/locality matches. City means locality;
do not silently substitute a district or state when the city is unavailable.

A unique supported match fills empty city/state and approximate latitude/longitude
fields, or fields previously filled by this helper. Preserve existing GPS/manual
values. Multiple results require explicit selection; a user may explicitly choose
a result to replace existing values. Explain that pincode coordinates cover an
area and should be reviewed using GPS/Maps for the actual shop/delivery address.
No automatic save or modification of existing account/address records.

Use the same helper in Vendor registration/business settings, Customer address
editor and Choose location. Ignore incomplete pins, stale/late results and
unmounted forms. Timeout/cancel requests; failures retain manual entry/GPS and
show retry. Existing prefilled/saved forms must not trigger silent lookups.
Exact geocoder availability/accuracy remains a real Android device manual check.
No APK build is requested in this turn. Android-only native compilation and
focused host checks suffice before manual verification.
