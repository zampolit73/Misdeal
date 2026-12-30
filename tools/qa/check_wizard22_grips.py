"""Compare WIZARD 2.2 IV with the previous Act I recordings at 24 Hz.

Unzip the eight numbered artifacts per run under separate folders. Run
python3 tools/qa/check_wizard22_grips.py BEFORE AFTER [--footage ORIGINAL]
The AFTER run uses [grips]. ORIGINAL, when set, supplies the older camera takes.
"""
from argparse import ArgumentParser
from math import dist
from pathlib import Path
import re

from check_wizard22_takes import collect, measure, take


# Event, inclusive ticks around the gesture, screen-right joint, number of choices.
# The fixed input at tick 76 gives identical windows for each pair.
CASES = {
    "borrowed_boots": (76, 84, 25, 3),
    "candle_seller": (80, 102, 22, 4),
    "curse_forge": (100, 108, 25, 4),
}


def peaks(rows, start, end, index):
    """Maximum displacement and change of displacement over adjacent samples."""
    points = [r[index:index + 3] for r in rows[start:end + 1]]
    steps = [tuple(y-x for x, y in zip(a, b)) for a, b in zip(points, points[1:])]
    return (max(dist(a, b) for a, b in zip(points, points[1:])),
            max(dist(a, b) for a, b in zip(steps, steps[1:])))


def contact(folder, name, slot):
    log = (folder / "play.log").read_text(encoding="utf-8")
    if slot and f"GRIP_SLOT {name} {slot}" not in log.splitlines():
        raise ValueError(f"Wrong fixture in {folder}")
    if not re.search(rf"^RESULT {name} {slot} ", log, re.M):
        raise ValueError(f"Wrong option in {folder}")
    pair = re.search(r"^CONTACT_SAMPLES \[(\d+), (\d+)\]", log, re.M)
    anchor = re.search(rf"^ANCHOR {name} (\S+)", log, re.M)
    if not pair or min(map(int, pair.groups())) < 16:
        raise ValueError(f"Short contact in {folder}")
    if not anchor or not 0 <= float(anchor[1]) <= .003:
        raise ValueError(f"Lost contact in {folder}")
    return float(anchor[1])


def same_motion(name, a, b, comparison, skip_elbow=False):
    for tick in comparison:
        if any(dist(a[tick][i:i+3], b[tick][i:i+3]) > .0002 for i in range(1, 49, 3)
               if i != 22 or not skip_elbow):
            raise ValueError(f"Unexpected pose change in {name} at {tick}")


def check_snuffer(rows, slot):
    # From tick 81 through 101 the index tracks the rigid bell at the
    # handle's (0.54, 0.409, 0) fitting. Check the footprint under the lip.
    bell = [(r[28]-.54, r[29]-.409, r[30]) for r in rows[81:102]]
    if dist(bell[8][::2], ((slot-1)*.794, -1.623)) > .002:
        raise ValueError("Bell misses its candle at extinguish time")
    for other, height in enumerate((.463, .532, .384)):
        if slot == other:
            continue
        # Include wax drips above the stick. Interpolating 24 Hz samples
        # is a regression guard, not a test of every rendered triangle.
        axis = ((other-1)*.794, -1.623)
        top = 1.545 + 1.12*height
        for a, b in zip(bell, bell[1:]):
            for j in range(11):
                x, y, z = (p + (q-p)*j/10 for p, q in zip(a, b))
                if y <= top and dist((x, z), axis) < .390:
                    raise ValueError(f"Inspect snuffer at {other}, choice {slot}")


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("before", type=Path)
    parser.add_argument("after", type=Path)
    parser.add_argument("--footage", type=Path)
    args = parser.parse_args()
    before, after = collect(args.before), collect(args.after)
    if before.keys() != after.keys() or not CASES.keys() <= after.keys():
        raise ValueError("Different Act I inventories")
    gaps = []
    for name in sorted(before):
        route, old = take(before[name])
        result, new = take(after[name])
        if route != result or len(result) != 5:
            raise ValueError(f"Changed outcome or return path in {name}")
        measure(new, True)
        if name not in CASES:
            same_motion(name, old, new, range(156))
            continue
        # Only the elbow opens earlier to accommodate the boot shaft.
        # Wrist, shoulder and all card contacts must still agree.
        same_motion(name, old, new, [*range(77), *range(109, 156)], name == "borrowed_boots")
        same_motion(name, old, new, range(119, 156))
        start, end, joint, count = CASES[name]
        a, b = peaks(old, start, end, joint), peaks(new, start, end, joint)
        print(name, start, end, "step and second difference", a, "->", b)
        if b[0] >= a[0] * .90 or b[1] >= a[1] * .85:
            raise ValueError(f"Inspect {name} transfer")
        if name == "borrowed_boots":
            if min(row[23] for row in new[85:98]) < 2.60:
                raise ValueError("Elbow too low to clear the boot during payment")
            if peaks(new, 76, 108, 22)[0] > .36:
                raise ValueError("Check elbow lead over the boot cuff")
            # Retain the upward approach all the way through the pickup.
            if min(new[i+1][29]-new[i][29] for i in range(76, 84)) < -.005:
                raise ValueError("Index dips at the purse")
        if name == "candle_seller":
            check_snuffer(new, 0)
        gaps.append(contact(after[name], name, 0))
        for slot in range(1, count):
            extra = list(args.after.rglob(f"{name}_{slot}/alternate.tsv"))
            if len(extra) != 1:
                raise ValueError(f"Expected a single {name} alternate for {slot}")
            folder = extra[0].parent
            receipt, rows = take(folder, name)
            if len(receipt) != 5:
                raise ValueError(f"Incomplete route for {folder}")
            measure(rows, True)
            if name == "candle_seller" and slot < 3:
                check_snuffer(rows, slot)
            gaps.append(contact(folder, name, slot))
        if args.footage:
            earlier = args.footage / name
            if take(earlier)[0] != route:
                raise ValueError(f"Wrong footage outcome for {name}")
            for trace in ("motion.tsv", "balance.tsv"):
                if (earlier / trace).read_bytes() != (before[name] / trace).read_bytes():
                    raise ValueError(f"Different baseline in {name}/{trace}")
    print(f"PASS 24 routes, {len(gaps)} choices, largest anchor error {max(gaps):.8f}")


if __name__ == "__main__":
    main()
