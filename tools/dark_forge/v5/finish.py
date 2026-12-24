"""Reusable authoring materials for Blender 4. Run in a private output directory."""
import bpy
from mathutils import Vector
from pathlib import Path
import json
import math
import sys

s = bpy.context.scene
bpy.ops.wm.read_factory_settings(use_empty=True)
s = bpy.context.scene
src, preset = sys.argv[sys.argv.index('--')+1:]
catalog = json.loads(Path('presets.json').read_text())
materials = {}


def finish(key):
    if key in materials:
        return materials[key]
    family, rgb, metal, rough, bump, wear, soil, scale, emission, glass = catalog[key]
    color = tuple((int(rgb[i:i+2],16)/255)**2.2 for i in (0,2,4))
    m = bpy.data.materials.new('DF5 · '+key)
    m.use_fake_user = True
    m.use_nodes = True
    m.diffuse_color = (*color,1)
    nodes = m.node_tree.nodes
    link = m.node_tree.links.new
    bs = nodes.get('Principled BSDF')
    for param, value in [('Metallic',metal),('Roughness',rough),('Transmission Weight',glass),
                         ('Emission Color',(*color,1)),('Emission Strength',emission),
                         ('Sheen Weight',.38 if family=='fabric' else 0)]:
        bs.inputs[param].default_value = value
    def node(name,x,y):
        item = nodes.new('ShaderNode'+name)
        item.location = (x,y)
        return item
    coords = node('TexCoord',-1150,320)
    vector = node('VectorMath',-950,300)
    vector.operation = 'MULTIPLY'
    vector.inputs[1].default_value = (.18,2.8,2.1) if family=='wood' else (1,1,1)
    link(coords.outputs['Generated'],vector.inputs[0])
    noise = node('TexNoise',-735,290)
    noise.inputs['Scale'].default_value = scale
    noise.inputs['Detail'].default_value = 4
    link(vector.outputs[0],noise.inputs['Vector'])
    ramp = node('ValToRGB',-480,400)
    ramp.color_ramp.elements[0].color = tuple(x*(1-soil) for x in color)+(1,)
    ramp.color_ramp.elements[1].color = tuple(min(1,x*(1+wear)+.035*wear) for x in color)+(1,)
    link(noise.outputs['Fac'],ramp.inputs[0])
    link(ramp.outputs[0],bs.inputs['Base Color'])
    normal = node('Bump',-430,10)
    normal.inputs['Strength'].default_value = bump
    normal.inputs['Distance'].default_value = .018
    link(noise.outputs['Fac'],normal.inputs['Height'])
    link(normal.outputs['Normal'],bs.inputs['Normal'])
    materials[key] = m
    return m


if preset=='shelf':
    sys.path.insert(0,str(Path(__file__).resolve().parent))
    from props import build
    build(s,finish)
elif preset=='library':
    for key in catalog:
        finish(key)
    bpy.ops.wm.save_as_mainfile(filepath=str(Path('library.blend').resolve()),compress=True)
else:
    bpy.ops.wm.obj_import(filepath=src,forward_axis='Y',up_axis='Z')
    points = []
    triangles = 0
    for obj in s.objects:
        key = 'onyx' if obj.name.startswith('onyx_') else 'old_gold' if obj.name.startswith('gold_') else preset
        obj.data.materials.clear()
        obj.data.materials.append(finish(key))
        for p in obj.data.polygons:
            p.use_smooth = 'band' in obj.name or 'wire' in obj.name
            triangles += len(p.vertices)-2
        points.extend(obj.matrix_world @ v.co for v in obj.data.vertices)
    mid = Vector([(min(p[k] for p in points)+max(p[k] for p in points))/2 for k in range(3)])
    radius = max((p-mid).length for p in points)
    def aim(obj):
        obj.rotation_euler = (mid-obj.location).to_track_quat('-Z','Y').to_euler()
    bpy.ops.object.camera_add(location=mid+Vector((.73,-2.9,4))*radius)
    s.camera = bpy.context.object
    aim(s.camera)
    s.camera.data.type='ORTHO'
    s.camera.data.ortho_scale=radius*2.14
    s.camera.data.clip_start=radius*.01
    s.camera.data.clip_end=radius*12
    for xyz, rgb, power, size in [((-1.8,-1.4,2.25),(1,.79,.54),85,1.2), ((1.3,.6,1.4),(.54,.68,1),66,1.0), ((-1,2,.75),(1,.58,.28),50,.8)]:
        bpy.ops.object.light_add(type='AREA',location=mid+radius*Vector(xyz))
        lamp=bpy.context.object
        lamp.data.color=rgb
        lamp.data.energy=power*radius**2
        lamp.data.size=size*radius
        aim(lamp)
    s.world=bpy.data.worlds.new('Chapel')
    s.world.color=(.085,.074,.068)
    s.render.engine='CYCLES'
    s.cycles.samples=10
    s.cycles.use_denoising=False
    s.render.resolution_x=s.render.resolution_y=512
    s.render.resolution_percentage=100
    s.render.filepath=str(Path('proof.png').resolve())
    bpy.ops.render.render(write_still=True)
    Path('mesh.json').write_text(json.dumps(dict(triangles=triangles, radius=radius, center=list(mid))))
