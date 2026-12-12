// Test-fixture configuration through the actual API; no application bypass.
const fs=require('fs'),path=require('path'),crypto=require('crypto');
const root=path.resolve(__dirname,'../..'),dir=path.join(root,'build/software-walkthrough/private');
const cfg=JSON.parse(fs.readFileSync(path.join(dir,'runtime.json'))),actors=JSON.parse(fs.readFileSync(path.join(dir,'actors.json'))),base=`http://127.0.0.1:${cfg.port}`;
async function call(method,route,body,token){const r=await fetch(base+'/api/v1/'+route,{method,headers:{'Content-Type':'application/json','Idempotency-Key':crypto.randomUUID(),'X-Device-Id':'walkthrough-fixture-device',...(token?{Authorization:'Bearer '+token}:{})},...(body===undefined?{}:{body:JSON.stringify(body)})});const data=await r.json();if(!r.ok)throw Error(route+' '+r.status+' '+data.code);return data}
(async()=>{
 const mobile=actors.vendor.mobile;let login=actors.vendor,profile;
 try{profile=await call('GET','vendor/settings/profile',undefined,login.accessToken)}catch{
 await call('POST','auth/otp/send',{mobile,channel:'SMS'});
 const r=await fetch(base+'/_walkthrough/otp?mobile='+encodeURIComponent('+91'+mobile),{headers:{'x-walkthrough-capability':cfg.capability}});
 const code=(await r.json()).code;
 login=await call('POST','auth/otp/verify',{mobile,code,device:{platform:'ANDROID'},consent:{termsVersion:'walkthrough-test-v1',privacyVersion:'walkthrough-test-v1'}});
 actors.vendor={...login,mobile};fs.writeFileSync(path.join(dir,'actors.json'),JSON.stringify(actors));
 profile=await call('GET','vendor/settings/profile',undefined,login.accessToken);
 }
 const updated=await call('PUT','vendor/settings/delivery',{version:profile.settings.version,deliveryChargePaise:0,minOrderPaise:0,timeSlots:['07:00-09:00'],acceptingToday:true,sameDayCutoff:'21:00'},login.accessToken);
 fs.writeFileSync(path.join(root,'walkthroughs/demo-delivery-preparation.json'),JSON.stringify({source:'Actual settings API; not filmed UI entry',timeSlots:updated.settings.timeSlots,deliveryChargePaise:updated.settings.deliveryChargePaise}));
 console.log('Demo delivery slot configured through actual API. No credentials logged.');
})().catch(e=>{console.error(e.message);process.exitCode=1});
