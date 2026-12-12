-- Additive: an empty list preserves each Vendor's legacy shared daily cutoff.
ALTER TABLE "vendor_settings" ADD COLUMN "slot_cutoffs" JSONB NOT NULL DEFAULT '[]';
