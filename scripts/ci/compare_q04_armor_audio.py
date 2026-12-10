"""Q04d: compare actual audio requests and require only the intended impact to recover."""
import json, sys
from pathlib import Path
root = Path(sys.argv[1])
def load(side):
    p = root/side
    rows = [json.loads(s) for s in (p/"events.jsonl").read_text().splitlines()]
    report = json.loads((p/"audio_report.json").read_text())
    assert rows[0]["audio_variant"] == side
    return rows,report
a,ar=load("A")
b,br=load("B")
def norm(rows, kind, ignore=()):
    return [{k:v for k,v in r.items() if k not in ("engine_frame",*ignore)} for r in rows if r["type"]==kind]
for kind in ("frame","actor_cue"):
    assert norm(a,kind)==norm(b,kind), f"{kind} changed"
assert [r for r in a if "seq" in r] == [r for r in b if "seq" in r] or [{k:v for k,v in r.items() if k!="engine_frame"} for r in a if "seq" in r] == [{k:v for k,v in r.items() if k!="engine_frame"} for r in b if "seq" in r], "gameplay changed"
assert ar["exact_q03_events_sha256"] == br["exact_q03_events_sha256"]
assert ar["pcm"]["clipped_samples"] == br["pcm"]["clipped_samples"] == 0
assert ar["pcm"]["frames"] == br["pcm"]["frames"]
assert norm(a,"cue",("disposition","voice","displaced_priority"))==norm(b,"cue",("disposition","voice","displaced_priority")), "cue requests changed"
ac,bc=norm(a,"cue"),norm(b,"cue")
changes=[(x,y) for x,y in zip(ac,bc) if x["disposition"]!=y["disposition"]]
assert len(changes)==1, f"unexpected changes: {changes}"
x,y=changes[0]
assert (x["tick"],x["family"],x["disposition"],y["disposition"])==(423,"hit_armor","throttled","played")
report={"exact_gameplay_and_frames":True,"exact_cue_requests":True,"recovered":y,"A":ar["dispositions"],"B":br["dispositions"],"A_pcm":ar["pcm"],"B_pcm":br["pcm"],"subjective_approval":False}
(root/"comparison.json").write_text(json.dumps(report,indent=2))
print("Q04_ARMOR_AUDIO_COMPARISON",json.dumps(report))
