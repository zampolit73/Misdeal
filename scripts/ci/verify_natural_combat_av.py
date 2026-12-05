"""Verify natural native motion/audio evidence; report findings, never score art."""
import array
import collections
import hashlib
import json
import math
import pathlib
import subprocess
import sys
import wave

out = pathlib.Path(sys.argv[1])
rows = [json.loads(line) for line in (out / "events.jsonl").read_text().splitlines()]
summary = [r for r in rows if r["type"] == "summary"]
result = [r for r in rows if r["type"] == "natural_result"]
assert len(summary) == len(result) == 1 and summary[0]["forced_damage"] is False
assert not any(r["type"] == "failure" for r in rows)
counts = collections.Counter(r["type"] for r in rows)
assert counts["attack"] == summary[0]["attack_count"] > 0
assert counts["damage"] == summary[0]["damage_count"] > 0
assert counts["pose"] > 0 and counts["cue"] > 0
assert any(r["type"] == "cue" and r["disposition"] == "played" for r in rows)
if sys.argv[2] == "last_bell_jack":
    assert summary[0]["jack_seen"] and any(r["type"] == "pose" and r["role"] == "jack" for r in rows)

def probe(path):
    data = json.loads(subprocess.check_output(["ffprobe", "-v", "error", "-show_streams", "-show_format", "-of", "json", str(path)]))
    v = next(s for s in data["streams"] if s["codec_type"] == "video")
    a = next(s for s in data["streams"] if s["codec_type"] == "audio")
    assert (v["width"], v["height"]) == (1280, 720)
    assert v["avg_frame_rate"] == "60/1", v["avg_frame_rate"]
    assert int(a["channels"]) == 2
    return {"fps":v["avg_frame_rate"],"frames":v.get("nb_frames"),"audio_rate":a["sample_rate"],"channels":a["channels"],"seconds":float(data["format"]["duration"])}

native = probe(out / "native.avi")
mp4 = probe(out / "motion.mp4")
assert native["frames"] is not None and native["frames"] == mp4["frames"]
assert abs(native["seconds"] - mp4["seconds"]) < 0.15
peak = 0
sum_sq = 0
n = 0
with wave.open(str(out / "mixer.wav"), "rb") as w:
    assert w.getnchannels() == 2 and w.getsampwidth() == 2
    while True:
        data = w.readframes(32768)
        if not data:
            break
        samples = array.array("h", data)
        if sys.byteorder != "little":
            samples.byteswap()
        peak = max(peak, max(map(abs, samples)))
        sum_sq += sum(x*x for x in samples)
        n += len(samples)
    assert n and peak > 0, "silent native mixer"
    assert abs(w.getnframes()/w.getframerate() - native["seconds"]) < 0.15
cues = collections.Counter((r["family"],r["disposition"]) for r in rows if r["type"] == "cue")
walk = [r for r in rows if r["type"] == "pose" and r["alive"] and r["visible"] and r["combat_started"] and r["anim"] == "walk" and r["cel"] >= 0 and abs(r["dx"]) > 0.65 and abs(r["dx"]) > abs(r["dy"])*0.55]
variant = sys.argv[3]
assert summary[0]["variant"] == variant
start = next(r for r in rows if r["type"] == "route_start")
assert start["ranged_live"] is True
poses = {(r["engine_frame"], r["id"]): r for r in rows if r["type"] == "pose"}
contacts = []
for r in rows:
    if r["type"] != "attack":
        continue
    actor = r["actor"]
    p = poses.get((r["engine_frame"], actor["id"]))
    contacts.append({"role":actor["role"],"frame":r["engine_frame"],"anim":p["anim"] if p else None,"cel":p["cel"] if p else None})
knight = [r for r in contacts if r["role"] == "knight"]
if variant in ("knight_sync","pet_crossbow_sync","boss_sync","enemy_sync"):
    assert knight and all(r["anim"] == "attack" and r["cel"] in (3,4) for r in knight), knight
if variant == "pet_crossbow_sync" or (variant == "enemy_sync" and sys.argv[2] in ("last_bell_jack","two_uniforms")):
    role = "jack" if sys.argv[2] == "last_bell_jack" else "road_deserter_crossbow"
    selected = [r for r in contacts if r["role"] == role]
    assert selected and all(r["anim"] == "attack" and r["cel"] == 3 for r in selected), selected
if variant == "boss_sync" or (variant == "enemy_sync" and sys.argv[2] in ("bone_warden","gart")):
    role = "bone_warden" if sys.argv[2] == "bone_warden" else "gart"
    selected = [r for r in contacts if r["role"] == role]
    phases = [r["engine_frame"] for r in rows if r["type"] == "phase" and r["actor"]["role"] == role]
    assert len(phases) == 1 and summary[0]["phase_count"] == 1, phases
    assert selected and all(r["anim"] == "attack" and r["cel"] == 3 for r in selected), selected
    assert any(r["frame"] < phases[0] for r in selected)
    assert any(r["frame"] > phases[0] for r in selected)
    if role == "gart":
        crossbow = [r for r in contacts if r["role"] == "road_deserter_crossbow"]
        assert crossbow and all(r["anim"] == "attack" and r["cel"] == 3 for r in crossbow), crossbow
if variant == "enemy_sync":
    expected = {
        "last_bell_jack": {"grave_bellkeeper":(5,3), "bone_thrall":(1,4)},
        "two_uniforms": {"royal_deserter_shield":(1,3)},
        "bone_warden": {"skeleton":(2,3), "bone_archer":(1,4)},
        "gart": {},
    }[sys.argv[2]]
    for role, (count, contact) in expected.items():
        selected = [r for r in contacts if r["role"] == role]
        assert len(selected) == count, (role, selected)
        assert all(r["anim"] == "attack" and r["cel"] == contact for r in selected), (role, selected)
    # Also verify every reviewed role actually observed in the other routes.
    reviewed = {"skeleton":3,"bone_thrall":4,"grave_bellkeeper":3,"bone_archer":4,"royal_deserter_shield":3,
                "crypt_guard":3,"pallbearer":3,"funeral_priest":3,"road_cleaver":3,"road_spearman":3,
                "bone_shepherd":3,"ossuary_lamb":3,"plague_alchemist":4,
                "threadbare_puppeteer":5,"bone_marionette":5,"road_field_medic":3}
    for r in contacts:
        if r["role"] in reviewed:
            assert r["anim"] == "attack" and r["cel"] == reviewed[r["role"]], r
if variant == "enemy96_live":
    expected = {
        "crypt_guard": {"crypt_guard":3},
        "funeral_procession": {"funeral_priest":1,"pallbearer":1},
        "sack_under_canvas": {"road_cleaver":1},
        "broken_signpost": {"road_spearman":1},
    }[sys.argv[2]]
    for role, count in expected.items():
        selected = [r for r in contacts if r["role"] == role]
        assert len(selected) == count, (role, selected)
        assert all(r["anim"] == "attack" and r["cel"] == 3 for r in selected), selected
        art = [r for r in rows if r["type"] == "pose" and r["role"] == role and r["visible"]]
        assert art and all(r["polished"] for r in art), role
        for anim, num in (("idle",4),("walk",6),("hit",3),("death",6)):
            assert set(range(num)) <= {p["displayed_cel"] for p in art if p["displayed_anim"] == anim}, (role,anim)
    for r in contacts:
        if r["role"] in ("knight","ranger","mage"):
            expected_hero = {"knight":(3,4),"ranger":(4,),"mage":(2,)}[r["role"]]
            assert r["anim"] == "attack" and r["cel"] in expected_hero, r
    assert not any(r["facing_left"] != (r["dx"] < 0) for r in walk)
    assert not any(r["type"] == "cue" and r["disposition"] in ("unknown","missing_stream") for r in rows)
if variant == "enemy97_live":
    expected = {
        "bone_shepherd":{"bone_shepherd":(1,3),"ossuary_lamb":(1,3)},
        "defiled_laboratory":{"plague_alchemist":(1,4)},
        "threadbare_theatre":{"threadbare_puppeteer":(1,5),"bone_marionette":(2,5)},
        "medic_solo":{"road_field_medic":(1,3)},
    }[sys.argv[2]]
    for role,(count,cel) in expected.items():
        selected=[r for r in contacts if r["role"]==role]
        assert len(selected)==count,(role,selected)
        assert all(r["anim"]=="attack" and r["cel"]==cel for r in selected),selected
        art=[r for r in rows if r["type"]=="pose" and r["role"]==role and r["visible"]]
        assert art and all(r["polished"] for r in art),role
        for anim,num in (("idle",4),("walk",6),("hit",3),("death",6)):
            assert set(range(num)) <= {p["displayed_cel"] for p in art if p["displayed_anim"]==anim},(role,anim)
    special_expected={
        "bone_shepherd":("whistle",{"warnings":0,"rushes":0,"expiries":0}),
        "defiled_laboratory":("laboratory",{"warnings":1,"pulses":10,"spills":2}),
        "threadbare_theatre":("threads",{"connected":2,"broken":2,"master_death_breaks":0}),
    }
    if sys.argv[2] in special_expected:
        kind,values=special_expected[sys.argv[2]]
        special=[r for r in rows if r["type"]=="special" and r["kind"]==kind]
        assert special,kind
        assert {k:max(r[k] for r in special) for k in values}==values,(kind,values)
    if sys.argv[2]=="medic_solo":
        heals=[r for r in rows if r["type"]=="heal" and r["actor"]["role"]=="road_field_medic"]
        assert len(heals)==1 and abs(heals[0]["amount"]-14.76)<0.01,heals
    assert not any(r["facing_left"] != (r["dx"] < 0) for r in walk)
    assert not any(r["type"] == "cue" and r["disposition"] in ("unknown","missing_stream") for r in rows)
# An exploratory natural fixture records zero observed attacks / abilities
# as an explicit coverage gap, rather than injecting an attack to pass a gate.
coverage = {}
if variant == "enemy97_coverage":
    route = sys.argv[2]
    targets = {
        "lab_solo": ("plague_alchemist","unstable_homunculus"),
        "shepherd_solo": ("bone_shepherd","ossuary_lamb"),
        "theatre_solo": ("threadbare_puppeteer","bone_marionette"),
    }[route]
    for role in targets:
        art = [r for r in rows if r["type"]=="pose" and r["role"]==role and r["team"]==1]
        assert art and all(r["polished"] for r in art), role
        selected = [r for r in contacts if r["role"]==role]
        coverage[role] = {
            "natural_attacks":len(selected), "contact_poses":selected,
            "source_cels":{state:sorted({p["displayed_cel"] for p in art if p["displayed_anim"]==state})
                           for state in ("idle","walk","attack","hit","death")},
        }
    kind,keys = {
        "lab_solo":("laboratory",("warnings","pulses","spills")),
        "shepherd_solo":("whistle",("warnings","rushes","expiries")),
        "theatre_solo":("threads",("connected","broken","master_death_breaks")),
    }[route]
    observed = [r for r in rows if r["type"]=="special" and r["kind"]==kind]
    assert observed, kind
    coverage["special_controller"] = {"kind":kind, **{k:max(r[k] for r in observed) for k in keys}}
    assert not any(r["facing_left"] != (r["dx"] < 0) for r in walk)
    assert not any(r["type"] == "cue" and r["disposition"] in ("unknown","missing_stream") for r in rows)
# Existing four-route regression remains strict. Expanded scenarios may
# naturally kill an actor before its first attack; retain that as a coverage
# gap instead of forcing damage or pretending its animation was exercised.
if not variant.startswith(("enemy96_", "enemy97_")):
    for role, cel in (("mage",2),("ranger",4)):
        relevant = [r for r in contacts if r["role"] == role]
        assert relevant and any(r["cel"] == cel and r["anim"] == "attack" for r in relevant), relevant
report = {
    "variant":variant, "attack_contact_poses":contacts, "exploratory_coverage":coverage,
    "route":sys.argv[2], "revision":(out/"revision.txt").read_text().strip(),
    "result":result[0], "summary":summary[0], "records":dict(counts),
    "native":native,"encoded":mp4,
    "pcm_peak_dbfs":20*math.log10(peak/32768),
    "pcm_rms_dbfs":10*math.log10(sum_sq/n/(32768**2)),
    "pcm_peak_integer":peak,
    "cue_counts":[{"family":f,"disposition":d,"count":c} for (f,d),c in sorted(cues.items())],
    "walk_samples":len(walk),
    "reverse_walk_samples":sum(r["facing_left"] != (r["dx"] < 0) for r in walk),
    "unknown_or_missing_cues":[r for r in rows if r["type"] == "cue" and r["disposition"] in ("unknown","missing_stream")],
    "limits":"Isolated seeded F6 fixture, no forced damage. Engine process frame is not a calibrated PCM sample clock. Native full-rate clip is not human listening or proof of weapon contact."
}
(out/"report.json").write_text(json.dumps(report,indent=2)+"\n")
print(json.dumps(report,indent=2))
