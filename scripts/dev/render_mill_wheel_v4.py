"""Offline source-textured rigid wheel, isolated art candidate (not Godot runtime)."""
import argparse, hashlib, json, math, shutil, subprocess
from pathlib import Path
import cv2
import numpy as np
from PIL import Image, ImageDraw
BOX=(880,160,1040,325); W,H=160,165; CENTER=np.array([990.,244.]); AXIS=np.array([-39.,-3.]); N=12; S=16

def project(t,r=1.,depth=0.):
    dy=71*r*math.sin(t)
    return CENTER+np.array([55*r*math.cos(t)+.15*dy,dy])+depth*AXIS

def mask_poly(points):
    m=Image.new('L',(W,H));ImageDraw.Draw(m).polygon([tuple(np.asarray(p)-BOX[:2]) for p in points],fill=255);return np.asarray(m)>0

def quad(img, src, dst, target, allowed, shade=1.):
    src=np.float32(src)-np.float32(BOX[:2]); dst=np.float32(dst)-np.float32(BOX[:2]); mat=cv2.getPerspectiveTransform(src,dst)
    warped=cv2.warpPerspective(img,mat,(W,H),flags=cv2.INTER_NEAREST)
    m=np.zeros((H,W),np.uint8);cv2.fillConvexPoly(m,np.rint(dst).astype(np.int32),255);sel=(m>0)&allowed
    target[sel]=np.clip(warped[sel].astype(float)*shade,0,255).astype(np.uint8)
    return sel

def build(rgb,frames):
    sil=mask_poly([(963,171),(990,169),(1010,171),(1023,176),(1023,247),(981,249),(970,264),(966,284),(957,300),(949,310),(926,315),(908,307),(899,291),(896,269),(896,245),(901,222),(909,205),(923,188),(940,177)])
    occluder=mask_poly([(967,254),(978,250),(1039,251),(1039,324),(950,324),(953,302),(960,289),(963,271)]) | mask_poly([(977,237),(985,231),(1003,234),(1019,240),(1019,251),(978,251),(974,244)]) | mask_poly([(887,290),(898,291),(903,304),(915,310),(939,313),(951,310),(951,324),(880,324),(880,310)])
    allowed=sil & ~occluder
    # Reconstruct a stationary shaded plank wall, not tiled original spokes.
    yy,xx=np.mgrid[160:325,880:1040];rng=np.random.default_rng(413)
    noise=rng.normal(0,1,(H,W)); grain=cv2.GaussianBlur(noise,(3,15),0);grain/=max(grain.std(),.01)
    soft=cv2.GaussianBlur(noise,(13,13),0);soft/=max(soft.std(),.01)
    pos=xx+0.07*(yy-244); boundaries=np.array([899,911,924,940,952,969,986,1004,1022,1035]);idx=np.clip(np.searchsorted(boundaries,pos)-1,0,len(boundaries)-2)
    left=boundaries[idx];right=boundaries[idx+1];seam=np.minimum(abs(pos-left),abs(right-pos)); widths=np.array([2,-3,4,-2,3,-4,1,-1,2])
    shade=widths[idx]+grain*1.7+soft*2.2+noise*1.1-6*np.exp(-seam**2/1.3)+3*np.exp(-((pos-left-2)/1.2)**2)
    shade+=4*np.clip((yy-170)/100,0,1)-5*np.exp(-((xx-990)/35)**2)
    clean=np.clip(np.array([37,32,31])+shade[:,:,None],0,255).astype(np.uint8)
    base=rgb.copy();base[allowed]=clean[allowed]
    spoke_src=[(988,215),(997,215),(996,183),(988,183)]
    paddle_src=[(906,207),(939,207),(939,215),(904,215)]
    rim_src=[(988,215),(997,215),(996,183),(988,183)]
    frames_out=[]; detail_masks=[]
    for i in range(frames):
        a=math.tau*i/frames; target=base.copy(); rim_pixels=np.zeros((H,W),bool)
        def rim(depth,brightness):
            for j in range(S):
                t=a+j*math.tau/S;u=t+math.tau/S
                pts=[project(t,0.81,depth),project(u,0.81,depth),project(u,1.00,depth),project(t,1.00,depth)]
                shade=brightness*(1.06+.10*math.sin(t+.3))
                rim_pixels[:]|=quad(rgb,rim_src,pts,target,allowed,shade)
                if j%2==0:
                    p=project(t,.91,depth)-BOX[:2];x,y=np.rint(p).astype(int)
                    if 0<=x<W and 0<=y<H and allowed[y,x]:target[y,x]=np.minimum(target[y,x].astype(int)+[13,10,7],255)
        def spokes(depth,brightness):
            for j in range(8):
                t=a+j*math.tau/8-math.pi/2
                dst=[project(t-.45,.17,depth),project(t+.45,.17,depth),project(t+.105,.89,depth),project(t-.105,.89,depth)]
                quad(rgb,spoke_src,dst,target,allowed,brightness*(.95+.13*math.sin(t+.4)))
        spokes(1,.53);rim(1,.78)
        blades=[a+j*math.tau/N for j in range(N)]
        for t in sorted(blades,key=lambda t:math.cos(t),reverse=True):
            if math.cos(t)>.15:continue
            dst=[project(t-.08,1,1),project(t-.08,1,0),project(t+.09,.94,0),project(t+.09,.94,1)]
            quad(rgb,paddle_src,dst,target,allowed,1.05+.12*math.sin(t))
            underside=[project(t+.09,.94,1),project(t+.09,.94,0),project(t+.14,.88,0),project(t+.14,.88,1)]
            quad(rgb,paddle_src,underside,target,allowed,.67+.08*math.sin(t))
        spokes(0,1.02);rim(0,1.02)
        assert np.array_equal(target[~allowed],rgb[~allowed]);frames_out.append(target);detail_masks.append(rim_pixels)
    return base,allowed,frames_out,detail_masks

def main():
    p=argparse.ArgumentParser();p.add_argument('source',type=Path);p.add_argument('out',type=Path);p.add_argument('--preview-frame',type=Path);a=p.parse_args();a.out.mkdir(parents=True,exist_ok=True)
    im=Image.open(a.source).convert('RGB');assert im.size in [(1280,720),(W,H)];rgb=np.array(im.crop(BOX) if im.size==(1280,720) else im)
    base,allowed,frames,rims=build(rgb,125)
    Image.fromarray(base).save(a.out/'backing.png');Image.fromarray(allowed.astype('uint8')*255).save(a.out/'allowed_mask.png')
    for i in (0,31,62,93):Image.fromarray(frames[i]).save(a.out/f'frame_{i:03}.png')
    atlas=Image.new('RGBA',(W*10,H*13),(0,0,0,0))
    alpha=allowed.astype('uint8')*255
    for i,frame in enumerate(frames):
        rgba=np.dstack([frame,alpha]);rgba[~allowed,:3]=0
        atlas.paste(Image.fromarray(rgba),(i%10*W,i//10*H))
    atlas.save(a.out/'wheel_atlas.png')
    for i in range(len(frames)):
        cell=np.asarray(atlas.crop((i%10*W,i//10*H,(i%10+1)*W,(i//10+1)*H)))
        assert np.array_equal(cell[:,:,3],alpha) and np.array_equal(cell[:,:,:3][allowed],frames[i][allowed])
    imgs=[Image.fromarray(f) for f in frames];imgs[0].save(a.out/'wheel_v4.gif',save_all=True,append_images=imgs[1:],duration=60,loop=0,disposal=2)
    sheet=Image.new('RGB',(W*8,H*2+24),(30,30,30));d=ImageDraw.Draw(sheet)
    for i,(label,frame) in enumerate(zip(['Original','Reconstructed backing','V4 phase 0','V4 next phase'],[rgb,base,frames[0],frames[5]])):
        sheet.paste(Image.fromarray(frame).resize((W*2,H*2),Image.Resampling.NEAREST),(W*2*i,24));d.text((W*2*i+5,5),label,fill='white')
    sheet.save(a.out/'review.png')
    if a.preview_frame:
        ffmpeg=shutil.which('ffmpeg')
        if not ffmpeg:
            import imageio_ffmpeg
            ffmpeg=imageio_ffmpeg.get_ffmpeg_exe()
        still=np.array(Image.open(a.preview_frame).convert('RGB'));assert still.shape==(720,1280,3)
        with subprocess.Popen([ffmpeg,'-y','-loglevel','error','-f','rawvideo','-pix_fmt','rgb24','-s','1280x720','-r','50/3','-i','-','-an','-c:v','libx264','-crf','18','-pix_fmt','yuv420p',str(a.out/'offline_fullscale.mp4')],stdin=subprocess.PIPE) as proc:
            for frame in frames:
                full=still.copy();crop=full[160:325,880:1040];crop[allowed]=frame[allowed];proc.stdin.write(full.tobytes())
            proc.stdin.close();assert proc.wait()==0
    changes=[int(np.count_nonzero(np.any(f!=frames[(i+1)%len(frames)],axis=2))) for i,f in enumerate(frames)]
    report={'source_sha256':hashlib.sha256(a.source.read_bytes()).hexdigest(),'source_size':im.size,'frames':125,'seconds':7.5,'moving_mask_pixels':int(allowed.sum()),'adjacent_changed_min':min(changes),'adjacent_changed_max':max(changes),'outside_mask_changed':0,'rim_segments':S,'paddles':N,'rear_spokes':8,'front_spokes':8,'rim_pixels_min':min(int(x.sum()) for x in rims),'atlas_cells_exact':125,'status':'offline candidate; reconstructed hidden wall geometry and fixed occluders, not native or approved'}
    (a.out/'report.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
