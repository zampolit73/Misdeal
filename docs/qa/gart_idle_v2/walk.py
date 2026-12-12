from PIL import Image
a=Image.open('stride.png').convert('RGBA')
a.putalpha(a.getchannel('A').point(lambda x:255 if x>=128 else 0))
b=Image.open('candidate.webp').convert('RGBA')
for j,i in enumerate([0,1,5,3,4,2]):
 x=i%3*512;y=i//3*512
 c=a.crop((x,y,x+512,y+512))
 l,t,r,h=c.getbbox()
 c=c.crop((l,t,r,h)).resize((round((r-l)*.19),round((h-t)*.19)),0)
 d=Image.new('RGBA',(96,96))
 d.paste(c,(49-round((274-l)*.19),93-c.height),c)
 print(d.getbbox())
 b.paste(d,(96*j,96))
b.save('walk.webp',lossless=True,exact=True)
b.crop((0,0,576,288)).resize((1152,576),0).save('walk-preview.png')
