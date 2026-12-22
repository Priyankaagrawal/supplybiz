# ADR-048: Reusable compact single-choice filter menus

Accepted by explicit user screenshot/request, 2026-12-15. Replace wrapping
single-choice filter chip groups with shared menu controls showing the current
selection. Expenses combines View and Source in one filter bar (normally one
48dp row) rather than three chip rows. All choices/counts stay available in the
menus. Apply the same component to wrapping list filters in Notifications,
Deliveries, Sales catalog and Help. Do not change form choices, multi-select
weekdays, existing navigation tabs or already-horizontal status strips.
Keep current colors, controller selection/loading/query callbacks, role scope,
counts and refresh logic. Controls and menu options remain >=48dp, full localized
labels wrap without ellipsis at narrow/200% text, with accessible group/selection
semantics. No backend, schema, navigation or APK change in this source task.
