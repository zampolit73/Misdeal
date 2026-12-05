"""Compare matched native 11.3 fights with evidence-scoped late hit recovery."""
import collections
import hashlib
import json
import sys
from pathlib import Path
from verify_enemy103_live import fingerprint

EXPECTED = {
  "court_solo": {
    "ash_scrivener": 5
  },
  "medic_solo": {
    "road_field_medic": 2
  },
  "bone_warden": {
    "bone_warden": 27
  },
  "funeral_procession": {
    "pallbearer": 20
  },
  "threadbare_theatre": {
    "bone_marionette": 23
  },
  "crypt_guard": {
    "crypt_guard": 15
  },
  "lab_solo": {
    "unstable_homunculus": 5,
    "plague_alchemist": 10
  },
  "broken_signpost": {
    "road_spearman": 5
  },
  "bone_shepherd": {
    "ossuary_lamb": 10,
    "bone_shepherd": 5
  },
  "defiled_laboratory": {
    "unstable_homunculus": 20
  },
  "lantern_solo": {
    "oil_acolyte": 5,
    "lantern_archer": 5
  }
}
BASELINE = {
  "court_solo": {
    "frames": 949,
    "sha": "22060fcbfc34e8d23f12f9859af54e23e12121483f1cf5df02a35c39a5dded99",
    "rows": 5777
  },
  "medic_solo": {
    "frames": 1115,
    "sha": "ba3e808676d9037364ce37c653939ae6ad0ec7b488cca91738920cff2dbf98c5",
    "rows": 4534
  },
  "bone_warden": {
    "frames": 1279,
    "sha": "7f2c128723a33819ca5c4019f11d37bd2a5b8ee819bc9f1a4cf1eb61cbc4e4d0",
    "rows": 8826
  },
  "funeral_procession": {
    "frames": 693,
    "sha": "78db7c57513f0578c72e985e00f5467024108af9e55a6a8484116deb05ba6958",
    "rows": 4233
  },
  "threadbare_theatre": {
    "frames": 713,
    "sha": "87437ea9af51e7659dd69cdb14c2d7fc9b84e18f1af8011579005badc5d2077c",
    "rows": 5078
  },
  "crypt_guard": {
    "frames": 784,
    "sha": "a584fd2d044102a8ab5cc702421e214fff3a5c1ec615bf44872adc7c68794ff8",
    "rows": 4828
  },
  "lab_solo": {
    "frames": 974,
    "sha": "7d9a469bfac70bb07aabe798d986e5d4b22931c13cd4322b5a66f474147f999e",
    "rows": 4920
  },
  "broken_signpost": {
    "frames": 472,
    "sha": "fbd3ff4abdaae9ed67ea0d277f8a1297e8722bd9f0361d877ac13e222fa0abd7",
    "rows": 2362
  },
  "bone_shepherd": {
    "frames": 571,
    "sha": "fa6ced9d91099c92c967874456b5066a679f41cea29ca34ff5e77bdc09c50f10",
    "rows": 4016
  },
  "defiled_laboratory": {
    "frames": 644,
    "sha": "85c21aebcba0d603f9e487207a3ccacf0460438c3cc7e87e0d8a5f9e63ca71bd",
    "rows": 4556
  },
  "lantern_solo": {
    "frames": 1036,
    "sha": "e47ab89673a854da2a8b5b0c6113628ceaca340cfbde7cf2300cdafcab20d758",
    "rows": 7336
  }
}
ROLES = ["ash_scrivener","bone_marionette","bone_shepherd","bone_warden","crypt_guard","lantern_archer","oil_acolyte","ossuary_lamb","pallbearer","plague_alchemist","road_field_medic","road_spearman","unstable_homunculus"]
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
    assert fingerprint(a)==fingerprint(b)==BASELINE[route]["sha"], "authoritative trace changed from retained integrated capture"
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
    assert int(reports[0]["native"]["frames"])==BASELINE[route]["frames"], "retained native length changed"
    pcm=[hashlib.sha256((d/"mixer.wav").read_bytes()).hexdigest() for d in dirs]
    assert pcm[0]==pcm[1],("PCM differs",pcm)
    report.update(native=reports[0]["native"],pcm_sha256=pcm[0])
    (root/"comparison.json").write_text(json.dumps(report,indent=2)+"\n")
    print(json.dumps(report,indent=2))


if __name__=="__main__":
    main()
