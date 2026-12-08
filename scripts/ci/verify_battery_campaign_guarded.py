#!/usr/bin/env python3
"""6.9b. Frozen health/role policy; independent natural holdout, strict paired gate."""
import hashlib
import json
import math
import statistics
import sys
from pathlib import Path

import verify_battery_campaign_trial as base
import verify_battery_campaign_preparation as prep
import verify_battery_campaign_replay as replay
from verify_battery_campaign_trial import check, rows

MODES=("default","spread","guarded")
ROOT=Path("docs/qa/combat_diversity_69b")
HEALTHY=.75
MAX_GUARD_LOSS_DELTA=5.0


def classification(actors):
    humans=[a for a in actors if a["role"]!="jack"]
    fractions=[a["hp"]/a["max_hp"] for a in humans]
    guard=any(a["role"]=="knight" and a["hp"]/a["max_hp"]>=HEALTHY for a in humans) and len(humans)>1
    wounded=any(x<HEALTHY for x in fractions)
    return ("solo" if len(humans)==1 else "healthy_guard" if guard else "spacing"),wounded


def held_cases(directory):
    inputs=prep.cases(ROOT/"holdout_inputs.txt")
    expected=[(role,str(seed),"recruit","assault",str(slot)) for role, seeds in (("knight",range(29101,29104)),("ranger",range(29104,29107)),("mage",range(29107,29110))) for seed in seeds for slot in (6,7)]
    check(inputs==expected,"altered independent holdout inputs")
    selected=[]; evidence=[]
    for c in inputs:
        path=directory/(prep.name(c)+".log")
        p,ctrl=replay.probe(path)
        check((p["role"],str(p["seed"]),p["policy"],p["boss_plan"],str(p["slot"]))==c and not p["risk"],"holdout input mismatch")
        check(not replay.markers(path,"BATTERY_TRIAL") or not rows(replay.markers(path,"BATTERY_TRIAL"),"battle_start"),"holdout selected using target battle")
        check(p["status"] in ("eligible","no_offer","ended_before_target"),"invalid probe status")
        d=p["details"]; actors=d.get("actors",[])
        branch="no_offer"; wounded=False
        if p["status"]=="eligible":
            check(d.get("target") and actors,"eligible probe lacks natural mounted party")
            humans=[a for a in actors if a["role"]!="jack"]
            check(set(x["role"] for x in humans)==set(d["state"]["hp"]) and all(x["hp"]==d["state"]["hp"][x["role"]] for x in humans),"holdout probe actor HP not carried")
            branch,wounded=classification(actors)
            if branch=="healthy_guard" or wounded:selected.append(c)
        evidence.append({"case":prep.name(c),"status":p["status"],"branch":branch,"wounded":wounded,"target":d.get("target"),"actors":actors,"selected":c in selected,"sha256":hashlib.sha256(path.read_bytes()).hexdigest()})
    return selected,evidence


def guarded_receipt(path,tr,risk,target,mode="guarded",rear_hold=4,front_hold=2,rear_priority="nearest",rear_assault_priority="nearest"):
    p=replay.markers(path,"BATTERY_PREP")
    journals=replay.markers(path,"BATTERY_PREP_JOURNAL")
    starts=[r for r in rows(tr,"battle_start") if not r["details"]["wave"]]
    check(len(p)==len(journals)==len(starts),"guarded preparation count")
    if not target:
        check(not p,"unexpected no-offer preparation")
        return []
    assault={"tactic":"assault","priority":"nearest","condition":"time","limit":4,"target":None}
    for i,(r,j,s) in enumerate(zip(p,journals,starts,strict=True),1):
        a=s["actual"];g=r["guarded"]
        check(r["mode"]==j["mode"]==mode and r["risk"]==risk and r["attempt"]==j["attempt"]==i,"guarded identity")
        check(r["state"]==s["details"]["state"] and r["plans"]==a["plans"] and r["formation"]==a["formation"],"actual mounted guarded state/plan")
        check([{"role":x["role"],"position":x["point"]} for x in r["final"]]==a["positions"],"guarded coordinates not mounted")
        fields=("role","hp","max_hp","radius")
        check([{k:x[k] for k in fields} for x in r["initial"]]==[{k:x[k] for k in fields} for x in r["final"]],"changed actor identity/HP")
        check([x for x in r["initial"] if x["role"]=="jack"]==[x for x in r["final"] if x["role"]=="jack"],"moved autonomous Jack")
        branch,_=classification(r["initial"])
        check(g["branch"]==branch and g["threshold"]==HEALTHY,"wrong frozen branch")
        check(g["source"]==a["enemy_units"][0]["position"] and g["lane_half"]==23.0,"wrong source or lane")
        check(g["front"]==("knight" if branch=="healthy_guard" else ""),"fragile guard assigned")
        humans=[x for x in r["final"] if x["role"]!="jack"]
        if branch=="solo":
            check(r["initial"]==r["final"],"solo changed")
        else:
            for x in humans:prep.valid_placement(x,r["final"])
        if branch=="healthy_guard":
            f=next(x for x in humans if x["role"]=="knight")
            area=f["regions"][0]; y=area[1]+area[3]/2
            check((f["point"][1]<=y if g["source"][1]<=y else f["point"][1]>=y),"guard wrong warning side")
            for x in humans:
                if x["role"]!="knight":
                    check(x["point"][0]<f["point"][0] and abs(x["point"][1]-f["point"][1])>46.0,"rear not outside predicted lane")
                    check(math.dist(f["point"],g["source"])<math.dist(x["point"],g["source"]),"rear closer to source than guard")
        check(set(r["plans"])==set(j["history"])=={x["role"] for x in humans},"plan/journal roles")
        for x in humans:
            role=x["role"];hold=(front_hold if role=="knight" else rear_hold) if branch=="healthy_guard" else 4
            priority=rear_priority if branch=="healthy_guard" and role in ("mage","ranger") else "nearest"
            second=rear_assault_priority if branch=="healthy_guard" and role in ("mage","ranger") else "nearest"
            expected=[assault] if branch=="solo" else [dict(assault,tactic="defense",limit=hold,priority=priority),dict(assault,priority=second)]
            check(r["plans"][role]==expected,"wrong guard order")
            h=j["history"][role]
            check(h and h[0]["kind"]=="start" and h[0]["stage"]==1 and h[0]["order"]==("Натиск / Ближайший" if branch=="solo" else "Оборона / "+("Меньше HP" if priority=="weakest" else "Ближайший")),"actual first guard order")
            for e in h:
                if e["kind"]=="start" and e["stage"]==2:
                    check(branch!="solo" and e["time"]>=hold-.018 and e["order"]=="Натиск / "+("Меньше HP" if second=="weakest" else "Ближайший"),"guard stage timing")
        r["journal"]=j["history"]
    return p


def first(rec,mode):
    return rec[mode]["arm"]["attempts"][0]


def downs(a):
    return {u["role"] for u in a["actors"] if u["role"] in a["start_hp"] and u["hp"]<=0}


def main():
    if len(sys.argv)==4 and sys.argv[1]=="--select-holdout":
        selected,evidence=held_cases(Path(sys.argv[2]))
        Path(sys.argv[3]).write_text("".join(" ".join(c)+"\n" for c in selected))
        print("HOLDOUT_SELECTED",len(selected),"from",len(evidence))
        return 0
    root=Path(sys.argv[1]);out=Path(sys.argv[2])
    selected,holdout=held_cases(root/"probes"/"holdout")
    wounded,_=prep.probes(root/"probes"/"wounded")
    primary=prep.cases(Path("docs/qa/combat_diversity_68/cases.txt"))
    records=[];errors=[];risks=[];resumes=[]
    for cat, inputs in (("primary",primary),("wounded",wounded),("diagnostic",replay.DIAGNOSTIC),("holdout",selected)):
        for c in inputs:
            try:
                r=replay.compare(root,cat,c,MODES,guarded_receipt)
                if r["target"]:
                    b,w=classification(r["guarded"]["preparation"][0]["initial"])
                    r["branch"]=b;r["wounded"]=w
                    if b in ("solo","spacing"):
                        # Identical branch was not allowed to subtly change
                        # combat, just because its display mode has a new name.
                        ref=r["default" if b=="solo" else "spread"]["arm"]
                        guard=r["guarded"]["arm"]
                        check(all(ref[k]==guard[k] for k in ("positions","plans","attempts","checkpoint")),"fallback differs from proven control")
                    g=first(r,"guarded")
                    for m in ("default","spread"):
                        d=first(r,m)
                        if downs(g)-downs(d) or (d["won"] and not g["won"]):
                            risks.append({"case":r["case"],"category":cat,"baseline":m,"new_downs":sorted(downs(g)-downs(d)),"won":g["won"]})
                if cat=="holdout":
                    resumed=replay.compare(root,cat,c,("guarded","guarded-resumed"),guarded_receipt)
                    a,b=(resumed[m]["arm"] for m in ("guarded","guarded-resumed"))
                    check(all(a[k]==b[k] for k in ("positions","plans","attempts","checkpoint","end","last_deals")),"resumed guarded result differs")
                    path=root/"routes"/cat/(prep.name(c)+"-guarded-resumed.log")
                    original=root/"routes"/cat/(prep.name(c)+"-guarded.log")
                    ra,rb=(replay.markers(f,"BATTERY_RNG_RECEIPT") for f in (original,path))
                    check(ra and ra==rb,"resumed full campaign gameplay RNG receipts differ")
                    check(not replay.markers(original,"BATTERY_TABLE_RESUME"),"uninterrupted control resumed")
                    rr=replay.markers(path,"BATTERY_TABLE_RESUME")
                    check([x["phase"] for x in rr]==["leave","return"] and rr[0]["receipt"]==rr[1]["receipt"],"real Table Continue mismatch")
                    resumes.append({"case":r["case"],"checkpoint_sha256":hashlib.sha256(json.dumps(rr[0]["receipt"],sort_keys=True).encode()).hexdigest(),"log_sha256":b["log_sha256"],"gameplay_receipts":len(ra),"rng_sha256":hashlib.sha256(json.dumps(ra,sort_keys=True).encode()).hexdigest()})
                records.append(r)
            except (AssertionError,FileNotFoundError,StopIteration,ValueError) as exc:
                errors.append({"category":cat,"case":prep.name(c),"reason":str(exc)})
    eligible=[x for x in records if x["target"]]
    groups={}
    for name,subset in (("all",eligible),("healthy_guard",[r for r in eligible if r["branch"]=="healthy_guard"]),
                        ("wounded",[r for r in eligible if r["wounded"]]),("holdout",[r for r in eligible if r["category"]=="holdout"])):
        groups[name]={"n":len(subset)}
        if subset:
            for m in MODES:
                attempts=[first(r,m) for r in subset]
                groups[name][m]={"wins":sum(x["won"] for x in attempts),"downs":sum(len(downs(x)) for x in attempts),"fragile_downs":sum(len(downs(x)&{"mage","ranger"}) for x in attempts),"mean_loss_pct":round(statistics.mean(x["loss_pct"] for x in attempts),3),"contacts":sum(x["bolt"]["contacts"] for x in attempts)}
    coverage=[r for r in eligible if r["category"]=="holdout"]
    coverage_errors=[]
    if len({r["case"].split("-")[1] for r in coverage if r["branch"]=="healthy_guard"})<2:coverage_errors.append("fewer than two distinct healthy-guard holdout seeds")
    if len({r["case"].split("-")[1] for r in coverage if r["wounded"]})<2:coverage_errors.append("fewer than two distinct wounded holdout seeds")
    if set(int(r["case"].split("-")[-1]) for r in coverage)!={6,7}:coverage_errors.append("independent holdout lacks VI/VII")
    if groups["healthy_guard"]["n"] and groups["healthy_guard"]["guarded"]["mean_loss_pct"]-groups["healthy_guard"]["spread"]["mean_loss_pct"]>MAX_GUARD_LOSS_DELTA:
        risks.append({"reason":"healthy guard mean loss > spread +5pp"})
    result={"holdout_probes":holdout,"selected":[prep.name(c) for c in selected],"records":records,"metrics":groups,"resumes":resumes,"errors":errors,"risks":risks,"coverage_errors":coverage_errors,"checks":base.CHECKS}
    out.write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n")
    print("BATTERY69B",len(records),"matched",len(errors),"rejected",base.CHECKS,"checks")
    print("METRICS",json.dumps(groups,ensure_ascii=False))
    for r in errors:print("REPLAY_REJECTED",r)
    for r in risks:print("GUARD_REJECTED",r)
    for r in coverage_errors:print("COVERAGE_BLOCKED",r)
    return 1 if errors or risks or coverage_errors else 0


if __name__=="__main__":
    sys.exit(main())
