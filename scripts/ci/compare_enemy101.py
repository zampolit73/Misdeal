"""Strict natural Act I enemy 10.1 pair: preserve the exact fight and isolate presentation."""
import collections
import hashlib
import json
import pathlib
import sys

# Role -> (contact cel, exact baseline engine frames)
TARGETS = {
    "crossing_solo": {"drowned_ferryman":(3,[498,602]), "drowned_hand":(3,[300,390])},
    "lantern_solo": {"extinguished_guide":(2,[523]), "lantern_bearer":(3,[321]),
                    "road_sentinel":(3,[306,427]), "oil_acolyte":(2,[368]), "lantern_archer":(3,[453,568])},
    "court_solo": {"mute_magistrate":(4,[449]), "ash_scrivener":(4,[471,607]), "bone_bailiff":(3,[291,322,436])},
}
SPECIAL = {
    "crossing_solo": ("crossing",{"warnings":1,"surges":1,"units_pushed":0,"slow_resets":0}),
    "lantern_solo": ("lantern",{"buffed_enemy_count":3}),
    "court_solo": ("court",{"warnings":2,"verdicts":2,"interrupted":0,"bailiff_redirects":0}),
}
FRAMES = {"crossing_solo":803,"lantern_solo":1036,"court_solo":949}
RECOVERY = {'drowned_ferryman': [3, 4, 5], 'drowned_hand': [3, 4, 5], 'extinguished_guide': [2, 3, 4], 'lantern_bearer': [3, 4, 5], 'road_sentinel': [3, 4, 5], 'oil_acolyte': [2, 5], 'lantern_archer': [3, 4, 5], 'mute_magistrate': [4, 5], 'ash_scrivener': [4, 5], 'bone_bailiff': [3, 5]}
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
    print("ENEMY97_COMPARE_SELF_TEST_PASS 5 cases")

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
    variants = ("enemy97_enemy101_baseline","enemy97_enemy101_candidate")
    dirs = [root/v for v in variants]
    rows = [[json.loads(l) for l in (d/"events.jsonl").read_text().splitlines()] for d in dirs]
    traces = [normalized(r) for r in rows]
    reports = [json.loads((d/"report.json").read_text()) for d in dirs]
    assert all(r["route"] == route for r in reports)
    assert len({r["revision"] for r in reports}) == 1
    roles = {}
    issues = []
    for role,(contact,expected_frames) in TARGETS[route].items():
        b,c = (summarize(r,role) for r in rows)
        roles[role] = {"baseline":b,"candidate":c}
        if not b["actors"] or not c["actors"] or not b["polished"] or not c["polished"]:
            issues.append(role+": exact polished source not exercised")
        # No observed strike is a coverage gap, not a timing pass.
        if not c["attack_samples"]:
            issues.append(role+": no natural attack; retain as unverified")
        else:
            for p in c["attack_samples"]:
                if p["displayed_anim"] != "attack" or p["displayed_cel"] != contact:
                    issues.append(role+": contact not visible at frame "+str(p["frame"])+"; inspect actual interruption/order")
    # Contact may change, but only the target's presentation may differ.
    pose_rows = [[p for p in rr if p["type"] == "pose"] for rr in rows]
    if len(pose_rows[0]) != len(pose_rows[1]):
        issues.append("pose count differs")
    changed = collections.Counter()
    for b,c in zip(*pose_rows):
        keys = ("sample","engine_frame","role","team","anim","state_elapsed","attacking","moving","visible","alpha","art_scale","root_scale","art_rotation","sole_error")
        if any(b[k] != c[k] for k in keys):
            issues.append("state or transform changed at "+str(b["engine_frame"]))
            break
        if any(b[k] != c[k] for k in ("displayed_anim","displayed_cel","facing_left")):
            changed[b["role"]] += 1
            if b["role"] not in TARGETS[route] or b["team"] != 1:
                issues.append("non-target display changed: "+b["role"])
                break
    for role, value in roles.items():
        contact, expected_frames = TARGETS[route][role]
        if not changed[role]:
            issues.append(role+": no target presentation change")
        for label, cel in (("baseline",0),("candidate",contact)):
            observed=value[label]
            strikes=observed["attack_samples"]
            if [r["frame"] for r in strikes] != expected_frames or any(s["displayed_anim"] != "attack" or s["displayed_cel"] != cel for s in strikes):
                issues.append(role+" "+label+": missing expected natural contacts")
            for anim, count in (("idle",4),("walk",6),("hit",3),("death",6)):
                if observed["states"][anim]["source_cels"] != list(range(count)):
                    issues.append(role+" "+label+": missing "+anim+" lifecycle")
            if observed["reverse_walk_samples"]:
                issues.append(role+" "+label+": reverse walking")
        # Follow-through can be interrupted by real hit or death; do not
        # require a pose that did not have time to play. No prep replay.
        previous = {}
        for p in pose_rows[1]:
            if p["role"] != role or p["team"] != 1:
                continue
            if p["anim"] != "attack":
                previous.pop(p["id"],None)
                continue
            seq = RECOVERY[role]
            state = (seq.index(p["displayed_cel"]) if p["displayed_anim"] == "attack" and p["displayed_cel"] in seq
                     else len(seq) if p["displayed_anim"] == "idle" and p["displayed_cel"] == 0 else -1)
            old = previous.get(p["id"])
            if state < 0 or (old and p["state_elapsed"] >= old[0] and state < old[1]):
                issues.append(role+": prep/recovery replay at "+str(p["engine_frame"]))
                break
            previous[p["id"]] = (p["state_elapsed"],state)
    special_coverage = {}
    kind, expected = SPECIAL[route]
    for variant, records in zip(variants,rows):
        observed = [r for r in records if r["type"] == "special" and r["kind"] == kind]
        if not observed:
            issues.append("missing actual special controller "+kind)
            continue
        special_coverage[variant] = {k:max(r[k] for r in observed) for k in expected}
        if special_coverage[variant] != expected:
            issues.append("actual controller counts differ from coverage baseline")
    # Zero counts are explicit coverage gaps, not proof of ability animation.
    same = traces[0] == traces[1]
    if not same:
        issues.append("ordered gameplay/actual healing/cue requests changed")
    if any(int(r["native"]["frames"]) != FRAMES[route] or not r["result"]["won"] for r in reports):
        issues.append("native frame counts differ")
    if any(r["unknown_or_missing_cues"] or r["reverse_walk_samples"] for r in reports):
        issues.append("missing/unknown cue or reversed walk")
    wavs = [hashlib.sha256((d/"mixer.wav").read_bytes()).hexdigest() for d in dirs]
    if wavs[0] != wavs[1]:
        issues.append("PCM mismatch; inspect wall-clock limiter before promotion")
    result = {"changed_display_samples":dict(changed), "route":route,"revision":reports[0]["revision"],"gameplay_equal":same,
              "gameplay_rows":[len(t) for t in traces],"pcm_equal":wavs[0]==wavs[1],
              "roles":roles,"special_coverage":special_coverage,"issues":issues,
              "limits":"Native paired source-pose coverage, not literal painted foot/weapon contact, complete lifecycle, or human acceptance. Heal rows observe actual positive healing only. PCM wall-time limiter may vary."}
    (root/"comparison.json").write_text(json.dumps(result,indent=2)+"\n")
    print(json.dumps(result,indent=2))
    assert not issues, issues

if __name__ == "__main__":
    main()
