"""QC-16: verify paired late HIT visual-only C3 recovery."""
import collections
import hashlib
import json
import math
import pathlib
import sys
import wave

a,b=map(pathlib.Path,sys.argv[1:3])
def rows(path):
    ids={}
    def visit(v):
        if isinstance(v,dict):
            return {k:ids.setdefault(x,len(ids)+1) if k=="id" and type(x) is int else visit(x) for k,x in v.items()}
        if isinstance(v,list):
            return [visit(x) for x in v]
        return v
    return [visit(json.loads(l)) for l in (path/"events.jsonl").read_text().splitlines()]
ra,rb=rows(a),rows(b)
assert len(ra)==len(rb)
key=lambda r:(r["sample"],r["id"])
sa={key(r):r for r in ra if r["type"]=="hero_hit_recovery"}
sb={key(r):r for r in rb if r["type"]=="hero_hit_recovery"}
assert sa and sa.keys()==sb.keys()
changes=collections.Counter()
forward=collections.Counter()
stationary=collections.Counter()
latched={}
for x,y in zip(ra,rb):
    assert x["type"]==y["type"]
    if x["type"]=="hero_hit_recovery":
        assert x["enabled"] is False and y["enabled"] is True
        assert {k:v for k,v in x.items() if k not in ("enabled","displayed","latched")}=={k:v for k,v in y.items() if k not in ("enabled","displayed","latched")}
        uid=x["id"]
        prior=latched.get(uid)
        same_hit=prior is not None and y["state"]=="hit" and prior["state"]=="hit" and y["elapsed"]>=prior["elapsed"] and prior["latched"]
        if same_hit:
            assert y["latched"] and y["displayed"] in ("walk:0","idle:0"),(prior,y)
        if x["displayed"]!=y["displayed"]:
            assert x["state"]=="hit" and x["displayed"]=="hit:2" and y["latched"]
            assert x["alive"] and not x["attacking"] and x["elapsed"]>=.185
            if y["displayed"]=="walk:0":
                assert x["moving"] and abs(x["dx"])>max(.65,18/60) and abs(x["dx"])>abs(x["dy"])*.55 and x["facing_left"]==(x["dx"]<0)
                forward[x["role"]]+=1
            else:
                assert y["displayed"]=="idle:0" and same_hit
                stationary[x["role"]]+=1
        latched[uid]=y
    elif x["type"]=="pose" and x!=y:
        assert x["team"]==0 and x["role"] in ("knight","mage")
        s,t=sa[key(x)],sb[key(y)]
        assert x["cel"]==2 and y["cel"]==-1 and s["displayed"]=="hit:2" and t["displayed"] in ("walk:0","idle:0")
        assert {k:v for k,v in x.items() if k!="cel"}=={k:v for k,v in y.items() if k!="cel"}
        changes[x["role"]]+=1
    else:
        assert x==y,(x,y)
assert changes==forward+stationary,(changes,forward,stationary)
def pcm(path):
    with wave.open(str(path/"mixer.wav"),"rb") as w:
        return (w.getnchannels(),w.getsampwidth(),w.getframerate(),w.getnframes(),w.readframes(w.getnframes()))
pa,pb=pcm(a),pcm(b)
assert pa==pb
report={"paired_rows":len(ra),"changed_hero_poses":dict(changes),"forward_recovery":dict(forward),"latched_stationary":dict(stationary),"positive_coverage":bool(forward),"exact_pcm_samples":True,"pcm_sha256":hashlib.sha256(pa[-1]).hexdigest(),"note":"Zero forward recovery is a coverage gap, not visual acceptance."}
print(json.dumps(report,indent=2))
(a.parent/"hero_recovery_comparison.json").write_text(json.dumps(report,indent=2)+"\n")
