# ADR-046: Customer earnings and expenses on one screen

Accepted by explicit user request, 2026-12-15. Extend ADR-044 only to manually
recorded earnings, an Earning/Expense entry toggle, per-card type labels and monthly
Earnings, Expenses and Balance. Balance means recorded earnings minus delivered
app/subscription costs and manual expenses for the selected calendar month, not
wallet funds, payment settlement or a carried opening balance. Upcoming orders
remain separate and excluded. No automated income import or money movement.

Add kind=EXPENSE|EARNING to private external entries, default EXPENSE for existing
rows and legacy inputs. Preserve ownership, positive exact paise, month/date rules,
versions, durable idempotency, edit/delete and privacy erasure/export. App purchase
rows always have EXPENSE kind and remain read-only. Expense totals and dashboard
spending exclude earnings. Include earningPaise and signed balancePaise in monthly
summaries independent of source/type pagination. Legacy list clients default to
expense rows; the combined screen explicitly requests kind=ALL. A legacy PATCH
without kind preserves the stored type. No active DB migration or new APK is part
of this source request; validate the additive migration in the isolated audit DB.
