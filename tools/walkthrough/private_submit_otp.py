# Call only after pausing every recorder. Never prints a code or credential.
import argparse,os,re,subprocess,json
p=argparse.ArgumentParser();p.add_argument('--serial',required=True);p.add_argument('--role',required=True,choices=['Vendor','Customer']);args=p.parse_args()
os.environ['WALKTHROUGH_ANDROID_SERIAL']=args.serial
from mobile import ADB,SERIAL,nodes,label,field
from common import control,PRIVATE
r=subprocess.run([ADB,'-s',SERIAL,'shell','pidof','screenrecord'],capture_output=True)
if r.stdout.strip():raise SystemExit('Recording is active. Pause it before private code entry.')
if not any('Verify mobile number' in label(n) for n in nodes()):raise SystemExit('Actual OTP screen is not open.')
number=json.loads((PRIVATE/'actors.json').read_text())[args.role.lower()]['mobile']
code=control('otp?mobile=%2B91'+number).get('code')
if not isinstance(code,str) or not re.fullmatch(r'\d{6}',code):raise SystemExit('No private test code is available; request a new OTP.')
field(0,code)
print('Private test code submitted. Resume capture only after the verification screen is gone.')
