from PIL import Image
import numpy as np
for actor in ('road_field_medic','road_trapper','road_cutthroat'):
 a=np.asarray(Image.open(actor+'-v2.webp').convert("RGBA"))
 print(actor)
 for i in range(6):
  p=a[96+10:96+68,i*96:i*96+96]
  v=p[p[:,:,3]>190,:3];b=v.mean(axis=1)
  print(i,len(v), 'mean',v.mean(0).round(1),'p',np.percentile(b,[15,50,80,95,99]).round(1),'x-center',np.where(p[:34,:,3]>200)[1].mean().round(1))
