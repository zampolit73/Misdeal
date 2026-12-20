"""DARK FORGE 3.0. One scoped work packet per diff, independent of agent count."""
from collections import defaultdict
from fnmatch import fnmatchcase
from functools import lru_cache
import json
from pathlib import Path
import re
import subprocess
import time

import context
from performance import plan

MEMORY = Path(__file__).with_name("memory.json")
LIMIT = 10


def validate(data, tracked=None):
    seen = set()
    if data["version"] != 1 or not data["creator"].strip():
        raise ValueError("invalid memory header")
    for section, fields in (("art", ("keep", "avoid")), ("incidents", ("cause", "fix", "prevent"))):
        for rule in data[section]:
            key = rule["id"]
            if key in seen or not re.fullmatch("[a-z0-9-]+", key):
                raise ValueError("invalid or duplicate memory ID")
            seen.add(key)
            if not all(isinstance(rule[k], str) and rule[k].strip() for k in (*fields, "source")):
                raise ValueError("incomplete memory")
            if tracked is not None and rule["source"] not in tracked:
                raise ValueError("missing evidence source: " + rule["source"])
            for key in ("checks", "match"):
                if not isinstance(rule[key], list) or not rule[key] or not all(
                        isinstance(item, str) and item.strip() for item in rule[key]):
                    raise ValueError("empty memory field")
    return data


@lru_cache(maxsize=1)
def memory():
    return validate(json.loads(MEMORY.read_text(encoding="utf-8")))


def applies(path, pattern):
    # Include directory reservations but never treat user paths as globs.
    if path.endswith(".md"):
        return False
    prefix = pattern.split("*", 1)[0]
    return fnmatchcase(path, pattern) or prefix.startswith(path + "/")


def recall(paths):
    return [r for section in ("art", "incidents") for r in memory()[section]
            if any(applies(p, mask) for p in paths for mask in r["match"])]


def lead(p):
    if p.startswith(("tools/dark_forge/", "scripts/ci/", ".github/", "tests/", "docs/")):
        return "qa"
    if p.startswith(("scripts/ui/", "assets/ui/", "scenes/ui/")):
        return "ui"
    if p.startswith(("scripts/audio/", "assets/audio/")):
        return "audio"
    if p.startswith(("tools/table_3d/", "scripts/qa/dealer", "shaders/")):
        return "technical-artist"
    if p.startswith("assets/"):
        return "artist"
    return "developer"


def route(paths, risks=(), gates=()):
    rules = recall(paths)
    required = sorted(set(gates).union(*(r["checks"] for r in rules)))
    result = plan(paths, risks, required)
    result["memory"] = [r["id"] for r in rules]
    return result


def chunks(paths, limit):
    if not 1 <= limit <= LIMIT:
        raise ValueError("batch size must be between 1 and 10")
    groups = defaultdict(list)
    for p in dict.fromkeys(paths):
        family = (lead(p), str(Path(p).parent), Path(p).suffix,
                  tuple(r["id"] for r in recall([p])))
        groups[family].append(p)
    for (role, _, _, _), items in groups.items():
        for start in range(0, len(items), limit):
            yield role, items[start:start+limit]


def prepare(index, paths, risks=(), gates=(), limit=10):
    """Resolve reverse references once for an entire batch including all tests."""
    files = set(index["files"])
    targets = set()
    unknown = []
    for path in sorted(set(paths)):
        hits = {path} if path in files else {f for f in files if f.startswith(path + "/")}
        if not hits:
            unknown.append(path)
        targets.update(hits)
    reverse = defaultdict(set)
    for src, links in index["links"].items():
        for dest in links:
            reverse[dest].add(src)
    reach = set(targets)
    queue = list(targets)
    while queue:
        for caller in reverse[queue.pop()]:
            if caller not in reach:
                reach.add(caller)
                queue.append(caller)
    tests = sorted(p for p in reach if p.startswith("tests/unit/") and p.endswith(".gd"))
    safety = route(paths, risks, gates)
    singles = [route([p], risks, gates) for p in paths]
    safety["checks"] = sorted(set(safety["checks"]).union(*(r["checks"] for r in singles)))
    if any(r["mode"] == "FULL" for r in singles):
        safety["mode"] = "FULL"
    if unknown or not paths:
        safety["mode"] = "FULL"
        safety["checks"] = sorted(set(safety["checks"]) | {"regression", "integration", "campaign"})
    batches = [dict(lead=role, pilot=items[0], after_pilot=items[1:],
                    memory=route(items)["memory"]) for role, items in chunks(paths, limit)]
    return dict(revision=index["revision"], plan=safety, unmatched=unknown,
                consumers=len(reach-targets), tests=tests, batches=batches,
                guidance=recall(paths), budget=dict(max_items=limit, active_writers=1,
                additional_agents=0, index_builds_at_most=1),
                final="Run all required gates on the complete diff. Never infer PASS from this packet.")


def audit(index, packet, root=context.ROOT):
    """Inspect committed items. A broken pilot stops its series. No target code runs."""
    if packet["revision"] != index["revision"]:
        raise ValueError("stale packet")
    files = set(index["files"])
    checked = []
    for batch in packet["batches"]:
        for item in (batch["pilot"], *batch["after_pilot"]):
            if item not in files:
                raise ValueError("expected a tracked file: " + item)
            # Read only the requested object, including in a sparse checkout.
            data = subprocess.check_output(["git", "show", index["revision"]+":"+item], cwd=root)
            if not data:
                raise ValueError("empty item: " + item)
            if item.endswith((".gd", ".tscn", ".tres", ".gdshader", ".json", ".py")):
                text = data.decode("utf-8-sig")
                if re.search(r"^(?:<<<<<<< |>>>>>>> )", text, re.M):
                    raise ValueError("conflict marker in " + item)
                if item.endswith(".json"):
                    json.loads(text)
                if item.endswith(".py"):
                    compile(text, item, "exec")
            if item.endswith(".png") and not data.startswith(b"\x89PNG\r\n\x1a\n"):
                raise ValueError("bad PNG: " + item)
            checked.append(item)
    return checked


def focused(packet, godot, root=context.ROOT):
    """Optional quick feedback. Never used as a substitute for full CI."""
    def git(*args):
        return subprocess.check_output(["git", *args], cwd=root, text=True).strip()
    if git("rev-parse", "HEAD") != packet["revision"] or git("status", "--porcelain"):
        raise ValueError("commit changes and rebuild the batch before focused tests")
    if not subprocess.check_output([godot, "--version"], text=True).startswith("4.7."):
        raise ValueError("requires Godot 4.7.x")
    tests = packet["tests"]
    full = packet["plan"]["mode"] == "FULL" or not tests or len(tests) > LIMIT
    selected = ["-gdir=res://tests/unit"] if full else ["-gtest=res://"+p for p in tests]
    cmd = [godot, "--headless", "--path", ".", "-s", "res://addons/gut/gut_cmdln.gd",
           *selected, "-gconfig=", "-gexit", "-glog=1"]
    raw = subprocess.check_output(cmd, cwd=root, text=True, stderr=subprocess.STDOUT, timeout=480)
    text = re.sub(r"\x1b\[[0-9;]*m", "", raw)
    runs = re.search(r"(?m)^Tests\s+(\d+)\s*$", text)
    passed = re.search(r"(?m)^Passing Tests\s+(\d+)\s*$", text)
    if ("All tests passed!" not in text or not runs or not passed or runs[1] != passed[1]
            or int(runs[1]) < (614 if full else len(tests))
            or re.search("SCRIPT ERROR|Parse Error|Ignoring script|Failed to load script", text)
            or (not full and any(Path(p).name not in text for p in tests))):
        raise ValueError("incomplete focused GUT run, inspect project with full CI")
    return dict(full=full, count=int(runs[1]))


def benchmark(index, paths):
    """Compare identical work, excluding the shared source index from both samples."""
    start = time.perf_counter()
    single = [prepare(index, [p]) for p in paths]
    split = time.perf_counter()
    combined = prepare(index, paths)
    end = time.perf_counter()
    if set(combined["tests"]) != {t for p in single for t in p["tests"]}:
        raise ValueError("batch dropped candidate tests")
    return dict(items=len(paths), single_ms=round((split-start)*1000, 2),
                batch_ms=round((end-split)*1000, 2), tests=len(combined["tests"]),
                repeated_rules=sum(len(p["guidance"]) for p in single),
                unique_rules=len(combined["guidance"]))


def ci(index, base, out, root=context.ROOT):
    """Precompute a work packet concurrently with Smart QA. Keep evidence separate."""
    validate(memory(), set(index["files"]))
    import visual
    reference = json.loads(MEMORY.with_name("reference.json").read_text(encoding="utf-8"))
    if len(reference["scenes"]) < 10 or not re.fullmatch("[a-f0-9]{40}", reference["revision"]):
        raise ValueError("incomplete visual reference")
    for sample in reference["scenes"].values():
        visual.compare(sample, sample)
    for rule in recall_all():
        if "anchor" in rule:
            source = subprocess.check_output(
                ["git", "show", index["revision"]+":"+rule["source"]], cwd=root)
            if rule["anchor"].encode() not in source:
                raise ValueError("stale decision: "+rule["id"])
    paths = []
    if base and re.fullmatch("[0-9a-f]{40}", base) and base != "0"*40:
        paths = subprocess.check_output(["git", "diff", "--no-renames", "--name-only", "-z",
                                         base, index["revision"]], cwd=root).decode().strip("\0").split("\0")
    paths = [p for p in paths if p and p != "docs/forge/board.json"]
    if paths:
        packet = prepare(index, paths)
        out.write_text(json.dumps(packet, ensure_ascii=False, indent=2))
        print("FORGE_BATCH", packet["plan"], len(paths), "paths", len(packet["tests"]), "candidate tests")
    else:
        out.write_text(json.dumps(dict(revision=index["revision"], action="check_scope", plan="FULL")))
    import wager
    if any(p in wager.FILES or p == "tools/dark_forge/wager.py" for p in paths):
        wager.assess(committed=True)
    if not paths or not any(p.startswith("tools/dark_forge/") for p in paths):
        return
    sample = sorted(p for p in index["files"] if p.startswith("scripts/ui/") and p.endswith(".gd"))[:10]
    if sample:
        packet = prepare(index, sample)
        print("FORGE_PILOT_STATIC", len(audit(index, packet, root)), "files")
        print("FORGE_BENCHMARK", json.dumps(benchmark(index, sample)))


def recall_all():
    return memory()["art"] + memory()["incidents"]
