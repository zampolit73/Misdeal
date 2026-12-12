from PIL import Image
a=Image.open('legs.png').convert('RGBA')
a.putalpha(a.getchannel('A').point(lambda x:255 if x>=128 else 0))
b=Image.open('base.webp').convert('RGBA')
o=b.copy()
frames=[]
for i in range(6):
 x=i%3*512;y=i//3*512
 c=a.crop((x,y,x+512,y+512))
 l,t,r,h=c.getbbox()
 w=round((r-l)*.102)
 c=c.crop((l,t,r,h)).resize((w,33),Image.Resampling.NEAREST)
 old=b.crop((96*i,96,96*i+96,192))
 d=Image.new('RGBA',(96,96))
 d.paste(c,(46-round(([268,255,236][i%3]-l)*.102),60))
 d.paste(old.crop((0,0,96,64)),(0,0))
 d.alpha_composite(old.crop((0,64,40,74)),(0,64))
 print(d.getbbox())
 assert d.getbbox()[3]==93
 o.paste(d,(96*i,96))
 f=Image.new('RGB',(192,96),'#403e40')
 f.paste(old,(0,0),old);f.paste(d,(96,0),d)
 frames.append(f.resize((576,288),0))
o.save('v32.webp',lossless=True,exact=True)
o.crop((0,96,576,192)).resize((1152,192),0).save('row.png')
frames[0].save('compare.gif',save_all=True,append_images=frames[1:],duration=[140,150,140,140,150,140],loop=0)
