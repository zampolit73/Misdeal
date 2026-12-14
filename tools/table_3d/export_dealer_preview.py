"""Export a portable PBR review copy from the open dealer studio in Blender 4.3.2.

blender -b Wizard31_Animated.blend --python-exit-code 1 -P tools/table_3d/export_dealer_preview.py -- Wizard31_Review.glb
Does not save the changes to the .blend. The QA game consumes body.glb instead.
"""
from pathlib import Path
import sys

import bpy
import numpy as np

out=Path(sys.argv[-1]).resolve()
if out.suffix.lower()!='.glb' or out.name.lower()=='body.glb' or out.exists():
    raise RuntimeError('Choose a new review .glb path. The game model must stay separate.')

rig=bpy.data.objects['DealerBody']
s=bpy.context.scene
s.frame_set(1)
bpy.ops.object.select_all(action='DESELECT')
rig.select_set(True)
meshes=[x for x in rig.children if x.type=='MESH']
if len(meshes)!=10 or not rig.animation_data.action:
    raise RuntimeError('Open the generated dealer studio with an active action')
for item in meshes:item.select_set(True)
bpy.context.view_layer.objects.active=rig


def bake(name,data):
    h,w=data.shape[:2]
    bitmap=bpy.data.images.new(name,width=w,height=h,alpha=False)
    bitmap.colorspace_settings.name="Non-Color"
    pixels=np.ones((h,w,4),dtype=np.float32)
    pixels[:,:,:3]=np.clip(data,0,1)
    bitmap.pixels.foreach_set(pixels.ravel())
    bitmap.update()
    bitmap.pack()
    return bitmap


def surface_maps(label,rise,rough):
    # Approximate tangent-space relief. Inputs are the authored thread pattern,
    # brocade and color variation, not scanned physical displacement.
    image=bpy.data.images[label]
    w,h=image.size[:]
    arr=np.empty(w*h*4,np.float32)
    image.pixels.foreach_get(arr)
    rgb=arr.reshape(h,w,4)[:,:,:3]
    height=rgb@np.array([.27,.60,.13],np.float32)
    cloth=label=='brocade.png'
    stitch=label=='Thorn embroidery'
    if stitch:
        height=np.clip((height-.085)*2.2,0.,1.)
    if cloth:
        rows,columns=np.ogrid[:h,:w]
        height=height+.020*np.sin(rows*1.52+columns*1.28).astype(np.float32)
    normal=np.ones((h,w,3),np.float32)
    for channel,axis in enumerate((1,0)):
        normal[:,:,channel]=(np.roll(height,1,axis)-np.roll(height,-1,axis))*rise
    normal*=1/np.sqrt((normal*normal).sum(axis=2,keepdims=True))
    n=bake(label+' relief',normal*.5+.5)
    properties=np.ones((h,w,3),np.float32)
    properties[:,:,1]=rough-(.26 if stitch else .10)*height
    properties[:,:,2]=.74*height if stitch else 0.
    return n,bake(label+' roughness and metal',properties)


relief={name:surface_maps(name,r,gloss) for name,r,gloss in [
    ('Thorn embroidery',.87,.73),('brocade.png',1.35,.92),('face.png',.54,.63)]}
for mat in {m for obj in meshes for m in obj.data.materials}:
    mat.use_nodes=True
    nodes=mat.node_tree.nodes
    link=mat.node_tree.links.new
    tex=next((n.image for n in nodes if n.type=='TEX_IMAGE'),None)
    nodes.clear()
    finish=nodes.new('ShaderNodeBsdfPrincipled')
    target=nodes.new('ShaderNodeOutputMaterial')
    link(finish.outputs[0],target.inputs[0])
    finish.inputs['Base Color'].default_value=mat.diffuse_color
    finish.inputs['Metallic'].default_value=mat.metallic
    finish.inputs['Roughness'].default_value=mat.roughness
    if tex:
        detail,orm=relief[tex.name]
        base=nodes.new("ShaderNodeTexImage")
        base.image=tex
        link(base.outputs['Color'],finish.inputs['Base Color'])
        norm=nodes.new('ShaderNodeTexImage')
        norm.image=detail
        tangent=nodes.new('ShaderNodeNormalMap')
        link(norm.outputs['Color'],tangent.inputs['Color'])
        link(tangent.outputs['Normal'],finish.inputs['Normal'])
        packed=nodes.new('ShaderNodeTexImage')
        packed.image=orm
        split=nodes.new("ShaderNodeSeparateColor")
        link(packed.outputs[0],split.inputs[0])
        link(split.outputs[1],finish.inputs['Roughness'])
        link(split.outputs[2],finish.inputs['Metallic'])
    if mat.name in ('Burnished','OldGold'):
        finish.inputs['Base Color'].default_value=(.13,.027,.007,1.)
        finish.inputs['Metallic'].default_value=.45
    if mat.name.startswith('Garnet'):
        finish.inputs['Roughness'].default_value=.24
        finish.inputs['Metallic'].default_value=.22
    if mat.name=='Umber':
        paint=nodes.new('ShaderNodeVertexColor')
        paint.layer_name='SkinTone'
        link(paint.outputs['Color'],finish.inputs['Base Color'])
        finish.inputs['Roughness'].default_value=.56
    if mat.name in ('Iris','Sclera','Pupil'):
        finish.inputs['Roughness'].default_value=.32
    mat.use_backface_culling=False
bpy.ops.export_scene.gltf(filepath=str(out),export_format='GLB',use_selection=True,
    export_skins=True,export_animations=True,export_frame_range=True,export_force_sampling=True,
    export_animation_mode='ACTIVE_ACTIONS',export_tangents=True,export_image_format='JPEG',
    export_jpeg_quality=94)

