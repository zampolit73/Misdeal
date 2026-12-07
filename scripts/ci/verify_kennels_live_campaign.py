#!/usr/bin/env python3
"""Verify exact 5.11 natural F5 cohort; no fixture deck or QA battle override."""
import argparse
import hashlib
import json
from pathlib import Path

CARD = "cursed_kennels"
BATTLE = "res://scenes/battle/cursed_kennels/battle.tscn"


def need(ok, message):
    if not ok:
        raise AssertionError(message)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("logs", type=Path)
    parser.add_argument("out", type=Path)
    parser.add_argument("--native", action="store_true")
    args = parser.parse_args()
    cases = [line.split() for line in Path("docs/qa/combat_diversity_511/cases.txt").read_text().splitlines()]
    need(len(cases) == 15 and sum(r[4] == "pass" for r in cases) == 6, "wrong frozen cases")
    if args.native:
        cases = [r for r in cases if r[4] == "pass"]
    rows = []
    expected_paths = {f"{r}-{s}-{p}.log" for r,s,p,_,_ in cases}
    need({p.name for p in args.logs.glob("*.log")} == expected_paths, "missing or extra F5 case")
    for role, seed, policy, plan, outcome in cases:
        path = args.logs / f"{role}-{seed}-{policy}.log"
        raw = path.read_bytes()
        lines = raw.decode("utf-8").splitlines()
        errors = [l for l in lines if any(e in l for e in ("SCRIPT ERROR", "Parse Error", "Assertion failed", "KENNELS_LIVE_FAIL", "KENNELS_PAIR_ART_FAIL", "KENNELS_LIVING_FAIL", "Shader compilation failed")) or (l.startswith("ERROR:") and "resources still in use at exit" not in l)]
        need(not errors, f"{path}: unexpected error {errors[:3]}")
        marker = "KENNELS_LIVE_PASS " if outcome == "pass" else "KENNELS_LIVE_NO_OFFER "
        matches = [json.loads(l[len(marker):]) for l in lines if l.startswith(marker)]
        need(len(matches) == 1, f"{path}: expected exactly one {outcome} outcome")
        row = matches[0]
        need((row["role"], row["seed"], row["policy"]) == (role, int(seed), policy), "case identity")
        control = [json.loads(l[8:]) for l in lines if l.startswith("CONTROL ")]
        need(control and all((r["role"], r["seed"], r["policy"], r["boss_plan"]) == (role, int(seed), policy, plan) for r in control), "control identity")
        need(not any(r["kind"] == "historical_pool" or (r["kind"] == "scene" and "/scenes/dev/" in r["path"]) for r in control), "not the live ordinary pool/scene")
        deals = [r for r in control if r["kind"] == "deal"]
        need(all(CARD not in r["offered"] for r in deals if r["slot"] < 3), "early Kennels offer")
        need([r["chosen"] for r in deals] == row["selected"] and [r["slot"] for r in deals] == list(range(1, len(deals)+1)), "actual sequential decisions")
        if outcome == "pass":
            need(row["slot"] in (3,4) and row["selected"][-1] == CARD and row["selected"].count(CARD) == 1 and len(deals) == row["slot"], "actual chosen slot")
            need(row["offered"] == deals[-1]["offered"] and CARD in row["offered"] and row["resume_reward"] and row["resume_table"], "natural offer and Continue")
            need(any(r["kind"] == "scene" and r["path"] == BATTLE for r in control), "missing canonical battle")
            need(len([r for r in control if r["kind"] == "kennels_live_continue"]) == 2, "actual reward/table Continue actions")
            attempts = row["evidence"]["attempts"]
            need(attempts and attempts[-1]["won"] and all(0 <= r["lunge_hits"] <= r["contacts"] <= r["launches"] <= r["warnings"] for r in attempts), "actual sequential lunge result")
        else:
            need(len(deals) == 4 and all(CARD not in r["offered"] for r in deals), "no-offer run must actually resolve first four slots")
        row["outcome"] = outcome
        row["log_sha256"] = hashlib.sha256(raw).hexdigest()
        row["teardown_objectdb_warning"] = any("ObjectDB instances were leaked" in l for l in lines)
        row["teardown_resource_warning"] = any("resources still in use" in l for l in lines)
        rows.append(row)
    passed = [r for r in rows if r["outcome"] == "pass"]
    need({r["role"] for r in passed} == {"knight","ranger","mage"} and {r["formation"] for r in passed} == {0,1} and {r["slot"] for r in passed} == {3,4}, "both slots/layouts and all protagonists required")
    result = {"mode":"native" if args.native else "headless", "actual_routes":len(rows),"target_wins":len(passed),"not_offered":len(rows)-len(passed),"checks":sum(r["checks"] for r in rows),"rows":rows}
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(result, indent=2, ensure_ascii=False)+"\n")
    print("KENNELS_LIVE_COHORT_PASS", json.dumps({k:v for k,v in result.items() if k != "rows"}))


if __name__ == "__main__":
    main()
