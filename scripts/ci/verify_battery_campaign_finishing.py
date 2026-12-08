#!/usr/bin/env python3
"""6.9g: actual weakest only in the ranged first guard stage."""
import hashlib
import json
import statistics
import sys
from pathlib import Path

import verify_battery_campaign_rear_depth as f
import verify_battery_campaign_guarded as g
import verify_battery_campaign_replay as replay
from verify_battery_campaign_trial import check, read, route
from verify_battery_campaign_preparation import name

ROOT=Path("docs/qa/combat_diversity_69g")
CANDIDATE="guarded_finish"
DEPTH=f.CANDIDATE
MODES=(*f.MODES,CANDIDATE)
OLD_SEEDS=(29602,29616,29626,29629,29639,29642,29645,29649,29652,29660)

def review_inputs():
    inputs=[tuple(l.split()) for l in (ROOT/"review_inputs.txt").read_text().splitlines() if l.strip()]
    expected=f.review_inputs()+[("knight",str(s),"recruit","assault",str(6+(s-29601)%2),"independent") for s in OLD_SEEDS]
    check(inputs==expected,"altered complete 6.9f review cohort")
    return inputs

def holdout(root):
    return f.holdout(root,ROOT,29701)

def receipt(path,tr,risk,target):
    if path.stem.endswith(("-"+CANDIDATE,"-"+CANDIDATE+"-resumed")):
        return g.guarded_receipt(path,tr,risk,target,CANDIDATE,4,2,"weakest")
    return f.receipt(path,tr,risk,target)

def attacks(path,record,mode,rear_hold=4):
    """Verify real outgoing hit/kill signals against the actual plan journal."""
    telem=replay.markers(path,"BATTERY_FINISH_ATTACKS")
    ps=record[mode]["preparation"]
    check(len(telem)==len(ps)==len(record[mode]["arm"]["attempts"]),"missing outgoing hit ledger")
    for index,(t,p) in enumerate(zip(telem,ps,strict=True),1):
        check(t["attempt"]==index and t["mode"]==mode,"outgoing identity")
        for role,journal in p["journal"].items():
            hits=[a for a in t["outgoing"] if a["role"]==role]
            check(all(a["loss"]>0 and a["hp_after"]>=0 and a["killed"]==(a["hp_after"]<=0) and a["stage"] in (1,2) and a["target"]!="—" for a in hits),"invalid outgoing hit")
            kills=[(a["target"],a["loss"],a["stage"],a["time"]) for a in hits if a["killed"]]
            expected=[(a["target"],a["amount"],a["stage"],a["time"]) for a in journal if a["kind"]=="kill"]
            # take_damage emits died synchronously. The final enemy death can
            # finish the executor before diagnostic_damage is emitted. Only
            # that exact last winning hit at the result time lacks a kill row.
            if kills!=expected:
                final=t["outgoing"][-1] if t["outgoing"] else {}
                result=[j for j in journal if j["kind"]=="result"]
                check(len(kills)==len(expected)+1 and kills[:-1]==expected
                      and final.get("role")==role and final.get("killed")
                      and kills[-1]==(final["target"],final["loss"],final["stage"],final["time"])
                      and len(result)==1 and result[0]["won"]
                      and result[0]["stage"]==final["stage"] and result[0]["time"]==final["time"],
                      "outgoing kill/event journal mismatch")
            if p["guarded"]["branch"]=="healthy_guard" and role in ("mage","ranger"):
                check(all(a["time"]<=rear_hold+.018 if a["stage"]==1 else a["time"]>=rear_hold-.018 for a in hits),"incorrect ranged stage attack time")
    return telem

def compare(root,c,group):
    r=f.compare(root,c,group)
    pair=replay.compare(root,"holdout",c,(DEPTH,CANDIDATE,CANDIDATE+"-resumed"),receipt)
    check(pair[DEPTH]==r[DEPTH],"depth comparator differs")
    a,b=(pair[m]["arm"] for m in (CANDIDATE,CANDIDATE+"-resumed"))
    check(a["positions"]==r[DEPTH]["arm"]["positions"],"finishing changed geometry")
    check(all(a[k]==b[k] for k in ("positions","plans","attempts","checkpoint","end","last_deals")),"resumed finishing campaign changed")
    previous,new=r[DEPTH]["preparation"][0],pair[CANDIDATE]["preparation"][0]
    check(previous["final"]==new["final"] and previous["initial"]==new["initial"],"finishing changed deployment")
    expected=json.loads(json.dumps(previous["plans"]))
    if new["guarded"]["branch"]=="healthy_guard":
        for role,orders in expected.items():
            if role in ("mage","ranger"): orders[0]["priority"]="weakest"
    check(expected==new["plans"],"changed more than rear first priority")
    # Later attempts may differ causally, but uninterrupted and resumed
    # trajectories must reproduce ALL mounted orders and journals exactly.
    check(pair[CANDIDATE]["preparation"]==pair[CANDIDATE+"-resumed"]["preparation"],"resumed finishing plan journal differs")
    if r["branch"]!="healthy_guard":
        check(all(a[k]==r[DEPTH]["arm"][k] for k in ("positions","plans","attempts","checkpoint","end","last_deals")),"changed fallback")
    paths=[root/"routes"/"holdout"/(name(c)+"-"+m+".log") for m in (CANDIDATE,CANDIDATE+"-resumed")]
    ra,rb=[replay.markers(p,"BATTERY_RNG_RECEIPT") for p in paths]
    check(ra and ra==rb,"resumed finishing RNG changed")
    rr=replay.markers(paths[1],"BATTERY_TABLE_RESUME")
    check(not replay.markers(paths[0],"BATTERY_TABLE_RESUME") and [x["phase"] for x in rr]==["leave","return"] and rr[0]["receipt"]==rr[1]["receipt"],"actual finishing Continue changed")
    for p in paths:
        check(replay.markers(p,"BATTERY_COUNTERPART")==[{"enabled":group!="review","role":c[0],"seed":int(c[1])}],"finishing counterpart mismatch")
    # Resumed receipt mode label is the base mode; use separately validated
    # identical preparation and underlying hit ledger from the two processes.
    outgoing=attacks(paths[0],pair,CANDIDATE)
    resumed=replay.markers(paths[1],"BATTERY_FINISH_ATTACKS")
    check(outgoing==resumed,"resumed outgoing combat changed")
    r[CANDIDATE]=pair[CANDIDATE]
    r["outgoing"]=outgoing
    r["resume"][CANDIDATE]={"log_sha256":b["log_sha256"],"rng_receipts":len(ra),"rng_sha256":hashlib.sha256(json.dumps(ra,sort_keys=True).encode()).hexdigest()}
    return r

def metric(records):
    out=f.metric(records)
    if records:
        a=[g.first(r,CANDIDATE) for r in records]
        out[CANDIDATE]={"wins":sum(t["won"] for t in a),"downs":sum(len(g.downs(t)) for t in a),"mean_loss_pct":round(statistics.mean(t["loss_pct"] for t in a),3),"contacts":sum(t["bolt"]["contacts"] for t in a)}
    return out

def verify(root,out):
    selected,probes=holdout(root/"holdout69g")
    old,_=f.holdout(root/"independent")
    check([int(c[1]) for c in old]==list(OLD_SEEDS),"old frozen seed selection changed")
    pairs=[(tuple(c[:-1]),c[-1]) for c in review_inputs()]+[(c,"holdout69g") for c in selected]
    records=[];errors=[];risks=[];nonfatal=[]
    for c,group in pairs:
        try:
            r=compare(root/group,c,group);records.append(r)
            actual=g.first(r,CANDIDATE)
            for mode in f.MODES:
                ref=g.first(r,mode)
                if g.downs(actual)-g.downs(ref) or (ref["won"] and not actual["won"]):
                    risks.append({"case":name(c),"baseline":mode,"new_downs":sorted(g.downs(actual)-g.downs(ref)),"win":actual["won"]})
                delta=actual["loss_pct"]-ref["loss_pct"]
                if delta>5.0:nonfatal.append({"case":name(c),"baseline":mode,"delta_pp":round(delta,3)})
        except (AssertionError,FileNotFoundError,ValueError,StopIteration,KeyError) as exc:
            errors.append({"case":name(c),"group":group,"reason":str(exc)})
    guards=[r for r in records if r["branch"]=="healthy_guard"]
    layout1=[r for r in guards if r["guarded"]["arm"]["formation"]==1]
    independent=[r for r in records if r["group"]=="holdout69g"]
    independent1=[r for r in independent if r["guarded"]["arm"]["formation"]==1]
    wounded=[r for r in records if r["wounded"]]
    metrics={k:metric(v) for k,v in (("all",records),("review",[r for r in records if r["group"]!="holdout69g"]),("holdout",independent),("healthy_guard",guards),("layout1_guard",layout1),("holdout_layout1",independent1),("wounded",wounded))}
    coverage=[]
    if len(independent1)<2:coverage.append("less than two independent healthy Knight + Mage layout 1 seeds")
    if not any(any(a["role"] in ("mage","ranger") and a["hp"]/a["max_hp"]<g.HEALTHY for a in r["guarded"]["preparation"][0]["initial"]) for r in independent1):coverage.append("missing naturally wounded rear in independent layout 1")
    if {a["role"] for r in layout1 for a in r["guarded"]["preparation"][0]["initial"] if a["role"] in ("mage","ranger")}!={"mage","ranger"}:coverage.append("missing ranged role in layout 1")
    if len(wounded)<2:coverage.append("less than two wounded seeds")
    if {int(r["case"].split("-")[-1]) for r in independent}!={6,7}:coverage.append("missing independent VI/VII")
    if not any(r["guarded"]["arm"]["formation"]==0 for r in independent):coverage.append("missing independent layout 0")
    if {int(r["case"].split("-")[1]) for r in records if int(r["case"].split("-")[1]) in f.DIAGNOSTIC}!=f.DIAGNOSTIC:coverage.append("incomplete frozen diagnostic group")
    for subset in ("healthy_guard","layout1_guard","holdout","holdout_layout1"):
        m=metrics[subset]
        if not m["n"]:continue
        if m[CANDIDATE]["mean_loss_pct"]-m["spread"]["mean_loss_pct"]>g.MAX_GUARD_LOSS_DELTA:risks.append({"group":subset,"reason":"guard mean loss > spread +5pp"})
        for mode in ("guarded",DEPTH):
            if m[CANDIDATE]["mean_loss_pct"]>m[mode]["mean_loss_pct"]:risks.append({"group":subset,"reason":"candidate worsened mean loss versus "+mode})
    m=metrics["healthy_guard"]
    if m["n"]:
        if m[CANDIDATE]["contacts"]>=m["guarded"]["contacts"]:risks.append({"group":"healthy_guard","reason":"no reduction in bolt contacts versus guard2"})
        if m[CANDIDATE]["contacts"]>m[DEPTH]["contacts"]:risks.append({"group":"healthy_guard","reason":"candidate increased contacts versus depth40"})
    result={"probes":probes,"records":records,"metrics":metrics,"errors":errors,"risks":risks,"nonfatal_regressions":nonfatal,"coverage_errors":coverage,"checks":g.base.CHECKS}
    out.write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n")
    print("BATTERY69G",len(records),"matched",len(errors),"rejected",g.base.CHECKS,"checks")
    print("METRICS",json.dumps(metrics))
    for label,rr in (("REPLAY_REJECTED",errors),("GUARD_REJECTED",risks),("COVERAGE_BLOCKED",coverage),("NONFATAL_REGRESSION",nonfatal)):
        for r in rr:print(label,r)
    return int(bool(errors or risks or coverage))

def pressure(root,results,out):
    """Exact depth diagnostic replay vs plain comparator, actual candidate signals."""
    evidence=[];errors=[]
    for r in results["records"]:
        case=r["case"]
        if int(case.split("-")[1]) not in f.DIAGNOSTIC:continue
        try:
            p=root/"pressure"/(case+"-"+DEPTH+".log")
            plain=root/r["group"]/"routes"/"holdout"/(case+"-"+DEPTH+".log")
            ct,tr,digest=read(p)
            a=route(ct,tr,digest,"battery135",r["target"],int(case.split("-")[-1]),lane_bounds=(90,279,1080,163))
            check(all(a[k]==r[DEPTH]["arm"][k] for k in ("formation","pre","actors","positions","plans","attempts","checkpoint","end","last_deals")),"instrumented depth route changed")
            check(receipt(p,tr,False,r["target"])==r[DEPTH]["preparation"],"instrumented depth preparation changed")
            for marker in ("BATTERY_REPLAY_PRE","BATTERY_RNG_RECEIPT","BATTERY_COUNTERPART","BATTERY_TABLE_RESUME"):
                check(replay.markers(p,marker)==replay.markers(plain,marker),"instrumented route changed "+marker)
            source={DEPTH:p,CANDIDATE:root/r["group"]/"routes"/"holdout"/(case+"-"+CANDIDATE+".log")}
            item={"case":case,"modes":{}}
            for mode,path in source.items():
                outgoing=attacks(path,r,mode)
                telemetry=replay.markers(path,"BATTERY_FRONT_PRESSURE")
                check(len(telemetry)==len(r[mode]["arm"]["attempts"]),"missing incoming ledger")
                summary=[]
                for index,(t,arm) in enumerate(zip(telemetry,r[mode]["arm"]["attempts"],strict=True),1):
                    check(t["attempt"]==index and t["mode"]==mode,"incoming identity")
                    roles={}
                    for role,start in arm["start_hp"].items():
                        hits=[x for x in t["ordinary"] if x["role"]==role]
                        received=[x for x in t["received"] if x["role"]==role]
                        bolts=[x for x in arm["bolt"]["pressure_contacts"] if x["role"]==role]
                        check(all(x["loss"]>0 and x["attacker"] for x in hits) and all(x["loss"]>0 for x in received),"invalid incoming hit")
                        ordinary=sum(x["loss"] for x in hits);bolt=sum(x["loss"] for x in bolts);total=sum(x["loss"] for x in received)
                        end=next(x["hp"] for x in arm["actors"] if x["role"]==role)
                        check(abs(total-ordinary-bolt)<.0001 and total+1e-4>=start-end,"unclassified actual damage")
                        roles[role]={"ordinary":round(ordinary,6),"bolt":round(bolt,6),"received":round(total,6),"end":end}
                    summary.append(roles)
                item["modes"][mode]={"incoming":summary,"outgoing":outgoing,"log_sha256":hashlib.sha256(path.read_bytes()).hexdigest(),"cycles":[a["bolt"]["cycles"] for a in r[mode]["arm"]["attempts"]]}
            evidence.append(item)
        except (AssertionError,FileNotFoundError,ValueError,StopIteration,KeyError) as exc:
            errors.append({"case":case,"reason":str(exc)})
    out.write_text(json.dumps({"evidence":evidence,"errors":errors},ensure_ascii=False,indent=2)+"\n")
    print("BATTERY69G_PRESSURE",len(evidence),"matched",len(errors),"rejected")
    return int(bool(errors or len(evidence)!=len(f.DIAGNOSTIC)))

if __name__=="__main__":
    if sys.argv[1]=="--select":
        selected,_=holdout(Path(sys.argv[2]))
        Path(sys.argv[3]).write_text("".join(" ".join(c)+"\n" for c in selected))
        print("SELECTED",len(selected))
        sys.exit(0)
    if sys.argv[1]=="--pressure":
        sys.exit(pressure(Path(sys.argv[2]),json.loads(Path(sys.argv[3]).read_text()),Path(sys.argv[4])))
    sys.exit(verify(Path(sys.argv[1]),Path(sys.argv[2])))
