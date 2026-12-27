-- Additive only; no historical trial, registration or KYC state changes.
ALTER TABLE vendors ADD COLUMN profile_bank_enc TEXT,
  ADD COLUMN profile_bank_last4 VARCHAR(4);
