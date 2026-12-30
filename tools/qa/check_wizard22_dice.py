"""Check phase III of the Keeper's dice transfer against phase II at 24 Hz.

Run python3 tools/qa/check_wizard22_dice.py BEFORE AFTER after unpacking
the two sets of wizard22-anatomy.yml artifacts. Requires only Python 3.
"""
from argparse import ArgumentParser
from math import dist
from pathlib import Path

from check_wizard22_takes import collect, measure, take


STORY = "debtor_bones"


def transfer(rows, first, last):
    # Inclusive ticks, in hall coordinates. Index pad is the die/rim anchor.
    values = []
    for start in (1, 22):
        active = rows[first:last+1]
        peaks = []
        for k in (start, start+3, start+6):
            peaks.append(max(dist(a[k:k+3], b[k:k+3]) for a, b in zip(active, active[1:])))
        values.append((*peaks, min(row[start+7] for row in active)))
    return values


def check_throw(folder, rows, expected):
    if f"DICE_ACTION {expected}" not in (folder / "play.log").read_text(encoding="utf-8").splitlines():
        raise ValueError(f"Missing {expected} in {folder}")
    for elbow, wrist, index, height in transfer(rows, 82, 94):
        # Each hand must clear the resting die and never return to the
        # idle height between the top face and the lip of the cup.
        if height < 1.75 or elbow > .18 or wrist > .29 or index > .28:
            raise ValueError(f"Inspect {folder} transfer: {elbow} {wrist} {index} {height}")


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("before", type=Path)
    parser.add_argument("after", type=Path)
    args = parser.parse_args()
    before, after = collect(args.before), collect(args.after)
    if before.keys() != after.keys() or STORY not in after:
        raise ValueError("Different Act I inventories")
    for name in sorted(before):
        route, old = take(before[name])
        result, new = take(after[name])
        if route != result or len(result) < 5:
            raise ValueError(f"Changed outcome or return path in {name}")
        measure(new, True)
        if name != STORY:
            for a, b in zip(old, new):
                if any(dist(a[k:k+3], b[k:k+3]) > .0002 for k in range(1, 49, 3)):
                    raise ValueError(f"Unrelated hand motion changed in {name}")
            continue
        # The event overlay is separate from the hands dealing Tarot.
        # Before release and after the rim catch the poses must still agree.
        for i, (a, b) in enumerate(zip(old, new)):
            if 82 < i < 95:
                continue
            if any(dist(a[k:k+3], b[k:k+3]) > .0002 for k in range(1, 49, 3)):
                raise ValueError(f"Pose changed outside the transfer at tick {i}")
        check_throw(after[name], new, "gamble_failure")
        for label, rows in (("before", old), ("after", new)):
            for side, metrics in zip(("L", "R"), transfer(rows, 82, 94)):
                print(label, side, "elbow wrist index min_height", *(round(x, 5) for x in metrics))
    for case in range(1, 5):
        folder = after[STORY].parent / f"dice{case}"
        route, rows = take(folder, STORY)
        measure(rows, True)
        if not any(line.startswith(f"RESULT {STORY} {case % 4} ") for line in route):
            raise ValueError(f"Wrong choice in {folder}")
        if case == 4:
            check_throw(folder, rows, "gamble_success")
        elif case == 2:
            for _, _, _, height in transfer(rows, 91, 99):
                if height < 1.75:
                    raise ValueError("Lost the transfer after the dice broke")
    print("PASS 24 paired events and four additional dice outcomes")


if __name__ == "__main__":
    main()
