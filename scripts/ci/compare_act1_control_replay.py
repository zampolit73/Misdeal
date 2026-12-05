"""Compare two actual Act I clean-profile control runs, never their save UIDs.

This is a diagnostic, not a balance, visual, or deterministic-RNG gate.
A completed divergent trajectory is reported, not converted into a defeat
or an error. Invalid/incomplete evidence is an error.
"""
import argparse
import hashlib
import json
from pathlib import Path
import re

INPUT_KEYS = ("role", "seed", "policy", "boss_plan")


def digest(value):
    return hashlib.sha256(json.dumps(value, sort_keys=True, ensure_ascii=False,
                                     separators=(",", ":")).encode("utf-8")).hexdigest()


def read_control(path):
    raw = Path(path).read_bytes()
    rows = [json.loads(line[len("CONTROL "):]) for line in raw.decode("utf-8").splitlines()
            if line.startswith("CONTROL ")]
    if len(rows) < 3 or any(not isinstance(row, dict) for row in rows):
        raise ValueError(f"{path}: no complete CONTROL transcript")
    if rows[0].get("kind") != "begin" or rows[-1].get("kind") != "summary":
        raise ValueError(f"{path}: missing begin/terminal summary")
    if sum(row.get("kind") == "begin" for row in rows) != 1 or sum(
            row.get("kind") == "summary" for row in rows) != 1:
        raise ValueError(f"{path}: duplicate begin/summary")
    inputs = {key: rows[0][key] for key in INPUT_KEYS}
    if (inputs["role"] not in ("knight", "ranger", "mage")
            or not isinstance(inputs["seed"], int)
            or inputs["policy"] not in ("baseline", "recruit")
            or inputs["boss_plan"] not in ("assault", "staged")):
        raise ValueError(f"{path}: invalid driver configuration")
    for row in rows:
        if (not isinstance(row.get("kind"), str)
                or not isinstance(row.get("frame"), int) or row["frame"] < 0
                or any(row.get(key) != value for key, value in inputs.items())):
            raise ValueError(f"{path}: inconsistent CONTROL row")
    if any(a["frame"] > b["frame"] for a, b in zip(rows, rows[1:])):
        raise ValueError(f"{path}: nonmonotonic process frames")
    profile = rows[0].get("user_data", "")
    if not isinstance(profile, str) or not profile.startswith("/tmp/misdeal-control-"):
        raise ValueError(f"{path}: missing isolated profile")
    summary = rows[-1]
    state = summary.get("state", {})
    if (summary.get("status") != "ended"
            or type(state.get("boss")) is not bool or type(state.get("failed")) is not bool
            or state["boss"] == state["failed"]):
        raise ValueError(f"{path}: not a genuine completed terminal outcome")
    if not any(row["kind"] == "deal" for row in rows) or not any(
            row["kind"] == "battle_result" for row in rows):
        raise ValueError(f"{path}: missing actual choice/battle evidence")
    return {"raw_sha256": hashlib.sha256(raw).hexdigest(), "rows": rows,
            "inputs": inputs, "profile": profile,
            "outcome": "victory" if state["boss"] else "defeat"}


def semantic_rows(rows):
    """Ignore only observer timing/profile and independent periodic debug rows.

    Battle duration ("seconds") is retained separately; HP, actions, choices,
    rewards, build, all state, ordering and actual terminal outcomes remain.
    """
    result, timed, frames = [], [], []
    for row in rows:
        if row["kind"] == "table_debug":
            continue
        data = {k: v for k, v in row.items() if k != "frame"}
        if row["kind"] == "begin":
            data.pop("user_data", None)
        # Godot auto-generated node-name serials are allocation metadata.
        # Authored node names, button text and all selected IDs stay exact.
        if isinstance(data.get("button"), str):
            data["button"] = re.sub(r"^@([^@]+)@\d+$", r"@\1@<generated>", data["button"])
        # Summary duplicates all battle_result rows including their time.
        if row["kind"] == "battle_result":
            data.pop("seconds", None)
        if row["kind"] == "summary":
            data["battle_results"] = [
                {key: value for key, value in battle.items() if key != "seconds"}
                for battle in data["battle_results"]]
        result.append(data)
        timed.append({"kind": row["kind"], "frame": row["frame"],
                      "seconds": row.get("seconds")})
        frames.append(row["frame"])
    return result, timed, frames


def difference(left, right, path="$"):
    """First exact differing JSON leaf, stable across dictionary insertion order."""
    if type(left) is not type(right):
        return {"path": path, "a": left, "b": right}
    if isinstance(left, dict):
        for key in sorted(left.keys() | right.keys()):
            child = f"{path}.{key}"
            if key not in left or key not in right:
                return {"path": child, "missing_a": key not in left,
                        "missing_b": key not in right, "a": left.get(key), "b": right.get(key)}
            found = difference(left[key], right[key], child)
            if found is not None:
                return found
        return None
    if isinstance(left, list):
        for i, (a, b) in enumerate(zip(left, right)):
            found = difference(a, b, f"{path}[{i}]")
            if found is not None:
                return found
        if len(left) != len(right):
            return {"path": f"{path}.length", "a": len(left), "b": len(right)}
        return None
    return None if left == right else {"path": path, "a": left, "b": right}


def first_row_difference(a, b, frames_a, frames_b):
    for i in range(max(len(a), len(b))):
        left = a[i] if i < len(a) else None
        right = b[i] if i < len(b) else None
        found = difference(left, right)
        if found is not None:
            return {"row": i, "kind_a": left["kind"] if left else None,
                    "kind_b": right["kind"] if right else None,
                    "frame_a": frames_a[i] if left else None,
                    "frame_b": frames_b[i] if right else None, **found}
    return None


def compare(a_path, b_path):
    a, b = read_control(a_path), read_control(b_path)
    if a["inputs"] != b["inputs"] or a["profile"] == b["profile"]:
        raise ValueError("replay requires identical configured inputs and distinct clean profiles")
    sa, ta, fa = semantic_rows(a["rows"])
    sb, tb, fb = semantic_rows(b["rows"])
    semantic_diff = first_row_difference(sa, sb, fa, fb)
    timing_diff = first_row_difference(ta, tb, fa, fb)
    return {
        "schema": "misdeal-act1-control-replay-v1",
        "inputs": a["inputs"],
        "outcomes": [a["outcome"], b["outcome"]],
        "decision_trace_equal": semantic_diff is None,
        "observer_timing_equal": timing_diff is None,
        "first_decision_trace_difference": semantic_diff,
        "first_observer_timing_difference": timing_diff,
        "raw_log_sha256": [a["raw_sha256"], b["raw_sha256"]],
        "semantic_sha256": [digest(sa), digest(sb)],
        "semantic_rows": [len(sa), len(sb)],
        "periodic_debug_rows_excluded": [len(a["rows"]) - len(sa), len(b["rows"]) - len(sb)],
        "limits": ("Actual fixed-step headless driver trajectories; excludes profile path, "
                   "process frame counters, generated node-name serials, periodic table_debug and combat seconds from "
                   "semantic comparison; preserves all original logs. Divergence is "
                   "diagnostic, not proof of cause, balance or regression. Equality on a pair "
                   "is not proof of deterministic RNG or human play."),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("original", type=Path)
    parser.add_argument("repeat", type=Path)
    parser.add_argument("report", type=Path)
    args = parser.parse_args()
    result = compare(args.original, args.repeat)
    args.report.write_text(json.dumps(result, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print("ACT1_CONTROL_REPLAY", json.dumps(result, ensure_ascii=False))


if __name__ == "__main__":
    main()
