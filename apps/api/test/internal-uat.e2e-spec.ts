// T-178 / TC-080, TC-087, TC-095, TC-245, TC-500.
// Native HTTP/DB rehearsal; direct session/KYC/plan fixtures are not user acceptance.
import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { generateKeyPairSync, randomBytes, randomInt, randomUUID } from 'node:crypto';
import { rm } from 'node:fs/promises';
import { homedir } from 'node:os';
import { join } from 'node:path';
import request from 'supertest';
import { configureHttpApp } from '../src/bootstrap';
import { PinoLogger } from '../src/common/logging/pino.logger';
import { PrismaService } from '../src/prisma/prisma.service';
import { SessionTokensService } from '../src/modules/auth/session-tokens.service';
import { LedgerService } from '../src/modules/ledger/ledger.service';
import { homeClock } from '../src/modules/home/home.service';
import { assignPlanFixture } from './fixtures/plans';

type Actor = { id: string; token: string };
describe('T-178 internal synthetic order-to-settlement rehearsal', () => {
  it('reloads both roles, replays delivery/claim and reconciles stock, Khata and reports', async () => {
    const target = process.env.UAT_TEST_DATABASE_URL;
    if (!target) throw new Error('Set UAT_TEST_DATABASE_URL to a migrated local _test database');
    const parsed = new URL(target);
    if (!['postgres:', 'postgresql:'].includes(parsed.protocol) || !parsed.pathname.endsWith('_test') ||
        !['localhost', '127.0.0.1', '[::1]'].includes(parsed.hostname) || parsed.search || parsed.hash) {
      throw new Error('UAT requires a dedicated loopback _test database without URL overrides');
    }
    const original = { ...process.env };
    const root = join(homedir(), 'SupplyBizT178', randomUUID());
    const db = new PrismaService({ datasources: { db: { url: target } } });
    let app: INestApplication | undefined;
    let categoryId: string | undefined;
    const sessions: string[] = [];
    try {
      Object.assign(process.env, { NODE_ENV: 'test', DATABASE_URL: target, UPLOAD_ROOT: root,
        OTP_DELIVERY_MODE: 'disabled', FCM_ENABLED: 'false', HEALTHCHECK_STRICT: 'true',
        FIELD_ENCRYPTION_KEY: randomBytes(32).toString('hex'), ADMIN_TOTP_KEY: randomBytes(32).toString('hex'),
        AUTH_SIGNING_PRIVATE_KEY: generateKeyPairSync('ed25519').privateKey.export({ type: 'pkcs8', format: 'pem' }).toString() });
      await db.$connect();
      const [schema] = await db.$queryRaw<{ ready: boolean }[]>`
        SELECT to_regclass('public.ledger_entries') IS NOT NULL AS ready`;
      if (!schema?.ready) throw new Error('UAT_DATABASE_NOT_READY: apply current migrations and restricted ledger grants on a dedicated local _test database');
      const { AppModule } = await import('../src/app.module');
      const module = await Test.createTestingModule({ imports: [AppModule] })
        .overrideProvider(PinoLogger).useValue({ log() {}, warn() {}, error() {} }).compile();
      app = module.createNestApplication(); configureHttpApp(app); await app.init();
      await app.get(LedgerService).assertPrivileges(db);
      const server = app.getHttpServer();
      await request(server).get('/api/v1/health/ready').expect(200);
      const actor = async (role: 'VENDOR' | 'CUSTOMER'): Promise<Actor> => {
        const user = await db.users.create({ data: { mobile: `+919${String(randomInt(1000000000)).padStart(9, '0')}`,
          name: 'Synthetic UAT actor', active_role: role, roles: { create: { role } } } });
        const session = await db.sessions.create({ data: { user_id: user.id, family_id: randomUUID(),
          refresh_token_hash: 'synthetic-unused', expires_at: new Date(Date.now() + 3600000) } });
        sessions.push(session.id);
        return { id: user.id, token: app!.get(SessionTokensService).issue(user.id, session.id, []) };
      };
      const owner = await actor('VENDOR'), buyer = await actor('CUSTOMER'), stranger = await actor('CUSTOMER');
      const get = (path: string, who = owner) => request(server).get(`/api/v1/${path}`)
        .set('Authorization', `Bearer ${who.token}`);
      const post = (path: string, body: object, who = owner, key = randomUUID()) => request(server)
        .post(`/api/v1/${path}`).set('Authorization', `Bearer ${who.token}`).set('Idempotency-Key', key).send(body);
      categoryId = (await db.categories.create({ data: { code: `UAT-${randomUUID()}`, name_en: 'Synthetic UAT',
        name_hi: '', type: 'SUPPLY', product_types: ['MILK'] } })).id;
      const vendorId = (await db.vendors.create({ data: { user_id: owner.id, category_id: categoryId,
        business_name: 'Synthetic UAT shop', kyc_status: 'VERIFIED', latitude: 12.97, longitude: 77.59,
        settings: { create: { service_radius_km: 3, time_slots: ['07:00-08:00'], delivery_charge_paise: 500 } } } })).id;
      await db.$transaction(tx => assignPlanFixture(tx, vendorId, 'BUSINESS'));
      const productId = (await db.products.create({ data: { vendor_id: vendorId, name: 'Synthetic UAT milk',
        product_type: 'MILK', milk_type: 'COW', unit_value: 1, unit_type: 'L', selling_price_paise: 12345, stock_qty: 12 } })).id;
      const addressId = (await db.addresses.create({ data: { user_id: buyer.id, label: 'Synthetic', line1: 'Synthetic house', line2: 'Synthetic street',
        city: 'Synthetic city', state: 'Synthetic state', pincode: '560001', latitude: 12.97, longitude: 77.59 } })).id;
      const today = (await db.$transaction(tx => homeClock(tx))).day;
      const deliveryDate = new Date(Date.parse(today) + 86400000).toISOString().slice(0, 10);
      const body = { vendorId, addressId, deliveryDate, timeSlot: '07:00-08:00', paymentMode: 'POD_CASH',
        items: [{ productId, qty: 2 }], expectedTotalPaise: '25190' };
      const orderKey = randomUUID();
      const placed = (await post('customer/orders', body, buyer, orderKey).expect(201)).body;
      expect((await post('customer/orders', body, buyer, orderKey).expect(201)).body).toEqual(placed);
      const orderId: string = placed.id;
      await get(`customer/orders/${orderId}`, stranger).expect(404);
      await post(`vendor/orders/${orderId}/transitions`, { to: 'ACCEPTED', version: 1 }, buyer).expect(403);
      await post(`vendor/orders/${orderId}/transitions`, { to: 'ACCEPTED', version: 1 }).expect(201);
      await post(`vendor/orders/${orderId}/transitions`, { to: 'OUT_FOR_DELIVERY', version: 2 }).expect(201);
      const deliveryKey = randomUUID(), delivery = { to: 'DELIVERED', version: 3, payment: { collected: false } };
      for (let i = 0; i < 2; i++) await post(`vendor/orders/${orderId}/transitions`, delivery, owner, deliveryKey).expect(201);
      for (const [path, who] of [[`customer/orders/${orderId}`, buyer], [`vendor/orders/${orderId}`, owner]] as const) {
        expect((await get(path, who).expect(200)).body).toMatchObject({ status: 'DELIVERED', totalPaise: '25190' });
      }
      const order = await db.orders.findUniqueOrThrow({ where: { id: orderId } });
      const customerId = order.vendor_customer_id;
      const customerEntries = `customer/khata/vendors/${vendorId}/entries`;
      expect((await get(customerEntries, buyer).expect(200)).body.duePaise).toBe('25190');
      const claimKey = randomUUID(), claimBody = { vendorCustomerId: customerId, amountPaise: '25190', method: 'CASH' };
      const claim = (await post(`customer/khata/vendors/${vendorId}/claims`, claimBody, buyer, claimKey).expect(201)).body;
      expect((await post(`customer/khata/vendors/${vendorId}/claims`, claimBody, buyer, claimKey).expect(201)).body).toEqual(claim);
      expect((await get(customerEntries, buyer).expect(200)).body.duePaise).toBe('25190');
      expect((await get(`vendor/customers/${customerId}/activity`).expect(200)).body.paymentsTotal).toBe(0);
      await post(`vendor/payment-claims/${claim.id}/confirm`, { version: 1 }, buyer).expect(403);
      const confirmKey = randomUUID();
      for (let i = 0; i < 2; i++) await post(`vendor/payment-claims/${claim.id}/confirm`, { version: 1 }, owner, confirmKey).expect(201);
      for (const [path, who] of [[customerEntries, buyer], [`vendor/khata/${customerId}/entries`, owner]] as const) {
        expect((await get(path, who).expect(200)).body.duePaise).toBe('0');
      }
      expect((await get('vendor/reports/summary').expect(200)).body).toMatchObject({ totalSalesPaise: '25190',
        productSalesPaise: '24690', deliveryChargesPaise: '500', totalEarningsPaise: '25190', pendingPaymentsPaise: '0' });
      expect((await get(`vendor/customers/${customerId}/activity`).expect(200)).body).toMatchObject({purchaseTotalPaise:'25190',duePaise:'0',paymentsTotal:1,
        payments:[{source:'CLAIM',amountPaise:'25190'}]});
      expect((await db.products.findUniqueOrThrow({ where: { id: productId } })).stock_qty).toBe(10);
      expect(await db.stock_movements.count({ where: { ref_id: orderId, reason: 'ORDER' } })).toBe(1);
      expect(await db.ledger_entries.count({ where: { vendor_id: vendorId, type: 'DEBIT' } })).toBe(1);
      expect(await db.ledger_entries.count({ where: { vendor_id: vendorId, type: 'CREDIT' } })).toBe(1);
      expect(await db.order_status_events.count({ where: { order_id: orderId, status: 'DELIVERED' } })).toBe(1);
    } finally {
      try {
        if (categoryId) await db.categories.update({ where: { id: categoryId }, data: { status: 'HIDDEN' } });
        if (sessions.length) await db.sessions.updateMany({ where: { id: { in: sessions } }, data: { revoked_at: new Date() } });
      } finally {
        try { await app?.close(); } finally {
          try { await db.$disconnect(); } finally {
            try { await rm(root, { recursive: true, force: true }); } finally {
              for (const key of Object.keys(process.env)) if (!(key in original)) delete process.env[key];
              Object.assign(process.env, original);
            }
          }
        }
      }
    }
  }, 60000);
});
