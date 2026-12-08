#!/usr/bin/env python3
"""Independently frozen nine-profile real campaign acceptance gate. No auto-promotion."""
import json
import statistics
import sys
from pathlib import Path

import verify_battery_campaign_early_support_pilot as pilot
import verify_battery_campaign_replay as replay
import verify_battery_campaign_guarded as guarded
import verify_battery_campaign_finishing as finish
import verify_battery_level_history as history
from check_battery_exit_hygiene import canonical_receipts
from verify_battery_campaign_trial import check, rows
from verify_battery_campaign_preparation import name

ROOT=Path("docs/qa/combat_diversity_69m")
MODE=pilot.RESERVE
MODES=(*pilot.MODES,pilot.LEVEL,MODE)


def compare(root,c,frozen):
    ident=name(c)
    p=root/"probes"/"holdout"/(ident+".log")
    check(canonical_receipts(p)==frozen[ident],"frozen probe receipts differ")
    probe,_=replay.probe(p)
    check(probe["status"]=="eligible" and not rows(replay.markers(p,"BATTERY_TRIAL"),"battle_start"),"held selection used target fight / no longer eligible")
    hashes={"probe":history.run_receipt(p,"probe")}
    r=replay.compare(root,"holdout",c,(*MODES,MODE+"-resumed"),pilot.receipt)
    a,b=(r[m]["arm"] for m in (MODE,MODE+"-resumed"))
    check(all(a[k]==b[k] for k in ("positions","plans","attempts","checkpoint","end","last_deals")),"held Continue changed")
    check(r[MODE]["preparation"]==r[MODE+"-resumed"]["preparation"],"held Continue plan journal changed")
    prep=r[MODE]["preparation"][0]
    branch,wounded=guarded.classification(prep["initial"])
    reserve=prep["reserve"]
    baseline="guarded_front4" if reserve["fragile_rear"] else pilot.LEVEL
    ref=r[baseline]["arm"]
    check(a["positions"]==ref["positions"] and a["plans"]==ref["plans"] and a["attempts"][0]==ref["attempts"][0],"reserve did not reproduce selected existing actual policy")
    paths={m:root/"routes"/"holdout"/(ident+"-"+m+".log") for m in (*MODES,MODE+"-resumed")}
    for m,path in paths.items():
        hashes[m]=history.run_receipt(path,m)
        check(replay.markers(path,"BATTERY_COUNTERPART")==[{"enabled":True,"role":c[0],"seed":int(c[1])}],"held prefix policy changed")
    ra,rb=(replay.markers(paths[m],"BATTERY_RNG_RECEIPT") for m in (MODE,MODE+"-resumed"))
    check(ra and ra==rb,"held Continue RNG changed")
    rr=replay.markers(paths[MODE+"-resumed"],"BATTERY_TABLE_RESUME")
    check(not replay.markers(paths[MODE],"BATTERY_TABLE_RESUME") and [x["phase"] for x in rr]==["leave","return"] and rr[0]["receipt"]==rr[1]["receipt"],"held real Table Continue changed")
    check(finish.attacks(paths[MODE],r,MODE)==replay.markers(paths[MODE+"-resumed"],"BATTERY_FINISH_ATTACKS"),"held outgoing hit journal changed")
    for marker in ("BATTERY_REAR_RESERVE","BATTERY_ENEMY_ATTACKS","BATTERY_FRONT_PRESSURE"):
        check(replay.markers(paths[MODE],marker)==replay.markers(paths[MODE+"-resumed"],marker),"held Continue "+marker+" changed")
    return {"case":ident,"branch":branch,"wounded":wounded,"formation":a["formation"],"initial":prep["initial"],"reserve":reserve,
            "positions":a["positions"],"plans":a["plans"],"attempts":{m:r[m]["arm"]["attempts"][0] for m in MODES},
            "raw_sha256":hashes,"rng_count":len(ra),"rng_sha256":history.digest(ra)}


def verify(root,historical):
    h=json.loads(historical.read_text())
    check(h["verdict"]=="HISTORICAL_PASS" and len(h["records"])==66 and not h["errors"] and not h["risks"] and not h["aggregate_risks"],"historical gate not passed")
    selected=[tuple(l.split()) for l in Path("docs/qa/combat_diversity_69l/frozen_holdout_inputs.txt").read_text().splitlines() if l.strip()]
    original=[tuple(l.split()) for l in Path("docs/qa/combat_diversity_69h/selected_inputs.txt").read_text().splitlines() if l.strip()]
    check(selected==original and len(selected)==9,"frozen selection changed")
    frozen=json.loads((ROOT/"frozen_probe_receipts.json").read_text())
    check(set(frozen)=={name(c) for c in selected},"frozen receipts changed")
    records=[];errors=[];risks=[];nonfatal=[];coverage=[]
    for c in selected:
        try:
            r=compare(root,c,frozen);records.append(r)
            actual=r["attempts"][MODE]
            for mode in MODES[:-1]:
                ref=r["attempts"][mode]
                if guarded.downs(actual)-guarded.downs(ref) or (ref["won"] and not actual["won"]):
                    risks.append({"case":r["case"],"baseline":mode,"new_downs":sorted(guarded.downs(actual)-guarded.downs(ref)),"win":actual["won"]})
                delta=actual["loss_pct"]-ref["loss_pct"]
                if delta>5:nonfatal.append({"case":r["case"],"baseline":mode,"delta_pp":round(delta,3)})
        except (AssertionError,FileNotFoundError,KeyError,ValueError,StopIteration) as exc:
            errors.append({"case":name(c),"reason":str(exc)})
    layouts=[r for r in records if r["formation"]==1]
    guards=[r for r in records if r["branch"]=="healthy_guard"]
    if len([r for r in guards if r["formation"]==1])<2:coverage.append("missing two independent healthy layout1 guards")
    if not any(any(a["role"] in ("mage","ranger") and a["hp"]/a["max_hp"]<guarded.HEALTHY for a in r["initial"]) for r in layouts):coverage.append("missing naturally wounded rear in layout1")
    if {a["role"] for r in layouts for a in r["initial"] if a["role"] in ("mage","ranger")}!={"mage","ranger"}:coverage.append("missing rear role in layout1")
    if not any(r["formation"]==0 for r in records) or {int(r["case"].split("-")[-1]) for r in records}!={6,7}:coverage.append("missing layout0 or VI/VII")
    # Original 6.9g contract requires >=2 wounded profiles across the full
    # cohort, and separately an independently held wounded rear in layout1.
    # The nine frozen holdouts include exactly one such naturally wounded rear.
    if sum(r["wounded"] for r in h["records"])+sum(r["wounded"] for r in records)<2:coverage.append("fewer than two wounded profiles in complete 75")
    metrics={}
    for subset,items in (("held",records),("held_layout1",layouts),("held_healthy",guards)):
        if not items: continue
        m={"n":len(items)}
        for mode in MODES:
            a=[r["attempts"][mode] for r in items]
            m[mode]={"wins":sum(x["won"] for x in a),"downs":sum(len(guarded.downs(x)) for x in a),"mean_loss_pct":statistics.mean(x["loss_pct"] for x in a),"contacts":sum(x["bolt"]["contacts"] for x in a)}
        metrics[subset]=m
        if m[MODE]["mean_loss_pct"]>m["spread"]["mean_loss_pct"]+5:risks.append({"group":subset,"reason":"loss vs spread +5pp"})
        for mode in ("guarded","guarded_depth40"):
            if m[MODE]["mean_loss_pct"]>m[mode]["mean_loss_pct"]:risks.append({"group":subset,"reason":"mean loss worsened vs "+mode})
        if subset=="held_healthy":
            if m[MODE]["contacts"]>=m["guarded"]["contacts"]:risks.append({"group":subset,"reason":"no reduction in contacts vs guard2"})
            if m[MODE]["contacts"]>m["guarded_depth40"]["contacts"]:risks.append({"group":subset,"reason":"more contacts vs depth40"})
    verdict="REJECTED" if risks else "INCOMPLETE" if errors or coverage or len(records)!=9 else "TACTICAL_GATE_PASS"
    out={"verdict":verdict,"records":records,"metrics":metrics,"errors":errors,"risks":risks,"nonfatal":nonfatal,"coverage":coverage,
         "checks":guarded.base.CHECKS,"scope":"66 historical + 9 held; still native/owner and engine exit/F5 gates"}
    (root/"holdout.json").write_text(json.dumps(out,indent=2,ensure_ascii=False)+"\n")
    print("BATTERY69M_HELD",verdict,len(records),"matched",guarded.base.CHECKS,"checks")
    print("RISKS",json.dumps(risks)); print("ERRORS",json.dumps(errors)); print("COVERAGE",json.dumps(coverage))
    return int(verdict!="TACTICAL_GATE_PASS")

if __name__=="__main__":
    sys.exit(verify(Path(sys.argv[1]),Path(sys.argv[2])))
