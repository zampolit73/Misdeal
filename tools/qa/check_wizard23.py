"""Compare paired 24 Hz WIZARD 2.3 event takes, Python 3.8+.

Usage: python3 tools/qa/check_wizard23.py BEFORE AFTER [--json]
Both directories must contain each story's play.log, motion.tsv, balance.tsv
and silhouette.tsv. All intervals are inclusive. Report raw side-specific
distances, not signed averages or ratios against near-stationary landmarks.
"""
import argparse
from itertools import combinations
import json
from math import acos, degrees, dist, isfinite
from pathlib import Path
import re


# Fixture: number of options and zero-based keyboard choice.
FIXTURES = {"candle_seller": (4, 0), "debtor_bones": (4, 0), "whispering_well": (3, 1)}
WINDOWS = {"deal": (0, 38), "gesture": (76, 107), "return": (108, 146)}
PIXELS = ("wristL", "wristR", "mantleL", "mantleR", "rimL", "rimR", "crown", "clasp")
JOINTS = {"shoulderL": 43, "shoulderR": 46, "elbowL": 1, "elbowR": 22}
EPS = .0002


def read_rows(folder, name, width):
    lines = (folder / name).read_text(encoding="utf-8").splitlines()
    if len(lines) != 160:
        raise ValueError(f"{name}: expected 160 rows, got {len(lines)}")
    rows = []
    for tick, line in enumerate(lines):
        row = list(map(float, line.split()))
        if len(row) != width or row[0] != tick or not all(map(isfinite, row)):
            raise ValueError(f"{name}: malformed row at tick {tick}")
        rows.append(row)
    return rows


def read_log(folder, story):
    text = (folder / "play.log").read_text(encoding="utf-8")
    if re.search(r"^\s*(?:ERROR:|SCRIPT ERROR|SHADER ERROR|OVERFLOW )", text, re.M):
        raise ValueError("engine or layout error in play.log")
    lines = text.splitlines()

    def one(key):
        matches = [line[len(key)+1:] for line in lines if line.startswith(key + " ")]
        if len(matches) != 1 or not matches[0].strip():
            raise ValueError(f"missing or repeated {key}")
        return matches[0]

    n, slot = FIXTURES[story]
    for key, expected in (("STORY", story + " live=true"), ("FRAMES", "0 159"),
                          ("RETURN", "res://scenes/table/table.tscn"), ("STORY_PASS", story)):
        if one(key) != expected:
            raise ValueError(f"expected {key} {expected}")
    route = {key: one(key) for key in ("TITLE", "RESULT", "RECEIPT", "TRAVEL")}
    route["OPTION"] = [s for s in lines if s.startswith("OPTION ")]
    if (len(route["OPTION"]) != n or not route["OPTION"][slot].startswith("OPTION false ")
            or not route["RESULT"].startswith(f"{story} {slot} ") or route["TRAVEL"] != "true"):
        raise ValueError("unexpected options, choice or travel")
    full, touched, flipped, gap, prop = one("CONTACT").split()
    mask = (1 << n) - 1
    rest = mask ^ (1 << slot)
    if (list(map(int, (full, touched, flipped))) != [mask, rest, rest]
            or not 0 <= float(gap) <= .012 or not 0 < float(prop) < float("inf")):
        raise ValueError("incorrect card contact or missing prop")
    contacts = {"deal": float(gap), "prop": float(prop)}
    if story == "debtor_bones" and one("DICE_ACTION") != "gamble_failure":
        raise ValueError("unexpected dice outcome")
    if story == "whispering_well":
        samples, lift = one("LIFT").split()
        if int(samples) != 22 or not 0 <= float(lift) <= .001:
            raise ValueError("expected two handle contacts per tick 135..145")
        contacts["lift"] = float(lift)
    # The two 2.3 camera runs must both include the final grip samples.
    name, gap, limit = one("ANCHOR").split()
    if name != story or limit != "limit=0.055" or not 0 <= float(gap) <= .055:
        raise ValueError("incorrect prop attachment")
    contacts["anchor"] = float(gap)
    if story == "whispering_well":
        carry, crank, a, b = one("WELL_SAMPLES").split()
        counts = [int(carry), int(crank)]
        contacts.update(carry=float(a), crank=float(b))
        if counts[0] < 12 or counts[1] < 20 or not all(0 <= float(x) <= .055 for x in (a, b)):
            raise ValueError("missing well grip or crank contact")
    else:
        counts = list(map(int, re.findall(r"-?\d+", one("CONTACT_SAMPLES"))))
        if len(counts) != 2 or min(counts) <= 0:
            raise ValueError("missing two-handed grip")
    route["samples"] = counts
    return route, contacts


def points(rows, start, size=3):
    return [r[start:start+size] for r in rows]


def span(path):
    """Greatest distance between two actual samples, independent of direction."""
    return max(dist(a, b) for a, b in combinations(path, 2))


def angle_span(quaternions):
    # Head and chest tracks are local orientations; q and -q represent
    # the same orientation. Normalize again after six-decimal export.
    unit = []
    for q in quaternions:
        norm = dist(q, (0, 0, 0, 0))
        unit.append(tuple(v/norm for v in q))
    dot = min(abs(sum(x*y for x, y in zip(a, b))) for a, b in combinations(unit, 2))
    return degrees(2*acos(min(dot, 1.)))


def steps(path):
    return [tuple(y-x for x, y in zip(a, b)) for a, b in zip(path, path[1:])]


def peak(path):
    return max((dist(a, b), tick) for tick, (a, b) in enumerate(zip(path, path[1:]), 1))


def joint_stats(path):
    speed, tick = peak(path)
    acceleration, end = peak(steps(path))
    return dict(span=span(path), step=speed, tick=tick, delta=acceleration, delta_tick=end+1)


def audit(folder, story):
    route, contacts = read_log(folder, story)
    motion = read_rows(folder, "motion.tsv", 49)
    pose = read_rows(folder, "balance.tsv", 29)
    screen = read_rows(folder, "silhouette.tsv", 17)
    length_error = 0.
    for i, row in enumerate(motion):
        mid = (row[43] + row[46]) / 2
        for j, k in ((1, 43), (22, 46)):
            upper = dist(row[k:k+3], row[j:j+3])
            fore = dist(row[j:j+3], row[j+3:j+6])
            length_error = max(length_error, abs(upper - 1.58), abs(fore - 1.36))
            if length_error > EPS or (row[j]-mid)*(row[k]-mid) <= 0:
                raise ValueError(f"invalid arm at tick {i}, column {j}, lengths {upper}, {fore}")
            if 78 <= i <= 104 and min(row[j+7:j+21:3]) < 1.108 - .000011:
                raise ValueError(f"finger below table at tick {i}")
        for j in (4, 11, 18, 25):
            if abs(dist(pose[i][j:j+4], (0, 0, 0, 0))-1) > EPS:
                raise ValueError(f"invalid balance quaternion at tick {i}, column {j}")
    joints = {name: joint_stats(points(motion, j)) for name, j in JOINTS.items()}
    for name, stats in joints.items():
        if name.startswith("elbow") and stats["step"] > 1.0:
            raise ValueError(f"{name} jump ending at {stats['tick']}")
    if story == "debtor_bones":
        for j in (1, 22):
            throw = motion[82:95]
            if (min(r[j+7] for r in throw) < 1.75 or peak(points(throw, j))[0] > .18
                    or peak(points(throw, j+3))[0] > .29 or peak(points(throw, j+6))[0] > .28):
                raise ValueError("broken dice transfer at ticks 82..94")
    windows = WINDOWS.copy()
    if story == "whispering_well":
        windows["lift"] = (127, 155)
    pixels = {phase: {name: span(points(screen[first:last+1], 1+2*i, 2))
                      for i, name in enumerate(PIXELS)}
              for phase, (first, last) in windows.items()}
    local = {name: span(points(pose, 1+7*i))
             for i, name in enumerate(("chest", "head", "shoulderL", "shoulderR"))}
    angles = {name: angle_span(points(pose, 4+7*i, 4)) for i, name in enumerate(local)}
    return route, motion, dict(contacts=contacts, length_error=length_error, joints=joints,
                               local_span=local, local_degrees=angles, screen_px=pixels)


def compare(before, after, story):
    route, old, a = audit(before / story, story)
    result, new, b = audit(after / story, story)
    for key, value in route.items():
        if result.get(key) != value:
            raise ValueError(f"{key} changed")
    if a["contacts"].keys() != b["contacts"].keys():
        raise ValueError("incomplete contact traces")
    for key in a["contacts"]:
        if abs(a["contacts"][key] - b["contacts"][key]) > EPS:
            raise ValueError(f"{key} contact changed")
    max_hand = 0.
    for tick, (x, y) in enumerate(zip(old, new)):
        for wrist in (4, 25):
            for j in range(wrist, wrist+18, 3):
                max_hand = max(max_hand, dist(x[j:j+3], y[j:j+3]))
                if max_hand > EPS:
                    raise ValueError(f"wrist/finger changed at tick {tick}, column {j}: {max_hand}")
    shifts = {}
    for name, j in JOINTS.items():
        delta = [tuple(y[k]-x[k] for k in range(j, j+3)) for x, y in zip(old, new)]
        shifts[name] = joint_stats(delta)
        shifts[name]["max_offset"] = max(dist(d, (0, 0, 0)) for d in delta)
        # Bound new single-frame movement relative to the control on the SAME
        # tick. An existing fast throw must not conceal a new snap elsewhere.
        limit = .12 if name.startswith("shoulder") else .20
        for key in ("step", "delta"):
            if shifts[name][key] > limit:
                tick = shifts[name]["tick" if key == "step" else "delta_tick"]
                raise ValueError(f"{name} added {key} {shifts[name][key]:.5f} > {limit} at tick {tick}")
    return dict(before=a, after=b, shift=shifts, max_hand_error=max_hand, result=result["RESULT"])


def show(story, data):
    a, b = data["before"], data["after"]
    print(story, data["result"], "max wrist/pad error", f"{data['max_hand_error']:.7f}",
          "max length error", f"{max(a['length_error'], b['length_error']):.7f}")
    print("  before -> after, world units and tick of peak at 24 Hz")
    for name in JOINTS:
        def describe(take):
            s = take["joints"][name]
            return (f"span {s['span']:.4f} step {s['step']:.4f}@{s['tick']} "
                    f"delta {s['delta']:.4f}@{s['delta_tick']}")
        print(f"  {name:10} {describe(a)} -> {describe(b)} offset {data['shift'][name]['max_offset']:.4f}")
    for section in ("contacts", "local_span", "local_degrees"):
        old, new = a[section], b[section]
        print(" ", section, " ".join(f"{k} {old[k]:.6f}>{new[k]:.6f}" for k in old))
    print("  960x540 px   " + " ".join(f"{name:>14}" for name in PIXELS))
    for phase, old in a["screen_px"].items():
        new = b["screen_px"][phase]
        print(f"  {phase:13}" + " ".join(f"{old[key]:6.2f}>{new[key]:7.2f}" for key in PIXELS))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("before", type=Path)
    parser.add_argument("after", type=Path)
    parser.add_argument("--json", action="store_true", help="emit one JSON document to stdout")
    args = parser.parse_args()
    reports = {}
    for story in FIXTURES:
        try:
            reports[story] = compare(args.before, args.after, story)
        except (OSError, ValueError) as error:
            parser.exit(1, f"FAIL {story}: {error}\n")
    if args.json:
        print(json.dumps(reports, ensure_ascii=False, indent=2, allow_nan=False))
    else:
        for story, report in reports.items():
            show(story, report)
        print("PASS 3 paired events, 160 ticks each")


if __name__ == "__main__":
    main()
