"""Compare exact 4.5 natural battles with the historical directional 4.4 records."""
import hashlib
import json
import pathlib
import struct
import sys

root = pathlib.Path(sys.argv[1])
report = json.loads((root / "arena.json").read_text())
assert report["failures"] == report["caption_body_intersections"] == report["caption_owner_errors"] == 0
assert report["fixed_fps"] == 60 and report["caption_rects"] > 0
assert report["exact_cases"] == len(report["cases"])
if report["display"] == "headless":
    old_path = pathlib.Path(__file__).resolve().parents[2] / "docs/qa/combat_diversity_44/cases.json"
    old = {c["case"]: c for c in json.loads(old_path.read_text())["cases"]}
    seen = set()
    assert len(report["cases"]) == 16
    for c in report["cases"]:
        arena = c["arena"]
        assert arena in ("base", "a", "b", "c")
        assert (arena,c["case"]) not in seen
        seen.add((arena,c["case"]))
        assert {k:v for k,v in c.items() if k != "arena"} == old[c["case"]], (arena,c["case"])
        assert all(s["angle"] == 110 for s in c["sweep_resolutions"])
    expected = {(a, f"original_b_{f}_{party}_{policy}") for a in ("base","a","b","c")
                for f in (0,1) for party,policy in (("knight_ranger_mage","packed"),("ranger_knight_mage_jack","spread_assault"))}
    assert seen == expected
    frames = json.loads((root / "preparation.json").read_text())
    assert len(frames) == 8
    def clean(a):
        return [{k:v for k,v in r.items() if k!="file"} | {"sha256":hashlib.sha256((root/r["file"]).read_bytes()).hexdigest()}
                for r in a["actors"]]
    for f in (0,1):
        group = [a for a in frames if a["formation"] == f]
        assert {a["arena"] for a in group} == {"base","a","b","c"}
        assert all(clean(a) == clean(group[0]) for a in group)
    print("DIVERSITY45_VERIFIED: 16 exact historical 4.4 records, 12 matched candidate fights, 8 identical preparation geometry/texture records")
else:
    arena, formation = sys.argv[2], int(sys.argv[3])
    c, = report["cases"]
    assert c["arena"] == arena and c["mechanics"]["formation"] == formation and c["matches_42"]
    assert all(s["angle"]==110 for s in c["sweep_resolutions"])
    assert c["sweep_resolutions"]
    for phase in ("prep","combat","warning","recovery","result"):
        p = root / f"{arena}_{formation}_packed_{phase}.png"
        data = p.read_bytes()
        assert data[:8] == b"\x89PNG\r\n\x1a\n" and struct.unpack(">II",data[16:24])==(1280,720), p
    assert len(list(root.glob("*.png")))==5
    print("DIVERSITY45_NATIVE_VERIFIED",arena,formation,"5 actual 1280x720 frames")
