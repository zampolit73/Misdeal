#!/usr/bin/env python3
"""Technical export of a single original 25-pose atlas. No generated pose/filler."""
from pathlib import Path
import base64
import hashlib
import io
import json
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets/source_archive/combat_diversity_kennels_hound/hound_b_master.png"
OUTPUT = ROOT / "assets/pixel/units/qa_combat_diversity_kennels/hound_b.webp.b64"
COUNTS = (4, 6, 6, 3, 6)
STATES = ("idle", "walk", "attack", "hit", "death")

def pack():
    original = Image.open(SOURCE)
    assert original.mode == "RGBA" and original.size == (1374, 1145)
    # Source generated 6x5 exact 229px cells with weak alpha noise on blank areas.
    # Only threshold alpha and nearest-neighbor scale; no repaint, separate
    # cell morphology, per-pose resizing, invented drawings or mirroring.
    # The source grid stays aligned horizontally. Sole (last material row) is y=92.
    atlas = Image.new("RGBA", (576, 480))
    seen = set()
    report = []
    for row, count in enumerate(COUNTS):
        for col in range(6):
            source = original.crop((col*229, row*229, (col+1)*229, (row+1)*229))
            mask = source.getchannel("A").point(lambda v: 255 if v >= 128 else 0)
            bbox = mask.getbbox()
            if col >= count:
                assert bbox is None, (row, col, "nonempty unused cell")
                continue
            assert bbox is not None
            source.putalpha(mask)
            sprite = source.resize((92, 92), Image.Resampling.NEAREST)
            bounds = sprite.getchannel("A").getbbox()
            assert bounds is not None
            cell = Image.new("RGBA", (96, 96))
            # Constant x offset and scale; vertical translation to floor only.
            x, y = 2, 93 - bounds[3]
            assert y >= 0
            cell.paste(sprite, (x, y), sprite.getchannel("A"))
            bounds = cell.getchannel("A").getbbox()
            assert bounds is not None and bounds[0] >= 2 and bounds[2] <= 94
            assert bounds[1] >= 2 and bounds[3] == 93
            fingerprint = hashlib.sha256(cell.tobytes()).hexdigest()
            assert fingerprint not in seen, (row, col, "identical pose")
            seen.add(fingerprint)
            atlas.paste(cell, (col*96, row*96))
            report.append({"state": STATES[row], "cel": col, "source_alpha_bounds": list(bbox),
                           "packed_alpha_bounds": list(bounds), "sha256_rgba": fingerprint})
    assert len(seen) == 25
    output = io.BytesIO()
    atlas.save(output, format="WEBP", lossless=True, method=6, exact=True)
    raw = output.getvalue()
    decoded = Image.open(io.BytesIO(raw)).convert("RGBA")
    assert decoded.tobytes() == atlas.tobytes()
    OUTPUT.write_bytes(base64.b64encode(raw) + b"\n")
    print(json.dumps({"source_size": original.size, "source_sha256": hashlib.sha256(SOURCE.read_bytes()).hexdigest(),
        "export_size": atlas.size, "export_sha256": hashlib.sha256(OUTPUT.read_bytes()).hexdigest(),
        "binary_alpha_threshold": 128, "source_cell": 229, "scaled_cell": 92,
        "sole_y": 92, "distinct": len(seen), "empty": 5, "cells": report}, indent=2))

if __name__ == "__main__":
    pack()
