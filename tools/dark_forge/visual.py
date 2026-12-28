"""DARK FORGE 3.0. Measure real captures, never grant artistic approval."""
import argparse
import json
import math
import os
import statistics
from pathlib import Path


def measure(path):
    from PIL import Image, ImageFilter, ImageStat
    with Image.open(path) as src:
        if src.size != (1280, 720):
            raise ValueError(f"wrong capture size: {path}")
        rgba = src.convert("RGBA")
        if rgba.getchannel("A").getextrema()[1] == 0:
            raise ValueError(f"transparent capture: {path}")
        rgb = rgba.convert("RGB")
        gray = rgb.convert("L")
        if ImageStat.Stat(gray).stddev[0] < 1:
            raise ValueError(f"blank capture: {path}")
        small = rgb.resize((16, 9), Image.Resampling.BOX)
        return dict(grid=small.tobytes().hex(), mean=[round(v, 1) for v in ImageStat.Stat(rgb).mean],
                    edges=round(ImageStat.Stat(gray.filter(ImageFilter.FIND_EDGES)).mean[0], 2),
                    contrast=round(ImageStat.Stat(gray).stddev[0], 2))


def compare(actual, reference):
    # Coarse colour tiles reveal large layout changes even if the palette is stable.
    a, b = (bytes.fromhex(item["grid"]) for item in (actual, reference))
    if len(a) != 432 or len(b) != 432:
        raise ValueError("invalid visual reference")
    drift = statistics.mean(abs(x-y) for x, y in zip(a, b))
    tint = max(abs(x-y) for x, y in zip(actual["mean"], reference["mean"]))
    texture = abs(actual["edges"] - reference["edges"]) / max(1, reference["edges"])
    alerts = [label for label, value, limit in (("composition", drift, 12),
              ("palette", tint, 12), ("texture", texture, .35)) if value > limit]
    return dict(tile_delta=round(drift, 2), tint=round(tint, 2),
                edge_delta=round(texture, 3), review=alerts)


def tracks(data):
    """Optional labelled visible boxes [x,y,width,height] in ordered native frames."""
    if not data["frames"]:
        raise ValueError("empty track")
    limits = [data[k] for k in ("min_height", "max_height", "max_step", "max_overlap", "frame_ms")]
    if not all(math.isfinite(x) and x >= 0 for x in limits) or limits[0] > limits[1] or limits[3] > 1:
        raise ValueError("invalid limits")
    prior, failures = {}, []
    for i, frame in enumerate(data["frames"]):
        boxes = frame["actors"]
        if not boxes or not math.isfinite(frame["ms"]) or frame["ms"] <= 0:
            raise ValueError("missing frame measurements")
        if frame.get("planted"):
            if not set(frame["planted"]) <= boxes.keys() or not math.isfinite(data["max_slide"]) or data["max_slide"] < 0:
                raise ValueError("invalid planted tracks")
        if frame["ms"] > limits[4]:
            failures.append([i, "frame_budget"])
        for name, (x,y,w,h) in boxes.items():
            if not all(math.isfinite(v) for v in (x,y,w,h)) or min(w,h) <= 0:
                raise ValueError("invalid actor")
            if not limits[0] <= h <= limits[1]:
                failures.append([i, name, "scale"])
            if name in prior and math.dist((x,y), prior[name][:2]) > limits[2]:
                failures.append([i, name, "motion"])
            if name in frame.get("planted", []) and name in prior:
                px, py, pw, ph = prior[name]
                if math.dist((px+pw/2,py+ph), (x+w/2,y+h)) > data["max_slide"]:
                    failures.append([i, name, "foot_slide"])
            for other, (u,v,a,b) in boxes.items():
                if other <= name:
                    continue
                area = max(0, min(x+w,u+a)-max(x,u))*max(0, min(y+h,v+b)-max(y,v))
                if area/min(w*h,a*b) > limits[3]:
                    failures.append([i, name, other, "overlap"])
        prior = boxes
    return failures


def motion(samples, times):
    if len(times) < 45 or any(b < a for a,b in zip(times,times[1:])):
        raise ValueError("incomplete timing trace")
    if len(samples) < 2 or not all(math.isfinite(s["y"]) and 0 <= s["alpha"] <= 1 for s in samples):
        raise ValueError("invalid modal trace")
    steps = [abs(a["y"]-b["y"]) for a,b in zip(samples,samples[1:]) if b["frame"] == a["frame"]+1]
    return dict(samples=len(samples), max_y_step=round(max(steps), 2),
                max_capture_interval_ms=max(b-a for a,b in zip(times,times[1:])))


def verify_set(names, expected):
    if not names or len(names) != len(set(names)):
        raise ValueError("empty or duplicated scene captures")
    if expected is not None and sorted(names) != sorted(expected):
        raise ValueError(f"Capture set mismatch: expected {expected}, received {names}")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("folder", type=Path)
    parser.add_argument("--reference", type=Path)
    parser.add_argument("--tracks", type=Path)
    parser.add_argument("--revision", required=True)
    parser.add_argument("--expected", nargs="+")
    args = parser.parse_args()
    folder = args.folder
    def read(p):
        return json.loads(p.read_text(encoding="utf-8"))
    ref = read(args.reference) if args.reference else {}
    report = dict(revision=args.revision, reference=ref.get("revision"), scenes={}, comparison={})
    images = sorted(folder.glob("[0-9][0-9]-*.png"))
    verify_set([image.stem[3:] for image in images], args.expected)
    for image in images:
        name = image.stem[3:]
        actual = measure(image)
        report["scenes"][name] = actual
        print("FORGE_SCENE", name, json.dumps(actual))
        prev = ref.get("scenes", {}).get(name)
        result = compare(actual, prev) if prev else dict(review=["missing_reference"])
        report["comparison"][name] = result
        print("FORGE_DELTA", name, json.dumps(result))
        if result["review"]:
            print("::warning::Visual review required for", name, result["review"])
    report["motion"] = motion(read(folder/"d417/modal-samples.json"), read(folder/"d417/timings.json"))
    if "motion" in ref and report["motion"]["max_y_step"] > ref["motion"]["max_y_step"] * 1.25 + 1:
        report["comparison"]["modal"] = dict(review=["motion"])
        print("::warning::Review modal motion against the reference")
    print("FORGE_MOTION", json.dumps(report["motion"]))
    report["tracks"] = tracks(read(args.tracks)) if args.tracks else None
    (folder/"forge-visual.json").write_text(json.dumps(report, indent=2))
    if os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as f:
            print("### Visual review ·", args.revision, file=f)
            print("Technical comparison only. Inspect the original frames before acceptance.\n", file=f)
            for scene, row in report["comparison"].items():
                print("-", scene, "—", ", ".join(row["review"]) or "within thresholds", file=f)
    if report["tracks"]:
        raise SystemExit("Actor track limits exceeded")


if __name__ == "__main__":
    main()
