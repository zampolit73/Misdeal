"""Compare natural headless 4.4 contacts against the exact paired 4.3 cases."""
import collections
import json
import pathlib
import statistics
import sys

BASE = pathlib.Path(__file__).resolve().parents[2] / "docs/qa/combat_diversity_43/cases.json"
report = json.loads(pathlib.Path(sys.argv[1]).read_text())
assert report["display"] == "headless" and report["failures"] == 0
assert report["caption_body_intersections"] == report["caption_owner_errors"] == 0
old = {c["case"]: c for c in json.loads(BASE.read_text())["cases"]}
assert len(old) == len(report["cases"]) == report["exact_cases"] == 40
deltas = collections.defaultdict(list)
geometry = {"attack_variant", "gap_px", "weapon", "weapon_pixels", "painted_victim"}
for new in report["cases"]:
    prior = old.pop(new["case"])
    for key in ("mechanics", "actors", "samples", "sweep_resolutions"):
        assert new[key] == prior[key], (new["case"], key)
    assert len(new["contacts"]) == len(prior["contacts"])
    for a, b in zip(prior["contacts"], new["contacts"]):
        variant = b.get("attack_variant", "attack")
        clean = {k: v for k, v in b.items() if k != "attack_variant"}
        if b["kind"] != "ordinary" or b["role"] != "bone_bailiff" or not new["case"].startswith("original_b"):
            assert variant == "attack" and a == clean, (new["case"], b)
        else:
            assert {k:v for k,v in a.items() if k not in geometry} == {k:v for k,v in b.items() if k not in geometry}
            dx, dy = b["source_to_target"]
            expected = "qa_attack_down_close" if dy >= 48 and abs(dx) < 70 else "qa_attack_down_far" if dy >= 24 and abs(dx) >= 70 else "attack"
            assert variant == expected, (new["case"], b)
            if variant == "attack":
                assert a == clean
            else:
                assert b["gap_px"] <= 3 and b["gap_px"] < a["gap_px"], (new["case"], a, b)
        if b["kind"] == "ordinary" and b["role"] == "bone_bailiff":
            deltas[variant].append((a["gap_px"], b["gap_px"]))
assert not old
assert set(deltas) == {"attack", "qa_attack_down_close", "qa_attack_down_far"}
def summarize(rows):
    return {"count": len(rows), "before_median": statistics.median(x[0] for x in rows),
            "after_median": statistics.median(x[1] for x in rows),
            "before_max": max(x[0] for x in rows), "after_max": max(x[1] for x in rows),
            "before_le3": sum(x[0] <= 3 for x in rows), "after_le3": sum(x[1] <= 3 for x in rows),
            "before_gt20": sum(x[0] > 20 for x in rows), "after_gt20": sum(x[1] > 20 for x in rows)}
total = summarize(sum(deltas.values(), []))
assert total["count"] == 84 and total["after_median"] < 1 and total["after_gt20"] == 0
print("ARMORER_CONTACT_VERIFIED", json.dumps({"total": total, "variants": {k:summarize(v) for k,v in deltas.items()}}, sort_keys=True))
