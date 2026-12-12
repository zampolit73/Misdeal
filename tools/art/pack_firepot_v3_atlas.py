from PIL import Image,ImageDraw
from pathlib import Path
import sys, hashlib, json, base64, io
import numpy as np
from scipy.ndimage import label, find_objects, binary_dilation, binary_fill_holes, distance_transform_edt
p=Path(sys.argv[1]); out=Path(sys.argv[2]); out.mkdir(parents=True,exist_ok=True)
assert hashlib.sha256(p.read_bytes()).hexdigest()=="fe3791064887c0b5e85c39ee29666e934b5a612bc63458119be7dac47d0b7d7a"
source=Image.open(p).convert('RGBA'); a=np.array(source); rgb=a[:,:,:3]
# The generator drew a light checkerboard. Find each dark main actor component
# then include only adjacent non-background pixels; exclude grid lines.
core=rgb.min(axis=2)<155
labels,n=label(core); objs=[]
for i,sl in enumerate(find_objects(labels),1):
    if sl is None: continue
    if (labels[sl]==i).sum()>500:
        y,x=sl;objs.append((i,x.start,y.start,x.stop,y.stop))
assert len(objs)==25
rows=[sorted([b for b in objs if r*235<=b[2]<(r+1)*235],key=lambda b:b[1]) for r in range(5)]
assert [len(r) for r in rows]==[4,6,6,3,6], [len(r) for r in rows]
# Shared scale matches V1 73-pixel idle height; no pose-specific normalization.
scale=73/max(b[4]-b[2] for b in rows[0]); atlas=Image.new('RGBA',(576,480)); records=[]
for ri,row in enumerate(rows):
    for ci,(i,x0,y0,x1,y1) in enumerate(row):
        x0=max(0,x0-3); y0=max(0,y0-3); x1=min(a.shape[1],x1+3); y1=min(a.shape[0],y1+3)
        r=rgb[y0:y1,x0:x1]; mask=labels[y0:y1,x0:x1]==i
        # The actual figure is fully opaque; original fake alpha was not useful.
        inside=mask.copy()
        mask=(binary_dilation(mask,iterations=2) & (r.min(axis=2)<205)) | mask
        # Fill holes only when their RGB is not the generated pale background.
        mask |= binary_fill_holes(mask) & (r.min(axis=2)<230)
        nearest=distance_transform_edt(~inside,return_distances=False,return_indices=True)
        # Decontaminate the antialiased pale matte from boundary-only pixels.
        clean=r.copy(); fringe=mask & ~inside & (r.min(axis=2)>130)
        clean[fringe]=r[nearest[0][fringe],nearest[1][fringe]]
        crop=np.zeros((*mask.shape,4),np.uint8);crop[:,:,:3]=clean;crop[:,:,3]=mask.astype(np.uint8)*255;crop[~mask]=0
        im=Image.fromarray(crop); im=im.crop(im.getbbox()); sz=(round(im.width*scale),round(im.height*scale));im=im.resize(sz,Image.Resampling.NEAREST); im=im.crop(im.getbbox())
        x=(96-im.width)//2;y=93-im.height; assert x>=2 and y>=2 and x+im.width<=94
        atlas.alpha_composite(im,(96*ci+x,96*ri+y));records.append({'state':['idle','walk','attack','hit','death'][ri],'cel':ci,'source_bounds':[x0,y0,x1,y1],'bbox':[x,y,x+im.width,y+im.height]})
assert len(records)==25
cels=[]
for r,count in enumerate([4,6,6,3,6]):
    for c in range(6):
        cel=atlas.crop((c*96,r*96,(c+1)*96,(r+1)*96)); box=cel.getbbox()
        if c<count:
            assert box and box[3]==93 and box[0]>=2 and box[1]>=2 and box[2]<=94
            cels.append(cel.tobytes())
        else:assert box is None
assert len(set(cels))==25
assert hashlib.sha256(atlas.tobytes()).hexdigest()=="f72b17848fd6acac557a91a2fa9777f4eb57aae65a6a07f897fe7ad9ff000046"
atlas.save(out/'firepot_v3_atlas.png');buf=io.BytesIO();atlas.save(buf,'WEBP',lossless=True,exact=True,method=6);raw=buf.getvalue();(out/'firepot_v3_atlas.webp').write_bytes(raw);assert Image.open(io.BytesIO(raw)).convert('RGBA').tobytes()==atlas.tobytes();(out/'road_firepot.webp.b64').write_bytes(base64.b64encode(raw)+b'\n')
preview=Image.new('RGBA',atlas.size,(45,43,43,255));preview.alpha_composite(atlas);preview.convert('RGB').resize((1152,960),Image.Resampling.NEAREST).save(out/'firepot_v3_atlas_2x.png')
def sha(b):return hashlib.sha256(b).hexdigest()
report={'source_sha256':sha(p.read_bytes()),'source_size':source.size,'atlas_rgba_sha256':sha(atlas.tobytes()),'atlas_webp_sha256':sha(raw),'b64_sha256':sha((out/'road_firepot.webp.b64').read_bytes()),'common_scale':scale,'occupied':25,'distinct':25,'unused':5,'baseline':93,'records':records,'limitations':'Source had fake checkerboard; threshold-based alpha reconstruction. Visual gait and contact not validated in Godot.'}
(out/'audit.json').write_text(json.dumps(report,indent=2));print(json.dumps({k:v for k,v in report.items() if k!='records'},indent=2));print('WebP bytes',len(raw))
