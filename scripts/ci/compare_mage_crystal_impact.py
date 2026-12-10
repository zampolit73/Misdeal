"""QC-19: paired mage primary impact graphics; no combat or audio changes."""
import hashlib
import json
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
    return [visit(json.loads(l)) for l in (path/"events.jsonl").read_text().splitlines()]
ra,rb=rows(a),rows(b)
assert len(ra)==len(rb)
samples=[]
for x,y in zip(ra,rb):
    if x["type"]=="mage_impact_visual":
        assert y["type"]==x["type"]
        assert x["enabled"] is False and y["enabled"] is True
        assert {k:v for k,v in x.items() if k!="enabled"}=={k:v for k,v in y.items() if k!="enabled"}
        samples.append(y)
        for m in y["primary"]+y["splash"]:
            assert abs(m["lifetime"]-.24)<1e-6
            assert 0<=m["age"]<m["lifetime"]
    else:
        assert x==y,(x,y)
assert samples and any(x["primary"] for x in samples)
assert samples[-1]["finished"] and not samples[-1]["primary"] and not samples[-1]["splash"]
def pcm(path):
    with wave.open(str(path/"mixer.wav"),"rb") as w:
        return (w.getnchannels(),w.getsampwidth(),w.getframerate(),w.getnframes(),w.readframes(w.getnframes()))
pa,pb=pcm(a),pcm(b)
assert pa==pb
report={"matched_original_rows":len(ra)-len(samples),"visual_samples":len(samples),"primary_active_samples":sum(bool(x["primary"]) for x in samples),"secondary_active_samples":sum(bool(x["splash"]) for x in samples),"exact_marks_and_lifetimes":True,"terminal_cleanup":True,"exact_pcm_samples":True,"pcm_sha256":hashlib.sha256(pa[-1]).hexdigest(),"limits":"Actual mark telemetry and audio; visual gain requires reviewing native video."}
print(json.dumps(report,indent=2))
(a.parent/"mage_impact_comparison.json").write_text(json.dumps(report,indent=2)+"\n")
