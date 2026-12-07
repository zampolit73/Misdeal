#!/usr/bin/env python3
"""Pack independent authored role cels from an exact source/layout manifest."""
import argparse
import base64
import hashlib
import io
import json
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
STATES = ("idle", "walk", "attack", "hit", "death")
COUNTS = (4, 6, 6, 3, 6)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def materialize(data, size, threshold):
    image = Image.open(io.BytesIO(data)).convert("RGBA")
    assert list(image.size) == size
    binary = image.getchannel("A").point(lambda a: 255 if a >= threshold else 0)
    image.putalpha(binary)
    clear = Image.new("RGBA", image.size)
    clear.paste(image, (0, 0), binary)
    return clear


def pack(role):
    # Keep the existing Armory outputs byte-identical; reuse the exact same
    # authored-cel packing contract for the independent Battery candidate.
    if role in ("battery_operator", "battery_sentry"):
        asset = role.removeprefix("battery_")
        source_dir = ROOT / f"assets/source_archive/combat_diversity_battery_{asset}"
        output = ROOT / f"assets/pixel/units/qa_combat_diversity_battery/{asset}_a.webp.b64"
    else:
        source_dir = ROOT / f"assets/source_archive/combat_diversity_armory_{role}"
        output = ROOT / f"assets/pixel/units/qa_combat_diversity_armory/{role}_b.webp.b64"
    layout_bytes = (source_dir / "layout.json").read_bytes()
    layout = json.loads(layout_bytes)
    width, height = layout["cell_size"]
    sole = layout["sole_y"]
    threshold = layout["binary_alpha_threshold"]
    sources, receipts = {}, {}
    for source_id, spec in layout["sources"].items():
        data = (source_dir / spec["file"]).read_bytes()
        sources[source_id] = materialize(data, spec["size"], threshold)
        receipts[source_id] = {"file": spec["file"], "size": spec["size"],
                               "sha256": sha(data), "common_scale": spec["scale"]}
    assert [r["state"] for r in layout["rows"]] == list(STATES)
    atlas = Image.new("RGBA", (width * 6, height * 5))
    entries = []
    accounted = {}
    selected_rects = {}
    for row, spec in enumerate(layout["rows"]):
        state = spec["state"]
        source_id = spec["source"]
        image = sources[source_id]
        scale = receipts[source_id]["common_scale"]
        y0, y1 = spec["y"]
        columns, anchors = spec["x"], spec["anchors_x"]
        assert len(columns) == 7 and len(anchors) == 6
        assert 0 <= y0 < y1 <= image.height
        assert columns[0] == 0 and columns[-1] == image.width
        assert all(a < b for a, b in zip(columns, columns[1:]))
        # Each selected full row is partitioned exactly once; discarded source
        # rows stay immutable in the archive and are reported separately.
        for a, b in selected_rects.get(source_id, []):
            assert y1 <= a or y0 >= b
        selected_rects.setdefault(source_id, []).append((y0, y1))
        # Optional piecewise column boundary for overlapping x-projections
        # of disjoint silhouettes. Every scanline is still partitioned once.
        bands = spec.get("bands", [{"y": [y0, y1], "x": columns}])
        assert bands[0]["y"][0] == y0 and bands[-1]["y"][1] == y1
        for bi, band in enumerate(bands):
            assert band["y"][0] < band["y"][1]
            assert bi == 0 or bands[bi-1]["y"][1] == band["y"][0]
            assert len(band["x"]) == 7 and band["x"][0] == 0 and band["x"][-1] == image.width
            assert all(a < b for a, b in zip(band["x"], band["x"][1:]))
        material_count = 0
        for col in range(6):
            rect = (min(b["x"][col] for b in bands), y0,
                    max(b["x"][col+1] for b in bands), y1)
            crop = Image.new("RGBA", (rect[2]-rect[0], y1-y0))
            for band in bands:
                a, b = band["x"][col:col+2]
                u, v = band["y"]
                crop.paste(image.crop((a, u, b, v)), (a-rect[0], u-y0))
            bbox = crop.getchannel("A").getbbox()
            if col >= COUNTS[row]:
                assert bbox is None, (state, col, bbox)
                continue
            assert bbox is not None
            material = crop.crop(bbox)
            scaled_size = (round(material.width * scale), round(material.height * scale))
            resized = material.resize(scaled_size, Image.Resampling.NEAREST)
            used = resized.getchannel("A").getbbox()
            assert used is not None
            x = width // 2 + round((rect[0] + bbox[0] - anchors[col]) * scale)
            y = sole + 1 - used[3]
            assert x >= 0 and y >= 0 and x + resized.width <= width and y + resized.height <= height
            cel = Image.new("RGBA", (width, height))
            cel.paste(resized, (x, y))
            packed = cel.getchannel("A").getbbox()
            assert packed[0] >= 2 and packed[1] >= 2 and packed[2] <= width - 2 and packed[3] == sole + 1
            atlas.paste(cel, (col * width, row * height))
            material_count += crop.getchannel("A").histogram()[255]
            entries.append({"state": state, "cel": col, "source": source_id,
                            "source_crop": list(rect), "source_alpha_bounds": list(bbox),
                            "packed_alpha_bounds": list(packed), "sha256_rgba": sha(cel.tobytes()),
                            "scaled_size": list(scaled_size), "paste_xy": [x, y]})
        assert material_count == image.crop((0, y0, image.width, y1)).getchannel("A").histogram()[255]
        accounted[state] = material_count
    assert len(entries) == len({e["sha256_rgba"] for e in entries}) == 25
    for sid, im in sources.items():
        total = im.getchannel("A").histogram()[255]
        used = sum(accounted[r["state"]] for r in layout["rows"] if r["source"] == sid)
        receipts[sid].update({"material_total": total, "selected_material": used,
                              "unselected_material": total - used})
    buf = io.BytesIO()
    atlas.save(buf, "WEBP", lossless=True, quality=100, method=6, exact=True)
    raw = buf.getvalue()
    assert Image.open(io.BytesIO(raw)).convert("RGBA").tobytes() == atlas.tobytes()
    encoded = base64.b64encode(raw) + b"\n"
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_bytes(encoded)
    (source_dir / "export.json").write_text(json.dumps({
        "layout_sha256": sha(layout_bytes), "sources": receipts, "export_size": list(atlas.size),
        "export_sha256": sha(encoded), "cell_size": [width, height], "sole_y": sole,
        "binary_alpha_threshold": threshold, "distinct": 25, "empty": 5,
        "source_material_pixels_accounted_for": accounted, "cells": entries
    }, indent=2) + "\n")
    print(f"ARMORY_ROLE_PACK_PASS {role}: {atlas.size}; 25 distinct, 5 clear; {sum(accounted.values())} selected source pixels")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("role", choices=["armorer", "watchman", "battery_operator", "battery_sentry"])
    pack(parser.parse_args().role)
