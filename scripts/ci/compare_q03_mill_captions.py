"""Compare the isolated Mill A/B runs without relaxing exact mechanical equality."""
import json
import sys
from pathlib import Path
from collections import Counter

root = Path(sys.argv[1])
def load(v):
    folder=root/v
    rows=[json.loads(s) for s in (folder/"events.jsonl").read_text().splitlines()]
    summary=json.loads((folder/"summary.json").read_text())
    frames=[r for r in rows if r["type"]=="frame"]
    return rows,summary,frames

a,sa,fa=load("A")
b,sb,fb=load("B")
keys=("id","role","team","resource","p","step","hp","max_hp","alive","target","pose","state","facing_left","moving","attacking","native_ai","ink","art_visible","alpha")
def mechanics(frames):
    return [(r["tick"],r["stage"],r["seconds"],r["time_scale"],r["hazard"],
             [{k:u[k] for k in keys} for u in r["actors"]]) for r in frames]
def events(rows):
    return [{k:v for k,v in r.items() if k!="engine_frame"} for r in rows if "seq" in r]
def intersects(a,b):
    x,y,w,h=a; X,Y,W,H=b
    return w>0 and h>0 and W>0 and H>0 and x<X+W and X<x+w and y<Y+H and Y<y+h
def distance(a,b):
    x,y,w,h=a; X,Y,W,H=b
    return (max(0,x-X-W,X-x-w)**2+max(0,y-Y-H,Y-y-h)**2)**.5
def metrics(frames):
    out=Counter()
    max_leader=0.
    previous={}
    max_jump=0.
    for f in frames:
        if f["stage"]!="combat": continue
        out["live"]+=1
        units=[u for u in f["actors"] if u["alive"] and u["art_visible"]]
        bars=[u for u in units if u["bar_visible"]]
        captions=[(u["id"],u["bar"]) for u in bars]+[(u["id"],u["name_rect"]) for u in units if u["name_visible"]]
        out["hp_body_frames"]+=bool(f["hp_body_aabb_pairs"])
        out["caption_body_frames"]+=any(intersects(r,u["ink"]) for _,r in captions for u in units)
        out["caption_caption_frames"]+=any(intersects(r,s) for i,(_,r) in enumerate(captions) for _,s in captions[i+1:])
        out["ownership_risk_frames"]+=any(any(distance(u["bar"],v["ink"])+15<distance(u["bar"],u["ink"]) for v in units if v["id"]!=u["id"]) for u in bars)
        max_leader=max([max_leader]+[u["leader_displacement"] for u in bars])
        now={}
        for u in bars:
            off=(u["bar"][0]-u["p"][0],u["bar"][1]-u["p"][1])
            now[u["id"]]=off
            if u["id"] in previous:
                old=previous[u["id"]]
                jump=((off[0]-old[0])**2+(off[1]-old[1])**2)**.5
                max_jump=max(max_jump,jump)
                out["jumps_25"]+=jump>=25
                out["jumps_50"]+=jump>=50
        previous=now
    return dict(out)|{"max_leader_px":max_leader,"max_jump_px":max_jump}
ma,mb=metrics(fa),metrics(fb)
exact=mechanics(fa)==mechanics(fb) and events(a)==events(b) and all(sa[k]==sb[k] for k in ("arena","policy","formation","ticks","seconds","won","events","placement"))
report={"exact_mechanics_and_events":exact,"A":ma,"B":mb,
        "hp_body_reduced":mb.get("hp_body_frames",0)<ma.get("hp_body_frames",0),
        "regressions":[k for k in ("caption_body_frames","caption_caption_frames","ownership_risk_frames") if mb.get(k,0)>ma.get(k,0)]}
(root/"comparison.json").write_text(json.dumps(report,indent=2))
print("Q03_MILL_COMPARISON",json.dumps(report))
assert exact, "Mechanical/ordered event mismatch; candidate cannot be accepted"
# No artistic PASS from geometric counters. Retain non-improving captures.
