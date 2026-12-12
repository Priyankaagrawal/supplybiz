# Keep the emulator launcher supervised and retain its real exit code.
import subprocess,os,json,time,datetime
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2];OUT=ROOT/'build/software-walkthrough';sdk=Path('C:/Users/DELL/AppData/Local/Android/Sdk');build=ROOT/'apps/mobile/build'
env=dict(os.environ,ANDROID_AVD_HOME=str(build/'t170-avds'),ANDROID_SDK_ROOT=str(sdk),ANDROID_EMULATOR_HOME=str(build/'t170-emulator-home'),ANDROID_USER_HOME=str(build/'t170-emulator-home'))
args=[str(sdk/'emulator/emulator.exe'),'-avd','SupplyBizT170','-no-snapshot','-no-window','-no-audio','-no-boot-anim','-gpu','host','-feature','-Vulkan','-memory','1536','-cores','2','-port','5582','-verbose']
with (OUT/'emulator-supervised.stdout.log').open('w') as stdout,(OUT/'emulator-supervised.stderr.log').open('w') as stderr:
 proc=subprocess.Popen(args,env=env,stdout=stdout,stderr=stderr,creationflags=subprocess.CREATE_NO_WINDOW);start=time.monotonic()
 (OUT/'emulator-supervised.json').write_text(json.dumps({'pid':proc.pid,'serial':'emulator-5582','renderer':'host','startedAt':datetime.datetime.now(datetime.timezone.utc).isoformat(),'status':'RUNNING'}))
 code=proc.wait();result={'pid':proc.pid,'exitCode':code,'elapsedSeconds':round(time.monotonic()-start,1),'renderer':'host','status':'EXITED'}
 (OUT/'emulator-exit.json').write_text(json.dumps(result,indent=2));print(json.dumps(result),flush=True)
