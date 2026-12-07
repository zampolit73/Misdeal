"""Validate real inherited builds, matched native contexts and pressure summaries."""
import hashlib
import itertools
import json
import math
import statistics
import sys
from pathlib import Path

POLICIES = ("packed", "spread_hunt")
STATS = ("hp", "max_hp", "damage", "interval", "attack_range", "speed")

def read(path):
    return json.loads(Path(path).read_text())

def stats(row):
    return {u["role"]: tuple(u[k] for k in STATS) for u in row["start"] if u["team"] == 0}

def stage(row):
    return "early_II_III" if row["next_slot"] <= 3 else ("mid_VI_VII" if row["next_slot"] <= 7 else "late_IX_XI")

def loss_pct(row):
    return 100 * row["hp_loss"] / sum(row["start_hp"].values())

def digest(rows):
    losses = [loss_pct(r) for r in rows]
    return {
        "cases": len(rows), "wins": sum(r["win"] for r in rows),
        "mean_carried_hp_loss_pct": round(statistics.mean(losses), 3),
        "min_loss_pct": round(min(losses), 3), "max_loss_pct": round(max(losses), 3),
        "human_downs": sum(len(r["downed"]) for r in rows),
        "jack_downs": sum(r["end_hp"].get("jack", 1) <= 0 for r in rows),
        "mean_battle_seconds": round(statistics.mean(r["seconds"] for r in rows), 3),
    }

def main():
    raw = read(sys.argv[1])
    fixture = read("docs/qa/combat_diversity_47/profiles.json")
    profiles = {p["id"]: p for p in fixture["profiles"]}
    assert len(profiles) == 15 and len(fixture["runs"]) == 12
    assert sum(p["origin"] == "battle_start" for p in profiles.values()) == 14
    for p in profiles.values():
        assert p["route"] in fixture["runs"]
        line = p["record_line"]
        assert hashlib.sha256(line.encode()).hexdigest() == p["record_line_sha256"]
        assert line.startswith("CONTROL ")
        rec = json.loads(line[8:])
        assert rec["kind"] == p["origin"] and rec["frame"] == p["source_frame"]
        expected = rec["state"] if rec["kind"] == "battle_start" else {k: rec[k] for k in p["source"]}
        assert p["source"] == expected and p["next_slot"] == p["source"]["slot"] + 1
    summary = raw["summary"]
    assert summary["failures"] == 0 and summary["cases"] == 60 and summary["references"] == 28
    assert summary["contact_hits"] == summary["correct_contacts"] > 0 and summary["caption_rects"] > 0
    cases = {(r["profile"], r["formation"], r["policy"]): r for r in raw["cases"]}
    refs = {(r["profile"], r["policy"]): r for r in raw["references"]}
    assert len(cases) == len(raw["cases"]) == 60
    assert len(refs) == len(raw["references"]) == 28
    assert set(cases) == set(itertools.product(profiles, (0, 1), POLICIES))
    native = [p for p in profiles if profiles[p]["origin"] == "battle_start"]
    assert set(refs) == set(itertools.product(native, POLICIES))
    for row in [*cases.values(), *refs.values()]:
        p = profiles[row["profile"]]
        source = p["source"]
        assert row["finished"] and row["next_slot"] == p["next_slot"] and row["seed"] == 713
        assert row["start_hp"] == source["hp"] and set(row["downed"]).issubset(source["party"])
        assert row["seconds"] > 0 and math.isfinite(row["hp_loss"])
        assert math.isclose(sum(row["start_hp"].values()) - sum(row["end_hp"][role] for role in source["party"]), row["hp_loss"], abs_tol=1e-6)
        mounted = stats(row)
        expected_roles = set(source["party"])
        if source["build"]["event_outcomes"].get("jack") == "recruited":
            expected_roles.add("jack")
        assert set(mounted) == expected_roles and set(row["end_hp"]) == expected_roles
        for role in source["party"]:
            eff = source["build"]["effective"][role]
            expected = [source["hp"][role], eff["hp"], eff["damage"], eff["attack_interval"], eff["attack_range"], eff["move_speed"]]
            assert all(math.isclose(a, b, rel_tol=1e-6, abs_tol=1e-6) for a, b in zip(mounted[role], expected, strict=True)), (row["profile"], role)
    for p, formation, policy in cases:
        row = cases[p, formation, policy]
        assert row["encounter"] == "qa_diversity_cursed_kennels" and not row["historic_stat_drift"]
        assert stats(row) == stats(cases[p, 0, "packed"])
        assert row["launches"] <= row["warnings"] and row["contacts"] <= row["launches"]
        assert isinstance(row["ledger"], list) and len(row["ledger"]) > 0
        assert all(math.isfinite(e["amount"]) and e["amount"] >= 0 and e["seconds"] >= 0 for e in row["ledger"])
    for (p, policy), row in refs.items():
        assert row["formation"] == 0 and row["encounter"] == profiles[p]["native_campaign_context"]["encounter"]
        assert stats(row) == stats(cases[p, 0, policy]), (p, policy, "native vs Kennels build")
    grouped = {}
    for group in ("early_II_III", "mid_VI_VII", "late_IX_XI"):
        selected = [r for r in cases.values() if stage(r) == group]
        control = [r for r in refs.values() if stage(r) == group]
        paired = [cases[r["profile"], 0, r["policy"]] for r in control]
        grouped[group] = {
            "kennels": digest(selected), "native_matched": digest(control),
            "kennels_matched": digest(paired), "warnings": sum(r["warnings"] for r in selected),
            "lunges": sum(r["launches"] for r in selected), "lunge_contacts": sum(r["contacts"] for r in selected),
            "lunge_hits": sum(r["lunge_hits"] for r in selected),
        }
    report = {"diagnostic_only": True, "full": digest(list(cases.values())),
              "native_context_pairs": len(refs), "by_stage": grouped,
              "by_policy": {p: digest([r for r in cases.values() if r["policy"] == p]) for p in POLICIES},
              "by_party_size": {str(n): digest([r for r in cases.values() if len(r["start_hp"]) == n]) for n in (1, 2, 3)},
              "naturally_wounded": digest([r for r in cases.values() if sum(r["start_hp"].values()) < 0.99 * sum(r["max_hp"][role] for role in r["start_hp"])]),
              "checks": summary["checks"], "contact_hits": summary["contact_hits"],
              "caption_body_intersections": summary["caption_body_intersections"], "caption_owner_errors": summary["caption_owner_errors"]}
    Path(sys.argv[2]).write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n")
    print("KENNELS_PRESSURE_SUMMARY " + json.dumps(report, separators=(",", ":")))
    # All results remain in the artifact even when the visual guard fails.
    assert summary["caption_body_intersections"] == summary["caption_owner_errors"] == 0, "caption readability requires review"

if __name__ == "__main__":
    main()
