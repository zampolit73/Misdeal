"""Independent Blender processes. Compare a single source under identical lighting."""
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time

HERE = Path(__file__).resolve().parent


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def build(src, names, out, workers=2, refresh=False):
    bank = json.loads((HERE/'materials.json').read_text())['presets']
    if not names or len(set(names))!=len(names) or not 1<=workers<=3:
        raise ValueError("Unique variants, 1 to 3 workers")
    special = names in (['library'],['shelf'])
    if {'library','shelf'}.intersection(names) and (not special or src is not None):
        raise ValueError("Build the library separately")
    if not special and (not src or src.suffix!='.obj' or not set(names)<=bank.keys()):
        raise ValueError("Expected standalone OBJ and known presets")
    if src and b'mtllib' in src.read_bytes().lower():
        raise ValueError("Use standalone geometry")
    if out.resolve().is_relative_to(HERE.parents[2]):
        raise ValueError("Keep previews outside Misdeal")
    out.mkdir(exist_ok=True,parents=True)
    engine = Path(shutil.which('blender') or '/missing/blender').resolve()
    shared = dict(blender=sha(engine), script=sha(HERE/'finish.py'),
                  source=sha(src) if src else None, platform=list(os.uname())[::2])
    def worker(name):
        start = time.perf_counter()
        presets = bank if special else {k:bank[k] for k in sorted({name,'old_gold','onyx'})}
        spec = dict(shared, name=name, presets=presets)
        if name=='shelf':
            spec['builder']=sha(HERE/'props.py')
        key = hashlib.sha256(json.dumps(spec,sort_keys=True).encode()).hexdigest()
        def result(folder,hit):
            return dict(name=name,path=str(folder),reused=hit,ms=(time.perf_counter()-start)*1000)
        target = ['library.blend'] if name=='library' else ['source.obj','mesh.json','proof.png']
        if name=='shelf':
            target=['shelf.blend','geometry.json','before.png','after.png']
        target += ['presets.json']
        if not refresh:
            for old in sorted(out.glob(key+'-*'),reverse=True):
                try:
                    check=json.loads((old/'checkpoint.json').read_text())
                    if (check['spec']==spec and not old.is_symlink()
                            and all(not (old/f).is_symlink() and sha(old/f)==check['sha'][f] for f in target)):
                        return result(old,True)
                except (OSError,ValueError,KeyError):
                    continue
        folder=out/(key+'-'+str(time.time_ns()))
        with tempfile.TemporaryDirectory(dir=out) as tmp:
            d=Path(tmp)/'study'
            d.mkdir()
            (d/'presets.json').write_text(json.dumps(presets,indent=2))
            if src:
                shutil.copyfile(src,d/'source.obj')
                if sha(d/'source.obj')!=spec['source']:
                    raise ValueError('Changed input')
            cmd=[engine,'-b','--factory-startup','-t','2','--python-exit-code','1','-P',
                 HERE/'finish.py','--',d/'source.obj',name]
            proc=subprocess.run(cmd,cwd=d,capture_output=True,text=True,timeout=240)
            if proc.returncode:
                raise ValueError((proc.stdout+proc.stderr)[-850:])
            record=dict(spec=spec,sha={f:sha(d/f) for f in target},review_required=True)
            (d/'checkpoint.json').write_text(json.dumps(record,indent=2))
            d.rename(folder)
        return result(folder,False)
    with ThreadPoolExecutor(max_workers=workers) as pool:
        rows=list(pool.map(worker,names))
    if src and len({(Path(row['path'])/'mesh.json').read_bytes() for row in rows})!=1:
        raise ValueError("Geometry or framing drift")
    return rows
