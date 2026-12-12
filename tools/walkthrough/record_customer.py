import sys,json
from mobile import *
from common import PRIVATE
film=MobileFilm('CUSTOMER')
try:
 login(film,json.loads((PRIVATE/'actors.json').read_text())['customer']['mobile'])
 film.scene('Customer home','This is a pre-created dummy Customer account using the same application and OTP authentication. Only permitted Customer data is shown.')
finally:film.pause()
