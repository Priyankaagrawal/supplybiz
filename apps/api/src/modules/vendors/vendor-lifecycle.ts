/** ADR-053: independent factual lifecycle labels; never an authorization grant. */
export function vendorLifecycle(row: {business_name:string|null;shop_photo_media_id:string|null;profile_bank_enc:string|null;kyc_status:string;user:{name:string|null}},
  plan?: {grant_source:string;starts_at:Date;ends_at:Date}|null, now=new Date()) {
  const registered=!!row.business_name;
  const profileComplete=registered&&!!row.user.name&&!!row.shop_photo_media_id&&
    (!!row.profile_bank_enc||['VERIFIED','REJECTED','MANUAL_REVIEW','PENDING'].includes(row.kyc_status));
  const statuses=registered?['REGISTERED','MOBILE_VERIFIED',...(!profileComplete?['PROFILE_INCOMPLETE']:[])]:[];
  statuses.push(row.kyc_status==='VERIFIED'?'KYC_APPROVED':row.kyc_status==='REJECTED'?'KYC_REJECTED':row.kyc_status==='MANUAL_REVIEW'?'KYC_SUBMITTED':'KYC_PENDING');
  if(plan&&plan.starts_at<=now)statuses.push(plan.ends_at<=now?'SUBSCRIPTION_EXPIRED':plan.grant_source==='REGISTRATION'?'TRIAL_ACTIVE':'SUBSCRIPTION_ACTIVE');
  return {registered,profileComplete,lifecycleStatuses:statuses};
}
