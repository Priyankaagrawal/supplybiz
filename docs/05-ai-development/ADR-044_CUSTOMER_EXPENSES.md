# ADR-044 - Customer expenses, delivered purchases and external entries

Status: Accepted by explicit user request and clarification, 2026-12-14.

The user requests an Expenses screen in the Customer panel, correcting the earlier
Admin reference. They chose delivered orders (including subscription deliveries)
as expenses, upcoming orders separately, and outside-expense CRUD with amount,
date, category and note.

This narrowly extends SR-01/Q-21: add a Customer spending view, not the previously
deferred full Money module, wallet, bank/UPI import, budgets, income tracking,
payment initiation, bill payment or financial insights. Customer bottom tabs stay.

Delivered order snapshots are read once from owned orders; subscription expense
classification derives from subscription_id/source. A subscription plan's estimate
is never added separately. Costs are grouped by server delivery date and calendar
month in IST. These are purchase costs, not claimed/confirmed payment totals.
Upcoming is a separate list of existing nonterminal scheduled orders from the
server business date onward; no forecasts for ungenerated subscription dates.

External entries use a private customer_expenses table, positive integer paise,
calendar date, category and note, optimistic versions, soft deletion and permanent
actor-scoped idempotency via the existing request mechanism. They never change
orders, payments, vendor Khata or personal lending balances. App rows are read-only.
Server aggregates include all matching rows, independently of list pagination.
Access is owned/current Customer role only; no Vendor/Admin browsing is added.

Include the new records in the explicit subject-export projection (free text stays
excluded, matching current export policy) and erase them during account erasure.
No new dependency, APK, active-DB migration or live deployment is authorized merely
by this screen request; source/migration plus isolated validation are required.
