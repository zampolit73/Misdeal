"""Validate real mixer-gate decisions against the sampled clock, not a synthetic cue stream."""
import hashlib
import json
import sys
from pathlib import Path

from compare_court_seal127 import EXPECTED, digest, full_trace, evidence
from verify_enemy103_live import fingerprint

MODES = ("wall", "wall_stress", "fixed", "fixed_stress")
TARGET_FRAME = 137


def inspect_run(directory, route, mode):
    rows = [json.loads(s) for s in (directory / "events.jsonl").read_text().splitlines()]
    original = [r for r in rows if r["type"] not in ("audio_clock129", "audio_clock129_stall")]
    expected = EXPECTED[route]
    assert fingerprint(original) == expected["gameplay_sha256"], "gameplay changed"
    trace = full_trace(original)
    assert digest(trace) == expected["full_trace_sha256"], "original non-audio trace changed"
    assert evidence(original, False)["drawn_frames"] == expected["drawn_frames"]
    cues = [r for r in rows if r["type"] == "cue"]
    probes = [r for r in rows if r["type"] == "audio_clock129"]
    stalls = [r for r in rows if r["type"] == "audio_clock129_stall"]
    assert len(probes) == len(cues) > 0, "missing real mixer observation"
    keys = ("event", "role", "family", "engine_frame", "sample")
    requests = [tuple(r[k] for k in keys) for r in cues]
    assert requests == [tuple(p[k] for k in keys) for p in probes], "cue/proof order mismatch"
    fixed = mode.startswith("fixed")
    stressed = mode.endswith("_stress")
    assert len(stalls) == int(stressed)
    if stressed:
        assert stalls[0]["engine_frame"] == TARGET_FRAME and stalls[0]["duration_wall_ms"] >= 200
    last = {}
    prior_wall = -1
    for c, p in zip(cues, probes):
        family = c["family"]
        assert p["fps"] == (60 if fixed else 0)
        assert p["wall_ms"] >= prior_wall
        prior_wall = p["wall_ms"]
        assert p["clock_ms"] == (p["engine_frame"] * 1000 // 60 if fixed else p["wall_ms"])
        assert p["previous_ms"] == last.get(family, -100000), (family, p, last)
        assert p["elapsed_ms"] == p["clock_ms"] - p["previous_ms"]
        assert p["minimum_ms"] > 0
        assert p["throttled"] == (p["elapsed_ms"] < p["minimum_ms"])
        assert p["throttled"] == (c["disposition"] == "throttled"), (c, p)
        assert c["disposition"] in ("throttled", "played", "no_voice"), c
        if c["disposition"] == "played":
            last[family] = p["clock_ms"]
    targeted = [(c, p) for c, p in zip(cues, probes)
                if c["engine_frame"] == TARGET_FRAME and c["family"] == "enemy_step"]
    assert len(targeted) == 2, targeted
    assert targeted[0][0]["disposition"] == "played", targeted
    assert targeted[1][1]["previous_ms"] == targeted[0][1]["clock_ms"], targeted
    if stressed:
        assert targeted[1][1]["wall_ms"] - targeted[0][1]["wall_ms"] >= 200, targeted
    report = json.loads((directory / "report.json").read_text())
    native = report["native"]
    assert int(native["frames"]) == expected["frames"] and native["fps"] == "60/1"
    mixer = hashlib.sha256((directory / "mixer.wav").read_bytes()).hexdigest()
    return {
        "mode": mode, "native": native, "requests": requests, "cues": cues,
        "probe_count": len(probes), "original_rows": len(trace), "pcm_sha256": mixer,
        "stall": stalls[0] if stressed else None,
        "targeted": [{"cue": c, "probe": p} for c, p in targeted],
    }


def compare(root, route):
    results = {mode: inspect_run(root / mode, route, mode) for mode in MODES}
    reference = results["wall"]
    for r in results.values():
        assert r["requests"] == reference["requests"], "different actual cue requests"
        assert r["native"] == reference["native"], "different native duration"
    def target(mode):
        return results[mode]["targeted"][1]
    assert target("wall")["cue"]["disposition"] == "throttled", target("wall")
    assert target("wall_stress")["cue"]["disposition"] in ("played", "no_voice"), target("wall_stress")
    for mode in ("fixed", "fixed_stress"):
        assert target(mode)["cue"]["disposition"] == "throttled" and target(mode)["probe"]["elapsed_ms"] == 0
    wall_diffs = sum(a != b for a, b in zip(results["wall"]["cues"], results["wall_stress"]["cues"]))
    assert wall_diffs > 0 and results["wall"]["pcm_sha256"] != results["wall_stress"]["pcm_sha256"], "wall-clock perturbation did not reproduce audio difference"
    assert results["fixed"]["cues"] == results["fixed_stress"]["cues"], "fixed-clock cue outcomes differ"
    assert results["fixed"]["pcm_sha256"] == results["fixed_stress"]["pcm_sha256"], "fixed-clock PCM differs"
    output = {"schema": "misdeal-audio-clock129-v1", "route": route, "target_frame": TARGET_FRAME,
              "cue_requests_equal": True, "wall_cue_diffs": wall_diffs, "wall_pcm_equal": False,
              "fixed_cues_equal": True, "fixed_pcm_equal": True,
              "gameplay_sha256": EXPECTED[route]["gameplay_sha256"],
              "full_trace_sha256": EXPECTED[route]["full_trace_sha256"],
              "runs": {m: {k: v for k, v in r.items() if k not in ("cues", "requests")}
                       for m, r in results.items()}}
    (root / "clock_comparison.json").write_text(json.dumps(output, indent=2) + "\n")
    print(json.dumps(output, indent=2))


if __name__ == "__main__":
    compare(Path(sys.argv[1]), sys.argv[2])
