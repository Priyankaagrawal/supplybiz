# T-205 Compact Customer Search vendors

READY_FOR_VERIFY, 2026-12-21. UI-only follow-up using the supplied screenshot.

## Changes

Use existing header, colors, typography, fields, cards and buttons. Inline Find
and City labels remove extra label/counter rows while native input limits remain
120 and 100. Accessible field labels remain available to screen readers. Group
Choose location and Browse all as secondary links, add localized result count,
and tighten vendor name/distance spacing with a clear View vendor action. Keep
a short city hint. Shared fields have an optional compact presentation; discovery
and favourites keep their default appearance. Wide fields pair; narrow and large
text layouts stack. Touch targets retain the existing 48dp minimum.

No controller, API, contract, route, permission, validation or data handling change.
Existing loading, no-location, recent searches, failure/retry, empty, pagination
and vendor navigation callbacks remain. Counts reflect currently loaded results.

## Verification

- 45 existing Home/Discovery tests PASS after final changes. Includes query/city
  behavior, existing error/location states and real-font layouts at 320dp/100%,
  320dp/200%, 840dp/200% and 1280dp/100%.
- Flutter analysis: no issues.
- AST token comparison: all ten action expressions, including onSearch and
  onSubmitted, identical to the pre-change snapshot.
- SHA-256 comparison: all 841 protected controller/API/router/client/contract
  files unchanged from task start.
- Final phone capture inspected: build/t205-search-ui/search-vendors.png.
- Evidence: build/t205-search-ui/{tests-final.log,analysis-final.log,
  callback-proof.json,protected-proof.json}.

Manual/device review pending. Source-only UI update: no new APK, tunnel, API
runtime, database update or screenshot baseline generated.
