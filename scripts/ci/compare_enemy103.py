"""Strict paired ordinary Act II enemy presentation comparison, including actual role effects."""
import collections
import hashlib
import json
import pathlib
import sys

RECOVERY = {'road_scout': [3, 4, 5], 'road_trapper': [3, 4, 5], 'road_firepot': [3, 4, 5], 'road_banner': [3, 4, 5], 'road_cutthroat': [4, 5]}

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
        elif t in ("special", "target_observation"):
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
    target = {"type":"target_observation","sample":3,"engine_frame":4,"role":"road_cutthroat","target_role":"mage"}
    assert normalized([row,target]) != normalized([row,{**target,"target_role":"knight"}])
    print("ENEMY103_COMPARE_SELF_TEST_PASS 6 cases")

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

def fingerprint(rows):
    return hashlib.sha256(json.dumps(normalized(rows),sort_keys=True,separators=(",",":")).encode()).hexdigest()

# Exact observations from original signed 10.2 native archives, including partial lifecycles.
EXPECTED = {'banner_solo': {'role': 'road_banner', 'contact': 3, 'frames': 1116, 'contacts': [[500, 'knight', ['knight']]], 'lifecycle': {'idle': [0, 1, 2, 3], 'walk': [0, 1, 2, 3, 4, 5], 'hit': [0, 1, 2], 'death': [0, 1, 2, 3, 4, 5]}, 'special': {'waves': [1], 'objective_roles': [], 'objective_recovered': False, 'trap_present': False, 'trap_armed': False, 'trap_hits': 0, 'snared_roles': [], 'banner_peak': 2, 'banner_link_sets': [[], ['road_deserter_crossbow:1.28'], ['road_deserter_crossbow:1.28', 'royal_deserter_shield:0.92']], 'final_banner_links': [], 'final_snared_role': '', 'cutthroat_target_roles': [], 'max_firepot_damage_victims': None}, 'gameplay_sha256': 'f18ed0dc7b6c7bdeeafcb8b073cb67882ff683bd3edd77c7a94660cfb0b43f8d'}, 'cutthroat_solo': {'role': 'road_cutthroat', 'contact': 4, 'frames': 779, 'contacts': [[308, 'knight', ['knight']], [383, 'knight', ['knight']], [538, 'knight', ['knight']], [616, 'knight', ['knight']]], 'lifecycle': {'idle': [0, 1, 2, 3], 'walk': [0, 1, 2, 3, 4, 5], 'hit': [0, 1, 2], 'death': [0, 1, 2, 3, 4, 5]}, 'special': {'waves': [1], 'objective_roles': [], 'objective_recovered': False, 'trap_present': False, 'trap_armed': False, 'trap_hits': 0, 'snared_roles': [], 'banner_peak': 0, 'banner_link_sets': [[]], 'final_banner_links': [], 'final_snared_role': '', 'cutthroat_target_roles': ['knight'], 'max_firepot_damage_victims': None}, 'gameplay_sha256': 'ca2496bb63092fe7ff6ff75c46d9befc3c29b079151e48d08948df6fb1c84aeb'}, 'cutthroat_trio': {'role': 'road_cutthroat', 'contact': 4, 'frames': 487, 'contacts': [[307, 'mage', ['mage']]], 'lifecycle': {'idle': [0, 1, 2, 3], 'walk': [0, 1, 2, 3, 4, 5], 'hit': [0, 1, 2], 'death': [0, 1, 2, 3, 4, 5]}, 'special': {'waves': [1], 'objective_roles': [], 'objective_recovered': False, 'trap_present': False, 'trap_armed': False, 'trap_hits': 0, 'snared_roles': [], 'banner_peak': 0, 'banner_link_sets': [[]], 'final_banner_links': [], 'final_snared_role': '', 'cutthroat_target_roles': ['mage'], 'max_firepot_damage_victims': None}, 'gameplay_sha256': '60cec5bf0cd4f2c7f617ea95fbd721a72c9ddbb7905d206cf3b38302f7361eef'}, 'firepot_solo': {'role': 'road_firepot', 'contact': 3, 'frames': 900, 'contacts': [[497, 'knight', ['knight']]], 'lifecycle': {'idle': [0, 1, 2], 'walk': [0, 1, 2, 3, 4, 5], 'hit': [0, 1, 2], 'death': [0, 1, 2, 3, 4, 5]}, 'special': {'waves': [1, 2], 'objective_roles': [], 'objective_recovered': False, 'trap_present': False, 'trap_armed': False, 'trap_hits': 0, 'snared_roles': [], 'banner_peak': 0, 'banner_link_sets': [[]], 'final_banner_links': [], 'final_snared_role': '', 'cutthroat_target_roles': [], 'max_firepot_damage_victims': 1}, 'gameplay_sha256': '7058af7deb5c645fdb0a59a05f2953e7cd98a047a7269150fd34d1d1af50bfde'}, 'firepot_trio': {'role': 'road_firepot', 'contact': 3, 'frames': 922, 'contacts': [[418, 'knight', ['knight']]], 'lifecycle': {'idle': [0, 1, 2], 'walk': [0, 1, 2, 3, 4, 5], 'hit': [0, 1, 2], 'death': [0, 1, 2, 3, 4, 5]}, 'special': {'waves': [1, 2], 'objective_roles': [], 'objective_recovered': False, 'trap_present': False, 'trap_armed': False, 'trap_hits': 0, 'snared_roles': [], 'banner_peak': 0, 'banner_link_sets': [[]], 'final_banner_links': [], 'final_snared_role': '', 'cutthroat_target_roles': [], 'max_firepot_damage_victims': 1}, 'gameplay_sha256': 'e481c4824adc29dc1b91322cc33f2e9f8d3875c93d189690552a5fd07ba4a69b'}, 'scout_solo': {'role': 'road_scout', 'contact': 3, 'frames': 861, 'contacts': [[217, 'knight', ['knight']], [603, 'knight', ['knight']]], 'lifecycle': {'idle': [0, 1, 2, 3], 'walk': [0, 1, 2, 3, 4, 5], 'hit': [0, 1, 2], 'death': [0, 1, 2, 3, 4, 5]}, 'special': {'waves': [1], 'objective_roles': ['road_scout'], 'objective_recovered': False, 'trap_present': False, 'trap_armed': False, 'trap_hits': 0, 'snared_roles': [], 'banner_peak': 0, 'banner_link_sets': [[]], 'final_banner_links': [], 'final_snared_role': '', 'cutthroat_target_roles': [], 'max_firepot_damage_victims': None}, 'gameplay_sha256': 'ec451f812c395f11ccf68c9669979cd14e5e3b6e4e37b450d0a9248a61ca7605'}, 'trapper_solo': {'role': 'road_trapper', 'contact': 3, 'frames': 617, 'contacts': [[280, 'knight', ['knight']]], 'lifecycle': {'idle': [0, 1, 2, 3], 'walk': [0, 1, 2, 3, 4, 5], 'hit': [0], 'death': [0, 1, 2, 3, 4, 5]}, 'special': {'waves': [1], 'objective_roles': [], 'objective_recovered': False, 'trap_present': True, 'trap_armed': True, 'trap_hits': 1, 'snared_roles': ['knight'], 'banner_peak': 0, 'banner_link_sets': [[]], 'final_banner_links': [], 'final_snared_role': '', 'cutthroat_target_roles': [], 'max_firepot_damage_victims': None}, 'gameplay_sha256': '5d33faa5e9aabebbf0b3f37d700278897939260baa28f6266700d79a74f1caa1'}}

def main():
    if sys.argv[1] == "--self-test":
        self_test()
        return
    root = pathlib.Path(sys.argv[1])
    route = sys.argv[2]
    e = EXPECTED[route]
    role, contact = e["role"], e["contact"]
    variants = ("enemy97_enemy103_baseline","enemy97_enemy103_candidate")
    dirs = [root/v for v in variants]
    rows = [[json.loads(l) for l in (d/"events.jsonl").read_text().splitlines()] for d in dirs]
    traces = [normalized(r) for r in rows]
    reports = [json.loads((d/"report.json").read_text()) for d in dirs]
    assert all(r["route"] == route for r in reports)
    assert len({r["revision"] for r in reports}) == 1
    issues = []
    summaries = {}
    for label, rr, report, cel in zip(("baseline","candidate"),rows,reports,(0,contact)):
        cov = report["exploratory_coverage102"]
        summary = summarize(rr,role)
        summaries[label] = summary
        if not summary["actors"] or not summary["polished"] or summary["reverse_walk_samples"]:
            issues.append(label+": incorrect source or gait")
        if [(s["frame"],s["displayed_anim"],s["displayed_cel"]) for s in summary["attack_samples"]] != [(f,"attack",cel) for f,_,_ in e["contacts"]]:
            issues.append(label+": observed strike count/time/cel differs")
        if [[s["frame"],s["victim"],s["positive_damage_victims"]] for s in cov["contacts"]] != e["contacts"]:
            issues.append(label+": actual strike recipients differ")
        for state,cels in e["lifecycle"].items():
            if summary["states"][state]["source_cels"] != cels:
                issues.append(label+": "+state+" lifecycle differs from original observed coverage")
        if cov["special_controller"] != e["special"]:
            issues.append(label+": actual special-controller observations changed")
        if int(report["native"]["frames"]) != e["frames"] or not report["result"]["won"]:
            issues.append(label+": native frame count or natural outcome differs")
        if report["unknown_or_missing_cues"] or report["reverse_walk_samples"]:
            issues.append(label+": unknown cue or reverse walk")
    pose_rows = [[p for p in rr if p["type"]=="pose"] for rr in rows]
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
            if b["role"] != role or b["team"] != 1:
                issues.append("non-target display changed: "+b["role"])
                break
    if not changed[role]:
        issues.append("no target presentation change")
    # Preserve genuine interrupted states, but no repeated windup after strike.
    previous = {}
    seq = RECOVERY[role]
    for p in pose_rows[1]:
        if p["role"] != role or p["team"] != 1:
            continue
        if p["anim"] != "attack":
            previous.pop(p["id"],None)
            continue
        order = (seq.index(p["displayed_cel"]) if p["displayed_anim"]=="attack" and p["displayed_cel"] in seq
                 else len(seq) if p["displayed_anim"]=="idle" and p["displayed_cel"]==0 else -1)
        old = previous.get(p["id"])
        if order<0 or (old and p["state_elapsed"]>=old[0] and order<old[1]):
            issues.append("prep/recovery replay at "+str(p["engine_frame"]))
            break
        previous[p["id"]]=(p["state_elapsed"],order)
    same = traces[0] == traces[1]
    if not same:
        issues.append("ordered gameplay, actual role effects, targeting or cue requests changed")
    digests = [fingerprint(r) for r in rows]
    if any(d != e["gameplay_sha256"] for d in digests):
        issues.append("gameplay differs from independently retained 10.2 native baseline")
    wavs = [hashlib.sha256((d/"mixer.wav").read_bytes()).hexdigest() for d in dirs]
    if wavs[0] != wavs[1]:
        issues.append("PCM mismatch; investigate limiter before promotion")
    result = {"route":route,"revision":reports[0]["revision"],"role":role,"changed_display_samples":dict(changed),
              "gameplay_equal":same,"gameplay_rows":[len(t) for t in traces],"gameplay_sha256":digests,
              "matches_original_baseline":all(d==e["gameplay_sha256"] for d in digests),
              "pcm_equal":wavs[0]==wavs[1],"roles":{role:summaries},
              "special_coverage":{v:r["exploratory_coverage102"]["special_controller"] for v,r in zip(variants,reports)},
              "issues":issues,
              "limits":"Natural source-pose gate, not human real-speed or literal painted contact. Firepot idle cel 3 and Trapper hit cels 1/2 unobserved in these fixtures; do not fake coverage. Scout intercept not recovered; Firepot area damage did not hit multiple victims."}
    (root/"comparison.json").write_text(json.dumps(result,indent=2)+"\n")
    print(json.dumps(result,indent=2))
    assert not issues, issues

if __name__ == "__main__":
    main()
