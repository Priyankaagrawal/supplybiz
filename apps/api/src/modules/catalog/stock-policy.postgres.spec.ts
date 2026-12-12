import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { plan_code } from '@prisma/client';
import { generateKeyPairSync, randomUUID } from 'node:crypto';
import request from 'supertest';
import { configureHttpApp } from '../../bootstrap';
import { PinoLogger } from '../../common/logging/pino.logger';
import { PrismaService } from '../../prisma/prisma.service';
import { SessionTokensService } from '../auth/session-tokens.service';
import { assignPlanFixture } from '../../../test/fixtures/plans';
import { homeClock } from '../home/home.service';

const url = process.env.NATIVE_TEST_DATABASE_URL;
const native = url ? describe : describe.skip;
native('T-187 ADR-039 real four-tier order/POS/stock/ledger policy', () => {
  const db = new PrismaService({ datasources: { db: { url } } }), original = { ...process.env };
  let app: INestApplication, categoryId: string, serial = 0;
  async function actor(role: 'VENDOR' | 'CUSTOMER') {
    const user = await db.users.create({ data: { mobile: `+919${String(Date.now()%10000000).padStart(7,'0')}${String(++serial).padStart(2,'0')}`,
      active_role: role, roles: { create: { role } } } });
    const session = await db.sessions.create({ data: { user_id: user.id, family_id: randomUUID(),
      refresh_token_hash: 'synthetic-unused', expires_at: new Date(Date.now() + 86400000) } });
    return { id: user.id, token: app.get(SessionTokensService).issue(user.id, session.id, []) };
  }
  const post = (path: string, token: string, body: object, key: string = randomUUID()) =>
    request(app.getHttpServer()).post(`/api/v1/${path}`).set('Authorization', `Bearer ${token}`)
      .set('Idempotency-Key', key).send(body);
  const get = (path: string, token: string) => request(app.getHttpServer()).get(`/api/v1/${path}`)
    .set('Authorization', `Bearer ${token}`);
  beforeAll(async () => {
    const target = new URL(url!);
    if (!target.pathname.endsWith('_test') || !['localhost', '127.0.0.1', '[::1]'].includes(target.hostname)) {
      throw new Error('Dedicated local test database required');
    }
    Object.assign(process.env, { NODE_ENV: 'test', DATABASE_URL: url, OTP_DELIVERY_MODE: 'disabled',
      FCM_ENABLED: 'false', RATE_LIMIT_MAX_REQUESTS: '10000',
      AUTH_SIGNING_PRIVATE_KEY: generateKeyPairSync('ed25519').privateKey.export({ type: 'pkcs8', format: 'pem' }).toString() });
    await db.$connect();
    const { AppModule } = await import('../../app.module');
    const module = await Test.createTestingModule({ imports: [AppModule] }).overrideProvider(PinoLogger)
      .useValue({ log: jest.fn(), warn: jest.fn(), error: jest.fn() }).compile();
    app = module.createNestApplication(); configureHttpApp(app); await app.init();
    categoryId = (await db.categories.create({ data: { code: `STOCK-POLICY-${randomUUID()}`,
      name_en: 'Synthetic stock policy', name_hi: '', type: 'SUPPLY', product_types: ['MILK'] } })).id;
  });
  afterAll(async () => {
    if (categoryId) await db.categories.update({ where: { id: categoryId }, data: { status: 'HIDDEN' } });
    await app?.close(); await db.$disconnect();
    for (const key of Object.keys(process.env)) if (!(key in original)) delete process.env[key];
    Object.assign(process.env, original);
  });
  it.each<plan_code>(['BASIC', 'STANDARD', 'BUSINESS', 'PREMIUM'])('%s fulfils real orders and POS with the correct inventory policy', async code => {
    const tracked = code === 'BUSINESS' || code === 'PREMIUM';
    const owner = await actor('VENDOR'), buyer = await actor('CUSTOMER'), stranger = await actor('CUSTOMER');
    const vendor = await db.vendors.create({ data: { user_id: owner.id, category_id: categoryId,
      business_name: 'Synthetic inventory policy shop', kyc_status: 'VERIFIED', latitude: 12.97, longitude: 77.59,
      settings: { create: { service_radius_km: 3, time_slots: ['AM'] } } } });
    await db.$transaction(tx => assignPlanFixture(tx, vendor.id, code));
    const input = { name: 'Synthetic stock policy milk', productType: 'MILK', milkType: 'COW', unitValue: 1,
      unitType: 'L', sellingPricePaise: 100, stockQty: tracked ? 5 : 0 };
    if (!tracked) {
      await post('vendor/products', owner.token, { ...input, stockQty: 5 }).expect(403);
    }
    const product = (await post('vendor/products', owner.token, input).expect(201)).body;
    expect(product.stockTracked).toBe(tracked);
    if (!tracked) await post(`vendor/products/${product.id}/stock-adjustments`, owner.token,
      { delta: 5, reason: 'Synthetic forbidden lower-tier stock' }).expect(403);
    const address = (await post('customer/addresses', buyer.token, { label: 'Synthetic', line1: 'Synthetic address', line2: 'Synthetic street',
      city: 'Synthetic', state: 'Synthetic', pincode: '560001', latitude: 12.97, longitude: 77.59, isDefault: true }).expect(201)).body;
    const catalog = (await get(`customer/vendors/${vendor.id}/products?lat=12.97&lng=77.59&pincode=560001`, buyer.token).expect(200)).body;
    expect(catalog.items[0]).toMatchObject({ id: product.id, stockTracked: tracked, stockQty: tracked ? 5 : 0 });
    const clock = await db.$transaction(tx => homeClock(tx));
    const day = new Date(new Date(`${clock.day}T00:00:00Z`).getTime() + 86400000).toISOString().slice(0, 10);
    const body = { vendorId: vendor.id, addressId: address.id, deliveryDate: day, timeSlot: 'AM',
      paymentMode: 'POD_CASH', items: [{ productId: product.id, qty: 2 }], expectedTotalPaise: '200' };
    const order = (await post('customer/orders', buyer.token, body).expect(201)).body;
    await get(`customer/orders/${order.id}`, stranger.token).expect(404);
    await post(`vendor/orders/${order.id}/transitions`, owner.token, { version: 1, to: 'ACCEPTED' }).expect(201);
    await post(`vendor/orders/${order.id}/transitions`, owner.token, { version: 2, to: 'OUT_FOR_DELIVERY' }).expect(201);
    const key = randomUUID();
    const delivery = { version: 3, to: 'DELIVERED', payment: { collected: false } };
    await post(`vendor/orders/${order.id}/transitions`, owner.token, delivery, key).expect(201);
    await post(`vendor/orders/${order.id}/transitions`, owner.token, delivery, key).expect(201);
    expect((await db.products.findUniqueOrThrow({ where: { id: product.id } })).stock_qty).toBe(tracked ? 3 : 0);
    expect(await db.stock_movements.count({ where: { product_id: product.id, reason: 'ORDER' } })).toBe(tracked ? 1 : 0);
    const entries = await db.ledger_entries.findMany({ where: { vendor_id: vendor.id, ref_id: order.id } });
    expect(entries).toHaveLength(1); expect(entries[0]!.amount_paise).toBe(200n);
    const customerId=(await db.orders.findUniqueOrThrow({where:{id:order.id}})).vendor_customer_id;
    const activity=()=>get(`vendor/customers/${customerId}/activity`,owner.token);
    expect((await activity().expect(200)).body).toMatchObject({ordersTotal:1,purchaseTotalPaise:'200',duePaise:'200',paymentsTotal:0,subscriptionsTotal:0});
    await get(`vendor/customers/${customerId}/activity`,buyer.token).expect(403);
    const foreignOwner=await actor('VENDOR');
    await db.vendors.create({data:{user_id:foreignOwner.id,category_id:categoryId}});
    await get(`vendor/customers/${customerId}/activity`,foreignOwner.token).expect(404);
    await get(`vendor/customers/${customerId}/activity?ordersOffset=-1`,owner.token).expect(400);
    await get(`vendor/customers/${customerId}/activity?vendorId=${vendor.id}`,owner.token).expect(400);
    const saleKey = randomUUID(), sale = { items: [{ productId: product.id, qty: 1 }], paidPaise: '100', paymentMethod: 'CASH' };
    await post('vendor/sales', owner.token, sale, saleKey).expect(201);
    await post('vendor/sales', owner.token, sale, saleKey).expect(201);
    expect((await db.products.findUniqueOrThrow({ where: { id: product.id } })).stock_qty).toBe(tracked ? 2 : 0);
    expect(await db.stock_movements.count({ where: { product_id: product.id, reason: 'SALE' } })).toBe(tracked ? 1 : 0);
    await post('vendor/sales',owner.token,{...sale,vendorCustomerId:customerId}).expect(201);
    expect((await activity().expect(200)).body).toMatchObject({ordersTotal:1,purchaseTotalPaise:'300',duePaise:'200',paymentsTotal:1,
      payments:[{source:'POS',amountPaise:'100',method:'CASH'}]});
    expect((await db.products.findUniqueOrThrow({where:{id:product.id}})).stock_qty).toBe(tracked?1:0);
    const shipping={label:'Synthetic delivery',line1:'Synthetic address',line2:'Synthetic street',city:'Synthetic',state:'Synthetic',pincode:'560001',latitude:12.97,longitude:77.59};
    const onBehalf={vendorCustomerId:customerId,address:shipping,deliveryDate:day,timeSlot:'AM',paymentMode:'POD_CASH',items:[{productId:product.id,qty:1}]};
    await post('vendor/orders/checkout-options',buyer.token,{vendorCustomerId:customerId,address:shipping}).expect(403);
    await post('vendor/orders/checkout-options',owner.token,{vendorCustomerId:customerId}).expect(400);
    await post('vendor/orders/checkout-options',foreignOwner.token,{vendorCustomerId:customerId,address:shipping}).expect(404);
    expect((await post('vendor/orders/checkout-options',owner.token,{vendorCustomerId:customerId,address:shipping}).expect(200)).body.availableDates).toContain(day);
    const quote=(await post('vendor/orders/quote',owner.token,onBehalf).expect(200)).body;
    expect(quote.totalPaise).toBe('100');
    await post('vendor/orders/quote',owner.token,{...onBehalf,vendorId:vendor.id}).expect(400);
    await post('vendor/orders/quote',owner.token,{...onBehalf,address:{...shipping,id:address.id}}).expect(400);
    await post('vendor/orders',owner.token,{...onBehalf,expectedTotalPaise:'99'}).expect(409);
    const behalfKey=randomUUID(),placed={...onBehalf,expectedTotalPaise:quote.totalPaise};
    const responses=await Promise.all([post('vendor/orders',owner.token,placed,behalfKey),post('vendor/orders',owner.token,placed,behalfKey)]);
    expect(responses.map(r=>r.status)).toEqual([201,201]);expect(responses[0]!.body).toEqual(responses[1]!.body);
    const behalf=responses[0]!.body;
    expect((await get(`customer/orders/${behalf.id}`,buyer.token).expect(200)).body.customerName).toBeDefined();
    await get(`customer/orders/${behalf.id}`,stranger.token).expect(404);
    expect(await db.audit_logs.count({where:{action:'ORDER_PLACED_ON_BEHALF',entity_id:behalf.id,actor_id:owner.id}})).toBe(1);
    expect((await db.users.findUniqueOrThrow({where:{id:owner.id}})).active_role).toBe('VENDOR');
    await post('vendor/orders',owner.token,{...placed,items:[{productId:product.id,qty:2}]},behalfKey).expect(422);
    // An offline record never exposes order history solely from a matching mobile.
    const offline=(await post('vendor/customers',owner.token,{name:'Synthetic offline buyer',mobile:(await db.users.findUniqueOrThrow({where:{id:stranger.id}})).mobile,address:'Synthetic address'}).expect(201)).body;
    const offlineOrder=(await post('vendor/orders',owner.token,{...placed,vendorCustomerId:offline.id}).expect(201)).body;
    await get(`customer/orders/${offlineOrder.id}`,stranger.token).expect(404);
    await post(`customer/link-requests/${offline.id}/accept`,stranger.token,{}).expect(201);
    await get(`customer/orders/${offlineOrder.id}`,stranger.token).expect(200);
    await get(`customer/orders/${offlineOrder.id}`,buyer.token).expect(404);
    if(code==='BASIC') {
      await db.orders.createMany({data:Array.from({length:20},()=>({order_no:`ACT-${randomUUID().slice(0,8)}`,vendor_id:vendor.id,
        vendor_customer_id:customerId,source:'APP',status:'CANCELLED',delivery_date:new Date(day),time_slot:'AM',address_snapshot:{synthetic:true},
        subtotal_paise:0n,total_paise:0n,delivery_charge_paise:0n,payment_mode:'POD_CASH',payment_status:'UNPAID'}))});
      const first=(await activity().expect(200)).body;
      expect(first.ordersTotal).toBe(22);expect(first.orders).toHaveLength(20);expect(first.ordersHasMore).toBe(true);
      const second=(await get(`vendor/customers/${customerId}/activity?ordersOffset=20`,owner.token).expect(200)).body;
      expect(second.orders).toHaveLength(2);expect(second.ordersHasMore).toBe(false);
      expect([...first.orders,...second.orders].map((o:{id:string})=>o.id).filter((id:string,index:number,list:string[])=>list.indexOf(id)===index)).toHaveLength(22);
      expect(second.purchaseTotalPaise).toBe('300');expect(second.duePaise).toBe('200');
    }
    await post('customer/orders', buyer.token, { ...body, items: [{ productId: product.id, qty: 3 }], expectedTotalPaise: '300' }).expect(tracked ? 422 : 201);
  });
});
