"""Verify natural native motion/audio evidence; report findings, never score art."""
import array
import collections
import hashlib
import itertools
import json
import math
import pathlib
import subprocess
import sys
import wave


def reference_ticks(recording):
    """Project only the historical 60 Hz comparisons onto combat ticks.

    Native footage, audio, raw timestamps and render sample counts stay intact.
    At the default 13/20 pace, verify every hold independently. Never drop a
    hit, cue, target change, controller transition or shifted character pose.
    """
    logical, held, previous = [], 0, None
    contact = None
    for frame, group in itertools.groupby(recording, key=lambda r: r["engine_frame"]):
        block = list(group)
        kinds = {r["type"] for r in block}
        if "start_input" in kinds:
            contact = None
        if contact is None and "attack" in kinds:
            contact = frame
        elapsed = 0 if contact is None else frame - contact
        pose = [{key: row[key] for key in ("id", "role", "team", "p", "hp", "alive", "anim",
                 "cel", "displayed_anim", "displayed_cel", "state_elapsed") if key in row}
                for row in block if row["type"] == "pose"]
        controls = [{k: v for k, v in row.items() if k not in ("engine_frame", "sample")}
                    for row in block if row["type"] in ("special", "target_observation")]
        if elapsed and elapsed * 13 // 20 == (elapsed - 1) * 13 // 20:
            assert kinds <= {"pose", "special", "target_observation", "arena_motion_v2"}, (frame, kinds)
            assert pose and (pose, controls) == previous, ("state changed during tempo hold", frame)
            held += 1
            continue
        previous = pose, controls
        logical.extend(dict(row, engine_frame=frame - held, sample=row["sample"] - held) for row in block)
        if "natural_result" in kinds:
            contact = None
    assert held > 0, "missing default 1x combat holds"
    return logical, held


def verify_thrall_lunge(rows, solo):
    """Both enemies can be raising a hand at once, only one is hitting."""
    hits = [r for r in rows if r["type"] == "attack" and r["actor"]["role"] == "bone_thrall"]
    timings = {280: (7, 7, 2), 327: (7, 4, 3), 331: (8, 4, 6), 381: (7, 4, 3)} if solo else {249: (6, 4, 3)}
    assert [r["engine_frame"] for r in hits] == list(timings)
    assert all(r["victim"]["role"] == ("knight" if solo else "mage") for r in hits)
    actors = [r["actor"]["id"] for r in hits]
    if solo:
        assert actors[0] == actors[1] != actors[2] == actors[3]
    poses = {(r["id"], r["engine_frame"]): r for r in rows if r["type"] == "pose" and r["role"] == "bone_thrall"}
    contacts = {k for k, p in poses.items() if (p["displayed_anim"], p["displayed_cel"]) == ("attack", 4)}
    starts = {(uid, f) for uid, f in contacts if (uid, f - 1) not in contacts}
    assert starts == set(zip(actors, timings)), starts
    for uid, (end, durations) in zip(actors, timings.items()):
        expected = [cel for cel, count in enumerate(durations, 1) for _ in range(count)]
        for frame, cel in enumerate(expected, end - len(expected)):
            p = poses[uid, frame]
            assert p["alive"] and p["visible"] and p["facing_left"], (end, frame)
            assert (p["displayed_anim"], p["displayed_cel"]) == ("attack", cel), (end, frame)
    if solo:
        assert all(poses[actors[0], f]["anim"] == "hit" for f in range(274, 280))


def verify_bell_lifts(rows):
    """Both casters can be winding up at once. Match the visible pose by actor."""
    hits = [r for r in rows if r["type"] == "attack" and r["actor"]["role"] == "grave_bellkeeper"]
    assert [r["engine_frame"] for r in hits] == [338, 419, 433, 527, 624]
    assert all(r["victim"]["role"] == "mage" for r in hits)
    ids = [r["actor"]["id"] for r in hits]
    first, second = ids[:2]
    assert first != second and ids == [first, second, first, second, second]
    poses = {(r["id"], r["engine_frame"]): (r["displayed_anim"], r["displayed_cel"])
             for r in rows if r["type"] == "pose" and r["role"] == "grave_bellkeeper"}
    starts = {(actor, frame) for (actor, frame), pose in poses.items()
              if pose == ("attack", 3) and poses.get((actor, frame - 1)) != pose}
    assert starts == {(r["actor"]["id"], r["engine_frame"]) for r in hits}, starts
    for hit, (gather, lift) in zip(hits, [(6, 7), (6, 7), (10, 8), (7, 9), (7, 8)]):
        actor, end = hit["actor"]["id"], hit["engine_frame"]
        actual = [poses[actor, f] for f in range(end - gather - lift, end)]
        assert actual == [("attack", 1)] * gather + [("attack", 2)] * lift, (end, actual)
    # The first caster dies while raising the bell again, with no further strike.
    assert poses[first, 533] == ("attack", 2) and poses[first, 534] == ("death", 0)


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
# Only the baseline assertions use logical indices. Preserve the native report.
rows, held_frames = reference_ticks(rows)
reference = {"frames": str(int(native["frames"]) - held_frames)}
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
    if sys.argv[2] == "last_bell_jack":
        verify_bell_lifts(rows)
    if sys.argv[2] in ("last_bell_solo", "last_bell_jack"):
        verify_thrall_lunge(rows, sys.argv[2] == "last_bell_solo")
    expected = {
        "last_bell_solo": {"grave_bellkeeper":(6,3), "bone_thrall":(4,4)},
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
                "threadbare_puppeteer":5,"bone_marionette":5,"road_field_medic":3,"unstable_homunculus":3}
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
if variant == "enemy97_homunculus_live":
    assert sys.argv[2] == "lab_solo"
    assert result[0]["won"] and int(reference["frames"]) == 974, (result, native)
    target = "unstable_homunculus"
    expected_contact = 3
    selected = [r for r in contacts if r["role"] == target]
    assert [r["frame"] for r in selected] == [300,384,430] and all(r["anim"] == "attack" and r["cel"] == expected_contact for r in selected), selected
    assert len(knight) == 8 and all(r["anim"] == "attack" and r["cel"] == 3 for r in knight), knight
    assert summary[0]["attack_count"] == 12 and summary[0]["damage_count"] == 13, summary
    alchemist = [r for r in contacts if r["role"] == "plague_alchemist"]
    assert len(alchemist) == 1 and alchemist[0]["anim"] == "attack" and alchemist[0]["cel"] == 4, alchemist
    art = [r for r in rows if r["type"] == "pose" and r["role"] == target and r["team"] == 1 and r["visible"]]
    assert art and all(r["polished"] for r in art), target
    for anim, num in (("idle",4),("walk",6),("hit",3),("death",6)):
        assert set(range(num)) <= {p["displayed_cel"] for p in art if p["displayed_anim"] == anim}, (target,anim)
    assert {p["displayed_cel"] for p in art if p["displayed_anim"] == "attack"} == {1,2,3,4,5}
    # The display state may briefly be idle during recovery. No preparation
    # drawing may reappear while the actual attack one-shot is still active.
    for strike in [r for r in rows if r["type"] == "attack" and r["actor"]["role"] == target]:
        uid, frame = strike["actor"]["id"], strike["engine_frame"]
        recovery = []
        for p in (p for p in art if p["id"] == uid and p["engine_frame"] >= frame):
            if p["anim"] != "attack":
                break
            recovery.append((p["displayed_anim"],p["displayed_cel"]))
        assert recovery and recovery[0] == ("attack",3), recovery
        assert all(p in (("attack",3),("attack",4),("attack",5),("idle",0)) for p in recovery), recovery
    lab = [r for r in rows if r["type"] == "special" and r["kind"] == "laboratory"]
    assert lab and {k:max(r[k] for r in lab) for k in ("warnings","pulses","spills")} == {"warnings":2,"pulses":6,"spills":2}
    assert not any(r["facing_left"] != (r["dx"] < 0) for r in walk)
    assert not any(r["type"] == "cue" and r["disposition"] in ("unknown","missing_stream") for r in rows)
# Act II native role/controller observations: do not fabricate missing special triggers.
coverage102 = {}
if variant == "enemy97_enemy103_live":
    target = {
        "scout_solo":"road_scout", "trapper_solo":"road_trapper",
        "firepot_solo":"road_firepot", "firepot_trio":"road_firepot",
        "banner_solo":"road_banner", "cutthroat_solo":"road_cutthroat",
        "cutthroat_trio":"road_cutthroat",
    }[sys.argv[2]]
    art = [p for p in rows if p["type"]=="pose" and p["team"]==1 and p["role"]==target]
    strikes = [r for r in rows if r["type"]=="attack" and r["actor"]["team"]==1 and r["actor"]["role"]==target]
    hits = [r for r in rows if r["type"]=="damage" and r["actor"]["team"]==1 and r["actor"]["role"]==target and r["amount"]>0]
    impact = []
    for r in strikes:
        a = r["actor"]
        frame = r["engine_frame"]
        p = poses.get((frame,a["id"]))
        victims = [h["victim"]["role"] for h in hits if h["actor"]["id"]==a["id"] and h["engine_frame"]==frame]
        impact.append({"frame":frame,"victim":r["victim"]["role"],"distance":r["distance"],
                       "displayed_anim":p["displayed_anim"] if p else None,
                       "displayed_cel":p["displayed_cel"] if p else None,
                       "positive_damage_victims":victims})
    special = [r for r in rows if r["type"]=="special" and r["kind"]=="road"]
    assert special, "missing actual Act II controller state"
    present = bool(art)
    waves = sorted({r["wave"] for r in special})
    coverage102 = {
        "target_role":target, "actors":len({p["id"] for p in art}),
        "polished":present and all(p["polished"] for p in art),
        "natural_attacks":len(strikes),"contacts":impact,
        "source_cels":{state:sorted({p["displayed_cel"] for p in art if p["visible"] and p["displayed_anim"]==state}) for state in ("idle","walk","attack","hit","death")},
        "reverse_walk_samples":sum(r["role"]==target and r["facing_left"]!=(r["dx"]<0) for r in walk),
        "coverage_gap": "actor absent" if not present else "no natural attack" if not strikes else "",
        "special_controller":{
            "waves":waves,
            "objective_roles":sorted({r["objective_role"] for r in special if r["objective_role"]}),
            "objective_recovered":any(r["objective_recovered"] for r in special),
            "trap_present":any(r["trap_present"] for r in special),
            "trap_armed":any(r["trap_armed"] for r in special),
            "trap_hits":max(r["trap_hits"] for r in special),
            "snared_roles":sorted({r["snared_role"] for r in special if r["snared_role"]}),
            "banner_peak":max(r["banner_peak"] for r in special),
            "banner_link_sets":sorted({tuple(r["banner_links"]) for r in special}),
            "final_banner_links":special[-1]["banner_links"],
            "final_snared_role":special[-1]["snared_role"],
            "cutthroat_target_roles":sorted({r["target_role"] for r in rows if r["type"]=="target_observation" and r["target_role"]}),
            "max_firepot_damage_victims":max((len(r["positive_damage_victims"]) for r in impact),default=0) if target=="road_firepot" else None,
        },
    }
    assert not any(r["type"]=="cue" and r["disposition"] in ("unknown","missing_stream") for r in rows)
enemy103 = {}
if variant == "enemy97_enemy103_live":
    from verify_enemy103_live import verify_enemy103_live
    enemy103 = verify_enemy103_live(rows, sys.argv[2], reference, result[0], coverage102)
    assert not any(r["facing_left"] != (r["dx"] < 0) for r in walk)
# Existing four-route regression remains strict. Expanded scenarios may
# naturally kill an actor before its first attack; retain that as a coverage
# gap instead of forcing damage or pretending its animation was exercised.
if sys.argv[2] == "last_bell_solo":
    assert not summary[0]["jack_seen"] and start["fixture"]["roles"] == ["knight"]
elif not variant.startswith(("enemy96_", "enemy97_")):
    for role, cel in (("mage",2),("ranger",4)):
        relevant = [r for r in contacts if r["role"] == role]
        assert relevant and any(r["cel"] == cel and r["anim"] == "attack" for r in relevant), relevant
def verify_hit_recovery(rows, route):
    """Production gate: a visual recovery cannot replay the old recoil."""
    targets = ("bone_thrall", "skeleton", "road_cleaver")
    expected = {
        "last_bell_jack": ("bone_thrall", 10),
        "bone_warden": ("skeleton", 15),
        "sack_under_canvas": ("road_cleaver", 10),
    }
    last = {}
    recovered = collections.Counter()
    replays = []
    for p in rows:
        if p["type"] != "pose" or p["team"] != 1 or p["role"] not in targets:
            continue
        uid = p["id"]
        if not p["alive"] or p["anim"] != "hit":
            last.pop(uid, None)
            continue
        elapsed = p["state_elapsed"]
        prior, started = last.get(uid, (None, False))
        if prior is None or elapsed < prior or elapsed == 0:
            started = False
        if p["displayed_anim"] in ("walk", "idle"):
            assert elapsed >= 0.1849 and p["polished"], p
            started = True
            if p["displayed_anim"] == "walk" and math.hypot(p["dx"], p["dy"]) > 0.65:
                assert abs(p["dx"]) > 0.65 and abs(p["dx"]) > abs(p["dy"]) * 0.55, p
                assert p["facing_left"] == (p["dx"] < 0) and p["displayed_cel"] == 0, p
                recovered[p["role"]] += 1
        elif started and p["displayed_anim"] == "hit":
            replays.append({"role":p["role"],"frame":p["engine_frame"]})
        last[uid] = (elapsed, started)
    assert not replays, replays
    if route in expected:
        role, count = expected[route]
        assert recovered[role] == count, (role, recovered, count)
        art = [p for p in rows if p["type"] == "pose" and p["team"] == 1 and p["role"] == role and p["visible"]]
        for anim, num in (("hit",3),("death",6)):
            assert set(range(num)) <= {p["displayed_cel"] for p in art if p["displayed_anim"] == anim}, (role, anim)
    return {"moving_recovery_samples":dict(recovered), "recoil_replays":replays}

enemy101 = {}
if variant == "enemy97_enemy101_live":
    from verify_enemy101_live import verify_enemy101_live
    enemy101 = verify_enemy101_live(rows, sys.argv[2], reference, result[0])
hit_recovery = verify_hit_recovery(rows, sys.argv[2]) if variant in ("enemy_sync","enemy96_live","enemy97_live","enemy97_homunculus_live") else {}
from verify_enemy113_live import verify_enemy113_live
enemy113 = verify_enemy113_live(rows, sys.argv[2], reference)
from verify_enemy120_live import verify_enemy120_live
enemy120 = verify_enemy120_live(rows, sys.argv[2], reference)
report = {
    "enemy120":enemy120,
    "enemy113":enemy113,
    "hit_recovery":hit_recovery,
    "exploratory_coverage102":coverage102,
    "enemy103":enemy103,
    "enemy101":enemy101,
    "variant":variant, "attack_contact_poses":contacts,
    "route":sys.argv[2], "revision":(out/"revision.txt").read_text().strip(),
    "result":result[0], "summary":summary[0], "records":dict(counts),
    "native":native,"encoded":mp4,
    "comparison_clock":{"held_frames":held_frames, "reference_frames":int(reference["frames"]),
                        "contacts":"60 Hz combat ticks with unscaled intro, approach and result"},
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
