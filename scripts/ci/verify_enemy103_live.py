"""Permanent source-contact gate for the seven native Act II routes."""
import hashlib
import json
from pathlib import Path

RECOVERY = {"road_scout": [3,4,5], "road_trapper": [3,4,5],
            "road_firepot": [3,4,5], "road_banner": [3,4,5], "road_cutthroat": [4,5]}


# Southern Road 2.84 changed the late patrol shield from 85/9 to 101/13.
# Full native trace, same normalization. See docs/qa/arena_checks_1230.md.
FIREPOT_SOLO_284 = "39aec185dc46333bf56caa2fc0d0ba25c3ccd404f0799ab5c687c248dfaf3c75"


# Captured on the parent of Tempo C (a462f683), independently of the
# candidate. Pin one exact baseline per route, preserving the 10.2 archive.
# See docs/qa/combat_tempo_c.md for the paired 60 Hz recordings.
PRE_TEMPO = {
    "banner_solo": (1116, "5677c0786b3ddc3843de73250f0a37d966642d37fe77f34ddcbc63314ce65dd6"),
    "cutthroat_solo": (779, "e5dd07bf5910a780afe00693a74598c63f57b89b1fc11e9b59156d23c5828b0a"),
    "cutthroat_trio": (487, "893429f5501fd20520862392de771f3610271eda564a575db5faf896311bf850"),
    "firepot_trio": (922, "82c2906472e935b03dfce57e22f8195d71ac8baaa4c707bddbae9c44dc17e8c0"),
    "gart": (1487, "d14b6c430fc1a9c6426b3a1b9f8c0bce5e1856008ebf25a4d7898956c875ae85"),
    "scout_solo": (916, "29e6e924e7db567d703871f02edc20793f5a3ec35a4e1d1c02ffe081a13724a6"),
    "trapper_solo": (669, "289dfccdb96dfd73ec38ed4eea634b51ada2a1106eac95bb37120f6daff53124"),
}


def fingerprint(rows):
    # Same normalization as the independently archived 10.2/10.3 pair.
    ids, result = {}, []
    def actor(value):
        a = dict(value)
        a["id"] = ids.setdefault(a["id"], len(ids))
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
            x.update({k:v for k,v in r.items() if k != "route"})
        else:
            continue
        result.append(x)
    return hashlib.sha256(json.dumps(result,sort_keys=True,separators=(",",":")).encode()).hexdigest()


def verify_enemy103_live(rows, route, native, result, coverage):
    ledger_path = Path(__file__).resolve().parents[2] / "docs/qa/anti_slop_combat_audio/enemy102_47502230658.json"
    ledger = json.loads(ledger_path.read_text())
    baseline = ledger["routes"][route]
    expected = baseline["observations"]
    role = expected["target_role"]
    contact = ledger["mappings"][role]["contact"]
    frame_count, expected_hash = PRE_TEMPO.get(
        route, (int(baseline["native"]["frames"]), FIREPOT_SOLO_284 if route == "firepot_solo" else baseline["expected_retained_gameplay_sha256"]))
    assert result["won"] and int(native["frames"]) == frame_count, (route, native, result)
    assert coverage["target_role"] == role and coverage["polished"] and coverage["actors"] == expected["actors"], coverage
    assert not coverage["coverage_gap"] and not coverage["reverse_walk_samples"], coverage
    assert coverage["natural_attacks"] == expected["natural_attacks"], coverage
    def contact_key(c):
        return c["frame"],c["victim"],c["positive_damage_victims"]
    assert [contact_key(c) for c in coverage["contacts"]] == [contact_key(c) for c in expected["contacts"]], coverage
    assert all(c["displayed_anim"] == "attack" and c["displayed_cel"] == contact for c in coverage["contacts"]), coverage
    for state in ("idle","walk","hit","death"):
        assert coverage["source_cels"][state] == expected["source_cels"][state], (role,state,coverage)
    assert json.loads(json.dumps(coverage["special_controller"])) == expected["special_controller"], coverage
    actual_hash = fingerprint(rows)
    assert actual_hash == expected_hash, (route,actual_hash)
    assert not any(r["type"] == "cue" and r["disposition"] in ("unknown","missing_stream") for r in rows)
    previous = {}
    seq = RECOVERY[role]
    for p in rows:
        if p["type"] != "pose" or p["team"] != 1 or p["role"] != role:
            continue
        if p["anim"] != "attack":
            previous.pop(p["id"],None)
            continue
        order = (seq.index(p["displayed_cel"]) if p["displayed_anim"] == "attack" and p["displayed_cel"] in seq
                 else len(seq) if p["displayed_anim"] == "idle" and p["displayed_cel"] == 0 else -1)
        old = previous.get(p["id"])
        assert order >= 0 and not (old and p["state_elapsed"] >= old[0] and order < old[1]), (role,p)
        previous[p["id"]] = (p["state_elapsed"],order)
    late_hit = verify_late_hit_recovery(rows, route)
    return {"role":role,"contacts":len(coverage["contacts"]),"contact_cel":contact,"gameplay_sha256":actual_hash,"late_hit_recovery":late_hit}


LATE_HIT_ROLES = {"road_scout", "road_firepot", "road_cutthroat", "royal_deserter_shield", "road_deserter_crossbow"}
LATE_HIT_EXPECTED = {
    "scout_solo": {"road_scout": 2},
    "firepot_solo": {"road_firepot": 5},
    "firepot_trio": {"road_firepot": 10, "royal_deserter_shield": 10},
    "cutthroat_trio": {"road_cutthroat": 5},
    "banner_solo": {"road_deserter_crossbow": 5},
    "cutthroat_solo": {"road_deserter_crossbow": 5}, "trapper_solo": {},
}


def verify_late_hit_recovery(rows, route):
    """The observed late hit transition cannot slide or replay recoil."""
    recovered, latch = {}, {}
    for p in rows:
        if p["type"] != "pose" or p["team"] != 1 or p["role"] not in LATE_HIT_ROLES:
            continue
        uid = p["id"]
        if not p["alive"] or p["anim"] != "hit":
            latch.pop(uid, None)
            continue
        elapsed = p["state_elapsed"]
        if uid in latch and elapsed < latch[uid]:
            latch.pop(uid)
        forward = (p["visible"] and p["combat_started"] and p["moving"] and not p["attacking"]
                   and elapsed >= 0.1849 and abs(p["dx"]) > 0.65
                   and abs(p["dx"]) > abs(p["dy"]) * 0.55
                   and p["facing_left"] == (p["dx"] < 0))
        if forward:
            assert p["polished"] and (p["displayed_anim"], p["displayed_cel"]) == ("walk", 0), p
            recovered[p["role"]] = recovered.get(p["role"], 0) + 1
            latch[uid] = elapsed
        if uid in latch:
            assert (p["displayed_anim"], p["displayed_cel"]) in (("walk", 0), ("idle", 0)), p
            latch[uid] = elapsed
    assert recovered == LATE_HIT_EXPECTED[route], (route, recovered)
    return recovered
