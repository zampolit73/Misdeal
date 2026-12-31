"""Audit two matched WIZARD 2.4 B takes at 24 Hz.

Run python3 tools/qa/check_wizard24_mantle.py BEFORE AFTER [--json].
Both directories must contain candle_seller/ and whispering_well/ produced
with the WIZARD 2.4 motion workflow, including folds.tsv. Frames are numbered 0..159 inclusive.
Local shoulder positions are relative to the animated chest. Mantlet pixels
are the 960x540 game-camera projection of a weighted mesh sample per side,
before vertex shader displacement and occlusion. Spans are maximum pairwise
distances in each window, not travel distance or the first-to-last offset.
"""
from argparse import ArgumentParser
from itertools import combinations
import json
from math import dist
from pathlib import Path

from check_wizard23_wrists import (
    EPS, SCALE, angle, audit, cloth, cross, diff, locked, orientation, peak,
    require, rows, sub,
)

EVENTS = ("candle_seller", "whispering_well")
LANDMARKS = ("wrist", "index", "middle", "ring", "little", "thumb")


def series(samples, start, width=3):
    return [row[start:start+width] for row in samples]


def shoulder_world(row, start):
    # Reconstruct the shoulder pivot from the local chest transform and its
    # child translation. Reject stale or misaligned balance.tsv captures.
    xyz, w = row[4:7], row[7]
    v = row[start:start+3]
    u = cross(xyz, v)
    uu = cross(xyz, u)
    return tuple(origin + SCALE[i] * (row[i+1] + v[i] + 2*(w*u[i]+uu[i]))
                 for i, origin in enumerate((0., 1.02, -2.91)))


def spans(paths, lo, hi):
    before, after = [max(dist(p, q) for p, q in combinations(path[lo:hi+1], 2))
                     for path in paths]
    offset, tick = max((dist(paths[0][i], paths[1][i]), i) for i in range(lo, hi+1))
    return dict(before=before, after=after, delta=after-before, offset=offset, tick=tick)


def continuity(paths, name, limit):
    # Apply the WIZARD 2.3 bounds to the added component of the performance.
    # Measure per-take speeds separately so a fast existing move stays visible.
    delta = [sub(q, p) for p, q in zip(*paths)]
    step, t = peak(delta)
    accel, u = peak(diff(delta))
    require(step <= limit, f"{name} added step {step:.5f} at {t}")
    require(accel <= limit, f"{name} added second difference {accel:.5f} at {u+1}")
    return dict(before_step=peak(paths[0]), after_step=peak(paths[1]),
                added_step=step, step_tick=t, added_delta=accel, delta_tick=u+1)


def compare(before, after, story, verify_change=True):
    folders = [root/story for root in (before, after)]
    (old, ca, a, ea), (new, cb, b, eb) = [audit(folder, story) for folder in folders]
    require(old == new, "title, options, result or receipt changed")
    for key in ca:
        require(abs(cb[key]-ca[key]) <= EPS, f"{key} contact changed")
    poses = [rows(folder, "balance", 29) for folder in folders]
    screens = [rows(folder, "silhouette", 17) for folder in folders]
    fabric = [rows(folder, "folds", 22) for folder in folders]
    for folder, samples in zip(folders, fabric):
        lines = (folder/"play.log").read_text(encoding="utf-8").splitlines()
        require(any(s.startswith("KEEPER_CUT B ") for s in lines), "missing B garment")
        for r in samples:
            require(dist(r[1:4], (0., 0., 0.)) <= .0791, "central sling out of bounds")
    result = dict(contacts=cb, max_length_error=max(ea, eb),
                  sleeves=[cloth(folder) for folder in folders], hands={})
    phases = dict(deal=(0, 38), gesture=(76, 107), collect=(108, 146))
    if story == "whispering_well":
        phases.update(lift=(127, 155), handles=(135, 145))
    for h, side in enumerate(("L", "R")):
        wrist, pivot, local = 4+21*h, 43+3*h, 15+7*h
        ticks = locked(story, h)
        errors = {}
        for i, name in enumerate(LANDMARKS):
            k = wrist+3*i
            values = [dist(p[k:k+3], q[k:k+3]) for p, q in zip(a, b)]
            worst = max(values)
            require(worst <= EPS, f"{side} {name} drift {worst:.7f} at {values.index(worst)}")
            errors[name] = dict(all_ticks=worst, locked=max(values[t] for t in ticks))
        # Compare actual hand orientation. The local wrist quaternion can
        # counter-rotate when the elbow changes yet preserve the world pose.
        hand_angle = max(angle(orientation(p, wrist)[0], orientation(q, wrist)[0])
                         for p, q in zip(a, b))
        require(hand_angle <= .1, f"{side} hand orientation changed {hand_angle:.4f} deg")
        wrist_px = [series(screen, 1+2*h, 2) for screen in screens]
        screen_error = max(dist(p, q) for p, q in zip(*wrist_px))
        require(screen_error <= .05, f"{side} wrist projection drift {screen_error:.5f} px")
        if story == "whispering_well" and h:
            def pinch(r):
                return tuple(.52*r[wrist+3+i]+.48*r[wrist+15+i] for i in range(3))
            gap = max(dist(pinch(a[t]), pinch(b[t])) for t in range(82, 104))
            require(gap <= EPS, "gold pinch changed")
            result["pinch_shift"] = gap
        shoulder = [series(m, pivot) for m in (a, b)]
        elbow = [series(m, wrist-3) for m in (a, b)]
        chest = [series(m, local) for m in poses]
        mantle = [series(m, 5+2*h, 2) for m in screens]
        sync = max(dist(point, shoulder_world(row, local))
                   for path, pose in zip(shoulder, poses) for point, row in zip(path, pose))
        require(sync <= EPS, f"{side} balance and motion mismatch {sync:.7f}")
        checks = dict(shoulder=continuity(shoulder, side+" shoulder", .12),
                      elbow=continuity(elbow, side+" elbow", .20),
                      mantle_px=continuity(mantle, side+" Mantlet (px)", 12.))
        # Direct measurements of the same three edge joints in chest space.
        # Rows 2, 3 and 4 span the shoulder, lapel and hanging end.
        strips = {label: [series(take, start+3*h) for take in fabric]
                  for label, start in (("cap", 4), ("lapel", 10), ("hem", 16))}
        stats = {key: dict(ticks=[lo, hi], chest_local=spans(chest, lo, hi),
                           folds={k: spans(paths, lo, hi) for k, paths in strips.items()},
                           mantle_px=spans(mantle, lo, hi), world=spans(shoulder, lo, hi))
                 for key, (lo, hi) in phases.items()}
        if verify_change:
            for label in strips:
                require(max(s["folds"][label]["offset"] for s in stats.values()) > EPS,
                        f"{side} no change in {label} relative to chest")
            require(max(s["chest_local"]["offset"] for s in stats.values()) > EPS,
                    f"{side} no measurable shoulder change relative to chest")
            require(max(s["mantle_px"]["offset"] for s in stats.values()) > .1,
                    f"{side} no measurable Mantlet projection change")
        result["hands"][side] = dict(locked_ticks=len(ticks), landmark_errors=errors,
                                     max_hand_deg=hand_angle, wrist_px_error=screen_error,
                                     sync_error=sync, continuity=checks, phases=stats)
    return result


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("before", type=Path)
    parser.add_argument("after", type=Path)
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    data = {}
    for story in EVENTS:
        try:
            data[story] = compare(args.before, args.after, story)
        except (OSError, ValueError, IndexError) as exc:
            parser.exit(1, f"FAIL {story}: {exc}\n")
    if args.json:
        print(json.dumps(data, indent=2, allow_nan=False))
        return
    print("story side phase | shoulder relative to chest (rig) | skinned Mantlet (px)")
    print("Each group shows span before, after, delta and peak matched shift @ tick.")
    for story, item in data.items():
        for side, hand in item["hands"].items():
            for phase, s in hand["phases"].items():
                groups = [f"{m['before']:.4f} {m['after']:.4f} {m['delta']:+.4f} {m['offset']:.4f}@{m['tick']}"
                          for m in (s["chest_local"], s["mantle_px"])]
                print(story, side, phase, "|", " | ".join(groups))
            drift = max(m["all_ticks"] for m in hand["landmark_errors"].values())
            print(f"  locked ticks {hand['locked_ticks']}, max wrist/pad error {drift:.7f}, "
                  f"hand orientation drift {hand['max_hand_deg']:.5f} deg")
            print("  added step / second difference:", " ".join(
                f"{k} {v['added_step']:.5f}/{v['added_delta']:.5f}" for k, v in hand["continuity"].items()))
        print("  max length error", "%.7f" % item["max_length_error"], "contacts", item["contacts"])
    print("PASS 2 pairs, 160 ticks each, 3840 matched wrist and finger positions")


if __name__ == "__main__":
    main()
