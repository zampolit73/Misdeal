#!/usr/bin/env python3
"""6.9h diagnostic pilot: all six previous controls plus candidate and real Continue.
This limited pilot can reject but cannot promote a tactic. New cohort probes
are selected blindly before any of their target fights.
"""
import hashlib
import json
import statistics
import sys
from pathlib import Path

import verify_battery_campaign_finishing as f
import verify_battery_campaign_guarded as g
import verify_battery_campaign_rear_depth as d
import verify_battery_campaign_replay as replay
from verify_battery_campaign_trial import check
from verify_battery_campaign_preparation import name

ROOT=Path("docs/qa/combat_diversity_69h")
CANDIDATE="guarded_late_finish"
MODES=(*f.MODES,CANDIDATE)
PILOT=(29402,29419,29706,29525,29602)


def receipt(path,tr,risk,target):
    if path.stem.endswith(("-"+CANDIDATE,"-"+CANDIDATE+"-resumed")):
        return g.guarded_receipt(path,tr,risk,target,CANDIDATE,4,2,"nearest","weakest")
    return f.receipt(path,tr,risk,target)


def verify_case(root,c):
    r=replay.compare(root,"holdout",c,(*MODES,CANDIDATE+"-resumed"),receipt)
    a,b=(r[m]["arm"] for m in (CANDIDATE,CANDIDATE+"-resumed"))
    prev,new=r[d.CANDIDATE]["preparation"][0],r[CANDIDATE]["preparation"][0]
    check(new["initial"]==prev["initial"] and new["final"]==prev["final"],"changed deployment or mounted actor")
    branch,wounded=g.classification(new["initial"])
    expected=json.loads(json.dumps(prev["plans"]))
    if branch=="healthy_guard":
        for role,orders in expected.items():
            if role in ("mage","ranger"): orders[1]["priority"]="weakest"
    check(new["plans"]==expected,"changed more than ranged second assault")
    check(a["positions"]==r[d.CANDIDATE]["arm"]["positions"],"changed mounted positions")
    check(all(a[k]==b[k] for k in ("positions","plans","attempts","checkpoint","end","last_deals")),"resumed candidate changed")
    check(r[CANDIDATE]["preparation"]==r[CANDIDATE+"-resumed"]["preparation"],"resumed actual plan journal differs")
    if branch!="healthy_guard":
        check(all(a[k]==r[d.CANDIDATE]["arm"][k] for k in ("positions","plans","attempts","checkpoint","end","last_deals")),"changed fallback")
    base=root/"routes"/"holdout"
    paths={m:base/(name(c)+"-"+m+".log") for m in (*MODES,CANDIDATE+"-resumed")}
    for path in paths.values():
        check(replay.markers(path,"BATTERY_COUNTERPART")==[{"enabled":True,"role":c[0],"seed":int(c[1])}],"wrong prefix policy")
        trial=replay.markers(path,"BATTERY_TRIAL")
        win=[x for x in trial if x["kind"]=="battle_result" and x["details"]["won"]]
        if win:
            phase=win[-1]["save"]["phase"]
            check(phase in ("major_upgrade","normal_loot"),"new canonical victory phase missing")
            check(all(x["save"]["phase"]==phase for x in trial if x["kind"] in ("resume_leave","resume_return")),"new phase changed on Continue")
    ra,rb=(replay.markers(paths[m],"BATTERY_RNG_RECEIPT") for m in (CANDIDATE,CANDIDATE+"-resumed"))
    check(ra and ra==rb,"candidate Continue RNG mismatch")
    rr=replay.markers(paths[CANDIDATE+"-resumed"],"BATTERY_TABLE_RESUME")
    check(not replay.markers(paths[CANDIDATE],"BATTERY_TABLE_RESUME") and [x["phase"] for x in rr]==["leave","return"] and rr[0]["receipt"]==rr[1]["receipt"],"candidate Table Continue not exact")
    outgoing={m:f.attacks(paths[m],r,m) for m in (d.CANDIDATE,f.CANDIDATE,CANDIDATE)}
    check(outgoing[CANDIDATE]==replay.markers(paths[CANDIDATE+"-resumed"],"BATTERY_FINISH_ATTACKS"),"resumed observed attack ledger differs")
    # Actual ordinary and bolt accounting, not a model. Every received hit
    # is classified; damage and observed killed actors remain authoritative.
    pressure={}
    for mode in (d.CANDIDATE,f.CANDIDATE,CANDIDATE):
        history=replay.markers(paths[mode],"BATTERY_FRONT_PRESSURE")
        attempts=r[mode]["arm"]["attempts"]
        check(len(history)==len(attempts),"missing actual pressure ledger")
        p=[]
        for idx,(t,arm) in enumerate(zip(history,attempts,strict=True),1):
            check(t["attempt"]==idx and t["mode"]==mode,"pressure identity")
            roles={}
            for role,hp in arm["start_hp"].items():
                ordinary=sum(x["loss"] for x in t["ordinary"] if x["role"]==role)
                received=sum(x["loss"] for x in t["received"] if x["role"]==role)
                bolt=sum(x["loss"] for x in arm["bolt"]["pressure_contacts"] if x["role"]==role)
                end=next(x["hp"] for x in arm["actors"] if x["role"]==role)
                check(abs(received-ordinary-bolt)<.0001 and received+1e-4>=hp-end,"unclassified incoming damage")
                roles[role]={"ordinary":ordinary,"bolt":bolt,"received":received,"end":end}
            p.append(roles)
        pressure[mode]=p
    return dict(r,branch=branch,wounded=wounded,outgoing=outgoing,pressure=pressure,rng_receipts=len(ra),
                rng_sha256=hashlib.sha256(json.dumps(ra,sort_keys=True).encode()).hexdigest())


def verify(root,out):
    inputs=[tuple(l.split()) for l in (ROOT/"pilot_inputs.txt").read_text().splitlines()]
    check(tuple(int(c[1]) for c in inputs)==PILOT,"altered frozen diagnostic pilot")
    records=[];errors=[];risks=[];nonfatal=[]
    for c in inputs:
        try:
            r=verify_case(root/"pilot",c[:-1])
            records.append(r)
            actual=g.first(r,CANDIDATE)
            for mode in f.MODES:
                ref=g.first(r,mode)
                if g.downs(actual)-g.downs(ref) or (ref["won"] and not actual["won"]):
                    risks.append({"case":r["case"],"baseline":mode,"new_downs":sorted(g.downs(actual)-g.downs(ref)),"win":actual["won"]})
                delta=actual["loss_pct"]-ref["loss_pct"]
                if delta>5:nonfatal.append({"case":r["case"],"baseline":mode,"delta_pp":round(delta,3)})
        except (AssertionError,FileNotFoundError,ValueError,KeyError,StopIteration) as exc:
            errors.append({"case":name(c[:-1]),"reason":str(exc)})
    selection=[];probes=[]
    try:
        selection,probes=d.holdout(root/"independent",ROOT,29801)
    except (AssertionError,FileNotFoundError,ValueError,KeyError) as exc:
        errors.append({"case":"blind_independent_probes","reason":str(exc)})
    metrics=f.metric(records)
    if records:
        a=[g.first(r,CANDIDATE) for r in records]
        metrics[CANDIDATE]={"wins":sum(t["won"] for t in a),"downs":sum(len(g.downs(t)) for t in a),
                            "mean_loss_pct":round(statistics.mean(t["loss_pct"] for t in a),3),"contacts":sum(t["bolt"]["contacts"] for t in a)}
    verdict="REJECTED" if risks else "INCOMPLETE"
    result={"verdict":verdict,"scope":"diagnostic pilot only; full 66 + fresh held selection required, never auto-promote",
            "records":records,"errors":errors,"risks":risks,"nonfatal_regressions":nonfatal,"metrics":metrics,
            "blind_probes":probes,"blind_selected":selection,"checks":g.base.CHECKS}
    out.write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n")
    print("BATTERY69H_PILOT",verdict,len(records),"matched",len(errors),"replay rejects",g.base.CHECKS,"checks")
    print("METRICS",json.dumps(metrics))
    for row in risks:print("GUARD_REJECTED",row)
    for row in errors:print("REPLAY_REJECTED",row)
    print("FROZEN_INDEPENDENT",len(selection),"selected from",len(probes))
    # Promotion is impossible on this subset even if no individual rejects.
    return 1


if __name__=="__main__":
    sys.exit(verify(Path(sys.argv[1]),Path(sys.argv[2])))
