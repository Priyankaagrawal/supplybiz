import { INestApplication, ServiceUnavailableException } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { generateKeyPairSync, randomBytes, randomUUID } from 'node:crypto';
import { readdir } from 'node:fs/promises';
import { homedir } from 'node:os';
import { join } from 'node:path';
import request from 'supertest';
import sharp from 'sharp';
import { Prisma } from '@prisma/client';
import { configureHttpApp } from '../../bootstrap';
import { PrismaService } from '../../prisma/prisma.service';
import { PinoLogger } from '../../common/logging/pino.logger';
import { LocalStorageService } from '../../storage/local-storage.service';
import { SessionTokensService } from '../auth/session-tokens.service';
import { digest } from '../admin-auth/admin-crypto';
import { defaultBanner, defaultBannerPath } from './banner-defaults';
import { CategoryBannerList } from './category-banners.dto';

const url=process.env.ADMIN_TEST_DATABASE_URL,native=url?describe:describe.skip;
jest.setTimeout(30000); // Real Windows private-file/ACL checks run for every upload.
native('T-227 category dashboard banners',()=>{
 const db=new PrismaService({datasources:{db:{url}}}),env={...process.env};
 const uploadRoot=join(homedir(),'.local','share','supplybiz',`banner-test-${randomUUID()}`);
 const admins:string[]=[],users:string[]=[];
 let app:INestApplication,categoryDb:PrismaService,cat:string,foreign:string,vendorId:string,
  original:Prisma.JsonValue|null=null,ops:{id:string;token:string},support:{id:string;token:string},finance:{id:string;token:string},owner:string,buyer:string,other:string,png:Buffer;
 async function admin(role:string){const row=await db.admin_users.create({data:{email:`banner-${randomUUID()}@example.invalid`,password_hash:'synthetic-unused',role}});admins.push(row.id);const token=randomBytes(32).toString('base64url');await db.admin_sessions.create({data:{admin_id:row.id,token_hash:digest(token),csrf_hash:digest('synthetic'),expires_at:new Date(Date.now()+3600000)}});return{id:row.id,token};}
 async function actor(role:'VENDOR'|'CUSTOMER',category?:string){const row=await db.users.create({data:{mobile:`synthetic-banner-${randomUUID()}`,active_role:role,roles:{create:{role}}}});users.push(row.id);if(category){const v=await db.vendors.create({data:{user_id:row.id,category_id:category}});if(category===cat)vendorId=v.id;}const session=await db.sessions.create({data:{user_id:row.id,family_id:randomUUID(),refresh_token_hash:'synthetic-unused',expires_at:new Date(Date.now()+86400000)}});return app.get(SessionTokensService).issue(row.id,session.id,[]);}
 const adminList=(id=cat,token=ops.token)=>request(app.getHttpServer()).get(`/api/v1/admin/categories/${id}/banners`).set('Authorization',`Bearer ${token}`);
 const vendorList=(token=owner,query='')=>request(app.getHttpServer()).get(`/api/v1/vendor/dashboard/banners${query}`).set('Authorization',`Bearer ${token}`);
 function upload(key=randomUUID(),data=png,token=ops.token,csrf='synthetic',filename='banner.png',mime='image/png'){
  return request(app.getHttpServer()).post(`/api/v1/admin/categories/${cat}/banners/PROMOTION?altText=Sample%20banner`).set('Authorization',`Bearer ${token}`).set('X-CSRF-Token',csrf).set('Idempotency-Key',key).field('purpose','CATEGORY_BANNER').attach('file',data,{filename,contentType:mime});
 }
 function update(body:{active:boolean;useDefault:boolean;altText:string},key=randomUUID(),slot='PROMOTION'){
  return request(app.getHttpServer()).put(`/api/v1/admin/categories/${cat}/banners/${slot}`).set('Authorization',`Bearer ${ops.token}`).set('X-CSRF-Token','synthetic').set('Idempotency-Key',key).send(body);
 }
 beforeAll(async()=>{
  const target=new URL(url!);if(!target.pathname.endsWith('_test')||target.pathname==='/supplybiz_test'||!['localhost','127.0.0.1'].includes(target.hostname))throw new Error('Separate local test database required');
  Object.assign(process.env,{NODE_ENV:'test',DATABASE_URL:url,UPLOAD_ROOT:uploadRoot,RATE_LIMIT_MAX_REQUESTS:'10000',OTP_DELIVERY_MODE:'disabled',AUTH_SIGNING_PRIVATE_KEY:generateKeyPairSync('ed25519').privateKey.export({type:'pkcs8',format:'pem'}).toString()});
  const {AppModule}=await import('../../app.module');
  const module=await Test.createTestingModule({imports:[AppModule]}).overrideProvider(PinoLogger).useValue({log:jest.fn(),error:jest.fn(),warn:jest.fn()}).compile();categoryDb=module.select(AppModule).get(PrismaService,{strict:true});
  app=module.createNestApplication();configureHttpApp(app);await app.init();
  let row=await db.categories.findUnique({where:{code:'MILK'}});if(row)original=row.dashboard_banners;else row=await db.categories.create({data:{code:'MILK',name_en:'Milk',name_hi:'',type:'SUPPLY',product_types:['MILK']}});cat=row.id;
  await db.categories.update({where:{id:cat},data:{dashboard_banners:{}}});
  foreign=(await db.categories.create({data:{code:`BANNER_${randomBytes(6).toString('hex').toUpperCase()}`,name_en:'Synthetic other category',name_hi:'',type:'SUPPLY'}})).id;
  ops=await admin('OPS');support=await admin('SUPPORT');finance=await admin('FINANCE');
  owner=await actor('VENDOR',cat);buyer=await actor('CUSTOMER');other=await actor('VENDOR',foreign);
  png=await sharp({create:{width:1200,height:450,channels:3,background:'#ffeecc'}}).png().toBuffer();
 },60000);
 afterEach(()=>jest.restoreAllMocks());
 afterAll(async()=>{
  if(cat)await db.categories.update({where:{id:cat},data:{dashboard_banners:original as Prisma.InputJsonValue??{}}});
  await db.admin_sessions.deleteMany({where:{admin_id:{in:admins}}});await db.admin_users.updateMany({where:{id:{in:admins}},data:{status:'DISABLED'}});
  await db.users.updateMany({where:{id:{in:users}},data:{status:'BLOCKED'}});
  await app?.close();await db.$disconnect();for(const name of Object.keys(process.env))if(!(name in env))delete process.env[name];Object.assign(process.env,env);
 });
 it('retains valid approved defaults for every enabled category and both image regions',async()=>{
  for(const code of ['MILK','DAIRY_PRODUCTS','WATER_CANS','TIFFIN','LAUNDRY'])for(const slot of ['WELCOME','PROMOTION'] as const){
   const image=await defaultBanner(code,code,slot);expect(image?.source).toBe('DEFAULT');expect(image?.revision).toMatch(/^[a-f0-9]{64}$/);
   const file=await sharp(defaultBannerPath(code)!).metadata();expect(file.width).toBe(image!.width);expect(file.height).toBe(image!.height);
   expect(image!.crop.x+image!.crop.width).toBeLessThanOrEqual(image!.width);expect(image!.crop.y+image!.crop.height).toBeLessThanOrEqual(image!.height);
  }
  const result=await vendorList().expect(200);expect(result.body.categoryId).toBe(cat);expect(result.body.banners).toHaveLength(2);expect(result.body.banners[0].image.source).toBe('DEFAULT');
 });
 it('requires proper roles, CSRF and owner category; ignores foreign-category targeting',async()=>{
  await request(app.getHttpServer()).get('/api/v1/vendor/dashboard/banners').expect(401);await vendorList(buyer).expect(403);
  await adminList(cat,support.token).expect(403);await adminList(cat,finance.token).expect(403);
  await upload(randomUUID(),png,support.token).expect(403);await upload(randomUUID(),png,ops.token,'wrong').expect(403);
  const own=await vendorList(owner,`?categoryId=${foreign}`).expect(200);expect(own.body.categoryId).toBe(cat);
  const otherResult=await vendorList(other).expect(200);expect(otherResult.body.categoryId).toBe(foreign);expect(otherResult.body.banners.every((b:{image:unknown})=>b.image===null)).toBe(true);
  await db.vendors.update({where:{id:vendorId},data:{is_suspended:true}});await vendorList().expect(403);await db.vendors.update({where:{id:vendorId},data:{is_suspended:false}});
  await update({active:true,useDefault:false,altText:'Sample'},randomUUID(),'BAD').expect(400);
 });
 it('uploads, audits and serves a category-scoped image; same-key retry writes once',async()=>{
  const key=randomUUID(),before=await db.audit_logs.count({where:{entity_id:cat,action:'CATEGORY_BANNER_UPLOAD'}});
  const first=await upload(key).expect(200),data=first.body as CategoryBannerList,image=data.banners.find(b=>b.slot==='PROMOTION')!.image!;
  expect(image).toMatchObject({source:'UPLOAD',width:1200,height:450,altText:'Sample banner',crop:{x:0,y:0,width:1200,height:450}});
  const files=await readdir(join(uploadRoot,'banners'));const again=await upload(key).expect(200);expect(again.body).toEqual(first.body);expect(await readdir(join(uploadRoot,'banners'))).toEqual(files);
  expect(await db.audit_logs.count({where:{entity_id:cat,action:'CATEGORY_BANNER_UPLOAD'}})).toBe(before+1);
  const content=await request(app.getHttpServer()).get(`/api/v1/vendor/dashboard/banners/PROMOTION/content?revision=${image.revision}`).set('Authorization',`Bearer ${owner}`).expect(200);
  expect(content.headers['content-type']).toContain('image/png');expect(Buffer.isBuffer(content.body)).toBe(true);expect((await sharp(content.body as Buffer).metadata()).width).toBe(1200);
  await request(app.getHttpServer()).get(`/api/v1/vendor/dashboard/banners/PROMOTION/content?revision=${image.revision}`).set('Authorization',`Bearer ${other}`).expect(404);
  const changed=await sharp({create:{width:1200,height:450,channels:3,background:'#ff8800'}}).png().toBuffer();await upload(key,changed).expect(422);
  expect((await adminList().expect(200)).body).toEqual(first.body);
 });
 it('disables content and restores the approved default without changing other category metadata',async()=>{
  const foreignBefore=await db.categories.findUniqueOrThrow({where:{id:foreign}});
  await update({active:false,useDefault:false,altText:'Hidden sample'}).expect(200);
  const off=(await vendorList().expect(200)).body as CategoryBannerList;expect(off.banners.find(b=>b.slot==='PROMOTION')).toMatchObject({active:false,image:null});
  await request(app.getHttpServer()).get('/api/v1/vendor/dashboard/banners/PROMOTION/content').set('Authorization',`Bearer ${owner}`).expect(404);
  expect((await adminList().expect(200)).body.banners[1].image.source).toBe('UPLOAD');
  const reset=await update({active:true,useDefault:true,altText:'Reset'}).expect(200);expect(reset.body.banners[1].image.source).toBe('DEFAULT');
  expect(reset.body.banners[1].image.altText).toContain('Fresh Milk');expect(await db.categories.findUniqueOrThrow({where:{id:foreign}})).toEqual(foreignBefore);
 });
 it('rejects malformed/oversized/non-image uploads and keeps the current default',async()=>{
  const before=(await adminList().expect(200)).body;
  for(const [bytes,name,mime] of [[Buffer.from('<svg/>'),'test.svg','image/svg+xml'],[Buffer.from('<html>bad</html>'),'bad.png','image/png'],[Buffer.from('%PDF-1.7'),'bad.pdf','application/pdf']] as const)await upload(randomUUID(),bytes,ops.token,'synthetic',name,mime).expect(400);
  await upload(randomUUID(),Buffer.alloc(5*1024*1024+1)).expect(413);expect((await adminList().expect(200)).body).toEqual(before);
 });
 it('rolls back configuration and cleans the unpublished file if audit persistence fails',async()=>{
  const before=(await adminList().expect(200)).body,files=await readdir(join(uploadRoot,'banners'));
  const transaction=categoryDb.$transaction.bind(categoryDb);
  const spy=jest.spyOn(categoryDb,'$transaction').mockImplementation((async(callback:(tx:unknown)=>Promise<unknown>)=>transaction(async tx=>callback(new Proxy(tx,{get(target,key){return key==='audit_logs'?{...tx.audit_logs,create:async()=>{throw new Error('Synthetic audit unavailable');}}:Reflect.get(target,key);}})))) as typeof categoryDb.$transaction);
  try{await upload().expect(503);}finally{spy.mockRestore();}
  expect((await adminList().expect(200)).body).toEqual(before);expect(await readdir(join(uploadRoot,'banners'))).toEqual(files);
  const storage=jest.spyOn(app.get(LocalStorageService),'check').mockRejectedValueOnce(new ServiceUnavailableException());await upload().expect(503);storage.mockRestore();
 });
});
