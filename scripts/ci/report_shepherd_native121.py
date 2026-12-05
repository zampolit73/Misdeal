"""Observational Shepherd coverage: record actual live rush and reset, not forced activation."""
import json
import sys
from pathlib import Path
from collections import defaultdict

def summarize(rows, route):
    spec = next(r for r in rows if r["type"] == "route_start")
    assert len(spec["fixture"]["roles"]) == 1 and not spec["fixture"]["upgrades"]
    deployments = [r for r in rows if r["type"] == "fixture_deployment"]
    assert len(deployments) == 1 and deployments[0]["legal"], deployments
    plans = [r for r in rows if r["type"] == "fixture_plan"]
    assert len(plans) == 1 and plans[0]["mode"] == "hold" and plans[0]["delay"] == 12, plans
    states = [r for r in rows if r["type"] == "special" and r["kind"] == "whistle"]
    assert states, "Missing real whistle controller"
    actors = defaultdict(dict)
    for r in rows:
        if r["type"] == "special_actor" and r["role"] == "ossuary_lamb":
            actors[r["engine_frame"]][r["id"]] = r
    transitions = []
    previous = None
    for r in states:
        state = tuple(r[k] for k in ("phase","warnings","rushes","expiries"))
        if previous != state:
            transitions.append({"frame":r["engine_frame"],**dict(zip(("phase","warnings","rushes","expiries"),state))})
            previous = state
    rush = [r for r in states if r["phase"] == 2]
    boosted = [a for r in rush for a in actors[r["engine_frame"]].values()
               if a["alive"] and a["rush_target_role"] and abs(a["rush_multiplier"]-1.35)<1e-5]
    reset = []
    for a,b in zip(states,states[1:]):
        if b["expiries"] > a["expiries"]:
            for uid,prior in actors[a["engine_frame"]].items():
                now = actors[b["engine_frame"]].get(uid)
                if prior["alive"] and prior["rush_multiplier"]>1 and now and now["alive"] and now["rush_multiplier"]==1 and not now["rush_target_role"]:
                    reset.append({"frame":b["engine_frame"],"actor":uid})
    maxima = {k:max(r[k] for r in states) for k in ("warnings","rushes","expiries")}
    coverage = {"warning":maxima["warnings"]>0,"real_boosted_rush":bool(boosted),"living_lamb_expiry_reset":bool(reset)}
    return {"route":route,"deployment":deployments[0],"plan":plans[0],"natural_won":next(r["won"] for r in rows if r["type"]=="natural_result"),
            "maxima":maxima,"transitions":transitions,"boosted_actor_samples":len(boosted),"live_expiry_resets":reset,
            "coverage":coverage,"not_observed":[k for k,v in coverage.items() if not v],
            "limits":"Legal direct fixture placement and plan population, not input UI acceptance. Zero triggers remain coverage gaps."}

if __name__=="__main__":
    out=Path(sys.argv[1])
    report=summarize([json.loads(s) for s in (out/"events.jsonl").read_text().splitlines()],sys.argv[2])
    (out/"special121.json").write_text(json.dumps(report,indent=2)+"\n")
    print(json.dumps(report,indent=2))
