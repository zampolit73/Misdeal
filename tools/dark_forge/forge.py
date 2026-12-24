"""DARK FORGE 5.0 — repository-backed, single-writer task dispatcher."""
import argparse
import json
import os
import re
import subprocess
import sys
import tempfile
from contextlib import contextmanager
from pathlib import Path

import context
import studio

ROOT = Path(__file__).resolve().parents[2]
BOARD = ROOT / "docs/forge/board.json"
ROLES = {
    "producer": "studio-producer", "orchestrator": "orchestrator",
    "designer": "dark-fantasy-roguelike-designer", "artist": "dark-fantasy-game-artist",
    "developer": "game-developer", "tech-director": "game-developer",
    "balance": "qa-engineer", "qa": "qa-engineer", "ui": "game-ui-ux-designer",
    "technical-artist": "technical-artist-animator", "audio": "audio-designer",
    "visual": "anti-slop-inspector", "art-director": "art-director",
    "character": "character-artist", "environment": "environment-artist",
}
LIVE = {"in_progress", "review"}
END = {"accepted", "superseded"}
SHA = r"[0-9a-f]{40}"
KEY = r"[A-Za-z0-9][A-Za-z0-9_.-]{0,79}"


def require(ok, message):
    if not ok:
        raise ValueError(message)


def path_key(path):
    require(isinstance(path, str) and all(
        part not in ("", ".", "..") and part == part.strip()
        for part in path.split("/")) and not re.search(r'[\\:*?"<>|\x00-\x1f]', path),
        f"unsafe or ambiguous path {path!r}")
    return path.casefold() + "/"


def overlaps(a, b):
    x, y = path_key(a), path_key(b)
    return x.startswith(y) or y.startswith(x)


NATIVE = {"visual", "native", "motion", "hardware"}
PROOF = NATIVE | {"campaign", "paired", "layout", "integration", "regression"}
RUN_LINK = re.compile(r"https://github\.com/zampolit73/Misdeal/actions/runs/[1-9][0-9]*(?:/(?:job|artifacts)/[1-9][0-9]*)?(?:#\S+)?$")


def proof_path(gate, check):
    """Return a local proof path. A run URL is a locator, not human approval."""
    if gate not in PROOF or check["result"] != "PASS":
        return None
    env = check["environment"].strip().lower()
    if gate in NATIVE:
        require(not re.search(r"headless|без графики|static.only|no.renderer", env),
                f"{gate}: rendered evidence required")
    ref = check["evidence"].split(maxsplit=1)[0]
    if RUN_LINK.fullmatch(ref):
        return None
    path_key(ref)
    if gate == "visual":
        require(Path(ref).suffix.lower() in {".png", ".jpg", ".jpeg", ".webp", ".mp4", ".webm"},
                "visual: expected capture or Actions run")
    if gate == "motion":
        require(Path(ref).suffix.lower() in {".mp4", ".webm", ".gif", ".mov"},
                "motion: expected recording or Actions run")
    return ref


def verify_runs(task, fetch):
    """Match passed CI references to the submitted revision. Never follow a user URL."""
    for gate, check in task["checks"].items():
        if gate not in PROOF or check["result"] != "PASS":
            continue
        url = check["evidence"].split(maxsplit=1)[0]
        if not RUN_LINK.fullmatch(url):
            continue
        parts = url.split("#")[0].split("/runs/")[1].split("/")
        run = fetch("runs/" + parts[0])
        require(run["head_sha"] == task["revision"], f"{gate}: wrong Actions revision")
        if len(parts) == 3 and parts[1] == "job":
            job = fetch("jobs/" + parts[2])
            require(str(job["run_id"]) == parts[0] and job["conclusion"] == "success",
                    f"{gate}: job missing, incomplete or failed")
        else:
            require(run["conclusion"] == "success", f"{gate}: incomplete or failed run")
            if len(parts) == 3:
                artifact = fetch("artifacts/" + parts[2])
                require(str(artifact["workflow_run"]["id"]) == parts[0] and
                        not artifact["expired"] and artifact["size_in_bytes"] > 0,
                        f"{gate}: missing or expired artifact")


def actions_reader(token):
    from functools import lru_cache
    from urllib.request import Request, urlopen

    @lru_cache(maxsize=64)
    def fetch(path):
        req = Request("https://api.github.com/repos/zampolit73/Misdeal/actions/" + path,
                      headers={"Authorization": "Bearer " + token,
                               "Accept": "application/vnd.github+json"})
        with urlopen(req, timeout=15) as response:
            return json.load(response)
    return fetch


def verify_files(paths, ref=None):
    if not paths:
        return
    if ref:
        # One process for all unique inputs, including sparse CI checkouts.
        rows = git("--literal-pathspecs", "ls-tree", "-l", "-z", ref, "--", *sorted(paths))
        present = set()
        for row in rows.split("\0"):
            if row:
                meta, path = row.split("\t", 1)
                mode, kind, _, size = meta.split()
                if mode in ("100644", "100755") and kind == "blob" and int(size) > 0:
                    present.add(path)
    else:
        present = {p for p in paths if (ROOT / p).is_file() and not (ROOT / p).is_symlink()
                   and (ROOT / p).resolve().is_relative_to(ROOT.resolve()) and (ROOT / p).stat().st_size}
    require(paths <= present, f"missing or empty source/evidence: {sorted(paths - present)}")


def validate(board, sources=False):
    require(board["version"] == 2 and isinstance(board["tasks"], list), "invalid board")
    tasks = {t["id"]: t for t in board["tasks"]}
    require(len(tasks) == len(board["tasks"]) and board["focus"] in tasks, "duplicate ID or missing focus")
    owners = []
    files = set()
    for k, t in tasks.items():
        for field in ("goal", "next", "source"):
            require(isinstance(t[field], str) and t[field].strip(), f"{k}: {field}")
        require(re.fullmatch(SHA, t["source_revision"]), f"{k}: source revision")
        require(t["role"] in ROLES and type(t["priority"]) is int and 0 <= t["priority"] <= 3, k)
        require(t["status"] in LIVE | END | {"todo", "blocked"}, f"{k}: status")
        for seq in (t["needs"], t["gates"]):
            require(isinstance(seq, list) and len(seq) == len(set(seq)), f"{k}: list")
        require(t["gates"] and all(re.fullmatch(KEY, x) for x in [k, t["stream"], *t["gates"]]), k)
        require(set(t["needs"]) <= tasks.keys(), f"{k}: missing dependency")
        path_key(t["source"])
        if sources and t["status"] not in END:
            files.add(t["source"])
        if t["status"] in LIVE | {"accepted"}:
            require(all(tasks[d]["status"] == "accepted" for d in t["needs"]), f"{k}: dependency pending")
        if t["status"] in LIVE:
            require(re.fullmatch(KEY, t["owner"]) and isinstance(t["paths"], list) and t["paths"], k)
            for path in t["paths"]:
                path_key(path)
                require(not overlaps(path, BOARD.relative_to(ROOT).as_posix()), "board is shared metadata")
                for other, prior in owners:
                    require(not overlaps(path, prior), f"{k}: {path} already reserved by {other}")
                owners.append((k, path))
        else:
            require("owner" not in t and "paths" not in t, f"{k}: stale reservation")
        if t["status"] in {"blocked", "superseded"}:
            require(t["reason"].strip(), f"{k}: explain stop")
        if k == "RELEASE-Q08":
            require({"owner", "license"} <= set(t["gates"]), "release gates missing")
        if "items" in t:
            items = t["items"]
            require(isinstance(items, list) and 1 <= len(items) <= studio.LIMIT and
                    all(re.fullmatch(KEY, x) for x in items) and len(items) == len(set(items)),
                    f"{k}: invalid series")
            gate = "visual" if "visual" in t["gates"] else "integration"
            require(gate in t["gates"], f"{k}: series needs visual or integration")
            pilot = t.get("pilot")
            if pilot is not None:
                require(pilot["result"] == "PASS" and pilot["item"] == items[0] and
                        re.fullmatch(SHA, pilot["revision"]) and all(pilot[f].strip()
                        for f in ("by", "environment", "evidence")), f"{k}: invalid pilot")
                path = proof_path(gate, pilot)
                if path and sources and t["status"] in LIVE:
                    files.add(path)
            if t["status"] in {"review", "accepted"}:
                require(pilot, f"{k}: missing pilot")
                check = t["checks"].get(gate, {})
                if check.get("result") == "PASS":
                    details = check.get("items", {})
                    require(set(details) == set(items) and all(isinstance(v, str) and v.strip()
                            for v in details.values()), f"{k}: incomplete item evidence")
        for failure in t.get("failures", []):
            require(failure["gate"] in t["gates"] and re.fullmatch(SHA, failure["revision"])
                    and failure["next"].strip() and failure["evidence"].strip()
                    and isinstance(failure["paths"], list) and failure["paths"], "invalid failed review")
            for item in failure["paths"]:
                path_key(item)
        if t["status"] in {"review", "accepted"}:
            require(re.fullmatch(SHA, t["revision"]), f"{k}: revision")
            require(t["stage"] in {"spec", "source", "export", "engine_integrated", "build", "report", "concept"}, k)
            require(set(t["checks"]) <= set(t["gates"]), f"{k}: unexpected check")
            for g, c in t["checks"].items():
                require(c["result"] in {"PASS", "FAIL", "BLOCKED", "NOT RUN"} and
                        c["revision"] == t["revision"] and all(c[f].strip() for f in
                        ("evidence", "environment", "by")), f"{k}: invalid evidence {g}")
                if t["status"] == "review":
                    proof = proof_path(g, c)
                    if proof and sources:
                        files.add(proof)
                if g == "owner" and c["result"] == "PASS":
                    require(c["environment"] == "owner-approval", "actual owner decision required")
            if t["status"] == "accepted":
                require(all(t["checks"].get(g, {}).get("result") == "PASS"
                            for g in t["gates"]), f"{k}: checks incomplete")
                require(t["accepted_by"].strip(), f"{k}: reviewer")
    verify_files(files, "HEAD" if sources == "tracked" else None)
    done = set()
    while len(done) < len(tasks):
        ready = {k for k, t in tasks.items() if set(t["needs"]) <= done} - done
        require(ready, "dependency cycle")
        done.update(ready)
    return tasks


def choose(board, stream=None, owner=None, task_id=None):
    tasks = validate(board)
    if task_id:
        require(task_id in tasks, "unknown task")
        task = tasks[task_id]
        require(not stream or stream == task["stream"], "task belongs to another stream")
        require(not owner or owner == task.get("owner"), "no matching reservation")
        return task
    matches = [t for t in tasks.values() if stream is None or t["stream"] == stream]
    if owner:
        mine = [t for t in matches if t.get("owner") == owner]
        require(len(mine) == 1, "missing or ambiguous reservation: use exact --id")
        return mine[0]
    if stream is not None:
        active = [t for t in matches if t["status"] in LIVE]
        require(len(active) <= 1, "multiple active tasks: use --owner or --id")
        if active:
            return active[0]
    if stream is None:
        focus = tasks[board["focus"]]
        if focus["status"] not in END:
            return focus
    ready = [t for t in matches if t["status"] == "todo" and
             all(tasks[d]["status"] == "accepted" for d in t["needs"])]
    require(ready, "no ready task within scope")
    return min(ready, key=lambda t: (t["priority"], t["id"] != board["focus"], t["id"]))


def dispatch(board, paths, risks=(), task=None):
    for path in paths:
        path_key(path)
    conflicts = sorted(t["id"] for t in board["tasks"] if t["status"] in LIVE
                       and (not task or t["id"] != task["id"])
                       and any(overlaps(p, q) for p in paths for q in t["paths"]))
    return dict(studio.route(paths, risks, task["gates"] if task else ()), reserved_by=conflicts)


def verify_transition(board, a, ref=None):
    if a.action in {"submit", "check", "accept"}:
        checks = validate(board)[a.id]["checks"]
        verify_files({p for g, c in checks.items() if (p := proof_path(g, c))}, ref)


def apply(board, a):
    tasks = validate(board)
    if a.action == "add":
        require(a.id not in tasks, "duplicate ID")
        board["tasks"].append(dict(id=a.id, status="todo", stream=a.stream, role=a.role,
            goal=a.goal, next=a.next, priority=a.priority, needs=a.needs, gates=a.gates,
            source=a.source, source_revision=a.revision))
        if a.items:
            board["tasks"][-1]["items"] = a.items
    elif a.action == "focus":
        require(tasks[a.id]["status"] not in END, "closed task")
        board["focus"] = a.id
    else:
        t = tasks[a.id]
        state = t["status"]
        if a.action == "claim":
            require(state == "todo", "not available")
            t.update(status="in_progress", owner=a.owner, paths=a.paths, source_revision=a.revision)
        elif a.action == "resume":
            require(state == "blocked" and a.reason.strip(), "need resolution")
            if a.id == "RELEASE-Q08":
                require(a.approval and a.approval.strip(), "Q08 needs explicit owner approval")
                t["approval"] = a.approval
            t.update(status="todo", resolution=a.reason)
            t.pop("reason")
        elif a.action == "check":
            require(state == "review" and a.revision == t["revision"], "stale or missing review")
            t["checks"][a.gate] = dict(result=a.result, revision=a.revision, evidence=a.evidence,
                                         environment=a.environment, by=a.owner)
        else:
            require(state in LIVE and a.owner == t["owner"], "wrong session or inactive task")
            if a.action == "submit":
                require(state == "in_progress", "return to work before resubmitting")
                checks = json.loads(a.checks.read_text(encoding="utf-8")) if a.checks else {}
                require(isinstance(checks, dict) and all(isinstance(c, dict) for c in checks.values()),
                        "expected a gate-to-check object")
                t.update(status="review", revision=a.revision, stage=a.stage, checks=checks, next=a.next)
            elif a.action == "rework":
                require(state == "review", "not in review")
                for gate, check in t["checks"].items():
                    if check["result"] == "FAIL":
                        t.setdefault("failures", []).append(dict(gate=gate, revision=t["revision"],
                            paths=t["paths"], evidence=check["evidence"], next=a.next))
                t.pop("pilot", None)
                t.update(status="in_progress", next=a.next)
                for key in ("revision", "stage", "checks"):
                    t.pop(key)
            elif a.action == "checkpoint":
                if a.pilot:
                    require("items" in t and state == "in_progress", "pilot requires an active series")
                    t["pilot"] = json.loads(a.pilot.read_text(encoding="utf-8"))
                t.update(next=a.next)
            else:
                if a.action == "accept":
                    require(state == "review" and a.revision == t["revision"], "stale approval")
                    t.update(status="accepted", accepted_by=a.owner, next="Завершено")
                else:
                    t.pop("pilot", None)
                    t.update(status={"release": "todo", "block": "blocked",
                                     "supersede": "superseded"}[a.action], reason=a.reason, next=a.next)
                    for key in ("revision", "stage", "checks"):
                        t.pop(key, None)
                del t["owner"], t["paths"]
    validate(board)


@contextmanager
def transaction(path):
    lock = path.with_suffix(".lock")
    with lock.open("x"):
        tmp = None
        try:
            board = json.loads(path.read_text(encoding="utf-8"))
            yield board
            validate(board)
            with tempfile.NamedTemporaryFile("w", encoding="utf-8", dir=path.parent, delete=False) as f:
                tmp = Path(f.name)
                json.dump(board, f, ensure_ascii=False, indent=2)
                f.write("\n")
            os.replace(tmp, path)
        finally:
            if tmp:
                tmp.unlink(missing_ok=True)
            lock.unlink(missing_ok=True)


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True)


def integration(board, base):
    """Check recorded claims against intervening changes and accepted revisions."""
    require(re.fullmatch(SHA, base), "expected full base SHA")
    name = BOARD.relative_to(ROOT).as_posix()
    if name not in git("ls-tree", "--name-only", base, "--", name).splitlines():
        return
    old = validate(json.loads(git("show", f"{base}:{name}")))
    new = validate(board)
    require(old.keys() <= new.keys(), "task history removed")
    changed = git("diff", "--name-only", "--no-renames", "-z", base, "HEAD").strip("\0").split("\0")
    token = os.environ.get("FORGE_ACTIONS_TOKEN")
    fetch = actions_reader(token) if token else None
    for k, t in new.items():
        prior = old.get(k)
        if fetch and t["status"] in {"review", "accepted"} and t != prior:
            verify_runs(t, fetch)
        if not prior:
            require(t["status"] in {"todo", "blocked", "in_progress"}, f"{k}: missing review history")
        if prior:
            allowed = {
                "todo": {"todo", "in_progress"},
                "blocked": {"blocked", "todo"},
                "in_progress": LIVE | {"blocked", "todo", "superseded"},
                "review": LIVE | END | {"blocked", "todo"},
                "superseded": {"superseded"}, "accepted": {"accepted"},
            }
            require(t["status"] in allowed[prior["status"]], f"{k}: invalid transition")
            if prior["status"] == "blocked" and t["status"] == "todo":
                require(t.get("resolution", "").strip(), f"{k}: missing resolution")
                if k == "RELEASE-Q08":
                    require(t.get("approval", "").strip(), "missing Q08 approval")
        if prior:
            require(prior.get("items") == t.get("items"), f"{k}: series changed")
        if t.get("items") and t != prior:
            pilot = t.get("pilot")
            if t["status"] in {"review", "accepted"}:
                require(prior and prior.get("pilot") == pilot, f"{k}: publish pilot before review")
            if pilot:
                require(prior and prior["status"] in LIVE, f"{k}: reserve before pilot")
                git("merge-base", "--is-ancestor", t["source_revision"], pilot["revision"])
                gate = "visual" if "visual" in t["gates"] else "integration"
                git("merge-base", "--is-ancestor", pilot["revision"], t.get("revision", "HEAD"))
                if fetch:
                    verify_runs(dict(revision=pilot["revision"], checks={gate: pilot}), fetch)
        if prior and prior["status"] == "review" and t["status"] == "in_progress":
            for gate, check in prior["checks"].items():
                if check["result"] == "FAIL":
                    require(any(f["gate"] == gate and f["revision"] == prior["revision"]
                                and f["evidence"] == check["evidence"] and f["paths"] == prior["paths"]
                                for f in t.get("failures", [])), f"{k}: retain failed review on rework")
        if prior and prior.get("failures"):
            saved = prior["failures"]
            require(t.get("failures", [])[:len(saved)] == saved, f"{k}: failure history lost")
        if prior and prior["status"] in END:
            require(t == prior, f"{k}: closed history changed")
        if prior and prior["status"] in LIVE:
            for key in ("role", "goal", "gates", "needs", "source_revision", "stream"):
                require(t[key] == prior[key], f"{k}: changed contract {key}")
            if prior["status"] == t["status"] == "review":
                require(t["revision"] == prior["revision"], f"{k}: rework required")
            if t["status"] in LIVE:
                require((t["owner"], t["paths"]) == (prior["owner"], prior["paths"]), f"{k}: reservation replaced")
            hits = [p for p in changed if p and any(overlaps(p, q) for q in prior["paths"])]
            if hits:
                require(t["next"] != prior["next"] and t["status"] == "in_progress",
                        f"{k}: reserved files changed without work checkpoint: {hits[:3]}")
        if t["status"] == "accepted" and t != prior:
            require(prior and prior["status"] == "review" and prior["revision"] == t["revision"]
                    and prior["checks"] == t["checks"] and prior["gates"] == t["gates"],
                    f"{k}: publish the checked review before acceptance")
            verify_files({p for g, c in prior["checks"].items() if (p := proof_path(g, c))}, "HEAD")
            revision = t["revision"]
            git("merge-base", "--is-ancestor", revision, "HEAD")
            require(not git("--literal-pathspecs", "diff", "--name-only", revision, "HEAD", "--", *prior["paths"]),
                    f"{k}: result changed after review")


def publish(a):
    """Publish only one queue transition without editing the checkout or its index."""
    name = BOARD.relative_to(ROOT).as_posix()
    git("fetch", "--no-tags", "origin", "refs/heads/main")
    base = git("rev-parse", "FETCH_HEAD").strip()
    require(base == a.publish and re.fullmatch(SHA, base), "main moved: refresh and re-evaluate")
    board = json.loads(git("show", f"{base}:{name}"))
    if a.action == "claim":
        require(a.revision == base, "claim must use the current main")
    apply(board, a)
    verify_transition(board, a, base)
    if a.action == "accept":
        before = json.loads(git("show", f"{base}:{name}"))
        current = validate(before)[a.id]
        git("merge-base", "--is-ancestor", a.revision, base)
        require(not git("--literal-pathspecs", "diff", "--name-only", a.revision, base,
                        "--", *current["paths"]), "reviewed files changed")
    if a.action == "add":
        git("cat-file", "-e", f"{base}:{a.source}")
    # A private temporary index excludes every staged or unstaged user edit.
    with tempfile.TemporaryDirectory() as folder:
        env = dict(os.environ, GIT_INDEX_FILE=str(Path(folder) / "index"))
        def isolated(*args, data=None):
            return subprocess.check_output(["git", *args], input=data, text=True,
                                           cwd=ROOT, env=env).strip()
        isolated("read-tree", base)
        blob = isolated("hash-object", "-w", "--stdin",
                        data=json.dumps(board, ensure_ascii=False, indent=2) + "\n")
        isolated("update-index", "--add", "--cacheinfo", "100644", blob, name)
        tree = isolated("write-tree")
        sha = isolated("commit-tree", tree, "-p", base, "-m", f"Forge: {a.action} {a.id}")
    git("push", "origin", f"{sha}:refs/heads/main")
    print(sha, "published queue only. Refresh main before editing.")


def parser():
    p = argparse.ArgumentParser(description=__doc__)
    sub = p.add_subparsers(dest="action", required=True)
    from v5 import commands
    commands.register(sub)
    art = sub.add_parser("art", help="Offline preview and review checkpoints (Linux)")
    art.add_argument("source", type=Path)
    art.add_argument("--out", type=Path, required=True)
    art.add_argument("--before", type=Path)
    art.add_argument("--task", choices=["auto", "preview", "model", "signet-lod", "engraving", "cloth"], default="auto")
    art.add_argument("--experimental", action="store_true", help="Allow isolated BoneDry trials")
    art.add_argument("--refresh", action="store_true", help="New checkpoint without reusing a result")
    sculta = sub.add_parser("sculta", help="Export a trusted Sculta 0.5.0 scene to OBJ or GLB")
    sculta.add_argument("source", type=Path)
    sculta.add_argument("output", type=Path)
    signet = sub.add_parser("signet", help="Compare Sculta and Blender on Keeper XIII (Linux)")
    signet.add_argument("output", type=Path, help="New output directory")
    validation = sub.add_parser("validate")
    validation.add_argument("--base")
    validation.add_argument("--tracked", action="store_true",
                            help="check source paths in HEAD for sparse CI checkouts")
    sub.add_parser("list")
    batch = sub.add_parser("batch", help="Prepare independent work, optional static pilot and local GUT")
    inputs = batch.add_mutually_exclusive_group(required=True)
    inputs.add_argument("--paths", nargs="+")
    inputs.add_argument("--base", help="Full SHA for a committed diff")
    batch.add_argument("--index", type=Path)
    batch.add_argument("--limit", type=int, default=10)
    batch.add_argument("--risk", action="append", default=[])
    batch.add_argument("--audit", action="store_true")
    batch.add_argument("--godot", help="Optional Godot 4.7 executable for imported clean checkouts")
    batch.add_argument("--id")
    batch.add_argument("--owner")
    sub.add_parser("index", help="Emit a committed Godot dependency index as JSON")
    lookup = sub.add_parser("context", help="Inspect callers and candidate tests for tracked paths")
    lookup.add_argument("--paths", nargs="+", required=True)
    lookup.add_argument("--index", type=Path, help="Optional matching Actions index")
    route = sub.add_parser("plan", help="Read-only risk and path check before writing")
    scope = route.add_mutually_exclusive_group(required=True)
    scope.add_argument("--paths", nargs="+")
    scope.add_argument("--base", help="Full commit SHA for a committed diff against HEAD")
    route.add_argument("--risk", action="append", default=[])
    n = sub.add_parser("next")
    n.add_argument("--since", help="Summarize changes since a known session SHA")
    for flag in ("stream", "owner", "id"):
        n.add_argument("--" + flag)
    for action in ("add", "claim", "focus", "checkpoint", "submit", "check", "accept",
                   "release", "block", "resume", "rework", "supersede"):
        s = sub.add_parser(action)
        s.add_argument("id")
        s.add_argument("--publish", metavar="EXPECTED_MAIN_SHA",
                       help="commit only this transition to origin/main, leave checkout untouched")
        if action == "resume":
            s.add_argument("--approval")
        if action not in {"add", "focus", "resume"}:
            s.add_argument("--owner", required=True)
        if action in {"add", "claim", "submit", "check", "accept"}:
            s.add_argument("--revision", required=True)
        if action in {"add", "checkpoint", "submit", "rework", "release", "block", "supersede"}:
            s.add_argument("--next", required=True)
        if action in {"block", "release", "resume", "supersede"}:
            s.add_argument("--reason", required=True)
        if action == "checkpoint":
            s.add_argument("--pilot", type=Path, help="Verified first-item evidence JSON")
        if action == "add":
            s.add_argument("--items", nargs="+", help="One homogeneous series, pilot first")
            for flag in ("stream", "role", "source", "goal"):
                s.add_argument("--" + flag, required=True)
            s.add_argument("--priority", type=int, default=2)
            s.add_argument("--needs", nargs="*", default=[])
            s.add_argument("--gates", nargs="+", required=True)
        if action == "claim":
            s.add_argument("--paths", required=True, nargs="+")
        if action == "submit":
            s.add_argument("--stage", required=True)
            s.add_argument("--checks", type=Path, help="Submit several same-revision checks in one review")
        if action == "check":
            for flag in ("gate", "result", "environment", "evidence"):
                s.add_argument("--" + flag, required=True)
    return p


def brief_changes(previous):
    """Small handoff delta. Do not infer that unchanged filenames imply passed QA."""
    require(re.fullmatch(SHA, previous), "expected full previous SHA")
    current = git("rev-parse", "HEAD").strip()
    git("merge-base", "--is-ancestor", previous, current)
    changed = git("diff", "--name-only", "--no-renames", "-z", previous, current)
    paths = [p for p in changed.split("\0") if p]
    return {"from": previous, "to": current, "changed": paths[:25], "total": len(paths)}


def main():
    a = parser().parse_args()
    from v5 import commands
    if a.action in commands.ACTIONS:
        print(json.dumps(commands.run(a)))
        return
    if a.action == "art":
        from lab.author import execute
        print(json.dumps(execute(a.source, a.out, a.task, a.before, a.experimental, a.refresh)))
        return
    if a.action == "sculta":
        source, output = a.source.resolve(), a.output.absolute()
        if not source.is_file() or source.suffix != ".sculta":
            raise ValueError("Expected an existing .sculta source")
        if output.suffix not in (".obj", ".glb") or output.exists() or output.is_symlink():
            raise ValueError("Provide a new .obj or .glb path")
        if subprocess.check_output(["sculta", "--version"], text=True).strip() != "sculta 0.5.0":
            raise ValueError("Use Sculta 0.5.0 for reproducible exports")
        output.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=output.parent) as tmp:
            staged = Path(tmp) / output.name
            subprocess.run(["sculta", "eval", "--strict", "--scene", "--out",
                            str(staged), str(source)], cwd=source.parent, check=True)
            if not staged.is_file() or not staged.stat().st_size:
                raise ValueError("No geometry exported")
            os.link(staged, output)
        return
    if a.action == "signet":
        subprocess.run([sys.executable, str(ROOT / "tools/dark_forge/signet/bench.py"),
                        str(a.output.resolve())], check=True)
        return
    if a.action == "index":
        print(json.dumps(context.build(), ensure_ascii=False))
        return
    if a.action not in ("next", "list", "validate", "plan", "context", "batch"):
        if a.publish:
            publish(a)
            return
        with transaction(BOARD) as board:
            apply(board, a)
            verify_transition(board, a)
        print(a.action, a.id, "local change only — publish with a normal fast-forward push")
        return
    board = json.loads(BOARD.read_text(encoding="utf-8"))
    tasks = validate(board, sources=("tracked" if a.tracked else True)
                     if a.action == "validate" else False)
    if a.action == "validate":
        if a.base:
            integration(board, a.base)
        print("PASS", len(tasks), "tasks")
    elif a.action == "context":
        routing = dispatch(board, a.paths)
        data = context.lookup(context.load_index(a.index), a.paths)
        data["historical_only"] = context.history(board["tasks"], a.paths)
        print(json.dumps(dict(data, plan=routing), ensure_ascii=False, indent=2))
    elif a.action in ("plan", "batch"):
        paths = a.paths
        if a.base:
            require(re.fullmatch(SHA, a.base), "expected full base SHA")
            paths = git("diff", "--no-renames", "--name-only", "-z", a.base, "HEAD").strip("\0").split("\0")
            require(paths != [""], "empty diff")
        if a.action == "plan":
            print(json.dumps(dispatch(board, paths, a.risk), indent=2))
            return
        task = None
        if a.id or a.owner:
            require(a.id and a.owner, "use both task ID and owner")
            task = choose(board, owner=a.owner, task_id=a.id)
            require(task["status"] == "in_progress", "rework before editing a review")
            require(all(any(path_key(p).startswith(path_key(q)) for q in task["paths"])
                        for p in paths), "path outside reservation")
        reservations = dispatch(board, paths, a.risk, task)["reserved_by"]
        index = context.load_index(a.index)
        packet = studio.prepare(index, paths, a.risk,
                                task["gates"] if task else (), a.limit)
        packet["reserved_by"] = reservations
        packet["prior_failures"] = [f for t in tasks.values() for f in t.get("failures", [])
                                    if any(overlaps(p, q) for p in paths for q in f["paths"])][-5:]
        if a.audit or a.godot:
            require(not reservations, "another session owns part of this batch")
            packet["static_only"] = studio.audit(index, packet)
        if a.godot:
            packet["local_gut"] = studio.focused(packet, a.godot)
        print(json.dumps(packet, ensure_ascii=False, indent=2))
    elif a.action == "list":
        for t in tasks.values():
            print("*" if t["id"] == board["focus"] else "-", t["id"], t["status"],
                  t.get("owner", "—"), t["role"], t["goal"])
    else:
        t = choose(board, a.stream, a.owner, a.id)
        role = ROLES[t["role"]]
        result = dict(t, plan=dispatch(board, t.get("paths", []), task=t),
                      specialist=role if role.startswith("dark-") else "dark-forge-" + role,
                      waiting_for=[d for d in t["needs"] if tasks[d]["status"] != "accepted"])
        changed = False
        if t["status"] == "review":
            git("merge-base", "--is-ancestor", t["revision"], "HEAD")
            changed = bool(git("--literal-pathspecs", "diff", "--name-only",
                               t["revision"], "HEAD", "--", *t["paths"]))
        result["guidance"] = studio.recall(t.get("paths", []))
        result["cycle"] = context.cycle(t, result["waiting_for"], a.owner, changed)
        if t.get("items") and result["cycle"]["action"] == "implement_and_verify":
            result["cycle"]["work"] = t["items"][1:] if t.get("pilot") else t["items"][:1]
            result["cycle"]["phase"] = "series" if t.get("pilot") else "pilot"
        if a.since:
            result["delta"] = brief_changes(a.since)
        print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    try:
        main()
    except (OSError, KeyError, TypeError, ValueError, subprocess.CalledProcessError) as e:
        sys.exit(f"STOP: {e}")
