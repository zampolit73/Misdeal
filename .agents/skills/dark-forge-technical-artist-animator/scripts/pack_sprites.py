#!/usr/bin/env python3
"""Pack existing equal-canvas PNG frames without changing their pixels.

Python 3.10+, Pillow. Natural filename order; outputs must share a directory
outside the input tree. No overwrite unless explicitly requested. This does
not create animation poses, extrude edges, or import assets into a game engine.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import math
import os
import re
import tempfile
from pathlib import Path

try:
    from PIL import Image
except ImportError as exc:
    raise SystemExit("Pillow is required: python -m pip install Pillow") from exc

DEFAULT_SCHEMA = "dark-forge-sprite-atlas-1"
DEFAULT_COLUMNS, DEFAULT_FPS, DEFAULT_PADDING = 4, 12.0, 1
SCHEMAS = {"dark-forge-sprite-atlas-1", "dark-forge.sprite-atlas.v1"}
MAX_ATLAS_PIXELS = 64_000_000


def natural_key(path: Path) -> tuple:
    parts = tuple((1, int(s)) if s.isdigit() else (0, s.casefold())
                  for s in re.split(r"(\d+)", path.name))
    return parts, path.name  # deterministic tie-break for 1/01 and case variants


def collect_frames(directory: Path) -> list[Path]:
    if not directory.is_dir():
        raise ValueError(f"Input directory not found: {directory}")
    files = sorted((p for p in directory.iterdir()
                    if p.is_file() and p.suffix.lower() == ".png"), key=natural_key)
    if not files:
        raise ValueError(f"No PNG frames in {directory}")
    names = [p.stem for p in files]
    if len(names) != len(set(names)):
        raise ValueError("Duplicate frame names (filename stems); use unique IDs")
    return files


def same_file(a: Path, b: Path) -> bool:
    return a.resolve() == b.resolve() or (a.exists() and b.exists() and a.samefile(b))


def check_outputs(frames_dir: Path, files: list[Path], png: Path, meta: Path,
                  overwrite: bool) -> None:
    if png.suffix.lower() != ".png" or meta.suffix.lower() != ".json":
        raise ValueError("Output PNG must end .png and metadata must end .json")
    if same_file(png, meta):
        raise ValueError("Atlas PNG and JSON must use distinct paths")
    for out in (png, meta):
        if any(same_file(out, source) for source in files):
            raise ValueError("Output path matches an input frame (including links)")
        if out.resolve().is_relative_to(frames_dir.resolve()):
            raise ValueError("Outputs must be outside the input directory tree")
        if out.is_symlink():
            raise ValueError("Output path is a symlink; choose a regular output file")
        if out.exists() and (not out.is_file() or not overwrite):
            raise ValueError(f"Output exists; choose another path or use --overwrite: {out}")
    if png.parent.resolve() != meta.parent.resolve():
        raise ValueError("Atlas PNG and JSON must share the same directory")


def pack(frames_dir: Path, output_png: Path, output_json: Path,
         *, columns: int = DEFAULT_COLUMNS, fps: float = DEFAULT_FPS,
         padding: int = DEFAULT_PADDING, pivot_x: float = 0.5, pivot_y: float = 1.0,
         clip: str = "unnamed", schema: str = DEFAULT_SCHEMA,
         overwrite: bool = False) -> dict:
    if type(columns) is not int or not 1 <= columns <= 256:
        raise ValueError("columns must be an integer in 1..256")
    if type(padding) is not int or not 0 <= padding <= 128:
        raise ValueError("padding must be an integer in 0..128")
    if type(fps) not in (int, float) or not math.isfinite(fps) or not 0.01 <= fps <= 240:
        raise ValueError("fps must be finite and in 0.01..240")
    if any(type(v) not in (int, float) or not math.isfinite(v) or not 0 <= v <= 1
           for v in (pivot_x, pivot_y)):
        raise ValueError("pivot must be finite and normalized in [0,1]")
    if not isinstance(clip, str) or not clip.strip():
        raise ValueError("clip must be nonempty")
    if schema not in SCHEMAS:
        raise ValueError("Unknown atlas schema")
    files = collect_frames(frames_dir)
    check_outputs(frames_dir, files, output_png, output_json, overwrite)
    dimensions = None
    # Check headers and allocation bounds before decoding all frames.
    for path in files:
        with Image.open(path) as raw:
            if raw.format != "PNG":
                raise ValueError(f"Not a PNG: {path.name}")
            if getattr(raw, "n_frames", 1) != 1:
                raise ValueError(f"Animated PNG needs explicit frame extraction: {path.name}")
            if dimensions is None:
                dimensions = raw.size
            if raw.size != dimensions:
                raise ValueError(f"Mismatched canvas: {path.name}: {raw.size} vs {dimensions}")
    width, height = dimensions
    cols = min(columns, len(files))
    rows = math.ceil(len(files) / cols)
    legacy = schema == "dark-forge.sprite-atlas.v1"
    cell_w, cell_h = width + (padding if legacy else 2 * padding), height + (padding if legacy else 2 * padding)
    sheet_size = (cols * cell_w - (padding if legacy else 0),
                  rows * cell_h - (padding if legacy else 0))
    if max(sheet_size) > 16384 or sheet_size[0] * sheet_size[1] > MAX_ATLAS_PIXELS:
        raise ValueError(f"Atlas too large: {sheet_size}; split the clip")
    atlas = Image.new("RGBA", sheet_size, (0, 0, 0, 0))
    entries, warnings, seen_pixels = [], [], {}
    for i, path in enumerate(files):
        with Image.open(path) as raw:
            rgba = raw.convert("RGBA")
        pixel_digest = hashlib.sha256(rgba.tobytes()).hexdigest()
        if pixel_digest in seen_pixels:
            warnings.append(f"Duplicate RGBA pixels: {path.name} == {seen_pixels[pixel_digest]}; verify intentional hold")
        seen_pixels[pixel_digest] = path.name
        extrema = rgba.getchannel("A").getextrema()
        if extrema == (255, 255):
            warnings.append(f"Frame has no transparent pixels: {path.name}")
        elif extrema == (0, 0):
            warnings.append(f"Fully transparent frame: {path.name}")
        x = (i % cols) * cell_w + (0 if legacy else padding)
        y = (i // cols) * cell_h + (0 if legacy else padding)
        atlas.paste(rgba, (x, y))  # no mask: preserve original RGBA, including alpha=128
        if legacy:
            entries.append({"index": i, "source": path.name, "rect": [x, y, width, height]})
        else:
            entries.append({"index": i, "name": path.stem, "x": x, "y": y,
                            "width": width, "height": height,
                            "duration_ms": max(1, round(1000.0 / fps)),
                            "pivot": {"x": pivot_x, "y": pivot_y},
                            "source_filename": path.name,
                            "source_sha256": hashlib.sha256(path.read_bytes()).hexdigest()})
    if legacy:
        manifest = {"schema": schema, "atlas": output_png.name, "canvas_size": list(sheet_size),
                    "frame_size": [width, height], "frame_count": len(entries), "columns": cols,
                    "rows": rows, "fps": fps, "padding": padding,
                    "pivot_normalized": [pivot_x, pivot_y], "alpha": True, "frames": entries,
                    "warnings": warnings}
    else:
        manifest = {"schema": schema, "clip": clip, "image": output_png.name,
                    "sheet": {"width": sheet_size[0], "height": sheet_size[1], "columns": cols,
                              "rows": rows, "padding": padding, "cell_width": cell_w, "cell_height": cell_h},
                    "fps": fps, "frame_count": len(entries), "loop": None,
                    "frames": entries, "warnings": warnings,
                    "notes": "fps is authoritative; duration_ms is rounded. Loop/events/engine import require separate specification."}
    raw_json = json.dumps(manifest, indent=2, ensure_ascii=False, allow_nan=False) + "\n"
    output_png.parent.mkdir(parents=True, exist_ok=True)
    temporary = []
    try:
        for suffix in (".png", ".json"):
            fd, name = tempfile.mkstemp(prefix=".atlas-", suffix=suffix, dir=output_png.parent)
            os.close(fd)
            temporary.append(Path(name))
        atlas.save(temporary[0], format="PNG")
        temporary[1].write_text(raw_json, encoding="utf-8")
        # Both files are fully written before publication. Each replace is atomic;
        # the pair is not a filesystem transaction and should not be read mid-build.
        check_outputs(frames_dir, files, output_png, output_json, overwrite)
        os.replace(temporary[0], output_png)
        os.replace(temporary[1], output_json)
    finally:
        for tmp in temporary:
            tmp.unlink(missing_ok=True)
    return manifest


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--input-dir", "--input", dest="input_dir", required=True, type=Path)
    ap.add_argument("--output-png", "--output", dest="output_png", required=True, type=Path)
    ap.add_argument("--output-json", "--meta", dest="output_json", required=True, type=Path)
    ap.add_argument("--columns", type=int, default=DEFAULT_COLUMNS)
    ap.add_argument("--fps", type=float, default=DEFAULT_FPS)
    ap.add_argument("--padding", type=int, default=DEFAULT_PADDING)
    ap.add_argument("--pivot-x", type=float, default=0.5)
    ap.add_argument("--pivot-y", type=float, default=1.0)
    ap.add_argument("--clip", default="unnamed")
    ap.add_argument("--schema", choices=sorted(SCHEMAS), default=DEFAULT_SCHEMA)
    ap.add_argument("--overwrite", action="store_true", help="Replace existing exports, never source frames")
    args = ap.parse_args()
    try:
        result = pack(args.input_dir, args.output_png, args.output_json, columns=args.columns,
                      fps=args.fps, padding=args.padding, pivot_x=args.pivot_x, pivot_y=args.pivot_y,
                      clip=args.clip, schema=args.schema, overwrite=args.overwrite)
    except (ValueError, OSError, Image.DecompressionBombError) as exc:
        ap.exit(2, f"ERROR: {exc}\n")
    print(f"OK: {result['frame_count']} frames; {result['schema']}; manifest {args.output_json}")
    for warning in result["warnings"]:
        print(f"WARNING: {warning}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
