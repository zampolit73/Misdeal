"""Natural special ability coverage: missing triggers are explicit, not fabricated successes."""
import collections
import json
import sys
from pathlib import Path

CASES = {"shepherd_duo_hold":"whistle","shepherd_mage_hold":"whistle","theatre_hunt":"threads","crossing_hold":"crossing","court_hunt":"court","court_duo_hold":"court","scout_hunt":"road","firepot_duo_hold":"road","firepot_trio_hold":"road"}
FIELDS = {"whistle": ("warnings","rushes","expiries"),
          "threads": ("connected","broken","master_death_breaks"),
          "crossing": ("warnings","surges","units_pushed","slow_resets"),
          "court": ("warnings","verdicts","interrupted","bailiff_redirects")}


def summarize(rows, route):
    kind = CASES[route]
    plans = [r for r in rows if r["type"] == "fixture_plan"]
    start = next(r for r in rows if r["type"] == "route_start")
    assert sorted(r["hero"] for r in plans) == sorted(start["fixture"]["roles"]), plans
    assert not start["fixture"]["upgrades"]
    special = [r for r in rows if r["type"] == "special" and r["kind"] == kind]
    assert special, ("missing actual controller",kind)
    actors = [r for r in rows if r["type"] == "special_actor"]
    assert actors
    details = [r for r in rows if r["type"] == "special_detail" and r["kind"] == kind]
    if kind != "road":
        assert details, kind
    transitions = []
    keys = FIELDS.get(kind, ("objective_recovered","trap_hits","banner_peak","wave"))
    previous = None
    for r in special:
        state = {k:r[k] for k in keys}
        if "phase" in r:
            state["phase"] = r["phase"]
        if state != previous:
            transitions.append({"engine_frame":r["engine_frame"],**state})
            previous = state
    maxima = {k:max(r[k] for r in special) for k in keys}
    strikes = [r for r in rows if r["type"] == "attack" and r["actor"]["role"] == "road_firepot"]
    victims = collections.defaultdict(set)
    for r in rows:
        if r["type"] == "damage" and r["actor"]["role"] == "road_firepot" and r["amount"] > 0:
            victims[r["engine_frame"],r["actor"]["id"]].add(r["victim"]["id"])
    splash = [{"frame":r["engine_frame"],"victims":len(victims[r["engine_frame"],r["actor"]["id"]])} for r in strikes]
    coverage = {
      "whistle": lambda: {k:maxima[k]>0 for k in ("warnings","rushes","expiries")},
      "threads": lambda: {"master_death_break":maxima["master_death_breaks"]>0,
          "living_link_before_master_death": any(r["master_alive"] and r["live_links"] for r in details) and maxima["master_death_breaks"]>0},
      "crossing": lambda: {k:maxima[k]>0 for k in ("units_pushed","slow_resets")},
      "court": lambda: {k:maxima[k]>0 for k in ("interrupted","bailiff_redirects")},
      "road": lambda: {"scout_intercept":bool(maxima["objective_recovered"])} if route=="scout_hunt" else {"multi_victim_firepot":any(s["victims"]>=2 for s in splash)}
    }[kind]()
    result = next(r for r in rows if r["type"]=="natural_result")
    return {"route":route,"kind":kind,"natural_won":result["won"],"plans":plans,
      "maxima":maxima,"transitions":transitions,"coverage":coverage,
      "not_observed":[k for k,v in coverage.items() if not v],
      "firepot_contacts":splash,
      "rush_actor_samples":sum(r["alive"] and r["rush_multiplier"]>1 for r in actors),
      "slowed_actor_samples":sum(r["alive"] and r["wave_multiplier"]<1 for r in actors),
      "linked_live_samples":sum(len(r.get("live_links",[])) for r in details),
      "limits":"Observational capture. Zero triggers remain unverified; no human motion acceptance."}


if __name__ == "__main__":
    out=Path(sys.argv[1])
    rows=[json.loads(s) for s in (out/"events.jsonl").read_text().splitlines()]
    report=summarize(rows,sys.argv[2])
    (out/"special110.json").write_text(json.dumps(report,indent=2)+"\n")
    print(json.dumps(report,indent=2))
