"""Optional studio tools. Standard-library only until an image command is selected."""
import json
import time
from pathlib import Path

ACTIONS=('materials','variants','review','audit','timer','shelf','reference','insights')


def register(sub):
    for name in ACTIONS:
        p=sub.add_parser(name)
        p.add_argument('--out',required=True,type=Path)
        if name in ('variants','audit'):
            p.add_argument('source',type=Path)
        if name=='reference':
            p.add_argument('before',type=Path)
            p.add_argument('after',type=Path)
        if name=='insights':
            p.add_argument('sources',nargs='+',type=Path)
        if name in ('variants','materials','shelf'):
            p.add_argument('--refresh',action='store_true')
        if name=='variants':
            p.add_argument('--names',nargs='+',required=True)
            p.add_argument('--workers',type=int,default=2)
        elif name=='review':
            p.add_argument('before',type=Path)
            p.add_argument('after',type=Path)
            p.add_argument('--takes',nargs='+',default=['stone','medium','table'])
            p.add_argument('--timeline',type=Path)
        elif name=='timer':
            p.add_argument('stage',help='Next stage or finish')
            p.add_argument('--retry',action='store_true')


def tick(path,stage,retry=False):
    import fcntl
    with path.open('a+') as f:
        fcntl.flock(f,fcntl.LOCK_EX)
        f.seek(0)
        rows=[json.loads(line) for line in f]
        if rows and rows[-1]['stage']=='finish':
            raise ValueError('Use a new timeline')
        now=time.time_ns()
        elapsed=(now-rows[-1]['ns'])/1e9 if rows else 0
        if elapsed<0 or (not rows and (retry or stage=='finish')):
            raise ValueError('Invalid sequence or clock')
        event=dict(stage=stage,retry=retry,ns=now,previous_seconds=elapsed)
        f.write(json.dumps(event)+'\n')
    rows.append(event)
    times={}
    for prev,current in zip(rows,rows[1:]):
        key=prev['stage']
        times[key]=round(times.get(key,0)+current['previous_seconds'],4)
    return dict(stages=times,total_seconds=(now-rows[0]['ns'])/1e9,
                retries=sum(r['retry'] for r in rows),events=rows)


def audit(root):
    from PIL import Image
    from hashlib import sha256
    if not root.is_dir():
        raise ValueError('Expected asset folder')
    meshes,photos,groups={},{},{}
    for p in sorted(root.rglob('*')):
        if p.is_symlink() or not p.is_file() or '.godot' in p.parts:
            continue
        key=p.relative_to(root).as_posix()
        if p.suffix.lower()=='.obj':
            with p.open() as f:
                meshes[key]=sum(max(0,len(line.split())-3) for line in f if line.startswith('f '))
        if p.suffix.lower() in {'.png','.jpg','.jpeg','.webp','.tga'}:
            with Image.open(p) as im:
                w,h=im.size
            photos[key]=dict(width=w,height=h,over_2k=max(w,h)>2048,rgba_mips_estimate=int(w*h*16/3))
            groups.setdefault(sha256(p.read_bytes()).hexdigest(),[]).append(key)
    return dict(textures=photos,duplicates=[g for g in groups.values() if len(g)>1],triangles=meshes)


def run(a):
    out=a.out.resolve()
    if out.is_relative_to(Path(__file__).resolve().parents[3]):
        raise ValueError('Keep studio outputs outside the project')
    out.parent.mkdir(parents=True,exist_ok=True)
    if a.action in ('reference','insights'):
        from .metrics import compare,analyze
        r=compare(a.before,a.after) if a.action=='reference' else analyze(a.sources)
        with out.open('x') as f:
            json.dump(r,f,indent=2)
        return r
    if a.action=='timer':
        return tick(out,a.stage,a.retry)
    if a.action=='review':
        from .review import panel
        return panel([a.before,a.after],a.takes,out,timeline=a.timeline)
    if a.action=='audit':
        report=audit(a.source)
        with out.open('x') as f:
            json.dump(report,f,indent=2)
        return dict(textures=len(report['textures']),duplicates=len(report['duplicates']),path=str(out))
    from .variants import build
    if a.action=='shelf':
        return build(None,['shelf'],out,refresh=a.refresh)
    if a.action=='materials':
        return build(None,['library'],out,refresh=a.refresh)
    if 'library' in a.names:
        raise ValueError('Use materials for the library')
    return build(a.source,a.names,out,a.workers,a.refresh)
