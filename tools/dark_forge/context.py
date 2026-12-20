"""Read-only, revision-pinned Godot reference index. Never a test allow-list."""
import json
import re
import subprocess
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
GLOBS = ("*.gd", "*.tscn", "*.tres", "*.gdshader", "*.gdshaderinc", "project.godot")
SCHEMA = 1


def references(root, revision, selector):
    # git grep against a tree also works in the coordination job's sparse checkout.
    cmd = ["git", "grep", "-Izo", *selector, revision, "--", *GLOBS]
    search = subprocess.run(cmd, cwd=root, capture_output=True)
    if search.returncode not in (0, 1):
        search.check_returncode()
    for line in search.stdout.split(b"\n"):
        if not line:
            continue
        source, match = line.split(b"\0", 1)
        yield source.decode().split(":", 1)[1], match.decode()


def build(root=ROOT):
    def git(*args):
        return subprocess.check_output(["git", *args], cwd=root).decode()
    revision = git("rev-parse", "HEAD").strip()
    tracked = set(git("ls-tree", "-rz", "--name-only", revision).split("\0")) - {""}
    links, symbols = defaultdict(set), defaultdict(set)
    pattern = r"""res://[^"'<>()[:space:]%,;]+|class_name[[:blank:]]+[a-zA-Z_][a-zA-Z_0-9]*"""
    for source, ref in references(root, revision, ["-E", pattern]):
        if ref.startswith("class_name"):
            symbols[ref.split()[1]].add(source)
        else:
            target = ref[6:]
            if target in tracked and source != target:
                links[source].add(target)
    if symbols:
        names = "\n".join(sorted(symbols))
        for source, name in references(root, revision, ["-Fw", names]):
            links[source].update(symbols[name] - {source})
    return dict(schema=SCHEMA, revision=revision, files=sorted(tracked),
                links={src: sorted(targets) for src, targets in sorted(links.items()) if targets})


def load_index(path=None, root=ROOT):
    if not path:
        return build(root)
    data = json.loads(Path(path).read_text(encoding="utf-8"))
    head = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=root, text=True).strip()
    if data["schema"] != SCHEMA or data["revision"] != head:
        raise ValueError("index does not match HEAD, rebuild or omit --index")
    return data


def lookup(data, paths):
    files, links = set(data["files"]), data["links"]
    seeds = set()
    unmatched = []
    for path in paths:
        found = {f for f in files if f == path or f.startswith(path + "/")}
        seeds.update(found)
        if not found:
            unmatched.append(path)
    reverse = defaultdict(set)
    for src, targets in links.items():
        for target in targets:
            reverse[target].add(src)
    direct = {p for src in seeds for p in links.get(src, ())} - seeds
    users = {p for src in seeds for p in reverse[src]} - seeds
    indirect = {p for src in users for p in reverse[src]} - seeds - users
    tests = {p for p in seeds | users | indirect if p.startswith("tests/") or
             (p.startswith(("scripts/dev/", "scripts/qa/")) and
              re.search(r"smoke|capture|audit|test_", p))}
    result = dict(revision=data["revision"], matched=len(seeds), unmatched=unmatched,
                  limits="Committed literal res:// and class_name hints, two caller levels. "
                         "Check dynamic paths, UIDs, autoloads and local edits separately.")
    for key, values in (("uses", direct), ("used_by", users), ("second_level", indirect),
                        ("test_candidates", tests)):
        result[key] = dict(total=len(values), paths=sorted(values)[:24])
    return result


def cycle(task, waiting, owner, changed=False):
    """Give the next safe action without mutating the queue or granting approval."""
    status = task["status"]
    checks = task.get("checks", {})
    pending = [g for g in task["gates"] if checks.get(g, {}).get("result") != "PASS"]
    if status in {"accepted", "superseded"}:
        action = "done"
    elif status == "blocked" or waiting:
        action = "resolve_blocker"
    elif status == "todo":
        action = "claim"
    elif not owner or task["owner"] != owner:
        action = "verify_session"
    elif status == "in_progress":
        action = "implement_and_verify"
    elif changed or any(c["result"] == "FAIL" for c in checks.values()):
        action = "rework"
    elif any(c["result"] == "BLOCKED" for c in checks.values()):
        action = "resolve_blocker"
    elif pending:
        action = "collect_evidence"
    else:
        action = "verify_published_review_before_accept"
    return dict(action=action, pending=pending, reviewed_paths_changed=changed)


def history(tasks, paths, root=ROOT):
    """Find accepted revisions that edited these paths. Never transfer a PASS."""
    previous = defaultdict(list)
    for task in tasks:
        if task["status"] == "accepted":
            previous[task["revision"]].append(task)
    if not previous:
        return []
    # One Git query, newest first. A shallow checkout may have limited history.
    command = ["git", "--literal-pathspecs", "log", "--format=%H", "HEAD", "--", *paths]
    touched = subprocess.check_output(command, cwd=root, text=True).splitlines()
    hits = []
    for revision in touched:
        for task in previous.get(revision, []):
            hits.append(dict(task=task["id"], revision=revision, goal=task["goal"],
                             evidence={g: c["evidence"].split()[0]
                                       for g, c in task["checks"].items()}))
            if len(hits) == 3:
                return hits
    return hits
