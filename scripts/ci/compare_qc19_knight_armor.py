"""QC-19 narrow native A/B, same current revision (no historic pose hashes)."""
import json, math, sys, wave, hashlib
from pathlib import Path
from array import array
from collections import Counter
root = Path(sys.argv[1])
def read(side):
    p = root / side
    rows = [json.loads(x) for x in (p / "events.jsonl").read_text().splitlines()]
    setup = rows[0]
    assert setup["type"] == "setup" and setup["audio_variant"] == side
    assert setup["audio_clock_fps"] == 60 and setup["arena"] == "cursed_armory" and setup["policy"] == "packed"
    summary = json.loads((p / "summary.json").read_text())
    assert rows[-1]["type"] == "summary" and summary["attacks"] > 0 and summary["received"] > 0
    assert summary["live_samples"] > 0
    probe = json.loads((p / "video_probe.json").read_text())
    assert any(x["codec_type"] == "video" and x["width"] == 1280 and x["height"] == 720 and x["r_frame_rate"] == "60/1" for x in probe["streams"])
    assert any(x["codec_type"] == "audio" for x in probe["streams"])
    with wave.open(str(p / "mixer.wav"), "rb") as w:
        assert (w.getnchannels(),w.getframerate(),w.getsampwidth()) == (2,48000,2)
        frames=w.getnframes()
        payload=w.readframes(frames)
    samples=array("h",payload)
    if sys.byteorder!="little": samples.byteswap()
    assert len(samples)==frames*2 and frames/48000 >= summary["ticks"]/60-0.15
    peak=max(abs(x) for x in samples)
    assert 0<peak<32767 and not any(x in (-32768,32767) for x in samples)
    cues=[r for r in rows if r["type"]=="cue"]
    assert len(cues)==summary["audio_cues"]>0
    assert all(r["disposition"] in ("played","throttled","no_voice") for r in cues)
    assert any(r["disposition"]=="played" for r in cues)
    return rows,cues,{"frames":frames,"peak_dbfs":20*math.log10(peak/32768),"pcm_sha256":hashlib.sha256(payload).hexdigest(),"clipped_samples":0}
a,ac,ap=read("A"); b,bc,bp=read("B")
assert (root/"A/revision.txt").read_bytes()==(root/"B/revision.txt").read_bytes()
def norm(r,ignore=()):
    return {k:v for k,v in r.items() if k not in ("engine_frame",*ignore)}
# All same-revision original non-mixer rows, including actual poses, frames,
# actor requests, combat events, placement, and terminal outcome, must match.
an=[norm(r,("audio_variant",)) for r in a if r["type"]!="cue"]
bn=[norm(r,("audio_variant",)) for r in b if r["type"]!="cue"]
assert an==bn, "non-mixer rows changed"
assert [norm(r,("disposition","voice","displaced_priority")) for r in ac]==[norm(r,("disposition","voice","displaced_priority")) for r in bc], "cue requests changed"
changes=[(x,y) for x,y in zip(ac,bc) if x["disposition"]!=y["disposition"]]
assert ap["frames"]==bp["frames"]
result={"non_mixer_rows":len(an),"matching_cue_requests":len(ac),"changed_dispositions":[{"A":norm(x),"B":norm(y)} for x,y in changes],"A":ap,"B":bp,"subjective_approval":False}
(root/"comparison.json").write_text(json.dumps(result,indent=2))
assert changes,"no positive coverage; retain original"
assert all(x["family"]=="hit_armor" and x["role"]=="knight" and x["disposition"]=="throttled" and y["disposition"]=="played" for x,y in changes),"unexpected disposition changes"
assert ap["pcm_sha256"]!=bp["pcm_sha256"],"no audible payload change"
print("QC19_KNIGHT_ARMOR_PASS",json.dumps(result))
