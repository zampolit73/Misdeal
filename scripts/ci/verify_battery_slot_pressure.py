"""Independently verify the authentic 6.4 case ledger and summarize pressure."""
import hashlib
import itertools
import json
import math
import statistics
import sys
from pathlib import Path

from verify_kennels_slot_pressure import read, stats, stage, loss_pct, digest

POLICIES = ("packed", "spread")


def close(a, b):
    return math.isclose(a, b, rel_tol=1e-6, abs_tol=1e-6)


def pairs_summary(pairs):
    a, b = zip(*pairs)
    shifts = [loss_pct(y)-loss_pct(x) for x, y in pairs]
    return {"pairs": len(pairs), "a": digest(a), "b": digest(b),
            "mean_b_minus_a_pp": round(statistics.mean(shifts), 3),
            "b_costlier": sum(d > 1e-6 for d in shifts),
            "b_cheaper": sum(d < -1e-6 for d in shifts),
            "b_loses_a_wins": sum(x["win"] and not y["win"] for x, y in pairs)}


def main():
    raw = read(sys.argv[1])
    fixture = read("docs/qa/combat_diversity_47/profiles.json")
    profiles = {p["id"]: p for p in fixture["profiles"]}
    assert len(profiles) == 15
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
    assert summary["failures"] == 0 and summary["cases"] == 120 and summary["pairs"] == 60 and summary["references"] == 28
    assert summary["caption_body_intersections"] == summary["caption_owner_errors"] == 0
    assert summary["contact_hits"] > 0 and summary["caption_rects"] > 0
    cases = {(r["profile"], r["formation"], r["policy"], r["candidate"]): r for r in raw["cases"]}
    refs = {(r["profile"], r["policy"]): r for r in raw["references"]}
    assert len(cases) == len(raw["cases"]) == 120
    assert len(refs) == len(raw["references"]) == 28
    assert set(cases) == set(itertools.product(profiles, (0, 1), POLICIES, ("a", "b")))
    native = [p for p in profiles if profiles[p]["origin"] == "battle_start"]
    assert set(refs) == set(itertools.product(native, POLICIES))
    for row in [*cases.values(), *refs.values()]:
        p = profiles[row["profile"]]
        source = p["source"]
        assert row["finished"] and row["next_slot"] == p["next_slot"] and row["seed"] == 713
        assert row["start_hp"] == source["hp"]
        assert row["seconds"] > 0 and math.isfinite(row["hp_loss"])
        assert close(sum(source["hp"].values()) - sum(row["end_hp"][role] for role in source["party"]), row["hp_loss"])
        assert set(row["downed"]) == {role for role in source["party"] if row["end_hp"][role] <= 0}
        mounted = stats(row)
        expected_roles = set(source["party"])
        if source["build"]["event_outcomes"].get("jack") == "recruited":
            expected_roles.add("jack")
        assert set(mounted) == expected_roles == set(row["end_hp"])
        for role in source["party"]:
            eff = source["build"]["effective"][role]
            expected = [source["hp"][role], eff["hp"], eff["damage"], eff["attack_interval"], eff["attack_range"], eff["move_speed"]]
            assert all(close(a, b) for a, b in zip(mounted[role], expected, strict=True))
        if "candidate" not in row:
            assert row["encounter"] == p["native_campaign_context"]["encounter"]
            continue
        assert not row["historic_stat_drift"]
        assert len(row["cycles"]) == row["warnings"] == row["resolves"] + row["cancellations"]
        assert stats(row) == stats(cases[p["id"], 0, "packed", "a"])
        if row["candidate"] == "a":
            assert row["warnings"] == row["contacts"] == row["bolt_damage"] == 0
        else:
            hits = [h for c in row["cycles"] for h in c["contacts"]]
            assert len(hits) == row["contacts"] and close(sum(h["loss"] for h in hits), row["bolt_damage"])
            assert sum(c["status"] == "resolved" for c in row["cycles"]) == row["resolves"]
            for c in row["cycles"]:
                if c["status"] == "cancelled":
                    assert not c["contacts"] and c["resolve_time"] < 0
                    continue
                assert c["status"] == "resolved" and c["resolve_time"]-c["warning_time"] >= 1.3-0.018
                if c["release_time"] >= 0:
                    assert c["release_time"]-c["resolve_time"] >= 0.20-0.018
                x, y, w, h = c["lane"]
                contact_roles = [hit["role"] for hit in c["contacts"]]
                assert len(contact_roles) == len(set(contact_roles)) and set(contact_roles) <= expected_roles
                for hit in c["contacts"]:
                    px, py = hit["point"]
                    assert x <= px < x+w and y <= py < y+h and hit["loss"] >= 0
                for safe in c["safe"]:
                    px, py = safe["point"]
                    assert not (x <= px < x+w and y <= py < y+h) and safe["role"] not in contact_roles
    pairs = []
    for p, form, policy in itertools.product(profiles, (0, 1), POLICIES):
        a, b = cases[p, form, policy, "a"], cases[p, form, policy, "b"]
        assert a["start"] == b["start"]
        pairs.append((a, b))
    selected = [b for a, b in pairs]
    context = [(refs[p, policy], cases[p, 0, policy, "b"]) for p in native for policy in POLICIES]
    assert all(stats(a) == stats(b) for a, b in context)
    masks = {s: lambda r, s=s: stage(r)==s for s in ("early_II_III","mid_VI_VII","late_IX_XI")}
    masks.update({p: lambda r, p=p: r["policy"] == p for p in POLICIES})
    masks.update({f"humans_{n}": lambda r, n=n: len(r["start_hp"]) == n for n in (1, 2, 3)})
    masks["wounded_before_battle"] = lambda r: any(u["hp"] < u["max_hp"] for u in r["start"] if u["team"] == 0 and u["role"] != "jack")
    masks["with_jack"] = lambda r: "jack" in r["end_hp"]
    by_bucket = {name: pairs_summary([pair for pair in pairs if predicate(pair[1])])
                 for name, predicate in masks.items() if any(predicate(b) for b in selected)}
    by_context = {name: pairs_summary([pair for pair in context if predicate(pair[1])])
                  for name, predicate in masks.items() if any(predicate(b) for a,b in context)}
    packed_spread = [(cases[p, f, "packed", "b"], cases[p, f, "spread", "b"]) for p,f in itertools.product(profiles,(0,1))]
    result = {"runtime": summary, "ordinary_vs_b": pairs_summary(pairs), "by_bucket": by_bucket,
              "native_context_vs_b": pairs_summary(context), "native_context_buckets": by_context,
              "packed_vs_spread": pairs_summary(packed_spread),
              "b_bolts": {k: sum(b[k] for b in selected) for k in ("warnings","resolves","contacts","cancellations","bolt_damage")},
              "b_losses": [{k:r[k] for k in ("profile","next_slot","formation","policy","start_hp","end_hp","downed","hp_loss","contacts")} for r in selected if not r["win"]],
              "b_profiles": {p:digest([b for b in selected if b["profile"]==p]) for p in profiles}}
    Path(sys.argv[2]).write_text(json.dumps(result, indent=2, sort_keys=True)+"\n")
    print("BATTERY_SLOT_PRESSURE",json.dumps(result, sort_keys=True))


if __name__ == "__main__":
    main()
