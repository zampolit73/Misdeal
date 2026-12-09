#!/usr/bin/env python3
"""Audit the fixed combat-first cohort; retain unmatched draws, never silently pair them."""
import argparse
import hashlib
import json
from pathlib import Path
from statistics import mean

from verify_armory_campaign_trial import (
    BATTLE, FORGE, REWARD, TABLE, QA_ID, CANONICAL_SPECIAL_TARGETS, BAD, need, rows, one,
)


def inspect(path, mode, role, seed, policy, boss_plan, slot):
    raw = path.read_bytes()
    log = raw.decode("utf-8")
    need(not any(bad in log for bad in BAD), f"{path}: script error")
    control = [json.loads(line[8:]) for line in log.splitlines() if line.startswith("CONTROL ")]
    trial = [json.loads(line[13:]) for line in log.splitlines() if line.startswith("ARMORY_TRIAL ")]
    sweeps = [json.loads(line[16:]) for line in log.splitlines() if line.startswith("ARMORY_PRESSURE ")]
    end = one(control, "pressure_end")
    need(end["status"] == "resolved" and end["state"]["slot"] == slot, f"{path}: did not reach target checkpoint: {end}")
    need(all(not t["save_error"] and QA_ID not in t["save"].get("formation", {}) for t in trial), f"{path}: invalid save/formation")
    deal, start, result, leave, click, returned, point = (one(trial, k) for k in
        ("deal", "battle_start", "battle_result", "resume_leave", "resume_click", "resume_return", "checkpoint"))
    target = deal["target"]
    need((deal["role"], deal["seed"], deal["policy"], deal["boss_plan"], deal["slot"], deal["mode"]) ==
         (role, seed, policy, boss_plan, slot, mode), f"{path}: wrong arguments")
    need(target and deal["details"]["chosen"] == target and target in deal["details"]["offered"], "not naturally offered")
    need(target not in CANONICAL_SPECIAL_TARGETS, f"{path}: canonical target {target} is not a historical control")
    if "eligible_targets" in deal:
        eligible = deal["eligible_targets"]
        need(eligible and target == eligible[0] and
             all(c in deal["details"]["offered"] and c not in CANONICAL_SPECIAL_TARGETS for c in eligible),
             f"{path}: invalid eligible targets {eligible}")
    expected_path = FORGE if mode == "forge" else BATTLE
    for record in (start, result):
        actual = record["actual"]
        need(record["target"] == target and actual["path"] == expected_path and not actual["isolated"],
             f"{path}: target={target} expected={expected_path} actual={actual}")
        need(actual["encounter"] == (QA_ID if mode == "forge" else target), "wrong encounter")
        if mode == "forge":
            need(actual["art"] and actual["living"] and len(actual["enemies"]) == 3, "wrong forge")
    need(sum(r["path"] == FORGE for r in rows(control,"scene")) == (1 if mode == "forge" else 0), "forge escaped the target")
    need(result["details"]["won"] and result["save"]["scene"] == REWARD and
         result["save"]["active"] == target and result["save"]["resolved"] == slot-1, "target win/checkpoint regression")
    need(leave["details"] == {k: v for k,v in click["details"].items() if k not in ("button","text")} == returned["details"], "Continue changed snapshot")
    for key in ("scene","active","resolved","hp","gold","formation","resolved_ids","last_deal"):
        need(leave["save"][key] == click["save"][key] == returned["save"][key], f"Continue changed {key}")
    need(point["save"]["scene"] == TABLE and not point["save"]["active"] and
         point["save"]["resolved"] == slot and point["save"]["resolved_ids"].count(target) == 1 and
         point["save"]["hp"] == point["details"]["hp"], "reward resolution")
    rewards = rows(trial,"reward")
    need(rewards, "no actual reward selected")
    need(len(sweeps) == (1 if mode == "forge" else 0), "missing sweep observation")
    if sweeps:
        s = sweeps[0]
        need(s["resolves"] == result["actual"]["sweeps"] and s["warnings"] == s["resolves"] + s["cancellations"], "warning resolution accounting")
    pre = start["details"]["state"]
    effective = pre["build"]["effective"]
    human_hp = sum(pre["hp"][r] for r in effective)
    max_hp = sum(r["hp"] for r in effective.values())
    actors = {u["role"]:u for u in result["details"]["units"] if u["role"] in effective}
    need(human_hp > 0 and set(actors) == set(effective), "missing human actor")
    loss = human_hp - sum(u["hp"] for u in actors.values())
    need(0 <= loss <= human_hp, "invalid HP loss")
    prefix = [r["chosen"] for r in rows(control,"deal") if r["slot"] < slot]
    need(len(prefix) == slot-1 and end["selected"][:slot-1] == prefix, "wrong natural prefix")
    return {
        "log_sha256": hashlib.sha256(raw).hexdigest(), "prefix": prefix, "offer":deal["details"]["offered"],
        "deal_state":deal["details"]["state"], "target":target, "formation":start["actual"]["formation"],
        "pre":pre, "hp_fraction": human_hp/max_hp, "loss_fraction":loss/human_hp,
        "seconds": result["details"]["seconds"], "actors": list(actors.values()),
        "human_downs": sum(not u["alive"] for u in actors.values()),
        "sweep": sweeps[0] if sweeps else None,
        "rewards": [{"mode":r["details"]["mode"],"id":r["details"]["id"]} for r in rewards],
        "checkpoint":point["save"], "resume_verified":True,
    }


def pair(directory, case):
    role, seed, policy, boss_plan, slot = case
    seed, slot = int(seed), int(slot)
    name = f"{role}-{seed}-{policy}-{slot}"
    a, b = [inspect(directory/f"{name}-{m}.log", m, role, seed, policy, boss_plan, slot) for m in ("control","forge")]
    mismatches = [k for k in ("prefix","offer","deal_state","target","formation","pre") if a[k] != b[k]]
    return {"case":name, "slot":slot, "matched":not mismatches, "mismatches":mismatches, "control":a, "forge":b}


def aggregate(pairs):
    data = {}
    for slot in (3,4):
        eligible = [p for p in pairs if p["matched"] and p["slot"] == slot]
        wounded = [p for p in eligible if p["control"]["hp_fraction"] < 0.99]
        need(eligible and wounded, f"slot {slot} missing matched wounded profile")
        data[str(slot)] = {"pairs":len(eligible), "wounded_pairs":len(wounded),
            "min_entry_hp_fraction":min(p["control"]["hp_fraction"] for p in eligible),
            **{m:{"mean_loss_fraction":mean(p[m]["loss_fraction"] for p in eligible),
                  "wounded_mean_loss_fraction":mean(p[m]["loss_fraction"] for p in wounded),
                  "mean_seconds":mean(p[m]["seconds"] for p in eligible),
                  "human_downs":sum(p[m]["human_downs"] for p in eligible),
                  "sweeps":sum(p[m]["sweep"]["resolves"] for p in eligible if p[m]["sweep"])}
               for m in ("control","forge")}}
    return data


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("log_dir", type=Path)
    parser.add_argument("out", type=Path)
    parser.add_argument("--cases", type=Path, default=Path("docs/qa/combat_diversity_410/cases.txt"))
    parser.add_argument("--replay-dir", type=Path)
    args = parser.parse_args()
    cases = [line.split() for line in args.cases.read_text().splitlines() if line.strip()]
    entries = [pair(args.log_dir, c) for c in cases]
    matched = [p for p in entries if p["matched"]]
    need(len(matched) >= 15, "fewer than 15 strictly matched pairs: review RNG divergence")
    need({p["case"].split("-")[0] for p in matched} == {"knight","mage","ranger"}, "all hero roles required")
    need({p["forge"]["formation"] for p in matched} == {0,1}, "both formations required")
    result = {"cohort":"combat-first, naturally generated offers and states, 4.10", "total_pairs":len(entries),
              "matched_pairs":len(matched), "aggregate":aggregate(entries), "pairs":entries}
    if args.replay_dir:
        result["separate_replays"] = [pair(args.replay_dir,c) for c in cases
            if (args.replay_dir/f"{c[0]}-{c[1]}-{c[2]}-{c[4]}-control.log").exists()]
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(result,ensure_ascii=False,separators=(",",":"))+"\n")
    print(f"ARMORY_PRESSURE PASS: {len(matched)}/{len(entries)} exact pairs; mismatches explicitly retained")
    print(json.dumps(result["aggregate"],ensure_ascii=False))


if __name__ == "__main__":
    main()
