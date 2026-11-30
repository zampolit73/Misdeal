"""Reproduce Act II candidate human atlases from retained lossless RGBA rows.

Run from repository root. Dependencies: Pillow, numpy, scipy.
A single scale per actor, no generated or duplicated poses. --archive is an
explicit source ingestion option; ordinary verification reads retained rows.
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
DIR = ROOT / "assets/source_archive"
OUTPUT = ROOT / "assets/pixel/units/act2_golden_harvest"
CLIPS = (("idle", 4), ("walk", 6), ("attack", 6), ("hit", 3), ("death", 6))
SCALES = {"road_scout": .38, "road_field_medic": .39,
          "road_trapper": .40, "road_cleaver": .395,
          "road_banner": .395, "road_firepot": .40,
          "road_spearman": .35, "road_cutthroat": .40}


def digest(data):
    return hashlib.sha256(data).hexdigest()


def archive(role, path):
    folder = DIR / ("act2_" + role + "_animation")
    folder.mkdir(parents=True, exist_ok=True)
    (folder / ".gdignore").touch()
    ar = np.array(Image.open(path).convert("RGBA"))
    assert ar.shape == (1145, 1374, 4), ar.shape
    for row, (clip, _) in enumerate(CLIPS):
        part = ar[row * 229:(row + 1) * 229]
        out = folder / (clip + ".webp")
        Image.fromarray(part).save(out, "WEBP", lossless=True, method=6, exact=True)
        assert np.array_equal(part, np.array(Image.open(out).convert("RGBA")))
    print("source PNG", digest(Path(path).read_bytes()), "RGBA", digest(ar.tobytes()))


def pack(role):
    folder = DIR / ("act2_" + role + "_animation")
    ar = np.concatenate([np.asarray(Image.open(folder / (clip + ".webp")).convert("RGBA"))
                         for clip, _ in CLIPS], axis=0)
    assert ar.shape == (1145, 1374, 4)
    labels, _ = ndimage.label(ar[:, :, 3] > 16)
    sizes = np.bincount(labels.ravel())
    comps = [(j+1, obj) for j, obj in enumerate(ndimage.find_objects(labels)) if sizes[j+1] > 1500]
    assert len(comps) == 25, (role, len(comps))
    atlas = Image.new("RGBA", (576, 480))
    dims, fingerprints = [], set()
    for row, (_, count) in enumerate(CLIPS):
        for col in range(count):
            found = [(j, o) for j, o in comps
                     if row * 229 <= (o[0].start + o[0].stop) / 2 < (row+1) * 229
                     and col * 229 <= (o[1].start + o[1].stop) / 2 < (col+1) * 229]
            assert len(found) == 1, (role, row, col, found)
            label, obj = found[0]
            y0, y1 = max(0, obj[0].start-3), min(ar.shape[0], obj[0].stop+3)
            x0, x1 = max(0, obj[1].start-3), min(ar.shape[1], obj[1].stop+3)
            part = ar[y0:y1, x0:x1].copy()
            # Remove disconnected background dust; preserve the authored
            # connected silhouette and edge alpha, including held weapon.
            part[:, :, 3] = np.where(
                ndimage.binary_dilation(labels[y0:y1, x0:x1] == label, iterations=2)
                & (part[:, :, 3] >= 5), part[:, :, 3], 0)
            picture = Image.fromarray(part)
            picture = picture.crop(picture.getbbox())
            picture = picture.resize(tuple(round(q * SCALES[role]) for q in picture.size),
                                     Image.Resampling.LANCZOS)
            arr = np.array(picture)
            arr[:, :, 3] = np.where(arr[:, :, 3] >= 10, arr[:, :, 3], 0)
            arr[arr[:, :, 3] == 0] = 0
            picture = Image.fromarray(arr)
            picture = picture.crop(picture.getbbox())
            w, h = picture.size
            assert w <= 90 and h <= 90, (role, row, col, w, h)
            dims.append((w, h))
            atlas.paste(picture, (col * 96 + (96-w)//2, row * 96 + 93-h))
            fingerprint = digest(atlas.crop((col*96, row*96, (col+1)*96, (row+1)*96)).tobytes())
            assert fingerprint not in fingerprints
            fingerprints.add(fingerprint)
    print(role, "RGBA source", digest(ar.tobytes()), "dimensions", dims)
    return atlas


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("role", choices=SCALES)
    parser.add_argument("--archive", help="Ingest exact generated RGBA PNG once")
    parser.add_argument("--write", action="store_true", help="Write runtime atlas explicitly")
    args = parser.parse_args()
    if args.archive:
        archive(args.role, args.archive)
    atlas = pack(args.role)
    data = io.BytesIO()
    atlas.save(data, "WEBP", lossless=True, method=6, exact=True)
    raw = data.getvalue()
    encoded = base64.b64encode(raw)
    path = OUTPUT / (args.role + ".webp.b64")
    if args.write:
        path.write_bytes(encoded + b"\n")
    actual = base64.b64decode(path.read_bytes())
    assert np.array_equal(np.array(Image.open(io.BytesIO(actual)).convert("RGBA")), np.array(atlas))
    print("verified", path.relative_to(ROOT), "runtime SHA256", digest(path.read_bytes()), "decoded WebP", digest(actual))


if __name__ == "__main__":
    main()
