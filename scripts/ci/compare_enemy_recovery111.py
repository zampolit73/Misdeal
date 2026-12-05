"""Compare matched native 10.3 fights with the narrowly opted-in 11.1 hit recovery."""
import collections
import hashlib
import json
import sys
from pathlib import Path
from verify_enemy103_live import fingerprint

EXPECTED = {"banner_solo":{"road_deserter_crossbow":5},
 "cutthroat_solo":{"road_deserter_crossbow":5},
 "firepot_solo":{"road_firepot":5},
 "scout_solo":{"road_scout":2},
 "cutthroat_trio":{"road_cutthroat":5},
 "firepot_trio":{"road_firepot":10,"royal_deserter_shield":10}}
ROLES = ["road_deserter_crossbow","road_firepot","road_scout","road_cutthroat","royal_deserter_shield"]
DISPLAY = {"cel","displayed_anim","displayed_cel"}


def target(p):
    return p["team"]==1 and p["role"] in ROLES


def forward(p):
    return (p["alive"] and p["visible"] and p["combat_started"] and p["moving"]
            and not p["attacking"] and abs(p["dx"])>0.65
            and abs(p["dx"])>abs(p["dy"])*0.55
            and p["facing_left"]==(p["dx"]<0))


def poses(rows):
    return [p for p in rows if p["type"]=="pose"]


def compare(a,b,route):
    assert fingerprint(a)==fingerprint(b), "authoritative trace changed"
    aa,bb=poses(a),poses(b)
    assert len(aa)==len(bb)
    old_counts,new_counts,changed=collections.Counter(),collections.Counter(),collections.Counter()
    ids_a,ids_b={},{}
    latch={}
    for p,q in zip(aa,bb):
        ia=ids_a.setdefault(p["id"],len(ids_a))
        ib=ids_b.setdefault(q["id"],len(ids_b))
        assert ia==ib
        assert {k:v for k,v in p.items() if k not in DISPLAY|{"id"}} == {k:v for k,v in q.items() if k not in DISPLAY|{"id"}}, (p,q)
        key=ia
        if p["anim"]!="hit" or not p["alive"]:
            latch.pop(key,None)
        elif key in latch and p["state_elapsed"]<latch[key]:
            latch.pop(key)
        applicable=target(p) and p["polished"] and p["anim"]=="hit" and p["state_elapsed"]>=0.1849
        was_forward=applicable and forward(p) and p["displayed_anim"]=="hit"
        if was_forward:
            assert p["displayed_cel"]==2,(p,q)
            assert q["displayed_anim"]=="walk" and q["displayed_cel"]==0,(p,q)
            old_counts[p["role"]]+=1
            new_counts[q["role"]]+=1
            latch[key]=p["state_elapsed"]
        if key in latch:
            assert q["displayed_anim"] in ("walk","idle"), ("replayed recoil",p,q)
            latch[key]=p["state_elapsed"]
        if any(p[k]!=q[k] for k in DISPLAY):
            assert applicable and key in latch,(p,q)
            assert (q["displayed_anim"],q["displayed_cel"]) in (("walk",0),("idle",0)),q
            changed[p["role"]]+=1
    assert dict(old_counts)==EXPECTED[route],(route,old_counts)
    assert old_counts==new_counts
    for role in ROLES:
        def lifecycle(ps):
            return {state:sorted({p["displayed_cel"] for p in ps if target(p) and p["role"]==role and p["visible"] and p["displayed_anim"]==state}) for state in ("idle","walk","attack","hit","death")}
        assert lifecycle(aa)==lifecycle(bb),(role,lifecycle(aa),lifecycle(bb))
    return {"route":route,"gameplay_sha256":fingerprint(a),"moving_hit_samples":dict(old_counts),
            "moving_walk_samples":dict(new_counts),"changed_display_samples":dict(changed),
            "poses_per_side":len(aa),"recoil_replays":0}


def main():
    root=Path(sys.argv[1])
    route=sys.argv[2]
    dirs=[root/"baseline",root/"candidate"]
    rows=[[json.loads(s) for s in (d/"events.jsonl").read_text().splitlines()] for d in dirs]
    report=compare(*rows,route)
    reports=[json.loads((d/"report.json").read_text()) for d in dirs]
    assert reports[0]["native"]==reports[1]["native"],"native length changed"
    pcm=[hashlib.sha256((d/"mixer.wav").read_bytes()).hexdigest() for d in dirs]
    assert pcm[0]==pcm[1],("PCM differs",pcm)
    report.update(native=reports[0]["native"],pcm_sha256=pcm[0])
    (root/"comparison.json").write_text(json.dumps(report,indent=2)+"\n")
    print(json.dumps(report,indent=2))


if __name__=="__main__":
    main()
