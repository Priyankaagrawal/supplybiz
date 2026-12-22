ALTER TABLE "customer_expenses"
ADD COLUMN "kind" VARCHAR(7) NOT NULL DEFAULT 'EXPENSE',
ADD CONSTRAINT "customer_expenses_kind_check" CHECK ("kind" IN ('EXPENSE', 'EARNING'));
