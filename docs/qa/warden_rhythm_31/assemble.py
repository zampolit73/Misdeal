from pathlib import Path
import json,hashlib
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
import base64,subprocess,sys,concurrent.futures
demo=False
folders=[Path('before'),Path('after')]
data=json.load(open('hits.json'))
for f in folders:
 assert (f/'motion.mp4').exists()
Path('inspect').mkdir(exist_ok=True)
Path('out').mkdir(exist_ok=True)
def extract(t):
 i,j=t
 sample=data[j][i]
 f=sample['frame']
 ww,hh=320,180
 x=round((sample['at'][0]+sample['target'][0])/4)*2-ww//2
 y=round((sample['at'][1]-46)/2)*2-hh//2
 file=Path('inspect')/('%s_%02d_%d.webp'%('trial' if demo else 'capture',i,j))
 if not file.exists():
  vf=f'crop={ww}:{hh}:{x}:{y},tile=6x7'
  if i==10:
   vf=f'split[l][r];[l]trim=end_frame=26,setpts=PTS-STARTPTS,crop={ww}:{hh}:{x}:{y}[a];[r]trim=start_frame=26:end_frame=42,setpts=PTS-STARTPTS,scale={ww}:{hh}:flags=lanczos[b];[a][b]concat=n=2:v=1:a=0,tile=6x7'
  subprocess.run(['ffmpeg','-y','-loglevel','error','-threads','2','-filter_threads','1','-ss',str((f-26)/60-0.003),'-i',str(folders[j]/'motion.mp4'),'-vf',vf,'-frames:v','1','-c:v','libwebp','-quality','79','-compression_level','3',str(file)],check=True)

 return 'data:image/webp;base64,'+base64.b64encode(file.read_bytes()).decode()
with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:urls=list(pool.map(extract,[(i,j) for i in range(11) for j in range(2)]))
html=Path('viewer.html').read_text().replace('ALL_DATA',json.dumps(data)).replace('ALL_URLS',json.dumps(urls))
p=Path('inspect/trial.html' if demo else 'out/Misdeal_Warden_Rhythm_31.html')
p.write_text(html)
print(p,len(html),sha(p))
test=html.replace('/*TEST*/',Path('viewer-test.js').read_text())
Path('inspect/test.html').write_text(test)
from html import escape
for width in [360,390,1200]:
 wrapper=f'<!doctype html><meta charset="utf-8"><body style="margin:0;background:#100f13"><iframe width="{width}" height="1200" style="border:0" srcdoc="{escape(test,quote=True)}"></iframe>'
 Path(f'check-{width}.html').write_text(wrapper)
