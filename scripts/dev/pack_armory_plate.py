#!/usr/bin/env python3
"""Deterministic packing of the owner-selected B plate master (no pose synthesis)."""
import base64
import hashlib
import io
import json
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets/source_archive/combat_diversity_armory_plate"
OUTPUT = ROOT / "assets/pixel/units/qa_combat_diversity_armory/plate_b.webp.b64"
STATES = ("idle", "walk", "attack", "hit", "death")
COUNTS = (4, 6, 6, 3, 6)
ROWS = (0, 205, 406, 625, 820, 1024)
COLUMNS = (0, 256, 512, 768, 1024, 1280, 1536)
ATTACK_COLUMNS = (0, 256, 512, 768, 1052, 1280, 1536)
ANCHORS_X = (134, 386, 638, 890, 1142, 1394)
WIDTH, HEIGHT, SOLE = 160, 104, 100
SCALE = 0.44
THRESHOLD = 128


def digest(data):
    return hashlib.sha256(data).hexdigest()


def main():
    source_bytes = (SOURCE / "plate_b_master.webp").read_bytes()
    image = Image.open(io.BytesIO(source_bytes)).convert("RGBA")
    assert image.size == (1536, 1024)
    binary = image.getchannel("A").point(lambda a: 255 if a >= THRESHOLD else 0)
    image.putalpha(binary)
    # Zero invisible RGB without changing any visible source pixel.
    clear = Image.new("RGBA", image.size)
    clear.paste(image, (0, 0), binary)
    image = clear
    atlas = Image.new("RGBA", (WIDTH * 6, HEIGHT * 5))
    entries = []
    material_count = 0
    for row, state in enumerate(STATES):
        columns = ATTACK_COLUMNS if state == "attack" else COLUMNS
        for col in range(6):
            rect = (columns[col], ROWS[row], columns[col+1], ROWS[row+1])
            source = image.crop(rect)
            bbox = source.getchannel("A").getbbox()
            if col >= COUNTS[row]:
                assert bbox is None, (state, col, bbox)
                continue
            assert bbox is not None
            material = source.crop(bbox)
            # Source column body pivot and a single common scale retain weapon
            # reach relative to body; only crop and translate, never deform.
            width = round(material.width * SCALE)
            height = round(material.height * SCALE)
            resized = material.resize((width, height), Image.Resampling.NEAREST)
            used = resized.getchannel("A").getbbox()
            assert used is not None
            x = WIDTH // 2 + round((rect[0] + bbox[0] - ANCHORS_X[col]) * SCALE)
            y = SOLE + 1 - used[3]
            assert x >= 0 and y >= 0 and x+width <= WIDTH and y+height <= HEIGHT
            cell = Image.new("RGBA", (WIDTH, HEIGHT))
            cell.paste(resized, (x, y))
            packed = cell.getchannel("A").getbbox()
            assert packed[0] >= 2 and packed[1] >= 2 and packed[2] <= WIDTH-2 and packed[3] == SOLE+1
            atlas.paste(cell, (col*WIDTH, row*HEIGHT))
            material_count += source.getchannel("A").histogram()[255]
            entries.append({"state": state, "cel": col, "source_crop": list(rect),
                            "source_alpha_bounds": list(bbox), "packed_alpha_bounds": list(packed),
                            "sha256_rgba": digest(cell.tobytes()),
                            "scaled_size": [width,height], "paste_xy":[x,y]})
    assert material_count == binary.histogram()[255]
    assert len(entries) == len({e["sha256_rgba"] for e in entries}) == 25
    buf = io.BytesIO()
    atlas.save(buf, "WEBP", lossless=True, quality=100, method=6, exact=True)
    raw = buf.getvalue()
    assert Image.open(io.BytesIO(raw)).convert("RGBA").tobytes() == atlas.tobytes()
    encoded = base64.b64encode(raw) + b"\n"
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_bytes(encoded)
    (SOURCE / "export.json").write_text(json.dumps({
        "source_size": [1536,1024], "source_sha256": digest(source_bytes),
        "export_size": list(atlas.size), "export_sha256": digest(encoded),
        "cell_size": [WIDTH, HEIGHT], "binary_alpha_threshold": THRESHOLD,
        "common_scale": SCALE, "source_row_boundaries": ROWS,
        "source_column_boundaries": COLUMNS, "source_attack_column_boundaries": ATTACK_COLUMNS,
        "source_anchor_x": ANCHORS_X, "sole_y": SOLE, "distinct":25,"empty":5,
        "source_material_pixels_accounted_for": material_count, "cells": entries
    }, indent=2)+"\n")
    print(f"PLATE_PACK_PASS: {atlas.size}, 25 distinct padded cels, five empty, {material_count} source material pixels")


if __name__ == "__main__":
    main()
