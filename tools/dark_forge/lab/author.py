"""DARK FORGE 4.0. Content-addressed studio studies only, never game assets."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import struct
import subprocess
import sys
import tempfile
import time

from . import lods

HERE = Path(__file__).resolve().parent
TOOLS = {'preview': ['jolteon'], 'signet-lod': ['hullyeah', 'jolteon'],
         'engraving': ['clipen', 'inkscape'], 'cloth': ['bonedry'],
         'model': ['sculta', 'jolteon']}


def route(source, task='auto', experimental=False):
    default = {'.svg':'engraving', '.obj':'preview', '.glb':'preview',
               '.sculta':'model', '.bd':'cloth'}.get(source.suffix.lower())
    if task=='auto':
        task=default
    if not default or (task!=default and not (task=='signet-lod' and source.suffix=='.obj')):
        raise ValueError('Unsupported input. Keep the current Blender/Godot workflow.')
    if task=='cloth' and not experimental:
        raise ValueError('BoneDry requires --experimental and stays outside gameplay')
    return task


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def glb(path):
    raw=path.read_bytes()
    magic, version, size, length, kind = struct.unpack_from('<4sIII4s',raw)
    if (magic,version,size,kind)!=(b'glTF',2,len(raw),b'JSON'):
        raise ValueError('Invalid GLB')
    return json.loads(raw[20:20+length])


def make(task, src, before, run):
    def render(path, out):
        log = run('jolteon','render',path,'--mode','fast','--backend','cpu','--strict',
                  '--res','512x512','--az','10','--el','63','--fill','1.1','--out',out)
        if 'strict=PASS' not in log:
            raise ValueError('Review in Blender: preview rejected')
    if task=='signet-lod':
        return lods.build(run,Path(src),render)
    if task=='engraving':
        log=run('clipen','repair',src,'--svg','engraving.svg','--png','proof.png')
        if 'SI=0 OPEN_FILL=0 SLIVER=0 OOB=0' not in log or 'paths=0 ' in log:
            raise ValueError('Invalid engraving')
        for svg, image in [(src,'before.png'),('engraving.svg','after.png')]:
            run('inkscape',svg,'-o',image,'-w','512')
        if digest(Path('before.png')) != digest(Path('after.png')):
            raise ValueError('Vector conversion changed the proof. Retain original SVG.')
        return dict(identical=True)
    if task=='cloth':
        log=run('bonedry','eval','--strict','--deny-warnings','--out','cloth.png','--out','cloth.glb',src)
        data=glb(Path('cloth.glb'))
        count=sum(len(p.get('targets',[])) for m in data['meshes'] if 'cloth' in m['name']
                  for p in m['primitives'])
        if not count or not data.get('animations'):
            raise ValueError('Static cloth export')
        return dict(experimental=True, frames=json.loads(log)['clip_frames'], targets=count)
    for path, label in [(before,'before'),(src,'after')]:
        if not path:
            continue
        if task=='model':
            run('sculta','eval','--strict','--scene','--out',label+'.obj',path)
            path=label+'.obj'
        render(path,label+'.png')
    return dict(paired=bool(before))


def inventory(folder):
    return {p.name:digest(p) for p in sorted(folder.iterdir()) if p.name!='checkpoint.json'
            and p.is_file() and not p.is_symlink()}


def execute(source, out, task='auto', before=None, experimental=False, refresh=False):
    started=time.perf_counter()
    task=route(source,task,experimental)
    if before and (task not in ('preview','model') or before.suffix!=source.suffix):
        raise ValueError('Provide two comparable mesh or Sculta files')
    if out.resolve().is_relative_to(HERE.parents[2]):
        raise ValueError('Use a review directory outside the game')
    deps=[Path(shutil.which(t) or '/missing/'+t) for t in TOOLS[task]]
    deps.extend([HERE/'author.py',HERE/'lods.py'])
    inputs={name+p.suffix:p for name,p in [('source',source),('previous',before)] if p}
    for p in inputs.values():
        if p.suffix=='.glb':
            doc=glb(p)
            if any('uri' in x for k in ('buffers','images') for x in doc.get(k,[])):
                raise ValueError('Use embedded GLB')
        elif any(token in p.read_bytes().lower() for token in (b'mtllib ',b'href=',b'load(',b'load_scene(',b'@import',b'<!entity')):
            raise ValueError('Only standalone, trusted inputs can be cached')
    spec=dict(task=task, files={k:digest(p) for k,p in inputs.items()},
              tools={p.name:digest(p) for p in deps}, host=os.uname().machine)
    key=hashlib.sha256(json.dumps(spec,sort_keys=True).encode()).hexdigest()
    out=out.resolve()
    out.mkdir(parents=True,exist_ok=True)
    def result(folder,hit):
        return dict(checkpoint=str(folder), cache_hit=hit, elapsed_ms=(time.perf_counter()-started)*1000,
                    task=task, review_required=True)
    if not refresh:
        for folder in sorted(out.glob(key+'-*'),reverse=True):
            try:
                record=json.loads((folder/'checkpoint.json').read_text())
                if (record['spec']==spec and record['artifacts'] and record['artifacts']==inventory(folder)
                        and not any(p.is_symlink() for p in folder.iterdir())):
                    return result(folder,True)
            except (OSError,KeyError,ValueError):
                pass
    calls=[]
    def run(*cmd):
        t=time.perf_counter()
        proc=subprocess.run(cmd,capture_output=True,text=True,timeout=120)
        msg=proc.stdout+proc.stderr
        calls.append(dict(cmd=list(map(str,cmd)),ms=(time.perf_counter()-t)*1000,log=msg))
        if proc.returncode:
            raise ValueError(str(cmd[0])+' rejected input: '+msg[-520:])
        return msg
    final=out/(key+'-'+str(time.time_ns()))
    with tempfile.TemporaryDirectory(dir=out) as tmp:
        work=Path(tmp)/'study'
        work.mkdir()
        for name,p in inputs.items():
            shutil.copyfile(p,work/name)
            if digest(work/name)!=spec['files'][name]:
                raise ValueError('Input changed during capture')
        cwd=Path.cwd()
        try:
            os.chdir(work)
            checks=make(task, "source"+source.suffix, "previous"+before.suffix if before else None, run)
        finally:
            os.chdir(cwd)
        for path in work.glob('*.png'):
            if not path.read_bytes().startswith(b'\x89PNG\r\n\x1a\n'):
                raise ValueError('Bad proof')
        for path in work.glob('*.glb'):
            glb(path)
        (work/'checkpoint.json').write_text(json.dumps(dict(spec=spec,checks=checks,calls=calls,
            artifacts=inventory(work),review_required=True),indent=2)+'\n')
        work.rename(final)
    return result(final,False)


if __name__=='__main__':
    raise SystemExit('Use forge.py art')
