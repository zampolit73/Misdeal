from pathlib import Path
import json,base64,hashlib,sys
root,baseline,dest=[Path(x) for x in sys.argv[1:]]
qa=Path(__file__).parent
roster=json.load(open(qa/'roster.json'))
tracks=json.load(open(qa/'tracks.json'))
def data(p,want=None):
 b=p.read_bytes()
 if want:
  assert hashlib.sha256(b).hexdigest()==want,str(p)
  b=base64.b64decode(b)
 return 'data:image/webp;base64,'+base64.b64encode(b).decode()
urls=[]
for row in roster:
 path=Path('assets/pixel/units/enemy_visual_polish')/(row['role']+'.webp.b64')
 new=qa/path.name if row['role']=='bone_warden' else root/path
 urls+=[data(baseline/path,row['d420']),data(new,row['v3'])]
urls.append(data(root/'assets/pixel/battle/arenas/arena_redraw_v2/warden.webp'))
html=(qa/'template.html').read_text().replace('DATA_ROSTER',json.dumps(roster,ensure_ascii=False)).replace('DATA_TRACKS',json.dumps(tracks)).replace('DATA_URLS',json.dumps(urls))
dest.mkdir(exist_ok=True,parents=True)
(dest/'Misdeal_Warden_V3_Frames.html').write_text(html)
print('Viewer SHA256',hashlib.sha256(html.encode()).hexdigest())
test=html.replace('/*CHECK*/',(qa/'qa.js').read_text())
assert test!=html
Path('check.html').write_text(test)
from html import escape
for width in [360,390,1200]:
 wrapper=f'<!doctype html><meta charset="utf-8"><body style="margin:0;background:#100f13"><iframe width="{width}" height="1420" style="border:0" srcdoc="{escape(test,quote=True)}"></iframe>'
 Path(f'check-{width}.html').write_text(wrapper)
