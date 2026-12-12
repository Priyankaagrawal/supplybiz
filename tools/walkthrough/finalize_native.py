import sys,json,re,subprocess
from pathlib import Path
from common import ROOT,OUT,FFMPEG,captions,encode,media_info,write_manifest
manifest=json.loads(Path(sys.argv[1]).read_text(encoding='utf-8-sig'))
role=manifest['role'];scenes=[];offset=0;files=[]
for chapter in manifest['chapters']:
 p=Path(chapter['file']).resolve()
 expected=(ROOT/'build/software-walkthrough/manual').resolve()
 if p.parent!=expected or not p.exists():raise RuntimeError('Unsafe or missing actual capture')
 result=subprocess.run([FFMPEG,'-hide_banner','-i',str(p)],capture_output=True,encoding='utf-8',errors='replace')
 match=re.search(r'Duration: (\d+):(\d+):([\d.]+)',result.stderr)
 if not match:raise RuntimeError('Recorded chapter is not a readable video')
 h,m,s=match.groups();duration=int(h)*3600+int(m)*60+float(s)
 scenes.append({'start':offset,'end':offset+duration,'title':role.upper()+' | '+chapter['title'],'caption':chapter['caption'],'status':'MANUALLY_CAPTURED_NOT_CONTENT_CERTIFIED'});offset+=duration;files.append(p)
listing=expected/(role+'-concat.txt');listing.write_text(''.join("file '"+p.as_posix()+"'\n" for p in files))
raw=expected/(role+'-joined.mp4')
subprocess.run([FFMPEG,'-y','-f','concat','-safe','0','-i',str(listing),'-c','copy',str(raw)],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,check=True)
srt=OUT/(role+'_Workflow.srt');captions(scenes,srt);target=OUT/(role+'_Workflow.mp4');encode(raw,target,srt);write_manifest(role.lower()+'-recording-verification',media_info(target))
print('Actual footage encoded. Review privacy, screen sequence and coverage before declaring the workflow complete.')
