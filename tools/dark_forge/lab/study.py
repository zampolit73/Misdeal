"""Compare new processes including OBJ load, rendering and PNG write. Linux."""
import json
from pathlib import Path
import re
import statistics
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]/'signet'))
from bench import run


def benchmark(source, root, repeats=3):
    folder = root/source.stem
    folder.mkdir(parents=True)
    fast = ['jolteon', 'render', str(source), '--mode','fast','--backend','cpu',
            '--strict','--res','512x512','--az','10','--el','63','--fill','1.1','--out','fast.png']
    import subprocess
    log = subprocess.check_output(fast, cwd=folder, stderr=subprocess.STDOUT, text=True)
    camera = re.search(r'cam: pos=\(([^)]+)\)',log).group(1).split(',')
    cycles = ['blender','-b','--factory-startup','-t','4','--python-exit-code','1','-P',
              str(Path(__file__).with_name('cycles.py').resolve()),'--',str(source),
              str(folder/'cycles.png'), *camera]
    run(cycles, folder)
    rows = {'fast':[], 'cycles':[]}
    for i in range(repeats):
        for name,cmd in [('fast',fast),('cycles',cycles)][::(-1)**i]:
            path = folder/(name+'.png')
            path.unlink()
            rows[name].append(run(cmd, folder))
            if not path.read_bytes().startswith(b'\x89PNG'):
                raise ValueError('Invalid proof')
    result = {key:{field:statistics.median(row[field] for row in data)
                   for field in ('ms','cpu_ms','rss_mib')} for key,data in rows.items()}
    result.update(camera=camera, samples=rows)
    (folder/'metrics.json').write_text(json.dumps(result, indent=2)+'\n')


if __name__=='__main__':
    for arg in sys.argv[2:]:
        benchmark(Path(arg).resolve(),Path(sys.argv[1]).resolve())
