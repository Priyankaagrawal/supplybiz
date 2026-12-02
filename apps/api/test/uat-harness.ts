// T-178: never imported by production. Loopback + exact isolated DB + run capability.
import { Test } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import { Request, Response } from 'express';
import { randomBytes, randomInt, randomUUID, generateKeyPairSync } from 'node:crypto';
import { homedir } from 'node:os';
import { mkdir, rm, writeFile } from 'node:fs/promises';
import { join, resolve } from 'node:path';
import { configureHttpApp } from '../src/bootstrap';
import { PinoLogger } from '../src/common/logging/pino.logger';
import { PrismaService } from '../src/prisma/prisma.service';
import { windowsPrivateDirectory, windowsPrivateFile } from '../src/storage/windows-private-directory';
import { SessionTokensService } from '../src/modules/auth/session-tokens.service';
import { LedgerService } from '../src/modules/ledger/ledger.service';
import { homeClock } from '../src/modules/home/home.service';
import { assignPlanFixture } from './fixtures/plans';
import { loadDatabase, storageCleanupPath } from './api-load.utils';
import { pilotPassed, uatCapability } from './uat-safety';

async function main() {
  if (process.env.NODE_ENV !== 'test') throw new Error('Test environment required');
  const url = loadDatabase(process.env.NATIVE_TEST_DATABASE_URL ?? '');
  const ready = resolve('build/t178-ready.json'), reportFile = resolve('build/t178-backend.json');
  await mkdir(resolve('build'), { recursive: true });
  await rm(ready, { force: true }); await rm(reportFile, { force: true });
  const rootBase = resolve(homedir(), 'SupplyBizT178'), root = join(rootBase, randomUUID());
  await mkdir(root, { recursive: true, mode: 0o700 });
  if (process.platform === 'win32') await windowsPrivateDirectory(root, true);
  const db = new PrismaService({ datasources: { db: { url } } });
  const sessions: string[] = [];
  let app: INestApplication | undefined, categoryId: string | undefined;
  let vendorId = '', productId = '', customerId = '';
  let stopped = false;
  let phase = 'database';
  let timer: ReturnType<typeof setTimeout> | undefined;
  const state = async () => {
    const orders = await db.orders.findMany({ where: { vendor_id: vendorId } });
    const product = await db.products.findUniqueOrThrow({ where: { id: productId } });
    const balance = await db.ledger_balances.findUnique({ where: { vendor_customer_id: customerId } });
    const entries = await db.ledger_entries.findMany({ where: { vendor_id: vendorId, ref_type: 'ORDER', type: 'DEBIT' } });
    const result = { orders: orders.length, delivered: orders.filter(o => o.status === 'DELIVERED').length,
      stock: product.stock_qty, movements: await db.stock_movements.count({ where: { product_id: productId } }),
      debitEntries: entries.length, debitPaise: String(entries.reduce((sum, entry) => sum + entry.amount_paise, 0n)),
      duePaise: String(balance?.due_paise ?? 0n) };
    return { ...result, backendPilot: pilotPassed(result) ? 'PASS' : 'NOT_COMPLETE',
      manualUat: 'NOT_RUN', remainingJourneys: 'NOT_RUN' };
  };
  const stop = async () => {
    if (stopped) return;
    stopped = true;
    if (timer) clearTimeout(timer);
    try {
      if (vendorId && productId && customerId) await writeFile(reportFile, JSON.stringify({ task: 'T-178', generatedAt: new Date().toISOString(), ...await state() }, null, 2));
    } finally {
      try { await app?.close(); }
      finally {
        try {
          if (categoryId) await db.categories.update({ where: { id: categoryId }, data: { status: 'HIDDEN' } });
          if (sessions.length) await db.sessions.updateMany({ where: { id: { in: sessions } }, data: { status: 'REVOKED', revoked_at: new Date() } });
        } finally {
          await db.$disconnect();
          await rm(ready, { force: true });
          await rm(storageCleanupPath(rootBase, root), { recursive: true, force: true });
        }
      }
    }
    console.log('T178 own API/DB handles closed; fixture credentials revoked and removed');
  };
  try {
    Object.assign(process.env, { DATABASE_URL: url, OTP_DELIVERY_MODE: 'disabled', FCM_ENABLED: 'false',
      UPLOAD_ROOT: join(root, 'uploads'), FIELD_ENCRYPTION_KEY: randomBytes(32).toString('hex'),
      ADMIN_TOTP_KEY: randomBytes(32).toString('hex'),
      AUTH_SIGNING_PRIVATE_KEY: generateKeyPairSync('ed25519').privateKey.export({ format: 'pem', type: 'pkcs8' }).toString() });
    await db.$connect();
    phase = 'module';
    const { AppModule } = await import('../src/app.module');
    const module = await Test.createTestingModule({ imports: [AppModule] }).overrideProvider(PinoLogger)
      .useValue({ log() {}, warn() {}, error() {} }).compile();
    app = module.createNestApplication(); configureHttpApp(app);
    await app.get(LedgerService).assertPrivileges(db);
    phase = 'actors';
    const tokens = app.get(SessionTokensService);
    const actor = async (role: 'VENDOR' | 'CUSTOMER') => {
      const user = await db.users.create({ data: { mobile: `+919000${String(randomInt(1000000)).padStart(6, '0')}`,
        name: 'Synthetic UAT account', active_role: role, roles: { create: { role } } } });
      const session = await db.sessions.create({ data: { user_id: user.id, family_id: randomUUID(),
        refresh_token_hash: 'synthetic-unused', expires_at: new Date(Date.now() + 15 * 60000) } });
      sessions.push(session.id);
      return { user, token: tokens.issue(user.id, session.id, []) };
    };
    const vendor = await actor('VENDOR'), buyer = await actor('CUSTOMER');
    phase = 'catalog';
    const category = await db.categories.create({ data: { code: `T178-${randomUUID()}`, name_en: 'Synthetic UAT milk',
      name_hi: '', type: 'SUPPLY', product_types: ['MILK'] } });
    categoryId = category.id;
    vendorId = (await db.vendors.create({ data: { user_id: vendor.user.id, category_id: category.id,
      business_name: 'Synthetic UAT shop', kyc_status: 'VERIFIED', latitude: 12.97, longitude: 77.59,
      settings: { create: { service_radius_km: 3, time_slots: ['07:00-08:00'], delivery_charge_paise: 500 } } } })).id;
    await db.$transaction(tx => assignPlanFixture(tx, vendorId, 'BUSINESS'));
    productId = (await db.products.create({ data: { vendor_id: vendorId, name: 'Synthetic UAT milk', product_type: 'MILK',
      milk_type: 'COW', unit_type: 'L', unit_value: 1, selling_price_paise: 5000, stock_qty: 20 } })).id;
    customerId = (await db.vendor_customers.create({ data: { vendor_id: vendorId, user_id: buyer.user.id,
      mobile: buyer.user.mobile, name: 'Synthetic UAT buyer' } })).id;
    phase = 'address';
    const address = await db.addresses.create({ data: { user_id: buyer.user.id, label: 'Synthetic UAT home',
      line1: 'Synthetic house', line2: 'Synthetic lane', city: 'Synthetic city', state: 'Synthetic state', pincode: '560001', latitude: 12.97, longitude: 77.59 } });
    phase = 'clock';
    const clock = await db.$transaction(tx => homeClock(tx));
    const day = new Date(new Date(`${clock.day}T00:00:00Z`).getTime() + 86400000).toISOString().slice(0, 10);
    const capability = randomBytes(32).toString('hex');
    const authorized = (req: Request, res: Response) => {
      if (uatCapability(req.header('x-t178-key'), capability)) return true;
      res.status(404).json({ code: 'NOT_FOUND' }); return false;
    };
    app.getHttpAdapter().get('/_uat/t178/state', async (req: Request, res: Response) => {
      if (!authorized(req, res)) return;
      try { res.json(await state()); } catch { res.status(500).json({ code: 'UAT_STATE_UNAVAILABLE' }); }
    });
    app.getHttpAdapter().post('/_uat/t178/stop', (req: Request, res: Response) => {
      if (!authorized(req, res)) return;
      res.status(202).json({ stopping: true }); setImmediate(() => { void stop().catch(() => { process.exitCode = 1; }); });
    });
    await app.listen(18780, '127.0.0.1');
    phase = 'private-fixture';
    const fixtureFile = join(root, 'fixture.json');
    await writeFile(fixtureFile, JSON.stringify({ T178_FIXTURE: JSON.stringify({ baseUrl: 'http://127.0.0.1:18780/api/v1',
      customerToken: buyer.token, vendorToken: vendor.token, vendorId, productId, customerId, addressId: address.id,
      date: day, capability }) }), { mode: 0o600 });
    if (process.platform === 'win32') await windowsPrivateFile(fixtureFile);
    await writeFile(ready, JSON.stringify({ fixtureFile, port: 18780 }));
    timer = setTimeout(() => { void stop().catch(() => { process.exitCode = 1; }); }, 15 * 60000);
    process.once('SIGINT', () => { void stop().catch(() => { process.exitCode = 1; }); });
    process.once('SIGTERM', () => { void stop().catch(() => { process.exitCode = 1; }); });
    console.log('T178 loopback synthetic UAT fixture ready; credentials not logged');
  } catch (error) {
    console.error(`T178 startup phase: ${phase}; error class: ${error instanceof Error ? error.constructor.name : 'unknown'}`);
    await stop();
    throw new Error('T178 fixture startup failed; no UAT acceptance recorded');
  }
}

void main().catch(() => { console.error('T178 harness failed; inspect scoped prerequisites without exposing credentials'); process.exitCode = 1; });
