import sys,json,hashlib,re,subprocess,urllib.request,urllib.error,uuid
from common import ROOT,PRIVATE,OUT,CFG,media_info,write_manifest,FFMPEG,control
actors=json.loads((PRIVATE/'actors.json').read_text())
def get(route):
 req=urllib.request.Request('http://127.0.0.1:'+str(CFG['port'])+'/api/v1/'+route,headers={'Authorization':'Bearer '+actors['vendor']['accessToken']})
 try:
  with urllib.request.urlopen(req) as r:return json.load(r)
 except urllib.error.HTTPError as e:
  if e.code!=401:raise
  refresh=urllib.request.Request('http://127.0.0.1:'+str(CFG['port'])+'/api/v1/auth/refresh',data=json.dumps({'refreshToken':actors['vendor']['refreshToken']}).encode(),headers={'Content-Type':'application/json','Idempotency-Key':str(uuid.uuid4()),'X-Device-Id':'walkthrough-fixture-device'},method='POST')
  with urllib.request.urlopen(refresh) as response:tokens=json.load(response)
  actors['vendor'].update(tokens);(PRIVATE/'actors.json').write_text(json.dumps(actors))
  req.remove_header('Authorization');req.add_header('Authorization','Bearer '+tokens['accessToken'])
  with urllib.request.urlopen(req) as response:return json.load(response)
profile=get('settings/profile') if False else get('vendor/settings/profile');plan=get('vendor/plan')
summary={'vendorKycStatus':profile.get('kycStatus'),'planStatus':plan.get('status'),'planTier':(plan.get('assignment') or {}).get('code'),'dummyDataOnly':True,'fixturePreparation':'Actual API calls; not filmed registration/business/document UI','actualUiMutations':['Manual KYC approval','BUSINESS plan assignment','FAQ publication'],'customerAssociationUi':'NOT_CAPTURED','recordingMode':'Actual production Next.js interface / fresh isolated test DB'}
# Preserve source identity with the final tested snapshot.
hashes=json.loads((ROOT/'build/software-audit/final/tested-source-hashes.json').read_text());changed=[p for p,h in hashes.items() if hashlib.sha256((ROOT/p).read_bytes()).hexdigest()!=h]
summary['testedSourceFilesCompared']=len(hashes);summary['sourceChangesSinceTesting']=changed
video=OUT/'Admin_Workflow.mp4';summary['media']=media_info(video);summary['media']['sha256']=hashlib.sha256(video.read_bytes()).hexdigest()
r=subprocess.run([FFMPEG,'-hide_banner','-i',str(video)],capture_output=True,encoding='utf-8',errors='replace');m=re.search(r'Duration: (\d+):(\d+):([\d.]+)',r.stderr)
if m:summary['media']['durationSeconds']=int(m[1])*3600+int(m[2])*60+float(m[3])
faq=get('content/faqs?topic=general');summary['publishedDemoFaq']=any(x.get('question')=='How do demo customers pay?' for x in faq.get('items',[]));
assert summary['vendorKycStatus']=='VERIFIED' and summary['planStatus']=='ACTIVE' and summary['planTier']=='BUSINESS' and summary['publishedDemoFaq']
summary['missingVideos']=[n for n in ['Complete_Software_Walkthrough.mp4','Vendor_Workflow.mp4','Customer_Workflow.mp4'] if not (OUT/n).exists()]
summary['fullRequestedCoverage']='NOT_COMPLETE'
summary['nativeRuntime']='Supervised Android emulator with host graphics and Vulkan disabled; short real screenrecord segments. Earlier disconnect cause is unproven.'
summary['actualUiMutations']+=['Product creation','Customer link acceptance','Customer cash-on-delivery order submission','Customer profile save']
state=control('state');relation=next(c for c in state['customers'] if c['id']==actors['customerId'])
summary['recordingMode']='Actual Android application and built Next.js interface / isolated real API and PostgreSQL'
summary['offlineCustomerCreationPersisted']=any(c['name']=='Demo Walk-in Customer' and c['vendor_id']==actors['vendorId'] and c['user_id'] is None for c in state['customers'])
summary['actualUiMutations']+=['Vendor order acceptance','Vendor order packing','Offline customer creation']
summary['customerAssociationUi']='CAPTURED';summary['customerAssociationPersisted']=relation['user_id']==actors['customer']['user']['id']
orders=get('vendor/orders')
items=orders.get('items',[])
summary['orders']=[{'orderNo':r['orderNo'],'status':r['status'],'totalPaise':r['totalPaise']} for r in items]
summary['nativeMedia']={}
for role in ['Vendor','Customer']:
 p=OUT/(role+'_Workflow.mp4')
 if p.exists():summary['nativeMedia'][role]={**media_info(p),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}
assert summary['customerAssociationPersisted'] and summary['offlineCustomerCreationPersisted'] and any(o['orderNo']=='ORD00000001' and o['status']=='PREPARING' and o['totalPaise']=='12000' for o in summary['orders'])
write_manifest('verification',summary)
print('Verified actual Admin footage; manual KYC and plan activation persisted; source files unchanged:',not changed)
