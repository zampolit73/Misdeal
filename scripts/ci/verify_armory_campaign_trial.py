#!/usr/bin/env python3
"""Check actual Act I paired route logs, without requiring identical downstream RNG."""
import argparse
import hashlib
import json
from pathlib import Path

BATTLE = "res://scenes/battle/battle.tscn"
FORGE = "res://scenes/dev/armory_campaign_trial/battle.tscn"
REWARD = "res://scenes/reward/reward.tscn"
TABLE = "res://scenes/table/table.tscn"
QA_ID = "qa_diversity_cursed_armory"
CANONICAL_SPECIAL_TARGETS = frozenset({"cursed_armory", "cursed_kennels"})
BAD = ("SCRIPT ERROR", "Parse Error", "Assertion failed",
       "ARMORY_CAMPAIGN_TRIAL_FAIL", "ARMORY_ORIGINAL_ART_FAIL", "Failed to load script")


def need(condition, message):
    if not condition:
        raise AssertionError(message)


def read(path):
    raw = path.read_bytes()
    log = raw.decode("utf-8")
    need(not any(error in log for error in BAD), f"{path}: runtime error")
    control = [json.loads(line[8:]) for line in log.splitlines() if line.startswith("CONTROL ")]
    trial = [json.loads(line[13:]) for line in log.splitlines() if line.startswith("ARMORY_TRIAL ")]
    need(control and trial and control[-1]["kind"] == "summary", f"{path}: incomplete")
    need(control[-1]["status"] == "ended", f"{path}: not terminal")
    need(all(not row["save_error"] for row in trial), f"{path}: invalid save")
    need(all(QA_ID not in row["save"].get("formation", {}) for row in trial),
         f"{path}: unregistered QA formation persisted")
    return control, trial, hashlib.sha256(raw).hexdigest()


def rows(log, kind):
    return [r for r in log if r["kind"] == kind]


def one(log, kind):
    found = rows(log, kind)
    need(len(found) == 1, f"expected exactly one {kind}; found {len(found)}")
    return found[0]


def last_deal_payments(control):
    result = []
    for i, row in enumerate(control):
        if row["kind"] != "last_deal_accept":
            continue
        retry = next((r for r in control[i+1:] if r["kind"] == "battle_start"), None)
        need(retry is not None and retry["state"]["card"] == row["card"] and
             retry["state"]["slot"] == row["slot"], "Last Deal must retry same unresolved card")
        before, after = row["build"], retry["state"]["build"]
        lost = set(before["artifact_ids"]) - set(after["artifact_ids"])
        penalty = after["last_deal_hp_penalty"] - before["last_deal_hp_penalty"]
        need((len(lost) == 1 and penalty == 0) or (not lost and penalty > 0),
             "Last Deal must charge exactly one real payment")
        result.append({"card": row["card"], "removed": sorted(lost), "hp_penalty": penalty})
    need(len(result) == control[-1]["last_deals"], "mismatched Last Deal count")
    return result


def victory_destination(saved, card, slot):
    if saved["scene"] == TABLE:
        return (not saved["active"] and saved["resolved"] == slot and
                saved["resolved_ids"].count(card) == 1 and not saved["last_deal"])
    return (saved["scene"] == REWARD and saved["active"] == card and
            saved["resolved"] == slot - 1 and card not in saved["resolved_ids"])


def check_route(control, trial, digest, mode, matched_card):
    terminal = one(control, "summary")
    need(terminal["state"]["boss"] != terminal["state"]["failed"], "invalid terminal outcome")
    route = [r["path"] for r in rows(control, "scene")]
    starts = rows(trial, "battle_start")
    results = rows(trial, "battle_result")
    if not matched_card:
        need(FORGE not in route and not starts and not results, "unexpected replacement")
        return {"log_sha256": digest, "target": "", "end": compact_end(terminal),
                "last_deals": last_deal_payments(control)}
    need(matched_card not in CANONICAL_SPECIAL_TARGETS, f"canonical target {matched_card} is not a historical control")
    need(starts and len(starts) == len(results), "target start/result missing")
    expected = FORGE if mode == "forge" else BATTLE
    need(route.count(FORGE) == (len(starts) if mode == "forge" else 0), "replacement escaped target")
    for row in starts + results:
        a = row["actual"]
        need(a["path"] == expected and not a["isolated"],
             f"{mode} target={matched_card}: expected {expected}, actual {a}")
        need(a["encounter"] == (QA_ID if mode == "forge" else matched_card), "wrong encounter")
        if mode == "forge":
            need(a["art"] and a["living"] and len(a["enemies"]) == 3, "wrong approved candidate")
    slot = starts[0]["slot"]
    for r in results:
        details, saved = r["details"], r["save"]
        if details["won"]:
            need(victory_destination(saved, matched_card, slot) and saved["hp"] == details["hp"] and
                 saved["gold"] == details["gold"], "bad victory checkpoint")
        elif saved.get("last_deal"):
            need(saved["scene"] == BATTLE and saved["active"] == matched_card and
                 saved["resolved"] == slot-1, "bad Last Deal checkpoint")
    final = results[-1]
    checkpoint = {}
    rewards = []
    if final["details"]["won"]:
        leave, click, returned = [one(trial,k) for k in ("resume_leave","resume_click","resume_return")]
        need(leave["details"] == {k:v for k,v in click["details"].items() if k not in ("button","text")} == returned["details"], "Continue changed carried build")
        # The automatic checkpoint can update the reward phase between frames;
        # the saved hero/build, card and formation must remain identical.
        for key in ("scene","active","resolved","hp","gold","formation","resolved_ids","last_deal"):
            need(leave["save"][key] == returned["save"][key] == click["save"][key],
                 f"Continue changed saved {key}")
        rewards = [{"mode":r["details"]["mode"],"id":r["details"]["id"]} for r in rows(trial,"reward")]
        if final["save"]["scene"] == TABLE:
            before = starts[-1]["details"]["state"]
            due = 50 if before["build"]["wizard_debt_active"] else 25
            need(not rewards and leave["save"]["scene"] == TABLE and
                 final["save"]["gold"] >= before["gold"] + due and
                 returned["save"]["gold"] == final["save"]["gold"], "automatic payout or resume mismatch")
        else:
            need(rewards and leave["save"]["scene"] == REWARD, "no real reward selected")
        point = one(trial,"checkpoint")
        s, d = point["save"], point["details"]
        need(s["scene"] == TABLE and not s["active"] and s["resolved"] == slot and
             s["resolved_ids"].count(matched_card) == 1 and s["hp"] == d["hp"] and
             s["gold"] == d["gold"], "reward did not resolve exactly one card")
        checkpoint = {"hp":d["hp"],"gold":d["gold"],"resolved_ids":s["resolved_ids"],
                      "reward_ids":rewards,"resume_verified":True}
    else:
        need(not rows(trial,"reward") and not rows(trial,"resume_return"), "reward after defeat")
    # Preserve compact natural inputs, real actor results, checkpoint, downstream path.
    first = starts[0]["details"]["state"]
    return {"log_sha256":digest, "target":matched_card, "formation":starts[0]["actual"]["formation"],
            "pre":{"party":first["party"],"hp":first["hp"],"gold":first["gold"],
                   "effective":first["build"]["effective"]},
            "attempts":[{"won":r["details"]["won"],"seconds":r["details"]["seconds"],
                         "actors":r["details"]["units"],"carried_hp":r["details"]["hp"],
                         "sweeps":r["actual"].get("sweeps"),"formation_cache":r["save"].get("formation",{})}
                        for r in results],
            "checkpoint":checkpoint, "end":compact_end(terminal),
            "last_deals":last_deal_payments(control)}


def compact_end(row):
    s = row["state"]
    return {"boss_won":s["boss"],"failed":s["failed"],"resolved":s["slot"],"hp":s["hp"],
            "gold":s["gold"],"last_deals":row["last_deals"],"selected":row["selected"],
            "battles":row["battles"],"wins":row["wins"]}


def compare(directory, name):
    a, b = (read(directory/f"{name}-{mode}.log") for mode in ("control","forge"))
    da, db = one(a[1],"deal"),one(b[1],"deal")
    need(da["mode"] == "control" and db["mode"] == "forge", "wrong modes")
    for key in ("role","seed","policy","boss_plan","slot","target","details"):
        need(da[key] == db[key], f"{name}: pre-selection mismatch {key}")
    target = da["target"]
    # New drivers record the actual eligible subset. Historic logs without this
    # field keep their original verification contract; never invent a target.
    if "eligible_targets" in da or "eligible_targets" in db:
        need(da.get("eligible_targets") == db.get("eligible_targets"), f"{name}: eligibility diverged")
        eligible = da["eligible_targets"]
        need(all(c in da["details"]["offered"] and c not in CANONICAL_SPECIAL_TARGETS for c in eligible),
             f"{name}: invalid eligible target set {eligible}")
        need(target == (eligible[0] if eligible else ""), f"{name}: wrong eligible target {target!r}")
    if target:
        need(da["details"]["chosen"] == db["details"]["chosen"] == target, "target not naturally offered")
        sa, sb = (rows(x[1],"battle_start")[0] for x in (a,b))
        need(sa["details"]["state"] == sb["details"]["state"], f"{name}: unmatched pre-battle build")
        need(sa["actual"]["formation"] == sb["actual"]["formation"], "formation draw diverged")
    left, right = (check_route(*x,mode,target) for x,mode in zip((a,b),("control","forge")))
    return {"case": name, "slot":da["slot"], "offered":da["details"]["offered"],
            "control":left,"forge":right}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("log_dir",type=Path)
    parser.add_argument("out",type=Path)
    parser.add_argument("--min-pairs",type=int,default=9)
    args = parser.parse_args()
    names = sorted(p.name[:-12] for p in args.log_dir.glob("*-control.log"))
    need(names, "no control logs")
    pairs = [compare(args.log_dir, name) for name in names]
    eligible = [p for p in pairs if p["control"]["target"]]
    need(len(eligible)>=args.min_pairs, "too few matched eligible pairs")
    need({p["slot"] for p in eligible} == {3,4}, "both slots required")
    need({p["case"].split("-")[0] for p in eligible} == {"knight","mage","ranger"}, "all heroes required")
    need({p["forge"]["formation"] for p in eligible} == {0,1}, "both forge layouts required")
    data = {"pairs":pairs,"eligible_pairs":len(eligible),"total_pairs":len(pairs)}
    args.out.parent.mkdir(parents=True,exist_ok=True)
    args.out.write_text(json.dumps(data,ensure_ascii=False,separators=(",",":"))+"\n")
    print(f"ARMORY_CAMPAIGN_TRIAL PASS: {len(eligible)}/{len(pairs)} eligible pairs; both slots, all heroes")


if __name__ == "__main__":
    main()
