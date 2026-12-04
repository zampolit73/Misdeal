"""Verify actual native F5 movie and PCM metadata. Not a human playtest."""
import array
import json
import math
import pathlib
import subprocess
import sys
import wave

out = pathlib.Path(sys.argv[1])
def probe(path):
    data = json.loads(subprocess.check_output(
        ["ffprobe", "-v", "error", "-show_streams", "-show_format", "-of", "json", str(path)]))
    video = [s for s in data["streams"] if s["codec_type"] == "video"]
    audio = [s for s in data["streams"] if s["codec_type"] == "audio"]
    assert len(video) == len(audio) == 1, path
    v, a = video[0], audio[0]
    assert (v["width"], v["height"]) == (1280, 720), path
    assert v["avg_frame_rate"] == "30/1", path
    assert int(a["channels"]) == 2 and int(a["sample_rate"]) == 48000, path
    frames = int(v["nb_frames"])
    assert frames > 0, path
    return {"frames": frames, "fps": 30, "size": [1280, 720],
            "channels": 2, "audio_rate": 48000,
            "seconds": float(data["format"]["duration"])}

native = probe(out / "native.avi")
encoded = probe(out / "campaign.mp4")
assert native["frames"] == encoded["frames"], (native, encoded)
assert abs(native["seconds"] - encoded["seconds"]) < 0.15
peak = n = sum_sq = clipped = 0
with wave.open(str(out / "mixer.wav"), "rb") as f:
    assert (f.getnchannels(), f.getsampwidth(), f.getframerate()) == (2, 2, 48000)
    seconds = f.getnframes()/f.getframerate()
    assert abs(seconds - native["frames"]/30) < 0.15
    while True:
        data = f.readframes(32768)
        if not data:
            break
        samples = array.array("h", data)
        if sys.byteorder != "little":
            samples.byteswap()
        peak = max(peak, max(map(abs, samples)))
        n += len(samples)
        sum_sq += sum(x*x for x in samples)
        clipped += sum(x in (-32768, 32767) for x in samples)
assert n and peak > 0, "silent native mixer"
report = {"revision": (out/"revision.txt").read_text().strip(),
          "native": native, "encoded": encoded, "pcm_seconds": seconds,
          "pcm_peak_dbfs": 20*math.log10(peak/32768),
          "pcm_rms_dbfs": 10*math.log10(sum_sq/n/(32768**2)),
          "pcm_full_scale_samples": clipped,
          "limitations": "Actual fixed-rate engine movie, not measured realtime FPS, independent listening, or full native playthrough. PCM peak/RMS are not LUFS or true peak."}
(out/"movie_report.json").write_text(json.dumps(report,indent=2)+"\n")
print("CAMPAIGN_MOVIE_PASS", json.dumps(report))
# Do not silently accept a clipped recording. Keep the full report/artifact.
assert clipped == 0, "full scale PCM samples; inspect mixer evidence"
