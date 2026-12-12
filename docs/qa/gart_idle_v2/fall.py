from PIL import Image
import io,hashlib
from pathlib import Path
raw=b''.join(p.read_bytes() for p in sorted(Path('.').glob('fall.part*')))
print(hashlib.sha256(raw).hexdigest())
a=Image.open(io.BytesIO(raw)).convert('RGBA')
a.putalpha(a.getchannel('A').point(lambda x:255 if x>=128 else 0))
b=Image.open('attack.webp').convert('RGBA')
for i in range(9):
 x=i%3*420;y=i//3*420
 c=a.crop((x,y,x+420,y+420))
 c=c.crop(c.getbbox())
 c=c.resize((round(c.width*.214),round(c.height*.214)),0)
 d=Image.new('RGBA',(96,96))
 d.paste(c,((96-c.width)//2,93-c.height),c)
 l,t,r,h=d.getbbox()
 print(l,t,r,h)
 assert l>=2 and r<=94 and h==93
 b.paste(d,((i if i<3 else i-3)*96,288 if i<3 else 384))
b.save('gart_v2.webp',lossless=True,exact=True)
b.resize((1152,960),0).save('roster.png')
