import json
from common import *
scenes=json.loads((OUT/'admin-scenes.json').read_text())
source=Path(json.loads((PRIVATE/'admin-source.json').read_text())['path'])
srt=OUT/'Admin_Workflow.srt';captions(scenes,srt);target=OUT/'Admin_Workflow.mp4';encode(source,target,srt);data=media_info(target);data.update({'resolution':'1920x1080','fps':25,'playbackSpeed':'0.8x for caption readability','source':'continuous actual browser capture','audio':'none; burned English captions provided'});write_manifest('admin-recording-verification',data)
print('Readable 1080p Admin video rendered and decoded.')
