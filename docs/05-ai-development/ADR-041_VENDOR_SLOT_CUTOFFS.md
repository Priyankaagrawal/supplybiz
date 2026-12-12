# ADR-041 — Vendor-owned delivery-slot cutoffs

Accepted by explicit user choice, 12 December 2026; T-192.

Each Vendor can configure their own delivery slots and same-day order cutoffs in Vendor Settings. The approved example is 07:00–09:00 with cutoff 06:00, and 17:00–19:00 with cutoff 16:00, all IST. These are settings for the specified Vendor, not global defaults for other Vendors.

Add optional per-slot cutoff overrides. Empty overrides retain the legacy shared daily cutoff. Each override must reference a unique configured slot, use valid HH:mm and precede its slot's start. An old client omitting the new field preserves overrides for slots it retains; an explicit empty list selects shared-cutoff mode. Every enabled same-day slot requires either its own cutoff or the legacy shared fallback.

The server decides availability using its own IST clock. A slot closes exactly at its cutoff. Today is offered only if an eligible slot remains; customer and Vendor-on-behalf checkout show today's still-open slots. Future permitted dates retain their configured slots. Quote and order submission enforce the selected slot's cutoff independently of cached client options. Pauses, holidays, stock, coverage, linkage, roles and plan entitlements continue to apply.

This extends ADR-032's shared cutoff while retaining its historical behavior for legacy settings. Recurring-subscription start dates, 21:00 IST D-1 change/cancellation and 22:00 generation rules are unchanged. The new additive JSON column defaults to an empty list; existing Vendors and historical orders are not rewritten.

T-192 requires contract/client generation, owner isolation/version/replay and cutoff-boundary tests, Vendor Settings save/reload/pending-write recovery, date-sensitive checkout tests, Android build and runtime verification. Manual acceptance remains required before DONE.
