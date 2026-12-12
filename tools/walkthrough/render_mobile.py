"""Edit real native recordings into concise chapters; no mock/still footage."""
import sys,json,re,subprocess
from common import *
role=sys.argv[1].upper()
state=json.loads((ROOT/'build/software-walkthrough'/f'{role.lower()}-film-state.json').read_text())
parts=[Path(p) for p in state['parts']]
scenes=state['scenes']
if role=='CUSTOMER' and len(scenes)>1 and all('Registration and sign-in' in s['title'] for s in scenes[:2]):
 scenes=scenes[1:]  # Exclude the first failed navigation take.
if role=='VENDOR':
 # Chapters recorded before per-part timing metadata was introduced.
 legacy=[0,0,1,1,2,3,4,5,6,6,6]
 for s,p in zip(scenes,legacy):s.setdefault('part',p)
def duration(path):
 r=subprocess.run([FFMPEG,'-hide_banner','-i',str(path)],capture_output=True,text=True,encoding='utf-8',errors='replace')
 m=re.search(r'Duration: (\d+):(\d+):(\d+\.\d+)',r.stderr)
 if not m:raise ValueError('Unreadable native source')
 return int(m[1])*3600+int(m[2])*60+float(m[3])
lengths=[duration(p) for p in parts]
edited=[];clips=[];offset=0
folder=ROOT/'build/software-walkthrough'/f'{role.lower()}-edited';folder.mkdir(exist_ok=True)
for i,s in enumerate(scenes):
 part=s['part'];src=parts[part];d=lengths[part]
 hold=0
 # Android may omit repeated frames on a motionless screen. Preserve a short
 # reading hold of its actual final captured frame; never invent interaction.
 if d<3 and 'localEnd' in s and s.get('localStart',0)<1:
  hold=max(0,s['localEnd']-d);d+=hold
 if 'localStart' in s:
  a=s['localStart'];b=min(d,s['localEnd'])
 else:
  # Screenshot save time anchors the older native chapters to their own
  # screenrecord file (both clocks are local); compensate UI-dump latency.
  shot=ROOT/s['screenshot'];b=min(d,d-(src.stat().st_mtime-shot.stat().st_mtime)+5)
  a=max(0,b-(s['end']-s['start']))
 start=max(0,a-s.get('leadIn',3.5));end=min(d,b+.25)
 if end-start<3:raise ValueError(f'Chapter {i} ({s["title"]}, part {part}) has insufficient real footage: {start:.2f}..{end:.2f} / {d:.2f}')
 clip=folder/f'{i:02}.mp4'
 cmd=[FFMPEG,'-hide_banner','-y','-ss',str(start),'-i',str(src),'-t',str(end-start),'-an']
 if hold:cmd+=['-vf',f'tpad=stop_mode=clone:stop_duration={hold}']
 cmd+=['-c:v','libx264','-threads','2','-preset','veryfast','-crf','20','-pix_fmt','yuv420p','-r','25',str(clip)]
 with (folder/f'{i:02}.log').open('w') as log:subprocess.run(cmd,stdout=log,stderr=log,check=True)
 actual=duration(clip)
 edited.append({**s,'start':offset,'end':offset+actual,'sourceFile':src.relative_to(ROOT).as_posix(),'sourceIn':start,'sourceOut':end})
 offset+=actual;clips.append(clip)
listing=folder/'concat.txt';listing.write_text(''.join("file '"+p.as_posix()+"'\n" for p in clips))
joined=folder/'joined.mp4'
subprocess.run([FFMPEG,'-hide_banner','-y','-f','concat','-safe','0','-i',str(listing),'-c','copy',str(joined)],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,check=True)
srt=OUT/(role.title()+'_Workflow.srt');captions(edited,srt)
target=OUT/(role.title()+'_Workflow.mp4');encode(joined,target,srt)
write_manifest(role.lower()+'-edited-scenes',edited)
proof=media_info(target);proof['chapters']=len(edited);proof['source']='Actual Android screenrecord; dead time trimmed; no still/mock footage'
write_manifest(role.lower()+'-recording-verification',proof)
print(role,proof)
