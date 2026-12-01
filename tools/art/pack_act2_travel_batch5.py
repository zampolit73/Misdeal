"""Pack exact generated plates and isolated alpha cels; never stretch geometry."""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets/source_archive/act2_travel_batch5"
TARGET = ROOT / "assets/pixel/travel/act2_batch5"
CELS = {
    "ledger": ["scribe_write", "scribe_seal", "scribe_offer", "porter_idle", "porter_contract", "parchment"],
    "healer": ["healer_idle", "healer_treat", "healer_accept", "refugee", "bandages", "supplies"],
    "ditch": ["carter_idle", "carter_crouch", "carter_relief", "driver_idle", "driver_hire"],
}
# Top/bottom rows have visible clear gutters in the source. Individual silhouettes
# stay at native proportions; cropped sprites are not normalized to a common size.
BOXES = [
    (0, 0, 512, 510), (512, 0, 1024, 510), (1024, 0, 1536, 510),
    (0, 510, 512, 1024), (512, 510, 1024, 1024), (1024, 510, 1536, 1024),
]

def pack():
    for name, names in CELS.items():
        out = TARGET / name
        out.mkdir(parents=True, exist_ok=True)
        plate = SOURCE / f"{name}_plate.webp"
        if plate.exists():
            image = Image.open(plate).convert("RGB")
            width, height = image.size
            # Central 16:9 crop instead of anisotropic stretching.
            crop_h = round(width * 720 / 1280)
            crop_w = round(height * 1280 / 720)
            if crop_h < height:
                top = (height - crop_h) // 2
                image = image.crop((0, top, width, top + crop_h))
            elif crop_w < width:
                left = (width - crop_w) // 2
                image = image.crop((left, 0, left + crop_w, height))
            image.resize((1280, 720), Image.Resampling.LANCZOS).save(
                out / "plate.webp", quality=95, method=6)
        sheet = SOURCE / f"{name}_sheet.webp"
        if not sheet.exists():
            continue
        image = Image.open(sheet)
        assert image.mode == "RGBA" and image.size == (1536, 1024)
        boxes = [(x0, 0 if y0 == 0 else 500, x1, 500 if y0 == 0 else 1024) for x0, y0, x1, y1 in BOXES] if name == "ditch" else BOXES
        for label, box in zip(names, boxes):
            cel = image.crop(box).convert("RGBA")
            alpha = cel.getchannel("A").point(lambda v: 0 if v < 15 else v)
            cel.putalpha(alpha)
            used = alpha.getbbox()
            assert used and min(used[2] - used[0], used[3] - used[1]) > 25
            # Silhouette must not be clipped by a row/column boundary.
            assert used[0] > 0 and used[1] > 0 and used[2] < cel.width and used[3] < cel.height, (name, label, used)
            cel = cel.crop(used)
            cel.save(out / f"{label}.webp", lossless=True, method=6)
            print(name, label, cel.size)
if __name__ == "__main__":
    pack()
