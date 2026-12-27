# T-220 Earnings & Expenses card action icons

Status: READY_FOR_VERIFY, 2026-12-25. The user approved the displayed icon preview.

Manual entry cards now place orange outlined Edit and red outlined Delete icons
beside their title/amount, removing the bottom action row. Each icon retains its
localized tooltip/accessibility label, 48dp target and original canWrite guard.
Narrow/200% layouts stack title and exact amount on the left; both actions stay
together at the right. Large amounts remain horizontally accessible. Original
earning/expense badges, dates, sources and notes remain. Order/subscription cards
retain their existing read-only order link, without manual edit/delete controls.

The controller, edit form, confirmations, validation, routes, APIs, amounts and
mutation bodies remain unchanged. Original 19 callback expressions and all
non-build business methods match the pre-change source. Of 984 protected source
and asset files, only the intended Expenses page changed; controller byte-identical.
The existing edit test now locates the same action by its localized icon tooltip.

14 focused checks pass: eight existing expense behavior cases, five real layout
captures (320/390/1280px normal text, 320/840px at 200%), and one delete-icon flow
case confirming cancel does not write and confirmation uses the original delete.
Existing earning-edit toggle/save and order-link tests pass. Targets are >=48dp,
icons share the right header row, obsolete text action buttons are absent, and
rendering issues no writes. Analysis clean. Synthetic fixtures only.

Review: `build/t220-expense-card-icons/review.html`; evidence: tests.log,
analysis.log, preservation.json and scope.json in the same folder.
No APK build, backend, runtime, tunnel or data changes. Manual Android/visual PASS
pending; do not mark DONE until the user confirms.

Requested APK 2032 (2026-12-26) now contains these changes with a fresh verified
Cloudflare URL. API/worker/data retained. Build/source-stability/ZIP/UI/assets/URL/
manifest/signature/update/16KB and runtime checks pass; no manual Android PASS.
Handoff: `build/testing-20261226-icons-v2032/README.md`.
