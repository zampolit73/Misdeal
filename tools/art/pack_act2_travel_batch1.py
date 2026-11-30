"""Repack original ImageGen source sheets; no drawn or generated pixels here."""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets/source_archive/act2_travel_batch1"
TARGET = ROOT / "assets/pixel/travel/act2_batch1"
SPLITS = {"ruts": 512, "seed": 650, "smith": 512}

def pack(name):
    target = TARGET / name
    target.mkdir(parents=True, exist_ok=True)
    plate = Image.open(SOURCE / f"{name}_plate.webp").convert("RGB")
    plate.resize((1280, 720), Image.Resampling.LANCZOS).save(
        target / "plate.webp", quality=95, method=6)
    sheet = Image.open(SOURCE / f"{name}_sheet.webp").convert("RGBA")
    assert sheet.size == (1536, 1024)
    y = SPLITS[name]
    for i in range(6):
        x = (i % 3) * 512
        crop = sheet.crop((x, 0 if i < 3 else y, x+512, y if i < 3 else 1024))
        alpha = crop.getchannel("A")
        # Only discard near-invisible isolation noise; preserve all silhouette detail.
        bbox = alpha.point(lambda a: 255 if a >= 10 else 0).getbbox()
        assert bbox and bbox[2] - bbox[0] > 12 and bbox[3] - bbox[1] > 12
        crop = crop.crop(bbox)
        crop.putalpha(crop.getchannel("A").point(lambda a: 0 if a < 10 else a))
        # Source pose and prop proportions are maintained, never stretched.
        crop.thumbnail((420, 420), Image.Resampling.LANCZOS)
        crop.save(target / f"cel_{i}.webp", lossless=True, method=6)
        print(name, i, bbox, crop.size)

if __name__ == "__main__":
    for name in SPLITS:
        pack(name)
