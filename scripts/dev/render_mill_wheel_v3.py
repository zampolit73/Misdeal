"""Offline projected rigid mill wheel draft. No runtime dependencies or assets."""
import argparse, hashlib, json, math
from pathlib import Path
import cv2
import numpy as np
from PIL import Image, ImageDraw

BOX=(880,160,1040,325)
CENTER=np.array([987.,243.]); AXIS=np.array([-37.,-2.]); N=12
W,H=160,165

def project(angle, r=1., depth=0.):
    dy=70*r*math.sin(angle)
    return CENTER+np.array([54*r*math.cos(angle)+.18*dy,dy])+depth*AXIS

def polygon(points):
    m=Image.new('L',(W,H)); ImageDraw.Draw(m).polygon([tuple(np.asarray(p)-BOX[:2]) for p in points],fill=255)
    return np.asarray(m)>0

def texture_quad(img, src, dst, target, allowed, shade=1.):
    # Perspective-correct rigid source timber, not a periodic texture field.
    src=np.float32(src)-np.float32(BOX[:2]); dst=np.float32(dst)-np.float32(BOX[:2])
    mat=cv2.getPerspectiveTransform(src,dst)
    warped=cv2.warpPerspective(img,mat,(W,H),flags=cv2.INTER_NEAREST)
    m=np.zeros((H,W),np.uint8); cv2.fillConvexPoly(m,np.rint(dst).astype(np.int32),255)
    sel=(m>0)&allowed
    target[sel]=np.clip(warped[sel].astype(float)*shade,0,255).astype(np.uint8)


def main():
    p=argparse.ArgumentParser();p.add_argument('source',type=Path);p.add_argument('out',type=Path);p.add_argument('--frames',type=int,default=125);p.add_argument('--preview-frame',type=Path);a=p.parse_args();a.out.mkdir(parents=True,exist_ok=True)
    im=Image.open(a.source).convert('RGB'); assert im.size in [(1280,720),(W,H)]
    rgb=np.array(im.crop(BOX) if im.size==(1280,720) else im)
    yy,xx=np.mgrid[160:325,880:1040]; dy=yy-CENTER[1]; qx=(xx-CENTER[0]-.18*dy)/54; qy=dy/70
    rad=np.hypot(qx,qy)
    # Keep exact rim/axle/foreground. Extend only into the visible inter-rim gap.
    face=polygon([(978,180),(1020,177),(1019,252),(974,310),(960,296),(950,273),(945,249),(946,228),(954,205),(966,189)]) & (rad>.13)
    band=polygon([(941,178),(975,177),(962,190),(949,207),(939,229),(936,248),(939,269),(945,290),(951,299),(918,301),(910,286),(905,268),(904,249),(906,229),(915,207),(927,190)])
    occluder=polygon([(968,254),(980,250),(1039,251),(1039,324),(950,324),(953,302),(960,289),(963,271)]) | polygon([(977,237),(985,231),(1003,234),(1019,240),(1019,251),(978,251),(974,244)]) | polygon([(887,290),(898,291),(903,304),(915,310),(939,313),(951,310),(951,324),(880,324),(880,310)])
    face &= ~occluder; band &= ~occluder; allowed=face|band
    # Keep original dark gap pixels; replace brighter original wood inside the
    # moving region, then restore local texture with nonperiodic source noise.
    luma=rgb.astype(float)@np.array([.299,.587,.114])
    wood=allowed & (luma>np.where(band,59,48))
    wood=cv2.dilate(wood.astype(np.uint8),np.ones((3,3),np.uint8)).astype(bool)&allowed
    clean=cv2.inpaint(rgb,wood.astype(np.uint8)*255,4,cv2.INPAINT_TELEA)
    rng=np.random.default_rng(904); noise=rng.normal(0,1,(H,W)); coarse=cv2.GaussianBlur(noise,(0,0),1.3);coarse/=max(coarse.std(),.01)
    # Limit light residues of static spokes rather than fill the entire wheel
    # with a featureless synthetic disk.
    lum=clean.astype(float)@np.array([.299,.587,.114]); limit=np.where(band,65,52)
    factor=np.minimum(1.,limit/np.maximum(lum,1.))
    backing=np.clip(clean.astype(float)*factor[:,:,None]+(coarse*2.5+noise*1.2)[:,:,None],0,255).astype(np.uint8)
    base=rgb.copy();base[wood]=backing[wood]
    Image.fromarray(base).save(a.out/'backing.png')
    # source quadrilaterals hand registered against the approved original.
    spoke_src=[(989,220),(997,220),(995,190),(988,190)]
    paddle_src=[(905,207),(946,208),(944,216),(903,215)]
    frames=[]
    for i in range(a.frames):
        angle=2*math.pi*i/a.frames; target=base.copy()
        # 8 radial timbers; endpoint widths shrink towards the hub.
        for j in range(8):
            t=angle+j*math.tau/8-.5*math.pi
            dst=[project(t-.48,.17),project(t+.48,.17),project(t+.105,.96),project(t-.105,.96)]
            texture_quad(rgb,spoke_src,dst,target,face, .95+.12*math.sin(t+.4))
        # Full-width exposed blades, same angular clock; sort by visible depth.
        blades=[angle+j*math.tau/N for j in range(N)]; blades=[t for t in blades if math.cos(t)<-.12]
        for t in sorted(blades,key=lambda t:math.cos(t),reverse=True):
            dst=[project(t-.052,1,1),project(t-.052,1,0),project(t+.073,.92,0),project(t+.073,.92,1)]
            texture_quad(rgb,paddle_src,dst,target,band,.89+.1*math.sin(t))
        assert np.array_equal(target[~allowed],rgb[~allowed])
        frames.append(Image.fromarray(target))
    changes=[int(np.count_nonzero(np.any(np.asarray(frames[i])!=np.asarray(frames[(i+1)%len(frames)]),axis=2))) for i in range(len(frames))]
    # Preserve source resolution. Enlarged contact sheet only for diagnostic review.
    for i in (0,a.frames//4,a.frames//2,3*a.frames//4): frames[i].save(a.out/f'frame_{i:03}.png')
    frames[0].save(a.out/'wheel_v3.gif',save_all=True,append_images=frames[1:],duration=60,loop=0,disposal=2)
    panels=[Image.fromarray(rgb),Image.fromarray(base),frames[0],frames[max(1,a.frames//25)]]
    sheet=Image.new('RGB',(W*8,H*2+24),(30,30,30));d=ImageDraw.Draw(sheet)
    for i,(label,frame) in enumerate(zip(['Original','Backing draft','V3 - phase 0','V3 - next phase'],panels)):
        sheet.paste(frame.resize((W*2,H*2),Image.Resampling.NEAREST),(W*2*i,24));d.text((W*2*i+5,5),label,fill='white')
    sheet.save(a.out/'review.png')
    if a.preview_frame:
        import subprocess
        still=np.asarray(Image.open(a.preview_frame).convert('RGB'))
        assert still.shape==(720,1280,3)
        with subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pix_fmt','rgb24','-s','1280x720','-r','50/3','-i','-','-an','-c:v','libx264','-crf','18','-pix_fmt','yuv420p',str(a.out/'offline_fullscale.mp4')],stdin=subprocess.PIPE) as proc:
            for frame in frames:
                full=still.copy(); crop=full[160:325,880:1040]; crop[allowed]=np.asarray(frame)[allowed]
                proc.stdin.write(full.tobytes())
            proc.stdin.close()
            assert proc.wait()==0
    (a.out/'report.json').write_text(json.dumps({'source_sha256':hashlib.sha256(a.source.read_bytes()).hexdigest(),'source_size':im.size,'frames':a.frames,'seconds':a.frames*.060,'moving_mask_pixels':int(allowed.sum()),'adjacent_changed_min':min(changes),'adjacent_changed_max':max(changes),'outside_mask_changed':0,'status':'offline prototype; fixed original rim and foreground; no Godot validation or art approval'},indent=2)+'\n')

if __name__=='__main__': main()
