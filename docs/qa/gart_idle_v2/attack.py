from PIL import Image
import io,hashlib
from pathlib import Path
raw=b''.join(p.read_bytes() for p in sorted(Path('.').glob('attack.part*')))
print(hashlib.sha256(raw).hexdigest())
a=Image.open(io.BytesIO(raw)).convert('RGBA')
a.putalpha(a.getchannel('A').point(lambda x:255 if x>=128 else 0))
b=Image.open('walk.webp').convert('RGBA')
for i in range(6):
 x=i%3*512;y=i//3*512
 c=a.crop((x,y,x+512,y+512))
 l,t,r,h=c.getbbox()
 c=c.crop((l,t,r,h)).resize((round((r-l)*.222),round((h-t)*.222)),0)
 d=Image.new('RGBA',(96,96))
 d.paste(c,([16,14,15,3,12,16][i],93-c.height),c)
 print(d.getbbox())
 assert d.getbbox()[3]==93 and d.getbbox()[2]<=94
 b.paste(d,(96*i,192))
b.save('attack.webp',lossless=True,exact=True)
