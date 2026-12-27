# T-221 Customer Profile and subscription references

Status: READY_FOR_VERIFY, 2026-12-26. Manual Android/visual PASS pending.

Reworked after the user rejected the initial preview. Actual Flutter captures:
`build/t221-customer-profile-subscriptions/review.html`.

Profile now has notification/settings header actions, real account identity/photo,
saved city/state, inline Edit, three pastel summary cards, a grouped menu with
dividers and outlined Logout. The user explicitly approved live Profile summaries
and saved-address display. Existing generated Orders, Khata, Expenses and Addresses
GET APIs supply authoritative order total, exact signed Khata balance, all-time
expenses and default address (first saved address if none is default). Missing
all-time data stays unavailable; monthly totals or zero are never substituted.
Loading/error/retry and role/account-scoped disposal are handled. Original profile
editing, upload, settings, cache clearing, deletion and logout remain.

Subscriptions share the reference hero and four action tiles. Schedule/quantity
are visual panels of the same editor/Form, preserving controllers, drafts and
validation. Daily/Weekly/Custom operate on the original weekday set. Timing remains
one actual supported slot. Quantity uses Current-to-New controls and a peach
calendar-month summary. Original basket inputs and confirmation remain. Billing
notes and manual date entry remain accessible in expandable details.

Skip uses a month grid, pink saved skips, saved-date strip and orange Save Changes.
It still submits one date through the original versioned confirmation. Pause,
Resume, Cancel, cutoff/ownership/write guards and statements remain. Dialogs belong
to the active branch and keep the real bottom navigation; date controllers live
until unmount. Existing matching artwork and actual uploaded photos are reused.
No fictional portrait/vendor identity/verification is invented. Records expose
product identity. No batch skip, multiple-slot delivery, effective-date quantity
rule, fixed 30-day billing, wallet/payment-method or KYC features were introduced.
Backend, contracts, controllers and routes unchanged.

Verification: 43 focused checks pass: 25 existing Profile/subscription/navigation,
12 actual renders, two confirmation/mutation cases and four Profile projection
tests. Captures cover Profile, details, schedule, quantity and skip at 390px normal
and 320px/200%, plus Profile tablet/200% and schedule desktop. Mutation checks also
prove unsaved quantity survives panel switching and opening/cancelling Skip with
no write. Profile tests cover exact large signed paise, authoritative/all-time
totals, default/fallback/empty address, denied reads and GET-only access. Analysis
clean. AST checks retain all 49 original callbacks after normalizing only editor
presentation arguments, original business methods and confirmed action payloads.
963 protected source checks show only owned pages/English labels changed.

Evidence: `rework/tests.log`, `rework/analysis.log`, `preservation.json`, `scope.json`
in the review build folder. No baseline refresh, APK build, runtime/tunnel restart
or live data edits. Manual review: live/error summary states, all menu routes,
draft navigation, confirmations, statements/cutoff and large Android text. Keep
READY_FOR_VERIFY until explicit manual PASS.

Requested APK 2033 (2026-12-26) contains this rework with the existing healthy
Cloudflare URL. Build, source/ZIP/UI/assets/API URL/manifest/signature/update/16KB
and runtime checks pass; manual Android review pending. Handoff:
`build/testing-20261226-profile-v2033/README.md`.
