"""Blender backend for the common XIII design."""
import json
import math
from pathlib import Path
import bpy

bpy.ops.wm.read_factory_settings(use_empty=True)
for name, kind, args, scale, rot, pos, width in json.loads(Path('ring.json').read_text()):
    if kind == "torus":
        bpy.ops.mesh.primitive_torus_add(major_radius=args[0], minor_radius=args[1],
                                        major_segments=args[2], minor_segments=args[3])
    elif kind == "cyl":
        bpy.ops.mesh.primitive_cylinder_add(radius=args[0], depth=args[1], vertices=args[2])
    else:
        bpy.ops.mesh.primitive_cube_add(size=1)
        scale = args
    obj = bpy.context.object
    obj.name = name
    if width:
        group = obj.vertex_groups.new(name='rim')
        group.add([v.index for v in obj.data.vertices if v.co.z > 0], 1, 'REPLACE')
        mod = obj.modifiers.new("rim", 'BEVEL')
        mod.limit_method = 'VGROUP'
        mod.vertex_group = 'rim'
        mod.width = width
        mod.segments = 3
    obj.scale = scale
    obj.rotation_euler = [math.radians(a) for a in rot]
    obj.location = pos
bpy.ops.wm.obj_export(filepath=str(Path('blender.obj').resolve()), forward_axis='Y',
                      up_axis='Z', export_uv=False, export_materials=False, export_triangulated_mesh=False)
