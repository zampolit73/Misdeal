"""Check exact historical real-battle rows and the native forge render gate."""
import json
import pathlib
import struct
import sys

root = pathlib.Path(sys.argv[1])
report = json.loads((root / "forge.json").read_text())
assert report["failures"] == report["caption_body_intersections"] == report["caption_owner_errors"] == 0
assert report["caption_rects"] > 0 and len(report["cases"]) == report["exact"]
if report["display"] == "headless":
    historical = pathlib.Path(__file__).resolve().parents[2] / "docs/qa/combat_diversity_44/cases.json"
    old = {c["case"]: c for c in json.loads(historical.read_text())["cases"]}
    expected = {f"original_b_{f}_{party}_{policy}" for f in (0, 1)
                for party, policy in (("knight_ranger_mage", "packed"), ("ranger_knight_mage_jack", "spread_assault"))}
    assert len(report["cases"]) == 4
    assert {c["case"] for c in report["cases"]} == expected
    for row in report["cases"]:
        assert row == old[row["case"]], row["case"]
else:
    case, = report["cases"]
    assert case["matches_42"] and case["mechanics"]["formation"] == int(sys.argv[2])
    assert case["sweep_resolutions"] and all(s["angle"] == 110 for s in case["sweep_resolutions"])
    probe, = report["probe"]
    assert probe["loop_max_channel_delta_8bit"] <= 2.001
    expected = {f"battle_{phase}.png" for phase in ("prep", "combat", "warning", "recovery", "result")}
    expected |= {"plate_static.png", *[f"plate_{t}.png" for t in ("0.25", "0.65", "1.15", "1.85", "8.25")]}
    assert {p.name for p in root.glob("*.png")} == expected
    for name in expected:
        data = (root / name).read_bytes()
        assert data[:8] == b"\x89PNG\r\n\x1a\n" and struct.unpack(">II", data[16:24]) == (1280, 720), name
print("FORGE_LIVING_VERIFIED:", report["display"], report["exact"], "exact real battles, locality/loop checks when native")
