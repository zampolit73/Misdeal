"""Verify recorded sources, exact 6.4 baseline, 2x2 actual planner matrix."""
import hashlib
import itertools
import json
import statistics
import sys
from pathlib import Path

from verify_battery_slot_pressure import close, pairs_summary
from verify_kennels_slot_pressure import read, stats, digest, loss_pct

PROFILES = ("early_knight_solo", "early_ranger_solo", "early_mage_solo",
            "mid_knight_solo", "mid_ranger_solo", "mid_mage_ranger", "mid_mage_trio", "mid_ranger_mage",
            "late_knight_solo", "late_mage_trio", "late_mage_ranger_jack")
POLICIES = ("spread", "quick", "focus", "quick_focus")


def main():
    raw = read(sys.argv[1])
    fixture = read("docs/qa/combat_diversity_47/profiles.json")
    profiles = {p["id"]:p for p in fixture["profiles"]}
    previous = read("docs/qa/combat_diversity_64/cases.json")
    historical = {(r["profile"], r["formation"]):r for r in previous["cases"] if r["candidate"]=="b" and r["policy"]=="spread"}
    rt=raw["summary"]
    assert rt["failures"] == rt["caption_body_intersections"] == rt["caption_owner_errors"] == 0
    assert rt["cases"]==88 and rt["profiles"]==11 and rt["groups"]==22 and rt["contact_hits"]>0
    cases = {(r["profile"],r["formation"],r["policy"]):r for r in raw["cases"]}
    assert len(cases)==len(raw["cases"])==88
    assert set(cases)==set(itertools.product(PROFILES,(0,1),POLICIES))
    for key,row in cases.items():
        p,f,policy=key
        source=profiles[p]["source"]
        rec=profiles[p]["record_line"]
        assert hashlib.sha256(rec.encode()).hexdigest()==profiles[p]["record_line_sha256"]
        assert json.loads(rec[8:])["state"]==source
        assert row["candidate"]=="b" and row["finished"] and row["seed"]==713 and row["next_slot"]==profiles[p]["next_slot"] and not row["historic_stat_drift"]
        assert row["start_hp"]==source["hp"] and row["start"]==cases[p,f,"spread"]["start"]
        assert close(sum(source["hp"].values())-sum(row["end_hp"][role] for role in source["party"]),row["hp_loss"])
        assert set(row["downed"])=={role for role in source["party"] if row["end_hp"][role]<=0}
        actual=stats(row)
        expected_roles=set(source["party"])
        if source["build"]["event_outcomes"].get("jack")=="recruited":
            expected_roles.add("jack")
        assert set(actual)==expected_roles==set(row["end_hp"])
        for role in source["party"]:
            eff=source["build"]["effective"][role]
            expected=[source["hp"][role],eff["hp"],eff["damage"],eff["attack_interval"],eff["attack_range"],eff["move_speed"]]
            assert all(close(a,b) for a,b in zip(actual[role],expected,strict=True))
        repaired=(p,f)==("late_mage_ranger_jack",0)
        assert bool(row["adjustments"])==repaired
        assert row["adjustments"]==cases[p,f,"spread"]["adjustments"]
        if repaired:
            assert len(row["adjustments"])==1
            change=row["adjustments"][0]
            assert change["role"]=="mage" and change["from"]==[512.0,327.0]
            assert change["to"][0]<change["from"][0] and change["to"][1]==change["from"][1]
            assert next(u["position"] for u in row["start"] if u["role"]=="mage")==change["to"]
        elif policy=="spread":
            # Exact observed replay, not a simulated control, on the same fixed seed.
            for k,v in historical[p,f].items():
                assert row[k]==v, (key,k,row[k],v)
        assert len(row["cycles"])==row["warnings"]==row["resolves"]+row["cancellations"]
        hits=[h for c in row["cycles"] for h in c["contacts"]]
        assert len(hits)==row["contacts"] and close(sum(h["loss"] for h in hits),row["bolt_damage"])
        assert sum(c["status"]=="resolved" for c in row["cycles"])==row["resolves"]
        for c in row["cycles"]:
            if c["status"]=="cancelled":
                assert c["resolve_time"]<0 and not c["contacts"]
                continue
            assert c["status"]=="resolved" and c["resolve_time"]-c["warning_time"]>=1.3-0.018
            x,y,w,h=c["lane"]
            roles=[hit["role"] for hit in c["contacts"]]
            assert len(set(roles))==len(roles) and set(roles)<=expected_roles
            for hit in c["contacts"]:
                px,py=hit["point"]
                assert x<=px<x+w and y<=py<y+h and hit["loss"]>=0
            for safe in c["safe"]:
                px,py=safe["point"]
                assert not (x<=px<x+w and y<=py<y+h) and safe["role"] not in roles
        assert set(row["orders"])==set(row["history"])==set(source["party"])
        quick=policy in ("quick","quick_focus")
        focus=policy in ("focus","quick_focus")
        for role,orders in row["orders"].items():
            assert len(orders)==2
            assert orders[0]=={"tactic":"defense","priority":"nearest","condition":"time","limit":2 if quick else 4,"target":None}
            expected={"tactic":"assault","priority":"nearest","condition":"time","limit":4,"target":row["operator"] if focus else None}
            if focus:
                assert orders[1]["spawn_slot"]>=0
                expected["spawn_slot"]=orders[1]["spawn_slot"]
            assert orders[1]==expected
            events=row["history"][role]
            assert events[0]["kind"]=="start" and events[0]["stage"]==1
            for event in events:
                if event["kind"]=="start" and event["stage"]==2:
                    assert event["assigned"]==(row["operator"] if focus else "—")
                    assert event["time"]>=orders[0]["limit"]-0.018
        if row["win"]:
            assert row["operator_death_second"]>=0

    def compare(a,b,group):
        pairs=[(cases[p,f,a],cases[p,f,b]) for p,f in group]
        return pairs_summary(pairs)

    keys=list(itertools.product(PROFILES,(0,1)))
    groups={"all":keys,"mid":[k for k in keys if k[0].startswith("mid_")],
            "early_solos":[k for k in keys if k[0].startswith("early_")],
            "solo":[k for k in keys if len(profiles[k[0]]["source"]["party"])==1],
            "wounded":[k for k in keys if any(u["hp"]<u["max_hp"] for u in cases[k[0],k[1],"spread"]["start"] if u["team"]==0 and u["role"]!="jack")],
            "duo_trio":[k for k in keys if len(profiles[k[0]]["source"]["party"])>1]}
    contrasts={f"{a}_to_{b}":{name:compare(a,b,group) for name,group in groups.items()}
               for a,b in [("spread","quick"),("spread","focus"),("spread","quick_focus"),("quick","quick_focus"),("focus","quick_focus")]}
    policies={}
    for policy in POLICIES:
        rows=[cases[p,f,policy] for p,f in keys]
        d=digest(rows)
        d.update({k:sum(r[k] for r in rows) for k in ("warnings","resolves","cancellations","contacts","bolt_damage")})
        d["operator_death_mean_s"]=round(statistics.mean(r["operator_death_second"] for r in rows if r["operator_death_second"]>=0),3)
        d["operator_second_order_targets"]=sum(any(e["kind"]=="target" and e["stage"]==2 and e["actual"]==r["operator"] for e in events) for r in rows for events in r["history"].values())
        d["actual_second_orders"]=sum(any(e["kind"]=="start" and e["stage"]==2 for e in events) for r in rows for events in r["history"].values())
        d["first_bolt_human_contacts"]=sum(sum(x["role"]!="jack" for x in r["cycles"][0]["contacts"]) for r in rows if r["cycles"])
        d["defeats"]=[{"profile":r["profile"],"formation":r["formation"],"downed":r["downed"]} for r in rows if not r["win"]]
        policies[policy]=d
    out={"runtime":rt, "exact_spread_replays":21,"repaired_spread_groups":1, "policies":policies,"contrasts":contrasts}
    Path(sys.argv[2]).write_text(json.dumps(out,indent=2,sort_keys=True)+"\n")
    print("BATTERY_TACTICAL_PRESSURE",json.dumps(out,sort_keys=True))


if __name__=="__main__":
    main()
