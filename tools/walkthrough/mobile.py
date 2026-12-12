import subprocess,time,re,xml.etree.ElementTree as ET,json,urllib.parse,os
from pathlib import Path
from common import ROOT,OUT,FFMPEG,control,write_manifest,captions,encode,media_info
ADB='C:/Users/DELL/AppData/Local/Android/Sdk/platform-tools/adb.exe';SERIAL=os.getenv('WALKTHROUGH_ANDROID_SERIAL','emulator-5582')
def adb(*args,timeout=25):
 r=subprocess.run([ADB,'-s',SERIAL,*args],capture_output=True,timeout=timeout)
 if r.returncode:raise RuntimeError('Android command failed: '+args[0])
 return r.stdout

def nodes():
 adb('shell','uiautomator','dump','/sdcard/walkthrough-window.xml')
 return list(ET.fromstring(adb('exec-out','cat','/sdcard/walkthrough-window.xml')).iter('node'))
def label(n):return n.get('text') or n.get('content-desc') or ''
def center(n):
 x1,y1,x2,y2=map(int,re.findall(r'\d+',n.get('bounds','')));return (x1+x2)//2,(y1+y2)//2

def tap(text,exact=True,scroll=True):
 for attempt in range(5 if scroll else 1):
  ns=nodes();found=[n for n in ns if (label(n)==text if exact else text.lower() in label(n).lower())]
  found=[n for n in found if n.get('bounds')!='[0,0][0,0]']
  if found:
   x,y=center(found[-1]);adb('shell','input','tap',str(x),str(y));time.sleep(1);return
  if scroll:adb('shell','input','swipe','240','785','240','340','450');time.sleep(.4)
 raise RuntimeError('Control not found: '+text)
def field(index,value,ns=None,hide=True):
 edits=[n for n in (ns or nodes()) if n.get('class')=='android.widget.EditText'];n=edits[index];x,y=center(n);adb('shell','input','tap',str(x),str(y))
 time.sleep(1)
 if n.get('text'):
  adb('shell','input','keyevent','KEYCODE_MOVE_END');adb('shell','input','keyevent',*(['KEYCODE_DEL']*len(n.get('text'))))
 adb('shell','input','text',str(value).replace(' ','%s'))
 time.sleep(.7)
 if hide:adb('shell','input','keyevent','4')
 time.sleep(.6)
def back():adb('shell','input','keyevent','4');time.sleep(1)
def screenshot(target):
 ns=nodes();texts=' '.join(label(n) for n in ns)
 if not any(n.get('package')=='in.supplybiz.mobile.dev' for n in ns):raise RuntimeError('The recording app is not in the foreground')
 if 'Verify mobile number' in texts and any(n.get('class')=='android.widget.EditText' and n.get('text') for n in ns):raise RuntimeError('OTP screenshot prevented')
 data=adb('exec-out','screencap','-p');target.write_bytes(data)
class MobileFilm:
 def __init__(self,role):
  self.role=role;self.parts=[];self.scenes=[];self.current=None;self.base=0;self.assets=OUT/'assets'/role.lower();self.assets.mkdir(parents=True,exist_ok=True)
  self.stateFile=ROOT/'build/software-walkthrough'/f'{role.lower()}-film-state.json'
  if self.stateFile.exists():
   saved=json.loads(self.stateFile.read_text());self.parts=[Path(x) for x in saved['parts']];self.base=saved['base'];self.scenes=saved['scenes']
 def start(self):
  name=f'/sdcard/walkthrough-{self.role.lower()}-{len(self.parts)}.mp4';self.remote=name
  self.current=subprocess.Popen([ADB,'-s',SERIAL,'shell','screenrecord','--size','480x960','--bit-rate','4000000','--time-limit','180',name],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL);self.started=time.monotonic()
 def pause(self):
  if not self.current:return
  pid=adb('shell','pidof','screenrecord').decode().strip()
  if re.fullmatch(r'[\d ]+',pid):adb('shell','kill','-2',*pid.split())
  try:self.current.wait(timeout=15)
  except subprocess.TimeoutExpired:self.current.terminate()
  file=ROOT/'build/software-walkthrough'/f'{self.role.lower()}-{len(self.parts)}.mp4';adb('pull',self.remote,str(file),timeout=40);adb('shell','rm',self.remote)
  probe=subprocess.run([FFMPEG,'-hide_banner','-i',str(file)],capture_output=True,text=True,encoding='utf-8',errors='replace')
  match=re.search(r'Duration: (\d+):(\d+):(\d+\.\d+)',probe.stderr)
  if not match:raise RuntimeError('Recorded segment has no duration')
  duration=int(match[1])*3600+int(match[2])*60+float(match[3])
  for s in self.scenes:
   if s.get('part')==len(self.parts):s['end']=min(s['end'],self.base+duration)
  self.parts.append(file);self.base+=duration;self.current=None
  self.stateFile.write_text(json.dumps({'parts':[str(p) for p in self.parts],'base':self.base,'scenes':self.scenes},indent=2))
 def scene(self,title,caption,dwell=5):
  if self.current and time.monotonic()-self.started>145:self.pause();self.start()
  if not self.current:self.start()
  t=self.base+time.monotonic()-self.started;shot=self.assets/f'{len(self.scenes)+1:02d}.png';screenshot(shot);time.sleep(dwell)
  self.scenes.append({'start':t,'end':self.base+time.monotonic()-self.started,'localStart':t-self.base,'localEnd':time.monotonic()-self.started,'part':len(self.parts),'title':self.role+' | '+title,'caption':caption,'screenshot':shot.relative_to(ROOT).as_posix(),'status':'CAPTURED','source':'Actual Android application / isolated real API'})
  write_manifest(self.role.lower()+'-scenes',self.scenes);print('Captured:',self.role,title,flush=True)
 def finish(self):
  self.pause();listing=ROOT/'build/software-walkthrough'/f'{self.role.lower()}-concat.txt';listing.write_text(''.join("file '"+p.as_posix()+"'\n" for p in self.parts));joined=listing.with_suffix('.mp4')
  with listing.with_suffix('.log').open('w') as f:subprocess.run([FFMPEG,'-y','-f','concat','-safe','0','-i',str(listing),'-c','copy',str(joined)],stdout=f,stderr=f,check=True)
  srt=OUT/(self.role.title()+'_Workflow.srt');captions(self.scenes,srt);target=OUT/(self.role.title()+'_Workflow.mp4');encode(joined,target,srt);write_manifest(self.role.lower()+'-recording-verification',media_info(target))
def login(film,number):
 film.scene('Registration and sign-in','The same mobile-number and OTP flow creates new accounts and signs in existing accounts. These are pre-created dummy recording accounts.')
 field(0,number)
 consent=[n for n in nodes() if n.get('class')=='android.widget.CheckBox']
 if not consent or consent[0].get('checked')!='true':tap('I accept the Terms and Privacy Policy.')
 tap('Send OTP')
 for _ in range(20):
  if any('Verify mobile number' in label(n) for n in nodes()):break
  time.sleep(2)
 else:raise RuntimeError('OTP screen did not open; no code will be entered')
 film.scene('OTP verification','A six-digit code is required. The demo captures OTP delivery locally; no real SMS delivery is claimed. Code entry is omitted from recording.',dwell=4)
 film.pause();code=control('otp?mobile='+urllib.parse.quote('+91'+number,safe=''))['code']
 if not code or not re.fullmatch(r'\d{6}',code):raise RuntimeError('Private demo code unavailable')
 field(0,code,hide=False);time.sleep(3)
 # Resume only after the OTP screen no longer exists, never record a filled code field.
 for _ in range(15):
  current=nodes()
  if not any('Verify mobile number' in label(n) for n in current) and any('in.supplybiz.mobile.dev'==n.get('package') for n in current) and not any(label(n)=='Sign in' for n in current):break
  time.sleep(2)
 else:raise RuntimeError('OTP did not complete; recording stays paused')
 film.start()
if __name__=='__main__':
 import sys
 sys.stdout.reconfigure(encoding='utf-8')
 if '--inspect' in sys.argv:
  for n in nodes():
   if label(n):print(label(n)[:100],n.get('bounds'),n.get('class'))
