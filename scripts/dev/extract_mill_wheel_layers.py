"""Offline QC-17 source separation. Visible fragments only; not game assets."""
import argparse
import hashlib
import json
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw

BOX = (880, 160, 1040, 325)
# Source-coordinate tracing from the approved mill and native diagnostic.
# Hidden/rear geometry is NOT reconstructed by these masks.
POLYS = {
    "foreground": [
        [(968,252),(983,247),(1039,248),(1039,324),(950,324),(952,302),(960,289),(962,271)],
        [(979,236),(989,231),(1002,234),(1018,242),(1018,253),(980,254),(974,246)],
        [(887,288),(897,288),(903,305),(916,311),(939,314),(956,308),(958,324),(880,324),(880,309)],
    ],
    "spokes": [
        [(986,186),(997,186),(998,229),(992,239),(986,230)],
        [(956,195),(963,191),(990,232),(986,239),(980,232)],
        [(944,234),(980,239),(988,244),(981,250),(943,243)],
        [(951,286),(958,291),(985,253),(982,247),(974,253)],
        [(1001,235),(1020,203),(1028,198),(1028,208),(1005,240),(997,244)],
    ],
    "paddles": [
        [(931,176),(948,175),(969,173),(971,180),(949,184),(928,184)],
        [(916,188),(940,188),(960,187),(962,193),(939,197),(913,195)],
        [(905,207),(931,208),(948,207),(949,215),(928,217),(902,215)],
        [(898,234),(925,235),(941,234),(941,242),(924,244),(896,242)],
        [(895,259),(921,260),(940,259),(941,267),(919,269),(895,267)],
        [(902,281),(925,283),(944,282),(945,289),(925,291),(903,289)],
        [(912,302),(936,303),(952,300),(953,308),(935,312),(911,310)],
    ],
}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("out", type=Path)
    parser.add_argument("--diagnostic-frame", action="store_true")
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    full = Image.open(args.source).convert("RGB")
    assert full.size == (1280, 720), full.size
    rgb = np.asarray(full.crop(BOX)).copy()
    h, w = rgb.shape[:2]
    used = np.zeros((h, w), bool)
    masks = {}
    for name, polys in POLYS.items():
        mask = Image.new("L", (w, h))
        draw = ImageDraw.Draw(mask)
        for poly in polys:
            draw.polygon([(x-BOX[0], y-BOX[1]) for x, y in poly], fill=255)
        m = (np.asarray(mask) > 0) & ~used
        used |= m
        masks[name] = m
    masks["stationary"] = ~used
    assert np.all(sum(m.astype("uint8") for m in masks.values()) == 1)
    reconstructed = np.zeros_like(rgb)
    for name, m in masks.items():
        out = np.dstack([rgb, m.astype("uint8") * 255])
        out[~m, :3] = 0
        Image.fromarray(out).save(args.out / f"{name}.png")
        reconstructed[m] = rgb[m]
    assert np.array_equal(reconstructed, rgb)
    moving = masks["spokes"] | masks["paddles"]
    clean = cv2.inpaint(rgb, moving.astype("uint8") * 255, 4, cv2.INPAINT_TELEA)
    assert np.array_equal(clean[~moving], rgb[~moving])
    Image.fromarray(clean).save(args.out / "clean_backing_candidate.png")
    overlay = rgb.copy()
    for name, col in [("foreground",(60,150,220)),("spokes",(235,185,65)),("paddles",(230,100,65))]:
        m = masks[name]
        overlay[m] = np.round(.45 * rgb[m] + .55 * np.array(col)).astype("uint8")
    panel = Image.new("RGB", (w*6, h*2+26), (27,27,27))
    draw = ImageDraw.Draw(panel)
    for i, (label,data) in enumerate([("SOURCE",rgb),("VISIBLE MASKS",overlay),("CLEAN BACKING - DRAFT",clean)]):
        panel.paste(Image.fromarray(data).resize((w*2,h*2),Image.Resampling.NEAREST),(i*w*2,26))
        draw.text((i*w*2+6,7),label,fill="white")
    panel.save(args.out / "layer_review.png")
    report = {
        "source_sha256": hashlib.sha256(args.source.read_bytes()).hexdigest(),
        "source_mode": "native_frame_diagnostic" if args.diagnostic_frame else "approved_source_plate",
        "crop": BOX,
        "pixels": {k:int(v.sum()) for k,v in masks.items()},
        "exact_source_recomposite": True,
        "unchanged_outside_moving_masks": True,
        "limitations": "Hand-traced visible fragments only, preliminary masks and inpaint; rim, hidden spokes, rear wheel and correct animation not authored; no runtime or artistic approval.",
    }
    (args.out / "report.json").write_text(json.dumps(report, indent=2)+"\n")
    print(json.dumps(report))


if __name__ == "__main__":
    main()
