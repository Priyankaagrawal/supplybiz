# T-224 Vendor Reports, Help and profile menu

Status: READY_FOR_VERIFY, 2026-12-27. Implementation covers the three supplied Vendor references.
Manual Android/visual review remains required before DONE.

Actual Flutter review: `build/t224-vendor-reports-help-profile/review.html`.
Captures use synthetic fixtures, actual shared navigation and project fonts;
they are review artifacts, not screenshot baselines.

Reports uses the reference wave heading, date panel, inline Details link,
calendar-decorated existing inputs, six primary metric cards and wide pending
balance. Exact integer-backed values, negative/large amounts, manual date entry,
range guards, business-date presets, refresh, plan locks, financial breakdowns,
advanced tables, pagination and CSV sharing/retry/expiry remain. CSV recovery
stays accessible even when the summary is unavailable. No PDF/Excel or new
reporting function was added.

Vendor Help uses the orange heading, actual topic tiles and existing topic menu,
grouped FAQ answers, contact card and paired legal actions. API topics and CMS
answers are unchanged. Loading, unavailable/offline/cache messages, retry,
pagination and disabled contacts remain. Q-30 phone/email/hours are unpublished;
no sample contacts/hours or new contact intents were introduced. Customer Help
retains its original frame and presentation. The existing Help route selects
Vendor styling from the active role; route paths/guards are unchanged.

The Vendor settings root has a business identity hero with actual photo or its
existing store fallback, full Vendor ID, profile details and original Edit action.
The role card opens the original role chooser. All original menu destinations,
KYC/bank workflow, additional settings, deletion and guarded logout remain.
Profile details contain the previous account/business information. Operational
More navigation, bottom tabs, Customer screens and branding remain unchanged.

Shared scoped presentation components adapt to normal mobile, narrow 200% text
and desktop widths. The role choices wrap at large text sizes. Buttons preserve
existing localized labels/guards; topic/menu targets remain at least 48dp.

35 focused checks pass: 26 existing regression checks and nine render/action
checks at 390px normal, 320px with 200% text and 1280px desktop. After final
metric typography refinement all nine render/action checks passed again.
Static analysis is clean, including the final helper/test check. Original 35
callbacks/validators and all non-build methods remain intact; scope hashes and
router-path comparison pass. No Customer page, API or client changes were made.

Evidence directory includes verified-tests.log, reference-final.log, analyze.log, analyze-final.log,
preservation.json and scope.json. AST inspection checks all original callbacks,
validators and non-build methods. Scope hashes cover existing mobile sources,
API sources and Dart clients, and compare router paths. No dependency, backend,
contract, schema, tunnel or APK changes belong to this task.
