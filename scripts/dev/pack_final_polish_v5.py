"""Pack registered original source pixels onto the five new Misdeal V5 plates.
Usage: python scripts/dev/pack_final_polish_v5.py DIR (DIR contains named generated PNGs).
The generated plates stay separate; the original identity/state art is never repainted.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter
import sys
import numpy as np
from scipy.ndimage import distance_transform_edt
ROOT=Path(__file__).resolve().parents[2]
A=ROOT/'assets/pixel/travel'
OUT=A/'cinematic_v5/final_polish'
INPUT=Path(sys.argv[1])
SIZE=(1280,720)
RES=Image.Resampling.LANCZOS
IDS={'post':'unsent_letters','seam':'banner_seamstress','granary':'false_weights','signal':'last_signal','card':'faceless_card'}
def openimg(p):
    return Image.open(p).convert('RGBA')
def norm(p):
    return openimg(p).resize(SIZE,RES)
def empty():
    return Image.new('RGBA',SIZE)
def warp(im,sx,sy,tx,ty):
    return im.transform(SIZE,Image.Transform.AFFINE,(1/sx,0,-tx/sx,0,1/sy,-ty/sy),Image.Resampling.BICUBIC)
def save(im,id,name):
    p=OUT/IDS[id]/(name+'.webp')
    p.parent.mkdir(parents=True,exist_ok=True)
    if name=='plate':
        im.convert('RGB').save(p,quality=94,method=6)
    else:
        im.save(p,lossless=True,method=6)
def masking(im,polys,feather):
    mask=Image.new('L',SIZE)
    d=ImageDraw.Draw(mask)
    for p in polys: d.polygon(p,fill=255)
    dist=distance_transform_edt(np.array(mask)>0)
    a=np.clip(dist/feather,0,1)
    a=a*a*(3-2*a)*np.asarray(im.getchannel('A'))/255
    out=im.copy();out.putalpha(Image.fromarray((a*255).round().astype('uint8')))
    return out
def region(path,box):
    im=Image.new('RGBA',(1672,941))
    im.alpha_composite(openimg(path),(box[0],box[1]))
    return im.resize(SIZE,RES)
def source_station(state):
    p=A/'last_dressing_station'
    return region(p/f'station_{state}.png',(0,0))
def composite(base,patch):
    return Image.alpha_composite(base,patch)
plates={k:norm(INPUT/f'{k}.png') for k in IDS}
# Original artist's actual queue and quartermaster's head (not a new drawing).
g=norm(A/'dead_rations_granary/approved_reference.png')
# Hand-traced interior masks exclude the source balance pan, background
# and queue posts; each head retains original straw and forged helmet pixels.
queue=[
 ([(572,251),(581,229),(599,221),(620,224),(636,237),(645,254),(636,269),(637,292),(661,317),(650,352),(640,394),(642,428),(609,430),(587,407),(576,356),(566,327),(585,295),(590,276)],.76,.73,48,98),
 ([(668,278),(678,260),(697,261),(713,273),(717,293),(709,305),(722,328),(713,362),(684,365),(676,335),(681,308)],.67,.69,108,110),
 ([(719,300),(729,280),(744,282),(759,295),(756,311),(764,335),(752,361),(729,354),(724,326)],.64,.66,139,122),
 ([(771,319),(780,302),(791,303),(804,316),(803,333),(810,347),(798,369),(779,359)],.6,.63,166,130),
 ([(801,325),(811,305),(826,307),(837,321),(836,333),(842,348),(832,360),(813,355)],.57,.62,202,134)]
q=empty()
for poly,sx,sy,tx,ty in queue:
    q=composite(q,warp(masking(g,[poly],4),sx,sy,tx,ty))
save(q,'granary','source_scarecrows')
head=[[(234,201),(280,189),(319,196),(335,220),(329,244),(320,260),(303,278),(291,298),(272,295),(247,276),(226,253),(217,228)]]
plates['granary']=composite(plates['granary'],warp(masking(g,head,5),.77,.80,31,75))
# Original discrete, already-authored fair/bribe patches.
for name,box,t in [
 ('storage_fair',(542,244),(.76,.65,47,102)),('ledger_fair',(320,668),(.82,.67,-7,101)),
 ('floor_fair',(937,670),(.75,.76,34,98)),('bribe_silence',(372,744),(.74,.65,27,110))]:
 patch=warp(region(A/'dead_rations_granary'/f'{name}.png',box),*t)
 save(patch,'granary',name)
# Station: the two specific source regions show the banner removal and original
# hand/cloth toggle; feather only in surrounding stationary cloth/stone.
banner=[[(115,5),(334,5),(333,120),(324,233),(303,303),(265,327),(174,312),(148,272),(126,173)]]
work=[[(105,363),(190,345),(274,347),(365,366),(376,446),(439,495),(503,541),(522,621),(499,681),(443,687),(373,662),(315,638),(256,578),(175,562),(116,518),(93,464)]]
# Use separate local projections for the hanging cloth and worktop. This
# preserves their respective original state pixels without transplanting a wall.
for state in ('passed','standard','bandages'):
    src=source_station(state)
    p=warp(masking(src,banner,12),.77,.83,12,37)
    p=composite(p,warp(masking(src,work,13),.78,.72,25,60))
    save(p,'seam','station_'+state)
# Watchman: original character, signal staff, hand and registered salvage poses.
sroot=A/'pilot_01/last_signal'
s=norm(sroot/'source/original_master.png')
guard=[[(577,370),(641,326),(719,265),(745,208),(793,174),(855,190),(864,146),(942,143),(980,176),(980,251),(1009,300),(1048,341),(1048,415),(1000,463),(950,500),(888,571),(855,590),(767,599),(715,567),(679,530),(625,497),(584,459)]]
# The reframe retains this guard's original screen-space location almost exactly.
# Only blend across stationary sky/stone, never through the skeleton's face.
plates['signal']=composite(plates['signal'],masking(s,guard,27))
for i in range(3):
    pose=composite(s,region(sroot/f'animation/salvage_action_{i}.png',(930,160)))
    save(masking(pose,guard,27),'signal',f'salvage_{i}')
save(masking(norm(sroot/'outcomes/salvage.png'),guard,27),'signal','salvage')
paper=[[(483,502),(718,501),(796,558),(779,656),(520,669),(455,591)]]
save(masking(norm(sroot/'outcomes/truth.png'),paper,24),'signal','truth')
# Existing original Faceless outcome alpha sprites will be placed directly in
# Godot at the registered transform; no invented interpretation of face/reward.
for name,plate in plates.items():
    save(plate,name,'plate')
