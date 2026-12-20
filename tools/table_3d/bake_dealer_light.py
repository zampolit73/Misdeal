"""Bake rest-space visibility into the exported QA GLB. Run from project root.

blender -b --factory-startup --python-exit-code 1 -P tools/table_3d/bake_dealer_light.py -- raw.glb tools/table_3d/body.glb
"""
import json
import struct
import sys
from math import cos, sin, sqrt
from pathlib import Path

import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

# RGB = local ambient visibility, upper left key, right window. A = table bounce.
# These are data, not tint or opacity. Only write surfaces with custom shaders.
TARGETS = {"Weathered", "Vermilion", "IronGrey", "Charcoal", "Silver",
           "Umber", "Aubergine", "Midnight", "Madder", "Oxblood",
           "PatinatedBrassClasp", "PatinatedBrassL", "PatinatedBrassR"}
SCALE = np.array([1.62, 1.32, 1.0])
GOLDEN_ANGLE = 2.399963229728653


def disc(direction, radius, count=16):
    axis = Vector(direction).normalized()
    u = axis.orthogonal().normalized()
    v = axis.cross(u)
    for i in range(count):
        angle = GOLDEN_ANGLE*i
        delta = radius*sqrt((i+.5)/count)
        yield (axis + delta*(u*cos(angle) + v*sin(angle))).normalized()


def sphere(count):
    for i in range(count):
        y = 1.0 - (2*i+1)/count
        r = sqrt(1.0-y*y)
        yield Vector((r*cos(i*GOLDEN_ANGLE), y, r*sin(i*GOLDEN_ANGLE)))


AMBIENT = tuple(sphere(64))
LIGHTS = [tuple(disc(d, r)) for d, r in [
    ((-.76, .51, .81), .45), ((.88, .51, -.21), .50), ((-.31, -.32, 1.), .62)]]


def sample(tree, point, normal, radius):
    # Continue a short distance along the ray to skip the emitting triangle.
    # Ignore far occluders on the animated hands and the opposite sleeve.
    def visibility(ray, distance):
        hit = tree.ray_cast(point + ray*.0016, ray, distance)[3]
        if hit is None:
            return 1.0
        t = hit/distance
        return t*t*(3.0-2.0*t)

    total = clear = 0.0
    for ray in AMBIENT:
        weight = normal.dot(ray)
        if weight > 0.0:
            clear += weight*visibility(ray, radius)
            total += weight
    return [clear/max(total, .001)] + [
        sum(visibility(ray, radius*3.4) for ray in cone)/len(cone) for cone in LIGHTS]


def smooth(values, triangles):
    # Filter along topology only. A gap between fingers or hair locks is a
    # discontinuity, even where two vertices are spatially very close.
    a, b = triangles.reshape(-1), np.roll(triangles, 1, axis=1).reshape(-1)
    count = (np.bincount(a, minlength=len(values)) + np.bincount(b, minlength=len(values)))
    for _ in range(2):
        accum = np.zeros_like(values)
        np.add.at(accum, a, values[b])
        np.add.at(accum, b, values[a])
        values = .62*values + .38*accum/np.maximum(1, count[:, None])
    return np.rint(values.clip(0, 1)*255).astype('u1')


def bake(src, dst):
    raw = Path(src).read_bytes()
    assert raw[:4] == b'glTF'
    length = struct.unpack_from('<I', raw, 12)[0]
    doc = json.loads(raw[20:20+length])
    data = bytearray(raw[28+length:])
    assert len(doc['buffers']) == 1 and len(data) % 4 == 0

    def array(index):
        acc = doc['accessors'][index]
        view = doc['bufferViews'][acc['bufferView']]
        assert 'byteStride' not in view and 'sparse' not in acc
        offset = view.get('byteOffset', 0) + acc.get('byteOffset', 0)
        dtype = {5126: '<f4', 5123: '<u2', 5125: '<u4'}[acc['componentType']]
        n = acc['count']*{'SCALAR': 1, 'VEC3': 3}[acc['type']]
        return np.frombuffer(data, dtype, n, offset).reshape(-1, 3).copy()

    points, faces, targets = [], [], []
    for node in doc['nodes']:
        if 'mesh' not in node:
            continue
        assert not {'matrix', 'translation', 'rotation', 'scale'} & node.keys()
        for prim in doc['meshes'][node['mesh']]['primitives']:
            attr = prim['attributes']
            assert 'COLOR_0' not in attr and prim.get('mode', 4) == 4
            xyz = array(attr['POSITION'])*SCALE
            tri = array(prim['indices']).astype('i4')
            faces.extend((tri+len(points)).tolist())
            points.extend(xyz.tolist())
            material = doc['materials'][prim['material']]['name']
            if material in TARGETS:
                normals = array(attr['NORMAL'])/SCALE
                if node['name'] in ('Cowl', 'Mantlet') and material != 'PatinatedBrassClasp':
                    normals *= -1
                radius = .105 if material == 'Umber' else (.145 if node['name'] == 'Visage' else .29)
                targets.append((material, xyz, normals, tri, attr, radius))
    tree = BVHTree.FromPolygons(points, faces, all_triangles=True)
    assert len(targets) == 20
    for name, xyz, normals, tri, attr, radius in targets:
        values = np.array([sample(tree, Vector(p), Vector(n).normalized(), radius)
                           for p, n in zip(xyz, normals)])
        mask = smooth(values, tri)
        print(name, len(mask), np.round(mask.mean(axis=0), 1), flush=True)
        attr['COLOR_0'] = len(doc['accessors'])
        doc['accessors'].append(dict(bufferView=len(doc['bufferViews']), componentType=5121,
                                     normalized=True, count=len(mask), type='VEC4'))
        doc['bufferViews'].append(dict(buffer=0, byteOffset=len(data), byteLength=mask.nbytes, target=34962))
        data.extend(mask.tobytes())
    doc['buffers'][0]['byteLength'] = len(data)
    header = json.dumps(doc, separators=(',', ':')).encode('utf8')
    header += b' '*(-len(header) % 4)
    result = struct.pack('<4sIII4s', b'glTF', 2, 28+len(header)+len(data), len(header), b'JSON')
    Path(dst).write_bytes(result + header + struct.pack('<I4s', len(data), b'BIN\0') + data)


if __name__ == '__main__':
    bake(*sys.argv[sys.argv.index('--')+1:])
