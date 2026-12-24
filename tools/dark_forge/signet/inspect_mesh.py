"""Verify per-part closure and compare vertex clouds in design units."""
from collections import Counter
from math import dist


def read(path):
    parts = {}
    points = [None]
    for line in path.read_text().splitlines():
        w = line.split()
        if not w:
            continue
        if w[0] == 'o':
            name = w[1]
            if name in parts:
                raise ValueError(name)
            verts, faces = [], []
            parts[name] = verts, faces
        if w[0] == 'v':
            v = tuple(map(float, w[1:4]))
            points.append(v)
            verts.append(v)
        if w[0] == 'f':
            ids = [int(x.split('/')[0]) for x in w[1:]]
            faces.append([points[i] for i in ids])
    return parts


def compare(folder, names):
    a, b = [read(folder / (s+'.obj')) for s in ('sculta', 'blender')]
    result = {}
    for label, mesh in [('sculta', a), ('blender', b)]:
        if set(mesh) != set(names):
            raise ValueError(label+' part mismatch')
        triangles = 0
        for key, (verts, faces) in mesh.items():
            edges = Counter()
            for face in faces:
                triangles += len(face)-2
                edges.update(zip(face, face[1:]+face[:1]))
            if not faces or any(i == j or n != 1 or edges[j, i] != 1 for (i, j), n in edges.items()):
                raise ValueError(label+' open or inconsistent '+key)
        result[label] = dict(parts=len(mesh), vertices=sum(len(v) for v, _ in mesh.values()), triangles=triangles)

    def directed(u, v):
        return max((min(dist(p, q) for q in v) for p in set(u)-set(v)), default=0)

    delta = {}
    for name in a:
        u, v = a[name][0], b[name][0]
        delta[name] = max(directed(u, v), directed(v, u))
    result['max_vertex_distance'] = max(delta.values())
    result['per_part'] = delta
    return result
