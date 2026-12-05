"""Compare late HIT presentation without changing the game state."""
import collections
import hashlib
import json
import math
import pathlib
import sys

TARGETS = {"last_bell_jack":"bone_thrall","bone_warden":"skeleton","sack_under_canvas":"road_cleaver"}

# Stable actor identity by first appearance; instance IDs differ by process.
def normalized(rows):
    ids = {}
    result = []
    def actor(value):
        a = dict(value)
        original = a["id"]
        a["id"] = ids.setdefault(original, len(ids))
        return a
    for r in rows:
        t = r["type"]
        x = {k:r[k] for k in ("type","sample","engine_frame")}
        if t == "pose":
            x.update(actor({k:r[k] for k in ("id","role","team","p","hp","alive","enraged")}))
        elif t in ("attack","damage","received","heal","phase","actor_cue"):
            for field in ("actor","victim"):
                if field in r:
                    x[field] = actor(r[field])
            for field in ("amount","distance","range","event"):
                if field in r:
                    x[field] = r[field]
        elif t == "natural_result":
            x.update(won=r["won"],result_label=r["result_label"])
        elif t == "start_input":
            x["wave"] = r["wave"]
        else:
            continue
        result.append(x)
    return result

def recoil_replays(rows):
    # A new one-shot starts a fresh sequence, even if its name is HIT again.
    # Once a living actor displays WALK or IDLE during a HIT sequence,
    # the old HIT source must not appear again before a genuine reset.
    last = {}
    violations = []
    for p in rows:
        if p["type"] != "pose" or p["team"] != 1 or p["role"] not in TARGETS.values():
            continue
        uid = p["id"]
        prior, started = last.get(uid, (None, False))
        if (not p["alive"] or p["anim"] != "hit"):
            last.pop(uid, None)
            continue
        elapsed = p["state_elapsed"]
        if prior is None or elapsed < prior or elapsed == 0:
            started = False
        if p["displayed_anim"] in ("walk", "idle"):
            started = True
        elif started and p["displayed_anim"] == "hit":
            violations.append({"role":p["role"], "frame":p["engine_frame"], "elapsed":elapsed})
        last[uid] = (elapsed, started)
    return violations


def self_test():
    a = {"id":100,"role":"crypt_guard","team":1,"p":[10,20],"hp":42,"alive":True,"enraged":False}
    row = {"type":"pose","sample":1,"engine_frame":2,**a}
    changed = {**row,"id":999,"displayed_cel":3}
    assert normalized([row]) == normalized([changed])
    assert normalized([row]) != normalized([{**changed,"hp":41}])
    assert normalized([row]) != normalized([{**changed,"p":[10,21]}])
    h = {"type":"heal","sample":2,"engine_frame":3,"actor":{**a},"victim":{**a},"amount":2}
    assert normalized([row,h]) != normalized([row,{**h,"amount":3}])
    def pose(elapsed, display):
        return {"type":"pose", **a, "role":"bone_thrall", "anim":"hit", "state_elapsed":elapsed,
                "displayed_anim":display, "engine_frame":int(elapsed*60)}
    assert not recoil_replays([pose(.18,"hit"),pose(.2,"walk"),pose(.266,"walk")])
    assert recoil_replays([pose(.18,"hit"),pose(.2,"walk"),pose(.266,"hit")])
    assert not recoil_replays([pose(.2,"walk"),pose(0,"hit"),pose(.05,"hit")])
    assert not recoil_replays([pose(.2,"walk"),pose(.22,"idle"),pose(.25,"walk")])
    print("HIT_RECOVERY_COMPARE_SELF_TEST_PASS 8 cases")


def inspect_rows(rows,role):
    return [p for p in rows if p["type"]=="pose" and p["role"]==role and p["team"]==1]

def summarize(rows,role):
    poses=inspect_rows(rows,role)
    moving_hit=[p for p in poses if p["alive"] and p["combat_started"] and p["visible"] and p["anim"]=="hit"
                and math.hypot(p["dx"],p["dy"])>0.65]
    return {
        "moving_hit_samples":len(moving_hit),
        "moving_hit_distance":sum(math.hypot(p["dx"],p["dy"]) for p in moving_hit),
        "displayed_hit_samples":sum(p["displayed_anim"]=="hit" for p in moving_hit),
        "displayed_walk_samples":sum(p["displayed_anim"]=="walk" for p in moving_hit),
        "hit_cels":sorted(set(p["displayed_cel"] for p in poses if p["displayed_anim"]=="hit")),
        "death_cels":sorted(set(p["displayed_cel"] for p in poses if p["displayed_anim"]=="death")),
    }

def main():
    if sys.argv[1]=="--self-test":
        self_test()
        return
    root=pathlib.Path(sys.argv[1])
    route=sys.argv[2]
    role=TARGETS[route]
    dirs=[root/v for v in ("enemy96_hit_baseline","enemy96_hit_candidate")]
    rows=[[json.loads(l) for l in (d/"events.jsonl").read_text().splitlines()] for d in dirs]
    reports=[json.loads((d/"report.json").read_text()) for d in dirs]
    traces=[normalized(r) for r in rows]
    summary=[summarize(r,role) for r in rows]
    issues=[]
    if traces[0]!=traces[1]:
        issues.append("ordered gameplay/cue trace changed")
    if reports[0]["native"]["frames"]!=reports[1]["native"]["frames"]:
        issues.append("native frame count changed")
    if reports[0]["attack_contact_poses"]!=reports[1]["attack_contact_poses"]:
        issues.append("attack contact sequence changed")
    if any(r["unknown_or_missing_cues"] or r["reverse_walk_samples"] for r in reports):
        issues.append("unknown/missing cue or reversed original walk")
    if summary[0]["hit_cels"]!=summary[1]["hit_cels"] or summary[0]["death_cels"]!=summary[1]["death_cels"]:
        issues.append("original HIT/DEATH cel coverage lost")
    replays=recoil_replays(rows[1])
    if replays:
        issues.append("old HIT replay after recovery: "+str(replays))
    if summary[1]["displayed_walk_samples"]<=summary[0]["displayed_walk_samples"]:
        issues.append("no actual forward late-HIT recovery observed")
    # Only intended roles and late HIT texture selection may change.
    a=[p for p in rows[0] if p["type"]=="pose"]
    b=[p for p in rows[1] if p["type"]=="pose"]
    changed=[]
    if len(a)!=len(b):
        issues.append("pose count changed")
    else:
        for x,y in zip(a,b):
            if (x["displayed_anim"],x["displayed_cel"])==(y["displayed_anim"],y["displayed_cel"]):
                continue
            changed.append({"role":y["role"],"frame":y["engine_frame"],"state":y["anim"],
                            "from":[x["displayed_anim"],x["displayed_cel"]],"to":[y["displayed_anim"],y["displayed_cel"]]})
            if y["team"]!=1 or y["role"] not in TARGETS.values() or y["anim"]!="hit" or y["state_elapsed"]<0.1849:
                issues.append("unexpected visual change "+str(changed[-1]))
            if any(x[k]!=y[k] for k in ("anim","state_elapsed","facing_left","art_scale","root_scale","art_rotation","sole_error","alpha")):
                issues.append("simulation animation clock/facing/transform changed "+str(changed[-1]))
            if y["displayed_anim"]=="walk" and (abs(y["dx"])<=0.65 or abs(y["dx"])<=abs(y["dy"])*0.55 or y["facing_left"]!=(y["dx"]<0)):
                issues.append("late recovery step not forward "+str(changed[-1]))
    wavs=[hashlib.sha256((d/"mixer.wav").read_bytes()).hexdigest() for d in dirs]
    result={"route":route,"role":role,"revision":reports[0]["revision"],
            "gameplay_equal":traces[0]==traces[1],"gameplay_rows":[len(t) for t in traces],
            "pcm_equal":wavs[0]==wavs[1],"baseline":summary[0],"candidate":summary[1],
            "changed_poses":changed,"recoil_replays":replays,"issues":issues,
            "limits":"Display-only late-HIT experiment, not measured painted foot contact or human motion acceptance. No locomotion or HIT mechanics changed."}
    (root/"comparison.json").write_text(json.dumps(result,indent=2)+"\n")
    print(json.dumps(result,indent=2))
    assert not issues,issues

if __name__=="__main__":
    main()
