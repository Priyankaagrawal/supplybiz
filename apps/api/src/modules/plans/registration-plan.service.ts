import { Injectable, ServiceUnavailableException } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { randomUUID } from 'node:crypto';
import { CUSTOMER_LIMITS } from './plan-policy';
import { PlanRemindersService } from './plan-reminders.service';

/** Calendar month in IST, clamping to the final day of the next month. */
export function registrationMonthEnd(now: Date) {
  const offset = 19800000, local = new Date(now.getTime() + offset);
  const y = local.getUTCFullYear(), m = local.getUTCMonth();
  const lastDay = new Date(Date.UTC(y, m + 2, 0)).getUTCDate();
  return new Date(Date.UTC(y, m + 1, Math.min(local.getUTCDate(), lastDay),
    local.getUTCHours(), local.getUTCMinutes(), local.getUTCSeconds(), local.getUTCMilliseconds()) - offset);
}

@Injectable()
export class RegistrationPlanService {
  constructor(private readonly reminders: PlanRemindersService) {}
  async assign(tx: Prisma.TransactionClient, vendorId: string) {
    await tx.$queryRaw`SELECT id FROM vendors WHERE id=${vendorId}::uuid FOR UPDATE`;
    // Any past assignment prevents renewal, replacement or downgrade through registration.
    if (await tx.vendor_plan_assignments.findFirst({ where: { vendor_id: vendorId } })) return;
    const plan = await tx.plans.findUnique({ where: { code: 'BASIC' } });
    if (!plan || plan.status !== 'ACTIVE') throw new ServiceUnavailableException({ code: 'BASIC_PLAN_UNAVAILABLE' });
    const [clock] = await tx.$queryRaw<{ now: Date }[]>`SELECT date_trunc('milliseconds', clock_timestamp()) AS now`;
    const startsAt = clock!.now, endsAt = registrationTrialEnd(startsAt), id = randomUUID();
    const audit = await tx.audit_logs.create({ data: { actor_type: 'SYSTEM', actor_id: vendorId,
      action: 'VENDOR_DEFAULT_PLAN_ASSIGNED', entity: 'VENDOR', entity_id: vendorId,
      after: { assignmentId: id, code: 'BASIC', source: 'REGISTRATION', startsAt: startsAt.toISOString(), endsAt: endsAt.toISOString() } } });
    const row = await tx.vendor_plan_assignments.create({ data: { id, vendor_id: vendorId, plan_id: plan.id,
      starts_at: startsAt, ends_at: endsAt, reason: '30-day Basic trial on registration',
      grant_source: 'REGISTRATION', granted_by_admin: null, audit_id: audit.id } });
    await tx.vendors.update({ where: { id: vendorId }, data: { assigned_customer_limit: CUSTOMER_LIMITS.BASIC } });
    await this.reminders.schedule(tx, row, startsAt);
  }
}

/** ADR-053: exact duration, independent of month length; no historical backfill. */
export function registrationTrialEnd(now: Date) {
  return new Date(now.getTime() + 30 * 86400000);
}
