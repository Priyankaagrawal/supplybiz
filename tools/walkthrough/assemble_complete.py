# Assemble actual recordings only; never synthesize missing role footage.
from common import *
roles=['Vendor','Customer','Admin'];files=[OUT/(r+'_Workflow.mp4') for r in roles]
missing=[p.name for p in files if not p.exists()]
if missing:raise SystemExit('Complete walkthrough NOT CREATED. Actual footage missing: '+', '.join(missing))
for p in files:
 if media_info(p)['decodeExit']!=0:raise SystemExit('Unreadable recording: '+p.name)
vendor=json.loads((OUT/'vendor-edited-scenes.json').read_text());customer=json.loads((OUT/'customer-edited-scenes.json').read_text())
def return_point(scenes):
 points=[s['start']*1.25 for s in scenes if 'Registration and sign-in' in s['title']]
 if len(points)!=2:raise RuntimeError('Review role-switch sequence before assembly')
 return points[1]
vsplit=return_point(vendor);csplit=return_point(customer)
folder=ROOT/'build/software-walkthrough/complete-edited';folder.mkdir(exist_ok=True)
# Show Admin verification/plan preparation before operations, then interleave
# the real Customer order and Vendor action in their actual business sequence.
plan=[('Admin',0,None),('Vendor',0,vsplit),('Customer',0,csplit),('Vendor',vsplit,None),('Customer',csplit,None)]
chunks=[];sequence=[]
for i,(role,start,end) in enumerate(plan):
 source=OUT/(role+'_Workflow.mp4');chunk=folder/f'{i:02}.mp4'
 if start==0 and end is None:
  chunks.append(source);sequence.append({'role':role,'source':source.relative_to(ROOT).as_posix(),'sourceStartSeconds':start,'sourceEndSeconds':end});continue
 cmd=[FFMPEG,'-hide_banner','-y','-ss',str(start),'-i',str(source)]
 if end is not None:cmd+=['-t',str(end-start)]
 cmd+=['-an','-c:v','libx264','-threads','2','-preset','ultrafast','-crf','20','-pix_fmt','yuv420p','-r','25',str(chunk)]
 with (folder/f'{i:02}.log').open('w') as log:subprocess.run(cmd,stdout=log,stderr=log,check=True)
 chunks.append(chunk);sequence.append({'role':role,'source':source.relative_to(ROOT).as_posix(),'sourceStartSeconds':start,'sourceEndSeconds':end})
write_manifest('complete-sequence',sequence)
listing=ROOT/'build/software-walkthrough/complete-inputs.txt';listing.write_text(''.join("file '"+p.as_posix()+"'\n" for p in chunks))
target=OUT/'Complete_Software_Walkthrough.mp4'
with (ROOT/'build/software-walkthrough/assemble.log').open('w') as f:subprocess.run([FFMPEG,'-y','-f','concat','-safe','0','-i',str(listing),'-c','copy','-movflags','+faststart',str(target)],stdout=f,stderr=f,check=True)
write_manifest('complete-recording-verification',media_info(target));print('Actual role footage assembled. Human privacy/sequence/coverage review is still required; filename alone does not certify full feature coverage.')
