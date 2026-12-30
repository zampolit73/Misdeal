"""Audit paired event recordings from wizard22-anatomy.yml, using just Python 3.

Unpack each side's eight camera artifacts into its own directory.
Run python3 tools/qa/check_wizard22_takes.py BEFORE AFTER
"""
from math import dist, isfinite
from pathlib import Path
import argparse
import re


def take(folder):
    log = (folder / "play.log").read_text(encoding="utf-8")
    if f"STORY_PASS {folder.name}" not in log or "RETURN res://scenes/table/table.tscn" not in log:
        raise ValueError(f"Unfinished {folder}")
    route = re.findall(r"^(?:TITLE|RESULT|RECEIPT|TRAVEL|RETURN) .*$", log, re.M)
    rows = [list(map(float, line.split())) for line in
            (folder / "motion.tsv").read_text().splitlines()]
    if len(rows) != 156 or any(len(row) != 49 or row[0] != i or
                               not all(map(isfinite, row)) for i, row in enumerate(rows)):
        raise ValueError(f"Malformed motion data in {folder}")
    return route, rows


def measure(rows, check):
    error = jump = spread = 0.0
    for hand in range(2):
        offset = 1 + 21 * hand
        root = 43 + 3 * hand
        upper, fore = [], []
        last = None
        for frame, row in enumerate(rows):
            shoulder = row[root:root + 3]
            elbow = row[offset:offset + 3]
            wrist = row[offset + 3:offset + 6]
            upper.append(dist(shoulder, elbow))
            fore.append(dist(elbow, wrist))
            if last is not None:
                jump = max(jump, dist(elbow, last))
            last = elbow
            if not check:
                continue
            error = max(error, abs(upper[-1] - 1.58), abs(fore[-1] - 1.36))
            if (elbow[0] - (row[43] + row[46]) * 0.5) * (2 * hand - 1) <= 0:
                raise ValueError(f"Elbow crossed midline at {frame}")
            if 78 <= frame <= 104 and min(row[offset+7:offset+21:3]) < 1.108 - 0.000011:
                raise ValueError(f"Finger below the table at {frame}")
        spread = max(spread, max(fore) / min(fore) - 1)
    if check and (error > 0.0001 or jump > 1.0):
        raise ValueError(f"Inspect arm length error {error} or elbow step {jump}")
    return spread * 100, jump, error


def collect(root):
    files = list(root.rglob("motion.tsv"))
    result = {p.parent.name: p.parent for p in files}
    if len(result) != 24 or len(files) != 24:
        raise ValueError(f"Expected 24 unique events under {root}")
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("before", type=Path)
    parser.add_argument("after", type=Path)
    args = parser.parse_args()
    before, after = collect(args.before), collect(args.after)
    if before.keys() != after.keys():
        raise ValueError("Different event sets")
    print("event,old_forearm_pct,new_forearm_pct,old_elbow_step,new_elbow_step,max_length_error")
    for story in sorted(before):
        a, old = take(before[story])
        b, new = take(after[story])
        if a != b or len(a) < 5:
            raise ValueError(f"Different outcome or receipt for {story}")
        try:
            p, u, _ = measure(old, False)
            q, v, e = measure(new, True)
        except ValueError as exc:
            raise ValueError(f"{story}: {exc}") from exc
        print(f"{story},{p:.5f},{q:.5f},{u:.5f},{v:.5f},{e:.8f}")


if __name__ == "__main__":
    main()

