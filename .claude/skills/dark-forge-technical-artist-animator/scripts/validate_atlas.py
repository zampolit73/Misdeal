#!/usr/bin/env python3
"""Validate either DARK FORGE atlas schema against its real PNG and grid.

Does not validate animation aesthetics, source authenticity, or engine import.
"""
from __future__ import annotations

import argparse
import json
import math
from pathlib import Path

try:
    from PIL import Image
except ImportError as exc:
    raise SystemExit("Pillow is required: python -m pip install Pillow") from exc


def strict_object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"Duplicate JSON key: {key}")
        result[key] = value
    return result


def finite_number(value):
    number = float(value)
    if not math.isfinite(number):
        raise ValueError("Non-finite JSON number")
    return number


def reject_constant(value):
    raise ValueError(f"Non-standard JSON constant: {value}")


def is_posint(value) -> bool:
    return type(value) is int and value > 0


def is_nonnegative_int(value) -> bool:
    return type(value) is int and value >= 0


def normalized(value) -> bool:
    return type(value) in (int, float) and math.isfinite(value) and 0 <= value <= 1


def validate(path: Path) -> tuple[list[str], list[str]]:
    errors, warnings = [], []
    try:
        data = json.loads(path.read_text(encoding="utf-8"), parse_constant=reject_constant,
                          parse_float=finite_number, object_pairs_hook=strict_object)
    except (OSError, ValueError, UnicodeError) as exc:
        return [f"Cannot load JSON: {exc}"], warnings
    if not isinstance(data, dict):
        return ["Manifest JSON must be an object"], warnings
    schema = data.get("schema")
    if schema not in ("dark-forge-sprite-atlas-1", "dark-forge.sprite-atlas.v1"):
        return ["Unknown or missing schema"], warnings
    legacy = schema == "dark-forge.sprite-atlas.v1"
    filename = data.get("atlas" if legacy else "image")
    if (not isinstance(filename, str) or not filename or Path(filename).name != filename
            or "\\" in filename or not filename.lower().endswith(".png")):
        return ["image must be a local PNG filename next to manifest"], warnings
    try:
        with Image.open(path.parent / filename) as image:
            if image.format != "PNG":
                return ["Atlas file is not a PNG"], warnings
            if getattr(image, "n_frames", 1) != 1:
                return ["Atlas must be a static PNG"], warnings
            image.load()
            actual_size = image.size
            if image.mode != "RGBA":
                errors.append(f"Atlas image mode {image.mode}; expected RGBA")
    except (OSError, ValueError, Image.DecompressionBombError) as exc:
        return [f"Cannot read image: {exc}"], warnings
    frames = data.get("frames")
    if not isinstance(frames, list) or not frames:
        return errors + ["frames must be a non-empty array"], warnings
    if not is_posint(data.get("frame_count")) or data["frame_count"] != len(frames):
        errors.append("frame_count must be an integer equal to frames length")
    fps = data.get("fps")
    valid_fps = type(fps) in (int, float) and math.isfinite(fps) and 0.01 <= fps <= 240
    if not valid_fps:
        errors.append("fps must be finite and in 0.01..240")
    if legacy:
        sheet = data
        canvas = data.get("canvas_size")
        frame_size = data.get("frame_size")
        if data.get("alpha") is not True:
            errors.append("alpha must be true for the RGBA atlas")
    else:
        sheet = data.get("sheet")
        if not isinstance(sheet, dict):
            return errors + ["sheet must be an object"], warnings
        canvas = [sheet.get("width"), sheet.get("height")]
        frame_size = None
        if not isinstance(data.get("clip"), str) or not data["clip"].strip():
            errors.append("clip must be a nonempty string")
        if data.get("loop") is None:
            warnings.append("loop not specified; set it in animation spec/integration")
        elif type(data["loop"]) is not bool:
            errors.append("loop must be boolean or null")
    if not isinstance(canvas, list) or len(canvas) != 2 or not all(is_posint(v) for v in canvas):
        errors.append("Sheet dimensions must be two positive integers")
    elif tuple(canvas) != actual_size:
        errors.append(f"Sheet dimensions mismatch JSON {canvas} vs PNG {actual_size}")
    columns, rows, padding = (sheet.get(k) for k in ("columns", "rows", "padding"))
    valid_grid = is_posint(columns) and is_posint(rows) and is_nonnegative_int(padding)
    if not valid_grid:
        errors.append("columns/rows must be positive integers; padding must be nonnegative integer")
    elif columns > len(frames) or rows != math.ceil(len(frames) / columns):
        errors.append("Grid columns/rows disagree with frame count")
    seen_names = set()
    base_size = None
    for i, frame in enumerate(frames):
        prefix = f"frame[{i}]"
        if not isinstance(frame, dict):
            errors.append(f"{prefix} must be object")
            continue
        if type(frame.get("index")) is not int or frame["index"] != i:
            errors.append(f"{prefix}.index expected integer {i}")
        name = frame.get("source" if legacy else "name")
        if not isinstance(name, str) or not name.strip():
            errors.append(f"{prefix}.name missing")
        elif name in seen_names:
            errors.append(f"{prefix}.name duplicate: {name}")
        else:
            seen_names.add(name)
        rect = frame.get("rect") if legacy else [frame.get(k) for k in ("x", "y", "width", "height")]
        valid_rect = isinstance(rect, list) and len(rect) == 4 and all(is_nonnegative_int(v) for v in rect[:2]) and all(is_posint(v) for v in rect[2:])
        if not valid_rect:
            errors.append(f"{prefix}: invalid rectangle")
        else:
            x, y, w, h = rect
            if x + w > actual_size[0] or y + h > actual_size[1]:
                errors.append(f"{prefix}: rectangle out of PNG bounds")
            if base_size is None:
                base_size = (w, h)
            elif (w, h) != base_size:
                errors.append(f"{prefix}: inconsistent logical canvas")
            if valid_grid:
                cell_w, cell_h = w + (padding if legacy else 2 * padding), h + (padding if legacy else 2 * padding)
                offset = 0 if legacy else padding
                if (x, y) != ((i % columns) * cell_w + offset, (i // columns) * cell_h + offset):
                    errors.append(f"{prefix}: rectangle disagrees with declared grid/padding")
        pivot = data.get("pivot_normalized") if legacy else frame.get("pivot")
        values = pivot if legacy else ([pivot.get("x"), pivot.get("y")] if isinstance(pivot, dict) else None)
        if not isinstance(values, list) or len(values) != 2 or not all(normalized(v) for v in values):
            errors.append(f"{prefix}: pivot must have normalized x,y")
        if not legacy:
            duration = frame.get("duration_ms")
            if not is_posint(duration):
                errors.append(f"{prefix}: invalid duration_ms")
            elif valid_fps and duration != max(1, round(1000.0 / fps)):
                errors.append(f"{prefix}: duration_ms disagrees with authoritative fps")
    if base_size and valid_grid:
        w, h = base_size
        cw, ch = w + (padding if legacy else 2 * padding), h + (padding if legacy else 2 * padding)
        expected = (columns * cw - (padding if legacy else 0), rows * ch - (padding if legacy else 0))
        if expected != actual_size:
            errors.append("PNG size disagrees with grid/frame dimensions/padding")
        if legacy:
            if not isinstance(frame_size, list) or len(frame_size) != 2 or not all(is_posint(v) for v in frame_size) or tuple(frame_size) != base_size:
                errors.append("frame_size disagrees with frame rectangles")
        elif (type(sheet.get("cell_width")) is not int or type(sheet.get("cell_height")) is not int
              or (sheet["cell_width"], sheet["cell_height"]) != (cw, ch)):
            errors.append("cell_width/cell_height disagree with frame dimensions/padding")
    if len(frames) == 1:
        warnings.append("Single frame: no frame animation demonstrated")
    return errors, warnings


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("manifest", type=Path)
    args = ap.parse_args()
    errors, warnings = validate(args.manifest)
    for issue in errors:
        print(f"FAIL: {issue}")
    for warning in warnings:
        print(f"WARNING: {warning}")
    if errors:
        print(f"FAILED: {len(errors)} error(s)")
        return 1
    print("PASS: atlas PNG structure + JSON grid; animation and engine import not tested")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
