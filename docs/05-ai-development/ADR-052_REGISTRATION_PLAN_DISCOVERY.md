# ADR-052 Registration Basic plan and discovery verification

Accepted scope, 2026-12-22. Authority: explicit user request for a default Basic
plan for one month after registration and Customer discovery of registered same-
city vendors without KYC, with Verified/Unverified badges. Supersedes the manual-
only/no-default parts of ADR-029 and KYC discovery gate of RULE-13/ADR-031.

Assign once when business registration first persists a complete business
profile (category-only drafts have no listing). Use transaction/database time
and one calendar month in IST, clamping month ends. Distinct SYSTEM registration
audit and grant source; never impersonate an admin or fabricate payment/revenue.
Reuse Basic features/cap, expiry/reminders, normal admin replacement/extension.
Replay, repeated registration, edits, expiry and role changes do not renew the
default or replace an existing assignment. No automatic backfill or bulk writes
to existing vendors.

KYC status stays factual and manually reviewed; discovery status is represented
by canonical VERIFIED/UNVERIFIED badges in the existing badges array. Account
blocking, suspension, enabled supply categories and plan entitlement integrity
remain enforced. User confirmed unverified vendors may receive orders. Same-city vendors outside
coverage remain visible with a bottom warning; Order and Subscription actions
are disabled there. Server coverage checks still reject quote/order/subscription
writes outside radius AND supported pincodes. KYC is informational for discovery,
orders and subscriptions; Basic feature restrictions remain (subscriptions need
a tier supporting that feature). Existing account/role/suspension/category locks,
prices, stock policies and delivery validations remain. No renewal after expiry
or automatic changes to existing vendors. Selected city is trimmed/case-insensitive;
without a city filter legacy service-area browsing remains. Detail/media calls
carry the selected city so outside-area listings can be opened safely.
