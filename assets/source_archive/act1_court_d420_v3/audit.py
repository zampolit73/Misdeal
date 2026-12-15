"""Read-only atlas checks at the actual 96 px cell scale. Run after pack.sh."""
import sys,base64,hashlib,io,json
from pathlib import Path
from PIL import Image
import numpy as np
from scipy import ndimage
def sha(s):return hashlib.sha256(s).hexdigest()
def read(data):
 return np.asarray(Image.open(io.BytesIO(base64.b64decode(data.strip(),validate=True))).convert('RGBA'))
d=Path(sys.argv[1])/'assets/pixel/units/enemy_visual_polish'
for role in sys.argv[2:]:
 data=Path(role+'-v3.webp.b64').read_bytes()
 src=(d/(role+'.webp.b64')).read_bytes()
 a,b=read(data),read(src)
 assert a.shape==b.shape==(480,576,4)
 cells={}
 seen=set()
 for row,n in enumerate([4,6,6,3,6]):
  for i in range(6):
   t=a[row*96:row*96+96,i*96:i*96+96];u=b[row*96:row*96+96,i*96:i*96+96]
   alpha=t[:,:,3]
   if i>=n:
    assert not alpha.any()
    continue
   changed=not np.array_equal(t,u)
   assert changed==(row in [1,2]),(role,row,i,'drift')
   ys,xs=np.where(alpha>0)
   assert min(xs)>=2 and max(xs)<94 and min(ys)>=2 and max(ys)==92,(role,row,i)
   k=sha(t.tobytes());assert k not in seen
   seen.add(k)
   l,count=ndimage.label(alpha>16,structure=np.ones((3,3)))
   if changed:assert count==1,(role,row,i,count,sorted(np.bincount(l.ravel())[1:])[:5])
   cells[f'{row}.{i}']=dict(bounds=[int(min(xs)),int(min(ys)),int(max(xs)+1),int(max(ys)+1)],changed=changed,components=count,sha256=k)
 assert len(seen)==25
 rec=dict(role=role,original=sha(src),candidate=sha(data),decoded_rgba=sha(a.tobytes()),cells=cells)
 print(role,rec['candidate'],flush=True)
 Path(role+'-audit.json').write_text(json.dumps(rec,indent=2)+'\n')
