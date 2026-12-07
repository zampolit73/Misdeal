"""Verify full matched real F6 pressure matrix and compare frozen B evidence."""
import argparse
import itertools
import json
import math
import statistics
from collections import Counter
from pathlib import Path

from verify_kennels_tactical_audit import validate_sources, wounded, close, pct, read, sha

ROOT = Path("docs/qa/combat_diversity_57")
BOOSTS = (0, 25, 50)
POLICIES = ("default", "staged")

def digest(rows):
    return {
        "cases": len(rows), "wins": sum(r["win"] for r in rows),
        "downs": sum(len(r["downed"]) for r in rows),
        "mean_loss_pct": round(statistics.mean(map(pct, rows)), 3),
        "median_loss_pct": round(statistics.median(map(pct, rows)), 3),
        "max_loss_pct": round(max(map(pct, rows)), 3),
        "mean_seconds": round(statistics.mean(r["seconds"] for r in rows), 3),
        "warnings": sum(r["warnings"] for r in rows), "launches": sum(r["launches"] for r in rows),
        "contacts": sum(r["contacts"] for r in rows), "intercepts": sum(r["intercepts"] for r in rows),
        "misses": sum(r["misses"] for r in rows),
        "lunge_damage": round(sum(r["lunge_damage"] for r in rows), 3),
        "handler_death_cancel": sum(p.get("reason") == "handler_died" for r in rows for p in r["paths"]),
        "staged_switches": sum(any(j["kind"]=="start" and j["stage"] == 2 for j in r["history"].get(r["hunter_role"],[])) for r in rows),
        "staged_reasons": dict(Counter(j["reason"] for r in rows for j in r["history"].get(r["hunter_role"],[]) if j["kind"] == "end" and j["stage"] == 1))
    }

def compare(rows, base):
    ds = [pct(a)-pct(b) for a,b in zip(rows,base)]
    return {"mean_delta_pp": round(statistics.mean(ds),3), "less": sum(d < -1e-6 for d in ds), "more": sum(d > 1e-6 for d in ds), "equal": sum(abs(d)<=1e-6 for d in ds)}

def main():
    cli = argparse.ArgumentParser()
    cli.add_argument("output", type=Path)
    cli.add_argument("raw", nargs=3, type=Path)
    args = cli.parse_args()
    profiles = validate_sources()
    historical = {(r["profile"],r["formation"]): r for r in read(ROOT/"results.json")["cases"] if r["policy"] == "default"}
    inputs = [read(p) for p in args.raw]
    summaries = {d["summary"]["hound_hp_percent"]:d["summary"] for d in inputs}
    assert set(summaries) == set(BOOSTS)
    for s in summaries.values():
        assert s["cases"] == 108 and s["profiles"] == 27 and s["failures"] == 0
        assert s["contact_hits"] == s["correct_contacts"] > 0 and s["caption_rects"] > 0
    rows = [r for d in inputs for r in d["cases"]]
    cases = {(r["profile"],r["formation"],r["hound_hp_percent"],r["policy"]):r for r in rows}
    expected = set(itertools.product(profiles, (0,1), BOOSTS, POLICIES))
    assert set(cases) == expected and len(rows) == len(cases) == 324
    for key,r in cases.items():
        id, f, boost, policy = key
        p = profiles[id]["source"]
        b = cases[id,f,0,"default"]
        assert r["finished"] and r["next_slot"] == 3 and r["encounter"] == "qa_diversity_cursed_kennels" and not r["historic_stat_drift"], key
        assert r["start_hp"] == p["hp"]
        assert len(r["start"]) == len(b["start"])
        dog_count = 0
        for u, v in zip(r["start"],b["start"]):
            if u["team"] == 1 and u["role"] == "bone_thrall":
                dog_count += 1
                assert close(u["hp"],v["hp"]*(1+boost/100)) and close(u["max_hp"],v["max_hp"]*(1+boost/100)), (key, u, v)
                assert {k:z for k,z in u.items() if k not in ("hp","max_hp")} == {k:z for k,z in v.items() if k not in ("hp","max_hp")}, key
            else:
                assert u == v, (key, u, v)
            if u["team"] == 0 and u["role"] != "jack":
                e = p["build"]["effective"][u["role"]]
                for k,vv in {"hp":p["hp"][u["role"]],"max_hp":e["hp"],"damage":e["damage"],"interval":e["attack_interval"],"attack_range":e["attack_range"],"speed":e["move_speed"]}.items():
                    assert close(u[k],vv), (key,k)
        assert dog_count == 2
        if boost == 0 and policy == "default":
            old = historical[id,f]
            for k in ("win","downed","warnings","launches","contacts","intercepts","misses","cancellations","lunge_hits","paths","start_hp","end_hp"):
                assert r[k] == old[k], (key,k)
            assert close(r["hp_loss"], old["hp_loss"]) and close(r["seconds"],old["seconds"])
            assert sha(json.dumps(r["ledger"],separators=(",",":"),sort_keys=True).encode()) == old["ledger_sha256"], (key,"exact frozen damage ledger")
        assert close(sum(p["hp"][h]-r["end_hp"][h] for h in p["party"]),r["hp_loss"])
        assert set(r["downed"]) == {h for h in p["party"] if r["end_hp"][h] <= 0}
        assert set(r["orders"]) == set(r["history"]) == set(p["party"])
        for role,orders in r["orders"].items():
            if policy=="staged" and role==r["hunter_role"]:
                first,last=orders
                assert first["tactic"]=="assault" and first["condition"]=="personal_kill" and first["limit"]==5 and first["target"] is None
                assert last["tactic"]=="hunt" and last["target"]==r["handler"]
                journal=r["history"][role]
                switches=[j for j in journal if j["kind"]=="start" and j["stage"]==2]
                assert len(switches)<=1
                if switches:
                    j=switches[0]
                    ends=[x for x in journal if x["kind"]=="end" and x["stage"]==1]
                    assert j["assigned"]==r["handler"] and len(ends)==1 and ends[0]["reason"] in ("personal_kill","timeout")
                    assert close(ends[0]["time"],j["time"]) and j["time"]<=5.05
                    if ends[0]["reason"]=="personal_kill":
                        assert any(x["kind"]=="kill" and x["stage"]==1 and close(x["time"],j["time"]) for x in journal)
            else:
                assert len(orders)==1 and orders[0]["tactic"]=="assault" and orders[0]["target"] is None
        if policy=="staged":
            assert r["hunter_role"] == next(role for role in ("mage","ranger","knight") if role in p["party"])
        else:
            assert r["hunter_role"]==""
        paths=r["paths"]
        counts=Counter(x["status"] for x in paths)
        assert len(paths)==r["warnings"] and counts["contact"]==r["contacts"] and counts["miss"]==r["misses"]
        assert r["warnings"]>=r["launches"]>=r["contacts"]+r["misses"]
        assert sum(x["status"]=="contact" and x["marked"]!=x["victim"] for x in paths)==r["intercepts"]
        lunge=[h for h in r["ledger"] if h["lunge"] and h["amount"]>0]
        assert len(lunge)==r["lunge_hits"] and close(sum(h["amount"] for h in lunge),r["lunge_damage"])
    grouped={}
    for boost,policy in itertools.product(BOOSTS,POLICIES):
        subset=[r for r in rows if r["hound_hp_percent"]==boost and r["policy"]==policy]
        stat=digest(subset)
        for label,pred in (("solo",lambda r:len(r["start_hp"])==1),("duo",lambda r:len(r["start_hp"])==2),("wounded",lambda r:wounded(profiles[r["profile"]]))):
            group=[r for r in subset if pred(r)]
            stat[label]=digest(group)
        stat["vs_original_same_policy"]=compare(subset,[cases[r["profile"],r["formation"],0,policy] for r in subset])
        stat["vs_same_boost_default"]=compare(subset,[cases[r["profile"],r["formation"],boost,"default"] for r in subset])
        grouped[f"{boost}/{policy}"]=stat
    report={"diagnostic_only":True,"profiles_sha256":sha((ROOT/"profiles.json").read_bytes()),
            "frozen_57_results_sha256":sha((ROOT/"results.json").read_bytes()),
            "summaries":summaries,"cases":len(cases),"frozen_b_exact_ledgers":len(historical),"by_variant":grouped}
    report["case_results"]=[{**{k:r[k] for k in ("profile","formation","hound_hp_percent","policy","hp_loss","win","downed","seconds","start_hp","end_hp","hunter_role","handler_death_second","warnings","launches","contacts","intercepts","misses","lunge_damage")},
                            "stage_switch":[j for j in r["history"].get(r["hunter_role"],[]) if j["kind"]=="end"],
                            "ledger_sha256":sha(json.dumps(r["ledger"],separators=(",",":"),sort_keys=True).encode())}
                           for r in sorted(rows,key=lambda r:(r["profile"],r["formation"],r["hound_hp_percent"],r["policy"]))]
    args.output.write_text(json.dumps(report,ensure_ascii=False,separators=(",",":"))+"\n")
    print("KENNELS_PRESSURE_SUMMARY",json.dumps({k:v for k,v in report.items() if k!="case_results"},separators=(",",":")))
    assert all(s["caption_body_intersections"]==s["caption_owner_errors"]==0 for s in summaries.values()), "caption issue: evidence retained"

if __name__=="__main__":
    main()
