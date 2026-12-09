#!/usr/bin/env python3
"""Fail closed if archived concepts are referenced or their bytes change."""
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ARCHIVE = "assets/concepts"
EXPECTED = {
    "approved_battle_direction.jpg": "923416d41d531bf2fbaa1b8587bc9d32d8811671",
    "approved_table_direction.png": "335682a4b069c2fdce2c96282be30ab4defb53b5",
}


def git(*args):
    return subprocess.check_output(["git", "-C", str(ROOT), *args], text=True).strip()


def main():
    folder = ROOT / ARCHIVE
    expected_paths = {f"{ARCHIVE}/{name}" for name in (*EXPECTED, ".gdignore", "README.md")}
    tracked = set(git("ls-files", "--", ARCHIVE).splitlines())
    if tracked != expected_paths or (folder / ".gdignore").read_bytes() != b"":
        raise SystemExit(f"CONCEPT_ARCHIVE_FAIL: unexpected archive contents: {tracked}")
    for name, digest in EXPECTED.items():
        path = f"{ARCHIVE}/{name}"
        if git("hash-object", "--", path) != digest:
            raise SystemExit(f"CONCEPT_ARCHIVE_FAIL: original bytes changed: {path}")
    # Scan actual tracked game/code/config resources, not GitHub's search index.
    # Exclude the guard itself, prose, and provenance registry; all other direct
    # path or filename references must be reviewed before hiding the folder.
    patterns = [ARCHIVE, *(Path(name).stem for name in EXPECTED)]
    command = ["git", "-C", str(ROOT), "grep", "-n", "-I", "-i", "-F"]
    for pattern in patterns:
        command.extend(["-e", pattern])
    result = subprocess.run(command + ["--", ".", ":!docs/**", ":!**/*.md",
                            ":!scripts/ci/check_concept_archive.py",
                            ":!THIRD_PARTY_ASSETS.json"], capture_output=True, text=True)
    if result.returncode != 1:
        raise SystemExit(f"CONCEPT_ARCHIVE_FAIL: reference or scan error\n{result.stdout}{result.stderr}")
    print("CONCEPT_ARCHIVE_PASS: both original Git blobs preserved; no direct tracked runtime/config references")


if __name__ == "__main__":
    main()
