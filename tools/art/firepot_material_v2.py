from PIL import Image
import io, base64, hashlib, json, sys, colorsys
from pathlib import Path

# Hand-selected centers of existing ceramic vessels, per source cel; no geometry changes.
POTS = [
 [ [(50,49),(33,67)],[(50,44),(33,67)],[(50,47),(33,67)],[(50,49),(32,67)] ],
 [ [(65,49),(33,67)],[(64,46),(34,66)],[(63,45),(34,65)],[(63,50),(33,68)],[(65,48),(34,66)],[(63,49),(34,66)] ],
 [ [(43,49),(29,67)],[(27,36),(34,66)],[(22,24),(31,67)],[(29,67)],[(29,67)],[(27,67)] ],
 [ [(50,42),(33,66)],[(46,50),(32,67)],[(48,77),(26,70)] ],
 [ [(45,57),(31,72)],[(49,60),(31,72)],[(52,86),(27,75)],[(53,86),(31,77)],[(59,87)],[(58,85)] ],
]
def render(im):
    assert im.size==(576,480)
    dst=im.copy(); a=im.load(); b=dst.load(); counts=[]
    for row, cells in enumerate(POTS):
        for col, pots in enumerate(cells):
            changed=0
            for y in range(96):
                for x in range(96):
                    ix,iy=96*col+x,96*row+y
                    r,g,bl,alpha=a[ix,iy]
                    if alpha==0: continue
                    h,s,v=colorsys.rgb_to_hsv(r/255,g/255,bl/255)
                    w=max(0.,max(1-((x-px)/7.5)**2-((y-py)/7.0)**2 for px,py in pots))
                    # Keep dark contours and pale highlights; warm existing pottery only.
                    if w>0 and .025<h<.15 and s>.25 and v>.25:
                        k=min(1.,w*1.6)*min(1.,(s-.25)/.15)
                        nr,ng,nb=colorsys.hsv_to_rgb(h*(1-.43*k),min(.76,s+.15*k),min(1.,v+.08*k))
                        q=(round(nr*255),round(ng*255),round(nb*255),alpha)
                        b[ix,iy]=q; changed+=q!=a[ix,iy]
                    # Separate muted dark fabric from warm leather without touching skin or light linen.
                    elif s<.34 and .08<v<.56:
                        k=(1-s/.34)*.75
                        q=(round(r*(1-.07*k)),round(g*(1+.04*k)),round(bl*(1+.21*k)),alpha)
                        b[ix,iy]=q; changed+=q!=a[ix,iy]
            counts.append(dict(row=row,cel=col,changed=changed))
    assert dst.getchannel('A').tobytes()==im.getchannel('A').tobytes()
    assert len({dst.crop((c*96,r*96,(c+1)*96,(r+1)*96)).tobytes() for r,cs in enumerate(POTS) for c in range(len(cs))})==25
    assert all(x['changed']>0 for x in counts)
    return dst,counts

def main():
    src=Path(sys.argv[1]); out=Path(sys.argv[2]); out.mkdir(parents=True,exist_ok=True)
    raw=base64.b64decode(src.read_bytes()) if src.suffix=='.b64' else src.read_bytes()
    if src.suffix=='.b64': assert hashlib.sha256(raw).hexdigest()=='6d7b7a5227fd0c6ed2b65a56c16f1d94f5180fa110e494ec0c8846ad3afddab8'
    im=Image.open(io.BytesIO(raw)).convert('RGBA'); dst,counts=render(im)
    assert hashlib.sha256(im.tobytes()).hexdigest()=='09925daca9a7e9d0278f31cfe7ce55b9bd953d5f59c62d191d735730fbf51e2a'
    assert hashlib.sha256(dst.tobytes()).hexdigest()=='62d0da994f0531b6e57920160a973f22c0c4940e8a1d0380346591d73478aaac'
    dst.save(out/'road_firepot_v2.png'); buf=io.BytesIO(); dst.save(buf,format='WEBP',lossless=True,exact=True,method=6)
    webp=buf.getvalue(); decoded=Image.open(io.BytesIO(webp)).convert('RGBA')
    assert decoded.tobytes()==dst.tobytes()
    (out/'road_firepot.webp.b64').write_bytes(base64.b64encode(webp)+b'\n')
    sheet=Image.new('RGB',(1152,480),(49,47,47))
    for i,img in enumerate((im,dst)):
        bg=Image.new('RGBA',img.size,(49,47,47,255)); bg.alpha_composite(img); sheet.paste(bg.convert('RGB'),(i*576,0))
    sheet.save(out/'comparison_native.png');sheet.resize((2304,960),Image.Resampling.NEAREST).save(out/'comparison_2x.png')
    report=dict(source_rgba=hashlib.sha256(im.tobytes()).hexdigest(),candidate_rgba=hashlib.sha256(dst.tobytes()).hexdigest(),candidate_webp=hashlib.sha256(webp).hexdigest(),candidate_b64=hashlib.sha256((out/'road_firepot.webp.b64').read_bytes()).hexdigest(),alpha_exact=True,changed_pixels=sum(c['changed'] for c in counts),cels=counts)
    (out/'report.json').write_text(json.dumps(report,indent=2)); print(json.dumps(report))
if __name__=='__main__': main()
