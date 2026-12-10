"""QC-16: accept only paired stationary hero texture differences."""
import collections
import hashlib
import json
import math
import pathlib
import sys

a, b = map(pathlib.Path, sys.argv[1:3])
read = lambda p: [json.loads(line) for line in (p / "events.jsonl").read_text().splitlines()]
def normalized(rows):
    ids = {}
    def visit(v):
        if isinstance(v, dict):
            return {k: ids.setdefault(x, len(ids)+1) if k == "id" and type(x) is int else visit(x) for k,x in v.items()}
        if isinstance(v, list):
            return [visit(x) for x in v]
        return v
    return [visit(r) for r in rows]
ra, rb = normalized(read(a)), normalized(read(b))
assert len(ra) == len(rb)
changes = collections.Counter()
eligible = collections.Counter()
stop_a = { (r["sample"],r["id"]):r for r in ra if r["type"]=="hero_stop_pose" }
stop_b = { (r["sample"],r["id"]):r for r in rb if r["type"]=="hero_stop_pose" }
assert stop_a and stop_a.keys() == stop_b.keys()
for x,y in zip(ra,rb):
    assert x["type"] == y["type"]
    if x["type"] == "hero_stop_pose":
        assert x["enabled"] is False and y["enabled"] is True
        assert {k:v for k,v in x.items() if k not in ("enabled","settle_elapsed","walk_cel","idle_zero")} == {k:v for k,v in y.items() if k not in ("enabled","settle_elapsed","walk_cel","idle_zero")}
        if x["walk_cel"] != y["walk_cel"] or x["idle_zero"] != y["idle_zero"]:
            assert x["state"]=="walk" and x["walk_cel"] in range(1,6) and y["walk_cel"]==-1 and y["idle_zero"] is True
            assert x["alive"] and x["combat_started"] and not x["moving"] and not x["attacking"]
            assert math.hypot(x["dx"],x["dy"]) < .2 and y["settle_elapsed"]>=.0499
            eligible[x["role"]]+=1
    elif x["type"] == "pose" and x != y:
        assert x["team"]==0 and x["role"] in ("knight","ranger","mage")
        s,t=stop_a[x["sample"],x["id"]],stop_b[y["sample"],y["id"]]
        assert x["cel"]==s["walk_cel"] and y["cel"]==t["walk_cel"]
        assert s["walk_cel"] in range(1,6) and t["idle_zero"] and y["cel"]==-1
        assert {k:v for k,v in x.items() if k!="cel"}=={k:v for k,v in y.items() if k!="cel"}
        changes[x["role"]]+=1
    else:
        assert x==y, (x,y)
assert changes == eligible, (changes,eligible)
assert (a/"mixer.wav").read_bytes()==(b/"mixer.wav").read_bytes()
report={"paired_rows":len(ra),"changed_hero_poses":dict(changes),"total_changed":sum(changes.values()),"positive_coverage":bool(changes),"exact_pcm":True,"pcm_sha256":hashlib.sha256((a/"mixer.wav").read_bytes()).hexdigest(),"note":"Zero changed poses is a coverage gap, not evidence of improvement."}
print(json.dumps(report,indent=2))
(a.parent/"hero_stop_comparison.json").write_text(json.dumps(report,indent=2)+"\n")
