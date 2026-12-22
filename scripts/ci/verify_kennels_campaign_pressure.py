#!/usr/bin/env python3
"""Compare the exact nine natural III routes, changing only hound instance HP."""
import argparse
import json
import math
from pathlib import Path

from verify_kennels_campaign_trial import (
    TABLE, aggregate, card_type, check_route, individual, need, one,
    pool_snapshot, prefix, read, rows,
)

MODES = ("control", "kennels", "kennels50")
HOUND = "res://resources/units/bone_raider.tres"


def verify_case(directory, case):
    role, seed, policy, boss_plan, slot_text = case
    need(slot_text == "3", "only slot III")
    name = f"{role}-{seed}-{policy}-3"
    logs = {mode: read(directory / f"{name}-{mode}.log") for mode in MODES}
    original_prefix = prefix(logs["control"][0], 3)
    for mode, (control, trial, _) in logs.items():
        need(all(r["role"] == role and r["seed"] == int(seed) and
                 r["policy"] == policy and r["boss_plan"] == boss_plan
                 for r in control), f"{name}: case mismatch")
        need(all(r["slot"] == 3 and r["mode"] == mode for r in trial), f"{name}: mode/slot mismatch")
        need(prefix(control, 3) == original_prefix, f"{name}: pre-III drift")
    deals = {mode: one(log[1], "deal") for mode, log in logs.items()}
    base = deals["control"]
    for deal in deals.values():
        need(all(deal[k] == base[k] for k in
                 ("role", "seed", "policy", "boss_plan", "slot", "target", "details", "save")),
             f"{name}: pre-selection drift")
    target = base["target"]
    need(target and target != "cursed_armory" and target in base["details"]["offered"] and
         base["details"]["chosen"] == target and card_type(target) == "tier_0_combat",
         f"{name}: target is not natural ordinary III")
    starts = {mode: rows(log[1], "battle_start") for mode, log in logs.items()}
    first = starts["control"][0]
    for mode, start in starts.items():
        need(start and start[0]["details"]["state"] == first["details"]["state"],
             f"{name}/{mode}: pre-battle build drift")
        a, b = first["actual"], start[0]["actual"]
        need(a["humans_and_pet"] == b["humans_and_pet"] and a["formation"] == b["formation"],
             f"{name}/{mode}: mounted actor or formation drift")
    carried = first["details"]["state"]
    mounted = {a["role"]: a for a in first["actual"]["humans_and_pet"]}
    need(set(carried["party"]).issubset(mounted) and
         all(math.isclose(mounted[r]["hp"], carried["hp"][r], abs_tol=1e-6)
             for r in carried["party"]), f"{name}: actual carried HP did not mount")
    frozen = starts["kennels"][0]["actual"]["enemy_units"]
    boosted = starts["kennels50"][0]["actual"]["enemy_units"]
    need(len(frozen) == len(boosted) == 3 and sum(r["resource"] == HOUND for r in frozen) == 2,
         f"{name}: roster")
    hp_keys = ("hp", "max_hp", "bar_max", "bar_hp")
    for before, after in zip(frozen, boosted, strict=True):
        need({k:v for k,v in before.items() if k not in hp_keys} ==
             {k:v for k,v in after.items() if k not in hp_keys}, f"{name}: changed enemy non-HP stat/position")
        factor = 1.5 if before["resource"] == HOUND else 1.0
        for key in hp_keys:
            need(math.isfinite(after[key]) and math.isclose(after[key], before[key]*factor, rel_tol=1e-6, abs_tol=1e-5),
                 f"{name}: {before['resource']} wrong {key}")
        need(math.isclose(after["hp"], after["max_hp"]) and math.isclose(after["bar_hp"], after["hp"]) and
             math.isclose(after["bar_max"], after["max_hp"]), f"{name}: incorrect health bar")
    for mode, percent in (("kennels", 0), ("kennels50", 50)):
        for row in rows(logs[mode][1], "battle_start") + rows(logs[mode][1], "battle_result"):
            # The resolver is scoped to the active card. A settled win must
            # release it immediately, while pending upgrades keep it active.
            settled = (row["kind"] == "battle_result" and row["details"]["won"] and
                       row["save"]["scene"] == TABLE)
            if settled:
                need(row["save"]["resolved"] == 3 and not row["save"]["active"] and
                     row["save"]["resolved_ids"].count(target) == 1 and
                     row["actual"]["hound_hp_percent"] == 0, f"{name}: stale pressure after payout")
            else:
                need(row["actual"]["hound_hp_percent"] == percent, f"{name}: live pressure guard lost")
        for start in starts[mode]:
            enemies = start["actual"]["enemy_units"]
            need(len(enemies) == 3 and sum(e["resource"] == HOUND for e in enemies) == 2,
                 f"{name}/{mode}: retry roster")
            # Same party compensation may change after a paid retry; measure ratios
            # only on the matched first fight, not on different post-payment builds.
            need(all(math.isclose(e["hp"], e["max_hp"]) and math.isclose(e["bar_max"], e["max_hp"])
                     and math.isclose(e["bar_hp"], e["hp"]) for e in enemies), "retry HP/bar mismatch")
    result = {"case": name, "slot": 3, "offered": base["details"]["offered"],
              "enemies": {mode: starts[mode][0]["actual"]["enemy_units"] for mode in MODES}}
    for mode, log in logs.items():
        result[mode] = check_route(*log, "control" if mode == "control" else "kennels", target)
        need(result[mode]["pre"]["actors"] == result["control"]["pre"]["actors"],
             f"{name}: mounted carry mismatch")
    result["metrics"] = {mode: individual(result[mode]) for mode in MODES}
    return result


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("log_dir", type=Path)
    parser.add_argument("out", type=Path)
    args = parser.parse_args()
    manifest = Path("docs/qa/combat_diversity_59/cases.txt").read_text().splitlines()
    prior = Path("docs/qa/combat_diversity_56/cases.txt").read_text().splitlines()
    need(manifest == [line for line in prior if line.endswith(" 3")] and len(manifest) == 9,
         "manifest must retain all nine prior natural III cases")
    cases = [line.split() for line in manifest]
    names = {f"{r[0]}-{r[1]}-{r[2]}-3-{mode}.log" for r in cases for mode in MODES}
    need(len(names) == 27 and {p.name for p in args.log_dir.glob("*.log")} == names, "missing/extra routes")
    pairs = [verify_case(args.log_dir, case) for case in cases]
    need({p["kennels"]["formation"] for p in pairs} == {0, 1}, "both layouts required")
    summary = {mode: aggregate(pairs, mode) for mode in MODES}
    summary["matched_pressure"] = {
        "higher_loss": sum(p["metrics"]["kennels50"]["initial_loss_pct"] > p["metrics"]["kennels"]["initial_loss_pct"]+1e-6 for p in pairs),
        "equal_loss": sum(math.isclose(p["metrics"]["kennels50"]["initial_loss_pct"], p["metrics"]["kennels"]["initial_loss_pct"], abs_tol=1e-6) for p in pairs),
        "lower_loss": sum(p["metrics"]["kennels50"]["initial_loss_pct"] < p["metrics"]["kennels"]["initial_loss_pct"]-1e-6 for p in pairs),
        "same_downstream_choices": {mode: sum(p[mode]["end"]["selected"][3:] == p["kennels"]["end"]["selected"][3:] for p in pairs) for mode in ("control", "kennels50")},
    }
    logs = [(args.log_dir / name).read_text() for name in sorted(names)]
    shutdown = {"objectdb_warning_logs":sum("ObjectDB instances were leaked at exit" in log for log in logs),
                "resource_warning_logs":sum("resources still in use at exit" in log for log in logs)}
    data = {"cases": pairs, "ordinary_pool": pool_snapshot(), "shutdown": shutdown, "summary": summary}
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")) + "\n")
    print("KENNELS_CAMPAIGN_PRESSURE PASS: 9/9 exact triples, 27 terminal routes; actual one-axis mount and checkpoint gates")
    print(json.dumps(summary, ensure_ascii=False, indent=2))
    print("SHUTDOWN " + json.dumps(shutdown))


if __name__ == "__main__":
    main()
