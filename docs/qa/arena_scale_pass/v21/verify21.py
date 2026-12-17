import hashlib, subprocess as sp,numpy as np
from pathlib import Path
from PIL import Image
for name in ['pine_marks','white_dust']:
 def read(v):
    p=Path('light/act2_'+name+'_'+v)
    h=hashlib.sha256()
    r=sp.Popen(['ffmpeg','-loglevel','error','-threads','2','-i',str(p)+'.mkv','-pix_fmt','rgb24','-f','rawvideo','pipe:1'],stdout=sp.PIPE)
    for i in range(150):
        raw=r.stdout.read(1280*720*3)
        h.update(raw)
        f=np.frombuffer(raw,dtype=np.uint8).reshape(720,1280,3)
        if i*2 in [60,138,174,228,278]:assert np.array_equal(f,np.asarray(Image.open(f'light/1280/{p.name}_{i*2:03d}.png')))
        yield f
    assert not r.stdout.read() and r.wait()==0 and h.hexdigest()==p.with_suffix('.sha256').read_text().strip()
 for w in [960,1280]:
    assert len({hashlib.sha256(f.read_bytes()).digest() for f in Path('light/'+str(w)).glob('act2_'+name+'_*999.png')})==1
 counts=[]; low=720; high=0
 for i,(a,b) in enumerate(zip(read('before'),read('after'),strict=True)):
    diff=np.max(np.abs(a.astype(np.int16)-b),axis=2)
    y=np.where(diff>0)[0]
    if y.size:low=min(low,y.min());high=max(high,y.max())
    counts.append(int((diff>8).sum()))
 print(name,'min_y',low,'max_y',high,'frames >8',np.count_nonzero(counts),'peak',np.argmax(counts),'pixels',max(counts),flush=True)
 assert low>=182 and high<705 and np.count_nonzero(counts)>110

