"""Verify actual damage-only triplets, frozen 6.5 and predeclared balance gate."""
import hashlib
import itertools
import json
import math
import statistics
import sys
from pathlib import Path

from verify_battery_tactical import PROFILES
from verify_battery_slot_pressure import close, pairs_summary
from verify_kennels_slot_pressure import read, stats, digest, loss_pct

FACTORS=(170,135,115)
POLICIES=("spread","quick")


def main():
    raw=read(sys.argv[1])
    fixture=read("docs/qa/combat_diversity_47/profiles.json")
    profiles={p["id"]:p for p in fixture["profiles"]}
    prior=read("docs/qa/combat_diversity_65/cases.json")
    previous={(r["profile"],r["formation"],r["policy"]):r for r in prior["cases"] if r["policy"] in POLICIES}
    rt=raw["summary"]
    assert rt["failures"]==rt["caption_body_intersections"]==rt["caption_owner_errors"]==0
    assert rt["cases"]==132 and rt["triplets"]==44 and rt["profiles"]==11
    assert rt["proof_contacts"]>0 and rt["contact_hits"]>0 and rt["caption_rects"]>0
    cases={(r["profile"],r["formation"],r["policy"],r["damage_percent"]):r for r in raw["cases"]}
    assert len(cases)==len(raw["cases"])==132
    assert set(cases)==set(itertools.product(PROFILES,(0,1),POLICIES,FACTORS))
    exact=0
    raw_proofs=0
    unmitigated=0
    first_lock_matches=0
    for (p,f,policy,factor),row in cases.items():
        source=profiles[p]["source"]
        record=profiles[p]["record_line"]
        assert hashlib.sha256(record.encode()).hexdigest()==profiles[p]["record_line_sha256"]
        assert json.loads(record[8:])["state"]==source
        assert row["candidate"]=="b" and row["finished"] and row["seed"]==713 and row["next_slot"]==profiles[p]["next_slot"] and not row["historic_stat_drift"]
        assert row["start_hp"]==source["hp"]
        base=cases[p,f,policy,170]
        assert row["start"]==base["start"] and row["orders"]==base["orders"] and row["adjustments"]==base["adjustments"]
        assert row["adjustments"]==previous[p,f,policy]["adjustments"]
        if factor==170:
            for k,v in previous[p,f,policy].items():
                assert row[k]==v,(p,f,policy,k,row[k],v)
            exact+=1
            assert not row["pressure_contacts"]
        assert close(sum(source["hp"].values())-sum(row["end_hp"][role] for role in source["party"]),row["hp_loss"])
        assert set(row["downed"])=={role for role in source["party"] if row["end_hp"][role]<=0}
        actual=stats(row)
        roles=set(source["party"])
        if source["build"]["event_outcomes"].get("jack")=="recruited":
            roles.add("jack")
        assert set(actual)==roles==set(row["end_hp"])
        assert set(row["history"])==set(row["orders"])==set(source["party"])
        for role in source["party"]:
            eff=source["build"]["effective"][role]
            expected=[source["hp"][role],eff["hp"],eff["damage"],eff["attack_interval"],eff["attack_range"],eff["move_speed"]]
            assert all(close(a,b) for a,b in zip(actual[role],expected,strict=True))
            assert row["orders"][role]==[
                {"condition":"time","limit":4 if policy=="spread" else 2,"priority":"nearest","tactic":"defense","target":None},
                {"condition":"time","limit":4,"priority":"nearest","tactic":"assault","target":None}]
            assert row["history"][role][0]["kind"]=="start" and row["history"][role][0]["stage"]==1
            for e in row["history"][role]:
                if e["kind"]=="start" and e["stage"]==2:
                    assert e["assigned"]=="—" and e["time"]>=row["orders"][role][0]["limit"]-0.018
        assert math.isfinite(row["hp_loss"]) and row["seconds"]>0
        assert len(row["cycles"])==row["warnings"]==row["resolves"]+row["cancellations"]
        assert sum(c["status"]=="resolved" for c in row["cycles"])==row["resolves"]
        hits=[(i,h) for i,c in enumerate(row["cycles"]) for h in c["contacts"]]
        assert len(hits)==row["contacts"] and close(sum(h["loss"] for _,h in hits),row["bolt_damage"])
        if row["cycles"]:
            assert abs(row["cycles"][0]["warning_time"]-1.8)<=0.018
        if factor!=170:
            if base["cycles"]:
                assert row["cycles"]
                for k in ("warning_time","lock","lane","resolve_time"):
                    assert row["cycles"][0][k]==base["cycles"][0][k],(p,f,policy,factor,k)
                first_lock_matches+=1
                # Same real ordinary events strictly before first resolve;
                # avoid same-frame contact/terminal ordering at the boundary.
                first=base["cycles"][0]["resolve_time"]
                if first>=0:
                    assert [e for e in base["ledger"] if e["seconds"]<first-0.05]==[e for e in row["ledger"] if e["seconds"]<first-0.05]
            else:
                assert not row["cycles"]
            assert len(row["pressure_contacts"])==len(hits)
            native=next(u["damage"] for u in row["start"] if u["team"]==1 and u["role"]=="bone_archer")
            for proof,(i,hit) in zip(row["pressure_contacts"],hits,strict=True):
                assert proof["cycle"]==i and proof["role"]==hit["role"] and close(proof["loss"],hit["loss"])
                assert close(proof["source_damage"],native) and close(proof["factor"],factor/100)
                assert close(proof["raw"],native*factor/100)
                assert close(proof["loss"],proof["before"]-proof["after"])
                cap=min(proof["before"],proof["raw"]*proof["incoming_multiplier"])
                assert 0<=proof["loss"]<=cap+0.001
                raw_proofs+=1
                if close(proof["loss"],cap) and proof["before"]>cap+0.001:
                    unmitigated+=1
        for i,c in enumerate(row["cycles"]):
            x,y,w,h=c["lane"]
            ly=c["lock"][1]
            assert close(x,90) and close(w,1080) and close(y,max(279,ly-23)) and close(h,min(442,ly+23)-y)
            if i:
                assert row["cycles"][i-1]["release_time"]>=0
                assert abs(c["warning_time"]-row["cycles"][i-1]["release_time"]-3.0)<=0.018
            if c["status"]=="cancelled":
                assert c["resolve_time"]<0 and not c["contacts"]
                continue
            assert c["status"]=="resolved" and abs(c["resolve_time"]-c["warning_time"]-1.3)<=0.018
            if c["release_time"]>=0:
                assert abs(c["release_time"]-c["resolve_time"]-0.2)<=0.018
            actual_roles=[hit["role"] for hit in c["contacts"]]
            assert len(set(actual_roles))==len(actual_roles) and set(actual_roles)<=roles
            for hit in c["contacts"]:
                px,py=hit["point"]
                assert x<=px<x+w and y<=py<y+h and hit["loss"]>=0
            for safe in c["safe"]:
                px,py=safe["point"]
                assert not (x<=px<x+w and y<=py<y+h) and safe["role"] not in actual_roles
    assert exact==44 and raw_proofs==rt["proof_contacts"] and unmitigated>0
    keys=list(itertools.product(PROFILES,(0,1),POLICIES))
    groups={"all":keys,"mid":[k for k in keys if k[0].startswith("mid_")],
        "mid_spread":[k for k in keys if k[0].startswith("mid_") and k[2]=="spread"],
        "early_solos":[k for k in keys if k[0].startswith("early_")],
        "solo":[k for k in keys if len(profiles[k[0]]["source"]["party"])==1],
        "wounded":[k for k in keys if any(u["hp"]<u["max_hp"] for u in cases[*k,170]["start"] if u["team"]==0 and u["role"]!="jack")],
        "spread":[k for k in keys if k[2]=="spread"],"quick":[k for k in keys if k[2]=="quick"]}
    summaries={}
    for factor in FACTORS:
        d={}
        for group,kk in groups.items():
            rows=[cases[*k,factor] for k in kk]
            vals=digest(rows)
            vals.update({v:sum(r[v] for r in rows) for v in ("warnings","resolves","cancellations","contacts","bolt_damage")})
            d[group]=vals
        summaries[str(factor)]=d
    comparisons={str(factor):{name:pairs_summary([(cases[*k,170],cases[*k,factor]) for k in kk]) for name,kk in groups.items()} for factor in FACTORS[1:]}
    a=read("docs/qa/combat_diversity_64/cases.json")
    ordinary={(r["profile"],r["formation"],r["policy"]):r for r in a["cases"] if r["candidate"]=="a"}
    ordinary_mid=digest([ordinary[k] for k in groups["mid_spread"]])
    gate={}
    for factor in FACTORS[1:]:
        s=summaries[str(factor)]; b=summaries["170"]
        checks={"all_wins":s["all"]["wins"]==b["all"]["wins"]==44,
            "no_added_downs":all(s[g]["human_downs"]<=b[g]["human_downs"] for g in ("all","solo","wounded","mid")),
            "wounded_benefit":s["wounded"]["mean_carried_hp_loss_pct"]<=b["wounded"]["mean_carried_hp_loss_pct"]-5.0 or s["wounded"]["human_downs"]<b["wounded"]["human_downs"],
            "mid_pressure":s["mid_spread"]["mean_carried_hp_loss_pct"]>=ordinary_mid["mean_carried_hp_loss_pct"]+5.0}
        gate[str(factor)]={"checks":checks,"pass":all(checks.values())}
    recommended=next((factor for factor in FACTORS[1:] if gate[str(factor)]["pass"]),None)
    out={"runtime":rt,"exact_6_5_controls":exact,"first_lock_matches":first_lock_matches,"unmitigated_nonlethal_proofs":unmitigated,
         "factors":summaries,"paired_comparisons":comparisons,"ordinary_mid_spread":ordinary_mid,
         "diagnostic_gate":gate,"recommendation_percent":recommended}
    Path(sys.argv[2]).write_text(json.dumps(out,indent=2,sort_keys=True)+"\n")
    print("BATTERY_DAMAGE_PRESSURE "+json.dumps(out,sort_keys=True))


if __name__=="__main__":
    main()
