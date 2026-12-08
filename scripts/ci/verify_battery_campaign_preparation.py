#!/usr/bin/env python3
"""Real campaign preparation triplets; select wounded cases before any target fight."""
import hashlib
import json
import math
import statistics
import sys
from pathlib import Path

import verify_battery_campaign_trial as base
from verify_battery_campaign_trial import check, rows, one, prefix, route, read, BATTERY

MODES=("default","spread","quick")
ROOT=Path("docs/qa/combat_diversity_68")
LIMIT=0.75


def cases(path):
    return [tuple(line.split()) for line in path.read_text().splitlines() if line.strip()]


def name(c):
    role,seed,policy,boss,slot=c
    return f"{role}-{seed}-{policy}-{slot}"


def parse_markers(path, marker):
    return [json.loads(l[len(marker):]) for l in path.read_text().splitlines() if l.startswith(marker)]


def risk_evidence(control, slot):
    for d in rows(control,"deal"):
        if d["slot"]>=slot:
            break
        valid=[]
        for cid in d["offered"]:
            p=Path(f"resources/cards/{cid}.tres").read_text()
            if 'resolution_type = "combat"' in p and 'type_label = "БОЙ"' in p and cid not in ("cursed_armory","cursed_kennels"):
                valid.append(cid)
        if valid:
            check(d["chosen"]==valid[0],"risk prefix did not choose first actually offered combat")


def probes(directory):
    declared=cases(ROOT/"wounded_probe_inputs.txt")
    expected={(role,str(seed),"baseline","assault",str(slot))
              for role,seeds in (("knight",(29010,29011,29016,29017)),("ranger",(29012,29013,29018,29019)),("mage",(29014,29015,29020,29021)))
              for seed in seeds for slot in (6,7)}
    check(len(declared)==24 and set(declared)==expected,"changed fixed two-wave probe cohort")
    found={}
    selected=[]
    for c in declared:
        path=directory/f"{name(c)}.log"
        log=path.read_text()
        errors=[l for l in log.splitlines() if l.startswith("ERROR:") and "resources still in use at exit" not in l]
        check(not errors and "SCRIPT ERROR" not in log and "Parse Error" not in log,"probe runtime failure")
        p=parse_markers(path,"BATTERY_PROBE ")
        check(len(p)==1,"probe must stop once")
        p=p[0]
        role,seed,policy,boss,slot=c
        check((p["role"],p["seed"],p["policy"],p["boss_plan"],p["slot"],p["risk"])==(role,int(seed),policy,boss,int(slot),True),"wrong probe input")
        ctrl=parse_markers(path,"CONTROL ")
        check(one(ctrl,"historical_pool")["ids"]==base.historical_pool_ids(),"wrong probe pool")
        risk_evidence(ctrl,int(slot))
        check(p["status"] in ("eligible","no_offer","ended_before_target"),"unknown probe outcome")
        check(not rows(parse_markers(path,"BATTERY_TRIAL "),"battle_start"),"probe touched target outcome")
        d=p["details"]
        if p["status"]=="eligible":
            humans=[a for a in d["actors"] if a["role"]!="jack"]
            check(set(a["role"] for a in humans)==set(d["state"]["party"]) and all(math.isclose(a["hp"],d["state"]["hp"][a["role"]]) and a["max_hp"]>0 for a in humans),"probe actors did not mount natural state")
            check(base.card_type(d["target"])=="tier_1_combat" and d["state"]["slot"]==int(slot)-1,"wrong eligible target")
            p["min_hp_ratio"]=min(a["hp"]/a["max_hp"] for a in humans)
            if p["min_hp_ratio"]<LIMIT:
                selected.append(c)
        p["log_sha256"]=hashlib.sha256(path.read_bytes()).hexdigest()
        p["prefix_sha256"]=digest_prefix(ctrl,int(slot))
        found[c]=p
    return selected,found


def digest_prefix(control,slot):
    return hashlib.sha256(json.dumps(prefix(control,slot),sort_keys=True).encode()).hexdigest()


def valid_placement(a, actors):
    x,y=a["point"]
    r=a["radius"]
    check(a["editable"] and a["clamped"] and not a["overlap"],"native placement validator rejected")
    check(any(rx+r-0.001<=x<=rx+w-r+0.001 and ry+r-0.001<=y<=ry+h-r+0.001 for rx,ry,w,h in a["regions"]),"outside legal rectangle")
    for b in actors:
        if b["role"]!=a["role"] and b["hp"]>0:
            check(math.dist(a["point"],b["point"])+0.001>=r+b["radius"]+10,"prepared body overlap")


def preparation_receipt(path,trial,mode,risk,target):
    p=parse_markers(path,"BATTERY_PREP ")
    j=parse_markers(path,"BATTERY_PREP_JOURNAL ")
    starts=[r for r in rows(trial,"battle_start") if not r["details"]["wave"]]
    check(len(p)==len(j)==len(starts),"preparation/actual battle/terminal journal count")
    if not target:
        check(not p and not j,"unexpected preparation in no-offer route")
        return []
    for i,(prep,journal,start) in enumerate(zip(p,j,starts,strict=True),1):
        a=start["actual"]
        check(prep["mode"]==journal["mode"]==mode and prep["risk"]==risk and prep["attempt"]==journal["attempt"]==i,"wrong policy or attempt")
        check(prep["state"]==start["details"]["state"] and prep["formation"]==a["formation"] and prep["plans"]==a["plans"],"prepared state/plan wasn't actually mounted")
        check([{"role":x["role"],"position":x["point"]} for x in prep["final"]]==a["positions"],"prepared points not actually used")
        check([{k:x[k] for k in ("role","hp","max_hp","radius")} for x in prep["initial"]]==[{k:x[k] for k in ("role","hp","max_hp","radius")} for x in prep["final"]],"preparation modified HP or actor identity")
        check({x["role"]:x["point"] for x in prep["initial"] if x["role"]=="jack"}=={x["role"]:x["point"] for x in prep["final"] if x["role"]=="jack"},"moved autonomous Jack")
        expected=[{"tactic":"assault","priority":"nearest","condition":"time","limit":4,"target":None}]
        if mode!="default":
            expected=[{"tactic":"defense","priority":"nearest","condition":"time","limit":2 if mode=="quick" else 4,"target":None}]+expected
            for x in prep["final"]:
                if x["role"]!="jack":
                    valid_placement(x,prep["final"])
        else:
            check(prep["initial"]==prep["final"],"default changed deployment")
        check(set(prep["plans"])==set(prep["state"]["party"])==set(journal["history"]),"missing actual hero journal")
        for role,plan in prep["plans"].items():
            check(plan==expected,"wrong legal preparation orders")
            history=journal["history"][role]
            check(history and history[0]["kind"]=="start" and history[0]["stage"]==1 and history[0]["order"]==("Натиск / Ближайший" if mode=="default" else "Оборона / Ближайший"),"actual first order mismatch")
            for event in history:
                if event["kind"]=="start" and event["stage"]==2:
                    check(mode!="default" and event["assigned"]=="—" and event["order"]=="Натиск / Ближайший" and event["time"]>=expected[0]["limit"]-0.018,"actual second order timing")
        prep["journal"]=journal["history"]
    return p


class UnmatchedPrefix(AssertionError):
    def __init__(self,reason,record):
        super().__init__(reason)
        self.record=record


def compare(directory,c,risk,probe=None):
    slot=int(c[-1])
    paths=[directory/f"{name(c)}-{m}.log" for m in MODES]
    runs=[read(p) for p in paths]
    targets=[]
    offers=[]
    deals=[]
    for ctrl,tr,_ in runs:
        role,seed,policy,boss,_=c
        check(all((r["role"],r["seed"],r["policy"],r["boss_plan"])==(role,int(seed),policy,boss) for r in ctrl),"wrong trial input")
        check(all(r["mode"]=="battery135" and r["slot"]==slot for r in tr),"wrong factor/slot")
        if risk:risk_evidence(ctrl,slot)
        d=rows(tr,"deal")
        check(len(d)<=1,"repeated target offer")
        deals.append(d)
        target=d[0]["target"] if d else ""
        offered=d[0]["details"]["offered"] if d else []
        if target:
            check(target in offered and d[0]["details"]["chosen"]==target and base.card_type(target)=="tier_1_combat","not a real eligible offer")
        targets.append(target)
        offers.append(offered)
    # Verify every actual route independently before allowing a pairing rejection.
    arms=[route(*r,"battery135",target,slot) for r,target in zip(runs,targets,strict=True)]
    receipts=[preparation_receipt(p,r[1],m,risk,t) for p,r,m,t in zip(paths,runs,MODES,targets,strict=True)]
    for arm,receipt in zip(arms,receipts,strict=True):
        arm["preparation"]=receipt
    a,b,d=arms
    target=targets[0]
    record={"case":name(c),"slot":slot,"target":target,"offered":offers[0],"risk":risk,
            "prefix_sha256":digest_prefix(runs[0][0],slot),
            "prefixes":{m:digest_prefix(r[0],slot) for m,r in zip(MODES,runs,strict=True)},
            "no_offer_terminal_equal":(a["end"]==b["end"]==d["end"]) if not target else None,
            **dict(zip(MODES,arms,strict=True))}
    def paired(ok,reason):
        if not ok:
            record["rejection"]=reason
            raise UnmatchedPrefix(reason,record)
        check(ok,reason)
    paired(prefix(runs[0][0],slot)==prefix(runs[1][0],slot)==prefix(runs[2][0],slot),f"{name(c)}: prior campaign action mismatch")
    paired(len(deals[0])==len(deals[1])==len(deals[2]),"target offer count mismatch")
    if deals[0]:
        for k in ("target","details","save"):
            paired(deals[0][0][k]==deals[1][0][k]==deals[2][0][k],f"{name(c)} unmatched actual offer {k}")
    if target:
        for k in ("pre","actors","enemies","formation"):
            paired(a[k]==b[k]==d[k],f"{name(c)}: unmatched actual {k}")
        paired(receipts[0][0]["initial"]==receipts[1][0]["initial"]==receipts[2][0]["initial"],"initial deployment differs")
        check(b["positions"]==d["positions"],"spread/quick positions differ")
        if probe:
            paired(probe["details"]["state"]==a["pre"] and probe["details"]["formation"]==a["formation"] and probe["details"]["actors"]==receipts[0][0]["initial"] and probe["details"]["target"]==target and probe["prefix_sha256"]==digest_prefix(runs[0][0],slot),"wounded prefix did not replay exactly")
    else:
        paired(probe is None,"preselected wounded target lost")
        paired(prefix(runs[0][0],slot+1)==prefix(runs[1][0],slot+1)==prefix(runs[2][0],slot+1),"no-offer target completion mismatch")
    return record


def summarize(cases):
    eligible=[c for c in cases if c["target"]]
    out={"routes":3*len(cases),"eligible_triplets":len(eligible),"no_offer_triplets":len(cases)-len(eligible)}
    if not eligible:
        return out
    for mode in MODES:
        arms=[c[mode] for c in eligible]
        first=[a["attempts"][0] for a in arms]
        out[mode]={"first_wins":sum(a["won"] for a in first),"final_wins":sum(a["attempts"][-1]["won"] for a in arms),
                   "mean_loss_pct":round(statistics.mean(a["loss_pct"] for a in first),3),
                   "max_loss_pct":round(max(a["loss_pct"] for a in first),3),"downs":sum(a["human_downs"] for a in first),
                   "contacts":sum(a["bolt"]["contacts"] for a in first),"reward_resume":sum(bool(a["checkpoint"]) for a in arms),
                   "xiii_reached":sum(a["xiii_reached"] for a in arms),"xiii_won":sum(a["end"]["boss_won"] for a in arms),
                   "lower_loss_vs_default":sum(c[mode]["attempts"][0]["loss_pct"]<c["default"]["attempts"][0]["loss_pct"]-1e-6 for c in eligible),
                   "higher_loss_vs_default":sum(c[mode]["attempts"][0]["loss_pct"]>c["default"]["attempts"][0]["loss_pct"]+1e-6 for c in eligible)}
    return out


def main():
    if len(sys.argv)==4 and sys.argv[1]=="--select-wounded":
        selected,_=probes(Path(sys.argv[2]))
        Path(sys.argv[3]).write_text("".join(" ".join(c)+"\n" for c in selected))
        print("WOUNDED_SELECTED",len(selected))
        return
    if len(sys.argv)==4 and sys.argv[1]=="--retry-wounded":
        directory=Path(sys.argv[2])
        selected,p=probes(directory/"probes")
        retry=[]
        for c in selected:
            try:
                compare(directory/"wounded",c,True,p[c])
            except UnmatchedPrefix as e:
                print("PAIR_REJECTED",name(c),str(e))
                retry.append(c)
        Path(sys.argv[3]).write_text("".join(" ".join(c)+"\n" for c in retry))
        return
    directory,out=map(Path,sys.argv[1:3])
    selected,p=probes(directory/"probes")
    declared=cases(ROOT/"cases.txt")
    expected=cases(Path("docs/qa/combat_diversity_67/cases.txt"))+cases(Path("docs/qa/combat_diversity_67/solo_followup.txt"))
    check(declared==expected,"changed matched prior cohort")
    primary=[compare(directory/"primary",c,False) for c in declared]
    wounded=[]
    rejected=[]
    unresolved=[]
    old_dir=directory/"rejected-wounded"
    for c in selected:
        if (old_dir/f"{name(c)}-default.log").exists():
            try:
                compare(old_dir,c,True,p[c])
            except UnmatchedPrefix as e:
                rejected.append(e.record)
            else:
                raise AssertionError("matching initial triplet was improperly retried")
        try:
            wounded.append(compare(directory/"wounded",c,True,p[c]))
        except UnmatchedPrefix as e:
            unresolved.append(e.record)
    # Frozen 6.7 first-battle evidence comparison; full run RNG after target may drift.
    prev=json.loads(Path("docs/qa/combat_diversity_67/results.json").read_text())
    old={c["case"]:c for c in prev["primary_cases"]+prev["followup_cases"]}
    exact=0
    for c in primary:
        prior=old[c["case"]]
        if c["target"] and prior["target"]==c["target"]:
            a,b=c["default"],prior["battery135"]
            c["default_67_exact"]=all(a[k]==b[k] for k in ("pre","actors","formation","positions","plans","attempts"))
            exact+=c["default_67_exact"]
    summary={"primary":summarize(primary),"wounded":summarize(wounded),
             "probe_count":len(p),"probe_eligible":sum(v["status"]=="eligible" for v in p.values()),"selected_wounded":len(selected),
             "combined":summarize(primary+wounded),"exact_default_67":exact,"first_rejected_triplets":len(rejected),"unresolved_triplets":len(unresolved),"verified_terminal_routes":3*(len(primary)+len(selected)+len(rejected)), "checks":base.CHECKS}
    out.write_text(json.dumps({"summary":summary,"probes":list(p.values()),"primary_cases":primary,"wounded_cases":wounded,"rejected_first_attempts":rejected,"unresolved_wounded":unresolved},ensure_ascii=False,indent=2)+"\n")
    print("BATTERY_PREPARATION_VERIFIED",json.dumps(summary,ensure_ascii=False))
    if unresolved or not selected:
        print("BATTERY_PREPARATION_PAIR_GATE_BLOCKED",len(unresolved))
        sys.exit(1)


if __name__=="__main__":
    main()
