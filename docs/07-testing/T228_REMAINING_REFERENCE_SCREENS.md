# T-228 — Approved remaining-screen designs

Date: 2026-12-29. Status: READY_FOR_VERIFY; manual Android and visual PASS pending.

The user's visual review identified differences in this initial implementation.
The corrected layout and current evidence supersede this gallery/handoff:
[T-228 preview fidelity correction](T228_PREVIEW_FIDELITY_CORRECTION.md).

The user approved implementing all screens in
`build/design-previews-20261229/review.html`. This applies the approved visual
language to 27 audited views and the additional subscription approval state.
Existing fields and operational explanations remain where required by the
current workflow, even when absent from a simplified design concept.

## Coverage

| Area | Implemented views |
|---|---|
| Vendor deliveries | Deliveries, delivery sync queue |
| Vendor subscriptions | List/tab, detail, approval, create/edit, delivery limits/settings |
| Vendor operations | Add order for customer, availability/holidays, plans, service area |
| Vendor account | More, KYC, business details, delivery settings |
| Customer | Search, choose location, addresses, address editor, Help |
| Shared | Account settings, profile, edit profile, role/security settings, notifications, About, legal document, deletion |

Shared reference frames, grouped cards, labelled fields, identity rows, compact
icon actions and keyboard-aware action footers reuse existing components and
artwork. Icon actions retain tooltips/semantics and 48dp targets. Scoped theme
options leave existing callers' defaults intact. Mobile number/OTP and loading
branches retain their original presentation; role/security settings use the
approved visual treatment.

## Preservation evidence

- Existing controllers (32), API/Admin/generated-client files (903), routing
  files (8) and assets (26) match the pre-implementation snapshot.
- AST comparisons retain original callback expressions and non-presentation
  operations, including local save/data functions. Existing routes, payloads,
  validators, confirmations, secure KYC, idempotency and financial calculations
  remain in their original handlers.
- Product Save behavior remains covered. Subscription editing retains whole-pack
  quantities, configured slots, server cutoff notices and existing review/save
  behavior. Deletion retains acknowledgment, OTP and final confirmation.
- No new endpoint, dependency, schema change or database operation is introduced.
  English ARB additions were generated through `gen-l10n`.

Machine-readable evidence: `build/t228-remaining-designs/scope.json` and
`build/t228-remaining-designs/preservation.json`. The snapshot is task-local and
preserves earlier T-224–T-227 work.

## Checks

- 255 focused Flutter tests passed. This includes 84 actual render checks:
  28 views at 390dp/100% text, 320dp/200% text and 768dp/100% text.
- Focused existing action coverage includes addresses, subscription approval and
  management, order review, availability, plans, service area, settings, Help,
  notifications, auth/logout, deletion, dashboard and products.
- New component checks cover scoped/default styling, existing callbacks and
  disabled behavior, full-width footer actions and Save visibility above the
  keyboard.
- Flutter analysis of `lib` and reference tests passes with no issues.
- Screenshots are current render artifacts, not regenerated golden baselines.

Logs: `build/t228-remaining-designs/final-tests.log`, `analyze-final.log` and
`l10n-final.log`. Actual-screen comparison gallery:
`build/t228-remaining-designs/review.html`; its role filters, image loading and
mobile overflow are checked separately.

## Android handoff

APK 2040: `build/testing-20261229-remaining-ui-v2040/README.md`.
ARM64 development/debug update; existing authorized Cloudflare API retained.
Packaging evidence records package/version, update certificate, ZIP/ABI,
bundled current UI/assets/URL, source stability and 16KB alignment. Runtime
evidence checks local/public readiness, unauthenticated access restrictions and
the subscription worker heartbeat.

Manual verification remains required: compare real-device screens with the
gallery, exercise navigation and scrolling on the target handset, submit a
representative existing form, and confirm icon tooltips/actions and footer
behavior with the keyboard open. No handset installation, visual acceptance,
store publication or production deployment is claimed.
