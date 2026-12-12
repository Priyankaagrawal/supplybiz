"""Run reviewed UI steps against the real, isolated Android app."""
import sys,json
from mobile import *
sys.stdout.reconfigure(encoding='utf-8')
role=sys.argv[1].upper()
film=MobileFilm(role)
steps=json.loads(Path(sys.argv[2]).read_text(encoding='utf-8'))
try:
 for s in steps:
  op=s[0]
  if op=='scene':film.scene(s[1],s[2],s[3] if len(s)>3 else 5)
  elif op=='tap':
   if not film.current:film.start()
   tap(s[1],exact=s[2] if len(s)>2 else True)
  elif op=='field':field(s[1],s[2])
  elif op=='back':back()
  elif op=='wait':time.sleep(s[1])
  elif op=='inspect':
   for n in nodes():
    if label(n):print(label(n)[:160],n.get('bounds'),n.get('class'))
  else:raise ValueError('Unknown step')
finally:film.pause()
