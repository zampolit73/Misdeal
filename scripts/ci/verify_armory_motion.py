"""Verify actual native Armory motion evidence; never infer frames from sim."""
import json
import pathlib
import subprocess
import sys
from fractions import Fraction

root = pathlib.Path(sys.argv[1])
report = json.loads((root / "motion.json").read_text())
assert report["failures"] == 0 and report["display"] != "headless", report
assert report["fixed_fps"] == 60 and report["frame_sample"] == "post_draw"
case, = report["cases"]
assert report["exact_cases"] == 1 and case["matches_42"]
rows = [json.loads(line) for line in (root / (case["case"] + ".jsonl")).read_text().splitlines()]
frames = [r for r in rows if r["type"] == "frame"]
assert len(frames) == case["samples"]
assert [r["sample"] for r in frames] == list(range(len(frames)))
assert all(b["engine_frame"] == a["engine_frame"] + 1 for a, b in zip(frames, frames[1:]))
assert frames[0]["stage"] == "prep"
assert len([r for r in frames if r["stage"] == "result"]) == 60
assert any(r["stage"] == "combat" for r in frames)
assert frames[-1]["seconds"] == case["mechanics"]["seconds"]
assert all(len(r["actors"]) == 3 for r in frames)
contacts = [r for r in rows if r["type"] == "contact"]
assert len(contacts) == len(case["contacts"]) > 0
assert all(r["pose"] == "attack:3" for r in contacts)
for contact in contacts:
    if contact["kind"] == "ordinary":
        assert contact["gap_px"] >= 0 and contact["weapon_pixels"] > 0
resolves = [r for r in rows if r["type"] == "resolve"]
assert len(resolves) == len(case["sweep_resolutions"])
assert all(r["pose"] == "attack:3" for r in resolves)
if case["mechanics"]["candidate"] == "original_b":
    assert all(r["angle"] == 110 for r in resolves)
probe = json.loads(subprocess.check_output([
    "ffprobe", "-v", "error", "-select_streams", "v:0", "-count_frames",
    "-show_entries", "stream=width,height,avg_frame_rate,r_frame_rate,nb_read_frames,duration",
    "-of", "json", str(root / "motion.mp4")]))
video, = probe["streams"]
assert (video["width"], video["height"]) == (1280, 720), video
assert Fraction(video["avg_frame_rate"]) == Fraction(video["r_frame_rate"]) == 60, video
count = int(video["nb_read_frames"])
assert len(frames) <= count <= len(frames) + 300, (count, len(frames))
assert abs(float(video["duration"]) - count / 60) < 0.02, video
(root / "video_probe.json").write_text(json.dumps({
    "case": case["case"], "video": video, "sampled_frames": len(frames),
    "first_engine_frame": frames[0]["engine_frame"], "last_engine_frame": frames[-1]["engine_frame"],
    "native_frame_count": count,
    "scope": "uncut engine framebuffer including startup; no exact AVI offset asserted",
}, indent=2) + "\n")
print("ARMORY_NATIVE_VIDEO_VERIFIED", case["case"], count, "frames")
