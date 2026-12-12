from PIL import Image
a=Image.open('recovery.png').convert('RGBA')
a.putalpha(a.getchannel('A').point(lambda x:255 if x>=128 else 0))
a=a.crop(a.getbbox()).resize((46,68),0)
b=Image.open('v32.webp').convert('RGBA')
c=Image.new('RGBA',(96,96))
c.paste(a,(25,25),a)
out=Image.new('RGB',(384,192),'#39363a')
for j in range(2):
 if j:b.paste(c,(480,192))
 for i,(x,y) in enumerate([(3,2),(4,2),(5,2),(0,0)]):
  f=b.crop((96*x,96*y,96*x+96,96*y+96))
  out.paste(f,(96*i,96*j),f)
out.resize((768,384),0).save('review33.png')
b.save('v33.webp',exact=True,lossless=True)
