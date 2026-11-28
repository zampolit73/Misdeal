"""Register one local open-storage repaint and source-wood gate.
Input: ImageGen edit of granary_door_crop.png (source rect 295,130,530,430).
Keep the existing plate, frame, lantern, and foreground scale pixels intact.
"""
from pathlib import Path
from PIL import Image, ImageDraw
import numpy as np
from scipy.ndimage import distance_transform_edt
import sys
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'assets/pixel/travel/cinematic_v5/final_polish/false_weights'
base=Image.open(OUT/'plate.webp').convert('RGBA')
# A separate physical gate, assembled from wood pixels of the existing framed
# aperture. Its transparent spaces retain the actual deep scene, not a painting
# of sacks moving with the gate. UV geometry is registered in Godot.
gate=Image.new('RGBA',(72,112))
wood=base.crop((391,205,399,319)).resize((7,112),Image.Resampling.LANCZOS)
for x,w in ((0,6),(17,4),(34,4),(51,4),(66,6)):
    gate.alpha_composite(wood.resize((w,112),Image.Resampling.LANCZOS),(x,0))
rail=base.crop((393,215,400,278)).transpose(Image.Transpose.ROTATE_90)
for y,h in ((0,6),(52,4),(106,6)):
    gate.alpha_composite(rail.resize((72,h),Image.Resampling.LANCZOS),(0,y))
gate.save(OUT/'storage_gate.webp',lossless=True,method=6)
# The original bronze balance remains stationary in front of the moving gate.
# Exact source pixels, feathered only in the dark background beyond its contour.
mask=Image.new('L',base.size)
d=ImageDraw.Draw(mask)
d.polygon([(342,306),(353,306),(370,313),(393,322),(413,330),(425,337),(425,346),(413,344),(390,335),(369,330),(342,323)],fill=255)
d.polygon([(390,203),(399,205),(399,320),(391,318)],fill=255)
a=distance_transform_edt(np.asarray(mask)>0)
a=np.clip(a/2.5,0,1); a=a*a*(3-2*a)
occluder=base.copy();occluder.putalpha(Image.fromarray((255*a).astype('uint8')))
occluder.save(OUT/'storage_gate_occlusion.webp',lossless=True,method=6)
if len(sys.argv)<2: sys.exit(0)
# Register the generated crop to the exact source rectangle. Only the interior
# beneath the unchanged lantern will be admitted by the aperture mask.
edit=Image.open(sys.argv[1]).convert('RGBA').resize((235,300),Image.Resampling.LANCZOS)
registered=Image.new('RGBA',base.size);registered.alpha_composite(edit,(295,130))
mask=Image.new('L',base.size);d=ImageDraw.Draw(mask)
# Keep the whole frame, shelf bottom, and balance; do not paste a rectangular crop.
d.polygon([(402,242),(451,239),(463,245),(465,262),(465,315),(460,322),(412,316),(402,311)],fill=255)
a=distance_transform_edt(np.asarray(mask)>0)
a=np.clip(a/5.0,0,1);a=a*a*(3-2*a)
registered.putalpha(Image.fromarray((a*255).astype('uint8')))
registered.save(OUT/'storage_open.webp',lossless=True,method=6)
