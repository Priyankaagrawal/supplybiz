-- Additive category presentation configuration. Existing categories use approved defaults.
ALTER TABLE "categories" ADD COLUMN "dashboard_banners" JSONB NOT NULL DEFAULT '{}';
