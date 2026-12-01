"""Reproduce the runtime cutouts from intact generated sources (no redrawing)."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageChops

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets/source_archive/act2_travel_batch2"
TARGET = ROOT / "assets/pixel/travel/act2_batch2"
# Source cell boundaries were measured against the actual sheets.
SHEETS = {
    "bed": (610, ("helper_idle", "helper_tie", "helper_offer", "cart", "blanket", "medical_kit")),
    "mill": (None, ("miller_seated", "miller_hand", "miller_work", "gear", "stone", "meal")),
    "fish": (565, ("fisher_idle", "fisher_offer", "fisher_rope", "fish", "rope", "smoke")),
}


def trim(im, cutoff=12):
    im = im.convert("RGBA")
    a=im.getchannel("A").point(lambda x: 0 if x < cutoff else x)
    assert (box := a.getbbox()) and min(box[2]-box[0],box[3]-box[1]) > 8
    im.putalpha(a)
    return im.crop(box), box


def save(im, path, max_size=(560,560)):
    im.thumbnail(max_size, Image.Resampling.LANCZOS)
    im.save(path, lossless=True, method=6)


def pack():
    for name,(split, labels) in SHEETS.items():
        out=TARGET/name
        out.mkdir(parents=True,exist_ok=True)
        Image.open(SOURCE/f"{name}_plate.webp").convert("RGB").resize(
            (1280,720),Image.Resampling.LANCZOS).save(out/"plate.webp",quality=95,method=6)
        sheet=Image.open(SOURCE/f"{name}_sheet.webp")
        assert sheet.mode=="RGBA"
        w,h=sheet.size
        y=split or h//2
        for i,label in enumerate(labels):
            x0=i%3*w//3
            x1=(i%3+1)*w//3
            margin=4 if name=="mill" else 0 # generated separator occupies 2px
            region=sheet.crop((x0+margin,(0 if i<3 else y)+margin,x1-margin,(y if i<3 else h)-margin))
            im,box=trim(region,5 if label=="smoke" else 15)
            if label=="stone": # The actual plate already contains the intact stone.
                continue
            save(im,out/f"{label}.webp")
            print(name,label,box,im.size)

    # Occlusion cut from the exact same boat art, on the SAME canvas and at the
    # SAME scale. The polygon follows the painted near gunwale, not a new hull.
    im,box=trim(Image.open(SOURCE/"boat.webp"),22)
    mask=Image.new("L",im.size,0)
    outline=[(71,241),(155,282),(275,328),(450,365),(640,389),(900,405),
             (1150,411),(1430,403),(1690,379),(1880,350),(2015,312),(2095,245),
             (2130,724),(30,724)]
    ImageDraw.Draw(mask).polygon([(x-box[0],y-box[1]) for x,y in outline],fill=255)
    front=im.copy()
    front.putalpha(ImageChops.multiply(im.getchannel("A"),mask))
    out=TARGET/"fish"
    # Preserve identical full bounds of the front layer, including transparent top.
    im.thumbnail((1024,512),Image.Resampling.LANCZOS)
    front=front.resize(im.size,Image.Resampling.LANCZOS)
    im.save(out/"boat.webp",lossless=True,method=6)
    front.save(out/"hull_front.webp",lossless=True,method=6)
    print("boat",box,im.size)
    rower=Image.open(SOURCE/"rower.webp")
    for i in range(2):
        im,box=trim(rower.crop((i*rower.width//2,0,(i+1)*rower.width//2,rower.height)),15)
        save(im,out/f"rower_{i}.webp",(560,560))
        print("rower",i,box,im.size)


if __name__=="__main__":
    pack()
