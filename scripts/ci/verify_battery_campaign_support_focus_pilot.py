#!/usr/bin/env python3
"""6.9i diagnostic pilot: all seven previous controls plus candidate and real Continue.
This limited pilot can reject but cannot promote a tactic. New cohort probes
are selected blindly before any of their target fights.
"""
import hashlib
import json
import math
import statistics
import sys
from pathlib import Path

import verify_battery_campaign_finishing as f
import verify_battery_campaign_guarded as g
import verify_battery_campaign_rear_depth as d
import verify_battery_campaign_replay as replay
from verify_battery_campaign_trial import QA_ID, check, rows
from verify_battery_campaign_preparation import name

ROOT=Path("docs/qa/combat_diversity_69i")
CANDIDATE="guarded_support_finish"
MODES=(*f.MODES,"guarded_late_finish",CANDIDATE)
PILOT=(29402,29419,29706,29525,29602)


def support_guarded_receipt(path,tr,risk,target,mode=CANDIDATE,rear_hold=4,reserve=False):
    p=replay.markers(path,"BATTERY_PREP")
    journals=replay.markers(path,"BATTERY_PREP_JOURNAL")
    starts=[x for x in rows(tr,"battle_start") if not x["details"]["wave"]]
    check(len(p)==len(journals)==len(starts),"support guarded preparation count")
    if not target:
        check(not p,"unexpected no-offer support preparation")
        return []
    reserve_rows=replay.markers(path,"BATTERY_REAR_RESERVE") if reserve else []
    if reserve: check(len(reserve_rows)==len(p),"missing reserve decision")
    assault={"tactic":"assault","priority":"nearest","condition":"time","limit":4,"target":None}
    def priority_label(value):
        return {"weakest":"Меньше HP","support":"Целитель → стрелок"}.get(value,"Ближайший")
    for i,(prep_row,journal,start) in enumerate(zip(p,journals,starts,strict=True),1):
        actual=start["actual"];guard=prep_row["guarded"]
        check(prep_row["mode"]==journal["mode"]==mode and prep_row["risk"]==risk and prep_row["attempt"]==journal["attempt"]==i,"support guarded identity")
        check(prep_row["state"]==start["details"]["state"] and prep_row["plans"]==actual["plans"] and prep_row["formation"]==actual["formation"],"support actual mounted plan")
        check([{"role":x["role"],"position":x["point"]} for x in prep_row["final"]]==actual["positions"],"support coordinates not mounted")
        fields=("role","hp","max_hp","radius")
        check([{k:x[k] for k in fields} for x in prep_row["initial"]]==[{k:x[k] for k in fields} for x in prep_row["final"]],"support changed actor identity/HP")
        check([x for x in prep_row["initial"] if x["role"]=="jack"]==[x for x in prep_row["final"] if x["role"]=="jack"],"support moved autonomous Jack")
        branch,_=g.classification(prep_row["initial"])
        check(guard["branch"]==branch and guard["threshold"]==g.HEALTHY,"support wrong frozen branch")
        check(guard["source"]==actual["enemy_units"][0]["position"] and guard["lane_half"]==23.0,"support wrong source or lane")
        check(guard["front"]==("knight" if branch=="healthy_guard" else ""),"support assigned fragile guard")
        humans=[x for x in prep_row["final"] if x["role"]!="jack"]
        fragile=False
        if reserve:
            decision=reserve_rows[i-1]
            check(decision["attempt"]==i,"wrong reserve attempt")
            rears={a["role"]:a for a in prep_row["initial"] if a["role"] in ("mage","ranger")}
            check(set(rears)=={a["role"] for a in decision["actors"]} and len(rears)==len(decision["actors"]),"reserve actor set")
            for a in decision["actors"]:
                check(a["hp"]==rears[a["role"]]["hp"] and a["source_damage"]==actual["enemy_units"][0]["damage"] and a["factor"]==actual["actual_multiplier"],"reserve actual source/actor differs")
                check(math.isclose(a["hit"],a["source_damage"]*a["factor"]*a["taken"],abs_tol=1e-8) and a["fragile"]==(a["hp"]<=2*a["hit"]),"reserve invalid damage/threshold")
            fragile=any(a["fragile"] for a in decision["actors"])
            check(decision["fragile_rear"]==fragile,"reserve dispatch changed")
            prep_row["reserve"]=decision
        if branch=="solo":
            check(prep_row["initial"]==prep_row["final"],"support changed solo fallback")
        else:
            for actor in humans:g.prep.valid_placement(actor,prep_row["final"])
        if branch=="healthy_guard":
            front=next(x for x in humans if x["role"]=="knight")
            area=front["regions"][0];center_y=area[1]+area[3]/2
            check((front["point"][1]<=center_y if guard["source"][1]<=center_y else front["point"][1]>=center_y),"support guard wrong warning side")
            for actor in humans:
                if actor["role"]!="knight":
                    check(actor["point"][0]<front["point"][0] and abs(actor["point"][1]-front["point"][1])>46.0,"support rear not outside predicted lane")
                    check(math.dist(front["point"],guard["source"])<math.dist(actor["point"],guard["source"]),"support rear closer to source than guard")
        check(set(prep_row["plans"])==set(journal["history"])=={x["role"] for x in humans},"support plan/journal roles")
        for actor in humans:
            role=actor["role"]
            hold=(4 if fragile else 2 if role=="knight" else rear_hold) if branch=="healthy_guard" else 4
            second="support" if branch=="healthy_guard" and role in ("mage","ranger") and not fragile else "nearest"
            expected=[assault] if branch=="solo" else [dict(assault,tactic="defense",limit=hold,priority="nearest"),dict(assault,priority=second)]
            check(prep_row["plans"][role]==expected,"support changed more than rear second priority")
            history=journal["history"][role]
            check(history and history[0]["kind"]=="start" and history[0]["stage"]==1 and history[0]["order"]==("Натиск / Ближайший" if branch=="solo" else "Оборона / Ближайший"),"support actual first guard order")
            for event in history:
                if event["kind"]=="start" and event["stage"]==2:
                    check(branch!="solo" and event["time"]>=hold-.018 and event["order"]=="Натиск / "+priority_label(second),"support stage timing/priority label")
        prep_row["journal"]=journal["history"]
    return p


def receipt(path,tr,risk,target):
    if path.stem.endswith(("-"+CANDIDATE,"-"+CANDIDATE+"-resumed")):
        return support_guarded_receipt(path,tr,risk,target)
    if path.stem.endswith(("-guarded_late_finish","-guarded_late_finish-resumed")):
        return g.guarded_receipt(path,tr,risk,target,"guarded_late_finish",4,2,"nearest","weakest")
    return f.receipt(path,tr,risk,target)


def verify_case(root,c, *, candidate=CANDIDATE, modes=MODES, receipt_fn=receipt, comparator=d.CANDIDATE, rear_hold=4, rear_shift=0):
    r=replay.compare(root,"holdout",c,(*modes,candidate+"-resumed"),receipt_fn)
    a,b=(r[m]["arm"] for m in (candidate,candidate+"-resumed"))
    prev,new=r[comparator]["preparation"][0],r[candidate]["preparation"][0]
    branch,wounded=g.classification(new["initial"])
    expected_final=json.loads(json.dumps(prev["final"]))
    if rear_shift and branch=="healthy_guard":
        for actor in expected_final:
            if actor["role"] in ("mage","ranger"):
                actor["point"][0]+=rear_shift
    check(new["initial"]==prev["initial"] and new["final"]==expected_final,"changed deployment or mounted actor")
    expected=json.loads(json.dumps(prev["plans"]))
    if branch=="healthy_guard":
        for role,orders in expected.items():
            if role in ("mage","ranger"):
                if comparator == CANDIDATE:
                    orders[0]["limit"] = rear_hold
                else:
                    orders[1]["priority"] = "support"
    check(new["plans"]==expected,"changed more than frozen single-axis rear tactic" if comparator == CANDIDATE else "changed more than ranged second assault")
    expected_positions=json.loads(json.dumps(r[comparator]["arm"]["positions"]))
    if rear_shift and branch=="healthy_guard":
        for actor in expected_positions:
            if actor["role"] in ("mage","ranger"):
                actor["position"][0]+=rear_shift
    check(a["positions"]==expected_positions,"changed mounted positions")
    check(all(a[k]==b[k] for k in ("positions","plans","attempts","checkpoint","end","last_deals")),"resumed candidate changed")
    check(r[candidate]["preparation"]==r[candidate+"-resumed"]["preparation"],"resumed actual plan journal differs")
    if branch!="healthy_guard":
        check(all(a[k]==r[comparator]["arm"][k] for k in ("positions","plans","attempts","checkpoint","end","last_deals")),"changed fallback")
    base=root/"routes"/"holdout"
    paths={m:base/(name(c)+"-"+m+".log") for m in (*modes,candidate+"-resumed")}
    for path in paths.values():
        check(replay.markers(path,"BATTERY_COUNTERPART")==[{"enabled":True,"role":c[0],"seed":int(c[1])}],"wrong prefix policy")
        trial=replay.markers(path,"BATTERY_TRIAL")
        win=[x for x in trial if x["kind"]=="battle_result" and x["details"]["won"]]
        if win:
            phase=win[-1]["save"]["phase"]
            check(phase in ("major_upgrade","normal_loot"),"new canonical victory phase missing")
            check(all(x["save"]["phase"]==phase for x in trial if x["kind"] in ("resume_leave","resume_return")),"new phase changed on Continue")
    ra,rb=(replay.markers(paths[m],"BATTERY_RNG_RECEIPT") for m in (candidate,candidate+"-resumed"))
    check(ra and ra==rb,"candidate Continue RNG mismatch")
    rr=replay.markers(paths[candidate+"-resumed"],"BATTERY_TABLE_RESUME")
    check(not replay.markers(paths[candidate],"BATTERY_TABLE_RESUME") and [x["phase"] for x in rr]==["leave","return"] and rr[0]["receipt"]==rr[1]["receipt"],"candidate Table Continue not exact")
    observed_modes=tuple(m for m in dict.fromkeys((d.CANDIDATE,f.CANDIDATE,"guarded_late_finish",CANDIDATE,"guarded_early_support",candidate)) if m in modes)
    outgoing={m:f.attacks(paths[m],r,m,rear_hold if m==candidate else 2 if m=="guarded_early_support" else 4) for m in observed_modes}
    check(outgoing[candidate]==replay.markers(paths[candidate+"-resumed"],"BATTERY_FINISH_ATTACKS"),"resumed observed attack ledger differs")
    # Actual ordinary and bolt accounting, not a model. Every received hit
    # is classified; damage and observed killed actors remain authoritative.
    pressure={}
    for mode in observed_modes:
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
    # Enemy attack and damage timestamps are QA-only observations from the actual BattleUnit signals.
    # Reconcile every positive ordinary hit with the legacy pressure ledger.
    attack_timing={}
    for mode in observed_modes:
        events=replay.markers(paths[mode],"BATTERY_ENEMY_ATTACKS")
        pressure_rows=replay.markers(paths[mode],"BATTERY_FRONT_PRESSURE")
        attempts=r[mode]["arm"]["attempts"]
        check(len(events)==len(pressure_rows)==len(attempts),"missing enemy attack timing ledger")
        summaries=[]
        for idx,(event,pressure_row,attempt) in enumerate(zip(events,pressure_rows,attempts,strict=True),1):
            check(event["attempt"]==idx and event["mode"]==mode,"enemy attack telemetry identity")
            attacks=event["attacks"];damage=event["damage"]
            check(all(x.get("encounter")==QA_ID and x.get("court")=={"present":False}
                      and x.get("thread")=={"present":False} for x in attacks),
                  "enemy attack fixture/controller mismatch")
            attack_times=[float(x["time"]) for x in attacks]
            damage_times=[float(x["time"]) for x in damage]
            check(attack_times==sorted(attack_times) and damage_times==sorted(damage_times),"enemy attack times are not monotonic")
            check(all(0.0<=t<=float(attempt["seconds"])+0.02 for t in attack_times+damage_times),"enemy attack timestamp outside actual battle")
            expected=sorted((x["attacker"],x["role"],round(float(x["loss"]),6)) for x in pressure_row["ordinary"])
            actual=sorted((x["attacker"],x["target"],round(float(x["loss"]),6)) for x in damage)
            check(actual==expected,"timed enemy damage does not reconcile to ordinary pressure")
            for hit in damage:
                check(any(x["attacker"]==hit["attacker"] and abs(float(x["time"])-float(hit["time"]))<=0.001 for x in attacks),
                      "ordinary damage has no same-frame enemy attack")
            summaries.append({"attempt":idx,"attacks":len(attacks),"damage_events":len(damage),
                "first_attack":min(attack_times) if attack_times else None,
                "last_attack":max(attack_times) if attack_times else None})
        attack_timing[mode]={"events":events,"summary":summaries}
    resumed_events=replay.markers(paths[candidate+"-resumed"],"BATTERY_ENEMY_ATTACKS")
    check(attack_timing[candidate]["events"]==resumed_events,"resumed candidate enemy attack timeline changed")
    return dict(r,branch=branch,wounded=wounded,outgoing=outgoing,pressure=pressure,attack_timing=attack_timing,rng_receipts=len(ra),
                rng_sha256=hashlib.sha256(json.dumps(ra,sort_keys=True).encode()).hexdigest())


def frozen_holdout(directory):
    selected=[tuple(l.split()) for l in (ROOT/"selected_inputs.txt").read_text().splitlines() if l.strip()]
    expected=[tuple(l.split()) for l in Path("docs/qa/combat_diversity_69h/selected_inputs.txt").read_text().splitlines() if l.strip()]
    check(selected==expected,"altered frozen independent holdout selection")
    evidence=[]
    for c in selected:
        path=directory/"probes"/"holdout"/(name(c)+".log")
        p,_=replay.probe(path)
        check((p["role"],str(p["seed"]),p["policy"],p["boss_plan"],str(p["slot"]))==c and not p["risk"],"frozen holdout input mismatch")
        check(not rows(replay.markers(path,"BATTERY_TRIAL"),"battle_start"),"frozen holdout was selected using target fight")
        check(p["status"]=="eligible","frozen holdout is no longer eligible")
        detail=p["details"];actors=detail.get("actors",[])
        check(detail.get("target") and actors,"frozen holdout lacks natural mounted party")
        humans=[a for a in actors if a["role"]!="jack"]
        check(set(a["role"] for a in humans)==set(detail["state"]["hp"]) and all(a["hp"]==detail["state"]["hp"][a["role"]] for a in humans),"frozen holdout HP not carried")
        branch,wounded=g.classification(actors)
        check(branch=="healthy_guard" or wounded,"frozen holdout no longer qualifies")
        wounded_rear=[a["role"] for a in humans if a["role"] in ("mage","ranger") and a["hp"]/a["max_hp"]<g.HEALTHY]
        evidence.append({"case":name(c),"status":p["status"],"target":detail.get("target"),"formation":detail.get("formation"),
            "branch":branch,"wounded":wounded,"wounded_rear":wounded_rear,"actors":actors,"selected":True,
            "sha256":hashlib.sha256(path.read_bytes()).hexdigest()})
    return selected,evidence


def exit_hygiene(root):
    # Older route readers permit the legacy resource-exit line only so the
    # tactical ledgers remain analyzable. Never mistake that for engine hygiene.
    findings=[]
    for path in sorted(root.rglob("*.log")):
        if not ({"routes","probes"} & set(path.relative_to(root).parts)):
            continue
        lines=[line for line in path.read_text().splitlines()
               if "ObjectDB instances were leaked at exit" in line
               or "resources still in use at exit" in line]
        if lines:
            findings.append({"path":str(path.relative_to(root)),"lines":lines,
                             "sha256":hashlib.sha256(path.read_bytes()).hexdigest()})
    return {"status":"BLOCKED" if findings else "PASS","findings":findings}


def verify(root,out):
    inputs=[tuple(l.split()) for l in (ROOT/"pilot_inputs.txt").read_text().splitlines()]
    check(tuple(int(c[1]) for c in inputs)==PILOT,"altered frozen diagnostic pilot")
    records=[];errors=[];risks=[];nonfatal=[]
    for c in inputs:
        try:
            r=verify_case(root/"pilot",c[:-1])
            records.append(r)
            actual=g.first(r,CANDIDATE)
            for mode in MODES:
                if mode == CANDIDATE:
                    continue
                ref=g.first(r,mode)
                if g.downs(actual)-g.downs(ref) or (ref["won"] and not actual["won"]):
                    risks.append({"case":r["case"],"baseline":mode,"new_downs":sorted(g.downs(actual)-g.downs(ref)),"win":actual["won"]})
                delta=actual["loss_pct"]-ref["loss_pct"]
                if delta>5:nonfatal.append({"case":r["case"],"baseline":mode,"delta_pp":round(delta,3)})
        except (AssertionError,FileNotFoundError,ValueError,KeyError,StopIteration) as exc:
            errors.append({"case":name(c[:-1]),"reason":str(exc)})
    selection=[];probes=[]
    try:
        selection,probes=frozen_holdout(root/"independent")
    except (AssertionError,FileNotFoundError,ValueError,KeyError,StopIteration) as exc:
        errors.append({"case":"frozen_independent_holdout","reason":str(exc)})
    metrics=f.metric(records)
    if records:
        for mode in ("guarded_late_finish",CANDIDATE):
            a=[g.first(r,mode) for r in records]
            metrics[mode]={"wins":sum(t["won"] for t in a),"downs":sum(len(g.downs(t)) for t in a),
                           "mean_loss_pct":round(statistics.mean(t["loss_pct"] for t in a),3),"contacts":sum(t["bolt"]["contacts"] for t in a)}
    verdict="REJECTED" if risks else "INCOMPLETE"
    hygiene=exit_hygiene(root)
    result={"verdict":verdict,"scope":"diagnostic pilot only; full 66 + fresh held selection required, never auto-promote",
            "records":records,"errors":errors,"risks":risks,"nonfatal_regressions":nonfatal,"metrics":metrics,
            "blind_probes":probes,"blind_selected":selection,"checks":g.base.CHECKS,
            "engine_exit_hygiene":hygiene}
    out.write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n")
    print("BATTERY69I_PILOT",verdict,len(records),"matched",len(errors),"replay rejects",g.base.CHECKS,"checks")
    print("METRICS",json.dumps(metrics))
    for row in risks:print("GUARD_REJECTED",row)
    for row in errors:print("REPLAY_REJECTED",row)
    print("FROZEN_INDEPENDENT",len(selection),"validated from prior 60-profile selection")
    print("ENGINE_EXIT_HYGIENE",hygiene["status"],len(hygiene["findings"]),"affected logs")
    # Promotion is impossible on this subset even if no individual rejects.
    return 1


if __name__=="__main__":
    sys.exit(verify(Path(sys.argv[1]),Path(sys.argv[2])))
