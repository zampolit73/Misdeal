"""Verify actual hound cue routing without claiming unrelated PCM equality."""
import array
import collections
import hashlib
import json
import math
import pathlib
import sys
import wave

a,b=map(pathlib.Path,sys.argv[1:3])
def rows(path):
    ids={}
    def visit(v):
        if isinstance(v,dict):
            return {k:ids.setdefault(x,len(ids)+1) if k=="id" and type(x) is int else visit(x) for k,x in v.items()}
        if isinstance(v,list):
            return [visit(x) for x in v]
        return v
    return [visit(json.loads(line)) for line in (path/"events.jsonl").read_text().splitlines()]
ra,rb=rows(a),rows(b)
original=lambda r:[x for x in r if x["type"]!="cue"]
assert original(ra)==original(rb), "Gameplay, actor requests or encounter controller changed"
assert any(x["type"]=="kennels_special" for x in ra)
def cues(rs):
    result=[]
    pending=None
    for r in rs:
        if r["type"]=="actor_cue":
            pending=r
        elif r["type"]=="cue":
            actor=None
            if pending is not None and pending["engine_frame"]==r["engine_frame"] and pending["event"]==r["event"] and pending["actor"]["role"]==r["role"]:
                actor=pending
            pending=None
            result.append((r,actor))
    return result
ca,cb=cues(ra),cues(rb)
assert len(ca)==len(cb)
mapped=0
played=0
dispositions=collections.Counter()
for (x,ax),(y,ay) in zip(ca,cb):
    assert ax==ay
    assert {k:v for k,v in x.items() if k not in ("family","disposition","voice","displaced_priority")}=={k:v for k,v in y.items() if k not in ("family","disposition","voice","displaced_priority")}
    actual_hound=ax is not None and ax["audio_profile"]=="kennels_hound" and x["family"]=="enemy_attack"
    assert y["family"]==("hound_attack" if actual_hound else x["family"])
    assert x["disposition"] not in ("missing_stream","unknown") and y["disposition"] not in ("missing_stream","unknown")
    if actual_hound:
        mapped+=1
        played+=y["disposition"]=="played"
    if x["disposition"]!=y["disposition"]:
        dispositions[f'{x["family"]}:{x["disposition"]}->{y["disposition"]}']+=1
assert mapped and played, "No real hound vocal coverage"
def pcm(path):
    with wave.open(str(path/"mixer.wav"),"rb") as w:
        fmt=(w.getnchannels(),w.getsampwidth(),w.getframerate(),w.getnframes())
        raw=w.readframes(w.getnframes())
    assert fmt[:3]==(2,2,48000)
    x=array.array("h",raw)
    if sys.byteorder!="little": x.byteswap()
    peak=max(map(abs,x))
    assert 0<peak<32767
    return fmt,raw,{"peak_dbfs":20*math.log10(peak/32768),"rms_dbfs":20*math.log10(math.sqrt(sum(v*v for v in x)/len(x))/32768),"sha256":hashlib.sha256(raw).hexdigest()}
fa,pa,ma=pcm(a)
fb,pb,mb=pcm(b)
assert fa==fb and pa!=pb
report={"exact_non_mixer_rows":len(original(ra)),"matching_mixer_requests":len(ca),"hound_requests_mapped":mapped,"hound_vocals_played":played,"disposition_changes":dict(dispositions),"pcm_frames":fa[3],"A":ma,"B":mb,"limits":"Technical cue routing only. Native audio listening and asset registry approval still required."}
print(json.dumps(report,indent=2))
(a.parent/"hound_vocal_comparison.json").write_text(json.dumps(report,indent=2)+"\n")
