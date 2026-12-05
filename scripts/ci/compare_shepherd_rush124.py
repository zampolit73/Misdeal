"""Gate a QA-only visual marker against independent native 12.1 recordings."""
import collections
import hashlib
import json
import sys
from pathlib import Path
from verify_enemy103_live import fingerprint

# Populated from the verified original 12.1 recording, not from either new side.
EXPECTED = {
    "shepherd_duo_rear": {
        "gameplay_sha256": "2e7ea49017028da87b7ba326d98e86609a4fbc998840a6a9fa632eca3631c05f",
        "full_trace_sha256": "7b555cf68fae1f1ffffb6d8f3ad9e8fb359491753ad4a04faa9400c22f458711",
        "frames": 1195,
        "eligible_frames": 42,
        "eligible_lamb_samples": 42
    },
    "shepherd_knight_rear_bottom": {
        "gameplay_sha256": "44aa6db5da9de50e2d2007a6fc316570e78a96ff7e579af852024ef940694c0d",
        "full_trace_sha256": "bb2a262441c6f8a089d645bc2f1e3e880e0dd70a9458ed471d8f838894ffd169",
        "frames": 1318,
        "eligible_frames": 75,
        "eligible_lamb_samples": 92
    },
    "shepherd_knight_rear_top": {
        "gameplay_sha256": "6a30999e0470d9b1541fa57d57f1a47a1b8bacde2d50ad885a49b8dfbae1f350",
        "full_trace_sha256": "898090435f636bfd7bed62c3e959270b274e348c6c62fc5360a1bd9c0ffcd1c9",
        "frames": 1339,
        "eligible_frames": 75,
        "eligible_lamb_samples": 100
    }
}

def digest(value):
    return hashlib.sha256(json.dumps(value, sort_keys=True, separators=(",", ":")).encode()).hexdigest()

def full_trace(rows):
    ids = {}
    def normalize(value):
        if isinstance(value, list):
            return [normalize(v) for v in value]
        if not isinstance(value, dict):
            return value
        return {k: (ids.setdefault(v, len(ids)+1) if v else 0)
                if k in ("id", "target_id", "rush_target_id", "marked_id") else normalize(v)
                for k, v in value.items()}
    # Cue disposition/voice diagnostics are not authoritative gameplay; native PCM is
    # independently compared byte for byte. All original pose data is retained.
    return [normalize(r) for r in rows if r["type"] not in ("cue", "rush_marker_proof")]

def marker_evidence(rows, candidate):
    phases, marks, depth_rows = {}, {}, {}
    actors = collections.defaultdict(list)
    for r in rows:
        frame = r["engine_frame"]
        if r["type"] == "special" and r["kind"] == "whistle":
            assert frame not in phases
            phases[frame] = r["phase"]
        elif r["type"] == "special_actor":
            actors[frame].append(r)
        elif r["type"] == "rush_marker_proof":
            assert frame not in marks
            marks[frame] = r["marked_ids"]
            depth_rows[frame] = r["depths"]
    assert phases and phases.keys() == marks.keys(), "missing post-draw marker proof"
    boosted = {}
    for f, phase in phases.items():
        eligible = {a["id"] for a in actors[f] if phase == 2 and a["role"] == "ossuary_lamb"
                    and a["alive"] and a["rush_multiplier"] > 1.0 and a["rush_target_id"]}
        actual = set(marks[f])
        assert len(actual) == len(marks[f])
        depths = depth_rows[f]
        assert {d["id"] for d in depths} == actual and len(depths) == len(actual)
        for d in depths:
            assert d["unit_z"] == int(d["local_y"]), (f, d)
            assert d["art_relative"] and d["art_z"] > 0, (f, d)
        assert actual == (eligible if candidate else set()), (f, actual, eligible)
        if eligible:
            boosted[f] = len(eligible)
    assert boosted, "no real boosted lamb"
    return {"eligible_frames": len(boosted), "eligible_lamb_samples": sum(boosted.values()),
            "first_boosted_frame": min(boosted), "last_boosted_frame": max(boosted),
            "marked_frames": sum(bool(v) for v in marks.values()),
            "marked_lamb_samples": sum(len(v) for v in marks.values()),
            "depth_samples": sum(len(v) for v in depth_rows.values())}

def compare(a, b, route):
    expected = EXPECTED[route]
    baseline_trace, candidate_trace = full_trace(a), full_trace(b)
    assert fingerprint(a) == fingerprint(b) == expected["gameplay_sha256"], "authoritative gameplay drift"
    assert baseline_trace == candidate_trace, "original telemetry changed"
    assert digest(baseline_trace) == expected["full_trace_sha256"], "retained original telemetry drift"
    before, after = marker_evidence(a, False), marker_evidence(b, True)
    assert before["eligible_frames"] == after["eligible_frames"] == expected["eligible_frames"]
    assert before["eligible_lamb_samples"] == after["eligible_lamb_samples"] == expected["eligible_lamb_samples"]
    return {"route": route, "gameplay_sha256": fingerprint(a), "full_trace_sha256": digest(baseline_trace),
            "original_rows_per_side": len(baseline_trace), "baseline": before, "candidate": after}

def main():
    root, route = Path(sys.argv[1]), sys.argv[2]
    dirs = [root/"baseline", root/"candidate"]
    rows = [[json.loads(s) for s in (d/"events.jsonl").read_text().splitlines()] for d in dirs]
    result = compare(*rows, route)
    reports = [json.loads((d/"report.json").read_text()) for d in dirs]
    assert reports[0]["native"] == reports[1]["native"]
    assert int(reports[0]["native"]["frames"]) == EXPECTED[route]["frames"]
    pcm = [hashlib.sha256((d/"mixer.wav").read_bytes()).hexdigest() for d in dirs]
    assert pcm[0] == pcm[1], ("mixer PCM changed", pcm)
    result.update(native=reports[0]["native"], pcm_sha256=pcm[0])
    (root/"comparison.json").write_text(json.dumps(result, indent=2)+"\n")
    print(json.dumps(result, indent=2))

if __name__ == "__main__":
    main()
