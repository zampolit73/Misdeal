#!/usr/bin/env python3
"""6.9c: predeclared coverage expansion; preserve 6.9b exact/casualty gates."""
import hashlib
import json
import statistics
import struct
import sys
from pathlib import Path

import verify_battery_campaign_guarded as g
import verify_battery_campaign_replay as replay
from verify_battery_campaign_trial import check, rows, read
from verify_battery_campaign_preparation import cases, name

ROOT=Path("docs/qa/combat_diversity_69c")
MODES=g.MODES
STRATA=("natural","counterpart")

def expected(stratum):
    if stratum=="natural":
        return [(role,str(29201+12*j+i),("recruit","baseline","recruit","baseline")[i%4],"assault",str((6,6,7,7)[i%4]))
                for j,role in enumerate(("knight","ranger","mage")) for i in range(12)]
    return [(role,str(29301+12*j+i),"recruit","assault",str(6+i%2))
            for j,role in enumerate(("knight","mage")) for i in range(12)]

def cohort(root,stratum):
    inputs=cases(ROOT/(stratum+"_inputs.txt"))
    check(inputs==expected(stratum),"altered frozen "+stratum+" input")
    selected=[];evidence=[]
    for c in inputs:
        p=root/"probes"/"holdout"/(name(c)+".log")
        record,_=replay.probe(p);d=record["details"]
        check((record["role"],str(record["seed"]),record["policy"],record["boss_plan"],str(record["slot"]))==c and not record["risk"],"probe input mismatch")
        check(not rows(replay.markers(p,"BATTERY_TRIAL"),"battle_start"),"selected using target outcome")
        check(record["status"] in ("eligible","no_offer","ended_before_target"),"invalid natural status")
        if stratum=="counterpart":
            check(replay.markers(p,"BATTERY_COUNTERPART")==[{"enabled":True,"role":c[0],"seed":int(c[1])}],"missing counterpart policy receipt")
        actors=d.get("actors",[]);layout=None;branch="none";wounded=False;rear=[]
        if record["status"]=="eligible":
            check(actors and d["target"],"missing mounted probe")
            humans=[a for a in actors if a["role"]!="jack"]
            check(set(a["role"] for a in humans)==set(d["state"]["hp"]) and all(a["hp"]==d["state"]["hp"][a["role"]] for a in humans),"natural carried HP mismatch")
            branch,wounded=g.classification(actors);layout=d["formation"]
            check(layout in (0,1),"unknown layout")
            rear=[a["role"] for a in humans if a["role"] in ("mage","ranger") and a["hp"]/a["max_hp"]<g.HEALTHY]
            if (stratum=="natural" and (branch=="healthy_guard" or wounded)) or (stratum=="counterpart" and branch=="healthy_guard" and "mage" in d["state"]["hp"]):
                selected.append(c)
        evidence.append({"case":name(c),"stratum":stratum,"status":record["status"],"formation":layout,"target":d.get("target"),"branch":branch,"wounded":wounded,"wounded_rear":rear,"actors":actors,"selected":c in selected,"sha256":hashlib.sha256(p.read_bytes()).hexdigest()})
    return selected,evidence

def root_for(root,stratum):
    return root if stratum=="natural" else root/"counterpart"

def choose_native(probes):
    # Only pre-target coverage, never target results. One first case for each
    # role/layout and wounded rear in layout 1; deduplicate selected seeds.
    eligible=[r for r in probes if r["selected"] and r["branch"]=="healthy_guard"]
    chosen=[]
    for layout,role in ((0,"ranger"),(0,"mage"),(1,"ranger"),(1,"mage")):
        matches=[r for r in eligible if r["formation"]==layout and any(a["role"]==role for a in r["actors"])]
        if matches and matches[0] not in chosen:chosen.append(matches[0])
    matches=[r for r in eligible if r["formation"]==1 and r["wounded_rear"]]
    if matches and matches[0] not in chosen:chosen.append(matches[0])
    return chosen

def compare_one(root,stratum,c):
    r=replay.compare(root,"holdout",c,MODES,g.guarded_receipt)
    check(r["target"],"selected campaign did not mount")
    r["stratum"]=stratum
    r["branch"],r["wounded"]=g.classification(r["guarded"]["preparation"][0]["initial"])
    guard=r["guarded"]["arm"]
    if r["branch"] in ("solo","spacing"):
        ref=r["default" if r["branch"]=="solo" else "spread"]["arm"]
        check(all(ref[k]==guard[k] for k in ("positions","plans","attempts","checkpoint")),"fallback changed baseline")
    resumed=replay.compare(root,"holdout",c,("guarded","guarded-resumed"),g.guarded_receipt)
    a,b=(resumed[m]["arm"] for m in ("guarded","guarded-resumed"))
    check(all(a[k]==b[k] for k in ("positions","plans","attempts","checkpoint","end","last_deals")),"resumed campaign changed")
    paths=[root/"routes"/"holdout"/(name(c)+"-"+m+".log") for m in ("guarded","guarded-resumed")]
    ra,rb=[replay.markers(p,"BATTERY_RNG_RECEIPT") for p in paths]
    check(ra and ra==rb,"resumed gameplay RNG states differ")
    rr=replay.markers(paths[1],"BATTERY_TABLE_RESUME")
    check(not replay.markers(paths[0],"BATTERY_TABLE_RESUME") and [x["phase"] for x in rr]==["leave","return"] and rr[0]["receipt"]==rr[1]["receipt"],"real Table Continue differs")
    if stratum=="counterpart":
        for m in (*MODES,"guarded-resumed"):
            p=root/"routes"/"holdout"/(name(c)+"-"+m+".log")
            check(replay.markers(p,"BATTERY_COUNTERPART")==[{"enabled":True,"role":c[0],"seed":int(c[1])}],"counterpart terminal missing policy")
    mount=replay.markers(paths[0],"BATTERY_REPLAY_PRE")[0]["receipt"]
    r["mount_checkpoint_sha256"]=hashlib.sha256(json.dumps(mount,sort_keys=True).encode()).hexdigest()
    r["resume"]={"log_sha256":b["log_sha256"],"rng_receipts":len(ra),"rng_sha256":hashlib.sha256(json.dumps(ra,sort_keys=True).encode()).hexdigest()}
    return r

def metric(records):
    out={"n":len(records)}
    for m in MODES:
        a=[g.first(r,m) for r in records]
        if a:out[m]={"wins":sum(r["won"] for r in a),"downs":sum(len(g.downs(r)) for r in a),"mean_loss_pct":round(statistics.mean(r["loss_pct"] for r in a),3),"contacts":sum(r["bolt"]["contacts"] for r in a)}
    return out

def verify(root,out):
    selected=[];probes=[]
    for s in STRATA:
        cc,ee=cohort(root_for(root,s),s);selected.extend((s,c) for c in cc);probes.extend(ee)
    records=[];errors=[];risks=[];nonfatal=[]
    for s,c in selected:
        try:
            r=compare_one(root_for(root,s),s,c);records.append(r)
            actual=g.first(r,"guarded")
            for mode in ("default","spread"):
                ref=g.first(r,mode)
                if g.downs(actual)-g.downs(ref) or (ref["won"] and not actual["won"]):
                    risks.append({"case":name(c),"baseline":mode,"new_downs":sorted(g.downs(actual)-g.downs(ref)),"win":actual["won"]})
                delta=actual["loss_pct"]-ref["loss_pct"]
                if delta>5.0:nonfatal.append({"case":name(c),"baseline":mode,"delta_pp":round(delta,3),"branch":r["branch"]})
        except (AssertionError,FileNotFoundError,ValueError,StopIteration) as exc:
            errors.append({"case":name(c),"stratum":s,"reason":str(exc)})
    guards=[r for r in records if r["branch"]=="healthy_guard"]
    layout1=[r for r in guards if r["guarded"]["arm"]["formation"]==1]
    wounded=[r for r in records if r["wounded"]]
    metrics={k:metric(v) for k,v in (("all",records),("healthy_guard",guards),("layout1_guard",layout1),("wounded",wounded))}
    coverage=[]
    if len({r["case"].split("-")[1] for r in layout1})<2:coverage.append("less than two independent layout 1 guard seeds")
    if {a["role"] for r in layout1 for a in r["guarded"]["preparation"][0]["initial"] if a["role"] in ("mage","ranger")}!={"mage","ranger"}:coverage.append("layout 1 missing ranged role")
    if not any(any(a["role"] in ("ranger","mage") and a["hp"]/a["max_hp"]<g.HEALTHY for a in r["guarded"]["preparation"][0]["initial"]) for r in layout1):coverage.append("layout 1 missing wounded rear")
    if len({r["case"].split("-")[1] for r in wounded})<2:coverage.append("less than two distinct wounded seeds")
    if {int(r["case"].split("-")[-1]) for r in records}!={6,7}:coverage.append("missing VI/VII coverage")
    for subset in ("healthy_guard","layout1_guard"):
        m=metrics[subset]
        if m["n"] and m["guarded"]["mean_loss_pct"]-m["spread"]["mean_loss_pct"]>g.MAX_GUARD_LOSS_DELTA:risks.append({"group":subset,"reason":"guard mean loss > spread +5pp"})
    result={"probes":probes,"selected":[{"stratum":s,"case":name(c)} for s,c in selected],"records":records,"metrics":metrics,"errors":errors,"risks":risks,"nonfatal_regressions":nonfatal,"coverage_errors":coverage,"checks":g.base.CHECKS,"native_candidates":[{"case":r["case"],"stratum":r["stratum"]} for r in choose_native(probes)]}
    out.write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n")
    print("BATTERY69C",len(records),"matched",len(errors),"rejected",g.base.CHECKS,"checks")
    print("METRICS",json.dumps(metrics))
    for x in errors:print("REPLAY_REJECTED",x)
    for x in risks:print("GUARD_REJECTED",x)
    for x in coverage:print("COVERAGE_BLOCKED",x)
    for x in nonfatal:print("NONFATAL_REGRESSION",x)
    return 1 if errors or risks or coverage else 0

def native(root,results,out):
    evidence=[];errors=[]
    for r in results["native_candidates"]:
        try:
            p=root/r["case"]
            log=p/"native.log"
            ctrl,tr,digest=read(log)
            info=replay.markers(log,"BATTERY_NATIVE")
            summaries=rows(info,"summary")
            check(len(summaries)==1 and summaries[0]["renderer"]!="headless","not native renderer")
            expected_names=["01_preparation","02_warning","03_discharge","04_result","05_reward","06_table_after"]
            check([f["name"] for f in rows(info,"capture")]==expected_names,"missing native stages")
            check(len(rows(info,"preparation_input"))==1 and rows(info,"preparation_input")[0]["drag"],"missing native plan/drag")
            buttons=rows(info,"button")
            pointer=replay.markers(log,"BATTERY_NATIVE_POINTER")
            check([x["action"] for x in pointer]==[x["action"] for x in buttons],"missing physical pointer/button correspondence")
            check(all(sum((p-a)**2 for p,a in zip(x["point"],x["actual"],strict=True))<=1.0 for x in pointer),"native pointer not at button")
            actions={x["action"] for x in buttons}
            check({"table_resume_click","battle_start","battle_continue","resume_click","reward"}<=actions,"missing actual input actions")
            r0=next(r0 for r0 in results["records"] if r0["case"]==r["case"])
            ps=g.guarded_receipt(log,tr,False,r0["target"])
            mount=replay.markers(log,"BATTERY_REPLAY_PRE")[0]["receipt"]
            check(hashlib.sha256(json.dumps(mount,sort_keys=True).encode()).hexdigest()==r0["mount_checkpoint_sha256"],"native full mounted checkpoint differs")
            rng=replay.markers(log,"BATTERY_RNG_RECEIPT")
            check(len(rng)==r0["resume"]["rng_receipts"] and hashlib.sha256(json.dumps(rng,sort_keys=True).encode()).hexdigest()==r0["resume"]["rng_sha256"],"native full gameplay RNG trajectory differs")
            rr=replay.markers(log,"BATTERY_TABLE_RESUME")
            check([x["phase"] for x in rr]==["leave","return"] and rr[0]["receipt"]==rr[1]["receipt"],"native Table checkpoint")
            arm=g.base.route(ctrl,tr,digest,"battery135",r0["target"],int(r["case"].split("-")[-1]),lane_bounds=(90,279,1080,163))
            baseline=r0["guarded"]["arm"]
            captures={f["name"]:f["fields"] for f in rows(info,"capture")}
            cycle=baseline["attempts"][0]["bolt"]["cycles"][0]
            check(captures["02_warning"]["lock"]==captures["03_discharge"]["lock"]==cycle["lock"] and captures["02_warning"]["phase"]==1 and captures["03_discharge"]["phase"]==2,"native visual phase or lock differs")
            check(captures["01_preparation"]["actors"]==ps[0]["final"] and captures["01_preparation"]["formation"]==baseline["formation"],"native captured preparation differs")
            check(captures["04_result"]["won"] and captures["05_reward"]["card"]==r0["target"] and captures["06_table_after"]["slot"]==int(r["case"].split("-")[-1]),"native result or reward capture differs")
            check(all(arm[k]==baseline[k] for k in ("formation","pre","actors","positions","plans","attempts","checkpoint","end","last_deals")),"native/headless mounted or terminal result differs")
            frames=[]
            for n in expected_names:
                data=(p/(n+".png")).read_bytes()
                check(data[:8]==b"\x89PNG\r\n\x1a\n" and struct.unpack(">II",data[16:24])==(1280,720),"bad native PNG")
                frames.append({"name":n,"sha256":hashlib.sha256(data).hexdigest()})
            check(len({f["sha256"] for f in frames})==len(frames),"duplicate native frames")
            evidence.append({"case":r["case"],"log_sha256":digest,"checks":summaries[0]["checks"],"frames":frames})
        except (AssertionError,FileNotFoundError,ValueError,StopIteration) as exc:errors.append({"case":r["case"],"reason":str(exc)})
    out.write_text(json.dumps({"evidence":evidence,"errors":errors},indent=2)+"\n")
    print("BATTERY69C_NATIVE",len(evidence),"matched",len(errors),"rejected")
    for e in errors:print("NATIVE_REJECTED",e)
    return 1 if errors or not evidence else 0

if __name__=="__main__":
    if sys.argv[1]=="--select":
        root=Path(sys.argv[2]);out=Path(sys.argv[3]);stratum=sys.argv[4]
        sel,_=cohort(root,stratum)
        out.write_text("".join(" ".join(c)+"\n" for c in sel));print("SELECTED",stratum,len(sel))
        sys.exit(0)
    if sys.argv[1]=="--native-cases":
        result=json.loads(Path(sys.argv[2]).read_text());out=Path(sys.argv[3])
        out.write_text("".join(" ".join(next(c for c in expected(r["stratum"]) if name(c)==r["case"]))+" "+r["stratum"]+"\n" for r in result["native_candidates"]))
        sys.exit(0)
    if sys.argv[1]=="--native":
        sys.exit(native(Path(sys.argv[2]),json.loads(Path(sys.argv[3]).read_text()),Path(sys.argv[4])))
    sys.exit(verify(Path(sys.argv[1]),Path(sys.argv[2])))
