"""Bake the approved Sculta OBJ into two indexed Godot surfaces. No runtime importer."""
import base64
import hashlib
from pathlib import Path
import struct
import sys
import zlib

APPROVED = '438a6469ecbea9e19e9eb20a18c3122b048a456c2df184722af62189fe763797'


def bake(source):
    raw = source.read_bytes()
    if hashlib.sha256(raw).hexdigest() != APPROVED:
        raise ValueError("Expected the reviewed Sculta 0.5.0 Keeper OBJ")
    points, normals = [None], [None]
    sections = {key: ({}, [], [], [], []) for key in ('mount', 'face')}
    for row in raw.decode().splitlines():
        w = row.split()
        if not w:
            continue
        if w[0] in ('v', 'vn'):
            (points if w[0] == 'v' else normals).append(tuple(map(float, w[1:])))
        elif w[0] == 'o':
            name = w[1]
            face = not name.startswith(('bronze_', 'gold_wire', 'gold_step', 'gold_edge'))
            gold = name.startswith('gold_')
            lookup, pos, normal, uv, index = sections['face' if face else 'mount']
        elif w[0] == 'f':
            polygon = []
            for corner in w[1:]:
                if corner not in lookup:
                    vi, ni = map(int, corner.split('//'))
                    lookup[corner] = len(pos)//3
                    x, y, z = points[vi]
                    pos.extend((x, z, -y))
                    nx, ny, nz = normals[ni]
                    normal.extend((nx, nz, -ny))
                    # Constant material selector per primitive. No second painted inscription.
                    uv.extend((float(gold) if face else 3.0+float(gold), y/10))
                polygon.append(lookup[corner])
            for i in range(1, len(polygon)-1):
                index.extend((polygon[0], polygon[i+1], polygon[i]))  # Godot clockwise
    lines = ['[gd_resource type="Resource" format=3]', '', '[resource]']
    for key, (_, pos, normal, uv, index) in sections.items():
        print(key, len(pos)//3, len(index)//3)
        for field, values, fmt in [('pos', pos, 'f'), ('norm', normal, 'f'), ('uv', uv, 'f'), ('idx', index, 'i')]:
            buf = struct.pack('<%d%s' % (len(values), fmt), *values)
            data = base64.b64encode(zlib.compress(buf, 9)).decode()
            lines.extend([f'metadata/{key}_{field} = PackedByteArray("{data}")',
                          f'metadata/{key}_{field}_bytes = {len(buf)}'])
    return '\n'.join(lines)+'\n'


if __name__ == '__main__':
    Path(sys.argv[2]).write_bytes(bake(Path(sys.argv[1])).encode())
