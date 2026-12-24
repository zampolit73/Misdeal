"""Dealer motion invariants and measured capture overhead, not gameplay FPS."""
import json
import math
from pathlib import Path
import sys


def check(motion):
    for rate in (30,60,120):
        row = motion[str(rate)]
        if not all(math.isfinite(v) for v in row.values()) or row["frames"] != 12*rate:
            raise ValueError(f"Invalid trace at {rate} Hz")
        if row["lowest"] < 1.086 or row["min_pad_distance"] < .14:
            raise ValueError(f"Pad clearance at {rate} Hz")
        if (not .4 < row["max_curl"] < 1.2 or row["max_step"]*rate > 5.2
                or row["peak_acceleration"] > 170):
            raise ValueError(f"Finger motion outside baseline margin at {rate} Hz")
    heights = [v["lowest"] for v in motion.values()]
    if max(heights)-min(heights) > .002:
        raise ValueError("Rate-dependent floor clearance")


def report(root):
    log = (root/"motion.log").read_text()
    if "ERROR:" in log:
        raise ValueError("Engine error during playback")
    motion = json.loads(next(line[11:] for line in log.splitlines() if line.startswith("DF5_MOTION ")))
    check(motion)
    groups = {}
    for line in (root/"frames.jsonl").read_text().splitlines():
        frame = json.loads(line)
        rows = groups.setdefault(frame["take"], [])
        if frame["frame"] != len(rows) or not frame["camera"]:
            raise ValueError("Missing frame or camera")
        rows.append(frame)
    expected = dict(table=36, drum=72, stone=72, lift=72, candle=72, medium=72,
                    **{"return":36}, fury=50, smirk=50, grip=58, deal=58)
    if {k:len(v) for k,v in groups.items()} != expected:
        raise ValueError("Incomplete dealer coverage")
    stats = {}
    for name, rows in groups.items():
        info = {}
        for k in ("draws","primitives","texture_bytes","video_bytes","interval_us"):
            seq = sorted(row[k] for row in rows if row[k]>0)
            info[k] = dict(p50=seq[len(seq)//2],p95=seq[int(.95*len(seq))],peak=max(seq)) if seq else None
        stats[name] = info
    result = dict(source=(root/"source.txt").read_text().strip(), motion=motion, takes=stats,
                  note="24 Hz fixed step. Interval includes capture and JPEG I/O. Null = unsupported.")
    (root/"budgets.json").write_text(json.dumps(result,indent=2)+"\n")
    print("DF5_BUDGET_PASS",stats["table"])


if __name__=="__main__":
    report(Path(sys.argv[1]))
