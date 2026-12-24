"""Preserve the face, letters and all settings. Only reduce the three turned rings."""
from collections import defaultdict
import json
from pathlib import Path
import re

BANDS = {"bronze_band", "gold_wire0", "gold_wire1"}


def parts(path):
    points = [None]
    groups = defaultdict(list)
    name = None
    for line in path.read_text().splitlines():
        w = line.split()
        if not w:
            continue
        if w[0] == 'o':
            name = w[1]
        elif w[0] == 'v':
            points.append(tuple(w[1:4]))
        elif w[0] == 'f':
            ids = [int(c.split('/')[0]) for c in w[1:]]
            if not name or min(ids) < 1:
                raise ValueError("Expected named Sculta OBJ parts with absolute indices")
            groups[name].append([points[i] for i in ids])
    return groups


def write(path, groups):
    count = 0
    with path.open('w') as stream:
        for name, polygons in groups.items():
            print("o", name, file=stream)
            ids = {}
            for poly in polygons:
                for v in poly:
                    if v not in ids:
                        count += 1
                        ids[v] = count
                        print("v", *v, file=stream)
            for poly in polygons:
                print("f", *(ids[v] for v in poly), file=stream)


def build(run, source, render):
    def inspect(path):
        data = json.loads(run('hullyeah', 'inspect', '--json', path))
        if not data['watertight'] or any(data[k] for k in ('non_manifold_edges', 'zero_area_tris', 'winding_conflicts')):
            raise ValueError("Mesh failed closure or orientation: "+str(path))
        return data

    mesh = parts(source)
    if not BANDS <= mesh.keys() or len(mesh) != 29:
        raise ValueError('Expected the 29-part Keeper signet')
    write(Path('bands.obj'), {k:v for k,v in mesh.items() if k in BANDS})
    baseline = inspect(source)
    info = []
    render(source, 'original.png')
    for target in (3500, 2000):
        prefix = 'lod'+str(target)
        run('hullyeah', 'eval', '--strict', '--in', 'bands.obj', '-e',
            f'| weld(eps=0.00001, preserve_parts=true) | decimate(tris={target-632}) | assert(watertight)',
            '--out', prefix+'-rings.obj')
        bands = parts(Path(prefix+'-rings.obj'))
        if bands.keys() != BANDS:
            raise ValueError("Lost ring part")
        obj = Path(prefix+'.obj')
        write(obj, {**mesh, **bands})
        parsed = parts(obj)
        if any(mesh[k] != parsed[k] for k in mesh.keys()-BANDS):
            raise ValueError('Relief changed')
        stat = inspect(obj)
        ratio = abs(stat['volume']/baseline['volume']-1)
        if (set(stat['parts']) != set(baseline['parts']) or stat['components'] != 29
                or abs(stat['tris']-target)>2 or ratio > .04):
            raise ValueError(f"Rejected {prefix}: {stat['tris']} tris, volume delta {ratio}")
        summary = run('hullyeah', 'eval', '--strict', '--in', obj, '-e',
                      '| uv_pack(angle=45, margin=0.01) | bake_maps(res=256, samples=8, ao="sdf")',
                      '--out', prefix+'.glb', '--orm-map', prefix+'-orm.png',
                      '--normal-map', prefix+'-normal.png')
        if not re.search(r'overlap=0(?:\s|$)', summary):
            raise ValueError("UV overlap")
        # Rejoin seam vertices in a temporary audit copy only.
        check = prefix+'-seams.obj'
        run('hullyeah', 'eval', '--strict', '--in', prefix+'.glb', '-e',
            '| weld(eps=0.00001, preserve_parts=true) | assert(watertight)', '--out', check)
        exported = inspect(check)
        if (exported['tris'] != stat['tris'] or set(exported['parts']) != set(mesh)
                or exported['components'] != stat['components']):
            raise ValueError("GLB round-trip failed")
        render(obj, prefix+'.png')
        info.append(dict(tris=stat['tris'], original=baseline['tris'], protected=len(mesh)-3,
                         volume_delta=ratio, parts=stat['components'], uv_overlap=0))
    return info
