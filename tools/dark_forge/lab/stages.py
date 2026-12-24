"""Recover a single verified intermediate without treating it as final evidence."""
from pathlib import Path
from hashlib import sha256
import json
import os
import shutil
import tempfile
import time


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def cached(cmd, spec, out, refresh, invoke):
    # Only commands with a single self-contained input and one output are eligible.
    args = list(map(str, cmd))
    if args[0]=='jolteon' and args[1]=='render':
        src = 2
    elif args[0]=='sculta' and args[1]=='eval':
        src = len(args)-1
    elif args[0]=='hullyeah' and 'bands.obj' in args and 'decimate(' in ' '.join(args):
        src = args.index('--in')+1
    else:
        return invoke(), False
    dst = args.index('--out')+1
    source, target = Path(args[src]), Path(args[dst])
    args[src], args[dst] = 'input'+source.suffix, 'output'+target.suffix
    recipe = {k:v for k,v in spec.items() if k!='files'}
    token = sha256(json.dumps([recipe,args,digest(source)],sort_keys=True).encode()).hexdigest()
    root = out/'.stages'/token
    root.mkdir(parents=True, exist_ok=True)
    if not refresh:
        for saved in sorted(root.glob('v*'), reverse=True):
            try:
                data = saved/'data'
                log = saved/'log'
                if saved.is_symlink() or any(p.is_symlink() for p in (data,log)):
                    continue
                if (saved/'sha').read_text() != digest(data)+digest(log):
                    continue
                shutil.copyfile(data,target)
                return log.read_text(), True
            except OSError:
                continue
    msg = invoke()
    if target.is_file() and target.stat().st_size and (args[0]!='jolteon' or 'strict=PASS' in msg):
        with tempfile.TemporaryDirectory(dir=root) as tmp:
            d = Path(tmp)/'tmp'
            d.mkdir()
            shutil.copyfile(target,d/'data')
            (d/'log').write_text(msg)
            (d/'sha').write_text(digest(d/'data')+digest(d/'log'))
            d.rename(root/f'v{time.time_ns()}-{os.getpid()}')
    return msg, False
