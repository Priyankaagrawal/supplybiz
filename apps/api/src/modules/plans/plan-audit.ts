import { Prisma, audit_logs, plans, vendor_plan_assignments } from '@prisma/client';

/** Explicitly distinguish registration grants from authenticated administrator grants. */
export function auditedAssignment(a: vendor_plan_assignments & { plan: plans; audit: audit_logs }) {
  const l = a.audit;
  if (l.entity !== 'VENDOR' || l.entity_id !== a.vendor_id) return false;
  if (a.grant_source === 'ADMIN') return a.granted_by_admin !== null && l.actor_type === 'ADMIN' && l.actor_id === a.granted_by_admin && l.action === 'PLAN_ASSIGNED';
  const after = l.after as Record<string, unknown> | null;
  return a.grant_source === 'REGISTRATION' && a.granted_by_admin === null && a.plan.code === 'BASIC' &&
    l.actor_type === 'SYSTEM' && l.actor_id === a.vendor_id && l.action === 'VENDOR_DEFAULT_PLAN_ASSIGNED' &&
    after?.assignmentId === a.id && after.startsAt === a.starts_at.toISOString() && after.endsAt === a.ends_at.toISOString();
}

/** Static aliases a,p,l are used by discovery and historical entitlement checks. */
export const auditedAssignmentSql = Prisma.sql`l.entity='VENDOR' AND l.entity_id=a.vendor_id AND (
  (a.grant_source='ADMIN' AND a.granted_by_admin IS NOT NULL AND l.actor_type='ADMIN' AND l.actor_id=a.granted_by_admin AND l.action='PLAN_ASSIGNED') OR
  (a.grant_source='REGISTRATION' AND a.granted_by_admin IS NULL AND p.code='BASIC' AND l.actor_type='SYSTEM' AND l.actor_id=a.vendor_id AND l.action='VENDOR_DEFAULT_PLAN_ASSIGNED'
    AND l.after->>'assignmentId'=a.id::text
    AND l.after->>'startsAt'=to_char(a.starts_at AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') AND l.after->>'endsAt'=to_char(a.ends_at AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS.MS"Z"')))`;
