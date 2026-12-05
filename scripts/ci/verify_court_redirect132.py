"""Validate real native replay of the two legal 13.1 fixtures (positive and negative)."""
import hashlib
import json
import struct
import subprocess
import sys
import wave
from pathlib import Path

from report_court_redirect131 import run

root = Path(sys.argv[1])
mode = sys.argv[2]
assert mode in ("positive", "negative")
report = run(root)
case = report["case"]
assert case["seed"] == 713 and case["front"] == "mage" and case["formation"] == 1
assert (case["tactic"], case["front_y"]) == (("assault", 0.0) if mode == "positive" else ("hunt", 1.0))
assert report["result"]["won"] is True
rows = [json.loads(line) for line in (root / "events.jsonl").read_text().splitlines()]
group = lambda t: [r for r in rows if r["type"] == t]
config, summary = group("native_config"), group("native_summary")
assert len(config) == len(summary) == 1
config, summary = config[0], summary[0]
assert config["fps"] == 60 and config["movie"] and config["renderer"] != "headless" and not config["qa_melee_preview"]
assert (config["width"], config["height"]) == (1280, 720)
for field, type_name in (("attacks","attack"),("damage_events","damage"),("cues","cue"),("draw_samples","native_draw")):
    assert summary[field] == len(group(type_name)) > 0
assert any(c["disposition"] == "played" for c in group("cue"))
assert any(d["amount"] > 0 for d in group("damage"))
draws = group("native_draw")
assert all(b["engine_frame"] > a["engine_frame"] for a,b in zip(draws,draws[1:]))
assert draws[-1]["finished"]
photos = group("framebuffer")
assert {"preparation","warning","active","result"} <= {p["label"] for p in photos}
draw_by_frame = {d["engine_frame"]:d for d in draws}
photo_hashes = {}
for p in photos:
    path = root / p["file"]
    data = path.read_bytes()
    assert data.startswith(b"\x89PNG\r\n\x1a\n") and struct.unpack(">II",data[16:24]) == (1280,720)
    # Read actual pixels rather than trusting metadata. Verify non-uniform RGB.
    rgb = subprocess.check_output(["ffmpeg","-v","error","-i",str(path),"-frames:v","1","-f","rawvideo","-pix_fmt","rgb24","-"])
    assert len(rgb) == 1280*720*3 and len(set(rgb)) > 32
    photo_hashes[p["file"]] = hashlib.sha256(data).hexdigest()
    if p["label"] != "preparation":
        d = draw_by_frame[p["engine_frame"]]
        assert d["finished"] if p["label"] == "result" else d["phase"] == p["label"]
assert len(set(photo_hashes.values())) > 3

# Process-frame strict detection is inherited from the legal search.
# In addition require the same two actual changes in consecutively rendered states.
events = report["strict_redirects"]
native_transitions = []
for a,b in zip(draws,draws[1:]):
    if a["phase"] != "warning" or b["phase"] != "active" or b["redirects"] <= a["redirects"]:
        continue
    before = {g["id"]:g for g in a["guards"]}
    heroes_a = {h["id"]:h for h in a["heroes"] if h["alive"]}
    heroes_b = {h["id"]:h for h in b["heroes"] if h["alive"]}
    mark = b["mark_id"]
    for g in b["guards"]:
        old = before.get(g["id"])
        if not old or not old["alive"] or not g["alive"]:
            continue
        previous = old["target_id"]
        if previous and mark and previous != mark and g["target_id"] == mark and previous in heroes_a and previous in heroes_b and mark in heroes_a and mark in heroes_b:
            native_transitions.append({"frame":b["engine_frame"],"guard_id":g["id"],"from":heroes_b[previous]["role"],"to":heroes_b[mark]["role"],"from_hp":heroes_b[previous]["hp"],"to_hp":heroes_b[mark]["hp"]})
if mode == "positive":
    assert len(events) == len(native_transitions) == 2
    assert len({e["frame"] for e in native_transitions}) == 1
    assert all(e["from"] == "mage" and e["to"] == "knight" for e in native_transitions)
    assert {e["guard_id"] for e in events} == {e["guard_id"] for e in native_transitions}
    assert all(any(e["guard_id"] == n["guard_id"] and abs(e["frame"]-n["frame"]) <= 1 for n in native_transitions) for e in events)
    transition_frame = native_transitions[0]["frame"]
    assert any(p["label"] == "active" and p["engine_frame"] == transition_frame for p in photos)
else:
    assert not events and not native_transitions and report["max_redirects"] == 0

media = json.loads(subprocess.check_output(["ffprobe","-v","error","-show_streams","-of","json",str(root/"motion.mp4")]))
video = next(s for s in media["streams"] if s["codec_type"]=="video")
audio = next(s for s in media["streams"] if s["codec_type"]=="audio")
assert (video["width"],video["height"],video["avg_frame_rate"]) == (1280,720,"60/1")
assert int(video["nb_frames"]) >= len(draws)
assert int(audio["channels"]) == 2 and int(audio["sample_rate"]) == 48000
with wave.open(str(root/"mixer.wav"),"rb") as w:
    assert (w.getnchannels(),w.getframerate(),w.getsampwidth()) == (2,48000,2)
    pcm = w.readframes(w.getnframes())
    assert len(pcm) >= len(draws)*800*4 and any(pcm)
result = {"schema":"misdeal-court-redirect132-native-v1","mode":mode,"headless_case_replay":report,"native_config":config,
          "native_summary":summary,"rendered_strict_transitions":native_transitions,
          "photo_sha256":photo_hashes,"video_frames":int(video["nb_frames"]),"fps":"60/1","audio_rate":48000,
          "mixer_sha256":hashlib.sha256((root/"mixer.wav").read_bytes()).hexdigest()}
(root/"native_report.json").write_text(json.dumps(result,indent=2)+"\n")
print(mode,"strict process",len(events),"strict draws",len(native_transitions),"native frames",result["video_frames"])
