"""Prepare the CC0 hm08 head and left hand for the seated Misdeal rig.
Usage: python extract.py /path/to/makehuman/data
Source revision, copyright and license are in PROVENANCE.md.
"""
import sys, hashlib, json
from pathlib import Path

data=Path(sys.argv[1])
def lines(name, digest):
    raw=(data/name).read_bytes()
    assert hashlib.sha256(raw).hexdigest()==digest, name
    for line in raw.decode().splitlines():
        if line and line[0]!='#':
            yield line.split()

vs=[]
groups={}
for e in lines('3dobjs/base.obj','8e761e6624b8f54536409135d1636da63b32486a90d4897f84e121d144f6fb4c'):
    if e[0]=='v':
        vs.append([float(q) for q in e[1:]])
    if e[0]=='g':
        g=e[1]
        groups[g]=[]
    if e[0]=='f':
        groups[g].append([int(v.split('/')[0])-1 for v in e[1:]])
for k,*offset in lines('targets/macrodetails/caucasian-male-old.target','b0d2b1d58cba0358af59833740e70229265f7da1c20a11240f4123b7192cfd6d'):
    vs[int(k)]=[v+float(d) for v,d in zip(vs[int(k)],offset)]

def patch(test):
    faces=[f for f in groups['body'] if all(test(*vs[i]) for i in f)]
    index={k:i for i,k in enumerate(sorted(set(v for f in faces for v in f)))}
    return [[[round(x,5) for x in vs[i]] for i in index], [[index[i] for i in f] for f in faces]]

def center(group):
    ids=sorted({i for f in groups['joint-l-'+group] for i in f})
    return [round(sum(vs[i][axis] for i in ids)/len(ids),6) for axis in range(3)]
src={'head':patch(lambda x,y,z:y>6.6 and abs(x)<1 and z>.33),
     'hand':patch(lambda x,y,z:x>3.76 and y<3.16 and z>1.30),
     'wrist':center('hand'),
     'joints':[[center(f'finger-{i}-{j}') for j in range(1,5)] for i in range(1,6)]}
Path(__file__).with_name('hm08.json').write_bytes((json.dumps(src,separators=(',',':'))+'\n').encode())
