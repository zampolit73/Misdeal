"""Launch an isolated Windows/Linux UX session. Only gameplay markers are retained."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


def collect(log, dest):
    rows = []
    for line in log.splitlines():
        if not line.startswith("UX22_EVENT "):
            continue
        event = json.loads(line.removeprefix("UX22_EVENT "))
        event["since_previous_ms"] = event["ms"] - rows[-1]["ms"] if rows else 0
        rows.append(event)
    if not rows or rows[0]["action"] != "start":
        raise RuntimeError("No UX22 start marker. Check Godot version and project import.")
    dest.write_text(json.dumps(rows, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("Battle results:", sum(row["action"] == "result" for row in rows))
    print("Local timeline:", dest)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=shutil.which("godot") or shutil.which("godot4"))
    args = parser.parse_args()
    if sys.platform not in ("linux", "win32"):
        parser.error("Profile isolation is supported on Windows and Linux.")
    if not args.godot:
        parser.error("Use --godot PATH to select Godot 4.7.x")
    version = subprocess.check_output([args.godot, "--version"], text=True)
    if not version.startswith("4.7."):
        parser.error("Use Godot 4.7.x")
    project = Path(__file__).resolve().parents[1]
    profile = Path(tempfile.mkdtemp(prefix="misdeal-control-ux22-"))
    env = os.environ.copy()
    for key in ("APPDATA", "LOCALAPPDATA", "XDG_DATA_HOME", "XDG_CONFIG_HOME", "XDG_CACHE_HOME"):
        env[key] = str(profile)
    env["MISDEAL_UX22_PROFILE"] = str(profile)
    print("New test profile:", profile, flush=True)
    log = profile / "godot.log"
    result = subprocess.run([args.godot, "--path", str(project), "--log-file", str(log),
                             "--", "--ux22-observe"], env=env)
    result.check_returncode()
    collect(log.read_text(encoding="utf-8", errors="replace"), profile / "timeline.json")


if __name__ == "__main__":
    main()
