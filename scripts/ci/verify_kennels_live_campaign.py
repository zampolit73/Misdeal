#!/usr/bin/env python3
"""Verify exact 5.11 natural F5 cohort; no fixture deck or QA battle override."""
import argparse
import hashlib
import json
import struct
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
    parser.add_argument("--candidate", action="store_true", help="strict warmed loader plus frozen supplemental routes")
    args = parser.parse_args()
    cases = [line.split() for line in Path("docs/qa/combat_diversity_511/cases.txt").read_text().splitlines()]
    need(len(cases) == 15 and sum(r[4] == "pass" for r in cases) == 6, "wrong frozen cases")
    if args.candidate:
        supplement = [line.split() for line in Path("docs/qa/combat_diversity_511/native_supplement.txt").read_text().splitlines()]
        need(len(supplement) == 15 and all(row[4] == "observe" for row in supplement), "wrong frozen supplement")
        cases += supplement
        need(len({(r,s,p) for r,s,p,_,_ in cases}) == 30, "duplicate candidate case")
    # Freeze all fifteen inputs in both modes. Headless also freezes their
    # outcomes. Native has an independent genuine outcome/coverage contract:
    # rendering/frame scheduling can change prior choices and actual offers.
    rows = []
    expected_paths = {f"{r}-{s}-{p}.log" for r,s,p,_,_ in cases}
    need({p.name for p in args.logs.glob("*.log")} == expected_paths, "missing or extra F5 case")
    for role, seed, policy, plan, outcome in cases:
        path = args.logs / f"{role}-{seed}-{policy}.log"
        raw = path.read_bytes()
        lines = raw.decode("utf-8").splitlines()
        errors = [l for l in lines if any(e in l for e in ("SCRIPT ERROR", "Parse Error", "Assertion failed", "KENNELS_LIVE_FAIL", "KENNELS_PAIR_ART_FAIL", "KENNELS_LIVING_FAIL", "Shader compilation failed")) or (l.startswith("ERROR:") and "resources still in use at exit" not in l)]
        need(not errors, f"{path}: unexpected error {errors[:3]}")
        possible = {"KENNELS_LIVE_PASS ": "pass", "KENNELS_LIVE_NO_OFFER ": "none"}
        terminal = [(possible[m], json.loads(l[len(m):])) for l in lines for m in possible if l.startswith(m)]
        need(len(terminal) == 1 and not any(l.startswith("KENNELS_LIVE_EARLY_END ") for l in lines), f"{path}: expected exactly one genuine terminal outcome")
        observed, row = terminal[0]
        if args.native or args.candidate:
            outcome = observed
        else:
            need(observed == outcome, f"{path}: frozen headless outcome {outcome}, observed {observed}")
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
        if args.candidate:
            need(path.with_suffix(".exit").read_text().strip() == "0", f"{path}: candidate process failed")
            warm = [json.loads(l.removeprefix("KENNELS_SCRIPT_WARM ")) for l in lines if l.startswith("KENNELS_SCRIPT_WARM ")]
            scene_paths = [r["path"] for r in control if r["kind"] == "scene"]
            need(scene_paths[:1] == ["res://scenes/main/main.tscn"] and warm and [r["scene"] for r in warm] == scene_paths[1:], f"{path}: incomplete warm transition ledger")
            need(all(r["loaded"] and not r["subthreads"] and r["scripts"] > 0 and r["prepare_us"] >= 0 and r["threaded_wait_us"] >= 0 for r in warm), f"{path}: wrong warm mode or dependency ledger")
            drained = [json.loads(l.removeprefix("QA_EXIT_DRAIN ")) for l in lines if l.startswith("QA_EXIT_DRAIN ")]
            end_index = next(i for i,l in enumerate(lines) if any(l.startswith(m) for m in possible))
            need(len(drained) == 1 and drained[0]["wall_ms"] == 2000 and drained[0]["voices"] >= 0 and not any(l.startswith("CONTROL ") for l in lines[end_index+1:]) and any(l.startswith("QA_EXIT_DRAIN ") for l in lines[end_index+1:]), f"{path}: missing terminal drain or later gameplay")
            presses = [json.loads(l.removeprefix("KENNELS_NATIVE_PRESS ")) for l in lines if l.startswith("KENNELS_NATIVE_PRESS ")]
            if args.native and outcome == "pass":
                target_frame = deals[-1]["frame"]
                actions = [r for r in control if r["frame"] >= target_frame and r["kind"] in ("deal","battle_start","battle_continue","reward","reward_receipt","kennels_live_continue","last_deal_accept","defeat_end")]
                need([(r["kind"],r["button"]) for r in actions] == [(p["action"],p["button"]) for p in presses], f"{path}: real pointer input ledger differs")
                need(len(presses) >= 6 and [p["index"] for p in presses] == list(range(1,len(presses)+1)), f"{path}: incomplete actual pointer input")
                need(all(sum((x-y)**2 for x,y in zip(p["point"],p["actual"],strict=True)) <= 1.0001 for p in presses), f"{path}: pointer not on actual control")
            else:
                need(not presses, f"{path}: unexpected native input receipt")
            row["native_presses"] = len(presses)
            row["warm_transitions"] = len(warm)
            row["max_prepare_us"] = max(r["prepare_us"] for r in warm)
        if args.native:
            captures = args.logs.parent / "screenshots" / path.stem
            actual = sorted(captures.glob("*.png"))
            expected = ["01_table.png", "02_battle.png", "03_result.png", "04_reward.png", "05_table_after.png"] if outcome == "pass" else []
            need([p.name for p in actual] == expected, f"{path}: missing or unexpected actual native captures")
            hashes = {}
            for png in actual:
                data = png.read_bytes()
                need(len(data) > 24 and data[:8] == b"\x89PNG\r\n\x1a\n" and data[12:16] == b"IHDR" and struct.unpack(">II", data[16:24]) == (1280,720), f"{png}: incorrect native PNG dimensions")
                hashes[png.name] = hashlib.sha256(data).hexdigest()
            need(len(set(hashes.values())) == len(hashes), f"{path}: duplicate native frames")
            row["native_capture_sha256"] = hashes
        row["outcome"] = outcome
        row["log_sha256"] = hashlib.sha256(raw).hexdigest()
        row["teardown_objectdb_warning"] = any("ObjectDB instances were leaked" in l for l in lines)
        row["teardown_resource_warning"] = any("resources still in use" in l for l in lines)
        rows.append(row)
    passed = [r for r in rows if r["outcome"] == "pass"]
    coverage = len(passed) >= 6 and {r["role"] for r in passed} == {"knight","ranger","mage"} and {r["formation"] for r in passed} == {0,1} and {r["slot"] for r in passed} == {3,4}
    diagnostics_clean = not any(r["teardown_objectdb_warning"] or r["teardown_resource_warning"] for r in rows)
    result = {"mode":"native" if args.native else "headless", "candidate":args.candidate, "coverage":coverage, "engine_exit_clean":diagnostics_clean, "actual_routes":len(rows),"target_wins":len(passed),"not_offered":len(rows)-len(passed),"checks":sum(r["checks"] for r in rows),"native_presses":sum(r.get("native_presses",0) for r in rows),"rows":rows}
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(result, indent=2, ensure_ascii=False)+"\n")
    print("KENNELS_LIVE_COHORT_RESULT", json.dumps({k:v for k,v in result.items() if k != "rows"}))
    need(len(passed) >= 6, "minimum six genuine target victories")
    need(coverage, "both slots/layouts and all protagonists required")
    if args.candidate:
        need(diagnostics_clean, "candidate engine exit diagnostics present")
    print("KENNELS_LIVE_COHORT_PASS", json.dumps({k:v for k,v in result.items() if k != "rows"}))


if __name__ == "__main__":
    main()
