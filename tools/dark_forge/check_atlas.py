"""Compare a new atlas export with the shared Misdeal defaults."""
import argparse
import json
import sys
from pathlib import Path

PROFILE = Path(__file__).resolve().parents[2] / "docs/forge/atlas.json"


def check(m):
    profile = json.loads(PROFILE.read_text(encoding="utf-8"))
    n = m["frame_count"]
    if type(n) is not int or n < 1 or n != len(m["frames"]):
        raise ValueError("frame_count")
    for field in ("schema", "fps"):
        if m[field] != profile[field]:
            raise ValueError(field)
    if m["sheet"]["padding"] != profile["padding"]:
        raise ValueError("padding")
    if m["sheet"]["columns"] != min(n, profile["columns"]):
        raise ValueError("columns")
    for frame in m["frames"]:
        if frame["pivot"] != profile["pivot"]:
            raise ValueError("pivot")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("manifest", type=Path)
    try:
        check(json.loads(parser.parse_args().manifest.read_text(encoding="utf-8")))
    except (ValueError, OSError, KeyError, TypeError) as exc:
        sys.exit(f"FAIL: {exc}")
    print("PASS: default export settings only")
