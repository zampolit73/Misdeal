"""Permanent native Act I contact and lifecycle regression for the three reviewed 10.1 routes."""
import collections
import json
import pathlib
import sys

# Role -> (exact contact cel, engine frames, ordered authored recovery cels).
TARGETS = {
    "crossing_solo": {
        "drowned_ferryman": (3, [498,602], [3,4,5]),
        "drowned_hand": (3, [300,390], [3,4,5]),
    },
    "lantern_solo": {
        "extinguished_guide": (2, [523], [2,3,4]),
        "lantern_bearer": (3, [321], [3,4,5]),
        "road_sentinel": (3, [306,427], [3,4,5]),
        "oil_acolyte": (2, [368], [2,5]),
        "lantern_archer": (3, [453,568], [3,4,5]),
    },
    "court_solo": {
        "mute_magistrate": (4, [449], [4,5]),
        "ash_scrivener": (4, [471,607], [4,5]),
        "bone_bailiff": (3, [291,322,436], [3,5]),
    },
}
# Exact natural fixture outcomes and authoritative controller observations.
EXPECTED = {
    "crossing_solo": (803, 11, 11, [290,345,423,475,574,629,681],
                      "crossing", [0,1,2], {"warnings":1,"surges":1,"units_pushed":0,"slow_resets":0}),
    "lantern_solo": (1036, 15, 20, [325,380,435,507,586,638,813,914],
                     "lantern", ["active","idle","rest","warning"], {"buffed_enemy_count":3}),
    "court_solo": (949, 13, 16, [314,369,440,504,556,730,827],
                   "court", ["active","idle","rest","warning"], {"warnings":2,"verdicts":2,"interrupted":0,"bailiff_redirects":0}),
}

def verify_enemy101_live(rows, route, native, result):
    frame_count, attack_count, damage_count, knight_frames, kind, phases, counters = EXPECTED[route]
    assert int(native["frames"]) == frame_count and result["won"], (route,native,result)
    counts = collections.Counter(r["type"] for r in rows)
    assert (counts["attack"],counts["damage"]) == (attack_count,damage_count), (route,counts)
    poses = {(r["id"],r["engine_frame"]):r for r in rows if r["type"]=="pose"}
    attacks = [r for r in rows if r["type"]=="attack"]
    assert not any(r["type"]=="cue" and r["disposition"] in ("unknown","missing_stream") for r in rows)
    for p in poses.values():
        if p["alive"] and p["visible"] and p["combat_started"] and p["displayed_anim"]=="walk" and abs(p["dx"])>0.65 and abs(p["dx"])>abs(p["dy"])*0.55:
            assert p["facing_left"] == (p["dx"]<0), (route,p)
    hero = [r for r in attacks if r["actor"]["role"]=="knight" and r["actor"]["team"]==0]
    assert [r["engine_frame"] for r in hero] == knight_frames, hero
    for r in hero:
        p = poses.get((r["actor"]["id"],r["engine_frame"]))
        assert p and p["displayed_anim"]=="attack" and p["displayed_cel"]==3, (r,p)
    observed = {}
    for role,(contact,frames,recovery) in TARGETS[route].items():
        art=[p for p in rows if p["type"]=="pose" and p["role"]==role and p["team"]==1]
        assert art and all(p["polished"] for p in art), role
        hits=[r for r in attacks if r["actor"]["role"]==role and r["actor"]["team"]==1]
        assert [r["engine_frame"] for r in hits]==frames, (role,hits)
        for r in hits:
            p=poses.get((r["actor"]["id"],r["engine_frame"]))
            assert p and p["displayed_anim"]=="attack" and p["displayed_cel"]==contact, (role,r,p)
        source_cels={state:sorted({p["displayed_cel"] for p in art if p["visible"] and p["displayed_anim"]==state}) for state in ("idle","walk","attack","hit","death")}
        for state,n in (("idle",4),("walk",6),("hit",3),("death",6)):
            assert source_cels[state]==list(range(n)), (role,state,source_cels)
        # Real hit or death can interrupt recovery; only an observed attack
        # state must follow the ordered source poses without windup replay.
        previous={}
        for p in art:
            if p["anim"]!="attack":
                previous.pop(p["id"],None)
                continue
            order = (recovery.index(p["displayed_cel"]) if p["displayed_anim"]=="attack" and p["displayed_cel"] in recovery
                     else len(recovery) if p["displayed_anim"]=="idle" and p["displayed_cel"]==0 else -1)
            old=previous.get(p["id"])
            assert order>=0 and not (old and p["state_elapsed"]>=old[0] and order<old[1]), (role,p,old)
            previous[p["id"]]=(p["state_elapsed"],order)
        observed[role]={"contacts":frames,"contact_cel":contact,"source_cels":source_cels}
    special=[r for r in rows if r["type"]=="special" and r["kind"]==kind]
    assert special and any(r["running"] for r in special), kind
    assert sorted({r["phase"] for r in special})==phases, (kind,phases)
    values={k:max(r[k] for r in special) for k in counters}
    assert values==counters, (kind,values,counters)
    return {"roles":observed,"knight_contacts":knight_frames,"controller":kind,"phases":phases,"max_counters":values}

if __name__=="__main__":
    # Standalone replay of retained telemetry; does not replace native capture.
    root=pathlib.Path(sys.argv[1])
    report=json.loads((root/"report.json").read_text())
    rows=[json.loads(line) for line in (root/"events.jsonl").read_text().splitlines()]
    result=verify_enemy101_live(rows, report["route"], report["native"], report["result"])
    print("ENEMY101_LIVE_REPLAY_PASS",report["route"],json.dumps(result))
