#!/usr/bin/env python3
"""Fail closed on packed runtime errors; preserve narrowly identified shutdown diagnostics."""
import argparse
import json
from pathlib import Path
import re

ANSI = re.compile(r"\x1b\[[0-?]*[ -/]*[@-~]")
SCRIPT_ERROR = re.compile(r"SCRIPT ERROR|Parse Error|Parser Error|Failed to load script")
LEAK_WARNING = re.compile(
    r"WARNING: ([1-9][0-9]*) ObjectDB instances were leaked at exit \(run with (?:--verbose|`--verbose`) for details\)\.")
RESOURCE_ERROR = re.compile(
    r"ERROR: ([1-9][0-9]*) resources? still in use at exit \(run with (?:--verbose|`--verbose`) for details\)\.")
OBJECT_LOCATION = re.compile(r"\s+at: cleanup \(core/object/object\.cpp:[0-9]+\)")
RESOURCE_LOCATION = re.compile(r"\s+at: clear \(core/io/resource\.cpp:[0-9]+\)")

def completion_index(lines, stage):
    """Require exactly one authentic terminal marker before classifying any teardown."""
    hits = []
    for i, line in enumerate(lines):
        if stage in {"act1", "act2"}:
            if stage == "act1" and line.startswith("CONTROL "):
                row = json.loads(line[8:])
                if row.get("kind") == "summary":
                    state = row.get("state", {})
                    if row.get("status") != "ended" or state.get("boss") is not True or state.get("failed") is not False:
                        raise ValueError("Campaign I terminal state is not a victory")
                    hits.append(i)
            if stage == "act2":
                m = re.fullmatch(r"ACT II natural campaign: ([1-9][0-9]*)/\1 checks; 0 failures", line)
                if m:
                    hits.append(i)
        elif stage == "travel" and re.fullmatch(
                r"TRAVEL II motion: ([1-9][0-9]*)/\1 checks; 0 failures; [1-9][0-9]* cases", line):
            hits.append(i)
        elif stage == "final_five" and re.fullmatch(r"FINAL_FIVE_PACK_RESULT ([1-9][0-9]*) \1 0", line):
            hits.append(i)
        elif stage == "travel_batch02" and re.fullmatch(r"TRAVEL_BATCH02_PACK_RESULT ([1-9][0-9]*) \1 0 cases=217", line):
            hits.append(i)
        elif stage == "raw" and re.fullmatch(r"RAW_RUNTIME_RESULT ([1-9][0-9]*) \1 0", line):
            hits.append(i)
    if len(hits) != 1:
        raise ValueError(f"{stage}: missing or duplicate successful completion marker")
    return hits[0]

def inspect(log, stage):
    lines = [ANSI.sub("", l) for l in log.splitlines()]
    if any(SCRIPT_ERROR.search(l) for l in lines):
        raise ValueError("Engine parse/script error")
    done = completion_index(lines, stage)
    diagnostics = []
    # Only campaign drivers have documented teardown diagnostics. From their
    # terminal marker onward accept just blank lines and exact message/location
    # pairs. An unrelated runtime error or misplaced shutdown message still fails.
    if stage in {"act1", "act2", "final_five"}:
        tail = [(i, l) for i, l in enumerate(lines[done + 1:], done + 1) if l.strip()]
        j = 0
        while j < len(tail):
            i, line = tail[j]
            kind = "objectdb"
            m = LEAK_WARNING.fullmatch(line)
            location = OBJECT_LOCATION
            if not m:
                kind = "resource_in_use"
                m = RESOURCE_ERROR.fullmatch(line) if stage in {"act1", "act2"} else None
                location = RESOURCE_LOCATION
            if not m or j + 1 >= len(tail) or not location.fullmatch(tail[j + 1][1]):
                raise ValueError(f"Unexpected post-completion output on line {i+1}: {line}")
            diagnostics.append({"kind": kind, "count": int(m[1]), "line": i+1, "message": line})
            j += 2
    for i, line in enumerate(lines):
        if line.lstrip().startswith("ERROR:") and not any(d["line"] == i+1 for d in diagnostics):
            raise ValueError(f"Unexpected runtime error on line {i+1}: {line}")
        if (LEAK_WARNING.fullmatch(line) or RESOURCE_ERROR.fullmatch(line)) and not any(d["line"] == i+1 for d in diagnostics):
            raise ValueError(f"Unexpected teardown diagnostic on line {i+1}")
    return {"stage": stage, "functional_gate": "PASS", "completion_line": done+1,
            "shutdown_status": "OPEN" if diagnostics else "NO_OBSERVED_DIAGNOSTIC",
            "shutdown_diagnostics": diagnostics}

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--stage", choices=("raw", "travel", "act1", "act2", "final_five", "travel_batch02"), required=True)
    parser.add_argument("--log", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    try:
        result = inspect(args.log.read_text(encoding="utf-8"), args.stage)
    except (ValueError, OSError) as exc:
        parser.exit(1, f"{args.stage}: {exc}\n")
    args.output.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    for item in result["shutdown_diagnostics"]:
        print(f"{args.stage}: OPEN teardown issue: {item['message']}")
    print(f"{args.stage}: functional gate PASS; shutdown_status={result['shutdown_status']}")

if __name__ == "__main__":
    main()
