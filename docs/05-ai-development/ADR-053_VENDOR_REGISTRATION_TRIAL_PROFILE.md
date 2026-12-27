# ADR-053 Vendor registration, 30-day trial and optional profile

Accepted 2026-12-26 by explicit approval of the proposal and implementation
instruction. Mobile-number and OTP screens/flows stay unchanged. Supersedes
ADR-052 only for new registrations' trial duration and onboarding gate; historical
assignments are not changed.

After authentication/role selection: one form collects owner name, business name,
enabled supply category, PIN code, address and city/area. Authenticated mobile is
read-only. Reuse PIN/location assistance and correction; keep coverage checks.
Atomically persist vendor/owner and one audited Basic grant for exactly 30 days
from database time. Same/different-key retries, edits and expiry cannot renew it.

Show real Vendor ID/trial validity, then optional shop photo/owner/bank profile.
Skip opens Dashboard; incomplete profiles have a completion card and resume across
sessions/devices. Bank data is independently encrypted/private, without creating
KYC approval/submission. Preserve the development encryption guard and production
KMS requirements. Profile completion and KYC approval are separate facts.

Registration permits Dashboard/business access under existing role, account,
suspension and plan limits. KYC is not needed for discovery/orders or paid-plan
continuation. Approved KYC gates the verified badge and settlement/payout
activation. No payment-movement provider/endpoints are introduced. Keep existing
KYC/manual review, paid-plan activation, expiry restrictions and retention. No new
pricing, automatic paid renewal or grace period.

Admin badges derive independently from persisted registration/mobile/profile/plan/
KYC facts: Registered, Mobile Verified, Profile Incomplete, Trial Active, KYC Pending,
KYC Submitted, KYC Approved, KYC Rejected, Subscription Active/Expired. Category-only
drafts are not registered. Keep secure uploads, privacy erasure and other screens.
