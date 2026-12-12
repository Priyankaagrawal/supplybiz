import json,time,datetime,traceback
from pathlib import Path
from playwright.sync_api import sync_playwright
from common import ROOT,PRIVATE,OUT,CFG,control,captions,encode,media_info,write_manifest
assets=OUT/'assets/admin';assets.mkdir(parents=True,exist_ok=True)
actors=json.loads((PRIVATE/'actors.json').read_text());scenes=[];observations=[]
with sync_playwright() as p:
 browser=p.chromium.launch(executable_path='C:/Program Files/Google/Chrome/Application/chrome.exe',headless=True,args=['--disable-gpu','--no-first-run'])
 context=browser.new_context(viewport={'width':1440,'height':900},record_video_dir=str(ROOT/'build/software-walkthrough/admin-raw'),record_video_size={'width':1440,'height':900},device_scale_factor=1)
 context.add_init_script("(() => { const apply=()=>{if(!document.documentElement)return;let s=document.getElementById('walkthrough-privacy');if(!s){s=document.createElement('style');s.id='walkthrough-privacy';s.textContent='input[name=password],input[name=code]{color:transparent!important;text-shadow:0 0 14px #182638!important}';document.documentElement.appendChild(s)};document.querySelectorAll('dt').forEach(dt=>{if(/Account holder|^Bank$|IFSC|Account ending|PAN ending|UPI ID/.test(dt.textContent||'')){let dd=dt.nextElementSibling;if(dd)dd.style.filter='blur(10px)'}})};new MutationObserver(apply).observe(document,{childList:true,subtree:true});document.addEventListener('DOMContentLoaded',apply);})();")
 page=context.new_page();page.set_default_timeout(20000);start=time.monotonic();origin=f'http://127.0.0.1:{CFG["adminPort"]}'
 def scene(title,caption,dwell=5,screenshot=True):
  page.wait_for_load_state('domcontentloaded');page.wait_for_timeout(650)
  text=page.locator('body').inner_text()
  if any(x in text for x in ['Internal Server Error','Application error:']):raise RuntimeError('Actual Admin screen failed: '+title)
  t=time.monotonic()-start
  shot=None
  if screenshot:
   shot=assets/f'{len(scenes)+1:02d}.png';page.screenshot(path=str(shot),full_page=False)
  page.wait_for_timeout(dwell*1000)
  scenes.append({'start':t,'end':time.monotonic()-start,'title':title,'caption':caption,'screenshot':str(shot.relative_to(ROOT)) if shot else None,'route':page.url.removeprefix(origin),'status':'CAPTURED'})
  observations.append({'screen':title,'route':page.url.removeprefix(origin),'actual':'Live production Admin / isolated API','status':'CAPTURED'})
  write_manifest('admin-scenes',scenes);print('Captured:',title,flush=True)
 def nav(route):
  link=page.locator(f'a[href="{route}"]').first
  if link.count():link.click()
  else:page.goto(origin+route)
  page.wait_for_load_state('networkidle')
 def hide():
  page.evaluate("""()=>{let d=document.createElement('div');d.id='secure-entry';d.style='position:fixed;inset:0;background:#0b1f2a;color:white;z-index:2147483647;display:grid;place-items:center;font:28px sans-serif;pointer-events:none';d.innerText='Secure sign-in details entered privately';document.documentElement.appendChild(d)}""")
 def reveal():page.evaluate("document.getElementById('secure-entry')?.remove()")
 try:
  page.goto(origin+'/login');scene('ADMIN | Secure access','Actual application screens and clicks. Isolated dummy data; this is a development walkthrough, not production certification.')
  hide();page.locator('[name=email]').fill(CFG['adminEmail']);page.locator('[name=password]').fill(CFG['adminPassword']);page.get_by_role('button',name='Continue',exact=True).click();page.wait_for_url('**/totp');reveal()
  scene('ADMIN | Authenticator verification','A separate six-digit authenticator code is required. Passwords, setup keys and codes are never shown.')
  hide();page.locator('[name=code]').fill(control('admin-code')['code']);page.get_by_role('button',name='Verify and sign in').click();page.wait_for_url(origin+'/');reveal()
  scene('ADMIN | Workspace','The Admin controls verification, audited plans, account access, content and platform operations.')
  nav('/dashboard');scene('ADMIN | Dashboard','Recorded Vendor, Customer, order and POS totals. Automatic billing revenue remains unavailable.')
  nav('/kyc');scene('ADMIN | Manual verification queue','This Vendor submitted masked demonstration documents through the real API. Registration/setup are fixture preparation, not recorded UI actions.')
  nav('/kyc/'+actors['kycId']);scene('ADMIN | Review business and private documents','Sensitive bank/PAN fields are blurred. Manual approval is separate from automatic Cashfree checks.')
  page.get_by_role('link',name='Masked Aadhaar front',exact=True).click();page.wait_for_timeout(1500);page.get_by_role('heading',name='Private documents',exact=True).scroll_into_view_if_needed();scene('ADMIN | Audited masked document access','This synthetic document is clearly labelled NOT VALID. Native mobile KYC capture remains screen-protected.')
  form=page.locator('form[action$="/decision"]');form.locator('[name=decision]').select_option('VERIFIED');form.locator('[name=reason]').fill('Demonstration only: manually reviewed masked test documents.');form.get_by_role('button',name='Record decision and notify vendor').click();page.wait_for_load_state('networkidle');scene('ADMIN | Approve and notify','The actual review action persists VERIFIED status, an audit event and an in-app notification. Real provider/push delivery is not claimed.')
  nav('/vendors');page.locator('[name=search]').fill('Sunrise Demo');page.get_by_role('button',name='Search',exact=True).click();scene('ADMIN | Vendor search','Find the demo Vendor and open account details. Lists are backed by the isolated database.')
  nav('/vendors/'+actors['vendorId']);scene('ADMIN | Vendor account controls','Review status, suspension and display badges. Changes are permission checked and audited.')
  nav('/plans');scene('ADMIN | Plan catalogue','BASIC and STANDARD allow untracked orders; BUSINESS and PREMIUM add stock management. Automatic paid checkout is NOT IMPLEMENTED.')
  nav('/plans/vendors/'+actors['vendorId']);scene('ADMIN | Vendor plan before assignment','Manual assignment works without Cashfree keys. No plan is active until an authorized assignment is saved.')
  form=page.locator('form').filter(has=page.locator('#assign-plan'))
  form.locator('#assign-plan').select_option(label=next(x for x in form.locator('#assign-plan option').all_text_contents() if 'BUSINESS' in x.upper()))
  ist=datetime.timezone(datetime.timedelta(hours=5,minutes=30));now=datetime.datetime.now(ist)
  form.locator('#assign-start').fill((now-datetime.timedelta(minutes=5)).strftime('%Y-%m-%dT%H:%M'))
  form.locator('#assign-end').fill((now+datetime.timedelta(days=30)).strftime('%Y-%m-%dT%H:%M'))
  form.locator('#assign-reason').fill('Demonstration: manual BUSINESS allotment; no payment collected.');form.get_by_role('button',name='Assign plan',exact=True).click();page.wait_for_load_state('networkidle');scene('ADMIN | Plan activation','The BUSINESS plan is now manually active. This is allotment, not a successful payment or automated checkout.')
  for route,title,caption in [('/categories','Categories and product types','Review enabled supply/service categories and the product types allowed for each.'),('/customers','Customer accounts','Customer identity and Vendor contact records are separate. Linking requires Customer consent.'),('/reports','Platform reports','Review aggregate reporting and available CSV exports. Recorded value is not proof of cash collection.'),('/cms','Help and legal content','Demo-only legal fixtures unlock isolated testing. Approved production Terms/Privacy are still pending T-189.'),('/config','App configuration','Minimum version and presentation flags are configurable. Flags do not grant permissions or paid plan features.'),('/admins','Staff roles and permissions','SUPER_ADMIN, OPS, FINANCE and SUPPORT have distinct permissions. Initial passwords and authenticator secrets stay private.'),('/privacy','Privacy requests and retention','Identity verification, requester-owned exports and audited holds protect privacy operations.'),('/audit-logs','Immutable audit history','Review the real KYC decision and plan-assignment events generated during this recording.')]:
   nav(route);scene('ADMIN | '+title,caption)
  nav('/cms');page.locator('form').first.locator('[name=question]').fill('How do demo customers pay?');page.locator('form').first.locator('[name=answer]').fill('Customers pay the Vendor directly. Supply Biz records payments and confirmations.');page.locator('form').first.locator('[name=published]').check();page.locator('form').first.get_by_role('button',name='Create FAQ').click();page.wait_for_load_state('networkidle');scene('ADMIN | Publish a help answer','Actual Create FAQ click saved a demo answer. Customer-to-Vendor funds never pass through the platform.')
  nav('/dashboard');scene('ADMIN | Handoff and limitations','Manual verification and plan assignment were performed live. Automatic PAN/DigiLocker, paid checkout and production KMS remain blocked.',dwell=7)
 except Exception as e:
  write_manifest('admin-error',{'type':type(e).__name__,'message':str(e).splitlines()[0][:200],'completedScenes':len(scenes)});raise
 finally:
  source=page.video.path();context.close();browser.close();(PRIVATE/'admin-source.json').write_text(json.dumps({'path':str(source)}));write_manifest('admin-scenes',scenes)
 srt=OUT/'Admin_Workflow.srt';captions(scenes,srt);target=OUT/'Admin_Workflow.mp4';encode(Path(source),target,srt);write_manifest('admin-recording-verification',media_info(target));print('Actual Admin video encoded.',flush=True)
