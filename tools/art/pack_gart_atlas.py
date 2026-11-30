"""Losslessly reconstruct Gart's authored source, then pack its 25 poses.
Run from the repository root; dependencies: Pillow, numpy, scipy.
No generated poses or animation interpolation; one common scale and sole.
"""
import argparse
import base64
import hashlib
import io
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets/source_archive/act2_gart_animation"
OUTPUT = ROOT / "assets/pixel/units/act2_golden_harvest/gart.webp.b64"
SOURCE_SHA = "cfd0870f4994d46cd251f3e1c92de997459b09c10544f74332b2e00be640f5d6"
CLIPS = (("idle", 4), ("walk", 6), ("attack", 6), ("hit", 3), ("death", 6))


def pack():
    ar = np.concatenate([np.asarray(Image.open(SOURCE / (name + ".webp")).convert("RGBA"))
                         for name, _ in CLIPS], axis=0)
    assert ar.shape == (1145, 1374, 4)
    assert hashlib.sha256(ar.tobytes()).hexdigest() == SOURCE_SHA
    labels, _ = ndimage.label(ar[:, :, 3] > 16)
    sizes = np.bincount(labels.ravel())
    comps = [(j+1, obj) for j, obj in enumerate(ndimage.find_objects(labels)) if sizes[j+1] > 1500]
    assert len(comps) == 25
    atlas = Image.new("RGBA", (576, 480))
    for row, (_, count) in enumerate(CLIPS):
        for col in range(count):
            label, obj = max(
                [(j, o) for j, o in comps
                 if row * 229 <= (o[0].start + o[0].stop) / 2 < (row+1) * 229
                 and col * 229 <= (o[1].start + o[1].stop) / 2 < (col+1) * 229],
                key=lambda item: sizes[item[0]])
            y0, y1 = obj[0].start-3, obj[0].stop+3
            x0, x1 = obj[1].start-3, obj[1].stop+3
            part = ar[y0:y1, x0:x1].copy()
            part[:, :, 3] = np.where(
                ndimage.binary_dilation(labels[y0:y1, x0:x1] == label, iterations=2)
                & (part[:, :, 3] >= 5), part[:, :, 3], 0)
            picture = Image.fromarray(part)
            picture = picture.crop(picture.getbbox())
            size = tuple(round(q * .39) for q in picture.size)
            picture = picture.resize(size, Image.Resampling.LANCZOS)
            arr = np.array(picture)
            arr[:, :, 3] = np.where(arr[:, :, 3] >= 10, arr[:, :, 3], 0)
            arr[arr[:, :, 3] == 0] = 0
            picture = Image.fromarray(arr)
            picture = picture.crop(picture.getbbox())
            w, h = picture.size
            assert w <= 90 and h <= 90
            atlas.paste(picture, (col * 96 + (96-w)//2, row * 96 + 93-h))
    return atlas


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true", help="Replace atlas explicitly")
    args = parser.parse_args()
    atlas = pack()
    data = io.BytesIO()
    atlas.save(data, format="WEBP", lossless=True, method=6, exact=True)
    result = base64.b64encode(data.getvalue()) + b"\n"
    if args.write:
        OUTPUT.write_bytes(result)
    else:
        current = Image.open(io.BytesIO(base64.b64decode(OUTPUT.read_bytes()))).convert("RGBA")
        assert current.tobytes() == atlas.tobytes(), "Runtime differs from packed source RGBA"
    print("Gart atlas verified:", hashlib.sha256(result).hexdigest())


if __name__ == "__main__":
    main()
