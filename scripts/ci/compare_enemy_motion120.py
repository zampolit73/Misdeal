"""Compare only stationary walk-to-idle visual settling. Preserve exact gameplay."""
import collections
import hashlib
import json
import math
import sys
from pathlib import Path
from verify_enemy103_live import fingerprint

ROLES = set(["road_deserter_crossbow","royal_deserter_shield","road_firepot"])
EXPECTED = {
  "medic_solo": {
    "frames": 1115,
    "sha": "ba3e808676d9037364ce37c653939ae6ad0ec7b488cca91738920cff2dbf98c5",
    "expected": {
      "road_deserter_crossbow": 9
    }
  },
  "two_uniforms": {
    "frames": 912,
    "sha": "0a61dcf55c634cc783cb69251dd068a3c6aeaf56f5327de8c15ca09aeb77b55d",
    "expected": {
      "road_deserter_crossbow": 9
    }
  },
  "gart": {
    "frames": 1421,
    "sha": "3d5c2ba8e970f7af87070caed78c38c0d52f81fac309b69ad02cf73e1f9e95b1",
    "expected": {
      "road_deserter_crossbow": 6
    }
  },
  "scout_solo": {
    "frames": 861,
    "sha": "ec451f812c395f11ccf68c9669979cd14e5e3b6e4e37b450d0a9248a61ca7605",
    "expected": {
      "royal_deserter_shield": 9
    }
  },
  "firepot_trio": {
    "frames": 922,
    "sha": "e481c4824adc29dc1b91322cc33f2e9f8d3875c93d189690552a5fd07ba4a69b",
    "expected": {
      "road_firepot": 9
    }
  }
}
DISPLAY = {"cel","displayed_anim","displayed_cel"}

def compare(a,b,route):
    e=EXPECTED[route]
    assert fingerprint(a)==fingerprint(b)==e["sha"], "retained authoritative trace changed"
    aa,bb=[[p for p in rows if p["type"]=="pose"] for rows in (a,b)]
    assert len(aa)==len(bb)
    ids=[{},{}]
    stationary=collections.Counter()
    changes=collections.Counter()
    samples=[]
    for p,q in zip(aa,bb):
        key=ids[0].setdefault(p["id"],len(ids[0]))
        assert key==ids[1].setdefault(q["id"],len(ids[1]))
        assert {k:v for k,v in p.items() if k not in DISPLAY|{"id"}} == {k:v for k,v in q.items() if k not in DISPLAY|{"id"}}, (p,q)
        eligible=(p["role"] in ROLES and p["team"]==1 and p["alive"] and p["visible"] and p["combat_started"]
                  and p["polished"] and p["anim"]=="walk" and not p["moving"] and not p["attacking"]
                  and math.hypot(p["dx"],p["dy"])<0.20)
        stationary[key]=stationary[key]+1 if eligible else 0
        should_settle=stationary[key]>=3 and p["displayed_anim"]=="walk" and p["displayed_cel"] in range(1,6)
        if should_settle:
            assert (q["displayed_anim"],q["displayed_cel"])==("idle",0), (p,q)
            changes[p["role"]]+=1
            samples.append({"role":p["role"],"frame":p["engine_frame"],"old_cel":p["displayed_cel"]})
        else:
            assert all(p[k]==q[k] for k in DISPLAY), (p,q)
    assert dict(changes)==e["expected"], (route,changes,e)
    for role in ROLES:
        def lifecycle(ps):
            return {(p["displayed_anim"],p["displayed_cel"]) for p in ps if p["team"]==1 and p["role"]==role and p["visible"]}
        assert lifecycle(aa)==lifecycle(bb), (route,role)
    return {"route":route,"gameplay_sha256":fingerprint(a),"poses_per_side":len(aa),"settled_samples":dict(changes),"samples":samples}

def main():
    root=Path(sys.argv[1])
    route=sys.argv[2]
    dirs=[root/"baseline",root/"candidate"]
    rows=[[json.loads(s) for s in (d/"events.jsonl").read_text().splitlines()] for d in dirs]
    report=compare(*rows,route)
    reports=[json.loads((d/"report.json").read_text()) for d in dirs]
    assert reports[0]["native"]==reports[1]["native"], "native length changed"
    assert int(reports[0]["native"]["frames"])==EXPECTED[route]["frames"]
    pcm=[hashlib.sha256((d/"mixer.wav").read_bytes()).hexdigest() for d in dirs]
    assert pcm[0]==pcm[1], ("PCM differs",pcm)
    report.update(native=reports[0]["native"],pcm_sha256=pcm[0])
    (root/"comparison.json").write_text(json.dumps(report,indent=2)+"\n")
    print(json.dumps(report,indent=2))

if __name__=="__main__":
    main()
