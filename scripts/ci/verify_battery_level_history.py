#!/usr/bin/env python3
"""6.9l history screen: archived exact mounted receipts, no held target fights."""
import hashlib
import json
import statistics
import sys
from pathlib import Path

import verify_battery_campaign_replay as replay
import verify_battery_campaign_early_support_pilot as pilot
import verify_battery_campaign_guarded as guarded
import verify_battery_campaign_finishing as finish
from verify_battery_campaign_preparation import name
from verify_battery_campaign_trial import check, rows
from check_battery_exit_hygiene import scan

ROOT=Path("docs/qa/combat_diversity_69l")
ARCHIVE=Path("docs/qa/combat_diversity_69g/results.json")
MODE=pilot.LEVEL
CONTROLS=finish.MODES


def digest(x):
    return hashlib.sha256(json.dumps(x,sort_keys=True).encode()).hexdigest()


def case_input(r):
    role,seed,policy,slot=r["case"].split("-")
    return (role,seed,policy,"assault",slot,r["group"])


def run_receipt(p,mode):
    check(p.with_suffix(".exit").is_file(),"missing exit code")
    run=scan(p,int(p.with_suffix(".exit").read_text()),mode)
    check(run["exit_code"]==0 and run["complete"] and not run["runtime_errors"] and not run["teardown_lines"],"fresh run not engine-exit clean: "+str(p))
    return run["sha256"]


def compare(root,c,ref,mode=MODE):
    group=c[-1]; c=c[:-1]
    prefix=name(c)
    p=root/"probes"/"holdout"/(prefix+".log")
    probe,_=replay.probe(p)
    check(probe["status"]=="eligible" and probe["details"]["target"]==ref["target"],"historical target changed")
    check(probe["details"]["actors"]==ref["initial"],"archived mounted actors changed")
    check(digest(probe["details"]["checkpoint"])==ref["mount_checkpoint_sha256"],"archived mounted checkpoint changed")
    check(not rows(replay.markers(p,"BATTERY_TRIAL"),"battle_start"),"probe played target fight")
    receipts={"probe":run_receipt(p,"probe")}
    check(replay.markers(p,"BATTERY_COUNTERPART")==[{"enabled":group!="review","role":c[0],"seed":int(c[1])}],"probe prefix policy changed")
    r=replay.compare(root,"holdout",c,(mode,mode+"-resumed"),pilot.receipt)
    a,b=(r[m]["arm"] for m in (mode,mode+"-resumed"))
    check(all(a[k]==b[k] for k in ("positions","plans","attempts","checkpoint","end","last_deals")),"resumed campaign changed")
    check(r[mode]["preparation"]==r[mode+"-resumed"]["preparation"],"resumed preparation journal changed")
    reserve=r[mode]["preparation"][0].get("reserve")
    fallback=bool(reserve and reserve["fragile_rear"])
    baseline="guarded_front4" if fallback else "guarded_depth40"
    expected=json.loads(json.dumps(ref[baseline]["positions"]))
    plans=json.loads(json.dumps(ref[baseline]["plans"]))
    branch,wounded=guarded.classification(ref["initial"])
    check(branch==ref["branch"],"archived branch changed")
    if branch=="healthy_guard" and not fallback:
        for actor in expected:
            if actor["role"] in ("mage","ranger"):
                actor["position"][0]+=30
        for role in ("mage","ranger"):
            if role in plans:
                plans[role][1]["priority"]="support"
    check(a["positions"]==expected and a["plans"]==plans,"candidate differs from frozen deployment/order")
    check(a["formation"]==ref["guarded_depth40"]["formation"],"archived enemy formation changed")
    paths=[root/"routes"/"holdout"/(prefix+"-"+m+".log") for m in (mode,mode+"-resumed")]
    for arm_mode,path in zip((mode,mode+"-resumed"),paths,strict=True):
        receipts[arm_mode]=run_receipt(path,arm_mode)
        check(replay.markers(path,"BATTERY_COUNTERPART")==[{"enabled":group!="review","role":c[0],"seed":int(c[1])}],"terminal prefix policy changed")
    ra,rb=[replay.markers(p,"BATTERY_RNG_RECEIPT") for p in paths]
    check(ra and ra==rb,"resumed RNG changed")
    rr=replay.markers(paths[1],"BATTERY_TABLE_RESUME")
    check(not replay.markers(paths[0],"BATTERY_TABLE_RESUME") and [x["phase"] for x in rr]==["leave","return"] and rr[0]["receipt"]==rr[1]["receipt"],"actual Table Continue differs")
    check(finish.attacks(paths[0],r,mode)==replay.markers(paths[1],"BATTERY_FINISH_ATTACKS"),"resumed outgoing damage changed")
    for marker in ("BATTERY_ENEMY_ATTACKS","BATTERY_FRONT_PRESSURE"):
        check(replay.markers(paths[0],marker)==replay.markers(paths[1],marker),"resumed "+marker+" changed")
    if reserve:
        check(replay.markers(paths[0],"BATTERY_REAR_RESERVE")==replay.markers(paths[1],"BATTERY_REAR_RESERVE"),"resumed reserve input differs")
    actual=a["attempts"][0]
    return {"case":prefix,"group":group,"branch":branch,"wounded":wounded,"formation":a["formation"],"actual":actual,"raw_sha256":receipts,"rng_count":len(ra),"rng_sha256":digest(ra),"reserve":reserve,"policy_fallback":fallback}


def main(root,subset,mode=MODE):
    archive=json.loads(ARCHIVE.read_text())
    refs={r["case"]:r for r in archive["records"]}
    frozen=[tuple(l.split()) for l in (ROOT/"historical_inputs.txt").read_text().splitlines() if l.strip()]
    check(frozen==[case_input(x) for x in archive["records"]] and len(frozen)==66,"historical matrix changed")
    inputs=[tuple(l.split()) for l in subset.read_text().splitlines() if l.strip()]
    failed={x["case"] for x in archive["risks"]}
    check(inputs==frozen or inputs==[c for c in frozen if name(c[:-1]) in failed],"screen input selection changed")
    records=[]; errors=[]; risks=[]; nonfatal=[]
    for c in inputs:
        ident=name(c[:-1])
        try:
            r=compare(root,c,refs[ident],mode); records.append(r)
            actual=r["actual"]
            for control in CONTROLS:
                ref=refs[ident][control]["attempts"][0]
                if guarded.downs(actual)-guarded.downs(ref) or (ref["won"] and not actual["won"]):
                    risks.append({"case":ident,"baseline":control,"new_downs":sorted(guarded.downs(actual)-guarded.downs(ref)),"win":actual["won"]})
                delta=actual["loss_pct"]-ref["loss_pct"]
                if delta>5: nonfatal.append({"case":ident,"baseline":control,"delta_pp":round(delta,3)})
        except (AssertionError,FileNotFoundError,ValueError,KeyError,StopIteration) as exc:
            errors.append({"case":ident,"reason":str(exc)})
    aggregate_risks=[]
    metrics={}
    groups={
        "all":records,
        "healthy_guard":[r for r in records if r["branch"]=="healthy_guard"],
        "layout1_guard":[r for r in records if r["branch"]=="healthy_guard" and r["formation"]==1],
        "holdout69g":[r for r in records if r["group"]=="holdout69g"],
        "holdout69g_layout1":[r for r in records if r["group"]=="holdout69g" and r["formation"]==1],
        "wounded":[r for r in records if r["wounded"]]}
    for group,items in groups.items():
        if not items: continue
        m={"n":len(items)}
        for control in (*CONTROLS,mode):
            a=[x["actual"] if control==mode else refs[x["case"]][control]["attempts"][0] for x in items]
            m[control]={"wins":sum(x["won"] for x in a),"downs":sum(len(guarded.downs(x)) for x in a),"mean_loss_pct":statistics.mean(x["loss_pct"] for x in a),"contacts":sum(x["bolt"]["contacts"] for x in a)}
        metrics[group]=m
        if group in ("healthy_guard","layout1_guard","holdout69g","holdout69g_layout1"):
            if m[mode]["mean_loss_pct"]>m["spread"]["mean_loss_pct"]+5:aggregate_risks.append({"group":group,"reason":"loss > spread +5pp"})
            for control in ("guarded","guarded_depth40"):
                if m[mode]["mean_loss_pct"]>m[control]["mean_loss_pct"]: aggregate_risks.append({"group":group,"reason":"mean loss worsened vs "+control})
        if group=="healthy_guard":
            if m[mode]["contacts"]>=m["guarded"]["contacts"]:aggregate_risks.append({"group":group,"reason":"no reduction in contacts vs guard2"})
            if m[mode]["contacts"]>m["guarded_depth40"]["contacts"]:aggregate_risks.append({"group":group,"reason":"more contacts vs depth40"})
    full=len(inputs)==66
    verdict="REJECTED" if risks or (full and aggregate_risks) else "INCOMPLETE" if errors or len(records)!=len(inputs) else "HISTORICAL_PASS" if full and mode==pilot.RESERVE else "SCREEN_ONLY"
    result={"verdict":verdict,"records":records,"errors":errors,"risks":risks,"nonfatal":nonfatal,"checks":guarded.base.CHECKS,
            "aggregate_risks":aggregate_risks,"metrics":metrics,"scope":"historical receipt screening only; no independent battles or promotion"}
    (root/"screen.json").write_text(json.dumps(result,indent=2,ensure_ascii=False)+"\n")
    print("BATTERY69L_HISTORY",verdict,len(records),"matched",len(errors),"rejects",guarded.base.CHECKS,"checks")
    print("RISKS",json.dumps(risks))
    print("AGGREGATE_RISKS",json.dumps(aggregate_risks))
    print("ERRORS",json.dumps(errors))
    return 1

if __name__=="__main__":
    sys.exit(main(Path(sys.argv[1]),Path(sys.argv[2]),pilot.RESERVE if "--reserve" in sys.argv[3:] else MODE))
