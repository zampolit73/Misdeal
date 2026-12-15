"""Inspect packed cells without modifying them. Pillow, scipy, numpy."""
import base64,hashlib,io,json
from pathlib import Path
from PIL import Image
import numpy as np
from scipy import ndimage
data=Path("royal_deserter_shield.webp.b64").read_bytes()
raw=base64.b64decode(data,validate=True)
ar=np.asarray(Image.open(io.BytesIO(raw)).convert('RGBA'))
assert ar.shape==(480,576,4)
cells={}
seen=set()
for row,n in enumerate([4,6,6,3,6]):
 for col in range(6):
  tile=ar[row*96:row*96+96,col*96:col*96+96]
  a=tile[:,:,3]
  if col>=n:
   assert not a.any()
   continue
  ys,xs=np.where(a>0)
  assert min(xs)>=2 and max(xs)<94 and min(ys)>=2 and max(ys)==92
  signature=hashlib.sha256(tile.tobytes()).hexdigest()
  assert signature not in seen
  seen.add(signature)
  l,count=ndimage.label(a>16,structure=np.ones((3,3)))
  assert count==1,(row,col,count,sorted(np.bincount(l.ravel())[1:])[:8])
  cells[f"{row}.{col}"]=[int(min(xs)),int(min(ys)),int(max(xs)+1),int(max(ys)+1)]
assert len(cells)==25
print(json.dumps(dict(atlas_b64_sha256=hashlib.sha256(data).hexdigest(),webp_sha256=hashlib.sha256(raw).hexdigest(),rgba_sha256=hashlib.sha256(ar.tobytes()).hexdigest(),bounds=cells),indent=2))
