"""Blender 4.3 background script. Output is an isolated rig study, never auto-imported.
blender -b --factory-startup -P tools/table_3d/dealer_sleeve.py -- /tmp/dealer.glb
Original Misdeal geometry, no external models, templates, add-ons or textures.
"""
import sys
from math import cos, sin, tau
from pathlib import Path

import bpy
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.frame_end = 36
scene.render.fps = 30
# Blender -Y points toward the player. Coordinates are in metres.
stations = [
    (.46, .00, 1.72, .16), (.61, .04, 1.69, .31),
    (.78, .13, 1.58, .35), (.93, .21, 1.38, .34),
    (1.06, .29, 1.13, .29), (1.12, .37, .97, .28),
    (1.18, .46, .85, .26), (1.22, .58, .78, .27),
    (1.24, .72, .73, .29), (1.26, .86, .69, .26),
    (1.27, .97, .65, .23), (1.27, 1.03, .64, .24),
    (1.26, 1.13, .62, .19), (1.26, 1.15, .62, .17),
    (1.26, 1.15, .62, .14), (1.26, 1.05, .63, .13)]
path = [Vector((x, -y, z)) for x,y,z,r in stations]
verts, faces = [], []
n = 48
for i, center in enumerate(path):
    axis = (path[min(13,i+1)]-path[max(0,min(i,13)-1)]).normalized()
    u = axis.cross(Vector((0,0,1))).normalized()
    v = axis.cross(u)
    for j in range(n):
        a = tau*j/n
        fold = .09*cos(6*a+i*.24) + .04*sin(11*a-i*.4)
        radius = stations[i][3]*(1+fold)
        verts.append(center+radius*(cos(a)*u+.85*sin(a)*v))
        if i:
            k = i*n+j
            nxt = i*n+(j+1)%n
            faces.append((k-n,nxt-n,nxt,k))
mesh = bpy.data.meshes.new("Velvet")
mesh.from_pydata(verts, [], faces)
mesh.update()
obj = bpy.data.objects.new("DealerSleeve",mesh)
scene.collection.objects.link(obj)
uv = mesh.uv_layers.new()
for name, color, metal in [('Wine',(.065,.009,.016,1),0),('Braid',(.36,.16,.04,1),.65)]:
    mat = bpy.data.materials.new(name)
    mat.diffuse_color, mat.metallic, mat.roughness = color, metal, .87-.5*metal
    mesh.materials.append(mat)
for poly in mesh.polygons:
    row, col = divmod(poly.index,n)
    poly.material_index = int(row in (10,12))
    poly.use_smooth = True
    for loop,(du,dv) in zip(poly.loop_indices,[(0,0),(1,0),(1,1),(0,1)]):
        uv.data[loop].uv = ((col+du)/n,(row+dv)/15)
bpy.ops.object.armature_add(enter_editmode=True)
rig = bpy.context.object
rig.name = "Dealer"
upper = rig.data.edit_bones[0]
upper.name = "UpperArm"
upper.head,upper.tail = path[0],path[6]
lower = rig.data.edit_bones.new("Forearm")
lower.head,lower.tail,lower.parent = path[6],path[13],upper
lower.use_connect = True
bpy.ops.object.mode_set(mode='OBJECT')
obj.parent = rig
obj.modifiers.new("Skin","ARMATURE").object = rig
groups = [obj.vertex_groups.new(name=x) for x in ("UpperArm","Forearm")]
for k in range(len(verts)):
    w = max(0,min(1,(k//n-4)/4))
    for group, weight in zip(groups,(1-w,w)):
        if weight:
            group.add([k], weight, 'REPLACE')
bone = rig.pose.bones["Forearm"]
bone.rotation_mode = "XYZ"
for frame, angle in [(1,0),(15,-.22),(21,-.22),(36,0)]:
    bone.rotation_euler.x = angle
    bone.keyframe_insert(data_path="rotation_euler",frame=frame)
rig.animation_data.action.name = "Dismiss"
scene.frame_set(1)
bpy.ops.export_scene.gltf(filepath=str(Path(sys.argv[-1]).resolve()),export_format="GLB",
                          export_animations=True,export_skins=True)
