"""Optional Blender studio setup for the seated dealer, independent from the QA export.

Run after dealer_body.py in the same Blender process. The GLB is written before
the studio lights, leather, extra fibers, keyframes and camera setup are added.
blender -b --factory-startup --python-exit-code 1 -P tools/table_3d/dealer_body.py -P tools/table_3d/dealer_studio.py -- body.glb
"""
import bpy,os
from mathutils import Vector
from pathlib import Path
import runpy
s=bpy.context.scene
# Only the studio and review export need the full 4K working repeat.
# Generate it from vector curves, replacing the packed 1K game map.
previous=bpy.data.images['Thorn embroidery']
lace=runpy.run_path(str(Path(__file__).with_name('dealer_regalia.py')))['jacquard'](4096)
previous.user_remap(lace)
bpy.data.images.remove(previous)
lace.name='Thorn embroidery'
s.render.engine='CYCLES'
s.cycles.samples=112
s.cycles.use_denoising=False
s.render.resolution_x=1600
s.render.resolution_y=1000
s.render.resolution_percentage=100
s.world=bpy.data.worlds.new('Studio')
s.world.color=(.009,.007,.014)
s.cycles.max_bounces=4
s.cycles.use_adaptive_sampling=True
s.cycles.adaptive_threshold=.022
s.render.image_settings.color_mode='RGB'
# Catch a soft blue spot behind the shoulders without lifting the shadow in the hood.
s.world.use_nodes=True
wn=s.world.node_tree.nodes
wl=s.world.node_tree.links.new
world=wn.get('World Output')
base=wn.get('Background')
base.inputs['Color'].default_value=(.009,.007,.014,1)
def worldnode(t,a,b):
    n=wn.new(t)
    n.location=(a,b)
    return n
bg=worldnode('ShaderNodeBackground',-120,-230)
tex=worldnode('ShaderNodeTexCoord',-1190,-360)
distance=worldnode('ShaderNodeVectorMath',-954,-360)
distance.operation='DISTANCE'
wl(tex.outputs['Window'],distance.inputs[0])
distance.inputs[1].default_value=(.64,.37,0.)
falloff=worldnode('ShaderNodeValToRGB',-630,-360)
ramp=falloff.color_ramp
ramp.elements[0].color=(.057,.083,.123,1)
ramp.elements[1].color=(.004,.003,.007,1)
ramp.elements[1].position=.70
ramp.interpolation='EASE'
wl(distance.outputs['Value'],falloff.inputs[0])
wl(falloff.outputs[0],bg.inputs[0])
mixer=worldnode('ShaderNodeMixShader',132,15)
path=worldnode('ShaderNodeLightPath',-225,430)
wl(path.outputs[0],mixer.inputs[0])
wl(base.outputs[0],mixer.inputs[1])
wl(bg.outputs[0],mixer.inputs[2])
wl(mixer.outputs[0],world.inputs[0])
world.location=(400,15)
def point(o):o.rotation_euler=(Vector((1.79,-1.86,.213))-o.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add(location=(1.41,-3.52,1.39))
s.camera=bpy.context.object
s.camera.data.lens=46
s.camera.data.dof.use_dof=True
s.camera.data.dof.focus_distance=(s.camera.location-Vector((1.79,-1.86,.205))).length
s.camera.data.dof.aperture_fstop=1.55
point(s.camera)
for pos,e,col in [((1.82,-2.81,.55),1.8,(1,.72,.55)),((1.06,-2.21,.86),2.8,(1,.58,.36)),((2.76,-1.3,1.26),5.2,(.33,.51,.84)),((2.25,-1.34,.66),4.4,(1,.42,.14))]:
 bpy.ops.object.light_add(type='AREA',location=pos)
 l=bpy.context.object;l.data.energy=e;l.data.size=.42;l.data.color=col;point(l)
s.frame_start=1
s.frame_end=120
s.render.fps=24
from mathutils import Quaternion
from math import sin,exp
rig=bpy.data.objects['DealerBody']
def key(name,field,v):
    b=rig.pose.bones[name]
    setattr(b,field,v)
    b.keyframe_insert(data_path=field,frame=f)
def smooth(a,b,t):
    q=max(0,min(1,(t-a)/(b-a)))
    return q*q*(3-2*q)

yaw=0
look=0
for f in range(1,121):
    t=(f-1)/24
    target=0 if f<=12 or f>96 else (-.17 if f<=55 else .17)
    yaw+=(target-yaw)*(1-exp(-5.5/24))
    look+=(max(-1,min(1,target*8))-look)*(1-exp(-19/24))
    phase_eye=t%4.8-2.
    blink=smooth(-.087,-.014,phase_eye)*(1.-smooth(.027,.166,phase_eye))
    breath=.62*sin(t*1.52)+.38*sin(t*1.17+.82)
    glance=smooth(.30,.39,t%4.8)*(1.-smooth(.53,.62,t%4.8))
    key('Head','rotation_quaternion',Quaternion((0,1,0),yaw)@Quaternion((1,0,0),.014*sin(t*1.35)))
    key('Beard','rotation_quaternion',Quaternion((1,0,0),.013*sin(t*1.9)))
    for side,suffix in [(-1,'L'),(1,'R')]:
        key('Elbow'+suffix,'location',(0,-.074,-.10 if side<0 else .025))
        key('Wrist'+suffix,'location',(0,-.169,-.14 if side<0 else .035))
        for digit in range(4):
            phase=(t+digit*.12+(2.5 if side>0 else 0))%5
            k=min(1,abs(phase-1.42)/.36)
            key('Digit'+suffix+str(digit),'rotation_quaternion',Quaternion((1,0,0),-.21*(1-k*k*(3-2*k))))
        key('Lid'+suffix,'location',(0,-.044*blink-.005*abs(look)*(1-blink),.007*blink))
        key('Blink'+suffix,'location',(0,-.017*blink,0))
        key('Blink'+suffix,'scale',(1,1-.985*blink,1))
        key('Iris'+suffix,'location',(.012*look*(1.-.35*glance),-.004*abs(look)+.0014*breath,-.004*side*look))
        key('Brow'+suffix,'location',(0,.027*max(0,side*look)-.009*abs(look)+.0035*breath*side-.004*blink,0))
rig.animation_data.action.name="Dealer focus preview"
s.frame_set(1)
guides=bpy.app.driver_namespace['misdeal_guides']
def add_fibers():
    # Render-only fiber pass. The GLB uses the underlying locks and guard hairs.
    from random import Random
    rng=Random(104)
    hair_mats=[]
    for i,col in enumerate([(.026,.016,.012),(.127,.107,.09),(.232,.222,.209),(.415,.408,.387)]):
        m=bpy.data.materials.new('Whiskers '+str(i))
        m.diffuse_color=(*col,1)
        m.roughness=.78
        hair_mats.append(m)
    for bone in ['Head','Beard']:
        strokes=bpy.data.curves.new('Groom '+bone,'CURVE')
        strokes.dimensions='3D'
        strokes.resolution_u=2
        strokes.bevel_depth=.00054
        strokes.bevel_resolution=0
        for m in hair_mats: strokes.materials.append(m)
        ob=bpy.data.objects.new('Groom '+bone,strokes)
        s.collection.objects.link(ob)
        ob.parent=rig
        ob.parent_type='BONE'
        ob.parent_bone=bone
        bpy.context.view_layer.update()
        ob.matrix_world=rig.matrix_world.copy()
        for guide,parent in guides:
            if parent!=bone:continue
            for j in range(41 if bone=='Beard' else 29):
                sp=strokes.splines.new('NURBS')
                sp.points.add(len(guide)-1)
                sp.order_u=3
                sp.use_endpoint_u=True
                sp.material_index=rng.choices([0,1,2,3],[.21,.33,.31,.15])[0]
                offset=rng.uniform(-1,1)
                amp=rng.uniform(.002,.010)
                floor=rng.uniform(.75,1.21)
                phase=rng.uniform(0,6.28)
                length=rng.uniform(-.028,.042)
                for j,(x,y,z,r,d) in enumerate(guide):
                    t=j/(len(guide)-1)
                    x+=offset*r+.9*amp*sin(21*t+phase)
                    y+=offset*r*.77*sin(11*t+phase)-length*t*t
                    z+=floor*d+amp*(.7+sin(16*t+phase))+.005
                    sp.points[j].co=(x,-z,y,1)
                    sp.points[j].radius=(.82+.38*sin(phase))*(1-t**3)+.04

add_fibers()

s.camera.name='Signet detail'
bpy.ops.object.camera_add(location=(0,-8.9,3.0))
s.camera=bpy.context.object
s.camera.name='Seated pose'
s.camera.data.lens=54
def aim(o):o.rotation_euler=(Vector((0,-.68,1.23))-o.location).to_track_quat('-Z','Y').to_euler()
aim(s.camera)
for pos,e,col in [((-1.55,-1.94,2.32),52,(1,.68,.45)),((1.1,.28,2.58),90,(.22,.42,.76)),((.63,-2.21,1.45),13,(.86,.77,.83)),((-1.82,.34,2.66),49,(1,.21,.066)),((-1.78,-2.28,.86),4,(.76,.63,.52))]:
 bpy.ops.object.light_add(type='AREA',location=pos)
 l=bpy.context.object;l.data.energy=e;l.data.size=.78;l.data.color=col;aim(l)
wide=s.camera
bpy.ops.object.camera_add(location=(-.45,-4.04,1.91))
s.camera=bpy.context.object
s.camera.name='Face and beard'
s.camera.data.lens=36.5
s.camera.rotation_euler=(Vector((0,-.725,1.718))-s.camera.location).to_track_quat('-Z','Y').to_euler()

# Local skin tones and grooves from the same reference coordinates as the engine.
from math import cos,exp
for suffix in ['L','R']:
    ob=bpy.data.objects["Hand"+suffix]
    me=ob.data
    attr=me.color_attributes.new(name='SkinTone',domain='POINT',type='FLOAT_COLOR')
    for loop in me.loops:
        uv=me.uv_layers[0].data[loop.index].uv
        y=1-uv.y
        spacing=.091+.025*max(0,min(1,(y-.438)*3.54))
        digit=min(3,max(0,int((uv.x-.394)/spacing+2)))
        ridge=.5-.5*cos(6.283185*(uv.x-.394)/spacing)
        span=[.419,.454,.409,.328][digit]
        t=(y-.438)/span+.043*(1-ridge)
        groove=exp(-((t-.52)*33)**2)+.85*exp(-((t-.78)*39)**2)
        joint=exp(-((y-.432)*20)**2)*ridge
        # Small irregular tributaries across the dorsal skin and darkened
        # transverse folds. Keep them registered in the animated rest UV.
        x=uv.x
        vein=0
        for start,slope in ((.292,-.29),(.424,.39),(.553,.13)):
            axis=start+(y-.28)*slope+.009*sin(42*y+start*17)+.004*sin(73*y)
            vein+=exp(-((x-axis)/.010)**2-((y-.322)/.137)**4)
        light=.76+.24*ridge+.32*joint-.38*groove-.092*vein
        attr.data[loop.vertex_index].color=(light*.198+.035*joint-.016*vein,light*.102+.007*vein,light*.074+.010*vein,1)

s.view_settings.look='AgX - Medium High Contrast'
for m in bpy.data.materials:
    color=m.diffuse_color[:]
    metal=m.metallic
    rough=m.roughness
    m.use_nodes=True
    nd=m.node_tree.nodes
    link=m.node_tree.links.new
    shader=nd.get("Principled BSDF")
    if shader is None: continue
    shader.inputs['Metallic'].default_value=metal
    shader.inputs['Roughness'].default_value=rough
    shader.inputs['Base Color'].default_value=color
    if m.name=='Filament':
        # The same stable pigment per strip as the runtime shader.
        uv=nd.new('ShaderNodeUVMap')
        uv.uv_map="Complexion"
        axis=nd.new('ShaderNodeSeparateXYZ')
        link(uv.outputs[0],axis.inputs[0])
        ramp=nd.new('ShaderNodeValToRGB')
        ramp.color_ramp.elements[0].color=(.029,.021,.017,1)
        ramp.color_ramp.elements[1].color=(.324,.295,.259,1)
        link(axis.outputs[0],ramp.inputs[0])
        link(ramp.outputs[0],shader.inputs["Base Color"])
        shader.inputs['Roughness'].default_value=.82
    silk=m.name in ('Madder','Midnight','Oxblood','Aubergine','Burnished')
    img=next((n for n in nd if n.type=='TEX_IMAGE'),None)
    if img and m.name in ('Madder','Oxblood'):
        depth=nd.new('ShaderNodeHueSaturation')
        depth.inputs['Value'].default_value=.79
        depth.inputs['Saturation'].default_value=1.03
        link(img.outputs['Color'],depth.inputs['Color'])
        link(depth.outputs[0],shader.inputs['Base Color'])
        shade=nd.new("ShaderNodeRGBToBW")
        link(img.outputs['Color'],shade.inputs[0])
        thread=nd.new('ShaderNodeValToRGB')
        thread.color_ramp.elements[0].position=.026
        thread.color_ramp.elements[1].position=.22
        thread.color_ramp.elements[1].color=(.73,.73,.73,1.)
        link(shade.outputs[0],thread.inputs[0])
        link(thread.outputs[0],shader.inputs["Metallic"])
        bump=nd.new("ShaderNodeBump")
        bump.inputs["Strength"].default_value=.56
        bump.inputs["Distance"].default_value=.005
        link(shade.outputs[0],bump.inputs["Height"])
        link(bump.outputs[0],shader.inputs["Normal"])
        shader.inputs['Roughness'].default_value=.45
        shader.inputs['Sheen Weight'].default_value=.053
        continue
    if img:
        color_node=nd.new('ShaderNodeHueSaturation')
        color_node.inputs['Saturation'].default_value=.78 if not silk else .65
        color_node.inputs['Value'].default_value=.63 if m.name=='Weathered' else .84 if silk else .48
        link(img.outputs['Color'],color_node.inputs['Color'])
        link(color_node.outputs['Color'],shader.inputs['Base Color'])
        bump=nd.new("ShaderNodeBump")
        bump.inputs["Strength"].default_value=.32
        bump.inputs["Distance"].default_value=.0065 if silk else .0019
        link(img.outputs['Color'],bump.inputs['Height'])
        link(bump.outputs[0],shader.inputs["Normal"])
        shader.inputs['Roughness'].default_value=.56 if not silk else .84
        if silk: shader.inputs['Sheen Weight'].default_value=.031
        if m.name=='Weathered':
            shader.inputs['Subsurface Weight'].default_value=.085
            shader.inputs['Subsurface Scale'].default_value=.011
            shader.inputs['Roughness'].default_value=.52
        continue
    if m.name in ('Iris','Sclera','Pupil'):
        shader.inputs['Coat Weight'].default_value=.34
        shader.inputs['Coat Roughness'].default_value=.14
        shader.inputs['Roughness'].default_value=.36
    if m.name=='Catchlight':
        shader.inputs['Emission Color'].default_value=(1,.80,.54,1)
        shader.inputs['Emission Strength'].default_value=1.0
    if m.name.startswith('Garnet'):
        shader.inputs['Coat Weight'].default_value=.38
        shader.inputs['Roughness'].default_value=.30
    if m.name in ('Weathered','Umber','Vermilion') or silk:
        tex=nd.new('ShaderNodeTexCoord')
        noise=nd.new('ShaderNodeTexNoise')
        noise.inputs['Scale'].default_value=106 if silk else 163
        noise.inputs['Detail'].default_value=3
        link(tex.outputs['Object'],noise.inputs['Vector'])
        bump=nd.new('ShaderNodeBump')
        bump.inputs['Strength'].default_value=.28 if silk else .16
        bump.inputs['Distance'].default_value=.002
        link(noise.outputs['Fac'],bump.inputs['Height'])
        link(bump.outputs['Normal'],shader.inputs['Normal'])
        if silk:
            shader.inputs['Sheen Weight'].default_value=.026
        else:
            shader.inputs['Roughness'].default_value=.56
    if m.name=='Umber':
        vt=nd.new("ShaderNodeVertexColor")
        vt.layer_name="SkinTone"
        ink=nd.new("ShaderNodeMixRGB")
        ink.blend_type='MULTIPLY'
        ink.inputs[0].default_value=.34
        link(vt.outputs['Color'],ink.inputs[1])
        link(noise.outputs['Fac'],ink.inputs[2])
        link(ink.outputs['Color'],shader.inputs['Base Color'])
        shader.inputs['Roughness'].default_value=.51
        # Finger creases converge across each joint, with irregular worn skin.
        mapping=nd.new('ShaderNodeVectorMath')
        mapping.operation='MULTIPLY'
        mapping.inputs[1].default_value=(10.,77.,5.)
        link(tex.outputs['UV'],mapping.inputs[0])
        fold=nd.new("ShaderNodeTexNoise")
        fold.inputs["Detail"].default_value=3.
        fold.inputs["Scale"].default_value=3.
        link(mapping.outputs[0],fold.inputs[0])
        relief=nd.new("ShaderNodeMixRGB")
        relief.inputs[0].default_value=.60
        link(noise.outputs[0],relief.inputs[1])
        link(fold.outputs[0],relief.inputs[2])
        link(relief.outputs[0],bump.inputs['Height'])
        bump.inputs['Strength'].default_value=.38
        bump.inputs['Distance'].default_value=.0031
        stain=nd.new("ShaderNodeTexNoise")
        stain.inputs['Scale'].default_value=48
        stain.inputs['Detail'].default_value=3.
        link(tex.outputs['Object'],stain.inputs[0])
        patina=nd.new("ShaderNodeValToRGB")
        patina.color_ramp.elements[0].position=.22
        patina.color_ramp.elements[0].color=(.24,.12,.09,1)
        patina.color_ramp.elements[1].position=.63
        patina.color_ramp.elements[1].color=(1.,.98,.89,1)
        link(stain.outputs[0],patina.inputs[0])
        link(patina.outputs[0],ink.inputs[2])
        ink.inputs[0].default_value=.62
        shader.inputs['Subsurface Weight'].default_value=.048
        shader.inputs['Subsurface Scale'].default_value=.013
        shader.inputs["Roughness"].default_value=.58

    if m.name.startswith('PatinatedBrass'):
        shader.inputs['Roughness'].default_value=.27
        shader.inputs['Metallic'].default_value=.81
    if m.name.startswith('Horn'):
        shader.inputs['Roughness'].default_value=.51
        shader.inputs['Base Color'].default_value=(.223,.136,.108,1)
        shader.inputs['Coat Weight'].default_value=.094
    if m.name=='Burnished' or m.name=='OldGold':
        shader.inputs['Base Color'].default_value=(.12,.033,.008,1)
        shader.inputs['Metallic'].default_value=.36
        shader.inputs['Roughness'].default_value=.52

# Optional studio surface. The GLB was exported before this geometry was added.
desk=bpy.data.collections.new("Studio | removable leather support")
s.collection.children.link(desk)
def move_to_desk(ob):
    for collection in list(ob.users_collection):
        collection.objects.unlink(ob)
    desk.objects.link(ob)
def leather():
    m=bpy.data.materials.new("Chestnut | worn leather")
    m.diffuse_color=(.04,.011,.009,1)
    m.use_nodes=True
    nd=m.node_tree.nodes
    link=m.node_tree.links.new
    shader=nd.get("Principled BSDF")
    tex=nd.new("ShaderNodeTexCoord")
    def field(scale):
        grain=nd.new("ShaderNodeTexNoise")
        grain.inputs["Scale"].default_value=scale
        grain.inputs["Roughness"].default_value=.66
        grain.inputs["Detail"].default_value=5
        link(tex.outputs["Object"],grain.inputs["Vector"])
        return grain.outputs["Fac"]
    shade=nd.new("ShaderNodeValToRGB")
    for i,(t,color) in enumerate([(.32,(.004,.0011,.0013,1)),(.72,(.077,.016,.009,1))]):
        stop=shade.color_ramp.elements[i]
        stop.position=t
        stop.color=color
    link(field(8),shade.inputs[0])
    link(shade.outputs[0],shader.inputs["Base Color"])
    link(field(72),shader.inputs["Roughness"])
    bump=nd.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value=.66
    bump.inputs["Distance"].default_value=.0045
    link(field(129),bump.inputs["Height"])
    link(bump.outputs[0],shader.inputs["Normal"])
    return m
bpy.ops.mesh.primitive_cube_add(location=(0,-2.44,-.047))
board=bpy.context.object
board.name="Hand support | leather"
board.scale=(3.17,1.46,.1012)
bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
board.data.materials.append(leather())
bevel=board.modifiers.new("Rounded edge","BEVEL")
bevel.width=.043
bevel.segments=4
move_to_desk(board)
gilt=bpy.data.materials.new('Worn leaf')
gilt.metallic=.82
gilt.diffuse_color=(.28,.114,.025,1)
gilt.roughness=.40
for index,(r,w) in enumerate([(1.496,.0028),(1.524,.004),(1.562,.0018)]):
    bpy.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=w,location=(0,-2.81,.054),major_segments=224,minor_segments=6)
    line=bpy.context.object
    line.name="Gold stamp %02d"%index
    line.data.materials.append(gilt)
    move_to_desk(line)

for m in bpy.data.materials:
    if not m.use_nodes:continue
    nodes=m.node_tree.nodes
    levels={}
    def track(node,i):
        if levels.get(node,-1)>=i:return
        levels[node]=i
        for field in node.inputs:
            for link in field.links:track(link.from_node,i+1)
    track(next(n for n in nodes if n.type=='OUTPUT_MATERIAL'),0)
    for i in set(levels.values()):
        row=[k for k in nodes if levels.get(k)==i]
        for j,k in enumerate(row):
            k.location=(500-i*340,400-j*420)
for a in bpy.context.screen.areas:
    if a.type=='VIEW_3D':
        a.spaces.active.region_3d.view_camera_zoom=4

# Save a portable scene with three named cameras and no dependency on a local path.
s.camera=bpy.data.objects['Face and beard']
s.render.resolution_x=1600
s.render.resolution_y=1000
s.render.filepath='//preview/'
for area in bpy.context.screen.areas:
 if area.type=='VIEW_3D':
    v=area.spaces.active
    v.overlay.show_overlays=False
    v.region_3d.view_perspective='CAMERA'
    v.shading.color_type='TEXTURE'
bpy.ops.object.select_all(action='DESELECT')
bpy.context.view_layer.objects.active=rig
rig.select_set(True)
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath("Wizard33_Animated.blend"),compress=True)
