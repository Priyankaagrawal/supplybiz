import { vendorLifecycle } from './vendor-lifecycle';
const row={business_name:'Synthetic',shop_photo_media_id:null,profile_bank_enc:null,kyc_status:'NOT_VERIFIED',user:{name:'Synthetic'}};
const now=new Date('2026-12-26T00:00:00Z'),plan={starts_at:new Date('2026-12-25T00:00:00Z'),ends_at:new Date('2027-01-24T00:00:00Z'),grant_source:'REGISTRATION'};
describe('T-222 independent lifecycle',()=>{
 it('registration, incomplete profile, trial and pending KYC coexist',()=>expect(vendorLifecycle(row,plan,now).lifecycleStatuses).toEqual(['REGISTERED','MOBILE_VERIFIED','PROFILE_INCOMPLETE','KYC_PENDING','TRIAL_ACTIVE']));
 it('profile completion does not approve KYC',()=>expect(vendorLifecycle({...row,shop_photo_media_id:'synthetic-photo',profile_bank_enc:'encrypted'},plan,now)).toMatchObject({profileComplete:true,lifecycleStatuses:expect.arrayContaining(['KYC_PENDING'])}));
 it.each([['MANUAL_REVIEW','KYC_SUBMITTED'],['VERIFIED','KYC_APPROVED'],['REJECTED','KYC_REJECTED']])('%s maps to %s',(kyc_status,status)=>expect(vendorLifecycle({...row,kyc_status},plan,now).lifecycleStatuses).toContain(status));
 it('expired trial is not active and paid renewal needs no KYC approval',()=>{
  expect(vendorLifecycle(row,{...plan,ends_at:now},now).lifecycleStatuses).toContain('SUBSCRIPTION_EXPIRED');
  expect(vendorLifecycle(row,{...plan,grant_source:'ADMIN'},now).lifecycleStatuses).toEqual(expect.arrayContaining(['SUBSCRIPTION_ACTIVE','KYC_PENDING']));
 });
 it('category drafts are not registered',()=>expect(vendorLifecycle({...row,business_name:null},null,now).lifecycleStatuses).not.toContain('REGISTERED'));
});
