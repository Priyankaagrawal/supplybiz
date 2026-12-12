"""Add an introduction over real captured Customer dashboard footage."""
from common import *
raw=ROOT/'build/software-walkthrough/customer-edited/02.mp4'
intro=ROOT/'build/software-walkthrough/complete-intro.mp4'
info=media_info(raw)
if info['decodeExit']!=0:raise RuntimeError('Actual dashboard footage unavailable')
scene={'start':0,'end':info['durationSeconds'],'title':'SUPPLY BIZ | One platform for Vendors and Customers','caption':'Vendors manage products, customers and supply. Customers discover Vendors, order essentials and track updates. Admin manages verification and plans. This walkthrough uses actual software and dummy test data.'}
srt=ROOT/'build/software-walkthrough/complete-intro.srt';captions([scene],srt);encode(raw,intro,srt)
sequence=json.loads((OUT/'complete-sequence.json').read_text())
if sequence and sequence[0]['role']=='Overview':raise RuntimeError('Overview already assembled')
intro_info=media_info(intro)
sequence.insert(0,{'role':'Overview','source':intro.relative_to(ROOT).as_posix(),'sourceStartSeconds':0,'sourceEndSeconds':intro_info['durationSeconds']})
listing=ROOT/'build/software-walkthrough/complete-inputs.txt'
listing.write_text("file '"+intro.as_posix()+"'\n"+listing.read_text())
target=OUT/'Complete_Software_Walkthrough.mp4'
with (ROOT/'build/software-walkthrough/overview-concat.log').open('w') as log:
 subprocess.run([FFMPEG,'-hide_banner','-y','-f','concat','-safe','0','-i',str(listing),'-c','copy','-movflags','+faststart',str(target)],stdout=log,stderr=log,check=True)
proof=media_info(target)
if proof['decodeExit']!=0:raise RuntimeError('Combined video decode failed')
write_manifest('complete-sequence',sequence);write_manifest('complete-recording-verification',proof)
print('Actual-screen overview added; combined decode passed.',proof)
