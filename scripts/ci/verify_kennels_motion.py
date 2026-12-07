"""Verify the native Movie Maker artifact and actual sampled frame ledger."""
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
assert report["contact_hits"] == report["correct_contact"] > 0
rows = [json.loads(line) for line in (root / (case["case"] + ".jsonl")).read_text().splitlines()]
frames = [r for r in rows if r["type"] == "frame"]
assert len(frames) == case["samples"]
assert [r["sample"] for r in frames] == list(range(len(frames)))
assert all(b["engine_frame"] == a["engine_frame"] + 1 for a, b in zip(frames, frames[1:]))
assert len([r for r in frames if r["stage"] == "prep"]) == 60
assert len([r for r in frames if r["stage"] == "result"]) == 60
assert any(r["stage"] == "combat" for r in frames)
assert frames[-1]["seconds"] == case["seconds"]
assert all(len(r["actors"]) == 3 for r in frames)
assert len([r for r in rows if r["type"] == "damage"]) == len(case["hits"])
probe = json.loads(subprocess.check_output([
    "ffprobe", "-v", "error", "-select_streams", "v:0", "-count_frames",
    "-show_entries", "stream=width,height,avg_frame_rate,r_frame_rate,nb_read_frames,duration",
    "-of", "json", str(root / "motion.mp4")]))
video, = probe["streams"]
assert (video["width"], video["height"]) == (1280, 720), video
assert Fraction(video["avg_frame_rate"]) == Fraction(video["r_frame_rate"]) == 60, video
count = int(video["nb_read_frames"])
# The movie also includes the startup / actual F6 launch before the
# first sampled prep frame. Do not claim exact ledger-to-AVI offset.
assert len(frames) <= count <= len(frames) + 300, (count, len(frames))
assert abs(float(video["duration"]) - count / 60) < 0.02, video
(root / "video_probe.json").write_text(json.dumps({
    "case": case["case"], "video": video, "sampled_frames": len(frames),
    "first_engine_frame": frames[0]["engine_frame"],
    "last_engine_frame": frames[-1]["engine_frame"],
    "native_frame_count": count,
    "scope": "uncut engine framebuffer, startup included; no exact AVI offset asserted",
}, indent=2) + "\n")
print("KENNELS_NATIVE_VIDEO_VERIFIED", case["case"], count, "frames")
