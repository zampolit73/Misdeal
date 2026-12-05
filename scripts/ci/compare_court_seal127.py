"""Gate the isolated compact Court seal against independent native 12.6 recordings."""
import hashlib
import json
import math
import sys
from pathlib import Path
from verify_enemy103_live import fingerprint

EXPECTED = {'court_all_hunt_delay7': {'drawn_frames': 312,
                           'frames': 872,
                           'full_trace_sha256': '4754ba55b79a9f5d5dc2f52c0e25ca3b711387c250002598d64921a4e4224260',
                           'gameplay_sha256': '561bb46cacf7826da37f52bc4e986c8ce3fc5698b349b77eabaf3c94264e8c5e'},
 'court_all_hunt_delay8': {'drawn_frames': 322,
                           'frames': 884,
                           'full_trace_sha256': 'd9d399b12bba5d9e907bb95a55c9e5a31dfbfaefd1be5136e01b846a43239ed2',
                           'gameplay_sha256': 'ac29448f0a0f67f3c76cc90187a913b2ac43e33db1846a46e4d644b8fd0aae9f'},
 'court_mage_overtake_ranger': {'drawn_frames': 235,
                                'frames': 950,
                                'full_trace_sha256': '765c7c999a9a370b3ddf93e4fcdd34de7f0ca327af7c5b8e9322d0fa0b5ca495',
                                'gameplay_sha256': '0486304a00c3d1b8ed1bef21a045d5dac69dbfbafab493a13245802d7093511d'},
 'court_staggered_hunt': {'drawn_frames': 351,
                          'frames': 1195,
                          'full_trace_sha256': '3b99a18f6e0db82b4f593350bd2be2265bea47d5e580f222d3bd24a6091a589a',
                          'gameplay_sha256': 'ef7ff6ef5745aa07b33f51877b3fae4f13c5244ed308720e0e6aec299d6b2508'}}

def digest(v):
    return hashlib.sha256(json.dumps(v, sort_keys=True, separators=(",", ":")).encode()).hexdigest()

def full_trace(rows):
    ids = {}
    def identity(v):
        return ids.setdefault(v, len(ids)+1) if v else 0
    def normalize(v):
        if isinstance(v,list):
            return [normalize(x) for x in v]
        if not isinstance(v,dict):
            return v
        return {k: identity(x) if k in ("id","target_id","rush_target_id","marked_id")
                else [identity(i) for i in x] if k == "affected_ids" else normalize(x)
                for k,x in v.items()}
    return [normalize(r) for r in rows if r["type"] not in ("cue","court_seal_proof")]

def intersects(rect, center, r):
    x,y,w,h=rect
    a,b=center
    # Conservative outer bounding square, including the opaque backplate.
    return x < a+r and x+w > a-r and y < b+r and y+h > b-r

def evidence(rows, candidate):
    states = {r["engine_frame"]:r for r in rows if r["type"]=="special" and r["kind"]=="court"}
    details = {r["engine_frame"]:r for r in rows if r["type"]=="special_detail" and r["kind"]=="court"}
    actors = {(r["engine_frame"],r["id"]):r for r in rows if r["type"]=="special_actor"}
    proof = [r for r in rows if r["type"]=="court_seal_proof"]
    marks = {r["engine_frame"]:r for r in proof}
    assert states and len(marks)==len(proof) and states.keys()==marks.keys()==details.keys()
    frames=0
    phases={"warning":0,"active":0}
    overlaps={"hp":0,"name":0,"float":0}
    overlap_frames=0
    cleanup=[]
    prev_visible=False
    for f,s in states.items():
        d=details[f]
        draw=marks[f]["drawn"]
        owner=d["marked_id"]
        visible=s["running"] and s["phase"] in phases and bool(owner)
        assert bool(draw)==visible,("draw/state mismatch",f,draw,s,d)
        if prev_visible and not visible:
            cleanup.append(f)
        prev_visible=visible
        if not visible:
            continue
        frames+=1
        phases[s["phase"]]+=1
        assert draw["id"]==owner and draw["phase"]==s["phase"]
        a=actors[f,owner]
        assert a["alive"] and a["team"]==0
        center,radius=draw["center"],draw["radius"]
        controls=marks[f]["readouts"]
        if candidate:
            assert draw["style"]=="slot" and radius==8.0
            bar=next(r["bar"] for r in controls if r["kind"]=="hp" and r["id"]==owner)
            expected=[bar[0]+bar[2]+11.0,bar[1]+bar[3]*0.5]
            assert math.dist(center,expected)<0.05,(f,center,expected)
            assert 8.0 <= center[0]-radius and center[0]+radius <= 1272.0
            assert 145.0 <= center[1]-radius and center[1]+radius <= 556.0
        else:
            assert draw["style"]=="original" and abs(radius-20.2)<0.01
            assert math.dist(center,[a["position"][0],a["position"][1]-102])<0.05
        hits=[r for r in controls if intersects(r["rect"],center,radius)]
        overlap_frames+=bool(hits)
        for hit in hits:
            overlaps[hit["kind"]]+=1
        if candidate:
            assert not hits, ("seal overlaps readout",f,draw,hits)
    assert frames and cleanup, "missing real mark/cleanup"
    return {"drawn_frames":frames,"warning_frames":phases["warning"],"active_frames":phases["active"],
            "overlap_frames":overlap_frames,"overlap_rects":overlaps,"cleanup_frames":cleanup}

def compare(a,b,route):
    e=EXPECTED[route]
    trace=full_trace(a)
    assert fingerprint(a)==fingerprint(b)==e["gameplay_sha256"]
    assert trace==full_trace(b) and digest(trace)==e["full_trace_sha256"]
    before,after=evidence(a,False),evidence(b,True)
    for key in ("drawn_frames","warning_frames","active_frames","cleanup_frames"):
        assert before[key]==after[key]
    assert before["drawn_frames"]==e["drawn_frames"]
    return {"route":route,"gameplay_sha256":e["gameplay_sha256"],"full_trace_sha256":e["full_trace_sha256"],
            "original_rows_per_side":len(trace),"baseline":before,"candidate":after}

def main():
    root,route=Path(sys.argv[1]),sys.argv[2]
    dirs=[root/"baseline",root/"candidate"]
    rows=[[json.loads(s) for s in (d/"events.jsonl").read_text().splitlines()] for d in dirs]
    result=compare(*rows,route)
    reports=[json.loads((d/"report.json").read_text()) for d in dirs]
    assert reports[0]["native"]==reports[1]["native"]
    assert int(reports[0]["native"]["frames"])==EXPECTED[route]["frames"]
    pcm=[hashlib.sha256((d/"mixer.wav").read_bytes()).hexdigest() for d in dirs]
    assert pcm[0]==pcm[1],("mixer PCM changed",pcm)
    result.update(native=reports[0]["native"],pcm_sha256=pcm[0])
    (root/"comparison.json").write_text(json.dumps(result,indent=2)+"\n")
    print(json.dumps(result,indent=2))

if __name__=="__main__":
    main()
