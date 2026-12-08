#!/usr/bin/env python3
"""6.9f: move all rear positions +25 px, preserve unit separation and orders."""
import hashlib
import json
import statistics
import sys
from pathlib import Path

import verify_battery_campaign_guarded as g
import verify_battery_campaign_front_hold as e
import verify_battery_campaign_replay as replay
from verify_battery_campaign_trial import check, rows, read, route
from verify_battery_campaign_preparation import cases, name

ROOT=Path("docs/qa/combat_diversity_69f")
CANDIDATE="guarded_depth40"
MODES=(*g.MODES,"guarded_front4",CANDIDATE)
PRIOR_SEEDS=(29502,29507,29511,29522,29525,29526,29529,29531,29532,29536,29537,29541,29545,29549,29550,29554,29555,29559)
DIAGNOSTIC={29402,29419,29424,29433,29507,29526,29531,29555,29559,29421,29426,29210}


def review_inputs():
    inputs=[tuple(l.split()) for l in (ROOT/"review_inputs.txt").read_text().splitlines() if l.strip()]
    expected=e.review_inputs()+[("knight",str(s),"recruit","assault",str(6+(s-29501)%2),"holdout") for s in PRIOR_SEEDS]
    check(inputs==expected,"altered complete 6.9e review cohort")
    return inputs


def holdout(root, inputs_root=ROOT, first_seed=29601):
    inputs=cases(inputs_root/"inputs.txt")
    check(inputs==[("knight",str(s),"recruit","assault",str(6+(s-first_seed)%2)) for s in range(first_seed,first_seed+60)],"altered frozen 6.9f cohort")
    selected=[]; evidence=[]
    for c in inputs:
        p=root/"probes"/"holdout"/(name(c)+".log")
        r,_=replay.probe(p); detail=r["details"]
        check((r["role"],str(r["seed"]),r["policy"],r["boss_plan"],str(r["slot"]))==c and not r["risk"],"probe identity")
        check(not rows(replay.markers(p,"BATTERY_TRIAL"),"battle_start"),"selected using target results")
        check(replay.markers(p,"BATTERY_COUNTERPART")==[{"enabled":True,"role":c[0],"seed":int(c[1])}],"missing natural counterpart policy")
        check(r["status"] in ("eligible","no_offer","ended_before_target"),"invalid probe status")
        actors=detail.get("actors",[]); branch="none";layout=None;rear=[];wounded=False
        if r["status"]=="eligible":
            check(detail["target"] and actors,"missing mounted natural probe")
            humans=[a for a in actors if a["role"]!="jack"]
            check(set(a["role"] for a in humans)==set(detail["state"]["hp"]) and all(a["hp"]==detail["state"]["hp"][a["role"]] for a in humans),"non-carried HP")
            branch,wounded=g.classification(actors);layout=detail["formation"]
            check(layout in (0,1),"unknown layout")
            rear=[a["role"] for a in humans if a["role"] in ("mage","ranger") and a["hp"]/a["max_hp"]<g.HEALTHY]
            if branch=="healthy_guard" and "mage" in detail["state"]["hp"]:selected.append(c)
        evidence.append({"case":name(c),"status":r["status"],"target":detail.get("target"),"formation":layout,"branch":branch,"wounded":wounded,"wounded_rear":rear,"actors":actors,"selected":c in selected,"sha256":hashlib.sha256(p.read_bytes()).hexdigest()})
    return selected,evidence


def receipt(path,tr,risk,target):
    mode=next((m for m in ("guarded_front4",CANDIDATE) if path.stem.endswith(("-"+m,"-"+m+"-resumed"))),"guarded")
    return g.guarded_receipt(path,tr,risk,target,mode,4,4 if mode=="guarded_front4" else 2)


def compare(root,c,group):
    r=replay.compare(root,"holdout",c,MODES,receipt)
    check(r["target"],"selected target missing")
    r["group"]=group
    r["branch"],r["wounded"]=g.classification(r["guarded"]["preparation"][0]["initial"])
    a,b=(r[m]["arm"] for m in ("guarded",CANDIDATE))
    check(a["plans"]==b["plans"],"candidate changed orders")
    if r["branch"]=="healthy_guard":
        expected=[{"role":x["role"],"position":[x["position"][0]+(25.0 if x["role"] in ("mage","ranger") else 0.0),x["position"][1]]} for x in a["positions"]]
        check(b["positions"]==expected,"candidate changed more or less than fixed rear x shift")
        # Both original and candidate native placement validators were checked
        # by guarded_receipt; exact y, inter-rear distance and Jack are retained.
    else:
        baseline=r["default" if r["branch"]=="solo" else "spread"]["arm"]
        for v in (a,b):
            check(all(v[k]==baseline[k] for k in ("positions","plans","attempts","checkpoint","end","last_deals")),"fallback changed audited control")
    resumes={}
    for mode in ("guarded","guarded_front4",CANDIDATE):
        pair=replay.compare(root,"holdout",c,(mode,mode+"-resumed"),receipt)
        a,b=(pair[m]["arm"] for m in (mode,mode+"-resumed"))
        check(all(a[k]==b[k] for k in ("positions","plans","attempts","checkpoint","end","last_deals")),"resumed campaign changed")
        paths=[root/"routes"/"holdout"/(name(c)+"-"+m+".log") for m in (mode,mode+"-resumed")]
        ra,rb=[replay.markers(p,"BATTERY_RNG_RECEIPT") for p in paths]
        check(ra and ra==rb,"resumed full RNG trajectory changed")
        rr=replay.markers(paths[1],"BATTERY_TABLE_RESUME")
        check(not replay.markers(paths[0],"BATTERY_TABLE_RESUME") and [x["phase"] for x in rr]==["leave","return"] and rr[0]["receipt"]==rr[1]["receipt"],"actual Continue checkpoint changed")
        resumes[mode]={"log_sha256":b["log_sha256"],"rng_receipts":len(ra),"rng_sha256":hashlib.sha256(json.dumps(ra,sort_keys=True).encode()).hexdigest()}
    for mode in (*MODES,"guarded-resumed","guarded_front4-resumed",CANDIDATE+"-resumed"):
        p=root/"routes"/"holdout"/(name(c)+"-"+mode+".log")
        check(replay.markers(p,"BATTERY_COUNTERPART")==[{"enabled":group!="review","role":c[0],"seed":int(c[1])}],"terminal counterpart mismatch")
    r["resume"]=resumes
    mount=replay.markers(root/"routes"/"holdout"/(name(c)+"-guarded.log"),"BATTERY_REPLAY_PRE")[0]["receipt"]
    r["mount_checkpoint_sha256"]=hashlib.sha256(json.dumps(mount,sort_keys=True).encode()).hexdigest()
    return r


def metric(records):
    out={"n":len(records)}
    for m in MODES:
        a=[g.first(r,m) for r in records]
        if a:
            out[m]={"wins":sum(t["won"] for t in a),"downs":sum(len(g.downs(t)) for t in a),"mean_loss_pct":round(statistics.mean(t["loss_pct"] for t in a),3),"contacts":sum(t["bolt"]["contacts"] for t in a)}
    return out


def damage(r,m):
    """Observed net carried loss excluding actual bolt loss, NOT gross melee."""
    a=g.first(r,m)
    roles={x["role"]:x for x in r[m]["preparation"][0]["initial"] if x["role"]!="jack"}
    end={x["role"]:x["hp"] for x in a["actors"]}
    out={}
    for role,start in a["start_hp"].items():
        pulses=[x for x in a["bolt"]["pressure_contacts"] if x["role"]==role]
        bolt=sum(x["loss"] for x in pulses)
        out[role]={"start":start,"max":roles[role]["max_hp"],"end":end[role],"bolt":round(bolt,6),"net_nonbolt_loss":round(start-end[role]-bolt,6),"contacts_by_cycle":[{"cycle":x["cycle"],"loss":x["loss"],"before":x["before"],"after":x["after"]} for x in pulses]}
    return out



def pressure_evidence(root,results,out):
    """Read actual ordinary attack signals; independently repeat the same route."""
    evidence=[]; errors=[]
    for r in results["diagnostic"]:
        case=r["case"]
        rec=next(x for x in results["records"] if x["case"]==case)
        for mode in ("guarded",CANDIDATE):
            try:
                plain=root/rec["group"]/"routes"/"holdout"/(case+"-"+mode+".log")
                p=root/"pressure"/(case+"-"+mode+".log")
                ct,tr,digest=read(p)
                arm=route(ct,tr,digest,"battery135",rec["target"],int(case.split("-")[-1]),lane_bounds=(90,279,1080,163))
                actual=rec[mode]["arm"]
                check(all(arm[k]==actual[k] for k in ("formation","pre","actors","positions","plans","attempts","checkpoint","end","last_deals")),"instrumented route changed gameplay")
                ps=receipt(p,tr,False,rec["target"])
                check(ps==rec[mode]["preparation"],"instrumented preparation changed")
                for marker in ("BATTERY_REPLAY_PRE","BATTERY_RNG_RECEIPT","BATTERY_COUNTERPART","BATTERY_TABLE_RESUME"):
                    check(replay.markers(p,marker)==replay.markers(plain,marker),"instrumented route changed "+marker)
                telem=replay.markers(p,"BATTERY_FRONT_PRESSURE")
                check(len(telem)==len(arm["attempts"]),"missing actual ordinary hit telemetry")
                summary=[]
                for index,(t,a) in enumerate(zip(telem,arm["attempts"],strict=True),1):
                    check(t["attempt"]==index and t["mode"]==mode,"pressure identity")
                    role_summary={}
                    for role,start in a["start_hp"].items():
                        hits=[x for x in t["ordinary"] if x["role"]==role]
                        received=[x for x in t["received"] if x["role"]==role]
                        bolts=[x for x in a["bolt"]["pressure_contacts"] if x["role"]==role]
                        check(all(x["loss"]>0 and x["attacker"] for x in hits) and all(x["loss"]>0 for x in received),"invalid actual hit")
                        ordinary=sum(x["loss"] for x in hits); bolt=sum(x["loss"] for x in bolts); total=sum(x["loss"] for x in received)
                        end=next(x["hp"] for x in a["actors"] if x["role"]==role)
                        # The original ordinary signal and received signal are distinct.
                        # Check the entire per-role loss ledger; never label residual as melee.
                        check(abs(total-ordinary-bolt)<.0001,"unclassified received damage")
                        check(total+1e-4>=start-end,"unaccounted carried loss")
                        by_source={}
                        for h in hits:
                            w=by_source.setdefault(h["attacker"],{"contacts":0,"loss":0.0})
                            w["contacts"]+=1;w["loss"]+=h["loss"]
                        role_summary[role]={"start":start,"end":end,"ordinary":round(ordinary,6),"bolt":round(bolt,6),"received":round(total,6),"net_recovery":round(total-(start-end),6),"sources":by_source}
                    summary.append(role_summary)
                evidence.append({"case":case,"mode":mode,"log_sha256":digest,"base_sha256":actual["log_sha256"],"attempts":summary,"telemetry":telem})
            except (AssertionError,FileNotFoundError,ValueError,StopIteration,KeyError) as exc:
                errors.append({"case":case,"mode":mode,"reason":str(exc)})
    out.write_text(json.dumps({"evidence":evidence,"errors":errors},ensure_ascii=False,indent=2)+"\n")
    print("BATTERY69F_PRESSURE",len(evidence),"matched",len(errors),"rejected")
    for e in errors:print("PRESSURE_REJECTED",e)
    return int(bool(errors or len(evidence)!=2*len(DIAGNOSTIC)))


def verify(root,out):
    inputs,probes=holdout(root/"independent")
    pairs=[(tuple(c[:-1]),c[-1]) for c in review_inputs()]+[(c,"independent") for c in inputs]
    records=[];errors=[];risks=[];nonfatal=[];diagnostic=[]
    for c,group in pairs:
        try:
            r=compare(root/group,c,group);records.append(r)
            actual=g.first(r,CANDIDATE)
            for mode in ("default","spread","guarded","guarded_front4"):
                ref=g.first(r,mode)
                if g.downs(actual)-g.downs(ref) or (ref["won"] and not actual["won"]):
                    risks.append({"case":name(c),"baseline":mode,"new_downs":sorted(g.downs(actual)-g.downs(ref)),"win":actual["won"]})
                delta=actual["loss_pct"]-ref["loss_pct"]
                if delta>5.0:nonfatal.append({"case":name(c),"baseline":mode,"delta_pp":round(delta,3)})
            if int(c[1]) in DIAGNOSTIC:
                diagnostic.append({"case":name(c),"formation":r["guarded"]["arm"]["formation"],"pressure":{m:damage(r,m) for m in MODES}})
        except (AssertionError,FileNotFoundError,ValueError,StopIteration,KeyError) as exc:
            errors.append({"case":name(c),"group":group,"reason":str(exc)})
    guards=[r for r in records if r["branch"]=="healthy_guard"]
    layout1=[r for r in guards if r["guarded"]["arm"]["formation"]==1]
    independent=[r for r in records if r["group"]=="independent"]
    independent1=[r for r in independent if r["guarded"]["arm"]["formation"]==1]
    wounded=[r for r in records if r["wounded"]]
    metrics={k:metric(v) for k,v in (("all",records),("review",[r for r in records if r["group"]!="independent"]),("holdout",independent),("healthy_guard",guards),("layout1_guard",layout1),("holdout_layout1",independent1),("wounded",wounded))}
    coverage=[]
    if len(independent1)<2:coverage.append("less than two independent healthy Knight + Mage layout 1 seeds")
    if not any(any(a["role"] in ("mage","ranger") and a["hp"]/a["max_hp"]<g.HEALTHY for a in r["guarded"]["preparation"][0]["initial"]) for r in independent1):coverage.append("missing naturally wounded rear in independent layout 1")
    if {a["role"] for r in layout1 for a in r["guarded"]["preparation"][0]["initial"] if a["role"] in ("mage","ranger")}!={"mage","ranger"}:coverage.append("missing ranged role in layout 1")
    if len(wounded)<2:coverage.append("less than two wounded seeds")
    if {int(r["case"].split("-")[-1]) for r in independent}!={6,7}:coverage.append("missing independent VI/VII")
    if len(independent)==0 or not any(r["guarded"]["arm"]["formation"]==0 for r in independent):coverage.append("missing independent layout 0")
    if len(diagnostic)!=len(DIAGNOSTIC):coverage.append("incomplete frozen diagnostic group")
    for subset in ("healthy_guard","layout1_guard","holdout","holdout_layout1"):
        m=metrics[subset]
        if not m["n"]:continue
        if m[CANDIDATE]["mean_loss_pct"]-m["spread"]["mean_loss_pct"]>g.MAX_GUARD_LOSS_DELTA:risks.append({"group":subset,"reason":"guard mean loss > spread +5pp"})
        if m[CANDIDATE]["mean_loss_pct"]>m["guarded"]["mean_loss_pct"]:risks.append({"group":subset,"reason":"candidate worsened mean loss versus guarded"})
    m=metrics["healthy_guard"]
    if m["n"] and m[CANDIDATE]["contacts"]>=m["guarded"]["contacts"]:risks.append({"group":"healthy_guard","reason":"no reduction in bolt contacts"})
    result={"probes":probes,"records":records,"diagnostic":diagnostic,"metrics":metrics,"errors":errors,"risks":risks,"nonfatal_regressions":nonfatal,"coverage_errors":coverage,"checks":g.base.CHECKS}
    out.write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n")
    print("BATTERY69F",len(records),"matched",len(errors),"rejected",g.base.CHECKS,"checks")
    print("METRICS",json.dumps(metrics))
    for label, rr in (("REPLAY_REJECTED",errors),("GUARD_REJECTED",risks),("COVERAGE_BLOCKED",coverage),("NONFATAL_REGRESSION",nonfatal)):
        for r in rr:print(label,r)
    return int(bool(errors or risks or coverage))


if __name__=="__main__":
    if sys.argv[1]=="--native-cases":
        result=json.loads(Path(sys.argv[2]).read_text())
        check(result["source_archive_id"]==16110038564 and result["source_archive_sha256"]=="614e18ec35c37c77de2811cd4a8c2a76b831de63d051bdb2b9d9556db4fe3194","wrong frozen native source")
        chosen=["knight-29502-recruit-7","knight-29511-recruit-6","knight-29525-recruit-6"]
        check(result["native_candidates"]==[{"case":c,"stratum":"counterpart"} for c in chosen] and [r["case"] for r in result["records"]]==chosen,"changed frozen native cases")
        inputs=cases(e.ROOT/"inputs.txt")
        Path(sys.argv[3]).write_text("".join(" ".join(next(c for c in inputs if name(c)==r))+" counterpart\n" for r in chosen))
        sys.exit(0)
    if sys.argv[1]=="--select":
        selected,_=holdout(Path(sys.argv[2]));Path(sys.argv[3]).write_text("".join(" ".join(c)+"\n" for c in selected));print("SELECTED",len(selected));sys.exit(0)
    if sys.argv[1]=="--pressure":
        sys.exit(pressure_evidence(Path(sys.argv[2]),json.loads(Path(sys.argv[3]).read_text()),Path(sys.argv[4])))
    sys.exit(verify(Path(sys.argv[1]),Path(sys.argv[2])))
