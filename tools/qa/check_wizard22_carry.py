"""Compare WIZARD 2.2 V and VI. See docs/qa/WIZARD_22_CARRY.md."""
from argparse import ArgumentParser
from math import dist, isfinite
from pathlib import Path

from check_wizard22_dice import check_throw
from check_wizard22_returns import layout, peak
from check_wizard22_takes import collect, measure, take

# Primary keyboard choice and final tick with both handles still solid.
LIFTS = {"whispering_well": (1, 145), "black_altar": (0, 143)}
EPS = .0002


def same_pose(a, b, name):
    if len(a) != len(b):
        raise ValueError(f"Different durations in {name}")
    for left, right in zip(a, b):
        if any(dist(left[k:k+3], right[k:k+3]) > EPS for k in range(1, 49, 3)):
            raise ValueError(f"Unexpected motion in {name} at {left[0]}")


def load_lift(path, name, slot, alternate=False):
    route, rows = take(path, name if alternate else None)
    tail = [list(map(float, line.split())) for line in
            (path / "settle.tsv").read_text().splitlines()]
    if len(tail) != 14 or any(len(row) != 49 or row[0] != tick or
                              not all(map(isfinite, row)) for tick, row in enumerate(tail, 156)):
        raise ValueError(f"Incomplete rest in {path}")
    rows += tail
    measure(rows, True)
    counts, chosen = layout(path)
    if slot != chosen or len(route) != 5:
        raise ValueError(f"Wrong choice in {path}")
    log = (path / "play.log").read_text(encoding="utf-8")
    _, samples, gap = next(s.split() for s in log.splitlines() if s.startswith("LIFT "))
    passed = name == "black_altar" and slot == 3
    expected = 0 if passed else 2*(LIFTS[name][1]-135+1)
    if int(samples) != expected or not 0 <= float(gap) <= .001:
        raise ValueError(f"Missing contact in {path}")
    for h, count in enumerate(counts):
        j = 8+21*h
        level = 1.18+.036*(count-1)
        # After the last moving card has landed, no pad can go below its pile.
        for frame in rows[127+18*(count-1):]:
            low = min(frame[j:j+15:3])
            if low < level-.0001 or (frame[0] >= 155 and abs(low-level) > .0001):
                raise ValueError(f"Check support at {path} hand {h}, tick {frame[0]}")
    return route, rows


def compare_lift(name, old, new):
    # Confirmation at 76. The second hand has stacked its card by 126.
    # The prop is gone and the torso is at rest from tick 155.
    same_pose(old[:127], new[:127], name)
    same_pose(old[155:], new[155:], name)
    for h in (0, 1):
        j = 1+21*h
        root = 43+3*h
        drive = max(dist(a[root:root+3], b[root:root+3])
                    for a, b in zip(old[127:155], new[127:155]))
        if not .025 < drive < .24:
            raise ValueError(f"Check clavicle movement in {name} hand {h}")
        for i in range(135, LIFTS[name][1]+1):
            if dist(old[i][j+6:j+9], new[i][j+6:j+9]) > EPS:
                raise ValueError(f"Moved handle in {name} hand {h} tick {i}")
        # Same window on both recordings. Include the approach to release
        # and the entire rest to catch a late snap or rebound.
        metrics = ((j, 1), (j+3, 1), (j+6, 1), (j+3, 2))
        a, b = [[peak(rows, 143, k, order) for k, order in metrics] for rows in (old, new)]
        if any(y >= x for x, y in zip(a, b)) or b[1] > .28:
            raise ValueError(f"Harsh release in {name} hand {h}: {a} -> {b}")
        print(name, h, "elbow wrist index wrist_delta", [round(x, 5) for x in a],
              "->", [round(x, 5) for x in b], "shoulder", round(drive, 5))


def compare_variant(name, primary, variant, label):
    # The choice changes the facial reaction, torso and elbow angles.
    # Both wrists and all ten pads still have to follow the handles.
    for h in (0, 1):
        j = 1+21*h
        for i in range(135, LIFTS[name][1]+1):
            for k in range(j+3, j+21, 3):
                if dist(primary[i][k:k+3], variant[i][k:k+3]) > EPS:
                    raise ValueError(f"Different grip in {label} hand {h} tick {i}")
        # Bound release speed independently of the choice-specific pose.
        for col, limit in ((j, .24), (j+3, .28), (j+6, .36), (43+3*h, .05)):
            if peak(variant, 143, col) > limit:
                raise ValueError(f"Check release in {label} column {col}")


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("stage_v", type=Path)
    parser.add_argument("controls", type=Path)
    parser.add_argument("stage_vi", type=Path)
    args = parser.parse_args()
    before, after = collect(args.stage_v), collect(args.stage_vi)
    if before.keys() != after.keys() or not LIFTS.keys() <= after.keys():
        raise ValueError("Different event inventories")
    for name, path in sorted(after.items()):
        route, old = take(before[name])
        result, new = take(path)
        if result != route or len(result) != 5 or layout(before[name]) != layout(path):
            raise ValueError(f"Different route in {name}")
        if name not in LIFTS:
            measure(new, True)
            same_pose(old, new, name)
            if name == "debtor_bones":
                check_throw(path, new, "gamble_failure")
            continue
        slot, _ = LIFTS[name]
        control = args.controls / name
        replay, base = load_lift(control, name, slot)
        _, current = load_lift(path, name, slot)
        if route != replay:
            raise ValueError(f"Different control in {name}")
        same_pose(old, base[:156], name)
        compare_lift(name, base, current)
        for other in range(4 if name == "black_altar" else 3):
            if other == slot:
                continue
            alt = path.parent / f"{name}_{other}"
            _, variant = load_lift(alt, name, other, True)
            if other != 3:
                compare_variant(name, current, variant, alt.name)
    print("PASS 24 routes, 2 replay controls, 5 extra choices")


if __name__ == "__main__":
    main()
