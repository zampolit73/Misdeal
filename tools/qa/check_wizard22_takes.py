"""Audit paired event recordings from wizard22-anatomy.yml, using just Python 3.

Unpack each side's eight camera artifacts into its own directory.
Run python3 tools/qa/check_wizard22_takes.py BEFORE AFTER
Use --weight only when comparing WIZARD 2.2 stage I to stage II.
"""
from math import dist, isfinite
from pathlib import Path
import argparse
import re


def take(folder, event=None):
    name = event or folder.name
    log = (folder / "play.log").read_text(encoding="utf-8")
    if f"STORY_PASS {name}" not in log or "RETURN res://scenes/table/table.tscn" not in log:
        raise ValueError(f"Unfinished {folder}")
    if re.search(r"^(?:ERROR:|SCRIPT ERROR|SHADER ERROR)", log, re.M):
        raise ValueError(f"Engine error in {folder}")
    path = folder / ("alternate.tsv" if event else "motion.tsv")
    route = re.findall(r"^(?:TITLE|RESULT|RECEIPT|TRAVEL|RETURN) .*$", log, re.M)
    rows = [list(map(float, line.split())) for line in
            path.read_text().splitlines()]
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


# Windows span the active hand's approach or release at 24 Hz.
# Keep the card collection outside the object comparison.
GESTURES = {
    "gravedigger_shop": (1, 77, 87),
    "unsent_letters": (1, 77, 86),
    "last_signal": (0, 94, 105),
    "whispering_well": (0, 104, 111),
    "moon_seal": (0, 90, 99),
    "faceless_card": (1, 100, 109),
}


def weight_transfer(folder, old, new):
    pose = [list(map(float, line.split())) for line in
            (folder / "balance.tsv").read_text().splitlines()]
    if len(pose) != len(new) or any(len(row) != 29 or row[0] != i or
                                   not all(map(isfinite, row)) for i, row in enumerate(pose)):
        raise ValueError("Missing or malformed balance data")
    # The root is in rig space. Shoulder samples from motion.tsv are in the hall.
    chest = max(dist(row[1:4], pose[76][1:4]) for row in pose[77:110])
    shoulder = max(dist(a[k:k+3], b[k:k+3]) for a, b in zip(old, new) for k in (43, 46))
    if chest < 0.001 or shoulder < 0.001:
        raise ValueError("Missing chest or shoulder motion")
    for k in (43, 46):
        if dist(old[-1][k:k+3], new[-1][k:k+3]) > 0.0002:
            raise ValueError("Shoulder did not return to the base pose")
    result = f"{chest:.5f},{shoulder:.5f}"
    if folder.name not in GESTURES:
        # The other 18 scenes should retain the original wrist and pad paths.
        for a, b in zip(old, new):
            for k in range(4, 43, 3):
                if k != 22 and dist(a[k:k+3], b[k:k+3]) > 0.0002:
                    raise ValueError(f"Grip moved at tick {a[0]:g}")
        return result + ",,"
    hand, first, last = GESTURES[folder.name]
    start = 1 + 21 * hand
    for motion in (old, new):
        points = [row[start:start+3] for row in motion[first:last+1]]
        peak = max(dist(a, b) for a, b in zip(points, points[1:]))
        result += f",{peak:.5f}"
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("before", type=Path)
    parser.add_argument("after", type=Path)
    parser.add_argument("--weight", action="store_true", help="Check the stage II actor and focus windows")
    args = parser.parse_args()
    before, after = collect(args.before), collect(args.after)
    if before.keys() != after.keys():
        raise ValueError("Different event sets")
    if args.weight:
        for slot, outcome in ((1, 'read'), (2, 'passed')):
            folder = after["unsent_letters"].parent / f"mail{slot}"
            route, rows = take(folder, "unsent_letters")
            if not any(line.startswith(f"RESULT unsent_letters {slot} ") and
                       f" {outcome} " in line for line in route):
                raise ValueError(f"Wrong letter slot in {folder}")
            measure(rows, True)
    columns = "event,old_forearm_pct,new_forearm_pct,old_elbow_step,new_elbow_step,max_length_error"
    if args.weight:
        columns += ",chest_range,shoulder_shift,focus_before,focus_after"
    print(columns)
    for story in sorted(before):
        a, old = take(before[story])
        b, new = take(after[story])
        if a != b or len(a) < 5:
            raise ValueError(f"Different outcome or receipt for {story}")
        try:
            p, u, _ = measure(old, False)
            q, v, e = measure(new, True)
            extra = ',' + weight_transfer(after[story], old, new) if args.weight else ''
        except ValueError as exc:
            raise ValueError(f"{story}: {exc}") from exc
        print(f"{story},{p:.5f},{q:.5f},{u:.5f},{v:.5f},{e:.8f}{extra}")


if __name__ == "__main__":
    main()

