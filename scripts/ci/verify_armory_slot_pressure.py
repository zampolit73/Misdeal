"""Validate recorded provenance and complete matched real-scene matrices."""
import hashlib
import itertools
import json
import sys
from pathlib import Path

BASE = Path("docs/qa/combat_diversity_47")
POLICIES = ("packed", "spread_assault", "spread_hunt")
REFERENCE_IDS = {"early_ranger_solo", "early_mage_solo", "mid_knight_solo",
                 "mid_ranger_solo", "mid_mage_trio", "late_knight_solo",
                 "late_mage_trio", "late_ranger_knight_jack"}

def read(path):
    return json.loads(Path(path).read_text())

def assert_equal(actual, expected, label):
    if actual != expected:
        raise AssertionError(f"{label} differs from committed evidence")

def current_evidence(name):
    """Keep archived 4.7 data intact. #171 changes Hunt, B+C moves ally captions."""
    expected = read(BASE / name)
    armory = name == "cases.json"
    updates = read(BASE / "hunt171.json")[Path(name).stem]
    allowed = {"end_hp", "seconds", "hp_loss"}
    if armory:
        allowed.update({"event_count", "cancellations", "warnings", "normal_hits",
                        "ledger_sha256", "motion_sha256", "recovery_damage", "normal_damage"})
        # The 180-case replay on c418eb5c moved each hero's two overhead
        # controls (name and HP) to the HUD. Keep an exact count for the
        # remaining labels. battle_hybrid_check.gd verifies the new readouts.
        expected["summary"].update(caption_rects=273510, checks=387062)
    else:
        allowed.update({"win", "downed"})
    assert len(updates) == (60 if armory else 8)
    for row in expected["cases"]:
        if row["policy"] != "spread_hunt":
            continue
        key = row["profile"]
        if armory:
            key += f'/{row["formation"]}/{row["candidate"]}'
        delta = updates.pop(key)
        assert delta and delta.keys() <= allowed, (key, delta.keys() - allowed)
        row.update(delta)
    assert not updates, updates.keys()
    return expected


def main():
    if len(sys.argv) != 3:
        raise SystemExit("usage: verify_armory_slot_pressure.py CASES.json REFERENCE.json")
    fixture = read(BASE / "profiles.json")
    profiles = {p["id"]: p for p in fixture["profiles"]}
    assert len(profiles) == 15 and len(fixture["runs"]) == 12
    assert sum(p["origin"] == "battle_start" for p in profiles.values()) == 14
    for p in profiles.values():
        assert p["route"] in fixture["runs"]
        line = p["record_line"]
        assert hashlib.sha256(line.encode()).hexdigest() == p["record_line_sha256"]
        assert line.startswith("CONTROL ")
        raw = json.loads(line[8:])
        assert raw["kind"] == p["origin"] and raw["frame"] == p["source_frame"]
        expected = raw["state"] if raw["kind"] == "battle_start" else {k: raw[k] for k in p["source"]}
        assert_equal(p["source"], expected, p["id"] + " source")
        assert p["source"]["slot"] + 1 == p["next_slot"]
        assert not p["source"]["boss"] and not p["source"]["failed"]
    matrix, reference = map(read, sys.argv[1:])
    assert matrix["summary"]["failures"] == 0 and matrix["summary"]["pairs"] == 90
    assert matrix["summary"]["caption_body_intersections"] == matrix["summary"]["caption_owner_errors"] == 0
    cases = {(r["profile"], r["formation"], r["policy"], r["candidate"]): r for r in matrix["cases"]}
    assert len(cases) == len(matrix["cases"]) == 180
    for profile, formation, policy in itertools.product(profiles, (0, 1), POLICIES):
        a, b = (cases[profile, formation, policy, candidate] for candidate in ("a", "b"))
        assert_equal(a["start"], b["start"], f"{profile}/{formation}/{policy} preparation")
        for row in (a, b):
            assert not row["historic_stat_drift"]
            assert row["next_slot"] == profiles[profile]["next_slot"]
            source = profiles[profile]["source"]
            assert_equal({k: v for k, v in row["start_hp"].items() if k != "jack"}, source["hp"], profile + " mounted health")
            assert set(row["downed"]).issubset(source["party"])
            assert len(row["ledger_sha256"]) == len(row["motion_sha256"]) == 64
    assert reference["summary"]["failures"] == 0
    refs = {(r["profile"], r["policy"]): r for r in reference["cases"]}
    assert len(refs) == len(reference["cases"]) == 16
    for profile, policy in itertools.product(REFERENCE_IDS, ("packed", "spread_hunt")):
        r = refs[profile, policy]
        b = cases[profile, 0, policy, "b"]
        assert r["finished"] and r["formation"] == 0
        assert r["encounter"] == profiles[profile]["native_campaign_context"]["encounter"]
        assert_equal(r["start_hp"], {k: v for k, v in b["start_hp"].items() if k != "jack"}, profile + " native HP")
        # Same actual player build; intentionally different native arena,
        # legal placement, enemy stats and special encounter mechanics.
        fields = ("role", "hp", "max_hp", "damage", "interval", "attack_range", "speed")
        def stats(row):
            return {u["role"]: [u[k] for k in fields] for u in row["start"] if u["team"] == 0}
        assert_equal(stats(r), stats(b), profile + " native player stats")
    for actual, name in [(matrix, "cases.json"), (reference, "reference.json")]:
        expected = current_evidence(name)
        assert_equal(actual["summary"], expected["summary"], name + " summary")
        for i, (row, historic) in enumerate(zip(actual["cases"], expected["cases"], strict=True)):
            assert_equal(row, historic, f"{name} row {i}")
    print("Exact committed matrix: 180 armory cases / 90 pairs + 16 native references, no drift")

if __name__ == "__main__":
    main()
