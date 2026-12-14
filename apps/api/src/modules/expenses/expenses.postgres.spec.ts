import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { generateKeyPairSync, randomUUID } from 'node:crypto';
import request from 'supertest';
import { configureHttpApp } from '../../bootstrap';
import { PrismaService } from '../../prisma/prisma.service';
import { PinoLogger } from '../../common/logging/pino.logger';
import { subjectSnapshot } from '../privacy/subject-snapshot';
import { SessionTokensService } from '../auth/session-tokens.service';
const url=process.env.NATIVE_TEST_DATABASE_URL,native=url?describe:describe.skip;
type Actor={id:string;token:string};
native('T-197 Customer expense native HTTP/PostgreSQL',()=>{
  const db=new PrismaService({datasources:{db:{url}}}),env={...process.env};
  let app:INestApplication,buyer:Actor,stranger:Actor,owner:Actor,categoryId:string,vendorId:string,customerId:string,subscriptionId:string,day:string,month:string,serial=0;
  async function actor(role:'CUSTOMER'|'VENDOR'):Promise<Actor>{
    const u=await db.users.create({data:{mobile:`+919${String(Date.now()%10000000).padStart(7,'0')}${String(++serial).padStart(2,'0')}`,name:'Synthetic expense actor',active_role:role,roles:{create:{role}}}});
    const s=await db.sessions.create({data:{user_id:u.id,family_id:randomUUID(),refresh_token_hash:'synthetic-unused',expires_at:new Date(Date.now()+86400000)}});
    return {id:u.id,token:app.get(SessionTokensService).issue(u.id,s.id,[])};
  }
  const get=(query='',who=buyer)=>request(app.getHttpServer()).get(`/api/v1/customer/expenses${query}`).set('Authorization',`Bearer ${who.token}`);
  const input=(amountPaise='500')=>({amountPaise,date:day,category:'Transport',note:'Synthetic expense note'});
  const post=(body:object,who=buyer,key=randomUUID())=>request(app.getHttpServer()).post('/api/v1/customer/expenses').set('Authorization',`Bearer ${who.token}`).set('Idempotency-Key',key).send(body);
  const patch=(id:string,body:object,who=buyer,key=randomUUID())=>request(app.getHttpServer()).patch(`/api/v1/customer/expenses/${id}`).set('Authorization',`Bearer ${who.token}`).set('Idempotency-Key',key).send(body);
  const del=(id:string,version:number,who=buyer,key=randomUUID())=>request(app.getHttpServer()).delete(`/api/v1/customer/expenses/${id}`).set('Authorization',`Bearer ${who.token}`).set('Idempotency-Key',key).send({version});
  async function order(status:string,amount:number,sub=false,date=day){return db.orders.create({data:{order_no:`EXP-${randomUUID()}`,vendor_id:vendorId,vendor_customer_id:customerId,source:sub?'SUBSCRIPTION':'APP',subscription_id:sub?subscriptionId:null,status,delivery_date:new Date(`${date}T00:00:00Z`),time_slot:'AM',address_snapshot:{},subtotal_paise:amount,delivery_charge_paise:0,total_paise:amount,payment_mode:'POD_CASH',payment_status:'UNPAID',created_at:new Date(Date.now()-60000),completed_at:status==='DELIVERED'?new Date():null}});}
  beforeAll(async()=>{
    const target=new URL(url!);if(target.pathname!=='/supplybiz_phase2_audit_20261209_test'||!['localhost','127.0.0.1'].includes(target.hostname))throw Error('Isolated audit DB required');
    Object.assign(process.env,{NODE_ENV:'test',DATABASE_URL:url,OTP_DELIVERY_MODE:'disabled',RATE_LIMIT_MAX_REQUESTS:'10000',AUTH_SIGNING_PRIVATE_KEY:generateKeyPairSync('ed25519').privateKey.export({type:'pkcs8',format:'pem'}).toString()});
    const {AppModule}=await import('../../app.module');const module=await Test.createTestingModule({imports:[AppModule]}).overrideProvider(PinoLogger).useValue({log:jest.fn(),warn:jest.fn(),error:jest.fn()}).compile();
    app=module.createNestApplication();configureHttpApp(app);await app.init();
    const [clock]=await db.$queryRaw<{day:string}[]>`SELECT (clock_timestamp() AT TIME ZONE 'Asia/Kolkata')::date::text AS day`;day=clock!.day;month=day.slice(0,7);
    categoryId=(await db.categories.create({data:{code:`EXP-${randomUUID()}`,name_en:'Synthetic expense supply',name_hi:'',type:'SUPPLY',product_types:['MILK']}})).id;
  });
  beforeEach(async()=>{
    buyer=await actor('CUSTOMER');stranger=await actor('CUSTOMER');owner=await actor('VENDOR');
    vendorId=(await db.vendors.create({data:{user_id:owner.id,category_id:categoryId,business_name:'Synthetic expense vendor'}})).id;
    customerId=(await db.vendor_customers.create({data:{vendor_id:vendorId,user_id:buyer.id,name:'Synthetic expense buyer',mobile:'+919000000000'}})).id;
    const product=await db.products.create({data:{vendor_id:vendorId,name:'Synthetic milk',product_type:'MILK',milk_type:'COW',unit_value:1,unit_type:'L',selling_price_paise:1000,stock_qty:10}});
    subscriptionId=(await db.subscriptions.create({data:{vendor_id:vendorId,vendor_customer_id:customerId,product_id:product.id,start_date:new Date(`${day}T00:00:00Z`),address_snapshot:{},payment_method:'CASH',created_by:'CUSTOMER',creator_user_id:buyer.id}})).id;
  });
  afterAll(async()=>{if(categoryId)await db.categories.update({where:{id:categoryId},data:{status:'HIDDEN'}});await app?.close();await db.$disconnect();for(const key of Object.keys(process.env))if(!(key in env))delete process.env[key];Object.assign(process.env,env);});
  it('counts delivered snapshots once, separates subscription/upcoming and excludes failed/cancelled/rejected and other months',async()=>{
    await order('DELIVERED',1000,false,`${month}-01`);const sub=await order('DELIVERED',1800,true);await order('NEW',3000);await order('CANCELLED',9999);await order('REJECTED',8888);await order('FAILED',7777);
    const previous=new Date(new Date(`${month}-01T00:00:00Z`).getTime()-86400000).toISOString().slice(0,10);await order('DELIVERED',5555,false,previous);
    await post(input()).expect(201);
    const result=await get(`?month=${month}&limit=1`).expect(200);
    expect(result.headers['cache-control']).toBe('no-store');expect(result.body.total).toBe(3);expect(result.body.items).toHaveLength(1);
    expect(result.body.summary).toEqual({totalPaise:'3300',orderPaise:'1000',subscriptionPaise:'1800',manualPaise:'500',upcomingPaise:'3000',upcomingCount:1});
    const rows=await get(`?month=${month}&source=SUBSCRIPTION`).expect(200);expect(rows.body.items).toHaveLength(1);expect(rows.body.items[0]).toMatchObject({id:sub.id,orderId:sub.id,source:'SUBSCRIPTION',upcoming:false,version:null});
    const next=await get(`?month=${month}&view=UPCOMING`).expect(200);expect(next.body.total).toBe(1);expect(next.body.items[0].amountPaise).toBe('3000');expect(next.body.summary.totalPaise).toBe('3300');
    expect(await db.payments.count({where:{vendor_id:vendorId}})).toBe(0);expect(await db.ledger_entries.count({where:{vendor_id:vendorId}})).toBe(0);
  });
  it('persists exact manual amounts, atomically replays concurrent create and detects changed bodies',async()=>{
    const key=randomUUID(),body=input('9007199254740993');const [a,b]=await Promise.all([post(body,buyer,key).expect(201),post(body,buyer,key).expect(201)]);
    expect(a.body).toEqual(b.body);expect(await db.customer_expenses.count({where:{user_id:buyer.id}})).toBe(1);
    expect((await get(`?month=${month}`).expect(200)).body.summary.totalPaise).toBe('9007199254740993');
    await post({...body,note:'Synthetic changed'},buyer,key).expect(422);
    const replay=await db.khata_requests.findMany({where:{user_id:buyer.id}});expect(JSON.stringify(replay)).not.toContain(body.note);
  });
  it('enforces ownership/current roles and leaves automatic rows read-only',async()=>{
    const id=(await post(input()).expect(201)).body.id;const appOrder=await order('DELIVERED',1000);
    expect((await get('',stranger).expect(200)).body.total).toBe(0);
    await patch(id,{...input(),version:1},stranger).expect(404);await del(id,1,stranger).expect(404);
    await get('',owner).expect(403);await post(input(),owner).expect(403);
    await patch(appOrder.id,{...input(),version:1}).expect(404);await del(appOrder.id,1).expect(404);
    await request(app.getHttpServer()).get('/api/v1/customer/expenses').expect(401);
    await db.users.update({where:{id:buyer.id},data:{active_role:'VENDOR'}});await get().expect(403);
  });
  it('edits and deletes with versions, stale edits fail, permanent retries survive deletion',async()=>{
    const key=randomUUID(),body=input();const created=(await post(body,buyer,key).expect(201)).body;
    const edit={...input('700'),category:'Groceries',note:'Synthetic updated',version:1};
    await patch(created.id,edit).expect(200);await patch(created.id,edit).expect(409);
    expect((await get('?source=MANUAL').expect(200)).body.items[0]).toMatchObject({category:'Groceries',amountPaise:'700',version:2});
    const deletionKey=randomUUID();const first=await del(created.id,2,buyer,deletionKey).expect(200);const replay=await del(created.id,2,buyer,deletionKey).expect(200);expect(replay.body).toEqual(first.body);
    expect((await get().expect(200)).body.summary.manualPaise).toBe('0');expect((await post(body,buyer,key).expect(201)).body).toEqual(created);
    expect((await db.customer_expenses.findUniqueOrThrow({where:{id:created.id}})).note).toBe('');
  });
  it('includes only owned external expense financial fields in the privacy export',async()=>{
    const id=(await post(input()).expect(201)).body.id;
    const exported=await db.$transaction(tx=>subjectSnapshot(tx,buyer.id,new Date()));
    expect(exported.customerExpenses).toHaveLength(1);
    expect(exported.customerExpenses[0]).toMatchObject({id,amount_paise:500n,version:1});
    expect(JSON.stringify(exported.customerExpenses,(_,value)=>typeof value==='bigint'?String(value):value)).not.toContain('Synthetic expense note');
    const other=await db.$transaction(tx=>subjectSnapshot(tx,stranger.id,new Date()));
    expect(other.customerExpenses).toEqual([]);
  });
  it('rejects malformed dates, amount overflow, empty category, invalid filters and untrusted fields without writes',async()=>{
    for(const body of [{...input(),amountPaise:'0'},{...input(),amountPaise:'12.3'},{...input(),amountPaise:'9223372036854775808'},{...input(),date:'2026-02-30'},{...input(),category:'  '},{...input(),userId:stranger.id},{...input(),source:'ORDER'}])await post(body).expect(400);
    await get('?month=2026-13').expect(400);await get('?source=OTHER').expect(400);await get('?view=ALL').expect(400);await get('?limit=0').expect(400);
    expect(await db.customer_expenses.count({where:{user_id:buyer.id}})).toBe(0);
  });
});
