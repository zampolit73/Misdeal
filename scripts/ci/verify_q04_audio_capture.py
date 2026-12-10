"""Q04b native A-only audio gate: exact Q03 gameplay, real mixer evidence."""
import hashlib
import json
import math
import runpy
import sys
import wave
from array import array
from collections import Counter, defaultdict
from pathlib import Path

# Preserve the previously tested capture completeness checks.
runpy.run_path(str(Path(__file__).with_name("verify_q03_motion_capture.py")), run_name="__main__")
folder = Path(sys.argv[1])
arena, policy = sys.argv[2:4]
assert policy == "packed"
expected = {
    "cursed_armory": (65, "81eefee31b7ec71e426938ccf73cc3584ca40351f0ce23784067e0768e623598"),
    "cursed_kennels": (56, "669ade4f36257a2497519c580e59c8924a3335445aa73e6447171e6f03e50084"),
    "act2_mill_channel": (32, "f9464bf762f53d06ce59d608a56c54fb936fbaae8b5073a32bd09a649c857696"),
}
rows = [json.loads(s) for s in (folder / "events.jsonl").read_text().splitlines()]
summary = json.loads((folder / "summary.json").read_text())
events = [{k:v for k,v in r.items() if k != "engine_frame"} for r in rows if "seq" in r]
digest = hashlib.sha256(json.dumps(events, sort_keys=True, separators=(",",":")).encode()).hexdigest()
assert (len(events), digest) == expected[arena], "gameplay ledger differs from verified Q03b baseline"
assert rows[0]["audio_clock_fps"] == 60
cues = [r for r in rows if r["type"] == "cue"]
actors = [r for r in rows if r["type"] == "actor_cue"]
assert len(cues) == summary["audio_cues"] > 0
assert len(actors) == summary["actor_cues"] > 0
assert [r["cue_index"] for r in cues] == list(range(1,len(cues)+1))
assert [r["actor_cue_index"] for r in actors] == list(range(1,len(actors)+1))
assert all(r["disposition"] in ("played","throttled","no_voice") for r in cues), "missing or unknown combat cue"
assert any(r["disposition"] == "played" for r in cues)
families = defaultdict(Counter)
for row in cues:
    families[row["family"]][row["disposition"]] += 1
probe = json.loads((folder / "video_probe.json").read_text())
assert any(s["codec_type"] == "audio" for s in probe["streams"])
with wave.open(str(folder / "mixer.wav"), "rb") as w:
    channels, hz, width, count = w.getnchannels(), w.getframerate(), w.getsampwidth(), w.getnframes()
    assert (channels, hz, width) == (2,48000,2)
    samples = array("h", w.readframes(count))
    if sys.byteorder != "little":
        samples.byteswap()
assert len(samples) == count*channels
peak = max(abs(x) for x in samples)
rms = math.sqrt(sum(x*x for x in samples)/len(samples))
assert peak > 0 and rms > 0, "silent mixer"
assert count/hz >= summary["ticks"]/60 - 0.15
report = {
    "arena": arena, "policy": policy, "exact_q03_events_sha256": digest,
    "gameplay_events": len(events), "actor_cues": len(actors), "mixer_cues": len(cues),
    "dispositions": dict(Counter(r["disposition"] for r in cues)),
    "family_dispositions": {k:dict(v) for k,v in sorted(families.items())},
    "actor_event_counts": dict(Counter(r["event"] for r in actors)),
    "pcm": {"channels":channels,"sample_rate":hz,"sample_width":width,"frames":count,
            "duration_s":count/hz,"peak_dbfs":20*math.log10(peak/32768),
            "rms_dbfs":20*math.log10(rms/32768),
            "clipped_samples":sum(x in (-32768,32767) for x in samples)},
    "subjective_audio_approval":False,
}
(folder/"audio_report.json").write_text(json.dumps(report,indent=2))
print("Q04_AUDIO_BASELINE_VERIFIED",json.dumps(report))
