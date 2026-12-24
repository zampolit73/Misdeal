"""Blender-only diagnostic for the isolated BoneDry biped. Never authorize promotion."""
import json
from pathlib import Path
import sys

import bpy
from mathutils.bvhtree import BVHTree

src, frames = sys.argv[sys.argv.index('--')+1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.fps = 24
bpy.ops.import_scene.gltf(filepath=str(Path(src).resolve()))
objects = [o for o in scene.objects if o.type == 'MESH']
cloth = [o for o in objects if o.name.startswith('cloth_')]
body = [o for o in objects if o.name == 'biped_body']


def tree(obj, graph):
    evaluated = obj.evaluated_get(graph)
    mesh = evaluated.data
    points = [evaluated.matrix_world @ v.co for v in mesh.vertices]
    return BVHTree.FromPolygons(points, [list(p.vertices) for p in mesh.polygons])


hits = []
if body and cloth:
    for frame in range(int(frames)):
        scene.frame_set(frame)
        graph = bpy.context.evaluated_depsgraph_get()
        torso = tree(body[0], graph)
        hits.append(sum(len(torso.overlap(tree(piece, graph))) for piece in cloth))
report = dict(intersecting_frames=sum(x>0 for x in hits), samples=len(hits),
              triangle_pairs=hits, runtime_allowed=False,
              status='unverified' if not hits else 'intersections' if any(hits) else 'review')
Path('contacts.json').write_text(json.dumps(report, indent=2)+'\n')
