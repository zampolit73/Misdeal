"""QC-19: primary Ranger contact remains bound to the real recipient."""
import hashlib
import json
import math
import pathlib
import sys
import wave

a,b=map(pathlib.Path,sys.argv[1:3])
def rows(path):
    return [json.loads(l) for l in (path/"events.jsonl").read_text().splitlines()]
def normalize(rs):
    ids={}
    def visit(v):
        if isinstance(v,dict):
            return {k:ids.setdefault(x,len(ids)+1) if k=="id" and type(x) is int else visit(x) for k,x in v.items()}
        if isinstance(v,list):
            return [visit(x) for x in v]
        return v
    return [visit(x) for x in rs]
ra,rb=rows(a),rows(b)
tag="ranger_contact_anchor"
oa,ob=([r for r in rs if r["type"]!=tag] for rs in (ra,rb))
assert normalize(oa)==normalize(ob), "Original gameplay/cues/poses changed"
sa,sb=([r for r in rs if r["type"]==tag] for rs in (ra,rb))
assert sa and len(sa)==len(sb)
poses={(r["sample"],r["id"]):r for r in ob if r["type"]=="pose"}
primary={}
confirmed=[]
for r in ob:
    if r["type"]=="attack" and r["actor"]["role"]=="ranger":
        primary[r["actor"]["id"]]=(r["sample"],r["victim"]["id"])
    if r["type"]=="damage" and r["actor"]["role"]=="ranger" and r["amount"]>0:
        if primary.get(r["actor"]["id"])==(r["sample"],r["victim"]["id"]):
            confirmed.append((r["sample"],r["victim"]["id"]))
assert confirmed
changed=[]
active=0
for x,y in zip(sa,sb):
    assert x["enabled"] is False and y["enabled"] is True
    assert {k:v for k,v in x.items() if k not in ("enabled","arrows")}=={k:v for k,v in y.items() if k not in ("enabled","arrows")}
    assert len(x["arrows"])==len(y["arrows"])
    for p,q in zip(x["arrows"],y["arrows"]):
        assert {k:v for k,v in p.items() if k!="offset"}=={k:v for k,v in q.items() if k not in ("offset","recipient")}
        assert p["offset"]==[0,0] and abs(q["lifetime"]-.18)<1e-6 and 0<=q["age"]<q["lifetime"]
        dx,dy=q["offset"]
        length=math.hypot(dx,dy)
        assert length<=24.0001
        active+=1
        rec=q.get("recipient")
        if rec:
            assert any(uid==rec["id"] and 0<=y["sample"]-f<=12 for f,uid in confirmed), (y,rec)
            pose=poses.get((y["sample"],rec["id"]))
            assert pose and all(abs(i-j)<1e-5 for i,j in zip(pose["p"],rec["global"]))
            ex,ey=(i-j for i,j in zip(rec["local"],rec["start"]))
            factor=min(1,24/max(math.hypot(ex,ey),1e-9))
            assert math.hypot(dx-ex*factor,dy-ey*factor)<1e-4
        else:
            assert length<1e-6
        if length>.001:
            changed.append(length)
assert active and changed, "No actual moving-recipient coverage"
assert sb[-1]["finished"] and not sb[-1]["arrows"]
def pcm(path):
    with wave.open(str(path/"mixer.wav"),"rb") as w:
        return (w.getnchannels(),w.getsampwidth(),w.getframerate(),w.getnframes(),w.readframes(w.getnframes()))
pa,pb=pcm(a),pcm(b)
assert pa==pb
report={"matched_original_rows":len(oa),"visual_samples":len(sb),"primary_hits":len(confirmed),"active_arrow_samples":active,"moved_arrow_samples":len(changed),"max_offset_px":max(changed),"exact_original_rows":True,"exact_pcm_samples":True,"pcm_sha256":hashlib.sha256(pa[-1]).hexdigest(),"terminal_cleanup":True,"limits":"Recorded actual recipient/root and mark displacement; native footage required for artistic acceptance."}
print(json.dumps(report,indent=2))
(a.parent/"ranger_anchor_comparison.json").write_text(json.dumps(report,indent=2)+"\n")
