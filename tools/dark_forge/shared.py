"""DARK FORGE 7.3. Offline context and skill parity for a Misdeal checkout."""
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ".agents/skills"
MIRROR = ".claude/skills"
ROLES = (
    "dark-fantasy-roguelike-designer",
    "dark-fantasy-game-artist",
    "dark-forge-game-developer",
    "dark-forge-game-ui-ux-designer",
    "dark-forge-studio-producer",
    "dark-forge-technical-artist-animator",
    "dark-forge-qa-engineer",
    "dark-forge-audio-designer",
    "dark-forge-anti-slop-inspector",
    "dark-forge-orchestrator",
    "dark-forge-art-director",
    "dark-forge-character-artist",
    "dark-forge-environment-artist",
    "misdeal-vfx",
)
CONTEXT = ("CLAUDE.md", "AGENTS.md", "docs/CONCEPT.md", "docs/ROADMAP.md",
           "docs/PROJECT_STATE.md", "docs/DECISIONS.md", "docs/HANDOFF.md",
           "docs/forge/README.md", "docs/forge/board.json", "docs/forge/ART_BIBLE.md",
           "docs/forge/CLAUDE_START.md", "docs/forge/SHARED.md")


def git(*args):
    import subprocess
    return subprocess.check_output(["git", *args], cwd=ROOT)


def validate(files, read):
    import ast
    if {p.split("/")[0] for p in files} != set(ROLES):
        raise ValueError("Unexpected skill folders or missing role")
    for name in ROLES:
        path = name + "/SKILL.md"
        if path not in files:
            raise ValueError("Missing " + path)
        parts = read(path).decode("utf-8").replace("\r\n", "\n").split("---\n", 2)
        if len(parts) != 3 or parts[0] or not parts[2].strip():
            raise ValueError("Invalid front matter or empty body in " + path)
        meta = dict(re.findall(r"^(name|description):[ \t]*(.+)$", parts[1], re.M))
        desc = meta.get("description", "").strip().strip('"')
        if meta.get("name") != name or not 0 < len(desc) <= 1024:
            raise ValueError("Invalid name/description in " + path)
    for path in files:
        if path.endswith(".py"):
            ast.parse(read(path), filename=path)
        elif path.endswith(".json"):
            json.loads(read(path))


def tracked():
    # Sparse GitHub checkouts omit both directories. Inspect the commit directly.
    for path in CONTEXT:
        git("cat-file", "-e", "HEAD:" + path)
    if git("rev-parse", "HEAD:" + SOURCE) != git("rev-parse", "HEAD:" + MIRROR):
        raise ValueError("Committed skill trees differ")
    files = git("ls-tree", "-r", "--name-only", "HEAD:" + SOURCE).decode().splitlines()
    validate(files, lambda p: git("show", "HEAD:" + SOURCE + "/" + p))
    return len(files)


def inventory(root):
    result = {}
    for f in root.rglob("*"):
        if f.is_symlink():
            raise ValueError("Unexpected link: " + str(f))
        if f.is_file() and "__pycache__" not in f.parts and f.suffix != ".pyc":
            result[f.relative_to(root).as_posix()] = f.read_bytes()
    return result


def local(sync=False):
    src, dest = ROOT / SOURCE, ROOT / MIRROR
    if src.is_symlink() or dest.is_symlink() or dest.parent.is_symlink():
        raise ValueError("Use regular checkout directories")
    files, copies = inventory(src), inventory(dest)
    validate(files, files.__getitem__)
    extra = copies.keys() - files.keys()
    if extra:
        raise ValueError("Review mirror-only files manually: " + str(sorted(extra)))
    changed = [p for p in files if copies.get(p) != files[p]]
    if changed and not sync:
        raise ValueError("Mirror mismatch: " + ", ".join(sorted(changed)))
    if changed:
        if git("status", "--porcelain", "--untracked-files=all", "--", MIRROR):
            raise ValueError("Preserve local mirror edits before syncing")
        for p in changed:
            target = dest / p
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(files[p])
        return local()
    for p in CONTEXT:
        if not (ROOT / p).is_file():
            raise ValueError("Missing " + p)
    return len(files)


def brief():
    board = json.loads((ROOT / "docs/forge/board.json").read_text(encoding="utf-8"))
    print("DARK FORGE 7.3 | HEAD", git("rev-parse", "HEAD").decode().strip())
    print("Local checkout only. Compare with current origin/main before editing.")
    print("Skills:", ", ".join(ROLES))
    for name in ["PROJECT_STATE", "HANDOFF"]:
        text = (ROOT / "docs" / (name + ".md")).read_text(encoding="utf-8")
        sections = [x for x in text.splitlines() if x.strip() and not x.startswith("#")]
        for entry in sections[:2]:
            print(name, entry[:650])
    active = [t for t in board["tasks"] if t["status"] in {"in_progress", "review"}]
    print("Active reservations:", len(active))
    for task in active:
        print(task["id"], task["status"], task.get("owner"), task.get("paths"), task.get("next"))
    print("Read docs/forge/SHARED.md and the task sources. No task claimed.")


if __name__ == "__main__":
    import argparse
    import subprocess
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("action", choices=["check", "sync", "brief", "tracked"])
    action = cli.parse_args().action
    try:
        if action == "brief":
            brief()
        else:
            count = tracked() if action == "tracked" else local(action == "sync")
            print(f"DARK FORGE 7.3 | {len(ROLES)} roles | {count} files per tree | PASS")
    except (ValueError, OSError, SyntaxError, subprocess.CalledProcessError) as exc:
        sys.exit(str(exc))
