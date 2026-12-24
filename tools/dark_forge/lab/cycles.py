"""Neutral CPU study. The camera is taken from the paired Jolteon report."""
import bpy
from mathutils import Vector
from math import radians
import sys

source, output, x, y, z = sys.argv[sys.argv.index('--')+1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
bpy.ops.wm.obj_import(filepath=source, forward_axis='Y', up_axis='Z')
points = [obj.matrix_world @ v.co for obj in scene.objects for v in obj.data.vertices]
mid = Vector((min(p[k] for p in points)+max(p[k] for p in points))/2 for k in range(3))
eye = Vector((float(x),float(y),float(z)))
d = (eye-mid).length
bpy.ops.object.camera_add(location=eye)
scene.camera = bpy.context.object
scene.camera.data.angle = radians(40)
scene.camera.data.clip_start = d*.001
scene.camera.data.clip_end = d*10
scene.camera.rotation_euler = (mid-eye).to_track_quat('-Z','Y').to_euler()
for pos, power in [((-.5,-.6,.8), 12), ((.4,.35,.5), 4)]:
    bpy.ops.object.light_add(type='AREA',location=mid+Vector(pos)*d)
    light = bpy.context.object
    light.rotation_euler = (mid-light.location).to_track_quat('-Z','Y').to_euler()
    light.data.size = .5*d
    light.data.energy = power*d*d
scene.world = bpy.data.worlds.new('Studio')
scene.world.color = (.21, .21, .21)
scene.render.engine = 'CYCLES'
scene.cycles.samples = 8
scene.cycles.use_denoising = False
scene.render.resolution_percentage = 100
scene.render.resolution_x = scene.render.resolution_y = 512
scene.render.filepath = output
bpy.ops.render.render(write_still=True)
