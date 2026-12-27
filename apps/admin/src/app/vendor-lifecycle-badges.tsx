import { AdminBadge } from './admin-ui';

const labels: Record<string, string> = {
  REGISTERED: 'Registered', MOBILE_VERIFIED: 'Mobile Verified',
  PROFILE_INCOMPLETE: 'Profile Incomplete', TRIAL_ACTIVE: 'Trial Active',
  KYC_PENDING: 'KYC Pending', KYC_SUBMITTED: 'KYC Submitted',
  KYC_APPROVED: 'KYC Approved', KYC_REJECTED: 'KYC Rejected',
  SUBSCRIPTION_ACTIVE: 'Subscription Active', SUBSCRIPTION_EXPIRED: 'Subscription Expired',
};
export function VendorLifecycleBadges({ statuses }: { statuses?: string[] }) {
  if (!statuses?.length) return null;
  return <div aria-label="Vendor onboarding and plan statuses" className="flex flex-wrap gap-2 py-2">
    {statuses.map(status => <AdminBadge key={status} good={['REGISTERED', 'MOBILE_VERIFIED', 'TRIAL_ACTIVE', 'SUBSCRIPTION_ACTIVE', 'KYC_APPROVED'].includes(status)}>{labels[status] ?? status}</AdminBadge>)}
  </div>;
}
