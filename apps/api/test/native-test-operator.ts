// Test fixtures only: schema fault injection must never use the application login.
import { PrismaService } from '../src/prisma/prisma.service';
export function nativeTestOperator(runtimeUrl: string | undefined): PrismaService {
  if (!runtimeUrl) return new PrismaService(); // No connection for a skipped native suite.
  const operatorUrl = process.env.LEDGER_TEST_ADMIN_URL;
  if (!operatorUrl) throw new Error('Isolated test operator URL required for fixture DDL');
  const runtime = new URL(runtimeUrl), operator = new URL(operatorUrl);
  for (const target of [runtime, operator]) {
    if (!['postgres:', 'postgresql:'].includes(target.protocol) || !target.pathname.endsWith('_test') ||
        !['localhost', '127.0.0.1', '[::1]'].includes(target.hostname)) throw new Error('Dedicated local test database required');
  }
  if (runtime.pathname !== operator.pathname || runtime.hostname !== operator.hostname ||
      (runtime.port || '5432') !== (operator.port || '5432')) throw new Error('Fixture operator must target the same isolated database');
  return new PrismaService({ datasources: { db: { url: operatorUrl } } });
}
