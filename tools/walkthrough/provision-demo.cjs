const fs=require('node:fs'),path=require('node:path'),crypto=require('node:crypto'),cp=require('node:child_process');
const root=path.resolve(__dirname,'../..');
const {PrismaClient}=require(path.join(root,'apps/api/node_modules/@prisma/client'));
const dbName='supplybiz_walkthrough_20261210_test';
const runtimeRole='supplybiz_walkthrough_app_20261210';
const ledgerOwner='supplybiz_walkthrough_ledger_owner';
const out=path.join(root,'build/software-walkthrough/private');fs.mkdirSync(out,{recursive:true});
process.env.TS_NODE_PROJECT=path.join(root,'apps/api/tsconfig.json');require(path.join(root,'apps/api/node_modules/ts-node/register'));
const {windowsPrivateDirectory}=require(path.join(root,'apps/api/src/storage/windows-private-directory.ts'));
const env=fs.readFileSync(path.join(root,'apps/api/.env.ledger-operator.local'),'utf8');
const match=env.match(/^POSTGRES_ADMIN_URL\s*=\s*(.+)$/m);
if(!match)throw Error('Local operator database configuration unavailable');
const parsed=new URL(match[1].trim().replace(/^(["'])(.*)\1$/,'$2'));
if(!['localhost','127.0.0.1','[::1]'].includes(parsed.hostname)||!['postgres:','postgresql:'].includes(parsed.protocol))throw Error('Only local test database setup is permitted');
parsed.search='';parsed.hash='';
const operator=new PrismaClient({datasources:{db:{url:parsed.toString()}}});
let stage="initial metadata";
async function run(){
 try{
  await windowsPrivateDirectory(out,true);
  const prior=await operator.$queryRaw`SELECT datname FROM pg_database WHERE datname=${dbName}`;
  if(prior.length)throw Error('Test database already exists; no reset/reuse performed');
  if((await operator.$queryRaw`SELECT rolname FROM pg_roles WHERE rolname=${runtimeRole}`).length)throw Error('Test runtime role already exists');
  const password=crypto.randomBytes(32).toString('hex');
  stage="create isolated runtime role";
  await operator.$executeRawUnsafe(`CREATE ROLE ${runtimeRole} LOGIN PASSWORD '${password}' NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT`);
  stage="create isolated database";
  await operator.$executeRawUnsafe(`CREATE DATABASE ${dbName}`);
  parsed.pathname='/'+dbName;
  const operatorUrl=parsed.toString();
  stage="apply isolated migrations";
  const migrate=cp.spawnSync(process.execPath,[path.join(root,'apps/api/node_modules/prisma/build/index.js'),'migrate','deploy','--schema',path.join(root,'apps/api/src/prisma/schema.prisma')],{cwd:path.join(root,'apps/api'),env:{...process.env,DATABASE_URL:operatorUrl},encoding:'utf8',windowsHide:true});
  fs.writeFileSync(path.join(out,'migration.log'),migrate.stdout+'\n'+migrate.stderr);
  if(migrate.status!==0)throw Error('Test database migration failed; inspect redacted migration log');
  stage="isolated base grants";
  const testDb=new PrismaClient({datasources:{db:{url:operatorUrl}}});
  try{
   await testDb.$executeRawUnsafe(`GRANT CONNECT ON DATABASE ${dbName} TO ${runtimeRole}`);
   await testDb.$executeRawUnsafe(`GRANT USAGE ON SCHEMA public TO ${runtimeRole}`);
   await testDb.$executeRawUnsafe(`GRANT SELECT,INSERT,UPDATE,DELETE ON ALL TABLES IN SCHEMA public TO ${runtimeRole}`);
   await testDb.$executeRawUnsafe(`GRANT USAGE,SELECT ON ALL SEQUENCES IN SCHEMA public TO ${runtimeRole}`);
   await testDb.$executeRawUnsafe(`REVOKE ALL ON TABLE public._prisma_migrations FROM ${runtimeRole}`);
  }finally{await testDb.$disconnect();}
  const psqlEnv={...process.env,PGPASSWORD:decodeURIComponent(parsed.password)};
  const args=['-X','-h',parsed.hostname,'-p',parsed.port||'5432','-U',decodeURIComponent(parsed.username),'-d',dbName,'-v','ON_ERROR_STOP=1','-v','runtime_role='+runtimeRole];
  for(const script of ['ledger-grants.sql','privacy-grants.sql']){
   stage=script;
   const result=cp.spawnSync('C:/Program Files/PostgreSQL/18/bin/psql.exe',[...args,...(script==='ledger-grants.sql'?['-v','ledger_owner='+ledgerOwner]:[]),'-f',path.join(root,'tools',script)],{env:psqlEnv,encoding:'utf8',windowsHide:true});
   fs.writeFileSync(path.join(out,script+'.log'),result.stdout+'\n'+result.stderr);
   if(result.status!==0)throw Error('Isolated test grant setup failed');
  }
  const runtime=new URL(operatorUrl);runtime.username=runtimeRole;runtime.password=password;
  fs.writeFileSync(path.join(out,'test-state.json'),JSON.stringify({database:dbName,runtimeUrl:runtime.toString(),operatorUrl,runtimeRole,ledgerOwner},null,2),{mode:0o600});
  const seedLog=fs.openSync(path.join(out,'seed.log'),'w');const seed=cp.spawnSync(process.execPath,['-r','ts-node/register','src/prisma/seed.ts'],{cwd:path.join(root,'apps/api'),env:{...process.env,DATABASE_URL:operatorUrl},stdio:['ignore',seedLog,seedLog],windowsHide:true});fs.closeSync(seedLog);if(seed.status!==0)throw Error('Demo seed failed');console.log('Created fresh isolated walkthrough database, applied migrations, seeded catalogue and restricted runtime grants. Existing application configuration unchanged.');
 }finally{await operator.$disconnect();}
}
run().catch((error)=>{console.error(JSON.stringify({stage,code:error.code??'SETUP_GUARD',postgres:error.meta?.code??null}));console.error('Isolated test setup failed; no credentials emitted. Existing application data was not reset.');process.exitCode=1;});
