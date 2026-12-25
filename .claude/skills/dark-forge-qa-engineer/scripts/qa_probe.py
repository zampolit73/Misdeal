#!/usr/bin/env python3
"""DARK FORGE sample QA event integrity probe (stdlib only).

This checks completion-log consistency and optional example quality thresholds.
It DOES NOT run, inspect, or test the game itself.

Exit 0: input is valid and no evaluated policy violations.
Exit 1: input is valid, but evaluated policy thresholds were violated.
Exit 2: invalid input or policy (no meaningful gate evaluation).
Exit 3: valid input, but a requested policy check lacks sufficient data.
"""
from __future__ import annotations

import argparse
import json
import math
import os
import sys
import tempfile
from collections import Counter
from pathlib import Path
from typing import Any

RESULTS = {"victory", "defeat", "aborted"}
POLICY_KEYS = {"min_runs_for_rate", "max_softlocks", "max_crashes", "min_win_rate", "max_win_rate"}


def strict_object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"Duplicate JSON key: {key}")
        result[key] = value
    return result


def finite_number(value):
    number = float(value)
    if not math.isfinite(number):
        raise ValueError("Non-finite JSON number")
    return number


def reject_constant(value):
    raise ValueError(f"Non-standard JSON constant: {value}")


def strict_loads(raw: str):
    return json.loads(raw, parse_constant=reject_constant, parse_float=finite_number,
                      object_pairs_hook=strict_object)


def _valid_int(x: Any, minimum: int) -> bool:
    return type(x) is int and x >= minimum


def load_policy(path: Path | None) -> tuple[dict[str, Any], list[str]]:
    if path is None:
        return {}, []
    try:
        policy = strict_loads(path.read_text(encoding="utf-8"))
    except (OSError, UnicodeError, ValueError) as exc:
        return {}, [f"POLICY_READ_ERROR: {exc}"]
    if not isinstance(policy, dict):
        return {}, ["POLICY_INVALID: top level must be a JSON object"]
    errors = []
    for key in policy:
        if key not in POLICY_KEYS:
            errors.append(f"POLICY_UNKNOWN_KEY: {key}")
    for key, min_v in (("min_runs_for_rate", 1), ("max_softlocks", 0), ("max_crashes", 0)):
        if key in policy and not _valid_int(policy[key], min_v):
            errors.append(f"POLICY_INVALID_{key}: expected integer >= {min_v}")
    for key in ("min_win_rate", "max_win_rate"):
        if key in policy and (type(policy[key]) not in (float, int) or not 0 <= policy[key] <= 1):
            errors.append(f"POLICY_INVALID_{key}: expected number in [0,1]")
    lo, hi = policy.get("min_win_rate"), policy.get("max_win_rate")
    if type(lo) in (float, int) and type(hi) in (float, int) and lo > hi:
        errors.append("POLICY_INVERTED_WIN_RATE")
    return policy, errors


def parse_events(path: Path) -> tuple[list[dict[str, Any]], list[str]]:
    try:
        lines = path.read_text(encoding="utf-8").splitlines()
    except (OSError, UnicodeError) as exc:
        return [], [f"EVENTS_READ_ERROR: {exc}"]
    records, errors = [], []
    for number, line in enumerate(lines, 1):
        if not line.strip():
            continue
        try:
            event = strict_loads(line)
        except ValueError as exc:
            errors.append(f"LINE_{number}: INVALID_JSON {exc}")
            continue
        if not isinstance(event, dict):
            errors.append(f"LINE_{number}: EXPECTED_OBJECT")
            continue
        rid, seq, kind = event.get("run_id"), event.get("seq"), event.get("type")
        if not isinstance(rid, str) or not rid.strip():
            errors.append(f"LINE_{number}: INVALID_RUN_ID")
            continue
        if not _valid_int(seq, 1):
            errors.append(f"LINE_{number}: INVALID_SEQ")
            continue
        if not isinstance(kind, str) or not kind.strip():
            errors.append(f"LINE_{number}: INVALID_EVENT_TYPE")
            continue
        records.append({**event, "_source_line": number})
    if not records:
        errors.append("NO_VALID_EVENTS: event log is empty or unreadable")
    return records, errors


def analyze(events: list[dict[str, Any]], policy: dict[str, Any],
            input_errors: list[str] | None = None) -> dict[str, Any]:
    errors: list[str] = []
    warnings: list[str] = []
    failures: list[str] = []
    checks: list[dict[str, Any]] = []
    runs: dict[str, dict[str, Any]] = {}
    counters = Counter()

    for event in events:
        rid, seq, kind, line = (event[k] for k in ("run_id", "seq", "type", "_source_line"))
        if rid not in runs:
            runs[rid] = {"started": False, "ended": False, "last_seq": 0, "result": None}
        run = runs[rid]
        if seq <= run["last_seq"]:
            errors.append(f"LINE_{line}: NON_MONOTONIC_SEQ run_id={rid}")
        if run["last_seq"] == 0 and (seq != 1 or kind != "run_started"):
            errors.append(f"LINE_{line}: FIRST_EVENT_MUST_BE_RUN_STARTED_SEQ_1 run_id={rid}")
        run["last_seq"] = max(seq, run["last_seq"])

        if run["ended"]:
            errors.append(f"LINE_{line}: EVENT_AFTER_RUN_END run_id={rid}")
            continue

        if kind == "run_started":
            if run["started"]:
                errors.append(f"LINE_{line}: DUPLICATE_START run_id={rid}")
            if type(event.get("seed")) is not int:
                errors.append(f"LINE_{line}: INVALID_SEED run_id={rid}")
            run["started"] = True
        elif not run["started"]:
            errors.append(f"LINE_{line}: EVENT_BEFORE_START run_id={rid}")

        if kind == "run_ended":
            result, duration = event.get("result"), event.get("duration_s")
            if not isinstance(result, str) or result not in RESULTS:
                errors.append(f"LINE_{line}: INVALID_RESULT run_id={rid}")
                result = None  # invalid containers must never reach Counter
            if type(duration) not in (int, float) or not 0 <= duration < float("inf"):
                errors.append(f"LINE_{line}: INVALID_DURATION run_id={rid}")
            run["result"] = result
            run["ended"] = True
        elif kind == "softlock_detected":
            counters["softlocks"] += 1
        elif kind == "crash_detected":
            counters["crashes"] += 1

    for rid, run in runs.items():
        if not run["started"]:
            errors.append(f"RUN_{rid}: MISSING_START")
        if not run["ended"]:
            errors.append(f"RUN_{rid}: MISSING_TERMINAL_EVENT")

    outcomes = Counter(run["result"] for run in runs.values() if run["ended"])
    decided = outcomes["victory"] + outcomes["defeat"]
    rate = outcomes["victory"] / decided if decided else None
    summary = {
        "runs": len(runs),
        "completed_runs": sum(r["ended"] for r in runs.values()),
        "decided_runs": decided,
        "victories": outcomes["victory"],
        "defeats": outcomes["defeat"],
        "aborted": outcomes["aborted"],
        "win_rate_decided": rate,
        "softlocks_reported": counters["softlocks"],
        "crashes_reported": counters["crashes"],
    }

    errors = list(input_errors or []) + errors
    requested = [key for key in sorted(policy) if key != "min_runs_for_rate"]
    if errors:
        checks = [{"name": key, "result": "NOT RUN", "reason": "invalid input or policy"}
                  for key in requested]
    else:
        for key, counter_key in (("max_softlocks", "softlocks_reported"), ("max_crashes", "crashes_reported")):
            if key in policy:
                failed = summary[counter_key] > policy[key]
                checks.append({"name": key, "result": "FAIL" if failed else "PASS",
                               "actual": summary[counter_key], "threshold": policy[key]})
                if failed:
                    failures.append(f"THRESHOLD_{key}: {summary[counter_key]} > {policy[key]}")
        if "min_win_rate" in policy or "max_win_rate" in policy:
            minimum = policy.get("min_runs_for_rate", 30)
            if decided < minimum:
                warnings.append(f"INSUFFICIENT_SAMPLE_RATE_NOT_EVALUATED: decided_runs={decided}, required={minimum}")
                checks.extend({"name": key, "result": "NOT RUN", "reason": "insufficient decided runs",
                               "sample_size": decided, "minimum": minimum}
                              for key in ("min_win_rate", "max_win_rate") if key in policy)
            else:
                for key in ("min_win_rate", "max_win_rate"):
                    if key in policy:
                        passed = rate >= policy[key] if key == "min_win_rate" else rate <= policy[key]
                        checks.append({"name": key, "result": "PASS" if passed else "FAIL",
                                       "actual": rate, "threshold": policy[key], "sample_size": decided})
                if "min_win_rate" in policy and rate < policy["min_win_rate"]:
                    failures.append(f"BELOW_MIN_WIN_RATE: {rate:.4f} < {policy['min_win_rate']}")
                if "max_win_rate" in policy and rate > policy["max_win_rate"]:
                    failures.append(f"ABOVE_MAX_WIN_RATE: {rate:.4f} > {policy['max_win_rate']}")
    incomplete = any(check["result"] == "NOT RUN" for check in checks)
    policy_status = ("NOT_EVALUATED" if errors else "FAIL" if failures else
                     "INCOMPLETE" if incomplete else "PASS" if checks else "NOT_REQUESTED")
    status = ("INVALID_INPUT" if errors else "POLICY_FAILED" if failures else
              "POLICY_INCOMPLETE" if incomplete else "POLICY_PASSED" if checks else "LOG_VALID")
    return {"status": status, "policy_status": policy_status, "policy_checks": checks,
            "summary": summary, "errors": errors, "policy_failures": failures, "warnings": warnings,
            "limitation": "Verifies supplied log integrity/policy only; does not execute game or validate event truth."}


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--events", type=Path, required=True, help="JSON Lines run events")
    ap.add_argument("--policy", type=Path, help="optional policy JSON")
    ap.add_argument("--out", type=Path, help="optional destination report JSON")
    args = ap.parse_args(argv)

    if args.out:
        for source in (args.events, args.policy):
            if source is not None and (args.out.resolve() == source.resolve()
                                      or (args.out.exists() and source.exists() and args.out.samefile(source))):
                ap.error("--out must not overwrite input events or policy (including links)")
        if args.out.is_symlink():
            ap.error("--out must not be a symlink")

    policy, policy_errors = load_policy(args.policy)
    events, parse_errors = parse_events(args.events)
    report = analyze(events, policy, input_errors=policy_errors + parse_errors)
    report["input"] = {"events": str(args.events), "policy": str(args.policy) if args.policy else None}
    raw = json.dumps(report, ensure_ascii=False, indent=2, allow_nan=False) + "\n"
    if args.out:
        temporary = None
        try:
            args.out.parent.mkdir(parents=True, exist_ok=True)
            fd, name = tempfile.mkstemp(prefix=".qa-report-", suffix=".json", dir=args.out.parent)
            temporary = Path(name)
            with os.fdopen(fd, "w", encoding="utf-8") as output:
                output.write(raw)
            os.replace(temporary, args.out)
        except OSError as exc:
            print(f"Cannot write report: {exc}", file=sys.stderr)
            return 2
        finally:
            if temporary is not None:
                temporary.unlink(missing_ok=True)
    print(raw)
    if report["errors"]:
        return 2
    if report["policy_failures"]:
        return 1
    return 3 if report["policy_status"] == "INCOMPLETE" else 0


if __name__ == "__main__":
    raise SystemExit(main())
