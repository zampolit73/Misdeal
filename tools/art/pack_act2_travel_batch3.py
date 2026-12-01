"""Pack exact original forest plates and transparent cel crops; no redrawing."""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets/source_archive/act2_travel_batch3"
TARGET = ROOT / "assets/pixel/travel/act2_batch3"
# Measured independent silhouettes; not arbitrary equal rows (the generator
# pushed some shoes below the half-sheet and made the table wider than a cell).
BOXES = {
    "share": {
        "foreman_idle": (120, 6, 387, 519),
        "foreman_offer": (563, 7, 945, 519),
        "carter_idle": (1145, 6, 1365, 522),
        "carter_carry": (132, 518, 392, 1024),
        "grain": (573, 821, 830, 1020),
        "table": (919, 722, 1499, 1000),
    },
    "shelter": {
        "hunter_sit": (89, 121, 415, 564),
        "hunter_offer": (609, 5, 974, 570),
        "family_stand": (1134, 10, 1394, 565),
        "family_rest": (9, 601, 540, 1016),
        "blanket": (569, 714, 959, 964),
        "fire": (1099, 705, 1433, 975),
    },
    "fire": {
        "soldier_sit": (127, 151, 430, 543),
        "soldier_offer": (650, 33, 930, 548),
        "runner_stand": (1134, 41, 1423, 548),
        "runner_pack": (83, 629, 481, 999),
        "supplies": (666, 746, 876, 961),
        "fire": (1149, 717, 1400, 938),
    },
}
def pack():
    for name,cells in BOXES.items():
        out=TARGET/name
        out.mkdir(parents=True, exist_ok=True)
        Image.open(SOURCE/f"{name}_plate.webp").convert("RGB").resize(
            (1280,720),Image.Resampling.LANCZOS).save(out/"plate.webp",quality=95,method=6)
        sheet=Image.open(SOURCE/f"{name}_sheet.webp")
        assert sheet.mode=="RGBA"
        for label,box in cells.items():
            cel=sheet.crop(box).convert("RGBA")
            alpha=cel.getchannel("A").point(lambda a: 0 if a<15 else a)
            cel.putalpha(alpha)
            used=alpha.getbbox()
            assert used and min(used[2]-used[0],used[3]-used[1])>16
            cel=cel.crop(used)
            cel.thumbnail((560,560),Image.Resampling.LANCZOS)
            cel.save(out/f"{label}.webp",lossless=True,method=6)
            print(name,label,cel.size)
if __name__=="__main__":
    pack()
