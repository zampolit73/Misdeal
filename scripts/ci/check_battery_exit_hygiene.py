#!/usr/bin/env python3
"""6.9j: compare real route/probe receipts independently of engine teardown.
Never accept a leak, replace a frozen holdout, or infer a root cause from counts.
"""
import hashlib
import json
import re
import sys
from pathlib import Path

ROOT = Path("docs/qa/combat_diversity_69j")


def canonical_receipts(path):
    groups = {}
    for line in path.read_text().splitlines():
        marker, _, payload = line.partition(" ")
        if marker.startswith("BATTERY_"):
            groups.setdefault(marker, []).append(json.loads(payload))
        elif marker == "CONTROL":
            item = json.loads(payload)
            if item["kind"] == "summary":
                # Frame count is presentation scheduling, not the terminal state.
                item.pop("frame")
                groups.setdefault("CONTROL_SUMMARY", []).append(item)
    return {key: {"count": len(values), "sha256": hashlib.sha256(
        json.dumps(values, sort_keys=True, ensure_ascii=False,
                   separators=(",", ":")).encode()).hexdigest()}
            for key, values in sorted(groups.items())}


def scan(path, code, mode):
    text = path.read_text()
    receipts = canonical_receipts(path)
    terminal = "BATTERY_PROBE" if mode == "probe" else "CONTROL_SUMMARY"
    complete = receipts.get(terminal, {}).get("count") == 1
    if mode == "probe":
        complete = complete and "BATTERY_PREP" not in receipts
    else:
        complete = complete and all(k in receipts for k in (
            "BATTERY_TRIAL", "BATTERY_RNG_RECEIPT", "BATTERY_PREP",
            "BATTERY_PREP_JOURNAL", "BATTERY_ENEMY_ATTACKS"))
    lines = text.splitlines()
    runtime = [line for line in lines if re.search(
        r"^(ERROR:|SCRIPT ERROR:)|Parse Error|Assertion failed|BATTERY_PREPARATION_FAIL", line)
        and "resources still in use at exit" not in line]
    teardown = [line for line in lines if re.search(
        r"ObjectDB instances were leaked at exit|resources still in use at exit|Leaked instance:|Resource still in use:", line)]
    return {"exit_code": code, "complete": complete, "runtime_errors": runtime,
            "teardown_lines": teardown, "receipts": receipts,
            "sha256": hashlib.sha256(path.read_bytes()).hexdigest()}


def review(directory, case, mode):
    archive = json.loads((ROOT / "reference_receipts.json").read_text())
    runs = {label: scan(directory / f"{label}.log",
                        int((directory / f"{label}.exit").read_text()), mode)
            for label in ("ordinary", "verbose")}
    a, b = runs.values()
    paired = a["receipts"] == b["receipts"]
    expected = archive[case]
    archived = all(x["receipts"] == expected for x in runs.values())
    clean = all(x["exit_code"] == 0 and x["complete"] and not x["runtime_errors"]
                and not x["teardown_lines"] for x in runs.values())
    result = {"case": case, "mode": mode, "paired": paired,
              "archived_match": archived, "engine_exit_clean": clean, "runs": runs}
    (directory / "review.json").write_text(json.dumps(result, indent=2, ensure_ascii=False) + "\n")
    print("BATTERY69J_EXIT", case, "paired", paired, "archive", archived, "clean", clean)
    for label, run in runs.items():
        print(label, "exit", run["exit_code"], "terminal", run["complete"],
              "runtime_errors", len(run["runtime_errors"]), "teardown_lines", len(run["teardown_lines"]))
    return 0 if clean and paired and archived else 1


if __name__ == "__main__":
    sys.exit(review(Path(sys.argv[1]), sys.argv[2], sys.argv[3]))
