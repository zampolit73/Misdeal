#!/usr/bin/env python3
"""Strict actual mounted Reward checkpoint gate; synthetic and natural evidence separate."""
import hashlib
import json
import sys
from pathlib import Path

MODES = ("major_upgrade", "normal_loot", "elite_artifact", "death_wager", "bonus_upgrade")
ROUTES = {"exact": ("direct", "immediate", "legacy", "auto", "pause"),
          "ordinary": ("direct", "auto", "pause")}
NATURAL = ("knight-29211-recruit-7", "knight-29203-recruit-7",
           "knight-29402-recruit-7", "knight-29718-recruit-7")
DOMAINS = {"campaign", "reward", "combat"}
CHECKS = 0


def check(value, reason):
    global CHECKS
    CHECKS += 1
    if not value:
        raise AssertionError(reason)


def log(path):
    content = path.read_text()
    # New checkpoint gate: even shutdown engine errors are rejected.
    errors = [x for x in content.splitlines() if x.startswith("ERROR:")]
    check(not errors and "SCRIPT ERROR" not in content and "Parse Error" not in content,
          f"{path}: {errors[:3]}")
    return content, hashlib.sha256(path.read_bytes()).hexdigest()


def markers(content, key):
    return [json.loads(x[len(key)+1:]) for x in content.splitlines() if x.startswith(key+" ")]


def one(content, key):
    rows = markers(content, key)
    check(len(rows) == 1, f"{key}: expected single receipt, got {len(rows)}")
    return rows[0]


def choice(row, mode, exact):
    r = row["choice"]
    check(row["mode"] == mode and row["exact"] is exact and row["checks"] >= 7, "identity")
    check(r["scene"].endswith("/reward.tscn") and r["phase"] == mode, "wrong phase/scene")
    state = r["state"]
    check(state["active_card_id"] and state["last_battle_won"] and state["hero_current_hp"]["mage"] == 77,
          "missing wounded mounted party")
    check(set(r["rng"]) == (DOMAINS if exact else set()), "wrong RNG scope")
    check(all(isinstance(v, str) and -(2**63) <= int(v) < 2**63 for v in r["rng"].values()),
          "invalid exact int64 state")
    opts = [x for x in row["options"] if x]
    check(bool(opts) and len(set(opts)) == len(opts), "missing or duplicate choices")
    if mode in ("major_upgrade", "bonus_upgrade"):
        check(opts == state["current_"+("major" if mode=="major_upgrade" else "bonus")+"_upgrade_offer_ids"],
              "cached upgrade order differs")
    if mode == "death_wager":
        check("artifact:"+state["pending_wager_artifact_id"] in opts, "wager artifact differs")


def final(row, exact):
    r = row["final"]
    s = r["state"]
    check(r["scene"].endswith("/table.tscn") and r["phase"] == "" and
          s["cards_resolved"] == 1 and not s["active_card_id"] and bool(s["current_offer_ids"]),
          "missing resolved actual next deal")
    check(set(r["rng"]) == (DOMAINS if exact else set()), "final RNG scope")


def same(a, b, keys):
    check(all(a[k] == b[k] for k in keys), "exact receipt mismatch: "+str(keys))


def fixture(root):
    records = []
    for mode in MODES:
        for scope, routes in ROUTES.items():
            exact = scope == "exact"
            ref = None
            for route in routes:
                content, sha = log(root/"reward"/f"{mode}-{route}-{scope}.log")
                row = one(content, "REWARD_CHECKPOINT_PASS")
                check(row["route"] == route, "wrong route")
                choice(row, mode, exact)
                final(row, exact)
                if ref is None:
                    ref = row
                elif exact:
                    same(ref, row, ("options", "choice", "final"))
                records.append(dict(row, log_sha256=sha))
            wc, ws = log(root/"cold"/f"{mode}-cold_write-{scope}.log")
            rc, rs = log(root/"cold"/f"{mode}-cold_read-{scope}.log")
            w, r = one(wc, "REWARD_COLD_WRITE"), one(rc, "REWARD_CHECKPOINT_PASS")
            choice(w, mode, exact)
            choice(r, mode, exact)
            final(r, exact)
            same(w, r, ("options", "choice"))
            if exact:
                same(ref, r, ("options", "choice", "final"))
            records.append(dict(w, route="cold_write", log_sha256=ws))
            records.append(dict(r, log_sha256=rs))
    return records


def natural(root):
    result = []
    for case in NATURAL:
        arms = []
        for route in ("direct", "early"):
            content, sha = log(root/"natural"/f"{case}-{route}.log")
            proofs = markers(content, "NATURAL_REWARD_CHECKPOINT")
            check([r["kind"] for r in proofs] == ["victory", "mounted"], "missing actual reward boundaries")
            a,b = proofs
            check(a["phase"] == b["phase"] in ("normal_loot", "major_upgrade"), "actual phase mismatch")
            check(a["receipt"]["state"]["active_card_id"] == b["receipt"]["state"]["active_card_id"], "wrong target")
            check(a["receipt"]["state"]["hero_current_hp"] == b["receipt"]["state"]["hero_current_hp"] and
                  a["receipt"]["state"]["gold"] == b["receipt"]["state"]["gold"], "HP/gold changed on mount")
            check(all(r["receipt"]["rng"]["states"].keys() == DOMAINS for r in proofs), "missing gameplay streams")
            for r in proofs:
                check(all(-(2**63)<=int(r[k])<2**63 for k in ("disk_cosmetic","live_cosmetic")), "missing cosmetic diagnostic")
            check(content.count("NATURAL_REWARD_EARLY leave") == content.count("NATURAL_REWARD_EARLY continue") == int(route=="early"), "wrong early Main Continue path")
            ctrl=markers(content, "CONTROL")
            terminal=[r for r in ctrl if r["kind"]=="summary"]
            check(len(terminal)==1 and terminal[0]["status"]=="ended", "nonterminal run")
            summary={k:v for k,v in terminal[0].items() if k!="frame"}
            trial=markers(content, "BATTERY_TRIAL")
            for kind in ("battle_result","resume_leave","resume_return"):
                tp=[r for r in trial if r["kind"]==kind]
                check(len(tp)==1 and tp[0]["save"]["phase"]==a["phase"], "raw trial phase changed or absent: "+kind)
            rng=markers(content,"BATTERY_RNG_RECEIPT")
            check(len(rng)>10, "missing full gameplay RNG trajectory")
            # Ignore only the separately recorded cosmetic values, which are
            # not gameplay draws; every state field, plan, journal, RNG receipt
            # and terminal outcome must match exactly across actual routes.
            gameplay=[{k:v for k,v in r.items() if k not in ("disk_cosmetic","live_cosmetic")} for r in proofs]
            arms.append({"proof":gameplay,"rng":rng,"summary":summary,
                         "prep":markers(content,"BATTERY_PREP"),"journal":markers(content,"BATTERY_PREP_JOURNAL"),
                         "sha256":sha,"cosmetic":[[r["disk_cosmetic"],r["live_cosmetic"]] for r in proofs],
                         "known_exit_resource_errors":[x for x in content.splitlines() if x.startswith("ERROR:") and "resources still in use at exit" in x]})
        same(arms[0],arms[1],("proof","rng","summary","prep","journal"))
        result.append({"case":case,"arms":arms})
    return result


if __name__ == "__main__":
    root,out=map(Path,sys.argv[1:])
    robust=fixture(root)
    real=natural(root)
    result={"fixtures":robust,"natural":real,"verifier_checks":CHECKS,
            "fixture_checks":sum(r["checks"] for r in robust)}
    out.write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n")
    print("REWARD_CHECKPOINT_GATE",len(robust),"fixture processes",len(real),"natural pairs",
          result["fixture_checks"],"in-engine fixture checks",CHECKS,"verifier checks")
