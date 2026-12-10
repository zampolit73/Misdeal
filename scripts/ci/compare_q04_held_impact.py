"""Q04a: exact mechanical and pose equality, limited held-armour horizontal recoil."""
import json
import math
import sys
from pathlib import Path

root = Path(sys.argv[1])
def load(side):
    path = root / side
    rows = [json.loads(s) for s in (path / "events.jsonl").read_text().splitlines()]
    frames = [r for r in rows if r["type"] == "frame"]
    events = [{k:v for k,v in r.items() if k != "engine_frame"} for r in rows if "seq" in r]
    impacts = [r for r in rows if r["type"] == "q04_held_impact"]
    return rows, frames, events, impacts

a, fa, ea, ia = load("A")
b, fb, eb, ib = load("B")
assert ea == eb, "ordered gameplay event change"
assert len(fa) == len(fb)
policy = a[0]["policy"]
assert policy in ("packed", "spread")
assert (len(fa), len(ea)) == {"packed":(526,65),"spread":(685,79)}[policy]
assert len(ia) == len(ib) > 0, "no matched natural held impact"
qualifying = []
for x,y in zip(ia,ib):
    assert {k:v for k,v in x.items() if k not in ("kick","engine_frame")} == {k:v for k,v in y.items() if k not in ("kick","engine_frame")}
    assert x["kick"][1] == y["kick"][1] == 0
    assert math.isclose(y["kick"][0], 2.25*x["kick"][0], rel_tol=1e-5, abs_tol=1e-5)
    if abs(y["kick"][0] - x["kick"][0]) > 0.1:
        qualifying.append(x["tick"])
assert qualifying, "no actual changed recoil"

changed = 0
peak = 0.
caption_shift_frames = 0
for x,y in zip(fa,fb):
    # Visual silhouette and readout geometry are not mechanical state.
    keys = ("tick","stage","seconds","time_scale","hazard")
    assert all(x[k] == y[k] for k in keys)
    assert len(x["actors"]) == len(y["actors"])
    assert len(y["hp_body_aabb_pairs"]) <= len(x["hp_body_aabb_pairs"]), "new HP/ink intersection"
    shifted = False
    for u,v in zip(x["actors"],y["actors"]):
        ignore = ("ink","kick","art_local","bar")
        assert {k:z for k,z in u.items() if k not in ignore} == {k:z for k,z in v.items() if k not in ignore}, "actor, pose, facing, target or timing changed"
        shifted |= u["bar"] != v["bar"]
        if u["role"] != "crypt_guard":
            assert all(u[k] == v[k] for k in ("ink","kick","art_local")), "non-target display changed"
        else:
            assert u["kick"][1] == v["kick"][1]
            assert u["art_local"][1] == v["art_local"][1]
            assert all(math.isclose(i,j,abs_tol=0.001) for i,j in zip(u["ink"][1:],v["ink"][1:])), "vertical/scale drift"
            if any(u[k]!=v[k] for k in ("ink","kick","art_local")):
                assert any(0 <= x["tick"] - t <= 20 for t in qualifying), "recoil outside real impact window"
                changed += 1
                peak = max(peak,abs(v["art_local"][0]-u["art_local"][0]))
    caption_shift_frames += shifted
assert changed > 0 and peak > 0.1, "no visible target movement"
report = {"policy":policy,"frames_per_side":len(fa),"ordered_events_per_side":len(ea),"held_impacts":len(ia),
          "nonzero_held_impacts":len(qualifying),"target_changed_frames":changed,
          "peak_extra_horizontal_px":peak,"caption_shift_frames":caption_shift_frames,
          "exact_mechanics_and_poses":True,"artistic_approval":False}
(root/"comparison.json").write_text(json.dumps(report,indent=2))
print("Q04_HELD_IMPACT_COMPARISON",json.dumps(report))
