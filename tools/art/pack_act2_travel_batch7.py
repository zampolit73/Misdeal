"""Pack original alpha cels and plates without stretching. Source archives are lossless."""
from pathlib import Path
from PIL import Image
from collections import Counter

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets/source_archive/act2_travel_batch7"
TARGET = ROOT / "assets/pixel/travel/act2_batch7"
CELS = {
    "wagon": ["carters_wait", "carters_walk", "carters_seated", "witnesses_wait", "witnesses_walk", "witnesses_seated"],
    "lodging": ["keeper_idle", "keeper_coin", "keeper_welcome", "family_wait", "family_walk", "family_seated"],
    "bridge": ["maker_idle", "maker_work", "maker_point", "crew_carry", "crew_fit", "plank"],
    "gart": ["gart_idle", "gart_offer", "gart_stern", "carters_seated", "carters_support", "carters_walk"],
}
# Override only where measured alpha gutters are not exactly centered.
GRID = {"wagon": ([0,724,1448,2172],[0,354,724])}
def pack():
    for name, names in CELS.items():
        out = TARGET / name
        out.mkdir(parents=True, exist_ok=True)
        path = SOURCE / f"{name}_plate.webp"
        if path.exists():
            im = Image.open(path).convert("RGB")
            w,h = im.size
            crop_h,crop_w=round(w*720/1280),round(h*1280/720)
            if crop_h<h: im=im.crop((0,(h-crop_h)//2,w,(h-crop_h)//2+crop_h))
            elif crop_w<w: im=im.crop(((w-crop_w)//2,0,(w-crop_w)//2+crop_w,h))
            im.resize((1280,720),Image.Resampling.LANCZOS).save(out/"plate.webp",quality=95,method=6)
        sheet = SOURCE / f"{name}_sheet.webp"
        if not sheet.exists(): continue
        im=Image.open(sheet)
        assert im.mode=="RGBA", (name,"not alpha",im.mode)
        w,h=im.size
        xs,ys=GRID.get(name,([0,round(w/3),round(2*w/3),w],[0,round(h/2),h]))
        for i,label in enumerate(names):
            col,row=i%3,i//3
            cel=im.crop((xs[col],ys[row],xs[col+1],ys[row+1]))
            alpha=cel.getchannel("A").point(lambda a:0 if a<15 else a)
            cel.putalpha(alpha)
            box=alpha.getbbox()
            assert box and min(box[2]-box[0],box[3]-box[1])>25, (name,label,box)
            assert box[0]>0 and box[1]>0 and box[2]<cel.width and box[3]<cel.height,(name,label,box,cel.size)
            cel=cel.crop(box)
            cel.save(out/f"{label}.webp",lossless=True,method=6)
            print(name,label,cel.size)
if __name__=="__main__": pack()
