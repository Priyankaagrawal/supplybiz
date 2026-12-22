# ADR-049 — City search, compact actions and consistent role navigation

Accepted 2026-12-21 by explicit user request. Applies to Customer/Vendor mobile UI.

Default vendor discovery/search to the selected Customer delivery location's city.
Provide editable city and name/product search. Add an optional case-insensitive,
trimmed city filter and match city in free-text search. Preserve verified/active
vendor, plan, category and radius/pincode eligibility; changing a city does not
make a vendor deliverable outside their configured service area. Bind cursors to
the city filter. Details, products and favorites retain their existing auth rules.

Customer bottom navigation becomes Home, Khatabook, Expenses, Services, Profile.
Retain Orders and subscription routes, including legacy links, with Orders
accessible through Home/menu. Expenses gains its own navigation branch. Vendor
navigation and menu reuse the same visual components with role-specific actions.

Make shared buttons visually smaller through content-sized width, tighter visual
padding, reduced icon sizes and shadows while retaining at least 48dp tap targets
and large-text reflow. Keep form/transaction primary actions prominent. Review
action groups individually; use identifiable underlined text links for secondary
navigation/view/history actions, retaining busy, permission and retry behavior.
Do not automatically convert actions by their count. Keep colors/business rules.

No new dependency or data migration. Additive discovery API contract and generated
clients; no authentication, billing, delivery or ledger changes. Manual review and
Android verification remain required before DONE.
