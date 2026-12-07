#!/usr/bin/env python3
"""Reproduce the four independently authored, anchored armorer directional cels."""
import base64
import hashlib
import io
import json
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets/source_archive/combat_diversity_armory_armorer_contact"
OUTPUT = ROOT / "assets/pixel/units/qa_combat_diversity_armory/armorer_b_down.webp.b64"
def sha(b):
    return hashlib.sha256(b).hexdigest()

def main():
    layout_bytes = (SOURCE / "layout.json").read_bytes()
    layout = json.loads(layout_bytes)
    master = (SOURCE / "downward_contact_master.webp").read_bytes()
    im = Image.open(io.BytesIO(master)).convert("RGBA")
    assert list(im.size) == layout["master_size"]
    alpha = im.getchannel("A").point(lambda a: 255 if a >= layout["alpha_threshold"] else 0)
    im.putalpha(alpha)
    clean = Image.new("RGBA", im.size)
    clean.paste(im, (0, 0), alpha)
    atlas = Image.new("RGBA", (640, 104))
    rows = []
    accounted = 0
    for i, row in enumerate(layout["cells"]):
        rect = row["crop"]
        crop = clean.crop(rect)
        bounds = crop.getchannel("A").getbbox()
        material = crop.crop(bounds)
        scaled = material.resize(tuple(round(v * layout["scale"]) for v in material.size), Image.Resampling.NEAREST)
        x = 80 + round((rect[0] + bounds[0] - row["anchor_x"]) * layout["scale"])
        y = 101 - scaled.getchannel("A").getbbox()[3]
        cel = Image.new("RGBA", (160, 104))
        cel.paste(scaled, (x, y))
        packed = cel.getchannel("A").getbbox()
        assert packed[0] >= 2 and packed[1] >= 2 and packed[2] <= 158 and packed[3] == 101
        assert x >= 0 and y >= 0 and x + scaled.width <= 160 and y + scaled.height <= 104
        count = crop.getchannel("A").histogram()[255]
        accounted += count
        atlas.paste(cel, (i*160, 0))
        rows.append(dict(row, material_pixels=count, source_bbox=list(bounds), packed_bbox=list(packed), paste_xy=[x,y], rgba_sha256=sha(cel.tobytes())))
    assert accounted == alpha.histogram()[255]
    assert len({row["rgba_sha256"] for row in rows}) == 4
    buf = io.BytesIO()
    atlas.save(buf, "WEBP", lossless=True, quality=100, method=6, exact=True)
    raw = buf.getvalue()
    assert Image.open(io.BytesIO(raw)).convert("RGBA").tobytes() == atlas.tobytes()
    output = base64.b64encode(raw) + b"\n"
    OUTPUT.write_bytes(output)
    (SOURCE / "export.json").write_text(json.dumps({"source_sha256":sha(master), "layout_sha256":sha(layout_bytes), "output_sha256":sha(output),"size":list(atlas.size),"accounted_material_pixels":accounted,"cells":rows},indent=2)+"\n")
    print("ARMORER_DOWN_PACK_PASS",atlas.size,accounted,"pixels, four distinct cels")
if __name__=="__main__":
    main()
