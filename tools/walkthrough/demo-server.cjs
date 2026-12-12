// Isolated recording runtime. Never imported by the production API.
const fs=require('node:fs'),path=require('node:path'),os=require('node:os'),crypto=require('node:crypto');
const root=path.resolve(__dirname,'../..'),api=path.join(root,'apps/api'),out=path.join(root,'build/software-walkthrough/private');
const state=JSON.parse(fs.readFileSync(path.join(out,'test-state.json'),'utf8'));
const u=new URL(state.runtimeUrl);if(u.pathname!=='/supplybiz_walkthrough_20261210_test'||!['localhost','127.0.0.1'].includes(u.hostname))throw Error('Unsafe demo target');
const {Test}=require(path.join(api,'node_modules/@nestjs/testing'));
const {PrismaService}=require(path.join(api,'dist/prisma/prisma.service.js'));
const {PinoLogger}=require(path.join(api,'dist/common/logging/pino.logger.js'));
const {OTP_PROVIDERS}=require(path.join(api,'dist/modules/auth/otp.types.js'));
const {configureHttpApp}=require(path.join(api,'dist/bootstrap.js'));
const {windowsPrivateDirectory}=require(path.join(api,'dist/storage/windows-private-directory.js'));
const {base32,encryptSecret,totp}=require(path.join(api,'dist/modules/admin-auth/admin-crypto.js'));
const argon2=require(path.join(api,'node_modules/argon2'));
const codes=new Map();let db,app;
async function main(){
 await windowsPrivateDirectory(out,false);
 const cfgFile=path.join(out,'runtime.json');let cfg;
 if(fs.existsSync(cfgFile))cfg=JSON.parse(fs.readFileSync(cfgFile,'utf8'));else{
  cfg={capability:crypto.randomBytes(32).toString('hex'),fieldKey:crypto.randomBytes(32).toString('hex'),adminKey:crypto.randomBytes(32).toString('hex'),adminEmail:'walkthrough-admin@example.invalid',adminPassword:crypto.randomBytes(24).toString('hex'),adminSecret:base32(crypto.randomBytes(20)),port:18790,adminPort:18791,uploads:path.join(os.homedir(),'.local/share/supplybiz/walkthrough-'+crypto.randomUUID())};
  fs.writeFileSync(cfgFile,JSON.stringify(cfg),{mode:0o600});
 }
 const uploadCreated=fs.mkdirSync(cfg.uploads,{recursive:true});await windowsPrivateDirectory(cfg.uploads,uploadCreated!==undefined);
 Object.assign(process.env,{NODE_ENV:'test',DATABASE_URL:state.runtimeUrl,UPLOAD_ROOT:cfg.uploads,FIELD_ENCRYPTION_KEY:cfg.fieldKey,ADMIN_TOTP_KEY:cfg.adminKey,OTP_DELIVERY_MODE:'console',OTP_HMAC_PEPPER:crypto.randomBytes(32).toString('hex'),RATE_LIMIT_MAX_REQUESTS:'10000',FCM_ENABLED:'false',AUTH_SIGNING_PRIVATE_KEY:crypto.generateKeyPairSync('ed25519').privateKey.export({type:'pkcs8',format:'pem'}).toString()});
 db=new PrismaService({datasources:{db:{url:state.runtimeUrl}}});await db.$connect();
 for(const type of ['TERMS','PRIVACY']){const version='walkthrough-test-v1',value={type,version,title:'DEMONSTRATION ONLY - '+type,text:'Synthetic recording fixture only. Not approved production legal content. Production publication remains pending (T-189).',sha256:crypto.createHash('sha256').update(type).digest('hex'),publishedAt:new Date().toISOString()};await db.app_config.upsert({where:{key:`cms:legal:${type}:${version}`},create:{key:`cms:legal:${type}:${version}`,value},update:{value}});await db.app_config.upsert({where:{key:`cms:current:${type}`},create:{key:`cms:current:${type}`,value:{version}},update:{value:{version}}});}
 const admin=await db.admin_users.upsert({where:{email:cfg.adminEmail},create:{email:cfg.adminEmail,password_hash:await argon2.hash(cfg.adminPassword),role:'SUPER_ADMIN',totp_secret_enc:encryptSecret(cfg.adminSecret,Buffer.from(cfg.adminKey,'hex'))},update:{status:'ACTIVE',password_hash:await argon2.hash(cfg.adminPassword),totp_secret_enc:encryptSecret(cfg.adminSecret,Buffer.from(cfg.adminKey,'hex'))}});
 const {AppModule}=require(path.join(api,'dist/app.module.js'));
 const capture={assertAvailable(){},async deliver(item){codes.set(item.mobile,item.code)}};
 const module=await Test.createTestingModule({imports:[AppModule]}).overrideProvider(PinoLogger).useValue({log(){},warn(){},error(){}}).overrideProvider(OTP_PROVIDERS).useValue({SMS:capture,WHATSAPP:{assertAvailable(){throw Error('WhatsApp not configured')},async deliver(){throw Error('WhatsApp not configured')}}}).compile();
 app=module.createNestApplication();configureHttpApp(app);
 const express=app.getHttpAdapter();
 const permitted=(req,res)=>{if(req.headers['x-walkthrough-capability']!==cfg.capability){res.status(403).json({code:'FORBIDDEN'});return false}return true};
 express.get('/_walkthrough/otp',(req,res)=>{if(!permitted(req,res))return;res.json({code:codes.get(String(req.query.mobile))||null})});
 express.get('/_walkthrough/admin-code',(req,res)=>{if(!permitted(req,res))return;res.json({code:totp(cfg.adminSecret,Math.floor(Date.now()/30000))})});
 express.get('/_walkthrough/state',async(req,res)=>{if(!permitted(req,res))return;const vendors=await db.vendors.findMany({select:{id:true,business_name:true,user_id:true,kyc_status:true},orderBy:{created_at:'asc'}});res.json({vendors,customers:await db.vendor_customers.findMany({select:{id:true,vendor_id:true,user_id:true,name:true}}),kyc:await db.vendor_kyc.findMany({select:{id:true,vendor_id:true,status:true},orderBy:{submitted_at:'desc'}})})});
 express.post('/_walkthrough/stop',(req,res)=>{if(!permitted(req,res))return;res.json({stopping:true});setTimeout(()=>void stop(),100)});
 await app.listen(cfg.port,'127.0.0.1');
 fs.writeFileSync(path.join(out,'ready.json'),JSON.stringify({pid:process.pid,port:cfg.port,adminId:admin.id}));
 console.log('Isolated actual demo API ready on loopback; test OTP capture only, credentials never logged.');
}
async function stop(){await app?.close();await db?.$disconnect();try{fs.unlinkSync(path.join(out,'ready.json'))}catch{}process.exit(0)}
process.once('SIGINT',()=>void stop());process.once('SIGTERM',()=>void stop());main().catch(e=>{if(e.code==='MODULE_NOT_FOUND')console.error(e.message.split('\n')[0]);console.error('Demo startup failed: '+e.constructor.name+' / '+(e.code||'none'));console.error(String(e.stack||'').split('\n').filter(l=>l.trim().startsWith('at ')).slice(0,5).join('\n'));process.exitCode=1;void app?.close();void db?.$disconnect()});
