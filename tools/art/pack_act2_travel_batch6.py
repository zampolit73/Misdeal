"""Reproducibly crop the approved-reference original plates and true alpha sheets."""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets/source_archive/act2_travel_batch6"
TARGET = ROOT / "assets/pixel/travel/act2_batch6"
CELS = {
    "flag": ["carter_idle", "carter_escort", "carter_reins", "patient_seated", "patient_support", None],
    "yard": ["guard_idle", "guard_release", "guard_distracted", "family_wait", "family_escape", None],
    "toll": ["collector_idle", "collector_accept", "collector_wave", "guard_idle", "guard_away", "toll_book"],
}
# Exact row cut coordinates, checked against alpha gutters.
ROW_SPLIT = {"flag": 512, "yard": 512, "toll": 512}

def pack():
    for name, names in CELS.items():
        out = TARGET / name
        out.mkdir(parents=True, exist_ok=True)
        plate = SOURCE / f"{name}_plate.webp"
        if plate.exists():
            im = Image.open(plate).convert("RGB")
            w, h = im.size
            crop_h, crop_w = round(w * 720 / 1280), round(h * 1280 / 720)
            if crop_h < h:
                top = (h - crop_h) // 2
                im = im.crop((0, top, w, top + crop_h))
            elif crop_w < w:
                left = (w - crop_w) // 2
                im = im.crop((left, 0, left + crop_w, h))
            im.resize((1280, 720), Image.Resampling.LANCZOS).save(out / "plate.webp", quality=95, method=6)
        sheet = SOURCE / f"{name}_sheet.webp"
        if not sheet.exists():
            continue
        im = Image.open(sheet)
        assert im.mode == "RGBA" and im.size == (1536, 1024), (name,im.mode,im.size)
        split = ROW_SPLIT[name]
        for i, label in enumerate(names):
            if label is None:
                continue
            col = i % 3
            y0, y1 = (0, split) if i < 3 else (split, 1024)
            cel = im.crop((col*512,y0,(col+1)*512,y1))
            alpha = cel.getchannel("A").point(lambda a: 0 if a < 15 else a)
            cel.putalpha(alpha)
            box = alpha.getbbox()
            assert box and min(box[2]-box[0],box[3]-box[1]) > 25
            assert box[0] > 0 and box[1] > 0 and box[2] < cel.width and box[3] < cel.height, (name,label,box)
            cel = cel.crop(box)
            cel.save(out/f"{label}.webp",lossless=True,method=6)
            print(name,label,cel.size)

if __name__ == "__main__":
    pack()
