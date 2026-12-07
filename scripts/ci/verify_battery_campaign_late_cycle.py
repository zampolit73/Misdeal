#!/usr/bin/env python3
"""6.9d: exact late-cycle candidate versus every 6.9c match and new natural holdout."""
import hashlib
import json
import statistics
import sys
from pathlib import Path

import verify_battery_campaign_guarded as g
import verify_battery_campaign_replay as replay
from verify_battery_campaign_trial import check, rows
from verify_battery_campaign_preparation import cases, name

ROOT = Path("docs/qa/combat_diversity_69d")
MODES = (*g.MODES, "guarded3")
REVIEW = (
    ("knight",29201,"recruit",6),("knight",29203,"recruit",7),
    ("knight",29204,"baseline",7),("knight",29205,"recruit",6),
    ("knight",29206,"baseline",6),("knight",29207,"recruit",7),
    ("knight",29208,"baseline",7),("knight",29210,"baseline",6),
    ("knight",29211,"recruit",7),("knight",29212,"baseline",7),
    ("mage",29228,"baseline",7),("mage",29236,"baseline",7),
    ("knight",29308,"recruit",7),
)


def review_inputs():
    inputs = [tuple(l.split()) for l in (ROOT/"review_inputs.txt").read_text().splitlines() if l.strip()]
    expected = [(r,str(s),p,"assault",str(n),"review-counterpart" if s==29308 else "review") for r,s,p,n in REVIEW]
    check(inputs==expected,"altered complete 6.9c review cohort")
    return inputs


def targeted(root):
    inputs=cases(ROOT/"inputs.txt")
    check(inputs==[("knight",str(s),"recruit","assault",str(6+(s-29401)%2)) for s in range(29401,29461)],"altered frozen 6.9d cohort")
    selected=[]; evidence=[]
    for c in inputs:
        p=root/"probes"/"holdout"/(name(c)+".log")
        r,_=replay.probe(p); d=r["details"]
        check((r["role"],str(r["seed"]),r["policy"],r["boss_plan"],str(r["slot"]))==c and not r["risk"],"probe identity")
        check(not rows(replay.markers(p,"BATTERY_TRIAL"),"battle_start"),"selected using target results")
        check(replay.markers(p,"BATTERY_COUNTERPART")==[{"enabled":True,"role":c[0],"seed":int(c[1])}],"missing natural counterpart policy")
        check(r["status"] in ("eligible","no_offer","ended_before_target"),"invalid probe status")
        actors=d.get("actors",[]); branch="none"; wounded=False; layout=None; rear=[]
        if r["status"]=="eligible":
            check(d["target"] and actors,"missing mounted probe")
            humans=[a for a in actors if a["role"]!="jack"]
            check(set(a["role"] for a in humans)==set(d["state"]["hp"]) and all(a["hp"]==d["state"]["hp"][a["role"]] for a in humans),"non-carried HP")
            branch,wounded=g.classification(actors); layout=d["formation"]
            check(layout in (0,1),"unknown layout")
            rear=[a["role"] for a in humans if a["role"] in ("mage","ranger") and a["hp"]/a["max_hp"]<g.HEALTHY]
            if branch=="healthy_guard" and "mage" in d["state"]["hp"]: selected.append(c)
        evidence.append({"case":name(c),"status":r["status"],"target":d.get("target"),"formation":layout,"branch":branch,"wounded":wounded,"wounded_rear":rear,"actors":actors,"selected":c in selected,"sha256":hashlib.sha256(p.read_bytes()).hexdigest()})
    return selected,evidence


def receipt(path,tr,risk,target):
    short=path.stem.endswith(("-guarded3","-guarded3-resumed"))
    return g.guarded_receipt(path,tr,risk,target,"guarded3" if short else "guarded",3 if short else 4)


def compare(root,c,group):
    r=replay.compare(root,"holdout",c,MODES,receipt)
    check(r["target"],"selected target missing")
    r["group"]=group
    r["branch"],r["wounded"]=g.classification(r["guarded"]["preparation"][0]["initial"])
    a,b=(r[m]["arm"] for m in ("guarded","guarded3"))
    check(a["positions"]==b["positions"],"candidate changed first deployment")
    if r["branch"] in ("solo","spacing"):
        baseline=r["default" if r["branch"]=="solo" else "spread"]["arm"]
        for v in (a,b):
            check(all(v[k]==baseline[k] for k in ("positions","plans","attempts","checkpoint","end","last_deals")),"fallback changed audited control")
    # Exact independent resume of both candidates; never compare just RNG seeds.
    receipts={}
    for mode in ("guarded","guarded3"):
        pair=replay.compare(root,"holdout",c,(mode,mode+"-resumed"),receipt)
        a,b=(pair[m]["arm"] for m in (mode,mode+"-resumed"))
        check(all(a[k]==b[k] for k in ("positions","plans","attempts","checkpoint","end","last_deals")),"resumed campaign changed")
        paths=[root/"routes"/"holdout"/(name(c)+"-"+m+".log") for m in (mode,mode+"-resumed")]
        ra,rb=[replay.markers(p,"BATTERY_RNG_RECEIPT") for p in paths]
        check(ra and ra==rb,"resumed full RNG trajectory changed")
        rr=replay.markers(paths[1],"BATTERY_TABLE_RESUME")
        check(not replay.markers(paths[0],"BATTERY_TABLE_RESUME") and [x["phase"] for x in rr]==["leave","return"] and rr[0]["receipt"]==rr[1]["receipt"],"actual Continue checkpoint changed")
        receipts[mode]={"log_sha256":b["log_sha256"],"rng_receipts":len(ra),"rng_sha256":hashlib.sha256(json.dumps(ra,sort_keys=True).encode()).hexdigest()}
    if group in ("targeted","review-counterpart"):
        for mode in (*MODES,"guarded-resumed","guarded3-resumed"):
            p=root/"routes"/"holdout"/(name(c)+"-"+mode+".log")
            check(replay.markers(p,"BATTERY_COUNTERPART")==[{"enabled":True,"role":c[0],"seed":int(c[1])}],"terminal counterpart mismatch")
    r["resume"]=receipts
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


def native_input(result,out):
    # Exercise the original guard on the first pre-target Mage per layout
    # and first naturally wounded rear on layout 1, regardless of outcome.
    selected=[x for x in result["probes"] if x["selected"]]
    chosen=[]
    for predicate in (lambda x:x["formation"]==0,lambda x:x["formation"]==1,
                      lambda x:x["formation"]==1 and bool(x["wounded_rear"])):
        matches=[x for x in selected if predicate(x)]
        check(bool(matches),"native cohort lacks required pre-target profile")
        if matches[0]["case"] not in chosen:chosen.append(matches[0]["case"])
    rows_=[]
    for case in chosen:
        r=next(r for r in result["records"] if r["case"]==case)
        rows_.append({**r,"resume":r["resume"]["guarded"]})
    out.write_text(json.dumps({"native_candidates":[{"case":c,"stratum":"counterpart"} for c in chosen],"records":rows_},indent=2)+"\n")


def verify(root,out):
    inputs,probes=targeted(root/"targeted")
    pairs=[(tuple(c[:-1]),c[-1]) for c in review_inputs()]+[(c,"targeted") for c in inputs]
    records=[]; errors=[]; risks=[]; nonfatal=[]
    for c,group in pairs:
        try:
            r=compare(root/group,c,group);records.append(r)
            for candidate,refs in (("guarded",("default","spread")),("guarded3",("default","spread","guarded"))):
                actual=g.first(r,candidate)
                for mode in refs:
                    ref=g.first(r,mode)
                    if g.downs(actual)-g.downs(ref) or (ref["won"] and not actual["won"]):
                        risks.append({"case":name(c),"candidate":candidate,"baseline":mode,"new_downs":sorted(g.downs(actual)-g.downs(ref)),"win":actual["won"]})
                    delta=actual["loss_pct"]-ref["loss_pct"]
                    if delta>5.0:nonfatal.append({"case":name(c),"candidate":candidate,"baseline":mode,"delta_pp":round(delta,3)})
        except (AssertionError,FileNotFoundError,ValueError,StopIteration) as exc:
            errors.append({"case":name(c),"group":group,"reason":str(exc)})
    guards=[r for r in records if r["branch"]=="healthy_guard"]
    layout1=[r for r in guards if r["guarded"]["arm"]["formation"]==1]
    independent=[r for r in records if r["group"]=="targeted"]
    independent1=[r for r in independent if r["guarded"]["arm"]["formation"]==1]
    wounded=[r for r in records if r["wounded"]]
    metrics={k:metric(v) for k,v in (("all",records),("review",[r for r in records if r["group"]!="targeted"]),("targeted",independent),("healthy_guard",guards),("layout1_guard",layout1),("targeted_layout1",independent1),("wounded",wounded))}
    coverage=[]
    if len(independent1)<2:coverage.append("less than two independent healthy Knight + Mage layout 1 seeds")
    if not any(any(a["role"] in ("mage","ranger") and a["hp"]/a["max_hp"]<g.HEALTHY for a in r["guarded"]["preparation"][0]["initial"]) for r in independent1):coverage.append("missing naturally wounded rear in layout 1")
    if {a["role"] for r in layout1 for a in r["guarded"]["preparation"][0]["initial"] if a["role"] in ("mage","ranger")}!={"mage","ranger"}:coverage.append("missing ranged role in layout 1")
    if len(wounded)<2:coverage.append("less than two wounded seeds")
    if {int(r["case"].split("-")[-1]) for r in independent}!={6,7}:coverage.append("missing independent VI/VII")
    for subset in ("healthy_guard","layout1_guard","targeted","targeted_layout1"):
        m=metrics[subset]
        if not m["n"]:continue
        for candidate in ("guarded","guarded3"):
            if m[candidate]["mean_loss_pct"]-m["spread"]["mean_loss_pct"]>g.MAX_GUARD_LOSS_DELTA:
                risks.append({"group":subset,"candidate":candidate,"reason":"guard mean loss > spread +5pp"})
        if m["guarded3"]["mean_loss_pct"]>m["guarded"]["mean_loss_pct"]:
            risks.append({"group":subset,"candidate":"guarded3","reason":"candidate worsened mean loss versus guarded"})
    m=metrics["healthy_guard"]
    if m["n"] and m["guarded3"]["contacts"]>=m["guarded"]["contacts"]:risks.append({"group":"healthy_guard","candidate":"guarded3","reason":"no reduction in bolt contacts"})
    result={"probes":probes,"records":records,"metrics":metrics,"errors":errors,"risks":risks,"nonfatal_regressions":nonfatal,"coverage_errors":coverage,"checks":g.base.CHECKS}
    out.write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n")
    print("BATTERY69D",len(records),"matched",len(errors),"rejected",g.base.CHECKS,"checks")
    print("METRICS",json.dumps(metrics))
    for label, rr in (("REPLAY_REJECTED",errors),("GUARD_REJECTED",risks),("COVERAGE_BLOCKED",coverage),("NONFATAL_REGRESSION",nonfatal)):
        for r in rr:print(label,r)
    return int(bool(errors or risks or coverage))


if __name__=="__main__":
    if sys.argv[1]=="--select":
        selected,_=targeted(Path(sys.argv[2]))
        Path(sys.argv[3]).write_text("".join(" ".join(c)+"\n" for c in selected))
        print("SELECTED",len(selected))
        sys.exit(0)
    if sys.argv[1]=="--native-cases":
        result=json.loads(Path(sys.argv[2]).read_text())
        inputs=cases(ROOT/"inputs.txt")
        chosen=result["native_candidates"]
        check(chosen and all(x["stratum"]=="counterpart" for x in chosen),"invalid native stratum")
        Path(sys.argv[3]).write_text("".join(" ".join(next(c for c in inputs if name(c)==r["case"]))+" counterpart\n" for r in chosen))
        sys.exit(0)
    if sys.argv[1]=="--native-input":
        native_input(json.loads(Path(sys.argv[2]).read_text()),Path(sys.argv[3]))
        sys.exit(0)
    sys.exit(verify(Path(sys.argv[1]),Path(sys.argv[2])))
