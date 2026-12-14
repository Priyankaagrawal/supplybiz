-- T-194: preserve all legacy rows; empty revision items retain product_id/qty.
CREATE TABLE "subscription_revision_items" (
  "subscription_id" UUID NOT NULL,
  "version" INTEGER NOT NULL,
  "product_id" UUID NOT NULL,
  "qty" INTEGER NOT NULL CHECK ("qty" > 0),
  CONSTRAINT "subscription_revision_items_pkey" PRIMARY KEY ("subscription_id", "version", "product_id"),
  CONSTRAINT "subscription_revision_items_revision_fkey" FOREIGN KEY ("subscription_id", "version") REFERENCES "subscription_revisions"("subscription_id", "version") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "subscription_revision_items_product_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE INDEX "subscription_revision_items_product_id_idx" ON "subscription_revision_items"("product_id");
ALTER TABLE "product_subscription_links" DROP CONSTRAINT "product_subscription_links_pkey";
ALTER TABLE "product_subscription_links" ADD CONSTRAINT "product_subscription_links_pkey" PRIMARY KEY ("subscription_id", "product_id");
