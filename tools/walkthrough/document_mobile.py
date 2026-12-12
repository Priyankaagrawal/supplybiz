"""Export current actual-screen evidence, with explicit coverage gaps."""
import ast,json,html,hashlib
from pathlib import Path
from playwright.sync_api import sync_playwright
from common import *
def esc(v):return html.escape(str(v))
def clock(v):
 n=int(v*1.25);return f'{n//60:02}:{n%60:02}'
groups={}
for role in ['Vendor','Customer','Admin']:
 name=role.lower()+('-scenes' if role=='Admin' else '-edited-scenes')+'.json'
 groups[role]=json.loads((OUT/name).read_text())
flows=[]
tree=ast.parse((ROOT/'tools/walkthrough/document.py').read_text(encoding='utf-8'))
for node in tree.body:
 if isinstance(node,ast.Assign) and any(isinstance(t,ast.Name) and t.id=='flows' for t in node.targets):flows=ast.literal_eval(node.value)
flows=[(t,v.replace('This native interaction was not captured here.','The native recording captures explicit linking, order submission and the shared order status. See the chapter evidence for the exact actions filmed.')) for t,v in flows]
gaps='Fresh account creation, protected onboarding/KYC entry, automatic PAN/DigiLocker, paid plan checkout, recurring request/approval/generation, full fulfilment and payment settlement, and every modal/failure branch are not all demonstrated. Automatic KYC/paid checkout remain unimplemented; production KMS and approved legal/support content remain pending. This is an actual-screen walkthrough, not full release or feature-completion certification.'
manifest={'date':'2026-12-10','status':'ACTUAL_ROLE_VIDEOS_CREATED_WITH_COVERAGE_GAPS','fullRequestedCoverage':'NOT_COMPLETE','videos':{},'limitations':gaps,'normalApplicationData':'Unchanged; isolated supplybiz_walkthrough_20261210_test database','privacy':'Dummy data only; OTP entry excluded; native FLAG_SECURE preserved; private runtime files excluded'}
verified=json.loads((OUT/'verification.json').read_text())
for role,scenes in groups.items():
 p=OUT/(role+'_Workflow.mp4');proof=verified['media'] if role=='Admin' else verified['nativeMedia'][role]
 if proof['decodeExit']!=0 or proof['sha256']!=hashlib.sha256(p.read_bytes()).hexdigest():raise RuntimeError('Final video differs from verified export: '+role)
 manifest['videos'][p.name]={**proof,'status':'CREATED','chapters':len(scenes),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'format':'1920x1080 / 25fps / readable English captions / actual moving UI'}
p=OUT/'Complete_Software_Walkthrough.mp4'
if p.exists():
 proof=json.loads((OUT/'complete-recording-verification.json').read_text())
 if proof['decodeExit']!=0:raise RuntimeError('Combined video failed decode')
 manifest['videos'][p.name]={**proof,'status':'CREATED_COMPILATION_WITH_COVERAGE_GAPS','sha256':hashlib.sha256(p.read_bytes()).hexdigest()}
for role in ['Vendor','Customer']:
 proof=json.loads((OUT/(role.lower()+'-portrait-verification.json')).read_text())
 p=OUT/(role+'_Mobile_Walkthrough.mp4')
 if proof['decodeExit']!=0 or proof['sha256']!=hashlib.sha256(p.read_bytes()).hexdigest():raise RuntimeError('Portrait video differs from verified export')
 manifest['videos'][p.name]={**proof,'status':'CREATED','format':'720x1600 portrait / 25fps / phone-readable English captions / actual Android footage'}
write_manifest('DELIVERABLES',manifest)
rows=json.loads((ROOT/'build/software-audit/phase2/screen-inventory.json').read_text())
seq=['# Screen sequence and actual recording coverage','','10 December 2026. Actual Android Vendor/Customer footage and actual browser Admin footage. Captions identify prepared fixtures and screen tours.','',''+gaps,'']
sequence=json.loads((OUT/'complete-sequence.json').read_text())
seq+=['## Combined walkthrough sequence','','| Compilation time | Role | Source video range |','|---|---|---|']
offset=0
for segment in sequence:
 name=Path(segment['source']).name
 end=segment['sourceEndSeconds']
 if end is None:end=manifest['videos'][name]['durationSeconds']
 length=end-segment['sourceStartSeconds']
 def seconds(v):
  n=int(v);return f'{n//60:02}:{n%60:02}'
 seq.append(f'| {seconds(offset)}–{seconds(offset+length)} | {segment["role"]} | {name}: {seconds(segment["sourceStartSeconds"])}–{seconds(end)} |')
 offset+=length
seq.append('')
for role,scenes in groups.items():
 seq+=['## '+role+' video sequence','','| Time | Screen | Explanation | Screenshot |','|---|---|---|---|']
 for s in scenes:
  cells=[clock(s['start'])+'–'+clock(s['end']),s['title'],s['caption'],s.get('screenshot','')]
  seq.append('| '+' | '.join(str(x).replace('|','/').replace('\n',' ') for x in cells)+' |')
 seq.append('')
seq+=['## Complete source screen inventory','','This preserves all 112 audited entries. A related filmed chapter is evidence of the displayed screen/action only; it does not verify every interaction or error state.','','| ID | Screen | Navigation | Fields | Actions | Evidence status |','|---|---|---|---|---|---|']
for r in rows:
 status='Source inventory; compare actual chapters above; exhaustive filming not certified'
 if r.get('status') in ['REMOVED','DEFERRED'] or r.get('state')=='absent':status='Removed/deferred in existing decisions'
 seq.append('| '+' | '.join(str(x).replace('|','/').replace('\n',' ') for x in [r['id'],r['name'],r['route'],r['fields'],r['actions'],status])+' |')
(ROOT/'Screen_Sequence.md').write_text('\n'.join(seq)+'\n',encoding='utf-8')
doc=['# Final software walkthrough documentation','','Actual running application recordings, 10 December 2026. Mobile capture resumed successfully on the supervised Android emulator. Existing application source and business logic were not changed for recording.','','## Generated videos','','| File | Chapters | Evidence |','|---|---|---|']
for role,scenes in groups.items():doc.append(f'| [walkthroughs/{role}_Workflow.mp4](walkthroughs/{role}_Workflow.mp4) | {len(scenes)} | Actual UI interactions, dummy test accounts, burned English captions |')
doc+=['| [walkthroughs/Complete_Software_Walkthrough.mp4](walkthroughs/Complete_Software_Walkthrough.mp4) | Role compilation | Existing actual role footage; limitations below apply |','','[Software_Flow_Document.pdf](Software_Flow_Document.pdf) contains the actual chapter screenshots and workflow explanations. [Screen_Sequence.md](Screen_Sequence.md) includes timestamps and the full source screen inventory.','','## Actual actions and preparation','','Admin footage records manual KYC approval, BUSINESS plan assignment/activation and FAQ publication. Mobile footage records sign-in/private OTP verification, product creation, explicit Customer link acceptance, cart/bill review, cash-on-delivery order submission and profile save. Other screens are tours unless their chapter states a saved action. The same dummy relationship and order are used across roles.','','Dummy accounts, onboarding business data, masked documents and an initial Vendor contact were prepared through the actual API before filming. A delivery slot was configured through the actual settings API between cart and bill review. These preparations are not represented as filmed UI entry. Local test OTP delivery is used; real SMS is not claimed. No real money is collected.','','## Coverage limits','',gaps,'','Do not share build/software-walkthrough/private, raw logs, browser state or private runtime configuration. Share only the listed final documents, MP4/SRT files, manifests and selected dummy screenshot assets.','','## Architecture and business rules','']
doc[doc.index('## Actual actions and preparation'):doc.index('## Actual actions and preparation')]=['Phone-friendly 720×1600 portrait versions: [Vendor_Mobile_Walkthrough.mp4](walkthroughs/Vendor_Mobile_Walkthrough.mp4) and [Customer_Mobile_Walkthrough.mp4](walkthroughs/Customer_Mobile_Walkthrough.mp4). They contain the same role chapters and privacy omissions as the landscape versions.','','The shared order demonstration includes Vendor acceptance/packing, Customer visibility of PREPARING and a separately created offline customer contact. See the timestamped chapters and persisted-state evidence.','']
for t,v in flows:doc+=['### '+t,'',v,'']
doc+=['## Recording and verification','','The test emulator uses an isolated AVD, hardware graphics with Vulkan disabled, and short native screenrecord segments. An idle Gradle daemon was stopped to reduce memory pressure; no user browser/IDE or normal API process was stopped. This improved stability does not prove the cause of the previous emulator disconnect.','','Customer OTP navigation initially failed to advance; a clean app relaunch succeeded. Failed/private-entry takes are excluded from final edits. This observation is recorded as a follow-up reliability concern rather than a repaired application bug.','','Each final movie is fully decoded by FFmpeg; hashes and chapter counts are saved in walkthroughs/DELIVERABLES.json. Representative encoded frames and actual screenshots are inspected. Prior regression evidence remains in FINAL_TESTING_REPORT.md; these recording checks do not substitute for production provider verification.','','Reproduction tools and privacy steps: [tools/walkthrough/README.md](tools/walkthrough/README.md).']
(ROOT/'FINAL_SOFTWARE_DOCUMENTATION.md').write_text('\n'.join(doc)+'\n',encoding='utf-8')
css='@page{size:A4 landscape;margin:12mm}body{font:11pt Segoe UI,Arial;color:#203340;line-height:1.4}section{break-after:page}h1,h2{color:#963f26}img{display:block;max-width:260mm;max-height:140mm;margin:8px auto}.note{background:#fff0dc;padding:12px}table{border-collapse:collapse;width:100%;font-size:9pt}td,th{border:1px solid #ddd;padding:6px}'
parts=['<!doctype html><html><head><meta charset="utf-8"><style>'+css+'</style></head><body><section><h1>Supply Biz</h1><h2>Actual Software Walkthrough</h2><p>Vendor · Customer · Admin | 10 December 2026</p><p>Actual running applications, live interactions, safe dummy data and readable captions.</p><div class="note">'+esc(gaps)+'</div><p>See the role videos and timestamped screen sequence. Prepared fixtures are explicitly distinguished from filmed actions.</p></section>']
for i in range(0,len(flows),3):
 parts.append('<section><h2>Workflows and business rules</h2>')
 for t,v in flows[i:i+3]:parts.append('<h3>'+esc(t)+'</h3><p>'+esc(v)+'</p>')
 parts.append('</section>')
for role,scenes in groups.items():
 for s in scenes:
  shot=ROOT/s['screenshot'].replace('\\','/')
  parts.append('<section><h2>'+esc(s['title'])+'</h2><p>'+esc(role+'_Workflow.mp4 · '+clock(s['start'])+'–'+clock(s['end']))+'</p><p>'+esc(s['caption'])+'</p><img src="'+shot.as_uri()+'"><small>Actual application screenshot · isolated test API · dummy data · protected screens preserved</small></section>')
for i in range(0,len(rows),14):
 parts.append('<section><h2>Full source screen inventory</h2><p>Inventory is not exhaustive filming certification. See actual chapters for captured evidence.</p><table><tr><th>ID</th><th>Screen</th><th>Navigation</th></tr>')
 for r in rows[i:i+14]:parts.append('<tr>'+''.join('<td>'+esc(r[k])+'</td>' for k in ['id','name','route'])+'</tr>')
 parts.append('</table></section>')
parts.append('</body></html>');pagefile=ROOT/'build/software-walkthrough/flow-document.html';pagefile.write_text(''.join(parts),encoding='utf-8')
with sync_playwright() as p:
 browser=p.chromium.launch(executable_path='C:/Program Files/Google/Chrome/Application/chrome.exe',headless=True,args=['--disable-gpu'])
 page=browser.new_page();page.goto(pagefile.as_uri());page.wait_for_load_state('networkidle');page.pdf(path=str(ROOT/'Software_Flow_Document.pdf'),format='A4',landscape=True,print_background=True);browser.close()
print('Updated PDF, sequence, final documentation and manifest. Full requested coverage remains NOT_COMPLETE.')
