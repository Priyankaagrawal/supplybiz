// Development deployment preflight: inspect the API's actual configured database, not native-test state.
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(__dirname, '..');
const api = path.join(root, 'apps/api');
async function checkDevelopmentSchema() {
  const text = fs.readFileSync(path.join(api, '.env'), 'utf8');
  const match = text.match(/^DATABASE_URL\s*=\s*(.+)$/m);
  if (!match) throw Object.assign(new Error('Development database configuration required'), { code: 'DATABASE_CONFIG_REQUIRED' });
  const databaseUrl = match[1].trim().replace(/^(["'])(.*)\1$/, '$2');
  const target = new URL(databaseUrl);
  if (target.pathname !== '/supplybiz_test' || !['localhost', '127.0.0.1'].includes(target.hostname)) {
    throw Object.assign(new Error('Only the configured local development database is allowed'), { code: 'DEVELOPMENT_DATABASE_REQUIRED' });
  }
  const { PrismaClient } = require(require.resolve('@prisma/client', { paths: [api] }));
  const db = new PrismaClient({ datasources: { db: { url: databaseUrl } }, log: [] });
  try {
    const applied = await db.$queryRaw`SELECT migration_name FROM _prisma_migrations WHERE finished_at IS NOT NULL AND rolled_back_at IS NULL`;
    const known = new Set(applied.map(row => row.migration_name));
    const expected = fs.readdirSync(path.join(api, 'src/prisma/migrations'), { withFileTypes: true }).filter(row => row.isDirectory()).map(row => row.name);
    const pendingMigrations = expected.filter(name => !known.has(name));
    const columns = await db.$queryRaw`SELECT column_name FROM information_schema.columns WHERE table_schema='public' AND table_name='vendors' AND column_name IN ('profile_bank_enc','profile_bank_last4')`;
    const present = new Set(columns.map(row => row.column_name));
    const missingColumns = ['profile_bank_enc', 'profile_bank_last4'].filter(name => !present.has(name));
    const bannerColumns = await db.$queryRaw`SELECT column_name FROM information_schema.columns WHERE table_schema='public' AND table_name='categories' AND column_name='dashboard_banners'`;
    if (!bannerColumns.length) missingColumns.push('categories.dashboard_banners');
    if (pendingMigrations.length || missingColumns.length) {
      throw Object.assign(new Error('Active database schema is not ready for this API build'), { code: 'RUNTIME_SCHEMA_MISMATCH', pendingMigrations, missingColumns });
    }
    return { ready: true, configuredRuntimeDatabaseChecked: true, appliedMigrationCount: expected.length, requiredProfileColumns: columns.length, requiredBannerColumns: bannerColumns.length };
  } finally {
    await db.$disconnect();
  }
}
module.exports = { checkDevelopmentSchema };
if (require.main === module) {
  checkDevelopmentSchema().then(result => console.log(JSON.stringify(result))).catch(error => {
    console.error(JSON.stringify({ ready: false, code: error.code || 'RUNTIME_SCHEMA_CHECK_FAILED', pendingMigrations: error.pendingMigrations, missingColumns: error.missingColumns }));
    process.exitCode = 1;
  });
}
