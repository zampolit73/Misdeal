"""Compare natural enemy97 pairs. Coverage gaps are not successful repairs."""
import collections
import hashlib
import json
import pathlib
import sys

TARGETS = {"lab_solo":{"unstable_homunculus":3}}
SPECIAL = {"lab_solo":("laboratory",("warnings","pulses","spills"))}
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
        elif t == "special":
            x.update({k:v for k,v in r.items() if k not in ("route",)})
        else:
            continue
        result.append(x)
    return result

def self_test():
    a = {"id":100,"role":"crypt_guard","team":1,"p":[10,20],"hp":42,"alive":True,"enraged":False}
    row = {"type":"pose","sample":1,"engine_frame":2,**a}
    changed = {**row,"id":999,"displayed_cel":3}
    assert normalized([row]) == normalized([changed])
    assert normalized([row]) != normalized([{**changed,"hp":41}])
    assert normalized([row]) != normalized([{**changed,"p":[10,21]}])
    h = {"type":"heal","sample":2,"engine_frame":3,"actor":{**a},"victim":{**a},"amount":2}
    assert normalized([row,h]) != normalized([row,{**h,"amount":3}])
    special = {"type":"special","sample":2,"engine_frame":3,"kind":"whistle","warnings":1,"rushes":0}
    assert normalized([row,special]) != normalized([row,{**special,"rushes":1}])
    print("ENEMY99_COMPARE_SELF_TEST_PASS 5 cases")

def summarize(rows, role):
    poses = [r for r in rows if r["type"] == "pose" and r["role"] == role and r["team"] == 1]
    by_frame = {(p["id"],p["engine_frame"]):p for p in poses}
    attack = [r for r in rows if r["type"] == "attack" and r["actor"]["role"] == role and r["actor"]["team"] == 1]
    heal = [r for r in rows if r["type"] == "heal" and r["actor"]["role"] == role and r["actor"]["team"] == 1]
    samples = []
    for r in attack:
        p = by_frame.get((r["actor"]["id"],r["engine_frame"]))
        samples.append({"frame":r["engine_frame"],"id":r["actor"]["id"],
                        "displayed_anim":p["displayed_anim"] if p else None,
                        "displayed_cel":p["displayed_cel"] if p else None,
                        "state":p["anim"] if p else None})
    states = {}
    for state in ("idle","walk","attack","hit","death"):
        frames = [p for p in poses if p["displayed_anim"] == state and p["visible"]]
        states[state] = {"samples":len(frames),"source_cels":sorted(set(p["displayed_cel"] for p in frames))}
    walking = [p for p in poses if p["alive"] and p["visible"] and p["displayed_anim"] == "walk"
               and abs(p["dx"]) > 0.65 and abs(p["dx"]) > abs(p["dy"])*0.55]
    return {"actors":len({p["id"] for p in poses}),"polished":all(p["polished"] for p in poses),
            "attack_samples":samples,"heal_events":[{"frame":h["engine_frame"],"amount":h["amount"]} for h in heal],
            "states":states,"meaningful_walk_samples":len(walking),
            "reverse_walk_samples":sum(p["facing_left"] != (p["dx"] < 0) for p in walking)}

def main():
    if sys.argv[1] == "--self-test":
        self_test()
        return
    root = pathlib.Path(sys.argv[1])
    route = sys.argv[2]
    variants = ("enemy97_baseline","enemy97_candidate")
    dirs = [root/v for v in variants]
    rows = [[json.loads(l) for l in (d/"events.jsonl").read_text().splitlines()] for d in dirs]
    traces = [normalized(r) for r in rows]
    reports = [json.loads((d/"report.json").read_text()) for d in dirs]
    assert all(r["route"] == route for r in reports)
    assert len({r["revision"] for r in reports}) == 1
    roles = {}
    issues = []
    for role,contact in TARGETS[route].items():
        b,c = (summarize(r,role) for r in rows)
        roles[role] = {"baseline":b,"candidate":c}
        expected_frames = [300,384,430]
        if [p["frame"] for p in b["attack_samples"]] != expected_frames or [p["frame"] for p in c["attack_samples"]] != expected_frames:
            issues.append(role+": natural contact coverage changed")
        if not all(p["displayed_anim"]=="attack" and p["displayed_cel"]==0 for p in b["attack_samples"]):
            issues.append(role+": baseline source contact changed")
        for state,num in (("idle",4),("walk",6),("hit",3),("death",6)):
            if b["states"][state]["source_cels"] != list(range(num)) or c["states"][state]["source_cels"] != list(range(num)):
                issues.append(role+": original "+state+" cel coverage lost")
        if not b["actors"] or not c["actors"] or not b["polished"] or not c["polished"]:
            issues.append(role+": exact polished source not exercised")
        # No observed strike is a coverage gap, not a timing pass.
        if not c["attack_samples"]:
            issues.append(role+": no natural attack; retain as unverified")
        else:
            for p in c["attack_samples"]:
                if p["displayed_anim"] != "attack" or p["displayed_cel"] != contact:
                    issues.append(role+": contact not visible at frame "+str(p["frame"])+"; inspect actual interruption/order")
    special_coverage = {}
    if route in SPECIAL:
        kind, fields = SPECIAL[route]
        for variant, records in zip(variants,rows):
            observed = [r for r in records if r["type"] == "special" and r["kind"] == kind]
            if not observed:
                issues.append("missing actual special controller "+kind)
                continue
            special_coverage[variant] = {k:max(r[k] for r in observed) for k in fields}
    for value in special_coverage.values():
        if value != {"warnings":2,"pulses":6,"spills":2}:
            issues.append("actual laboratory coverage changed")
    # Only the target's authored strike presentation may change.
    a,b = ([p for p in records if p["type"]=="pose"] for records in rows)
    if len(a)!=len(b):
        issues.append("pose record count changed")
    else:
        for x,y in zip(a,b):
            if x["role"]!="unstable_homunculus" and any(x[k]!=y[k] for k in ("anim","displayed_anim","displayed_cel","state_elapsed","facing_left","art_scale","root_scale","art_rotation","sole_error","alpha")):
                issues.append("unrelated presentation changed at "+str(y["engine_frame"]))
            if x["role"]=="unstable_homunculus":
                if any(x[k]!=y[k] for k in ("anim","state_elapsed","art_scale","root_scale","art_rotation","sole_error","alpha")):
                    issues.append("target clock/transform changed at "+str(y["engine_frame"]))
                if (x["anim"]=="hit" or x["anim"]=="death") and (x["displayed_anim"],x["displayed_cel"])!=(y["displayed_anim"],y["displayed_cel"]):
                    issues.append("target HIT/DEATH interruption changed at "+str(y["engine_frame"]))
    # Zero counts are explicit coverage gaps, not proof of ability animation.
    same = traces[0] == traces[1]
    if not same:
        issues.append("ordered gameplay/actual healing/cue requests changed")
    if reports[0]["native"]["frames"] != reports[1]["native"]["frames"]:
        issues.append("native frame counts differ")
    if any(r["unknown_or_missing_cues"] or r["reverse_walk_samples"] for r in reports):
        issues.append("missing/unknown cue or reversed walk")
    wavs = [hashlib.sha256((d/"mixer.wav").read_bytes()).hexdigest() for d in dirs]
    result = {"route":route,"revision":reports[0]["revision"],"gameplay_equal":same,
              "gameplay_rows":[len(t) for t in traces],"pcm_equal":wavs[0]==wavs[1],
              "roles":roles,"special_coverage":special_coverage,"issues":issues,
              "limits":"Native paired source-pose coverage, not literal painted foot/weapon contact, complete lifecycle, or human acceptance. Heal rows observe actual positive healing only. PCM wall-time limiter may vary."}
    (root/"comparison.json").write_text(json.dumps(result,indent=2)+"\n")
    print(json.dumps(result,indent=2))
    assert not issues, issues

if __name__ == "__main__":
    main()
