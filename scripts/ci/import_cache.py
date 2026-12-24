"""DARK FORGE 2.5. Exact Godot import inputs and a disposable integrity check."""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path


def key(records):
    digest = hashlib.sha256()
    for row in records.split(b"\0"):
        if not row:
            continue
        path = row.split(b"\t", 1)[1]
        # Retain all sidecars, import configuration, addons, shaders, assets,
        # project settings and the installer (including the engine checksum).
        if (path.endswith(b".md") or path.startswith((b"tools/dark_forge/", b".github/workflows/")) or
                path == b"docs/forge/board.json"):
            continue
        if path.startswith((b"scripts/", b"tests/")) and path.endswith(b".gd"):
            continue
        digest.update(row + b"\0")
    return digest.hexdigest()


def fingerprint(root):
    digest = hashlib.sha256()
    count = 0
    for path in sorted(root.rglob("*")):
        if path.is_symlink():
            raise ValueError("unexpected link")
        if path.is_file():
            digest.update(path.relative_to(root).as_posix().encode() + b"\0")
            with path.open("rb") as handle:
                digest.update(hashlib.file_digest(handle, "sha256").digest())
            count += 1
    if not count:
        raise ValueError("empty cache")
    return digest.hexdigest()


def verify(root, stamp, hit):
    if hit and root.is_dir() and not root.is_symlink() and not stamp.is_symlink():
        try:
            if stamp.read_text() == fingerprint(root):
                print("Validated imported resources")
                return True
        except (OSError, ValueError):
            pass
    print("Clean import required:", "integrity or layout mismatch" if hit else "no exact entry or cache disabled")
    if root.is_symlink() or root.is_file():
        root.unlink()
    elif root.exists():
        shutil.rmtree(root)
    stamp.unlink(missing_ok=True)
    return False


if __name__ == "__main__":
    root = Path(".godot/imported")
    stamp = Path(".godot/forge-import.sha256")
    if sys.argv[1] == "key":
        print(key(subprocess.check_output(["git", "ls-tree", "-rz", "HEAD"])))
    elif sys.argv[1] == "diagnose":
        head = subprocess.check_output(["git","ls-tree","-rz","HEAD"])
        print("Godot resource key", key(head))
        prior = subprocess.run(["git","ls-tree","-rz","HEAD^"], capture_output=True)
        if prior.returncode == 0:
            changed = set(head.split(b"\0")) ^ set(prior.stdout.split(b"\0"))
            paths = sorted({r.split(b"\t",1)[1] for r in changed if r and key(r)!=key(b"")})
            print("Changed inputs",len(paths),repr(paths[:12]))
        else:
            print("Parent unavailable in shallow checkout. Use fetch-depth 2 for path diagnostics.")
    elif sys.argv[1] == "seal":
        stamp.write_text(fingerprint(root))
    elif sys.argv[1] == "verify":
        verify(root, stamp, sys.argv[2] == "true")
    else:
        raise SystemExit("expected key, verify or seal")
