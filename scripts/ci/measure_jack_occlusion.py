"""QA-only projected body alpha coverage. Not a final framebuffer segmentation.

Nearest source sampling, screen-pixel centers, alpha threshold 128/255.
Only actual actor ArtSprite masks are considered; rim, scenery, VFX, glyphs,
and translucency compositing are deliberately excluded. Caption rectangles
are a separate upper-bound proxy, not pixel coverage of rendered text.
"""
import base64
import collections
import json
import math
import pathlib
import sys

Projected = collections.namedtuple("Projected", "w h alpha x y rw rh a b c d tx ty det bounds fh fv opacity")


def projected(actor, masks):
    w, h, alpha = masks[actor["mask"]]
    x, y, rw, rh = actor["rect"]
    a, b, c, d, tx, ty = actor["matrix"]
    det = a*d-b*c
    assert abs(det) > 1e-8 and rw > 0 and rh > 0
    corners = [(a*i+b*j+tx,c*i+d*j+ty) for i in (x,x+rw) for j in (y,y+rh)]
    bounds = (max(0,math.floor(min(p[0] for p in corners))),
              max(0,math.floor(min(p[1] for p in corners))),
              min(1280,math.ceil(max(p[0] for p in corners))),
              min(720,math.ceil(max(p[1] for p in corners))))
    return Projected(w,h,alpha,x,y,rw,rh,a,b,c,d,tx,ty,det,bounds,actor["flip_h"],actor["flip_v"],actor["alpha"])

def opaque(p, sx, sy):
    w,h,alpha,x,y,rw,rh,a,b,c,d,tx,ty,det,bounds,fh,fv,opacity=p
    if not (bounds[0] <= sx < bounds[2] and bounds[1] <= sy < bounds[3]):
        return False
    dx,dy=sx+0.5-tx,sy+0.5-ty
    u=((d*dx-b*dy)/det-x)/rw
    v=((-c*dx+a*dy)/det-y)/rh
    if not (0 <= u < 1 and 0 <= v < 1):
        return False
    ix=min(w-1,int(u*w))
    iy=min(h-1,int(v*h))
    if fh: ix=w-1-ix
    if fv: iy=h-1-iy
    return alpha[iy*w+ix]*opacity >= 128

def measure(row, masks):
    dog=next(a for a in row["actors"] if a["id"] == row["jack_id"])
    depth=(dog["z"],dog["order"])
    p=projected(dog,masks)
    x0,y0,x1,y1=p.bounds
    fronts=[]
    for a in row["actors"]:
        if (a["z"],a["order"]) <= depth or a["id"]==dog["id"]:
            continue
        q=projected(a,masks)
        l,t,r,b=q.bounds
        if l < x1 and r > x0 and t < y1 and b > y0:
            fronts.append((a,q))
    fronts.sort(key=lambda x:(x[0]["z"],x[0]["order"]),reverse=True)
    count=blocked=caption_proxy=0
    blockers=collections.Counter()
    rects=[x["rect"] for x in row.get("caption_rects",[])]
    for sy in range(y0,y1):
        for sx in range(x0,x1):
            if not opaque(p,sx,sy):
                continue
            count+=1
            if any(x<=sx+0.5<x+w and y<=sy+0.5<y+h for x,y,w,h in rects):
                caption_proxy+=1
            for actor,q in fronts:
                if opaque(q,sx,sy):
                    blocked+=1
                    blockers[actor["role"]]+=1
                    break
    assert count > 0, (row["engine_frame"],dog)
    return {"engine_frame":row["engine_frame"],"opaque_pixels":count,
            "covered_by_front_actors":blocked,"covered_fraction":blocked/count,
            "caption_rect_fraction_upper_bound":caption_proxy/count,
            "frontmost_blockers":dict(blockers)}

def self_test():
    masks={1:(2,2,bytes([255,0,255,0])),2:(2,2,bytes([255]*4))}
    dog={"id":1,"role":"jack","mask":1,"matrix":[1,0,0,1,10,10],"rect":[0,0,2,2],
         "flip_h":False,"flip_v":False,"z":10,"order":1,"alpha":1}
    other={**dog,"id":2,"role":"knight","mask":2,"order":2}
    row={"engine_frame":1,"jack_id":1,"actors":[dog,other],"caption_rects":[]}
    assert measure(row,masks)["covered_fraction"]==1
    other["order"]=0
    assert measure(row,masks)["covered_fraction"]==0
    other["order"]=2
    other["matrix"]=[1,0,0,1,11,10]
    assert measure(row,masks)["covered_fraction"]==0
    dog["flip_h"]=True
    assert measure(row,masks)["covered_fraction"]==1
    other["alpha"]=0.2
    assert measure(row,masks)["covered_fraction"]==0
    # Rotation changes the determinant and bounding rectangle independently.
    dog["flip_h"]=False
    dog["matrix"]=[0,-2,2,0,20,10]
    assert projected(dog,masks).bounds == (16,10,20,14)
    assert measure(row,masks)["opaque_pixels"] == 8
    row["caption_rects"]=[{"rect":[16,10,2,2]}]
    assert measure(row,masks)["caption_rect_fraction_upper_bound"] == 0.5
    print("OCCLUSION_SELF_TEST_PASS 7 cases")

if sys.argv[1]=="--self-test":
    self_test()
    sys.exit(0)

rows=[json.loads(line) for line in pathlib.Path(sys.argv[1]).read_text().splitlines()]
masks={}
for r in rows:
    if r["type"]=="sprite_mask":
        w,h=r["size"]
        data=base64.b64decode(r["alpha"],validate=True)
        assert len(data)==w*h and r["key"] not in masks
        masks[r["key"]]=(w,h,data)
geometry=[r for r in rows if r["type"]=="occlusion_geometry"]
assert len(geometry)>=100 and len({r["engine_frame"] for r in geometry})==len(geometry)
samples=[measure(r,masks) for r in geometry]
lookup={r["engine_frame"]:r for r in samples}
attacks=[r["engine_frame"] for r in rows if r["type"]=="attack" and r["actor"]["role"]=="jack"]
assert len(attacks)==4 and all(f in lookup for f in attacks), attacks
result={"frames":len(samples),"unique_masks":len(masks),
        "at_least_half_hidden":sum(r["covered_fraction"]>=0.5 for r in samples),
        "at_least_three_quarters_hidden":sum(r["covered_fraction"]>=0.75 for r in samples),
        "worst":sorted(samples,key=lambda r:r["covered_fraction"],reverse=True)[:12],
        "attack_frames":[lookup[f] for f in attacks],
        "samples":samples,
        "limitations":"Opaque projected ArtSprite mask coverage only, not final framebuffer segmentation; caption rectangle proxy upper bound; no rim, foreground scenery, VFX or glyph alpha."}
pathlib.Path(sys.argv[2]).write_text(json.dumps(result,indent=2)+"\n")
print("OCCLUSION_MEASURE_PASS", {k:v for k,v in result.items() if k not in ("samples","worst")})
