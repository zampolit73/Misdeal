"""Validate capture completeness, not artistic quality or gameplay balance."""
import json
import sys
from pathlib import Path
from fractions import Fraction

folder = Path(sys.argv[1])
arena, policy, variant = sys.argv[2:5]
summary = json.loads((folder / "summary.json").read_text())
rows = [json.loads(line) for line in (folder / "events.jsonl").read_text().splitlines()]
probe = json.loads((folder / "video_probe.json").read_text())
assert summary["arena"] == arena and summary["policy"] == policy
assert summary["variant"] == variant and summary["formation"] == 0
assert rows[0]["type"] == "setup" and rows[-1]["type"] == "summary"
assert rows[-1]["data"] == summary
assert rows[0]["party"] == ["knight", "ranger", "mage"]
frames = [r for r in rows if r["type"] == "frame"]
assert len(frames) >= 120
assert all(b["tick"] == a["tick"]+1 for a,b in zip(frames,frames[1:]))
assert len({r["engine_frame"] for r in frames}) == len(frames)
assert frames[0]["stage"] == "prep" and frames[-1]["stage"] == "result"
live = [r for r in frames if r["stage"] == "combat"]
assert len(live) == summary["live_samples"] > 0
assert sum(bool(r["body_aabb_pairs"]) for r in live) == summary["body_aabb_frames"]
assert sum(bool(r["hp_body_aabb_pairs"]) for r in live) == summary["hp_body_aabb_frames"]
events = [r for r in rows if "seq" in r]
assert [r["seq"] for r in events] == list(range(1,summary["events"]+1))
assert sum(r["type"] == "attack" for r in events) == summary["attacks"] > 0
assert sum(r["type"] == "received" for r in events) == summary["received"] > 0
assert sum(r["type"] == "diagnostic_damage" for r in events) == summary["diagnostic_damage"]
video = next(s for s in probe["streams"] if s["codec_type"] == "video")
assert (video["width"],video["height"]) == (1280,720)
assert Fraction(video["avg_frame_rate"]) == 60
assert float(video["duration"]) >= len(frames)/60-0.1
assert (folder / "motion.mp4").stat().st_size > 0
print(f"Q03_CAPTURE_VERIFIED {arena} {policy}: {len(frames)} frames, {len(events)} events, {len(live)} live samples")
