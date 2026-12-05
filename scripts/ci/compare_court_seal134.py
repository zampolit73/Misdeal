"""Paired native baseline/compact 12.7 seal on proven strict 13.2 fixtures."""
import hashlib
import json
import math
import sys
from pathlib import Path


def digest(v):
    return hashlib.sha256(json.dumps(v,sort_keys=True,separators=(",",":")).encode()).hexdigest()


def normalized(rows, exclude=()):
    ids={}
    def ident(v):
        return ids.setdefault(v,len(ids)+1) if v else 0
    def norm(v):
        if isinstance(v,list):return [norm(x) for x in v]
        if not isinstance(v,dict):return v
        return {k:ident(x) if k in ("id","target_id","mark_id","guard_id","old_target_id") else norm(x) for k,x in v.items()}
    return [norm(r) for r in rows if r["type"] not in exclude]


def intersects(rect, center, r):
    x,y,w,h=rect
    a,b=center
    return x<a+r and x+w>a-r and y<b+r and y+h>b-r


def proof(rows, candidate):
    states={r["engine_frame"]:r for r in rows if r["type"]=="native_draw"}
    proofs=[r for r in rows if r["type"]=="court_seal_proof"]
    marks={r["engine_frame"]:r for r in proofs}
    assert states and len(marks)==len(proofs) and states.keys()==marks.keys()
    frames=0; phases={"warning":0,"active":0}; overlaps={"hp":0,"name":0,"float":0}
    overlap_frames=0; cleanup=[]; previous_visible=False
    for frame,s in states.items():
        record=marks[frame]; draw=record["drawn"]; owner=s["mark_id"]
        visible=s["running"] and s["phase"] in phases and bool(owner)
        assert bool(draw)==visible,(frame,s,draw)
        if previous_visible and not visible:cleanup.append(frame)
        previous_visible=visible
        if not visible:continue
        frames+=1; phases[s["phase"]]+=1
        assert draw["id"]==owner and draw["phase"]==s["phase"]
        actor=next(h for h in s["heroes"] if h["id"]==owner and h["alive"])
        center,r=draw["center"],draw["radius"]
        if candidate:
            assert draw["style"]=="slot" and r==8.0
            bar=next(x["bar"] for x in record["readouts"] if x["kind"]=="hp" and x["id"]==owner)
            expected=[bar[0]+bar[2]+11.0,bar[1]+bar[3]*.5]
            assert math.dist(center,expected)<.05,(frame,center,expected)
            assert 8<=center[0]-r and center[0]+r<=1272 and 145<=center[1]-r and center[1]+r<=556
        else:
            assert draw["style"]=="original" and abs(r-20.2)<.01
            assert math.dist(center,[actor["position"][0],actor["position"][1]-102])<.05
        hits=[x for x in record["readouts"] if intersects(x["rect"],center,r)]
        overlap_frames+=bool(hits)
        for h in hits: overlaps[h["kind"]]+=1
        if candidate: assert not hits, (frame,draw,hits)
    assert frames and cleanup
    return {"draw_frames":frames,"phases":phases,"overlap_frames":overlap_frames,"overlap_rects":overlaps,"cleanup_frames":cleanup}


def compare(root, case):
    dirs=[root/"baseline",root/"candidate"]
    captures=[[json.loads(l) for l in (d/"events.jsonl").read_text().splitlines()] for d in dirs]
    a,b=captures
    norm=[normalized(rows,("court_seal_proof",)) for rows in captures]
    assert norm[0]==norm[1],"non-VFX native trace/cue/pose mismatch"
    evidence=[proof(a,False),proof(b,True)]
    for k in ("draw_frames","phases","cleanup_frames"):assert evidence[0][k]==evidence[1][k]
    assert evidence[0]["overlap_frames"]>0 and not evidence[1]["overlap_frames"]
    reports=[json.loads((d/"native_report.json").read_text()) for d in dirs]
    expected=627 if case=="positive" else 687
    assert reports[0]["video_frames"]==reports[1]["video_frames"]==expected
    assert all(len(r["rendered_strict_transitions"])==(2 if case=="positive" else 0) for r in reports)
    for k in ("native_summary","fps","audio_rate"): assert reports[0][k]==reports[1][k]
    pcm=[hashlib.sha256((d/"mixer.wav").read_bytes()).hexdigest() for d in dirs]
    assert pcm[0]==pcm[1],"fixed stereo mixer differs"
    output={"schema":"misdeal-court-seal134-native-v1","case":case,
            "native_frames_per_side":expected,"original_rows_per_side":len(norm[0]),
            "pose_rows_per_side":sum(r["type"]=="pose134" for r in a),
            "cue_rows_per_side":sum(r["type"]=="cue" for r in a),
            "strict_rendered_transitions":len(reports[0]["rendered_strict_transitions"]),
            "normalized_nonvfx_sha256":digest(norm[0]),"pcm_sha256":pcm[0],
            "baseline":evidence[0],"candidate":evidence[1]}
    (root/"comparison.json").write_text(json.dumps(output,indent=2)+"\n")
    print(json.dumps(output,indent=2))


if __name__=="__main__":compare(Path(sys.argv[1]),sys.argv[2])
