#!/usr/bin/env python3
"""6.9k: single-axis diagnosis with exact archived controls and new pairs."""
import json
import statistics
import sys
from pathlib import Path

import verify_battery_campaign_support_focus_pilot as support
import verify_battery_campaign_guarded as g
from verify_battery_campaign_trial import check
from verify_battery_campaign_preparation import name
from check_battery_exit_hygiene import scan

ROOT=Path("docs/qa/combat_diversity_69k")
CANDIDATE="guarded_early_support"
MODES=(*support.MODES,CANDIDATE)
LEVEL="guarded_level_support"
RESERVE="guarded_reserve_support"


def receipt(path,tr,risk,target):
    if path.stem.endswith(("-"+CANDIDATE,"-"+CANDIDATE+"-resumed")):
        return support.support_guarded_receipt(path,tr,risk,target,CANDIDATE,2)
    if path.stem.endswith(("-"+LEVEL,"-"+LEVEL+"-resumed")):
        return support.support_guarded_receipt(path,tr,risk,target,LEVEL,4)
    if path.stem.endswith(("-"+RESERVE,"-"+RESERVE+"-resumed")):
        return support.support_guarded_receipt(path,tr,risk,target,RESERVE,4,reserve=True)
    return support.receipt(path,tr,risk,target)


def verify(root,level=False):
    candidate=LEVEL if level else CANDIDATE
    modes=(*MODES,LEVEL) if level else MODES
    config=Path("docs/qa/combat_diversity_69l") if level else ROOT
    inputs=[tuple(l.split()) for l in (config/"pilot_inputs.txt").read_text().splitlines() if l.strip()]
    check(inputs==[tuple(l.split()) for l in (support.ROOT/"pilot_inputs.txt").read_text().splitlines() if l.strip()],"changed frozen diagnostic inputs")
    records=[]; errors=[]; risks=[]; nonfatal=[]
    for c in inputs:
        try:
            r=support.verify_case(root/"pilot",c[:-1],candidate=candidate,modes=modes,
                                  receipt_fn=receipt,comparator=support.CANDIDATE,rear_hold=4 if level else 2,rear_shift=30 if level else 0)
            records.append(r)
            actual=g.first(r,candidate)
            for mode in modes[:-1]:
                ref=g.first(r,mode)
                if g.downs(actual)-g.downs(ref) or (ref["won"] and not actual["won"]):
                    risks.append({"case":r["case"],"baseline":mode,"new_downs":sorted(g.downs(actual)-g.downs(ref)),"win":actual["won"]})
                delta=actual["loss_pct"]-ref["loss_pct"]
                if delta>5: nonfatal.append({"case":r["case"],"baseline":mode,"delta_pp":round(delta,3)})
        except (AssertionError,FileNotFoundError,KeyError,ValueError,StopIteration) as exc:
            errors.append({"case":name(c[:-1]),"reason":str(exc)})
    metrics={}
    if records:
        for mode in modes:
            a=[g.first(r,mode) for r in records]
            metrics[mode]={"wins":sum(t["won"] for t in a),"downs":sum(len(g.downs(t)) for t in a),
                           "mean_loss_pct":round(statistics.mean(t["loss_pct"] for t in a),3),"contacts":sum(t["bolt"]["contacts"] for t in a)}
    hygiene=support.exit_hygiene(root)
    fresh_findings=[]
    fresh_receipts=[]
    for c in inputs:
        for mode in (candidate,candidate+"-resumed"):
            p=root/"pilot"/"routes"/"holdout"/(name(c[:-1])+"-"+mode+".log")
            if not p.exists() or not p.with_suffix(".exit").exists():
                fresh_findings.append({"path":str(p.relative_to(root)),"reason":"missing process receipt"})
                continue
            run=scan(p,int(p.with_suffix(".exit").read_text()),mode)
            fresh_receipts.append({"path":str(p.relative_to(root)),**run})
            if run["exit_code"] or not run["complete"] or run["runtime_errors"] or run["teardown_lines"]:
                fresh_findings.append({"path":str(p.relative_to(root)),**run})

    verdict="INCOMPLETE" if errors or len(records)!=len(inputs) else "REJECTED" if risks else "HYGIENE_BLOCKED" if fresh_findings else "PILOT_ONLY"
    result={"verdict":verdict,"records":records,"errors":errors,"risks":risks,"nonfatal_regressions":nonfatal,
            "metrics":metrics,"checks":g.base.CHECKS,"fresh_exit_findings":fresh_findings,
            "fresh_receipts":fresh_receipts,"archived_exit_hygiene":hygiene["status"],"scope":"historical controls only; never promotes"}
    print("BATTERY69L" if level else "BATTERY69K",verdict,len(records),"matched",len(errors),"replay rejects",g.base.CHECKS,"checks")
    print("METRICS",json.dumps(metrics))
    print("RISKS",json.dumps(risks))
    print("NONFATAL",json.dumps(nonfatal))
    print("ERRORS",json.dumps(errors))
    print("FRESH_EXIT_FINDINGS",len(fresh_findings))
    return result


if __name__=="__main__":
    result=verify(Path(sys.argv[1]),level="--level" in sys.argv[3:])
    Path(sys.argv[2]).write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n")
    # Diagnostic only, even if no rejects.
    sys.exit(1)
