from PIL import Image
from pathlib import Path
import base64,io
def load(role):
 return Image.open(io.BytesIO(base64.b64decode(Path('assets/pixel/units/act2_golden_harvest/'+role+'.webp.b64').read_bytes()))).convert('RGBA')
p=Path(__file__).parent
a=Image.open(p/'source.png').convert('RGBA')
a.putalpha(a.getchannel('A').point(lambda x:255 if x>=128 else 0))
b=load('gart')
out=Image.new('RGB',(384,288),'#353234')
for j,r in enumerate([load('road_cleaver'),b]):
 out.paste(r.crop((0,0,384,96)),(0,j*96),r.crop((0,0,384,96)))
for i in range(4):
 x=i%2*627;y=i//2*626
 c=a.crop((x,y,x+627,y+626))
 l,t,r,h=c.getbbox()
 w=round((r-l)*.146)
 c=c.crop((l,t,r,h)).resize((w,round((h-t)*.146)),0)
 d=Image.new('RGBA',(96,96))
 d.paste(c,(75-w,93-c.height),c)
 print(d.getbbox())
 b.paste(d,(96*i,0));out.paste(d,(96*i,192),d)
b.save(p/'candidate.webp',lossless=True,exact=True)
out.resize((768,576),0).save(p/'compare.png')
