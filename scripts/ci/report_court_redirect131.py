"""Search report; no positive result is required, and absence remains a coverage gap."""
import json
import math
import sys
from pathlib import Path


def run(directory):
    rows = [json.loads(s) for s in (directory / "events.jsonl").read_text().splitlines()]
    group = lambda kind: [r for r in rows if r["type"] == kind]
    case, result, plan = (group(kind) for kind in ("case", "result", "plan"))
    assert len(case) == len(result) == len(plan) == 1 and not group("failure")
    case, result, plan = case[0], result[0], plan[0]
    assert case["forced_damage"] is False and case["fixed_fps"] == 60
    assert plan["front"] == case["front"] and plan["front_tactic"] == "defense" and plan["rear_tactic"] == case["tactic"]
    placement = group("placement")
    assert len(placement) == 2 and {p["role"] for p in placement} == {case["front"], "knight"}
    for p in placement:
        x,y,w,h = p["region"]
        r = p["body_radius"]
        px,py = p["p"]
        assert p["enabled"] and x+r-0.001 <= px <= x+w-r+0.001 and y+r-0.001 <= py <= y+h-r+0.001
    assert math.dist(placement[0]["p"],placement[1]["p"]) >= sum(p["body_radius"] for p in placement)+10
    samples = group("snapshot")
    assert len(samples) > 1 and len(group("start_input")) == 1
    previous = samples[0]
    strict = []
    warning_marks = []
    for sample in samples[1:]:
        assert sample["engine_frame"] > previous["engine_frame"]
        if sample["warnings"] > previous["warnings"]:
            warning_marks.append({"frame":sample["engine_frame"],"mark_id":sample["mark_id"],
                                  "heroes":sample["heroes"],"guards":sample["guards"],"scribe":sample["scribe"]})
        if sample["phase"] == "active" and sample["redirects"] > previous["redirects"]:
            before = {g["id"]:g for g in previous["guards"]}
            heroes_before = {h["id"]:h for h in previous["heroes"] if h["alive"]}
            heroes_after = {h["id"]:h for h in sample["heroes"] if h["alive"]}
            mark = sample["mark_id"]
            for g in sample["guards"]:
                old = before.get(g["id"])
                if not old or not old["alive"] or not g["alive"]:
                    continue
                old_target = old["target_id"]
                if (old_target and mark and old_target != mark and g["target_id"] == mark and
                        old_target in heroes_before and old_target in heroes_after and mark in heroes_after):
                    strict.append({"frame":sample["engine_frame"],"guard_id":g["id"],
                                   "old_target_id":old_target,"old_target_role":heroes_after[old_target]["role"],
                                   "mark_id":mark,"mark_role":heroes_after[mark]["role"],
                                   "counter_delta":sample["redirects"]-previous["redirects"],
                                   "prior_phase":previous["phase"]})
        previous = sample
    output={"case":case,"result":result,"placement":placement,"plan":plan,
            "samples":len(samples),"max_redirects":max(s["redirects"] for s in samples),
            "warning_marks":warning_marks,"strict_redirects":strict}
    (directory / "report.json").write_text(json.dumps(output,indent=2)+"\n")
    print(directory.name, "strict=",len(strict), "counter=",output["max_redirects"])
    return output


if __name__=="__main__":
    root=Path(sys.argv[1])
    runs=[run(p) for p in sorted(root.iterdir()) if p.is_dir() and (p/"events.jsonl").exists()]
    assert len(runs)==4
    result={"schema":"misdeal-court-redirect131-search-v1","completed_cases":len(runs),
            "strict_events":sum(len(r["strict_redirects"]) for r in runs),"cases":runs}
    (root/"search.json").write_text(json.dumps(result,indent=2)+"\n")
