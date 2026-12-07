#!/usr/bin/env python3
"""Technical pack of original kennel handler source, preserving full strike weapon."""
from pathlib import Path
import base64
import hashlib
import io
import json
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets/source_archive/combat_diversity_kennels_handler/handler_b_master.png"
OUTPUT = ROOT / "assets/pixel/units/qa_combat_diversity_kennels/handler_b.webp.b64"
COUNTS = (4, 6, 6, 3, 6)
STATES = ("idle", "walk", "attack", "hit", "death")
SCALE = 82 / 229

def pack():
    original = Image.open(SOURCE)
    assert original.mode == "RGBA" and original.size == (1374, 1145)
    material = original.getchannel("A").point(lambda v: 255 if v >= 128 else 0)
    # Source attack cel 3's baton protrudes across nominal col 3/4 split.
    # Exact alpha-free gap x934..962 verified; use x948 as the boundary,
    # keeping every material pixel and never including the next actor.
    assert material.crop((934, 458, 963, 687)).getbbox() is None
    atlas = Image.new("RGBA", (576, 480))
    seen = set()
    report = []
    for row, count in enumerate(COUNTS):
        for col in range(6):
            nominal = col*229
            left = 948 if (row,col)==(2,4) else nominal
            right = 948 if (row,col)==(2,3) else (col+1)*229
            box = (left,row*229,right,(row+1)*229)
            source = original.crop(box)
            mask = material.crop(box)
            bbox = mask.getbbox()
            if col >= count:
                assert bbox is None, (row,col,"unused cell")
                continue
            assert bbox is not None
            source.putalpha(mask)
            sprite = source.resize((round(source.width*SCALE),82), Image.Resampling.NEAREST)
            bounds = sprite.getchannel("A").getbbox()
            assert bounds is not None
            cell = Image.new("RGBA", (96,96))
            x = 4 + round((left-nominal)*SCALE)
            y = 93-bounds[3]
            assert y >= 0
            # Material bounds checked before compositing so no clipping.
            assert 2 <= x+bounds[0] and x+bounds[2] <= 94 and 2 <= y+bounds[1]
            cell.paste(sprite,(x,y),sprite.getchannel("A"))
            bounds = cell.getchannel("A").getbbox()
            assert bounds is not None and bounds[3] == 93
            fingerprint = hashlib.sha256(cell.tobytes()).hexdigest()
            assert fingerprint not in seen
            seen.add(fingerprint)
            atlas.paste(cell,(col*96,row*96))
            report.append({"state":STATES[row],"cel":col,"source_crop":list(box),
                "source_alpha_bounds":list(bbox),"packed_alpha_bounds":list(bounds),"sha256_rgba":fingerprint})
    assert len(seen)==25
    out=io.BytesIO()
    atlas.save(out,format="WEBP",lossless=True,method=6,exact=True)
    raw=out.getvalue()
    assert Image.open(io.BytesIO(raw)).convert("RGBA").tobytes()==atlas.tobytes()
    OUTPUT.write_bytes(base64.b64encode(raw)+b"\n")
    print(json.dumps({"source_size":original.size,"source_sha256":hashlib.sha256(SOURCE.read_bytes()).hexdigest(),
      "export_size":atlas.size,"export_sha256":hashlib.sha256(OUTPUT.read_bytes()).hexdigest(),"binary_alpha_threshold":128,
      "source_cell":229,"scaled_cell":82,"source_attack_split_x":948,"sole_y":92,"distinct":len(seen),"empty":5,"cells":report},indent=2))

if __name__=="__main__":
    pack()
