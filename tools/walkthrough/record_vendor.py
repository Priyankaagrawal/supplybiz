import sys,time
from mobile import *
from common import PRIVATE
film=MobileFilm('VENDOR')
try:
 if '--login' in sys.argv:
  login(film,json.loads((PRIVATE/'actors.json').read_text())['vendor']['mobile']);film.scene('Dashboard','The demo Vendor is manually verified and has an Admin-assigned BUSINESS plan. Business/KYC entry is screen-protected and was prepared as a test fixture.');film.pause()
 elif '--catalogue' in sys.argv:
  tap('Products');film.scene('Product catalogue','Maintain products, pack sizes, pricing and active status. Stock management is available on BUSINESS and PREMIUM only.');film.pause()
 elif '--browse' in sys.argv:
  for title,cap in [('Orders','Review orders and their real status; accept, reject and fulfil permitted orders.'),('Customers','Vendor customer records include offline and explicitly linked accounts.'),('More','Open recurring subscriptions, deliveries, POS, Khata, reports and business settings.')]:
   tap(title);film.scene(title,cap)
  film.pause()
 elif '--finish' in sys.argv:film.finish()
except Exception as e:
 try:film.pause()
 except Exception:pass
 write_manifest('vendor-recording-error',{'type':type(e).__name__,'message':str(e).splitlines()[0][:180],'scenes':len(film.scenes)});raise
