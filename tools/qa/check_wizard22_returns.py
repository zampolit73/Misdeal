"""Compare the IV and V [grips] runs of wizard22-anatomy.yml.
Unpack the eight numbered archives of each run into its own directory, then
run python3 tools/qa/check_wizard22_returns.py BEFORE AFTER (Python 3).
"""
from argparse import ArgumentParser
from math import ceil, dist, floor, isfinite
from pathlib import Path
from statistics import median

from check_wizard22_dice import check_throw
from check_wizard22_takes import collect, measure, take


def inventory(root):
    scenes = {name: (path, None) for name, path in collect(root).items()}
    for name, count in (("borrowed_boots", 3), ("candle_seller", 4), ("curse_forge", 4)):
        for slot in range(1, count):
            key = f"{name}_{slot}"
            files = list(root.rglob(f"{key}/alternate.tsv"))
            if len(files) != 1:
                raise ValueError(f"Missing or duplicated alternate {key}")
            scenes[key] = (files[0].parent, name)
    return scenes


def layout(path):
    log = (path / "play.log").read_text(encoding="utf-8").splitlines()
    mask = next(line.split() for line in log if line.startswith("CONTACT "))
    slot = int(next(line.split()[2] for line in log if line.startswith("RESULT ")))
    full, touched, flipped = map(int, mask[1:4])
    gap = float(mask[4])
    if full not in (7, 15) or touched != flipped or touched != (full ^ (1 << slot)):
        raise ValueError(f"Incorrect hands at {path}")
    if not isfinite(gap) or not 0 <= gap <= .012:
        raise ValueError(f"Contact error {path}")
    counts = [1, 1]
    if full == 15:
        # The opposite hand collects two cards in a four-card spread.
        counts[int(slot < 2)] += 1
    return counts, slot


def peak(rows, start, column, order=1):
    points = [r[column:column+3] for r in rows[start:]]
    if order == 2:
        points = [tuple(y-x for x, y in zip(a, b)) for a, b in zip(points, points[1:])]
    return max(dist(a, b) for a, b in zip(points, points[1:]))


def compare(before, after):
    path, _ = after
    route, old = take(*before)
    result, new = take(*after)
    counts, slot = layout(path)
    if result != route or len(route) != 5 or (counts, slot) != layout(before[0]):
        raise ValueError(f"Changed choice or route in {path}")
    measure(new, True)
    if path.name == "debtor_bones":
        check_throw(path, new, "gamble_failure")
    stats = []
    for hand, layers in enumerate(counts):
        j = 1+21*hand
        # Confirmed at tick 76. The first stack is laid down 0.69 s into
        # the 1.32 s return, with the screen-right hand 75 ms behind.
        first = 1.32 + .075*hand + .69
        final = first + .72*(layers-1)
        start = 76 + floor(24*final)
        # Stop measuring the card release once the hand is free.
        # The well and altar are carried off in a separate gesture.
        end = 76 + ceil(24*(final + (.305 if layers == 1 else .230)))
        level = 1.18 + .036*(layers-1)
        for tick, (a, b) in enumerate(zip(old, new)):
            t = (tick-76)/24
            # Only free travel may change. The second card must still
            # meet the same fingers on press, peel and flip.
            if t <= first or first+.20 <= t <= final:
                for k in range(j, j+21, 3):
                    if dist(a[k:k+3], b[k:k+3]) > .0002:
                        raise ValueError(f"Changed held pose {path} {hand} {tick}")
            if dist(a[43:46], b[43:46]) > .0002 or dist(a[46:49], b[46:49]) > .0002:
                raise ValueError(f"Shoulder drift {path} {tick}")
            if t >= final:
                low = min(b[j+7:j+21:3])
                if low < level-.0001 or (tick == len(new)-1 and abs(low-level) > .0001):
                    raise ValueError(f"Palm off stack {path} {hand} {tick}")
            if tick >= end:
                # The original wrist and all five pads must follow their
                # original paths, shifted only by the stack's support.
                lift = max(0, level-min(a[j+7:j+21:3]))
                for k in range(j+3, j+21, 3):
                    expected = (a[k], a[k+1]+lift, a[k+2])
                    if dist(expected, b[k:k+3]) > .0002:
                        raise ValueError(f"Changed follow-up {path} {hand} {tick}")
        # Peak step of index, index second difference, elbow and wrist.
        metrics = ((j+6, 1), (j+6, 2), (j, 1), (j+3, 1))
        values = [tuple(peak(rows[:end+1], start, col, n) for col, n in metrics)
                  for rows in (old, new)]
        (a, da, old_elbow, old_wrist), (b, db, elbow, wrist) = values
        if (b > .46 or b >= .75*a or db >= .80*da or elbow > .30
                or elbow >= old_elbow or wrist >= old_wrist):
            raise ValueError(f"Inspect release {path} {hand} {values}")
        stats.append(values)
    return stats


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("before", type=Path)
    parser.add_argument("after", type=Path)
    args = parser.parse_args()
    before, after = inventory(args.before), inventory(args.after)
    if before.keys() != after.keys():
        raise ValueError("Different inventories")
    stats = []
    for name in sorted(before):
        pairs = compare(before[name], after[name])
        if name in ("borrowed_boots", "curse_forge"):
            print(name, "screen right", pairs[1])
        stats.extend(pairs)
    for metric, label in enumerate(("index step", "index second difference", "elbow step", "wrist step")):
        for side, version in enumerate(("IV", "V")):
            values = [pair[side][metric] for pair in stats]
            print(label, version, "median", round(median(values), 4), "peak", round(max(values), 4))
    print("PASS 24 events, 8 additional routes,", len(stats), "releases")


if __name__ == "__main__":
    main()
