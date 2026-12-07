"""Verify native evidence completeness and dimensions, not artistic quality."""
import hashlib
import json
import struct
import sys
from pathlib import Path

ROOT = Path(sys.argv[1])
REVISION = sys.argv[2]
m = json.loads((ROOT / "manifest.json").read_text(encoding="utf-8"))
expected = {
    "diversity22:weavers_staged": 2, "diversity28:armory_c": 2,
    "diversity23:battery_b": 2, "diversity25:orchard_c": 2,
    "diversity27:kennels_c": 2, "diversity24:chapel_c": 2,
    "diversity21:caravan_c": 2, "diversity26:ferry_c": 2,
    "diversity17:kennels_a": 1, "diversity17:kennels_b": 1,
    "diversity17:kennels_c": 1,
}
assert m["native"] is True and m["failed"] is False
assert m["revision"] == REVISION and m["resolution"] == [1280, 720]
assert len(m["cases"]) == 19
assert {(c["route"], c["formation"]) for c in m["cases"]} == {
    (route, f) for route, count in expected.items() for f in range(count)
}
files = {}
for frame in m["frames"]:
    name = frame["file"]
    assert Path(name).name == name and name not in files and name.endswith(".png")
    raw = (ROOT / name).read_bytes()
    assert raw[:8] == b"\x89PNG\r\n\x1a\n" and raw[12:16] == b"IHDR"
    assert struct.unpack(">II", raw[16:24]) == (1280, 720)
    files[name] = hashlib.sha256(raw).hexdigest()
assert set(files) == {p.name for p in ROOT.glob("*.png")}
for case in m["cases"]:
    frames = [f for f in m["frames"] if f["case"] == case["id"]]
    assert len(frames) == case["frame_count"]
    assert sum(f["kind"] == "preparation" and not f["finished"] for f in frames) == 1
    assert sum(f["kind"] == "result" and f["finished"] for f in frames) == 1
    assert all(f["actors"] for f in frames)
assert sum(c["frame_count"] for c in m["cases"]) == len(files)
(ROOT / "frames.sha256").write_text(
    "".join(f"{digest}  {name}\n" for name, digest in sorted(files.items())), encoding="utf-8"
)
print(f"DIVERSITY_NATIVE_PASS: {len(m['cases'])} real fights, {len(files)} verified-size native PNGs; human visual acceptance OPEN")
