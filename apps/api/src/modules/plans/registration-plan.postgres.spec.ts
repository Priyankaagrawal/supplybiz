import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { generateKeyPairSync, randomUUID } from 'node:crypto';
import request from 'supertest';
import { configureHttpApp } from '../../bootstrap';
import { PrismaService } from '../../prisma/prisma.service';
import { PinoLogger } from '../../common/logging/pino.logger';
import { SessionTokensService } from '../auth/session-tokens.service';
import { PlanEntitlementsService } from './plan-entitlements.service';
import { RegistrationPlanService } from './registration-plan.service';
import { ManagementService } from '../management/management.service';
import { PlanRemindersService } from './plan-reminders.service';
import { assignPlanFixture } from '../../../test/fixtures/plans';

const url = process.env.NATIVE_TEST_DATABASE_URL;
(url ? describe : describe.skip)('T-211 registration -> audited default -> Customer discovery', () => {
  const db = new PrismaService({ datasources: { db: { url } } }), env = { ...process.env };
  let app: INestApplication, categoryId: string, vendorId: string;
  type Actor = { id: string; token: string };
  let owner: Actor, customer: Actor;
  const info = { businessName: 'Synthetic registration vendor', gstin: '', addressLine: 'Synthetic road',
    city: 'Synthetic Registration City', state: 'Synthetic state', pincode: '560001', latitude: 12.97, longitude: 77.59 };
  async function actor(role: 'VENDOR' | 'CUSTOMER') {
    const u = await db.users.create({ data: { mobile: `synthetic-registration-${randomUUID()}`, active_role: role, roles: { create: { role } } } });
    const s = await db.sessions.create({ data: { user_id: u.id, family_id: randomUUID(), refresh_token_hash: 'synthetic-unused', expires_at: new Date(Date.now() + 86400000) } });
    return { id: u.id, token: app.get(SessionTokensService).issue(u.id, s.id, []) };
  }
  const business = (key = randomUUID()) => request(app.getHttpServer()).put('/api/v1/vendor/onboarding/business')
    .set('Authorization', `Bearer ${owner.token}`).set('Idempotency-Key', key).send(info);
  beforeAll(async () => {
    const u = new URL(url!); if (!u.pathname.endsWith('_test') || !['localhost', '127.0.0.1', '[::1]'].includes(u.hostname)) throw Error('Isolated test database required');
    Object.assign(process.env, { NODE_ENV: 'test', DATABASE_URL: url, OTP_DELIVERY_MODE: 'disabled', RATE_LIMIT_MAX_REQUESTS: '10000',
      AUTH_SIGNING_PRIVATE_KEY: generateKeyPairSync('ed25519').privateKey.export({ type: 'pkcs8', format: 'pem' }).toString() });
    const { AppModule } = await import('../../app.module');
    const module = await Test.createTestingModule({ imports: [AppModule] }).overrideProvider(PinoLogger)
      .useValue({ log: jest.fn(), warn: jest.fn(), error: jest.fn() }).compile();
    app = module.createNestApplication(); configureHttpApp(app); await app.init();
    categoryId = (await db.categories.create({ data: { code: `REG-${randomUUID()}`, name_en: 'Synthetic', name_hi: '', type: 'SUPPLY' } })).id;
    owner = await actor('VENDOR'); customer = await actor('CUSTOMER');
    vendorId = (await request(app.getHttpServer()).post('/api/v1/vendor/onboarding/category').set('Authorization', `Bearer ${owner.token}`)
      .set('Idempotency-Key', randomUUID()).send({ categoryId }).expect(201)).body.id;
  });
  afterAll(async () => {
    if (categoryId) await db.categories.update({ where: { id: categoryId }, data: { status: 'HIDDEN' } });
    await app?.close(); await db.$disconnect();
    for (const k of Object.keys(process.env)) if (!(k in env)) delete process.env[k]; Object.assign(process.env, env);
  });
  it('creates exactly one Basic month atomically under concurrent requests and fresh-key edits', async () => {
    expect(await db.vendor_plan_assignments.count({ where: { vendor_id: vendorId } })).toBe(0);
    const key = randomUUID();
    expect((await Promise.all([business(key), business(key)])).map(r => r.status)).toEqual([200, 200]);
    await business().expect(200);
    const rows = await db.vendor_plan_assignments.findMany({ where: { vendor_id: vendorId }, include: { audit: true, plan: true } });
    expect(rows).toHaveLength(1);
    const a = rows[0]!;
    expect(a).toMatchObject({ grant_source: 'REGISTRATION', granted_by_admin: null, plan: { code: 'BASIC' }, audit: { actor_type: 'SYSTEM', action: 'VENDOR_DEFAULT_PLAN_ASSIGNED' } });
    const [expected] = await db.$queryRaw<{ ends: Date }[]>`SELECT ((${a.starts_at}::timestamptz AT TIME ZONE 'Asia/Kolkata') + interval '1 month') AT TIME ZONE 'Asia/Kolkata' AS ends`;
    expect(a.ends_at).toEqual(expected!.ends);
    expect(await db.outbox_events.count({ where: { aggregate_id: a.id, event_type: 'PLAN_REMINDER' } })).toBe(4);
    const current = await db.$transaction(tx => app.get(PlanEntitlementsService).requireOperation(tx, vendorId, 'NEW_ORDER'));
    expect(current).toMatchObject({ active: true, customerLimit: 100 });
    expect(await app.get(ManagementService).vendorDetail(vendorId)).toMatchObject({planCode:'BASIC',planStatus:'ACTIVE',customerLimit:100});
    await expect(db.$transaction(tx => app.get(PlanEntitlementsService).requireOperation(tx, vendorId, 'SUBSCRIPTION'))).rejects.toThrow();
  });
  it('new unverified registration is discoverable by city, with an accurate coverage flag', async () => {
    const get = (lng: number, city: string) => request(app.getHttpServer()).get('/api/v1/customer/vendors').set('Authorization', `Bearer ${customer.token}`)
      .query({ lat: info.latitude, lng, pincode: '560002', category: categoryId, city });
    expect((await get(info.longitude, ' synthetic registration city ').expect(200)).body.items).toEqual(expect.arrayContaining([
      expect.objectContaining({ id: vendorId, serviceable: true, badges: ['UNVERIFIED'] })]));
    expect((await get(80, info.city).expect(200)).body.items[0]).toMatchObject({ id: vendorId, serviceable: false, badges: ['UNVERIFIED'] });
    expect((await get(info.longitude, 'Different city').expect(200)).body.items).toEqual([]);
    expect((await db.vendors.findUniqueOrThrow({ where: { id: vendorId } })).kyc_status).toBe('NOT_VERIFIED');
  });
  it('rolls registration, grant, audit and reminder changes back together on failure', async () => {
    const previous = owner; owner = await actor('VENDOR');
    let spy: jest.SpyInstance | undefined;
    try {
      const draft = (await request(app.getHttpServer()).post('/api/v1/vendor/onboarding/category').set('Authorization', `Bearer ${owner.token}`)
        .set('Idempotency-Key', randomUUID()).send({ categoryId }).expect(201)).body;
      spy = jest.spyOn(app.get(PlanRemindersService), 'schedule').mockRejectedValueOnce(new Error('Synthetic reminder failure'));
      const key = randomUUID(); await business(key).expect(503); spy.mockRestore();
      expect((await db.vendors.findUniqueOrThrow({where:{id:draft.id}})).business_name).toBeNull();
      expect(await db.vendor_plan_assignments.count({where:{vendor_id:draft.id}})).toBe(0);
      expect(await db.audit_logs.count({where:{entity_id:draft.id,action:'VENDOR_DEFAULT_PLAN_ASSIGNED'}})).toBe(0);
      await business(key).expect(200);
    } finally { spy?.mockRestore(); owner = previous; }
  });
  it('admin replacement and expiry never permit another registration grant', async () => {
    const a = await db.$transaction(tx => assignPlanFixture(tx, vendorId, 'STANDARD', new Date(Date.now() - 120000), new Date(Date.now() - 1000)));
    await business().expect(200);
    await db.$transaction(tx => app.get(RegistrationPlanService).assign(tx, vendorId));
    expect(await db.vendor_plan_assignments.count({ where: { vendor_id: vendorId, grant_source: 'REGISTRATION' } })).toBe(1);
    expect((await db.vendor_plan_assignments.findFirstOrThrow({ where: { vendor_id: vendorId, superseded_at: null } })).id).toBe(a.id);
    await expect(db.$transaction(tx => app.get(PlanEntitlementsService).requireOperation(tx, vendorId, 'NEW_ORDER'))).rejects.toThrow();
  });
});
