from pathlib import Path
import sys,json,subprocess,os,time,urllib.request,re
ROOT=Path(__file__).resolve().parents[2]
PRIVATE=ROOT/'build/software-walkthrough/private'
OUT=ROOT/'walkthroughs'
OUT.mkdir(exist_ok=True)
(OUT/'assets').mkdir(exist_ok=True)
sys.path.insert(0,str(ROOT/'build/partner-video/tools'))
import imageio_ffmpeg
FFMPEG=os.getenv('WALKTHROUGH_FFMPEG') or imageio_ffmpeg.get_ffmpeg_exe()
CFG=json.loads((PRIVATE/'runtime.json').read_text())
def control(route):
 req=urllib.request.Request(f'http://127.0.0.1:{CFG["port"]}/_walkthrough/{route}',headers={'x-walkthrough-capability':CFG['capability']})
 with urllib.request.urlopen(req,timeout=20) as r:return json.load(r)
def write_manifest(name,data):
 (OUT/(name+'.json')).write_text(json.dumps(data,indent=2),encoding='utf-8')
def stamp(seconds):
 ms=round(seconds*1000);return f'{ms//3600000:02}:{ms//60000%60:02}:{ms//1000%60:02},{ms%1000:03}'
def captions(scenes,target):
 text=''
 for i,s in enumerate(scenes):text+=f'{i+1}\n{stamp(s["start"]*1.25)} --> {stamp(s["end"]*1.25)}\n{s["title"]}\n{s["caption"]}\n\n'
 target.write_text(text,encoding='utf-8')
def encode(source,target,srt):
 # Real moving capture; scale/pad and readable captions only. No mockup imagery.
 relative=srt.relative_to(ROOT).as_posix();vf=f"setpts=1.25*PTS,scale=1600:900:force_original_aspect_ratio=decrease,pad=1920:1080:(ow-iw)/2:20:color=0x0b1f2a,subtitles='{relative}':force_style='FontName=Segoe UI,FontSize=11,PrimaryColour=&HFFFFFF,OutlineColour=&H201000,Outline=0.7,Shadow=0,MarginV=8'"
 log=ROOT/'build/software-walkthrough'/('encode-'+target.stem+'.log')
 with log.open('w') as f:subprocess.run([FFMPEG,'-hide_banner','-y','-i',str(source),'-filter_threads','2','-vf',vf,'-c:v','libx264','-threads','2','-preset','veryfast','-crf','20','-pix_fmt','yuv420p','-r','25','-movflags','+faststart',str(target)],cwd=ROOT,stdout=f,stderr=f,check=True)
def media_info(target):
 r=subprocess.run([FFMPEG,'-hide_banner','-threads','2','-i',str(target),'-f','null','-'],capture_output=True,encoding='utf-8',errors='replace')
 result={'decodeExit':r.returncode,'bytes':target.stat().st_size,'path':target.relative_to(ROOT).as_posix()}
 duration=re.search(r'Duration: (\d+):(\d+):(\d+\.\d+)',r.stderr)
 if duration:result['durationSeconds']=int(duration[1])*3600+int(duration[2])*60+float(duration[3])
 shape=re.search(r'Video:.*?(\d{3,4})x(\d{3,4})',r.stderr)
 if shape:result['resolution']=shape[1]+'x'+shape[2]
 return result
