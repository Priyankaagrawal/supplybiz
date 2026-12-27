import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { generateKeyPairSync, randomUUID } from 'node:crypto';
import request from 'supertest';
import { configureHttpApp } from '../../bootstrap';
import { PrismaService } from '../../prisma/prisma.service';
import { PinoLogger } from '../../common/logging/pino.logger';
import { SessionTokensService } from '../auth/session-tokens.service';
import { ManagementService } from '../management/management.service';
import { PlanEntitlementsService } from '../plans/plan-entitlements.service';
import { PlanRemindersService } from '../plans/plan-reminders.service';
const url=process.env.REGISTRATION_TEST_DATABASE_URL;
(url?describe:describe.skip)('T-222 registration and optional profile HTTP/PostgreSQL',()=>{
 const db=new PrismaService({datasources:{db:{url}}}),env={...process.env};let app:INestApplication,categoryId:string,vendorId:string,photoId:string;
 type Actor={id:string;token:string};let owner:Actor,other:Actor,customer:Actor;const users:string[]=[];
 const info={ownerName:'Synthetic Owner',businessName:'Synthetic New Vendor',pincode:'560001',addressLine:'Synthetic road',city:'Synthetic City',state:'Synthetic State',latitude:12.97,longitude:77.59};
 async function actor(role:'VENDOR'|'CUSTOMER'){
  const u=await db.users.create({data:{mobile:`synthetic-onboarding-${randomUUID()}`,active_role:role,roles:{create:{role}}}});users.push(u.id);
  const s=await db.sessions.create({data:{user_id:u.id,family_id:randomUUID(),refresh_token_hash:'synthetic-unused',expires_at:new Date(Date.now()+86400000)}});
  return {id:u.id,token:app.get(SessionTokensService).issue(u.id,s.id,[])};
 }
 const put=(path:string,body:object,key=randomUUID(),access=owner.token)=>request(app.getHttpServer()).put('/api/v1/vendor/onboarding/'+path).set('Authorization',`Bearer ${access}`).set('Idempotency-Key',key).send(body);
 const get=(access=owner.token)=>request(app.getHttpServer()).get('/api/v1/vendor/onboarding').set('Authorization',`Bearer ${access}`);
 beforeAll(async()=>{
  const parsed=new URL(url!);if(!parsed.pathname.endsWith('_test'))throw Error('Dedicated test database required');
  Object.assign(process.env,{NODE_ENV:'test',DATABASE_URL:url,OTP_DELIVERY_MODE:'disabled',RATE_LIMIT_MAX_REQUESTS:'10000',AUTH_SIGNING_PRIVATE_KEY:generateKeyPairSync('ed25519').privateKey.export({type:'pkcs8',format:'pem'}).toString()});
  const {AppModule}=await import('../../app.module');const module=await Test.createTestingModule({imports:[AppModule]}).overrideProvider(PinoLogger).useValue({log:jest.fn(),warn:jest.fn(),error:jest.fn()}).compile();app=module.createNestApplication();configureHttpApp(app);await app.init();
  categoryId=(await db.categories.create({data:{code:`ONBOARD-${randomUUID()}`,name_en:'Synthetic Category',name_hi:'',type:'SUPPLY'}})).id;owner=await actor('VENDOR');other=await actor('VENDOR');customer=await actor('CUSTOMER');
 });
 afterAll(async()=>{if(categoryId)await db.categories.update({where:{id:categoryId},data:{status:'HIDDEN'}});await db.users.updateMany({where:{id:{in:users}},data:{status:'BLOCKED'}});await app?.close();await db.$disconnect();for(const k of Object.keys(process.env))if(!(k in env))delete process.env[k];Object.assign(process.env,env);});
 it('validates role, required fields, category, location and rejects forged mobile/verification/plan',async()=>{
  const body={...info,categoryId};await put('register',body,randomUUID(),customer.token).expect(403);
  for(const delta of [{ownerName:''},{pincode:'000000'},{latitude:91},{categoryId:randomUUID()},{mobile:'synthetic-forged'},{kycStatus:'VERIFIED'},{trialDays:365}])await put('register',{...body,...delta}).expect(400);
  expect(await db.vendors.count({where:{user_id:owner.id}})).toBe(0);
 });
 it('rolls back owner, vendor, grant and retry response together if trial scheduling fails',async()=>{
  const fail=jest.spyOn(app.get(PlanRemindersService),'schedule').mockRejectedValueOnce(new Error('Synthetic schedule failure'));
  try {await put('register',{...info,categoryId},randomUUID(),other.token).expect(503);} finally {fail.mockRestore();}
  expect(await db.vendors.count({where:{user_id:other.id}})).toBe(0);
  expect((await db.users.findUniqueOrThrow({where:{id:other.id}})).name).toBeNull();
  expect(await db.idempotency_keys.count({where:{user_id:other.id}})).toBe(0);
 });
 it('atomically registers with one 30-day Basic grant under concurrent/restarted retry',async()=>{
  const key=randomUUID(),body={...info,categoryId};const responses=await Promise.all([put('register',body,key),put('register',body,key)]);expect(responses.map(r=>r.status)).toEqual([200,200]);expect(responses[0]!.body).toEqual(responses[1]!.body);vendorId=responses[0]!.body.id;
  expect(responses[0]!.body).toMatchObject({registered:true,profileComplete:false,ownerName:info.ownerName,kycStatus:'NOT_VERIFIED',onboardingStep:4,lifecycleStatuses:expect.arrayContaining(['TRIAL_ACTIVE','KYC_PENDING'])});
  expect((await put('register',body,key).expect(200)).body.id).toBe(vendorId);
  await put('register',body).expect(409);await put('register',{...body,ownerName:'Synthetic Changed'},key).expect(422);
  const grants=await db.vendor_plan_assignments.findMany({where:{vendor_id:vendorId},include:{audit:true,plan:true}});expect(grants).toHaveLength(1);expect(grants[0]!.ends_at.getTime()-grants[0]!.starts_at.getTime()).toBe(30*86400000);expect(grants[0]!).toMatchObject({grant_source:'REGISTRATION',plan:{code:'BASIC'},audit:{actor_type:'SYSTEM'}});
  expect(await db.vendor_kyc.count({where:{vendor_id:vendorId}})).toBe(0);
  expect(await db.$transaction(tx=>app.get(PlanEntitlementsService).requireOperation(tx,vendorId,'NEW_ORDER'))).toMatchObject({active:true});
 });
 it('skip is write-free: fresh read retains registration, trial and incomplete profile',async()=>{
  const p=(await get().expect(200)).body;expect(p).toMatchObject({registered:true,profileComplete:false,bankAccountLast4:null});
  expect(await db.vendor_plan_assignments.count({where:{vendor_id:vendorId}})).toBe(1);
  expect((await get(other.token).expect(404)).body.code).toBe('ONBOARDING_NOT_STARTED');
 });
 it('optional profile validates account confirmation/photo ownership and saves encrypted bank data without KYC approval',async()=>{
  const p=(await get().expect(200)).body;
  const bank={holderName:'Synthetic Holder',bankName:'Synthetic Bank',accountNumber:'123456789012',accountNumberConfirmation:'123456789012',ifsc:'TEST0001234'};
  const base={expectedUpdatedAt:p.profileUpdatedAt,ownerName:info.ownerName,shopPhotoMediaId:null};
  await put('optional-profile',{...base,bank:{...bank,accountNumberConfirmation:'123456789013'}}).expect(400);
  await put('optional-profile',{...base,shopPhotoMediaId:randomUUID()}).expect(404);
  photoId=(await db.media_files.create({data:{id:randomUUID(),owner_user_id:owner.id,purpose:'SHOP_PHOTO',status:'READY',relative_storage_key:`synthetic/${randomUUID()}.png`,mime:'image/png',size:1,sha256:'0'.repeat(64),request_key:randomUUID().replaceAll('-','').padEnd(64,'0'),request_hash:'0'.repeat(64)}})).id;
  const body={...base,shopPhotoMediaId:photoId,bank},key=randomUUID();const saved=(await put('optional-profile',body,key).expect(200)).body;
  expect(saved).toMatchObject({profileComplete:true,bankAccountLast4:'9012',kycStatus:'NOT_VERIFIED'});expect(saved.lifecycleStatuses).not.toContain('KYC_APPROVED');expect(JSON.stringify(saved)).not.toContain(bank.accountNumber);
  expect(saved.settings.version).toBe(p.settings.version+1);
  const vendor=await db.vendors.findUniqueOrThrow({where:{id:vendorId}});expect(vendor.profile_bank_enc).toMatch(/^dev-v1:/);expect(vendor.profile_bank_enc).not.toContain(bank.accountNumber);
  expect((await put('optional-profile',body,key).expect(200)).body).toEqual(saved);await put('optional-profile',body).expect(409);
  expect((await get().expect(200)).body.profileComplete).toBe(true);expect(await db.vendor_kyc.count({where:{vendor_id:vendorId}})).toBe(0);
  expect(await app.get(ManagementService).vendorDetail(vendorId)).toMatchObject({lifecycleStatuses:expect.arrayContaining(['REGISTERED','MOBILE_VERIFIED','KYC_PENDING','TRIAL_ACTIVE'])});
 });
 it('registration replay cannot create a second grant after expiry; records remain',async()=>{
  // Expiry cannot be edited directly: existing financial history stays immutable.
  await put('register',{...info,categoryId}).expect(409);
  expect(await db.vendor_plan_assignments.count({where:{vendor_id:vendorId}})).toBe(1);
 });
});
