CREATE TABLE "customer_expenses" (
  "id" UUID NOT NULL,
  "user_id" UUID NOT NULL,
  "amount_paise" BIGINT NOT NULL CHECK ("amount_paise" > 0),
  "expense_date" DATE NOT NULL,
  "category" VARCHAR(60) NOT NULL CHECK (length(trim("category")) > 0),
  "note" VARCHAR(500) NOT NULL DEFAULT '',
  "version" INTEGER NOT NULL DEFAULT 1 CHECK ("version" > 0),
  "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "deleted_at" TIMESTAMPTZ(6),
  CONSTRAINT "customer_expenses_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "customer_expenses_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE INDEX "customer_expenses_user_id_expense_date_id_idx" ON "customer_expenses"("user_id", "expense_date", "id");
