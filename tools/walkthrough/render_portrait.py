"""Phone-friendly export of the same actual native UI chapters."""
from common import *
def ass_time(v):
 n=round(v*100);return f'{n//360000}:{n//6000%60:02}:{n//100%60:02}.{n%100:02}'
for role in ['Vendor','Customer']:
 scenes=json.loads((OUT/(role.lower()+'-edited-scenes.json')).read_text())
 ass=ROOT/'build/software-walkthrough'/(role.lower()+'-portrait.ass')
 header='''[Script Info]
ScriptType: v4.00+
PlayResX: 720
PlayResY: 1600
WrapStyle: 0
[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Default,Segoe UI,23,&H00FFFFFF,&H00FFFFFF,&H00201000,&H00000000,0,0,0,0,100,100,0,0,1,0.5,0,2,28,28,18,1
[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
'''
 for s in scenes:
  title=s['title'].replace('{','').replace('}','')
  caption=s['caption'].replace('{','').replace('}','')
  header+=f'Dialogue: 0,{ass_time(s["start"]*1.25)},{ass_time(s["end"]*1.25)},Default,,0,0,0,,{{\\b1}}{title}{{\\b0}}\\N{caption}\n'
 ass.write_text(header,encoding='utf-8')
 raw=ROOT/'build/software-walkthrough'/(role.lower()+'-edited/joined.mp4')
 target=OUT/(role+'_Mobile_Walkthrough.mp4')
 vf=f"setpts=1.25*PTS,scale=680:1360,pad=720:1600:20:0:color=0x0b1f2a,ass='{ass.relative_to(ROOT).as_posix()}'"
 with (ROOT/'build/software-walkthrough'/(role.lower()+'-portrait.log')).open('w') as log:
  subprocess.run([FFMPEG,'-hide_banner','-y','-i',str(raw),'-filter_threads','2','-vf',vf,'-c:v','libx264','-threads','2','-preset','veryfast','-crf','20','-pix_fmt','yuv420p','-r','25','-movflags','+faststart',str(target)],cwd=ROOT,stdout=log,stderr=log,check=True)
 proof=media_info(target);proof['sha256']=__import__('hashlib').sha256(target.read_bytes()).hexdigest()
 if proof['decodeExit']!=0:raise RuntimeError('Portrait export failed decoding')
 write_manifest(role.lower()+'-portrait-verification',proof);print(role,'portrait exported',flush=True)
