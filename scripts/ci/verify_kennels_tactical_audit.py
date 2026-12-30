"""Replay verification for real pre-III states and actual B planner fights."""
import argparse
from copy import deepcopy
import hashlib
import itertools
import json
import math
import statistics
from collections import Counter
from pathlib import Path

DIR = Path("docs/qa/combat_diversity_57")
POLICIES = ("default", "offset", "handler_hunt", "screen")
STAT_KEYS = ("hp", "max_hp", "damage", "interval", "attack_range", "speed")

# The archived 5.7 profiles predate Travel 2.21. Preserve their raw records
# and require the exact additional decision in the four current replays.
WELL_CHOICES = {
    "knight-30101-recruit-3": "rescue_blood",
    "knight-30104-baseline-3": "leave_lost",
    "ranger-30108-recruit-3": "rescue_blood",
    "ranger-30114-recruit-3": "rescue_blood",
}


def read(path):
    return json.loads(Path(path).read_text())


def sha(data):
    return hashlib.sha256(data).hexdigest()


def close(a, b):
    return math.isclose(a, b, rel_tol=1e-6, abs_tol=1e-6)


def live_prefix(record):
    """Project the two Wildfire openings without modifying the frozen B inputs."""
    source = record["source"]
    if "mage_wildfire" not in source["build"]["hero_upgrade_ids"]:
        return record
    # Both were a recruitment followed by a victory. No intervening event,
    # starting style, or splash relic modifies the recorded Wildfire hit.
    assert record["selected"] in (["rattling_bridge", "grave_crossfire"], ["rattling_bridge", "bone_shepherd"])
    expected = deepcopy(record)
    stats = expected["source"]["build"]["effective"]
    mage = stats["mage"]
    assert (mage["damage"], mage["splash_damage"]) == (28.536, 0.85)
    mage["damage"] = round(mage["damage"] / 0.82 * 0.90, 8)
    mage["dps"] = round(mage["damage"] / mage["attack_interval"], 8)
    mage["splash_damage"] = 0.50 + 0.28
    for role in source["party"]:
        hp = max(source["hp"][role], stats[role]["hp"] * 0.45)
        expected["source"]["hp"][role] = hp
        expected["save"]["hp"][role] = hp
    return expected


def validate_sources(prefix_logs=None):
    f = read(DIR / "profiles.json")
    old = Path("docs/qa/combat_diversity_56/results.json")
    assert f["paired_56_sha256"] == sha(old.read_bytes())
    old_profiles = {p["case"]: p["control"] for p in read(old)["pairs"] if p["slot"] == 3}
    manifest = {f"{r}-{s}-{p}-3" for r, s, p, _ in (l.split() for l in (DIR / "prefix_cases.txt").read_text().splitlines())}
    profiles = {p["id"]: p for p in f["profiles"]}
    assert len(profiles) == len(f["profiles"]) == 27
    assert set(profiles) == manifest | set(old_profiles)
    for id, p in profiles.items():
        s = p["source"]
        assert s["slot"] == 2 and p["next_slot"] == 3 and not s["failed"] and not s["boss"]
        assert len(p["log_sha256"]) == 64
        if p["origin"] == "paired_56":
            c = old_profiles[id]
            pre = c["pre"]
            assert s == dict(slot=2, party=pre["party"], hp=pre["hp"], gold=pre["gold"], card=c["target"], boss=False, failed=False, build=pre["build"])
            assert p["log_sha256"] == c["log_sha256"]
        else:
            assert p["origin"] == "native_prefix" and id in manifest
            assert p["record_line"].startswith("KENNELS_PREFIX ")
            r = json.loads(p["record_line"].split(" ", 1)[1])
            assert s == r["source"]
            assert r["save"]["scene"] == "res://scenes/table/table.tscn"
            assert r["save"]["hp"] == s["hp"] and r["save"]["party"] == s["party"]
            assert r["save"]["resolved_ids"] == r["selected"] and len(r["selected"]) == 2 and r["offered"]
            assert r["battles"] == r["wins"]
            assert ("whispering_well" in r["selected"]) == (id in WELL_CHOICES)
            if id in WELL_CHOICES:
                build = r["source"]["build"]
                assert "whispering_well" not in build["event_outcomes"]
                rescued = WELL_CHOICES[id] == "rescue_blood"
                assert build["hero_fates"]["mage"] == ("joined" if rescued else "lost")
                assert ("mage" in build["rescue_scar_roles"]) == rescued
                build["event_outcomes"]["whispering_well"] = WELL_CHOICES[id]
            if prefix_logs is not None:
                log = (prefix_logs / (id.removesuffix("-3") + ".log")).read_text()
                records = [json.loads(l.split(" ", 1)[1]) for l in log.splitlines() if l.startswith("KENNELS_PREFIX ")]
                assert len(records) == 1 and records[0] == live_prefix(r), (id, "prefix state diverged")
                deals = [json.loads(l[8:]) for l in log.splitlines() if l.startswith("CONTROL ") and '"kind":"deal"' in l]
                assert [d["chosen"] for d in deals] == r["selected"] and [d["slot"] for d in deals] == [1, 2]
    before = f["before_well_fix"]
    assert len(before) == 1 and before[0]["case"] == "ranger-30114-recruit"
    rejected = json.loads(before[0]["record_line"].split(" ", 1)[1])
    assert rejected["save"]["resolved"] == 1 and rejected["source"]["slot"] == 2
    restored = profiles["ranger-30114-recruit-3"]["source"]
    # Same real build, just the missing checkpoint now advances.
    assert restored == rejected["source"]
    return profiles


def wounded(p):
    s = p["source"]
    return any(s["hp"][r] < s["build"]["effective"][r]["hp"] - 0.001 for r in s["party"])


def pct(r):
    return 100 * r["hp_loss"] / sum(r["start_hp"].values())


def digest(rows):
    out = dict(cases=len(rows), wins=sum(r["win"] for r in rows),
               human_downs=sum(len(r["downed"]) for r in rows),
               mean_loss_pct=round(statistics.mean(map(pct, rows)), 3),
               mean_seconds=round(statistics.mean(r["seconds"] for r in rows), 3),
               mean_handler_death_seconds=round(statistics.mean([r["handler_death_second"] for r in rows if r["handler_death_second"] >= 0]), 3))
    for k in ("warnings", "launches", "contacts", "misses", "cancellations", "intercepts", "lunge_hits", "lunge_damage"):
        out[k] = round(sum(r[k] for r in rows), 3)
    paths = [p for r in rows for p in r["paths"]]
    out["intercept_pairs"] = dict(Counter(p["marked"] + "->" + p["victim"] for p in paths if p["status"] == "contact" and p["marked"] != p["victim"]))
    out["cancel_reasons"] = dict(Counter(p["reason"] for p in paths if p["status"] == "cancelled"))
    out["lunge_victims"] = dict(Counter(p["victim"] for p in paths if p["status"] == "contact"))
    return out


def main():
    cli = argparse.ArgumentParser()
    cli.add_argument("output")
    cli.add_argument("raw", nargs="+")
    cli.add_argument("--prefix-logs", type=Path)
    args = cli.parse_args()
    profiles = validate_sources(args.prefix_logs)
    raw = [read(p) for p in args.raw]
    summary = {k: sum(x["summary"][k] for x in raw) for k in raw[0]["summary"]}
    assert summary["failures"] == 0 and summary["profiles"] == len(profiles)
    assert summary["contact_hits"] == summary["correct_contacts"] > 0
    rows = [r for x in raw for r in x["cases"]]
    cases = {(r["profile"], r["formation"], r["policy"]): r for r in rows}
    expected = {(id, f, policy) for id, p in profiles.items() for f in (0, 1) for policy in POLICIES if policy != "screen" or ("knight" in p["source"]["party"] and len(p["source"]["party"]) > 1)}
    assert set(cases) == expected and len(cases) == len(rows) == summary["cases"]
    for key, r in cases.items():
        id, f, policy = key
        p = profiles[id]
        s = p["source"]
        assert r["finished"] and r["encounter"] == "qa_diversity_cursed_kennels" and not r["historic_stat_drift"], key
        assert r["start_hp"] == s["hp"] and r["next_slot"] == 3
        start = {u["role"]: u for u in r["start"] if u["team"] == 0}
        assert set(start) == set(s["party"]) | ({"jack"} if s["build"]["event_outcomes"].get("jack") == "recruited" else set())
        for role in s["party"]:
            st = s["build"]["effective"][role]
            assert all(close(start[role][a], b) for a, b in zip(STAT_KEYS, (s["hp"][role], st["hp"], st["damage"], st["attack_interval"], st["attack_range"], st["move_speed"])))
        for a, b in itertools.combinations(start.values(), 2):
            # Production unit data: 22/22/22 hero body radii and 16 Jack;
            # native drag rejects when radii + 10 clearance overlap.
            assert math.dist(a["position"], b["position"]) + 1e-5 >= 10 + sum(16 if u["role"] == "jack" else 22 for u in (a, b)), (key, "placement overlap")
        baseline = cases[id, f, "default"]
        assert [tuple(u[k] for k in ("team", "role", *STAT_KEYS)) for u in r["start"]] == [tuple(u[k] for k in ("team", "role", *STAT_KEYS)) for u in baseline["start"]]
        if policy == "handler_hunt":
            assert r["start"] == baseline["start"]
            assert all(o[0]["tactic"] == "hunt" and o[0]["target"] == r["handler"] for o in r["orders"].values())
            assert all(h[0]["assigned"] == r["handler"] for h in r["history"].values())
        elif policy == "screen":
            assert all([i["tactic"] for i in o] == ["defense", "assault"] and o[0]["limit"] == 3 for o in r["orders"].values())
        else:
            assert all(len(o) == 1 and o[0]["tactic"] == "assault" and o[0]["target"] is None for o in r["orders"].values())
            if policy == "offset":
                assert r["orders"] == baseline["orders"]
        assert close(sum(s["hp"][h] - r["end_hp"][h] for h in s["party"]), r["hp_loss"])
        assert set(r["downed"]) == {h for h in s["party"] if r["end_hp"][h] <= 0}
        paths = r["paths"]
        counts = Counter(path["status"] for path in paths)
        assert len(paths) == r["warnings"] and counts["contact"] == r["contacts"] and counts["miss"] == r["misses"]
        assert sum(path["status"] == "contact" and path["marked"] != path["victim"] for path in paths) == r["intercepts"]
        assert r["warnings"] >= r["launches"] >= r["contacts"] + r["misses"]
        assert r["handler_death_second"] <= r["seconds"] + 1e-6 and (not r["win"] or r["handler_death_second"] >= 0)
        # Cross-check real diagnostic hits, not merely animation/path counters.
        lunge = [hit for hit in r["ledger"] if hit["lunge"] and hit["amount"] > 0]
        assert len(lunge) == r["lunge_hits"] and close(sum(hit["amount"] for hit in lunge), r["lunge_damage"])
    by_policy = {}
    for policy in POLICIES:
        subset = [r for r in rows if r["policy"] == policy]
        matched = [cases[r["profile"], r["formation"], "default"] for r in subset]
        by_policy[policy] = digest(subset)
        by_policy[policy]["matched_default"] = digest(matched)
        deltas = [pct(r) - pct(b) for r, b in zip(subset, matched)]
        by_policy[policy]["delta_pp"] = round(statistics.mean(deltas), 3)
        by_policy[policy]["less_loss"] = sum(d < -1e-6 for d in deltas)
        by_policy[policy]["more_loss"] = sum(d > 1e-6 for d in deltas)
    result = {"diagnostic_only": True, "runtime": summary, "profiles": len(profiles), "wounded_profiles": sum(map(wounded, profiles.values())),
              "duo_profiles": sum(len(p["source"]["party"]) > 1 for p in profiles.values()),
              "by_policy": by_policy,
              "wounded_by_policy": {policy: digest([r for r in rows if r["policy"] == policy and wounded(profiles[r["profile"]])]) for policy in POLICIES},
              "by_formation": {str(f): {policy: digest([r for r in rows if r["policy"] == policy and r["formation"] == f]) for policy in POLICIES} for f in (0, 1)}}
    # Keep all observed case outcomes, real path telemetry, mounted positions,
    # source IDs and digest of full actual damage/journal evidence. CI retains raw.
    result["cases"] = [{**{k: r[k] for k in ("profile", "formation", "policy", "start_hp", "end_hp", "hp_loss", "win", "downed", "seconds", "handler_death_second", "warnings", "launches", "contacts", "misses", "cancellations", "intercepts", "lunge_hits", "lunge_damage", "paths")},
                        "positions": {u["role"]: u["position"] for u in r["start"] if u["team"] == 0},
                        "ledger_sha256": sha(json.dumps(r["ledger"], separators=(",", ":"), sort_keys=True).encode()),
                        "history_sha256": sha(json.dumps(r["history"], separators=(",", ":"), sort_keys=True).encode())} for r in sorted(rows, key=lambda r: (r["profile"], r["formation"], r["policy"]))]
    Path(args.output).write_text(json.dumps(result, ensure_ascii=False, separators=(",", ":")) + "\n")
    print("KENNELS_TACTICAL_SUMMARY", json.dumps({k: v for k, v in result.items() if k != "cases"}, separators=(",", ":")))
    assert summary["caption_owner_errors"] == summary["caption_body_intersections"] == 0, "caption issue; evidence retained"


if __name__ == "__main__":
    main()
