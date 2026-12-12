from common import *
from PIL import Image,ImageDraw
for role,picks in [('Vendor',[0,2,4,8,12,16,20,27,28,29,31,32]),('Customer',[0,1,4,6,10,12,13,17,20,25,27,29])]:
 scenes=json.loads((OUT/(role.lower()+'-edited-scenes.json')).read_text())
 sheet=Image.new('RGB',(1280,900),'#d9e0e5');draw=ImageDraw.Draw(sheet)
 for j,k in enumerate(picks):
  s=scenes[k];frame=ROOT/'build/software-walkthrough'/f'{role.lower()}-quality-{k}.png'
  subprocess.run([FFMPEG,'-hide_banner','-y','-ss',str((s['start']+s['end'])/2*1.25),'-i',str(OUT/(role+'_Workflow.mp4')),'-frames:v','1','-vf','scale=320:180',str(frame)],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,check=True)
  x=j%4*320;y=j//4*300;sheet.paste(Image.open(frame),(x,y));draw.text((x+5,y+185),s['title'].replace('|','/'),fill='black')
 sheet.save(ROOT/'build/software-walkthrough'/f'{role.lower()}-final-quality.png')
print('Representative encoded frames extracted; review required.')
