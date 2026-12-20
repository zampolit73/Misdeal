"""Compare paired Death Wager reports. CSV analysis never simulates a battle."""
import argparse
import csv
import json
import math
from pathlib import Path
import subprocess

FILES = ("docs/qa/wager_motion.csv", "docs/qa/wager_motion_extra.csv")
BASE = "ad63384eaa78491a9ec58dd1933e7d933e01ab01"


def parse(reports):
    rows = {}
    for report in reports:
        for row in csv.DictReader(report.splitlines()):
            key = tuple(row.get(k, "") for k in ("seed","hz","team","plan"))
            if key in rows or int(row["hz"]) not in (30,60,120):
                raise ValueError(f"bad pair {key}")
            rows[key] = row
    return rows


def compare(expected, candidate):
    if not expected or expected.keys() != candidate.keys():
        raise ValueError("missing or unmatched battles")
    issues, maxima = [], {}
    for key, row in candidate.items():
        prior = expected[key]
        hz = int(row["hz"])
        step = float(row["max_front_after"])
        if not math.isfinite(step) or step < 0 or step*hz > 840.15:
            issues.append((key, "step"))
        maxima[hz] = max(maxima.get(hz, 0), step)
        if any(prior[k] != row[k] for k in ("ticks","events","won","incoming","trace","event_hash")):
            issues.append((key, "simulation"))
        for name in ("hidden_after", "peak_pct_after", "jack_pct_after", "abrupt_steps_after"):
            value = float(row[name])
            if not math.isfinite(value) or not 0 <= value <= float(prior[name]) + .001:
                issues.append((key, name))
    return {"pairs": len(candidate), "max_step_px": maxima, "review": issues}


def assess(files=None, committed=False):
    baseline = parse([subprocess.check_output(["git","show", BASE+":"+p], text=True) for p in FILES])
    reports = ([subprocess.check_output(["git","show","HEAD:"+p], text=True) for p in FILES]
               if committed else [Path(f).read_text(encoding="utf-8-sig") for f in files or FILES])
    result = compare(baseline, parse(reports))
    print("FORGE_WAGER_REPORT", json.dumps(result))
    if result["review"]:
        raise ValueError("inspect regression before accepting new measurements")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("files", nargs="*")
    assess(parser.parse_args().files)
