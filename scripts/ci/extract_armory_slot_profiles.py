"""Extract deterministic, genuine pre-slot snapshots from act1_control_run logs.

The selection is by stage/party diversity, not original battle outcome. Source
trace lines and their SHA-256 are retained verbatim for audit; only CONTROL
records are parsed. Run from repository root with a directory of fresh logs.
"""
import hashlib
import json
import sys
from pathlib import Path

# (file stem, kind, next slot, stable profile ID). First battle start only:
# later Last Deal retries are not independent pre-encounter snapshots.
SELECTION = [
    ("knight-baseline", "battle_start", 3, "early_knight_solo"),
    ("ranger-baseline", "battle_start", 2, "early_ranger_solo"),
    ("mage-baseline", "battle_start", 2, "early_mage_solo"),
    ("knight-recruit", "battle_start", 2, "early_knight_ranger"),
    ("knight-29001-recruit", "battle_start", 7, "mid_knight_solo"),
    ("ranger-29005-recruit", "battle_start", 6, "mid_ranger_solo"),
    ("mage-baseline", "battle_start", 7, "mid_mage_ranger"),
    ("mage-29004-baseline", "battle_start", 7, "mid_mage_trio"),
    ("ranger-29004-recruit", "battle_start", 7, "mid_ranger_mage"),
    ("knight-baseline", "battle_start", 9, "late_knight_solo"),
    ("ranger-baseline", "battle_start", 11, "late_ranger_knight"),
    ("mage-baseline", "battle_start", 9, "late_mage_ranger_jack"),
    ("mage-29004-baseline", "battle_start", 9, "late_mage_trio"),
    ("ranger-29005-recruit", "battle_start", 11, "late_ranger_knight_jack"),
    ("mage-baseline", "checkpoint", 11, "late_mage_trio_jack"),
]
BASE = "48ac1d92fa23785e849409a221aa610b995119ad"
def sha(data):
    return hashlib.sha256(data).hexdigest()

def main():
    if len(sys.argv) != 3:
        raise SystemExit("usage: extract_armory_slot_profiles.py LOG_DIR OUTPUT.json")
    paths = Path(sys.argv[1])
    routes = {}
    parsed = {}
    for p in sorted(paths.glob("*.log")):
        data = p.read_bytes()
        if not any(line.startswith(b"CONTROL ") for line in data.splitlines()):
            continue
        assert b"SCRIPT ERROR" not in data and b"Parse Error" not in data, p
        rows = [(json.loads(line[8:]), line.decode()) for line in data.splitlines() if line.startswith(b"CONTROL ")]
        begin = next(r for r, _ in rows if r["kind"] == "begin")
        summary = next(r for r, _ in rows if r["kind"] == "summary")
        assert summary["status"] == "ended", (p, summary["status"])
        parsed[p.stem] = rows
        routes[p.stem] = {
            "log_sha256": sha(data), "role": begin["role"], "seed": begin["seed"],
            "policy": begin["policy"], "boss_plan": begin["boss_plan"],
            "boss_defeated": summary["state"]["boss"], "run_failed": summary["state"]["failed"],
            "resolved": summary["state"]["slot"], "battles": summary["battles"],
            "wins": summary["wins"], "selected": summary["selected"],
        }
    assert len(routes) == 12, len(routes)
    profiles = []
    for stem, kind, next_slot, name in SELECTION:
        rows = parsed[stem]
        match = next((i for i, (r, _) in enumerate(rows)
                      if r["kind"] == kind
                      and ((kind == "checkpoint" and r["slot"] + 1 == next_slot)
                           or (kind == "battle_start" and not r["wave"] and r["state"]["slot"] + 1 == next_slot))), None)
        assert match is not None, (stem, kind, next_slot)
        record, line = rows[match]
        source = record["state"] if kind == "battle_start" else {
            k: record[k] for k in ("slot", "party", "gold", "hp", "card", "boss", "failed", "build")
        }
        assert source["slot"] + 1 == next_slot and not source["failed"] and not source["boss"]
        assert source["party"][0] == record["role"], name
        assert set(source["hp"]) == set(source["party"]), name
        assert all(0 < hp <= source["build"]["effective"][role]["hp"] + 1e-5 for role, hp in source["hp"].items()), name
        native = None
        if kind == "battle_start":
            # First natural result of this actual fight, not a later retry.
            result = next(r for r, _ in rows[match+1:] if r["kind"] == "battle_result")
            assert result["encounter"] == record["encounter"]
            native = {"encounter": result["encounter"], "won": result["won"],
                      "seconds": result["seconds"], "units": result["units"]}
        profiles.append({"id": name, "route": stem, "origin": kind, "next_slot": next_slot,
                         "source_frame": record["frame"], "record_line_sha256": sha(line.encode()),
                         "record_line": line, "source": source, "native_campaign_context": native})
    just_ids = {p["id"] for p in profiles}
    assert len(just_ids) == len(SELECTION)
    body = {"base_revision": BASE, "godot": "4.7.2.stable", "driver":"scripts/dev/act1_control_run.gd",
            "runs":routes, "profiles":profiles}
    Path(sys.argv[2]).write_text(json.dumps(body, ensure_ascii=False, separators=(",",":")) + "\n")
    print(f"{len(routes)} natural routes; {len(profiles)} selected authentic pre-slot states")

if __name__ == "__main__":
    main()
