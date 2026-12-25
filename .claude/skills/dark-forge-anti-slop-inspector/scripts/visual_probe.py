#!/usr/bin/env python3
"""Read-only raster audit and screenshot comparison. Requires Pillow."""
import argparse
import fnmatch
import hashlib
import json
from collections import defaultdict
from pathlib import Path
from PIL import Image, ImageChops, ImageStat

EXTENSIONS = {".png", ".webp", ".jpg", ".jpeg", ".bmp"}
FIELDS = {"glob", "size", "grid", "max_colors", "require_transparency", "allow_empty_cells"}


def load_rules(path):
    if not path:
        return []
    data = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(data, dict) or not isinstance(data.get("rules"), list):
        raise ValueError("rules must be a JSON object containing a rules array")
    for rule in data["rules"]:
        if not isinstance(rule, dict) or not isinstance(rule.get("glob"), str):
            raise ValueError("each rule must have a glob")
        if set(rule) - FIELDS:
            raise ValueError(f"unknown rule keys: {set(rule) - FIELDS}")
        for key in ("size", "grid"):
            if key in rule and (not isinstance(rule[key], list) or len(rule[key]) != 2
                                or any(type(i) is not int or i < 1 for i in rule[key])):
                raise ValueError(f"{key} must be two positive integers")
        if "max_colors" in rule and (type(rule["max_colors"]) is not int or rule["max_colors"] < 1):
            raise ValueError("max_colors must be a positive integer")
        for key in ("require_transparency", "allow_empty_cells"):
            if key in rule and type(rule[key]) is not bool:
                raise ValueError(f"{key} must be a boolean")
    return data["rules"]


def effective_rules(relative, rules):
    result = {}
    for rule in rules:
        if fnmatch.fnmatchcase(relative, rule["glob"]):
            result.update({k: v for k, v in rule.items() if k != "glob"})
    return result


def read_rgba(p):
    with Image.open(p) as img:
        if getattr(img, "n_frames", 1) != 1:
            raise ValueError("animated image not supported; export frames explicitly")
        return img.convert("RGBA")


def canonical(image):
    # Hidden RGB under fully transparent pixels is not visible.
    # Keep partial alpha and its RGB unchanged.
    alpha = image.getchannel("A")
    opaque_mask = alpha.point(lambda a: 255 if a else 0)
    return Image.composite(image, Image.new("RGBA", image.size), opaque_mask)


def inspect(path, relative, rule):
    image = canonical(read_rgba(path))
    w, h = image.size
    alpha = image.getchannel("A")
    hist = alpha.histogram()
    num = w * h
    visible = num - hist[0]
    # Bound additional set size by actual distinct colors, not number of pixels.
    # getcolors may return None on huge images; then count is unknown, not guessed.
    colors = image.getcolors(maxcolors=min(num, 1_000_000))
    color_count = sum(1 for _, rgba in colors if rgba[3]) if colors is not None else None
    res = {
        "path": relative, "size": [w, h],
        "alpha_bbox": alpha.getbbox(),
        "transparent_pixels": hist[0],
        "partial_alpha_pixels": sum(hist[1:255]),
        "visible_pixels": visible,
        "visible_rgba_colors": color_count,
        "rgba_sha256": hashlib.sha256(f"{w}x{h}:".encode() + image.tobytes()).hexdigest(),
        "rules": rule, "violations": [], "warnings": [],
    }
    bad = res["violations"]
    if "size" in rule and [w, h] != rule["size"]:
        bad.append("size mismatch")
    if rule.get("require_transparency") and hist[255] == num:
        bad.append("no transparent or partial-alpha pixels")
    if "max_colors" in rule:
        limit = rule["max_colors"]
        if color_count is None:
            # More than one million unique RGBA including possibly transparent black.
            if limit < 1_000_000:
                bad.append("visible colors exceed max_colors")
            else:
                res["warnings"].append("cannot determine exact color count for this limit")
        elif color_count > limit:
            bad.append("visible colors exceed max_colors")
    if not visible:
        res["warnings"].append("entire image transparent")
    if "grid" in rule:
        cols, rows = rule["grid"]
        if cols * rows > 10000:
            raise ValueError("grid exceeds 10000 cells; split audit")
        if w % cols or h % rows or cols > w or rows > h:
            bad.append("size not divisible into nonempty grid cells")
        else:
            cw, ch = w // cols, h // rows
            cells = []
            for y in range(rows):
                for x in range(cols):
                    bbox = alpha.crop((x*cw, y*ch, (x+1)*cw, (y+1)*ch)).getbbox()
                    cells.append({"column": x, "row": y, "alpha_bbox_local": bbox})
                    if bbox is None and rule.get("allow_empty_cells") is False:
                        bad.append(f"empty cell ({x},{y})")
            res["grid"] = {"columns": cols, "rows": rows, "cell_size": [cw, ch], "cells": cells}
    res["status"] = "FAIL" if bad else ("MEASURED" if not rule or res["warnings"] else "PASS")
    return res


def scan(args):
    root = args.root.resolve()
    if not root.exists():
        raise ValueError(f"input does not exist: {root}")
    rules = load_rules(args.rules)
    files = ([root] if root.is_file() else
             sorted(p for p in root.rglob("*") if p.is_file() and not p.is_symlink() and p.suffix.lower() in EXTENSIONS))
    if not files:
        raise ValueError("no supported raster files found")
    results, errors = [], []
    duplicates = defaultdict(list)
    for file in files:
        relative = file.name if root.is_file() else file.relative_to(root).as_posix()
        try:
            record = inspect(file, relative, effective_rules(relative, rules))
            results.append(record)
            duplicates[record["rgba_sha256"]].append(relative)
        except (OSError, ValueError, Image.DecompressionBombError) as ex:
            errors.append({"path": relative, "error": str(ex)})
    failed = sum(r["status"] == "FAIL" for r in results)
    incomplete = sum(r["status"] == "MEASURED" and bool(r["rules"]) for r in results)
    report = {
        "mode": "scan", "root": str(root),
        "status": "ERROR" if errors else "FAIL" if failed else "MEASURED" if not rules or incomplete or any(r["status"] == "MEASURED" for r in results) else "PASS",
        "files": len(files), "failed": failed, "files_with_incomplete_rules_or_warnings": incomplete,
        "results": results, "read_errors": errors,
        "exact_duplicate_groups": [items for items in duplicates.values() if len(items) > 1],
        "note": "Metrics and rule violations only; not an art-quality or AI-authorship classifier.",
    }
    return report, 2 if errors else 1 if failed else 0


def compare(args):
    a = canonical(read_rgba(args.baseline))
    b = canonical(read_rgba(args.current))
    report = {"mode": "compare", "baseline": str(args.baseline), "current": str(args.current),
              "baseline_size": a.size, "current_size": b.size, "threshold": args.threshold}
    if a.size != b.size:
        return dict(report, status="FAIL", reason="different image sizes; no pixel comparison"), 1
    d = ImageChops.difference(a, b)
    bands = d.split()
    max_diff = bands[0]
    for band in bands[1:]:
        max_diff = ImageChops.lighter(max_diff, band)
    mask = max_diff.point(lambda i: 255 if i else 0)
    total = a.width * a.height
    changed = mask.histogram()[255]
    fraction = changed / total
    if args.diff:
        args.diff.parent.mkdir(parents=True, exist_ok=True)
        # Exact changed pixels in red; unchanged pixels dark gray.
        heatmap = Image.composite(Image.new("RGB", a.size, "#ff3030"),
                                   Image.new("RGB", a.size, "#202020"), mask)
        heatmap.save(args.diff)
    fail = args.threshold is not None and fraction > args.threshold
    status = "MEASURED" if args.threshold is None else "FAIL" if fail else "PASS"
    report.update(status=status, changed_pixels=changed, changed_fraction=fraction,
                  mean_absolute_rgba_difference=sum(ImageStat.Stat(d).mean) / 4 / 255,
                  changed_bbox=mask.getbbox(),
                  note="Compare only matching state/renderer. A diff is not proof of slop or art quality.")
    return report, int(fail)


def valid_threshold(raw):
    value = float(raw)
    if not 0 <= value <= 1:
        raise argparse.ArgumentTypeError("threshold must be between 0 and 1")
    return value


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    s = sub.add_parser("scan", help="measure raster assets, optionally check explicit rules")
    s.add_argument("root", type=Path)
    s.add_argument("--rules", type=Path)
    s.add_argument("--out", type=Path)
    c = sub.add_parser("compare", help="compare equally-sized screenshots")
    c.add_argument("baseline", type=Path)
    c.add_argument("current", type=Path)
    c.add_argument("--threshold", type=valid_threshold, help="allowed fraction of changed pixels")
    c.add_argument("--diff", type=Path, help="optional PNG changed-pixel map (new file)")
    c.add_argument("--out", type=Path)
    args = parser.parse_args()
    try:
        output_paths = [p.resolve() for p in (args.out, getattr(args, "diff", None)) if p]
        if len(output_paths) != len(set(output_paths)):
            raise ValueError("output paths must be distinct")
        # Never overwrite any file (including source images or baselines).
        for p in output_paths:
            if p.exists():
                raise ValueError(f"output already exists: {p}; use a new path")
        if args.command == "compare" and args.diff and args.diff.suffix.lower() != ".png":
            raise ValueError("diff output must be PNG")
        report, code = scan(args) if args.command == "scan" else compare(args)
    except (OSError, ValueError, Image.DecompressionBombError) as ex:
        report, code = {"status": "ERROR", "error": str(ex)}, 2
    payload = json.dumps(report, indent=2, ensure_ascii=True)
    if args.out and not args.out.exists() and code != 2:
        args.out.parent.mkdir(parents=True, exist_ok=True)
        with args.out.open("x", encoding="utf-8") as out:
            out.write(payload + "\n")
    print(payload)
    return code


if __name__ == "__main__":
    raise SystemExit(main())
