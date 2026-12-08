#!/usr/bin/env python3
"""Strict real campaign triplets: preserve the registered card and identical prior actions."""
import hashlib
import json
import math
import statistics
import sys
from pathlib import Path
from verify_kennels_campaign_trial import (
    need, rows, one, prefix, historical_pool_ids, last_deal_payments, compact_end,
    card_type, BATTLE, REWARD, TABLE,
)

MODES = ("control", "battery170", "battery135")
BATTERY = "res://scenes/dev/battery_campaign_trial/battle.tscn"
QA_ID = "qa_diversity_last_battery"
ROSTER = ["res://resources/units/bone_archer.tres"] + ["res://resources/units/skeleton.tres"]*2
CASES = Path("docs/qa/combat_diversity_67/cases.txt")
FOLLOWUP = Path("docs/qa/combat_diversity_67/solo_followup.txt")
FIXTURE = Path("docs/qa/combat_diversity_47/profiles.json")
CHECKS = 0


def check(value, message):
    global CHECKS
    CHECKS += 1
    need(value, message)


def read(path):
    raw = path.read_bytes()
    log = raw.decode("utf-8")
    bad = ("SCRIPT ERROR", "Parse Error", "Assertion failed", "BATTERY_CAMPAIGN_TRIAL_FAIL",
           "BATTERY_ORIGINAL_ART_FAIL", "Failed to load script")
    check(not any(x in log for x in bad), f"{path}: script error")
    errors = [l for l in log.splitlines() if l.startswith("ERROR:") and "resources still in use at exit" not in l]
    check(not errors, f"{path}: unexpected error: {errors[:5]}")
    control = [json.loads(l[8:]) for l in log.splitlines() if l.startswith("CONTROL ")]
    trial = [json.loads(l[14:]) for l in log.splitlines() if l.startswith("BATTERY_TRIAL ")]
    check(control and trial and control[-1]["kind"] == "summary" and control[-1]["status"] == "ended", f"{path}: no terminal run")
    check(one(control,"historical_pool")["ids"] == historical_pool_ids(), "wrong historical 46 cards")
    check(all(not r["save_error"] and QA_ID not in r["save"].get("formation",{}) and QA_ID not in r["save"].get("resolved_ids",[]) for r in trial), "bad save or leaked QA identity")
    return control, trial, hashlib.sha256(raw).hexdigest()


def bolt_evidence(a, mode, lane_bounds=None):
    factor = int(mode.removeprefix("battery"))
    check(a["factor"] == factor and a["actual_multiplier"] == factor/100 and a["art"] and a["enemies"] == ROSTER, "wrong selected A roles, B roster or factor")
    cycles = a["cycles"]
    check(a["warnings"] == len(cycles) == a["resolves"]+a["cancellations"], "warning cycle ledger")
    check(a["visual_discharges"] == a["resolves"], "visual / actual resolve mismatch")
    hits = [(i,h) for i,c in enumerate(cycles) for h in c["contacts"]]
    check(len(hits)==a["contacts"] and math.isclose(sum(h["loss"] for _,h in hits),a["bolt_damage"],abs_tol=1e-6),"contact loss ledger")
    for c in cycles:
        check(c["status"] in ("resolved","cancelled"), "invalid cycle")
        if lane_bounds is None:
            check(math.isclose(c["lane"][3],46), "invalid lane/cycle")
        else:
            # For the new independent cohort verify the exact authoritative
            # intersection, including the one-pixel clip at arena boundaries.
            x,y,w,h=lane_bounds
            lo=max(y,c["lock"][1]-23)
            hi=min(y+h,c["lock"][1]+23)
            check(hi>lo and all(math.isclose(v,e,abs_tol=1e-6) for v,e in zip(c["lane"],[x,lo,w,hi-lo],strict=True)),"invalid clipped lane geometry")
            for safe in c["safe"]:
                check(not (x<=safe["point"][0]<x+w and lo<=safe["point"][1]<hi),"safe actor within locked lane")
        if c["status"]=="resolved":
            check(abs(c["resolve_time"]-c["warning_time"]-1.3)<0.018, "lock timing changed")
            for h in c["contacts"]:
                check(c["lane"][1]-0.001<=h["point"][1]<=c["lane"][1]+c["lane"][3]+0.001, "strike outside locked lane")
    proofs = a["pressure_contacts"]
    if factor==135:
        check(len(proofs)==len(hits), "missing native HP proof")
        for p,(i,h) in zip(proofs,hits,strict=True):
            check(p["cycle"]==i and p["role"]==h["role"] and math.isclose(p["loss"],h["loss"],abs_tol=1e-6), "proof mismatch")
            check(math.isclose(p["raw"],p["source_damage"]*1.35,abs_tol=1e-6) and math.isclose(p["loss"],p["before"]-p["after"],abs_tol=1e-6) and 0<=p["loss"]<=min(p["before"],p["raw"]*p["incoming_multiplier"])+0.001, "actual native multiplier")
    else:
        check(not proofs,"original control must be unchanged")
    return {k:a[k] for k in ("factor","warnings","resolves","cancellations","contacts","bolt_damage","cycles","pressure_contacts")}


def route(control, trial, digest, mode, target, slot, lane_bounds=None):
    terminal=one(control,"summary")
    end=compact_end(terminal)
    check(end["boss_won"]!=end["failed"],"invalid terminal state")
    payments=last_deal_payments(control)
    starts,results=[r for r in rows(trial,"battle_start") if not r["details"]["wave"]],rows(trial,"battle_result")
    path=[r["path"] for r in rows(control,"scene")]
    check(path.count(BATTERY)==(len(starts) if mode!="control" and target else 0),"replacement escaped target")
    if not target:
        check(not starts and not results and not rows(trial,"resume_return"),"unexpected target")
        return {"log_sha256":digest,"target":"","end":end,"last_deals":payments}
    check(starts and len(starts)==len(results),"target missing terminal battle")
    wave_starts=[r for r in rows(trial,"battle_start") if r["details"]["wave"]]
    check(mode=="control" or not wave_starts,"unexpected Battery second wave")
    for w in wave_starts:
        check(w["actual"]["path"]==BATTLE and w["details"]["state"]["card"]==target,"bad ordinary second wave")
    for start,result in zip(starts,results,strict=True):
        for r in (start,result):
            a=r["actual"]
            check(a["path"]==(BATTLE if mode=="control" else BATTERY) and a["encounter"]==(target if mode=="control" else QA_ID) and not a["isolated"],"not actual campaign encounter")
        state=start["details"]["state"]
        check(state["slot"]==slot-1 and state["card"]==target,"wrong target start")
        check(result["details"]["seconds"]>0 and start["actual"]["formation"]==result["actual"]["formation"],"bad duration/formation")
        mounted={r["role"]:r for r in start["actual"]["humans_and_pet"]}
        check(all(math.isclose(mounted[r]["hp"],state["hp"][r]) for r in state["party"]),"carried HP not mounted")
        # Save state is registered real card, never the QA resource path.
        d,s=result["details"],result["save"]
        if d["won"]:
            check(s["scene"]==REWARD and s["active"]==target and s["resolved"]==slot-1 and s["hp"]==d["hp"] and s["gold"]==d["gold"],"wrong real reward checkpoint")
        elif s.get("last_deal"):
            check(s["scene"]==BATTLE and s["active"]==target and s["resolved"]==slot-1,"wrong real paid retry checkpoint")
        if result["actual"]["formation"]==1:
            check(s["formation"].get(target)==1,"wrong registered formation")
    final=results[-1]
    checkpoint={}
    if final["details"]["won"]:
        leave,click,returned=[one(trial,k) for k in ("resume_leave","resume_click","resume_return")]
        check(leave["details"]=={k:v for k,v in click["details"].items() if k not in ("button","text")}==returned["details"],"Main Continue changed build")
        for k in ("scene","active","resolved","hp","gold","formation","resolved_ids","last_deal"):
            check(leave["save"][k]==click["save"][k]==returned["save"][k],f"Main Continue changed {k}")
        reward=[{"mode":r["details"]["mode"],"id":r["details"]["id"]} for r in rows(trial,"reward")]
        point=one(trial,"checkpoint")
        s,d=point["save"],point["details"]
        check(reward and s["scene"]==TABLE and not s["active"] and s["resolved"]==slot and s["resolved_ids"].count(target)==1 and s["hp"]==d["hp"] and s["gold"]==d["gold"],"real reward did not resolve once")
        checkpoint={"hp":d["hp"],"gold":d["gold"],"resolved_ids":s["resolved_ids"],"rewards":reward,"resume_verified":True}
    else:
        check(not rows(trial,"reward") and not rows(trial,"resume_return"),"reward after defeat")
    first=starts[0]
    attempts=[]
    for start,result in zip(starts,results,strict=True):
        d=result["details"]
        hp=start["details"]["state"]["hp"]
        end_hp={u["role"]:u["hp"] for u in d["units"]}
        loss=sum(hp.values())-sum(end_hp[r] for r in hp)
        attempts.append({"won":d["won"],"seconds":d["seconds"],"actors":d["units"],
                         "start_hp":hp,"carried_hp":d["hp"],"loss_pct":100*loss/sum(hp.values()),
                         "human_downs":sum(end_hp[r]<=0 for r in hp),
                         "bolt":bolt_evidence(result["actual"],mode,lane_bounds) if mode!="control" else {}})
    return {"log_sha256":digest,"target":target,"formation":first["actual"]["formation"],
            "pre":first["details"]["state"],"actors":first["actual"]["humans_and_pet"],
            "positions":first["actual"]["positions"],"plans":first["actual"]["plans"],
            "enemies":first["actual"]["enemy_units"],"attempts":attempts,
            "checkpoint":checkpoint,"ordinary_additional_waves":len(wave_starts),"end":end,"last_deals":payments,
            "xiii_reached":any(r.get("encounter")=="bone_warden" for r in rows(control,"battle_start"))}


def compare(directory,case,legacy):
    role,seed,policy,boss,slotstr=case
    slot=int(slotstr)
    name=f"{role}-{seed}-{policy}-{slot}"
    runs=[read(directory/f"{name}-{mode}.log") for mode in MODES]
    for mode,(c,t,_) in zip(MODES,runs,strict=True):
        check(all((r["role"],r["seed"],r["policy"],r["boss_plan"])==(role,int(seed),policy,boss) for r in c), "wrong seed/profile")
        check(all(r["mode"]==mode and r["slot"]==slot for r in t),"wrong arm")
    check(prefix(runs[0][0],slot)==prefix(runs[1][0],slot)==prefix(runs[2][0],slot),f"{name}: unequal actual prior action ledger")
    deals=[rows(t,"deal") for _,t,_ in runs]
    check(len(deals[0])==len(deals[1])==len(deals[2])<=1,"unequal target reach")
    target=""
    offered=[]
    if deals[0]:
        d=[v[0] for v in deals]
        for k in ("target","details","save"):
            check(d[0][k]==d[1][k]==d[2][k],f"unmatched actual offer {k}")
        target=d[0]["target"]
        offered=d[0]["details"]["offered"]
        if target:
            check(target in offered and d[0]["details"]["chosen"]==target and card_type(target)=="tier_1_combat" and target not in ("cursed_armory","cursed_kennels"),"not genuine ordinary mid combat")
    arms=[route(*r,mode,target,slot) for r,mode in zip(runs,MODES,strict=True)]
    a,b,c=arms
    if target:
        for k in ("pre","actors","formation","plans"):
            check(a[k]==b[k]==c[k],f"{name}: unpaired {k}")
        for k in ("positions","enemies"):
            check(b[k]==c[k],f"{name}: damage-only start mismatch {k}")
        if b["attempts"][0]["bolt"]["cycles"]:
            cb,cc=b["attempts"][0]["bolt"]["cycles"],c["attempts"][0]["bolt"]["cycles"]
            check(cc and all(cb[0][k]==cc[0][k] for k in ("warning_time","lock","lane","resolve_time")),"first exact bolt lock diverged")
    else:
        # No experiment was activated. Require exact action ledger through
        # the target slot; later ordinary deal RNG can diverge across identical
        # inputs even in the no-offer negative control. Preserve that as a
        # reproducibility limitation, rather than attributing it to the bolt.
        check(prefix(runs[0][0],slot+1)==prefix(runs[1][0],slot+1)==prefix(runs[2][0],slot+1),"no-offer target completion changed")
    return {"case":name,"slot":slot,"target":target,"offered":offered,
            "no_offer_terminal_equal":(a["end"]==b["end"]==c["end"]) if not target else None,
            "historical_profile":legacy["id"],"historical_snapshot_exact":bool(target and a["pre"]==legacy["source"]),
            "prefix_sha256":hashlib.sha256(json.dumps(prefix(runs[0][0],slot),sort_keys=True).encode()).hexdigest(),
            **dict(zip(MODES,arms,strict=True))}


def summarize(cases):
    eligible=[c for c in cases if c["target"]]
    check(bool(eligible),"no eligible pairs")
    summary={}
    for mode in MODES:
        a=[c[mode] for c in eligible]
        first=[x["attempts"][0] for x in a]
        summary[mode]={"first_wins":sum(x["won"] for x in first),"target_wins":sum(x["attempts"][-1]["won"] for x in a),
                       "loss_mean_pct":round(statistics.mean(x["loss_pct"] for x in first),3),
                       "loss_max_pct":round(max(x["loss_pct"] for x in first),3),
                       "after_reward_loss_mean_pct":round(statistics.mean(100*(sum(x["pre"]["hp"].values())-sum(x["checkpoint"]["hp"][k] for k in x["pre"]["hp"]))/sum(x["pre"]["hp"].values()) for x in a if x["checkpoint"]),3) if any(x["checkpoint"] for x in a) else None,
                       "human_downs":sum(x["human_downs"] for x in first),"resume_verified":sum(bool(x["checkpoint"]) for x in a),
                       "xiii_reached":sum(x["xiii_reached"] for x in a),"xiii_won":sum(x["end"]["boss_won"] for x in a),
                       "paid_last_deals":sum(len(x["last_deals"]) for x in a),
                       "bolt_contacts":sum(y["bolt"].get("contacts",0) for x in a for y in x["attempts"])}
    summary["same_downstream"]={m:sum(c[m]["end"]["selected"][c["slot"]:]==c["battery170"]["end"]["selected"][c["slot"]:] for c in eligible) for m in ("control","battery135")}
    summary["lower_first_loss_135_vs_170"]=sum(c["battery135"]["attempts"][0]["loss_pct"]<c["battery170"]["attempts"][0]["loss_pct"] for c in eligible)
    summary["matched_triplets"]=len(eligible)
    summary["no_offer_triplets"]=len(cases)-len(eligible)
    summary["no_offer_terminal_divergent"]=sum(not c["target"] and not c["no_offer_terminal_equal"] for c in cases)
    summary["historical_exact"]=sum(c["historical_snapshot_exact"] for c in cases)
    summary["terminal_routes"]=len(cases)*3
    return summary


def main():
    directory,out=map(Path,sys.argv[1:3])
    fixture=json.loads(FIXTURE.read_text())
    legacy={}
    for p in fixture["profiles"]:
        if p["next_slot"] in (6,7):
            check(hashlib.sha256(p["record_line"].encode()).hexdigest()==p["record_line_sha256"],"invalid historical source hash")
            r=json.loads(p["record_line"][8:])
            legacy[(r["role"],str(r["seed"]),r["policy"],r["boss_plan"],str(p["next_slot"]))]=p
    declared=[tuple(l.split()) for l in CASES.read_text().splitlines() if l.strip()]
    check(len(declared)==5 and set(declared)==set(legacy),"changed predeclared cohort")
    cases=[compare(directory,c,legacy[c]) for c in declared]
    primary=summarize(cases)
    # Follow-up is a separate cohort, selected by previous early solo origins,
    # not by any VI/VII battle outcome. Run both slots for both distinct seeds.
    early={}
    for p in fixture["profiles"]:
        if p["id"] in ("early_knight_solo","early_ranger_solo"):
            check(hashlib.sha256(p["record_line"].encode()).hexdigest()==p["record_line_sha256"],"bad followup source")
            r=json.loads(p["record_line"][8:])
            for slot in (6,7):
                early[(r["role"],str(r["seed"]),r["policy"],r["boss_plan"],str(slot))]=p
    follow_declared=[tuple(l.split()) for l in FOLLOWUP.read_text().splitlines() if l.strip()]
    check(len(follow_declared)==4 and set(follow_declared)==set(early),"invalid fixed follow-up cohort")
    follow=[compare(directory,c,early[c]) for c in follow_declared]
    all_cases=cases+follow
    summary=summarize(all_cases)
    summary["checks"]=CHECKS
    summary["primary"]=primary
    summary["followup"]=summarize(follow)
    summary["actual_party_sizes"]={str(n):sum(len(c["control"]["pre"]["party"])==n for c in all_cases if c["target"]) for n in (1,2,3)}
    summary["hurt_profiles"]=sum(any(a["hp"]<a["max_hp"] for a in c["control"]["actors"] if a["role"]!="jack") for c in all_cases if c["target"])
    summary["below_75pct_profiles"]=sum(any(a["hp"]<.75*a["max_hp"] for a in c["control"]["actors"] if a["role"]!="jack") for c in all_cases if c["target"])
    summary["actual_formations"]={str(n):sum(c["control"]["formation"]==n for c in all_cases if c["target"]) for n in (0,1)}
    summary["checks"]=CHECKS
    out.write_text(json.dumps({"summary":summary,"primary_cases":cases,"followup_cases":follow},ensure_ascii=False,indent=2)+"\n")
    print("BATTERY_CAMPAIGN_VERIFIED",json.dumps(summary,ensure_ascii=False))


if __name__=="__main__":
    main()
