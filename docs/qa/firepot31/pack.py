from PIL import Image
import sys,hashlib
a=Image.open(sys.argv[1]).convert('RGBA')
print(hashlib.sha256(open(sys.argv[1],'rb').read()).hexdigest())
b=Image.open('base.webp').convert('RGBA')
for i in range(6):
 x=[294,772,1253][i%3]
 y=512*(i//3)
 c=a.crop((x-220,y,x+220,y+512))
 c.putalpha(c.getchannel('A').point(lambda v:255 if v>=128 else 0))
 c=c.resize((82,96),Image.Resampling.NEAREST)
 print(c.getbbox())
 d=Image.new('RGBA',(96,96))
 d.paste(c,(7,93-c.getbbox()[3]),c)
 b.paste(d,(96*i,96))
b.save('walk.png')
frames=[b.crop((96*i,96,96*i+96,192)) for i in range(6)]
assert len({f.tobytes() for f in frames})==6
frames[0].save('cycle.gif',save_all=True,append_images=frames[1:],duration=120,loop=0,disposal=2)
