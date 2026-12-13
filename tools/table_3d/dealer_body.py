"""Original Misdeal seated upper body. Blender 4.3.2, factory empty scene.
blender -b --factory-startup -t 2 --python-exit-code 1 -P tools/table_3d/dealer_body.py -- /tmp/body.glb
Coordinates below are the table prototype's local axes, before WIZARD_SCALE.
"""
import sys
from math import sin, cos, tau
import bpy
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
def xyz(p):
    x,y,z = p
    return Vector((x,-z,y))

def material(name,rgb,metal=0):
    m=bpy.data.materials.new(name)
    m.diffuse_color=(*rgb,1)
    m.metallic=metal
    m.roughness=.84-.48*metal
    return m

velvet=material('Aubergine',(.018,.010,.018))
wine=material('Madder',(.075,.006,.011))
edge=material('OldGold',(.48,.23,.074),.72)
skin=material('Umber',(.18,.082,.043))
bpy.ops.object.armature_add(enter_editmode=True)
rig=bpy.context.object
rig.name='DealerBody'
bones=rig.data.edit_bones
bones.remove(bones[0])
def joint(name,point,parent=None):
    b=bones.new(name)
    b.head=xyz(point)
    b.tail=b.head+Vector((0,0,.18))
    if parent:
        b.parent=bones[parent]

joint('Chest',(0,.35,0))
for side,s in [(-1,'L'),(1,'R')]:
    joint('Shoulder'+s,(side*.69,1.39,0),'Chest')
    joint('Elbow'+s,(side*1.33,.56,.48),'Shoulder'+s)
    joint('Wrist'+s,(side*1.70,.435,1.45),'Elbow'+s)
bpy.ops.object.mode_set(mode='OBJECT')

def bind(obj,weights):
    obj.parent=rig
    obj.modifiers.new('Weighted','ARMATURE').object=rig
    for poly in obj.data.polygons:
        poly.use_smooth=True
    for v in obj.data.vertices:
        for name,w in weights(v).items():
            if w>0:
                g=obj.vertex_groups.get(name) or obj.vertex_groups.new(name=name)
                g.add([v.index],w,'REPLACE')

def garment(name,points,count,weights,style):
    mesh=bpy.data.meshes.new(name)
    faces=[]
    for i in range(len(points)//count-1):
        for j in range(count):
            k=i*count+j
            l=i*count+(j+1)%count
            faces.append((k,l,l+count,k+count))
    mesh.from_pydata(points,[],faces)
    mesh.update()
    obj=bpy.data.objects.new(name,mesh)
    scene.collection.objects.link(obj)
    for m in [velvet,wine,edge]:
        m.use_backface_culling=False
        mesh.materials.append(m)
    uv=mesh.uv_layers.new()
    for f in mesh.polygons:
        row,col=divmod(f.index,count)
        f.material_index=style(row,col)
        for loop,(x,y) in zip(f.loop_indices,[(0,0),(1,0),(1,1),(0,1)]):
            uv.data[loop].uv=((col+x)/count,(row+y)/(len(points)//count-1))
    bind(obj,lambda v:weights[v.index//count])
    # Smooth the drape before export, keeping normalized joint weights.
    smooth=obj.modifiers.new('Cloth','SUBSURF')
    smooth.levels=1
    smooth.render_levels=1
    bpy.context.view_layer.objects.active=obj
    bpy.ops.object.modifier_move_up(modifier=smooth.name)
    bpy.ops.object.modifier_apply(modifier=smooth.name)

n=64
pts=[]
rows=[(-.12,1.08,.52),(.36,1.0,.54),(.71,.92,.53),(.96,.91,.51),
      (1.23,.98,.49),(1.42,.93,.43),(1.51,.77,.38),(1.63,.48,.30)]
for i,(y,w,d) in enumerate(rows):
    for j in range(n):
        a=tau*j/n
        fold=1+.065*cos(12*a+.42*i)+.03*sin(21*a-.3*i)
        pts.append(xyz((w*sin(a)*fold,y-.10*cos(a)**4,d*cos(a)*fold)))
garment('Mantle',pts,n,[{'Chest':1}]*len(rows),
        lambda i,j: 1 if min(j,63-j) in (5,) else 0)

def make_hand(side,s):
    # Union palm, thenar pad and curved digits before smoothing and reduction.
    parts=[]
    def pad(x,y,z,rx,ry,rz,tilt=0):
        bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=10,location=xyz((side*x,y,z)))
        p=bpy.context.object
        p.scale=(rx,rz,ry)
        p.rotation_euler.x=tilt
        parts.append(p)
    pad(1.715,.434,1.486,.141,.097,.208)
    pad(1.724,.404,1.645,.189,.106,.18)
    pad(1.613,.393,1.634,.106,.093,.149)
    pad(1.515,.365,1.753,.064,.064,.125,.24)
    pad(1.566,.39,1.675,.074,.07,.134)
    for i,length in enumerate([.297,.326,.30,.233]):
        x=1.724+(i-1.5)*.091
        outer=x+(i-1.5)*.017
        r=.047 if i<3 else .041
        pad(x,.40,1.732,r*1.13,.072,.104)
        pad(x,.384,1.738+length*.28,r,.054,length*.38,.20)
        pad(outer,.352,1.738+length*.72,r*.92,.047,length*.32,.32)
    bpy.ops.object.select_all(action='DESELECT')
    for p in parts:
        p.select_set(True)
    hand=parts[0]
    bpy.context.view_layer.objects.active=hand
    bpy.ops.object.join()
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    hand.name='Hand'+s
    hand.data.remesh_voxel_size=.012
    bpy.ops.object.voxel_remesh()
    smooth=hand.modifiers.new('Tendons','SMOOTH')
    smooth.factor=.75
    smooth.iterations=5
    bpy.ops.object.modifier_apply(modifier=smooth.name)
    dec=hand.modifiers.new('Reduce','DECIMATE')
    dec.ratio=.13
    bpy.ops.object.modifier_apply(modifier=dec.name)
    hand.data.materials.append(skin)
    bind(hand,lambda v:{'Wrist'+s:1})
    bpy.ops.mesh.primitive_torus_add(major_segments=24,minor_segments=8,major_radius=.056,
        minor_radius=.012,location=xyz((side*1.77,.387,1.81)))
    ring=bpy.context.object
    ring.rotation_euler.x=1.36
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    ring.data.materials.append(edge)
    bind(ring,lambda v:{'Wrist'+s:1})

for side,s in [(-1,'L'),(1,'R')]:
    stations=[(.38,1.36,-.10,.18),(.54,1.36,-.05,.32),(.72,1.32,.0,.385),
              (.85,1.26,.055,.40),(.98,1.15,.12,.39),(1.09,1.02,.18,.36),
              (1.18,.88,.24,.39),(1.26,.731,.33,.32),(1.34,.615,.49,.35),
              (1.42,.56,.64,.295),(1.49,.55,.75,.332),(1.55,.53,.84,.29),
              (1.595,.52,.94,.31),(1.63,.51,1.05,.26),(1.66,.49,1.12,.29),
              (1.68,.47,1.21,.25),(1.69,.46,1.245,.255),(1.70,.45,1.36,.214),
              (1.71,.44,1.38,.214),(1.71,.44,1.45,.202),(1.71,.44,1.45,.14),
              (1.71,.44,1.34,.135)]
    centers=[xyz((side*x,y,z)) for x,y,z,r in stations]
    pts=[]
    weights=[]
    for i,p in enumerate(centers):
        tangent=(centers[min(i+1,19)]-centers[min(18,max(i-1,0))]).normalized()
        u=Vector((0,0,1)).cross(tangent).normalized()
        v=tangent.cross(u)
        elbow=max(0,min(1,(i-5)/6))
        wrist=max(0,min(1,(i-14)/5))
        chest=max(0,1-i/4)
        weights.append({'Chest':chest,'Shoulder'+s:1-chest-elbow,'Elbow'+s:elbow-wrist,'Wrist'+s:wrist})
        for j in range(n):
            a=tau*j/n
            fold=(.095*sin(6*a+i*.39)+.054*cos(11*a-i*.52)+.045*cos(3*a+i))
            r=stations[i][-1]*(1+fold)
            # Ease the lower cuff over the raised book cover.
            if i >= 12 and sin(a) < 0:
                r *= 1-min(.25,(i-11)*.06)
            pts.append(p+r*(cos(a)*u+.86*sin(a)*v))
    garment('Sleeve'+s,pts,n,weights,lambda i,j:2 if i in (15,17) else 1 if i>=14 or j == 15 else 0)
    make_hand(side,s)

bpy.ops.export_scene.gltf(filepath=sys.argv[-1],export_format='GLB',export_skins=True,export_animations=False)
