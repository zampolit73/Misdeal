#!/usr/bin/env python3
"""Validate paired natural Kennels Act I routes and measured carry-over."""
import argparse
import hashlib
import json
import math
import re
from collections import Counter
import statistics
from pathlib import Path

BATTLE = "res://scenes/battle/battle.tscn"
KENNELS = "res://scenes/dev/kennels_campaign_trial/battle.tscn"
ROSTER = ["res://resources/units/bone_raider.tres"] * 2 + ["res://resources/units/bone_bailiff.tres"]
REWARD = "res://scenes/reward/reward.tscn"
TABLE = "res://scenes/table/table.tscn"
QA_ID = "qa_diversity_cursed_kennels"
BAD = ("SCRIPT ERROR", "Parse Error", "Assertion failed",
       "KENNELS_CAMPAIGN_TRIAL_FAIL", "KENNELS_PAIR_ART_FAIL", "KENNELS_LIVING_FAIL", "Failed to load script")


def need(condition, message):
    if not condition:
        raise AssertionError(message)


def read(path):
    raw = path.read_bytes()
    log = raw.decode("utf-8")
    need(not any(error in log for error in BAD), f"{path}: runtime error")
    engine_errors = [line for line in log.splitlines()
                     if line.startswith("ERROR:") and "resources still in use at exit" not in line]
    need(not engine_errors, f"{path}: unexpected engine error: {' | '.join(engine_errors[:5])}")
    control = [json.loads(line[8:]) for line in log.splitlines() if line.startswith("CONTROL ")]
    trial = [json.loads(line[14:]) for line in log.splitlines() if line.startswith("KENNELS_TRIAL ")]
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
        need(KENNELS not in route and not starts and not results, "unexpected replacement")
        return {"log_sha256": digest, "target": "", "end": compact_end(terminal),
                "last_deals": last_deal_payments(control)}
    need(starts and len(starts) == len(results), "target start/result missing")
    expected = KENNELS if mode == "kennels" else BATTLE
    need(route.count(KENNELS) == (len(starts) if mode == "kennels" else 0), "replacement escaped target")
    for row in starts + results:
        a = row["actual"]
        need(a["path"] == expected and not a["isolated"], "not actual campaign Battle")
        need(a["encounter"] == (QA_ID if mode == "kennels" else matched_card), "wrong encounter")
        if mode == "kennels":
            need(a["art"] and a["living"] and a["enemies"] == ROSTER, "wrong exact B roles/background")
            need(0 <= a["lunge_hits"] <= a["contacts"] <= a["launches"] <= a["warnings"] and 0 <= a["intercepts"] <= a["contacts"],
                 "invalid sequential lunge counters")
            need(math.isfinite(a["lunge_damage"]) and a["lunge_damage"] >= 0, "invalid lunge damage")
    slot = starts[0]["slot"]
    for start, result in zip(starts, results, strict=True):
        need(start["details"]["state"]["card"] == matched_card and start["details"]["state"]["slot"] == slot - 1,
             "wrong target start slot/card")
        need(result["actual"]["formation"] == start["actual"]["formation"] and result["details"]["seconds"] > 0,
             "wrong target result formation/duration")
        if start["actual"]["formation"] == 1:
            need(result["save"].get("formation", {}).get(matched_card) == 1, "formation not saved")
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
                   "effective":first["build"]["effective"], "build":first["build"],
                   "actors":starts[0]["actual"]["humans_and_pet"]},
            "attempts":[{"won":r["details"]["won"],"seconds":r["details"]["seconds"],
                         "actors":r["details"]["units"],"carried_hp":r["details"]["hp"],
                         "lunges":{k:r["actual"][k] for k in ("warnings","launches","contacts","intercepts","lunge_hits","lunge_damage") if k in r["actual"]},
                         "formation_cache":r["save"].get("formation",{})}
                        for r in results],
            "checkpoint":checkpoint, "end":compact_end(terminal),
            "last_deals":last_deal_payments(control)}


def compact_end(row):
    s = row["state"]
    return {"boss_won":s["boss"],"failed":s["failed"],"resolved":s["slot"],"hp":s["hp"],
            "gold":s["gold"],"last_deals":row["last_deals"],"selected":row["selected"],
            "battles":row["battles"],"wins":row["wins"]}


def prefix(control, slot):
    # Compare actual preceding table choices, clicked event/reward options and
    # their carried state; ignore asynchronous transition frame counts.
    result = []
    kinds = {"deal", "checkpoint", "event_choice", "well_choice", "reward", "battle_result",
             "last_deal_accept", "wager_refuse", "camp", "merchant_leave"}
    for row in control:
        if row["kind"] == "deal" and row["slot"] == slot:
            break
        if row["kind"] in kinds:
            result.append({k:v for k,v in row.items() if k != "frame"})
    return result


def compare(directory, case):
    role, seed, policy, boss_plan, slot_text = case
    slot = int(slot_text)
    name = f"{role}-{seed}-{policy}-{slot}"
    a, b = (read(directory/f"{name}-{mode}.log") for mode in ("control","kennels"))
    for control, trial, _ in (a, b):
        need(all(r["role"] == role and r["seed"] == int(seed) and r["policy"] == policy and r["boss_plan"] == boss_plan
                 for r in control), f"{name}: case mismatch")
        need(all(r["slot"] == slot for r in trial), f"{name}: wrong declared slot")
    need(prefix(a[0], slot) == prefix(b[0], slot), f"{name}: different actual pre-slot decisions/results")
    deals = [rows(x[1], "deal") for x in (a,b)]
    need(len(deals[0]) == len(deals[1]) <= 1, f"{name}: different target reach")
    target = ""
    offered = []
    if deals[0]:
        da, db = (d[0] for d in deals)
        need(da["mode"] == "control" and db["mode"] == "kennels", "wrong modes")
        for key in ("role","seed","policy","boss_plan","slot","target","details","save"):
            need(da[key] == db[key], f"{name}: pre-selection mismatch {key}")
        target = da["target"]
        offered = da["details"]["offered"]
        if target:
            need(da["details"]["chosen"] == db["details"]["chosen"] == target and target in offered and target != "cursed_armory",
                 "target not naturally offered or is promoted Armory")
            need(card_type(target) == "tier_0_combat", "control is not an ordinary early combat")
            sa, sb = (rows(x[1],"battle_start")[0] for x in (a,b))
            need(sa["details"]["state"] == sb["details"]["state"], f"{name}: unmatched pre-battle build")
            need(sa["actual"]["humans_and_pet"] == sb["actual"]["humans_and_pet"], f"{name}: actual actor stats drift")
            need(sa["actual"]["formation"] == sb["actual"]["formation"], "formation draw diverged")
            first = sa["details"]["state"]
            mounted = {r["role"]:r for r in sa["actual"]["humans_and_pet"]}
            need(set(first["party"]).issubset(mounted) and all(math.isclose(mounted[r]["hp"], first["hp"][r]) for r in first["party"]),
                 "carried HP did not mount")
    left, right = (check_route(*x,mode,target) for x,mode in zip((a,b),("control","kennels")))
    if not target:
        need(left["end"] == right["end"], f"{name}: untouched routes differ")
    return {"case": name, "slot":slot, "offered":offered, "prefix":[{"kind":r["kind"],"chosen":r.get("chosen"),"id":r.get("id"),"button":r.get("button"),"text":r.get("text")} for r in prefix(a[0],slot)],
            "control":left,"kennels":right}


def card_type(card_id):
    source = Path(f"resources/cards/{card_id}.tres").read_text()
    tier = re.search(r"^tier = (\d+)$", source, re.MULTILINE)
    kind = re.search(r'^resolution_type = "([^"]+)"$', source, re.MULTILINE)
    need(tier is not None and kind is not None, f"unreadable card resource: {card_id}")
    return f"tier_{tier.group(1)}_{kind.group(1)}"


def pool_snapshot():
    source = Path("scripts/core/run_state.gd").read_text()
    section = source.split("const ACT1_CARD_IDS := [", 1)[1].split("]", 1)[0]
    ids = re.findall(r'^\s*"([^"]+)"', section, re.MULTILINE)
    need(len(ids) == len(set(ids)) and QA_ID not in ids and "cursed_armory" in ids, "invalid diagnostic pool")
    return {"ordinary_count":len(ids), "by_tier_and_type":dict(sorted(Counter(card_type(i) for i in ids).items()))}


def individual(route):
    pre = route["pre"]
    hp = {r["role"]:r["hp"] for r in pre["actors"] if r["role"] != "jack"}
    first = route["attempts"][0]
    end = {r["role"]:r for r in first["actors"] if r["role"] != "jack"}
    need(set(hp) == set(end) and sum(hp.values()) > 0, "invalid human HP observation")
    initial_loss = 100 * (sum(hp.values()) - sum(max(0, r["hp"]) for r in end.values())) / sum(hp.values())
    checkpoint = route["checkpoint"]
    carried_loss = 100 * (sum(hp.values()) - sum(checkpoint["hp"][r] for r in hp)) / sum(hp.values()) if checkpoint else None
    return {"initial_loss_pct":initial_loss,"carry_loss_pct":carried_loss,"first_win":first["won"],
            "target_win":route["attempts"][-1]["won"],"human_downs":sum(not r["alive"] for r in end.values()),
            "seconds":first["seconds"],"boss_win":route["end"]["boss_won"],"xiii_reached":"bone_warden" in route["end"]["selected"],"last_deals":route["last_deals"],
            "wounded":any(r["hp"] < r["max_hp"]-1e-6 for r in pre["actors"] if r["role"] != "jack"),
            "lunges": {key:sum(attempt["lunges"].get(key,0) for attempt in route["attempts"]) for key in
                      ("warnings","launches","contacts","intercepts","lunge_hits","lunge_damage")}}


def aggregate(pairs, mode):
    rows = [individual(p[mode]) for p in pairs]
    values = [r["initial_loss_pct"] for r in rows]
    carried = [r["carry_loss_pct"] for r in rows if r["carry_loss_pct"] is not None]
    return {"pairs":len(rows),"first_wins":sum(r["first_win"] for r in rows),"target_wins":sum(r["target_win"] for r in rows),
            "mean_initial_hp_loss_pct":round(statistics.mean(values),3),"initial_loss_range":[round(min(values),3),round(max(values),3)],
            "mean_carry_hp_loss_pct":round(statistics.mean(carried),3) if carried else None,"carry_samples":len(carried),
            "human_downs":sum(r["human_downs"] for r in rows),"mean_seconds":round(statistics.mean(r["seconds"] for r in rows),3),
            "xiii_wins":sum(r["boss_win"] for r in rows),"xiii_reached":sum(r["xiii_reached"] for r in rows),"last_deals":sum(len(r["last_deals"]) for r in rows),
            "formation_counts":dict(sorted(Counter(p[mode]["formation"] for p in pairs).items())),
            "party_size_counts":dict(sorted(Counter(len(p[mode]["pre"]["party"]) for p in pairs).items())),
            "downstream_tiers":dict(sorted(Counter(card_type(i) for p in pairs for i in p[mode]["end"]["selected"][p["slot"]:] if i != "bone_warden").items())),
            "warnings_in_fights":sum(r["lunges"]["warnings"]>0 for r in rows),"contacts_in_fights":sum(r["lunges"]["contacts"]>0 for r in rows),
            "natural_wounded":sum(r["wounded"] for r in rows),
            "lunges":{key:round(sum(r["lunges"][key] for r in rows),3) for key in rows[0]["lunges"]}}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("log_dir",type=Path)
    parser.add_argument("out",type=Path)
    parser.add_argument("--cases",type=Path,default=Path("docs/qa/combat_diversity_56/cases.txt"))
    parser.add_argument("--min-pairs",type=int,default=12)
    args = parser.parse_args()
    cases = [line.split() for line in args.cases.read_text().splitlines() if line.strip()]
    names = {f"{r[0]}-{r[1]}-{r[2]}-{r[4]}-{mode}.log" for r in cases for mode in ("control","kennels")}
    need(len(names)==2*len(cases), "duplicate manifest")
    need({p.name for p in args.log_dir.glob("*-control.log")} | {p.name for p in args.log_dir.glob("*-kennels.log")} == names, "missing or extra run files")
    pairs = [compare(args.log_dir,case) for case in cases]
    eligible = [p for p in pairs if p["control"]["target"]]
    need(len(eligible)>=args.min_pairs, "too few matched eligible pairs")
    need(all(sum(p["slot"]==slot for p in eligible)>=4 for slot in (3,4)), "both slots need >=4 eligible pairs")
    need({p["case"].split("-")[0] for p in eligible} == {"knight","mage","ranger"}, "all heroes required")
    need({p["kennels"]["formation"] for p in eligible} == {0,1}, "both Kennels layouts required")
    groups = {"all":eligible, "III":[p for p in eligible if p["slot"]==3], "IV":[p for p in eligible if p["slot"]==4]}
    summary = {k:{mode:aggregate(ps,mode) for mode in ("control","kennels")} for k,ps in groups.items()}
    for key, group in groups.items():
        summary[key]["same_downstream_choices"] = sum(p["control"]["end"]["selected"][p["slot"]:] == p["kennels"]["end"]["selected"][p["slot"]:] for p in group)
    for p in eligible:
        p["metrics"]={mode:individual(p[mode]) for mode in ("control","kennels")}
    logs = [(args.log_dir / name).read_text() for name in sorted(names)]
    shutdown = {"objectdb_warning_logs":sum("ObjectDB instances were leaked at exit" in log for log in logs),
                "resource_warning_logs":sum("resources still in use at exit" in log for log in logs)}
    data = {"pairs":pairs,"eligible_pairs":len(eligible),"total_pairs":len(pairs),"ordinary_pool":pool_snapshot(),"shutdown":shutdown,"summary":summary}
    args.out.parent.mkdir(parents=True,exist_ok=True)
    args.out.write_text(json.dumps(data,ensure_ascii=False,separators=(",",":"))+"\n")
    print(f"KENNELS_CAMPAIGN_TRIAL PASS: {len(eligible)}/{len(pairs)} eligible pairs; both slots, all heroes")
    print(json.dumps(summary,ensure_ascii=False,indent=2))


if __name__ == "__main__":
    main()
