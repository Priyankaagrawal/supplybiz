-- T-211: preserve all existing ADMIN grants; registration is a separate audited source.
ALTER TABLE vendor_plan_assignments ALTER COLUMN granted_by_admin DROP NOT NULL;
ALTER TABLE vendor_plan_assignments ADD COLUMN grant_source VARCHAR(16) NOT NULL DEFAULT 'ADMIN';
ALTER TABLE vendor_plan_assignments ADD CONSTRAINT plan_grant_source_actor CHECK (
  (grant_source='ADMIN' AND granted_by_admin IS NOT NULL) OR
  (grant_source='REGISTRATION' AND granted_by_admin IS NULL)
);
CREATE UNIQUE INDEX vendor_registration_plan_once ON vendor_plan_assignments(vendor_id)
  WHERE grant_source='REGISTRATION';
