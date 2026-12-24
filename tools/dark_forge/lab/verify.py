"""Exercise real DARK FORGE commands from a separate temporary output tree."""
import argparse
import json
from pathlib import Path
import statistics
import subprocess
import sys
import time

LAB = Path(__file__).resolve().parent
FORGE = LAB.parent/'forge.py'


def trial(source, root, *options):
    command = [sys.executable, FORGE, 'art', source, '--out', root, *options]
    values = []
    for i in range(4):
        start = time.perf_counter()
        item = json.loads(subprocess.check_output(command, text=True))
        values.append((time.perf_counter()-start)*1000)
        if item['cache_hit'] != (i > 0) or not item['review_required']:
            raise ValueError('Unexpected checkpoint state')
        if i == 0:
            saved = item['checkpoint']
        if item['checkpoint'] != saved:
            raise ValueError('Unstable checkpoint')
    return dict(task=item['task'], fresh_ms=values[0], repeat_ms=statistics.median(values[1:]),
                samples_ms=values, checkpoint=Path(saved).name)


def main():
    p = argparse.ArgumentParser()
    p.add_argument('folder', type=Path)
    p.add_argument('obj', type=Path)
    p.add_argument('--experimental', action='store_true')
    p.add_argument('--sculta', type=Path)
    a = p.parse_args()
    a.folder.mkdir(parents=True)
    svg = a.folder/'xiii.svg'
    svg.write_bytes((LAB/'xiii.svg.in').read_bytes())
    rows = [trial(a.obj, a.folder), trial(a.obj, a.folder, '--task','signet-lod'), trial(svg,a.folder)]
    if a.sculta:
        rows.append(trial(a.sculta, a.folder))
    if a.experimental:
        rows.append(trial(LAB/'mantle.bd',a.folder,'--experimental'))
    print(json.dumps(rows, indent=2))
    (a.folder/'timing.json').write_text(json.dumps(rows, indent=2)+'\n')


if __name__=='__main__':
    main()
