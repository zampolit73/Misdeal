"""Repeated real QA recorder captures: legacy default versus new explicit fixed clock."""
import hashlib
import json
import sys
from pathlib import Path

from verify_enemy103_live import fingerprint

MODES = ("wall", "fixed", "fixed_stress")
QA_ROWS = {"audio_clock_config", "audio_clock130_config", "audio_clock130",
           "audio_clock130_guard", "audio_clock130_stall"}


def read_capture(directory, mode):
    rows = [json.loads(line) for line in (directory / "events.jsonl").read_text().splitlines()]
    groups = lambda t: [r for r in rows if r["type"] == t]
    fixed, stress = mode != "wall", mode == "fixed_stress"
    fps = 60 if fixed else 0
    cfg, guards, stalls = (groups(t) for t in ("audio_clock130_config", "audio_clock130_guard", "audio_clock130_stall"))
    assert len(cfg) == len(guards) == 1
    assert cfg[0]["fps"] == fps and cfg[0]["stress"] == stress and cfg[0]["invalid_rate_rejected"]
    assert guards[0]["late_rejected"] and guards[0]["fps"] == fps
    assert len(groups("audio_clock_config")) == int(fixed)
    assert len(stalls) == int(stress)
    if stress:
        assert stalls[0]["duration_wall_ms"] >= 200
        assert stalls[0]["frame_before"] == stalls[0]["engine_frame"]
    cues, probes = groups("cue"), groups("audio_clock130")
    keys = ("event", "role", "family", "engine_frame", "sample")
    requests = [tuple(r[k] for k in keys) for r in cues]
    assert len(cues) == len(probes) > 0
    assert requests == [tuple(r[k] for k in keys) for r in probes]
    last, thresholds = {}, {}
    last_wall = -1
    for c, p in zip(cues, probes):
        family = c["family"]
        assert p["fps"] == fps
        assert p["wall_ms"] >= last_wall
        last_wall = p["wall_ms"]
        assert p["clock_ms"] == (p["engine_frame"] * 1000 // 60 if fixed else p["wall_ms"])
        assert p["previous_ms"] == last.get(family, -100000)
        assert p["elapsed_ms"] == p["clock_ms"] - p["previous_ms"]
        # One last-played clock per family, but a shorter armor cooldown
        # for a Knight receiving the hit (CombatAudio._cue_minimum_ms).
        rule = family
        if family == "hit_armor":
            knight = p["role"] == "knight"
            assert p["minimum_ms"] == (50 if knight else 175), (p["role"], p["minimum_ms"])
            if knight:
                rule = "hit_armor/knight"
        assert p["minimum_ms"] > 0 and p["minimum_ms"] == thresholds.setdefault(rule, p["minimum_ms"])
        assert p["throttled"] == (p["elapsed_ms"] < p["minimum_ms"])
        assert p["throttled"] == (c["disposition"] == "throttled")
        assert c["disposition"] in ("played", "throttled", "no_voice")
        if c["disposition"] == "played":
            last[family] = p["clock_ms"]
    original = [r for r in rows if r["type"] not in QA_ROWS]
    ids = {}
    def identity(value):
        return ids.setdefault(value, len(ids) + 1) if value else 0
    def normalize(value):
        if isinstance(value, list):
            return [normalize(x) for x in value]
        if not isinstance(value, dict):
            return value
        return {k: identity(v) if k in ("id", "target_id", "rush_target_id", "marked_id") else
                [identity(x) for x in v] if k == "affected_ids" else normalize(v) for k, v in value.items()}
    trace = [normalize(r) for r in original if r["type"] != "cue"]
    full_hash = hashlib.sha256(json.dumps(trace, sort_keys=True, separators=(",", ":")).encode()).hexdigest()
    report = json.loads((directory / "report.json").read_text())
    native = report["native"]
    assert native["fps"] == "60/1"
    mixer = hashlib.sha256((directory / "mixer.wav").read_bytes()).hexdigest()
    return {"native": native, "fingerprint": fingerprint(original), "full_trace_sha256": full_hash, "rows": len(trace),
            "requests": requests, "cues": cues, "thresholds": thresholds, "pcm_sha256": mixer, "fps": fps,
            "stall": stalls[0] if stress else None, "guards": guards[0], "probe_count": len(probes)}


def compare(root, route):
    runs = {mode: read_capture(root / mode, mode) for mode in MODES}
    baseline = runs["wall"]
    for run in runs.values():
        for field in ("native", "fingerprint", "full_trace_sha256", "rows", "requests", "thresholds"):
            assert run[field] == baseline[field], (route, field)
    assert runs["fixed"]["cues"] == runs["fixed_stress"]["cues"], "fixed cue outcomes differ"
    assert runs["fixed"]["pcm_sha256"] == runs["fixed_stress"]["pcm_sha256"], "fixed PCM differs"
    output = {"schema": "misdeal-audio-clock130-v1", "route": route,
              "default_wall_preserved": True, "fixed_cues_equal": True, "fixed_pcm_equal": True,
              "gameplay_equal": True, "cue_requests_equal": True,
              "wall_pcm_equals_fixed": baseline["pcm_sha256"] == runs["fixed"]["pcm_sha256"],
              "runs": {m: {k: v for k, v in run.items() if k not in ("cues", "requests")} for m, run in runs.items()}}
    (root / "clock_comparison.json").write_text(json.dumps(output, indent=2) + "\n")
    print(json.dumps(output, indent=2))


if __name__ == "__main__":
    compare(Path(sys.argv[1]), sys.argv[2])
