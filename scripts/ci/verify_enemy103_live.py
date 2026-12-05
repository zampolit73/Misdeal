"""Permanent source-contact gate for the seven native Act II routes."""
import hashlib
import json
from pathlib import Path

RECOVERY = {"road_scout": [3,4,5], "road_trapper": [3,4,5],
            "road_firepot": [3,4,5], "road_banner": [3,4,5], "road_cutthroat": [4,5]}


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
    assert result["won"] and native["frames"] == baseline["native"]["frames"], (route, native, result)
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
    assert actual_hash == baseline["expected_retained_gameplay_sha256"], (route,actual_hash)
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
    return {"role":role,"contacts":len(coverage["contacts"]),"contact_cel":contact,"gameplay_sha256":actual_hash}
