#!/usr/bin/env python3
"""6.9: independent exact replay and role-aware prep gates. Never overwrite 6.8."""
import hashlib
import json
import math
import statistics
import sys
from pathlib import Path

import verify_battery_campaign_trial as base
import verify_battery_campaign_preparation as prep
from verify_battery_campaign_trial import check, rows, one, prefix, route, read

MODES = ("default", "spread", "quick", "screen")
DIAGNOSTIC = (("knight", "29010", "baseline", "assault", "7"),
              ("knight", "29016", "baseline", "assault", "7"))


def markers(p, kind):
    return prep.parse_markers(p, kind + " ")


def probe(p):
    log = p.read_text()
    check("SCRIPT ERROR" not in log and "Parse Error" not in log and not [
        x for x in log.splitlines() if x.startswith("ERROR:") and "resources still in use at exit" not in x], f"{p}: runtime error")
    result = markers(p, "BATTERY_PROBE")
    check(len(result) == 1, f"{p}: no unique probe")
    return result[0], markers(p, "CONTROL")


def gameplay_trace(p):
    return [r for r in markers(p, "ACT1_RNG") if r["state"] != "global" and r["domain"] != "cosmetic"]


def replay_pair(dir_, c):
    a, b = (dir_ / f"{c[1]}-{m}.log" for m in ("uninterrupted", "resumed"))
    pa, ca = probe(a)
    pb, cb = probe(b)
    check(pa == pb, f"{c[1]}: full mounted probe/checkpoint differs")
    check(prefix(ca, int(c[-1])) == prefix(cb, int(c[-1])), "pre-slot actions differ")
    ta, tb = gameplay_trace(a), gameplay_trace(b)
    check(ta and ta == tb, "gameplay draw/site/state differs")
    resume = markers(b, "BATTERY_TABLE_RESUME")
    check([r["phase"] for r in resume] == ["leave", "return"] and resume[0]["receipt"] == resume[1]["receipt"], "actual Main Continue differs")
    check(not markers(a, "BATTERY_TABLE_RESUME"), "uninterrupted arm resumed")
    return {"case": prep.name(c), "draws": len(ta), "target": pa["details"].get("target"),
            "actors": pa["details"].get("actors"), "rng": pa["details"]["checkpoint"]["rng"],
            "checkpoint_sha256": hashlib.sha256(json.dumps(pa["details"]["checkpoint"], sort_keys=True).encode()).hexdigest(),
            "log_sha256": [hashlib.sha256(x.read_bytes()).hexdigest() for x in (a,b)]}


def screen_receipt(p, tr, risk, target):
    prepared = markers(p, "BATTERY_PREP")
    journal = markers(p, "BATTERY_PREP_JOURNAL")
    starts = [r for r in rows(tr, "battle_start") if not r["details"]["wave"]]
    check(len(prepared) == len(journal) == len(starts), "screen receipt/attempt count")
    if not target:
        check(not prepared, "no-offer screen mounted")
        return []
    assault = {"tactic":"assault","priority":"nearest","condition":"time","limit":4,"target":None}
    defense = dict(assault, tactic="defense")
    for idx, (p_, j, s) in enumerate(zip(prepared, journal, starts, strict=True), 1):
        a = s["actual"]
        check(p_["mode"] == j["mode"] == "screen" and p_["risk"] == risk and p_["attempt"] == j["attempt"] == idx, "screen mode/attempt")
        check(p_["state"] == s["details"]["state"] and p_["plans"] == a["plans"] and p_["formation"] == a["formation"], "screen mounted state/plan")
        check([{"role":x["role"],"position":x["point"]} for x in p_["final"]] == a["positions"], "screen points not actually mounted")
        check([{k:x[k] for k in ("role","hp","max_hp","radius")} for x in p_["initial"]] == [{k:x[k] for k in ("role","hp","max_hp","radius")} for x in p_["final"]], "changed actor/HP")
        check([x for x in p_["initial"] if x["role"]=="jack"] == [x for x in p_["final"] if x["role"]=="jack"], "moved autonomous Jack")
        humans = [x for x in p_["final"] if x["role"]!="jack"]
        screen = p_["screen"]
        check(screen["source"] == a["enemy_units"][0]["position"] and screen["lane_half"] == 23.0, "screen did not use actual source/lane")
        front = ""
        if len(humans)>1:
            front = sorted(humans,key=lambda x:(not(x["role"]=="knight" and x["hp"]/x["max_hp"]>=0.5),-x["hp"],x["role"]))[0]["role"]
            f = next(x for x in humans if x["role"]==front)
            for x in humans:
                prep.valid_placement(x,p_["final"])
                if x["role"]!=front:
                    check(f["point"][0]>x["point"][0] and abs(f["point"][1]-x["point"][1])>46.0, "fragile role not rear/outside predicted lane")
        else:
            check(p_["initial"] == p_["final"], "solo screen altered solo deployment")
        check(front == screen["front"], "wrong health/role-based screen")
        check(set(p_["plans"]) == set(j["history"]) == {x["role"] for x in humans}, "plan/journal identity")
        for x in humans:
            role = x["role"]
            expected = [defense,assault] if front and role!=front else [assault]
            check(p_["plans"][role] == expected, "wrong role-aware orders")
            h=j["history"][role]
            check(h and h[0]["kind"]=="start" and h[0]["stage"]==1 and h[0]["order"]==("Оборона / Ближайший" if expected[0]==defense else "Натиск / Ближайший"), "actual role order")
            for event in h:
                if event["kind"]=="start" and event["stage"]==2:
                    check(len(expected)==2 and event["time"]>=4-0.018 and event["order"]=="Натиск / Ближайший", "role order timing")
        p_["journal"]=j["history"]
    return prepared


def compare(root, category, c, modes=MODES, extra_receipt=None):
    slot=int(c[-1])
    risk=category not in ("primary","holdout")
    probe_category="holdout" if category=="holdout" else ("wounded" if risk else "primary")
    pp=root/"probes"/probe_category/(prep.name(c)+".log")
    p, pc=probe(pp)
    check(p["risk"]==risk and p["slot"]==slot and p["seed"]==int(c[1]) and p["role"]==c[0] and p["policy"]==c[2] and p["boss_plan"]==c[3], "probe identity")
    result={}
    target=p["details"].get("target","")
    first_receipts=[]
    for m in modes:
        path=root/"routes"/category/(prep.name(c)+"-"+m+".log")
        ctrl,tr,digest=read(path)
        check(all((r["role"],r["seed"],r["policy"],r["boss_plan"])==(c[0],int(c[1]),c[2],c[3]) for r in ctrl), "route identity")
        check(all(r["mode"]=="battery135" and r["slot"]==slot for r in tr),"wrong slot/factor")
        if risk: prep.risk_evidence(ctrl,slot)
        check(prefix(ctrl,slot)==prefix(pc,slot),f"{category} {prep.name(c)} {m}: prior action mismatch")
        d=rows(tr,"deal")
        check(len(d)<=1 and (d[0]["target"] if d else "")==target, "actual target differs from natural probe")
        arm=route(ctrl,tr,digest,"battery135",target,slot,lane_bounds=(90,279,1080,163))
        ps=extra_receipt(path,tr,risk,target) if m in ("guarded","guarded-resumed","guarded3","guarded3-resumed","guarded_front4","guarded_front4-resumed","guarded_depth40","guarded_depth40-resumed","guarded_finish","guarded_finish-resumed","guarded_late_finish","guarded_late_finish-resumed","guarded_support_finish","guarded_support_finish-resumed","guarded_early_support","guarded_early_support-resumed","guarded_level_support","guarded_level_support-resumed","guarded_reserve_support","guarded_reserve_support-resumed") and extra_receipt else (screen_receipt(path,tr,risk,target) if m=="screen" else prep.preparation_receipt(path,tr,m,risk,target))
        rs=markers(path,"BATTERY_REPLAY_PRE")
        check(len(rs)==len(ps), "full checkpoint count")
        if target:
            check(rs and rs[0]["receipt"]==p["details"]["checkpoint"],f"{category} {prep.name(c)} {m}: full mounted state/RNG differs")
            check(p["details"]["state"]==arm["pre"] and p["details"]["formation"]==arm["formation"] and p["details"]["actors"]==ps[0]["initial"],"actor/formation/build receipt mismatch")
            check(d and d[0]["details"]["chosen"]==target and target in d[0]["details"]["offered"],"actual eligible offer")
            draw=markers(path,"BATTERY_RNG_RECEIPT")
            before=[]
            for r in draw:
                before.append(r)
                if r["kind"]=="deal" and r["slot"]==slot-1:break
            first_receipts.append((d[0]["details"], d[0]["save"],arm["actors"],arm["enemies"],before))
        else:
            first_receipts.append((prefix(ctrl,slot+1),d))
        result[m]={"arm":arm,"preparation":ps}
    check(all(x==first_receipts[0] for x in first_receipts),"paired target offer/actors/draw states differ")
    return {"case":prep.name(c),"category":category,"target":target,"probe_sha256":hashlib.sha256(pp.read_bytes()).hexdigest(),**result}


def metrics(matches):
    eligible=[r for r in matches if r["target"]]
    out={}
    for mode in MODES:
        a=[r[mode]["arm"]["attempts"][0] for r in eligible]
        if a:
            out[mode]={"wins":sum(x["won"] for x in a),"mean_loss_pct":round(statistics.mean(x["loss_pct"] for x in a),3),"downs":sum(x["human_downs"] for x in a),
                       "contacts":sum(x["bolt"]["contacts"] for x in a),"fragile_downs":sum(u["hp"]<=0 for x in a for u in x["actors"] if u["role"] in ("mage","ranger"))}
    return out


def main():
    root=Path(sys.argv[1])
    out=Path(sys.argv[2])
    replays=[replay_pair(root/"new",c) for c in DIAGNOSTIC]
    wounded,_=prep.probes(root/"probes"/"wounded")
    primary=prep.cases(Path("docs/qa/combat_diversity_68/cases.txt"))
    records=[]
    errors=[]
    for category, inputs in (("primary",primary),("wounded",wounded),("diagnostic",DIAGNOSTIC)):
        for c in inputs:
            try:
                records.append(compare(root,category,c))
            except (AssertionError, FileNotFoundError,StopIteration,ValueError) as exc:
                errors.append({"category":category,"case":prep.name(c),"reason":str(exc)})
    risks=[]
    for r in records:
        if not r["target"]:continue
        a=r["default"]["arm"]["attempts"][0]
        b=r["screen"]["arm"]["attempts"][0]
        d={u["role"] for u in a["actors"] if u["role"] in a["start_hp"] and u["hp"]<=0}
        s={u["role"] for u in b["actors"] if u["role"] in b["start_hp"] and u["hp"]<=0}
        if s-d or (a["won"] and not b["won"]):
            risks.append({"category":r["category"],"case":r["case"],"new_downs":sorted(s-d),"default_win":a["won"],"screen_win":b["won"]})
    result={"replays":replays,"wounded_cases":[prep.name(c) for c in wounded],"records":records,"errors":errors,"screen_rejections":risks,
            "metrics":{category:metrics([r for r in records if r["category"]==category]) for category in ("primary","wounded","diagnostic")},"checks":base.CHECKS}
    out.write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n")
    print("BATTERY69_REPLAY",len(records),"matched",len(errors),"rejected",base.CHECKS,"checks")
    print("METRICS",json.dumps(result["metrics"],ensure_ascii=False))
    for r in errors:print("REPLAY_REJECTED",r)
    for r in risks:print("SCREEN_REJECTED",r)
    return 1 if errors or risks else 0


if __name__=="__main__":
    sys.exit(main())
