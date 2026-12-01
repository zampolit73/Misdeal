"""Pack lossless generated sources into independent plate and alpha cels."""
from pathlib import Path
from PIL import Image

ROOT=Path(__file__).resolve().parents[2]
SOURCE=ROOT/"assets/source_archive/act2_travel_batch8"
TARGET=ROOT/"assets/pixel/travel/act2_batch8"
# Measured gutters; only staged cels are packed. The alternative carrying wheel,
# spare wheel, and regenerated empty-hand Gart remain in the untouched sources.
CELS={
    "wheel":{
        "wright_idle":(0,0,330,760),
        "wright_reach":(330,0,675,760),
        "wright_crouch":(675,0,1024,760),
        "coins":(720,780,1024,1536),
    },
    "bread":{
        "gart_loaf":(0,0,512,512),
        "gart_extend":(512,0,1024,512),
        "family_wait":(0,512,512,1024),
        "family_bread":(512,512,1024,1024),
        "loaf":(1024,512,1536,1024),
    },
}
def pack():
    for name,cels in CELS.items():
        out=TARGET/name
        out.mkdir(parents=True,exist_ok=True)
        path=SOURCE/f"{name}_plate.webp"
        if path.exists():
            im=Image.open(path).convert("RGB")
            w,h=im.size
            crop_h,crop_w=round(w*720/1280),round(h*1280/720)
            if crop_h<h: im=im.crop((0,(h-crop_h)//2,w,(h-crop_h)//2+crop_h))
            elif crop_w<w: im=im.crop(((w-crop_w)//2,0,(w-crop_w)//2+crop_w,h))
            im.resize((1280,720),Image.Resampling.LANCZOS).save(out/"plate.webp",quality=95,method=6)
        im=Image.open(SOURCE/f"{name}_sheet.webp")
        assert im.mode=="RGBA",(name,im.mode)
        for label,box in cels.items():
            cel=im.crop(box)
            alpha=cel.getchannel("A").point(lambda a:0 if a<15 else a)
            cel.putalpha(alpha)
            used=alpha.getbbox()
            assert used and min(used[2]-used[0],used[3]-used[1])>25,(label,used)
            assert used[0]>0 and used[1]>0 and used[2]<cel.width and used[3]<cel.height,(label,used,cel.size)
            cel=cel.crop(used)
            cel.save(out/f"{label}.webp",lossless=True,method=6)
            print(name,label,cel.size)
if __name__=="__main__": pack()
