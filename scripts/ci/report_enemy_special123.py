"""Report real special-ability observations; absence is a coverage gap, not success."""
import collections
import json
import math
import sys
from pathlib import Path

SPECS = {'firepot_duo_front_pair': {'scene': 'road_battle:act2_burning_hay', 'roles': ['ranger', 'mage'], 'kind': 'road', 'seed': 713, 'wave2_layout': {'ranger': [0.98, 0.11], 'mage': [0.98, 0.89]}, 'wave2_hold': 12}, 'firepot_duo_stagger': {'scene': 'road_battle:act2_burning_hay', 'roles': ['ranger', 'mage'], 'kind': 'road', 'seed': 714, 'wave2_layout': {'ranger': [0.83, 0.22], 'mage': [0.98, 0.78]}, 'wave2_hold': 12}, 'firepot_trio_front_knight': {'scene': 'road_battle:act2_burning_hay', 'roles': ['knight', 'ranger', 'mage'], 'kind': 'road', 'seed': 715, 'wave2_layout': {'knight': [0.99, 0.5], 'ranger': [0.82, 0.11], 'mage': [0.82, 0.89]}, 'wave2_hold': 12}, 'court_front_all_hunt': {'scene': 'card:court_of_the_mute', 'roles': ['knight', 'ranger', 'mage'], 'kind': 'court', 'seed': 713, 'layout': {'mage': [1.0, 0.5], 'ranger': [0.84, 0.5], 'knight': [0.68, 0.5]}, 'hunt': {'knight': 0, 'ranger': 0, 'mage': 0}}, 'court_overtake_hunt': {'scene': 'card:court_of_the_mute', 'roles': ['knight', 'ranger', 'mage'], 'kind': 'court', 'seed': 714, 'layout': {'ranger': [1.0, 0.5], 'knight': [0.84, 0.5], 'mage': [0.65, 0.5]}, 'hunt': {'knight': 0}, 'hold': 12}, 'court_second_verdict_hunt': {'scene': 'card:court_of_the_mute', 'roles': ['knight', 'ranger', 'mage'], 'kind': 'court', 'seed': 715, 'layout': {'mage': [1.0, 0.5], 'ranger': [0.84, 0.5], 'knight': [0.68, 0.5]}, 'hunt': {'knight': 5, 'ranger': 5, 'mage': 5}}}
CASES = {'firepot_duo_front_pair': ('road', 713, ['ranger', 'mage'], 2), 'firepot_duo_stagger': ('road', 714, ['ranger', 'mage'], 2), 'firepot_trio_front_knight': ('road', 715, ['knight', 'ranger', 'mage'], 2), 'court_front_all_hunt': ('court', 713, ['knight', 'ranger', 'mage'], 1), 'court_overtake_hunt': ('court', 714, ['knight', 'ranger', 'mage'], 1), 'court_second_verdict_hunt': ('court', 715, ['knight', 'ranger', 'mage'], 1)}
FIELDS = {
    "whistle": ("warnings", "rushes", "expiries"),
    "court": ("warnings", "verdicts", "interrupted", "bailiff_redirects"),
    "road": ("wave",),
}


def verify_layout(rows, placements, wave, roles):
    if not wave:
        assert not placements
        return
    starts = [r for r in rows if r["type"] == "start_input" and r["wave"] == wave]
    if not starts:      # A genuine loss before wave II is retained.
        assert wave == 2 and not placements
        return
    assert len(starts) == 1 and placements, (wave, starts)
    start = starts[0]["engine_frame"]
    assert len({p["hero"] for p in placements}) == len(placements)
    assert {p["hero"] for p in placements} <= set(roles)
    if wave == 1:
        assert {p["hero"] for p in placements} == set(roles)
    for i, p in enumerate(placements):
        assert p["wave"] == wave and p["placement_enabled"] and p["engine_frame"] <= start
        x, y = p["position"]
        a, b, w, h = p["legal_region"]
        r = p["body_radius"]
        assert a+r-0.01 <= x <= a+w-r+0.01 and b+r-0.01 <= y <= b+h-r+0.01, p
        for q in placements[:i]:
            assert math.dist(p["position"], q["position"]) + 0.01 >= r+q["body_radius"]+10, (p, q)
        # First post-draw sample following the real input, before combat begins.
        first = next(s for s in rows if s["type"] == "pose" and s["id"] == p["id"]
                     and s["engine_frame"] >= start)
        assert not first["combat_started"] and math.dist(first["p"], p["global_position"]) < 0.05, (p, first)


def whistle_evidence(states, details, actors):
    warnings, rushes, expiries = [], [], []
    previous = None
    for r in states:
        frame = r["engine_frame"]
        d = details[frame]
        a = actors[frame]
        living = {i: u for i, u in a.items() if u["role"] == "ossuary_lamb" and u["alive"]}
        if r["phase"] == 1 and r["warnings"] > 0 and d["target_id"] and living:
            warnings.append(frame)
        if r["phase"] == 2 and r["rushes"] > 0 and d["target_id"]:
            boosted = [i for i, u in living.items()
                       if u["rush_target_id"] == d["target_id"] and u["rush_multiplier"] > 1.0]
            if boosted:
                rushes.append({"frame": frame, "target_id": d["target_id"], "lamb_ids": boosted})
        if previous and r["expiries"] > previous["expiries"] and previous["phase"] == 2:
            before = actors[previous["engine_frame"]]
            restored = [i for i, u in living.items() if i in before and before[i]["alive"]
                        and before[i]["rush_multiplier"] > 1.0 and before[i]["rush_target_id"]
                        and u["rush_multiplier"] == 1.0 and u["rush_target_id"] == 0]
            if restored:
                expiries.append({"frame": frame, "restored_lamb_ids": restored})
        previous = r
    return {"warning_frames": warnings, "rush_samples": rushes, "living_lamb_expiries": expiries}, {
        "whistle_warning": bool(warnings), "actual_lamb_rush": bool(rushes),
        "living_lamb_rush_expiry": bool(expiries),
    }


def court_evidence(states, details, actors):
    interrupted, redirects = [], []
    previous = None
    for r in states:
        frame = r["engine_frame"]
        d = details[frame]
        if previous:
            before_frame = previous["engine_frame"]
            bd = details[before_frame]
            before, after = actors[before_frame], actors[frame]
            if (r["interrupted"] > previous["interrupted"] and previous["phase"] in ("warning", "active")
                    and bd["scribe_alive"] and not d["scribe_alive"] and r["phase"] == "idle"
                    and d["affected"] == 0 and d["marked_id"] == 0):
                interrupted.append({"frame": frame, "prior_phase": previous["phase"],
                                    "prior_marked_id": bd["marked_id"], "prior_affected": bd["affected"]})
            if r["phase"] == "active" and r["bailiff_redirects"] > previous["bailiff_redirects"] and d["marked_id"]:
                changed = [i for i,u in after.items() if u["role"] == "bone_bailiff" and u["alive"]
                           and i in before and before[i]["alive"] and before[i]["target_id"] != d["marked_id"]
                           and u["target_id"] == d["marked_id"]]
                if changed:
                    redirects.append({"frame": frame, "marked_id": d["marked_id"], "redirected_bailiff_ids": changed})
        previous = r
    return {"active_or_warning_interruptions": interrupted, "observed_redirects": redirects}, {
        "active_or_warning_interruption": bool(interrupted), "actual_bailiff_redirect": bool(redirects),
    }


def firepot_evidence(rows):
    hits = collections.defaultdict(dict)
    for r in rows:
        if r["type"] == "damage" and r["actor"]["role"] == "road_firepot" and r["amount"] > 0:
            hits[r["engine_frame"], r["actor"]["id"]][r["victim"]["id"]] = {
                "role": r["victim"]["role"], "damage": r["amount"],
                "id": r["victim"]["id"], "team": r["victim"]["team"],
                "position": r["victim"]["p"],
            }
    contacts = []
    for r in rows:
        if r["type"] != "attack" or r["actor"]["role"] != "road_firepot":
            continue
        victims = list(hits[r["engine_frame"], r["actor"]["id"]].values())
        assert all(v["team"] == 0 for v in victims)
        contacts.append({"frame": r["engine_frame"], "actor_id": r["actor"]["id"],
                         "primary_id": r["victim"]["id"], "primary_role": r["victim"]["role"],
                         "positive_damage_victims": victims})
    return {"firepot_contacts": contacts}, {"multi_victim_firepot": any(len(c["positive_damage_victims"]) >= 2 for c in contacts)}


def summarize(rows, route):
    kind, seed, roles, layout_wave = CASES[route]
    start = next(r for r in rows if r["type"] == "route_start")
    assert start["fixture"]["seed"] == seed and start["fixture"]["roles"] == roles and not start["fixture"]["upgrades"]
    assert start["fixture"]["gold"] == 200
    plans = [r for r in rows if r["type"] == "fixture_plan"]
    assert {r["hero"] for r in plans if r["wave"] == 1} == set(roles)
    placements = [r for r in rows if r["type"] == "fixture_placement"]
    verify_layout(rows, placements, layout_wave, roles)
    # Check the actual setup in addition to generic legal-region/nonoverlap checks.
    spec = SPECS[route]
    layout = spec["wave2_layout"] if kind == "road" else spec["layout"]
    for p in placements:
        x,y,w,h = p["legal_region"]
        radius = p["body_radius"]
        fx,fy = layout[p["hero"]]
        intended = [x+radius+(w-2*radius)*fx, y+radius+(h-2*radius)*fy]
        assert math.dist(intended,p["position"]) < 0.05, (intended,p)
    for plan in plans:
        hunt = spec.get("hunt", {}) if plan["wave"] == 1 else {}
        delay = hunt.get(plan["hero"],spec.get("hold" if plan["wave"] == 1 else "wave2_hold",0))
        assert plan["delay"] == delay
        assert plan["mode"] == ("hunt" if plan["hero"] in hunt else "hold" if delay else "assault")
    states = [r for r in rows if r["type"] == "special" and r["kind"] == kind]
    assert states, ("missing actual controller", kind)
    actors = collections.defaultdict(dict)
    for r in rows:
        if r["type"] == "special_actor":
            actors[r["engine_frame"]][r["id"]] = r
    assert actors
    details = {r["engine_frame"]:r for r in rows if r["type"] == "special_detail" and r["kind"] == kind}
    if kind != "road":
        assert set(r["engine_frame"] for r in states) <= set(details)
    transitions, previous = [], None
    for r in states:
        state = {k: r[k] for k in FIELDS[kind]}
        if "phase" in r:
            state["phase"] = r["phase"]
        if previous != state:
            transitions.append({"engine_frame": r["engine_frame"], **state})
            previous = state
    evidence, covered = (whistle_evidence(states, details, actors) if kind == "whistle" else
                         court_evidence(states, details, actors) if kind == "court" else firepot_evidence(rows))
    if kind == "road":
        # A distance from the post-draw snapshot is diagnostic only. Count
        # positive damage victims from the authoritative damage events above.
        for c in evidence["firepot_contacts"]:
            current = actors[c["frame"]]
            primary = current.get(c["primary_id"])
            c["postdraw_other_living_heroes"] = [] if primary is None else [
                {"id":i,"role":u["role"],"distance":math.dist(u["position"],primary["position"])}
                for i,u in current.items() if u["team"]==0 and u["alive"] and i!=c["primary_id"]]
    elif kind == "court":
        openings=[]
        previous=None
        for s in states:
            f=s["engine_frame"]
            if s["phase"]=="active" and previous and previous["phase"]!="active":
                d=details[f]
                before=actors[previous["engine_frame"]]
                after=actors[f]
                openings.append({"frame":f,"marked_id":d["marked_id"],
                    "marked_role":d["marked_role"],"bailiff_targets":[
                        {"id":i,"before":before.get(i,{}).get("target_id"),"after":u["target_id"]}
                        for i,u in after.items() if u["role"]=="bone_bailiff" and u["alive"]]})
            previous=s
        evidence["verdict_openings"]=openings
    # Restrict output growth without losing counts or trigger endpoints.
    if kind == "whistle":
        for key in ("warning_frames", "rush_samples"):
            values = evidence[key]
            evidence[key+"_count"] = len(values)
            evidence[key] = values[:3]+values[-3:] if len(values)>6 else values
    outcome = next(r for r in rows if r["type"] == "natural_result")
    return {"route": route, "kind": kind, "fixture": start["fixture"], "natural_won": outcome["won"],
            "plans": plans, "placements": placements, "transitions": transitions,
            "maxima": {k: max(r[k] for r in states) for k in FIELDS[kind]}, **evidence,
            "coverage": covered, "not_observed": [k for k,v in covered.items() if not v],
            "limits": "Natural F6 combat. Direct legal prep configuration and plan resources, not drag/target UI coverage. Zero triggers are gaps; no human motion acceptance."}


if __name__ == "__main__":
    out = Path(sys.argv[1])
    rows = [json.loads(s) for s in (out/"events.jsonl").read_text().splitlines()]
    report = summarize(rows, sys.argv[2])
    (out/"special123.json").write_text(json.dumps(report, indent=2)+"\n")
    print(json.dumps(report, indent=2))
