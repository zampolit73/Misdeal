"""Compare WIZARD 2.3 wrist studies in two matched 24 Hz captures.
Run python3 tools/qa/check_wizard23_wrists.py BEFORE AFTER [--json].

One subdirectory per story, with play.log, motion.tsv, balance.tsv and
silhouette.tsv. The second capture must also contain sleeves.tsv.
Joint distances are in hall units. Orientation is measured
from the wrist and three finger pads, not from a wrist bone quaternion.
"""
from argparse import ArgumentParser
from itertools import combinations
import json
from math import acos, atan2, degrees, dist, isfinite, sqrt
from pathlib import Path
import re

STORIES = {"candle_seller": (4, 0), "debtor_bones": (4, 0), "whispering_well": (3, 1)}
EPS = .0002
SCALE = (1.52 * 1.065, 1.32, 1.)
ZERO = (0., 0., 0.)


def require(ok, msg):
    if not ok:
        raise ValueError(msg)


def rows(folder, name, width):
    lines = (folder / (name + ".tsv")).read_text(encoding="utf-8").splitlines()
    require(len(lines) == 160, f"{name}: expected 160 samples")
    result = []
    for tick, line in enumerate(lines):
        r = tuple(map(float, line.split()))
        require(len(r) == width and r[0] == tick and all(map(isfinite, r)),
                f"{name}: invalid sample {tick}")
        result.append(r)
    return result


def route(folder, story):
    lines = (folder / "play.log").read_text(encoding="utf-8").splitlines()
    for line in lines:
        require(not re.match(r"^\s*(?:ERROR:|SCRIPT ERROR|SHADER ERROR|OVERFLOW |STORY_FAIL )", line), line)

    def one(key):
        entries = [s[len(key)+1:] for s in lines if s.startswith(key + " ")]
        require(len(entries) == 1 and entries[0].strip(), f"bad {key}")
        return entries[0]

    count, selection = STORIES[story]
    for key, expected in (("STORY", story + " live=true"), ("FRAMES", "0 159"),
                          ("RETURN", "res://scenes/table/table.tscn"),
                          ("TRAVEL", "true"), ("STORY_PASS", story)):
        require(one(key) == expected, "unexpected " + key)
    result = {k: one(k) for k in ("TITLE", "RECEIPT", "RESULT")}
    options = [s for s in lines if s.startswith("OPTION ")]
    require(len(options) == count and options[selection].startswith("OPTION false ")
            and result["RESULT"].startswith(f"{story} {selection} "), "choice changed")
    result["options"] = options
    mask = (1 << count) - 1
    rest = mask ^ (1 << selection)
    dealt, pressed, flipped, gap, prop = map(float, one("CONTACT").split())
    require([dealt, pressed, flipped] == [mask, rest, rest] and 0 <= gap <= .012 and 0 < prop <= 1,
            "lost page or missing prop")
    id_, value, limit = one("ANCHOR").split()
    require(id_ == story and limit == "limit=0.055" and 0 <= float(value) <= .055, "lost prop")
    contacts = {"prop": float(value), "card": gap, "touch": prop}
    if story == "whispering_well":
        n, lift = one("LIFT").split()
        nc, nw, c, w = one("WELL_SAMPLES").split()
        require((int(n), int(nc), int(nw)) == (22, 42, 28), "changed well timing")
        require(0 <= float(lift) <= .001 and 0 <= float(c) <= .055 and 0 <= float(w) <= .055,
                "lost lift or crank")
        contacts.update(lift=float(lift), crank=float(w), carry=float(c))
    else:
        hits = [int(s) for s in re.findall(r"-?\d+", one("CONTACT_SAMPLES"))]
        require(hits == ([21, 21] if story == "candle_seller" else [10, 10]), "changed grip timing")
        if story == "debtor_bones":
            require(one("DICE_ACTION") == "gamble_failure", "different dice result")
    return result, contacts


def dot(a, b):
    return sum(x*y for x, y in zip(a, b))


def sub(a, b):
    return tuple(x-y for x, y in zip(a, b))


def normalized(a):
    n = dist(a, ZERO)
    require(n > 1e-5, "degenerate hand landmarks")
    return tuple(x/n for x in a)


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return y*w-z*v, z*u-x*w, x*v-y*u


def orientation(r, j):
    # Undo non-uniform hall scale. The wrist-to-centroid ray and index to
    # little-finger span define a right-handed frame. The middle fingertip
    # reduces influence of end-finger curl. Thumb is excluded from the frame.
    rays = [tuple((r[j+k+i]-r[j+i])/SCALE[i] for i in range(3)) for k in (3, 6, 12)]
    axis = normalized(tuple(map(sum, zip(*rays))))
    normal = normalized(cross(axis, sub(rays[0], rays[2])))
    return (cross(normal, axis), normal, axis), rays


def angle(a, b):
    trace = sum(dot(u, v) for u, v in zip(a, b))
    return degrees(acos(max(-1., min(1., .5*(trace-1.)))))


def twist(a, b):
    # Swing-twist decomposition about the prior longitudinal hand axis.
    return abs(degrees(atan2(dot(a[1], b[0])-dot(a[0], b[1]),
                             dot(a[0], b[0])+dot(a[1], b[1]))))


def rotation(a, b):
    return tuple(tuple(dot(r, c) for c in zip(*a)) for r in zip(*b))


def peak(path):
    return max((dist(p, q), i) for i, (p, q) in enumerate(zip(path, path[1:]), 1))


def diff(path):
    return [sub(q, p) for p, q in zip(path, path[1:])]


def audit(folder, story):
    outcome, contacts = route(folder, story)
    motion = rows(folder, "motion", 49)
    balance = rows(folder, "balance", 29)
    rows(folder, "silhouette", 17)
    error = 0.
    for t, r in enumerate(motion):
        for b in (4, 11, 18, 25):
            require(abs(dist(balance[t][b:b+4], (0, 0, 0, 0))-1.) <= EPS,
                    f"bad pose quaternion at {t}")
        for h, (j, k) in enumerate(((1, 43), (22, 46))):
            upper = dist(r[k:k+3], r[j:j+3])
            fore = dist(r[j:j+3], r[j+3:j+6])
            error = max(error, abs(upper-1.58), abs(fore-1.36))
            mid = .5*(r[43]+r[46])
            require(error <= EPS and (r[j]-mid)*(r[k]-mid) > 0., f"bad arm {h} at {t}")
            low = min(r[j+7:j+21:3])
            if 78 <= t <= 104:
                require(low >= 1.108-.000011, f"finger below table {h} at {t}")
            layer = int(h == 1 and story != "whispering_well")
            level = 1.18+.036*layer
            if t >= 127+18*layer:
                require(low >= level-.0001 and (t < 155 or abs(low-level) <= .0001),
                        f"lost pile support {h} at {t}")
    for j in (1, 22):
        if story == "debtor_bones":
            throw = motion[82:95]
            require(min(r[j+7] for r in throw) >= 1.75, "low die release")
            for k, limit in zip((j, j+3, j+6), (.18, .29, .28)):
                speed, tick = peak([r[k:k+3] for r in throw])
                require(speed <= limit, f"dice transfer jump col {k}, tick {82+tick}: {speed:.5f}")
        if story == "whispering_well":
            speed, tick = peak([r[j+3:j+6] for r in motion[143:]])
            require(speed <= .28, f"well release jump at {143+tick}: {speed:.5f}")
    return outcome, contacts, motion, error


def locked(story, h):
    # At 24 Hz, opening age = (tick+1)/24, confirmation after tick 76.
    # Card contact starts on TOUCH or PRESS and ends at LIFT or STACKED.
    windows = [(6+2*h, 13+2*h), (112+2*h, 124+2*h)]
    if not h or story != "whispering_well":
        windows += [(23+2*h, 30+2*h)]
    if h and story != "whispering_well":
        windows += [(131, 143)]
    if story == "candle_seller":
        windows += [(81, 101)]
    elif story == "debtor_bones":
        windows += [(81, 82), (95, 102)]
    else:
        windows += [(46, 55), (135, 145), (70, 104) if not h else (68, 105)]
    return [t for lo, hi in windows for t in range(lo, hi+1)]


def metrics(a, b, first, last):
    ticks = range(first, last+1)
    angles = [angle(a[t], b[t]) for t in ticks]
    return dict(ticks=[first, last], peak_deg=max(angles), peak_tick=first+angles.index(max(angles)),
                rms_deg=sqrt(sum(v*v for v in angles)/len(angles)),
                twist_deg=max(twist(a[t], b[t]) for t in ticks),
                span_deg=[max(angle(c[i], c[j]) for i, j in combinations(ticks, 2)) for c in (a, b)])


def cloth(folder):
    data = rows(folder, "sleeves", 13)
    result = {}
    for side, j in (("L", 1), ("R", 7)):
        for r in data:
            require(0 <= r[j] <= 1.001 and abs(r[j+1]) <= .631, f"{side} invalid sleeve load")
            require(abs(dist(r[j+2:j+6], (0, 0, 0, 0))-1.) <= EPS, f"{side} bad wrist quaternion")
        bend = [r[j] for r in data]
        turn = [r[j+1] for r in data]
        require(max(bend)-min(bend) > .05 and max(turn)-min(turn) > .02, f"{side} stationary sleeve")
        result[side] = dict(compression=[min(bend), max(bend)], forearm_rad=[min(turn), max(turn)])
    return result


def compare(before, after, story):
    old, ca, a, ea = audit(before / story, story)
    new, cb, b, eb = audit(after / story, story)
    require(old == new, "title, options, result or receipt changed")
    for key in ca:
        require(abs(cb[key]-ca[key]) <= EPS, f"{key} contact changed")
    result = dict(contacts=cb, sleeves=cloth(after / story), max_length_error=max(ea, eb), hands={})
    for h, label in enumerate(("L", "R")):
        j = 4+h*21
        ts = locked(story, h)
        anchor, at = max((dist(a[t][j+3:j+6], b[t][j+3:j+6]), t) for t in ts)
        require(anchor <= EPS, f"{label} index drift {anchor:.5f} at {at}")
        # Bound the velocity and second difference of the added motion at
        # matched ticks. A fast throw cannot hide a new discontinuity elsewhere.
        shifts = {}
        for name, k, step, accel in (("shoulder", 43+3*h, .12, .12), ("elbow", j-3, .20, .20),
                                     ("wrist", j, .14, .14), ("index", j+3, .16, .16)):
            d = [sub(y[k:k+3], x[k:k+3]) for x, y in zip(a, b)]
            v, it = peak(d)
            u, iu = peak(diff(d))
            require(v <= step, f"{label} added {name} step {v:.5f} at {it}")
            require(u <= accel, f"{label} added {name} second difference {u:.5f} at {iu+1}")
            shifts[name] = dict(max_offset=max(dist(p, ZERO) for p in d),
                                added_step=v, step_tick=it, added_delta=u, delta_tick=iu+1)
        x, rays_a = zip(*(orientation(r, j) for r in a))
        y, rays_b = zip(*(orientation(r, j) for r in b))
        change = [rotation(f, g) for f, g in zip(x, y)]
        angular_step, at = max((angle(p, q), t) for t, (p, q) in enumerate(zip(change, change[1:]), 1))
        require(angular_step <= 15., f"{label} angular discontinuity {angular_step:.2f}° at {at}")
        # Large residuals indicate changing finger articulation. In that case
        # this remains a landmark estimate, not a pure wrist rotation.
        residual = max(dist(tuple(dot(row, u) for row in turn), v)
                       for turn, starts, ends in zip(change, rays_a, rays_b)
                       for u, v in zip(starts, ends))
        phase = dict(deal=(0, 38), gesture=(76, 107), collect=(108, 146))
        if story == "whispering_well":
            phase["lift"] = (127, 155)
            if h:
                def pinch(r):
                    return tuple(.52*r[j+3+i]+.48*r[j+15+i] for i in range(3))
                result["pinch_shift"] = max(dist(pinch(a[t]), pinch(b[t])) for t in range(82, 104))
                require(result["pinch_shift"] <= EPS, "gold pinch trajectory changed")
        if story == "debtor_bones":
            phase["throw"] = (82, 94)
        result["hands"][label] = dict(
            index_error=anchor, locked_ticks=len(ts), shift=shifts,
            delta_step_deg=angular_step, delta_step_tick=at, rigid_residual=residual,
            phases={key: metrics(x, y, lo, hi) for key, (lo, hi) in phase.items()})
    return result


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("before", type=Path)
    parser.add_argument("after", type=Path)
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    data = {}
    for story in STORIES:
        try:
            item = compare(args.before, args.after, story)
            data[story] = item
            require(max(phase["peak_deg"] for hand in item["hands"].values()
                        for phase in hand["phases"].values()) > .1, "no measurable hand change")
        except (OSError, ValueError, IndexError) as e:
            parser.exit(1, f"FAIL {story}: {e}\n")
    if args.json:
        print(json.dumps(data, indent=2, allow_nan=False))
        return
    print("story side phase span_before span_after peak@tick rms twist (degrees)")
    for story, item in data.items():
        for side, hand in item["hands"].items():
            for phase, s in hand["phases"].items():
                print(story, side, phase, *(round(v, 2) for v in s["span_deg"]),
                      f"{s['peak_deg']:.2f}@{s['peak_tick']}", round(s["rms_deg"], 2), round(s["twist_deg"], 2))
            print("  locked ticks", hand["locked_ticks"], "anchor error", "%.7f" % hand["index_error"],
                  "angular step", "%.2f" % hand["delta_step_deg"], "rigid residual", "%.7f" % hand["rigid_residual"])
        print("  max length error", "%.7f" % item["max_length_error"], "contacts", item["contacts"])
        print("  sleeves", item["sleeves"])
        if "pinch_shift" in item:
            print("  gold pinch trajectory change", "%.7f" % item["pinch_shift"])
    print("PASS 3 pairs, 160 ticks each")


if __name__ == "__main__":
    main()
