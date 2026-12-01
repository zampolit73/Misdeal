"""Pack Batch 4 source plates and isolated transparent cels, preserving originals."""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets/source_archive/act2_travel_batch4"
TARGET = ROOT / "assets/pixel/travel/act2_batch4"
# Measured gutters, not arbitrary 3x2 cuts. The contractor's two poses
# face opposite directions in the generated sheet, so flip the offer cel.
BOXES = {
    "debt": {
        "scribe_sit": (80, 5, 500, 519),
        "scribe_offer": (570, 2, 1010, 523),
        "family_wait": (1030, 0, 1536, 548),
        "family_relief": (0, 520, 510, 1024),
        "parchment": (1040, 590, 1536, 970),
    },
    "tools": {
        "foreman_idle": (0, 0, 500, 518),
        "foreman_accept": (520, 0, 1015, 518),
        "contractor_idle": (1030, 0, 1536, 518),
        "contractor_tools": (0, 520, 515, 1024),
        "tools": (530, 520, 1020, 1024),
    },
    "market": {
        "merchant_idle": (45, 0, 490, 590),
        "merchant_food": (520, 0, 1040, 590),
        "merchant_gear": (1040, 0, 1536, 590),
        "stock": (0, 590, 515, 1024),
        "food": (520, 590, 1055, 1024),
        "talisman": (1110, 590, 1536, 1024),
    },
}
FLIP = {("tools", "contractor_tools")}

def pack():
    for name, cells in BOXES.items():
        plate = SOURCE / f"{name}_plate.webp"
        sheet_path = SOURCE / f"{name}_sheet.webp"
        if not plate.exists() or not sheet_path.exists():
            continue
        out = TARGET / name
        out.mkdir(parents=True, exist_ok=True)
        Image.open(plate).convert("RGB").resize(
            (1280, 720), Image.Resampling.LANCZOS).save(out / "plate.webp", quality=95, method=6)
        sheet = Image.open(sheet_path)
        assert sheet.mode == "RGBA"
        for label, box in cells.items():
            cel = sheet.crop(box).convert("RGBA")
            alpha = cel.getchannel("A").point(lambda a: 0 if a < 15 else a)
            cel.putalpha(alpha)
            used = alpha.getbbox()
            assert used and min(used[2] - used[0], used[3] - used[1]) > 16
            cel = cel.crop(used)
            if (name, label) in FLIP:
                cel = cel.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
            cel.thumbnail((560, 560), Image.Resampling.LANCZOS)
            cel.save(out / f"{label}.webp", lossless=True, method=6)
            print(name, label, cel.size)

if __name__ == "__main__":
    pack()
