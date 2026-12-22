# T-206 Inline Vendor Details links

READY_FOR_VERIFY, 2026-12-21. User approved the screenshot placing a bold,
underlined Details link beside Deliveries running. Applied the shared header and
scrollable dialog presentation to all six T-204 Vendor screens. UI-only scope.

## Presentation

- Home: Overview heading and Details replace the explanatory dropdown. Preserve
  all three metric explanations. Date expansion and its form remain unchanged.
- Plans: Support heading with Details holds existing no-trial/access explanation;
  support instructions stay visible.
- Payments: Recorded collections title includes Details with existing net basis.
- Availability: current delivery status shares its row with Details; original
  pause implications appear in the dialog. Paused-until text and actions remain.
- Notifications: Push alerts title includes Details with original permission
  explanation. Mandatory/security/KYC/retention notice, permission/unavailable
  state and original opt-in/pre-prompt/actions remain visible and unchanged.
- Reports: Period and Export titles include Details with original help text;
  ranges, basis, export warnings/retry/action states remain unchanged.

Shared CompactDetailsHeader uses a 48dp-minimum bold underlined text link, the
existing theme and localized Details/Close labels. Long titles wrap while the
link stays on the same row. AlertDialog scrolls long content and uses its own
dialog context for closing. CompactSection retains its existing appearance when
no details are supplied. Added three English section labels via normal codegen.

## Verification

- 66 existing focused feature cases and 24 six-screen responsive layout cases
  PASS (320dp/200%, 390dp/100%, 840dp/200%, 1280dp/100%).
- Two dedicated dialog cases PASS at 320dp normal/200% text: minimum target,
  content hidden until opened, scrolling reaches final paragraph, Close dismisses,
  and the underlying title/actions keep their original layout. Initial fixed
  scroll-distance test was corrected to scroll to the target at large text size.
- Mobile analysis: no issues. Existing 89 action/validator expression tokens
  identical before/after; all 841 protected controller/API/route/client/contract
  files unchanged. No business/data/API/schema/validation/route changes.
- Actual Availability implementation captured and inspected against approved
  screenshot: build/t206-inline-details/availability-details.png. Preview harness
  opens/closes the actual dialog successfully; no screenshot baseline updated.
- Evidence: build/t206-inline-details/{tests.log,dialog-final.log,analysis.log,
  callback-proof.json,protected-proof.json}. 92 unique repository cases passed
  across the feature/layout run and corrected dedicated dialog run.

Source-only update; APK 2018 predates this change. No new APK, runtime change,
production publication or handset/manual PASS. Manual verification remains pending.
