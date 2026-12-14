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
skin=material('Umber',(.125,.056,.033))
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
joint('Head',(0,1.58,.21),'Chest')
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
        outer=x+(i-1.5)*.025
        r=.045 if i<3 else .038
        pad(x,.40,1.732,r*1.19,.078-.004*i,.10)
        pad(x,.467-i*.004,1.64,r*.42,.036,.128,-.16)
        pad(outer,.374,1.738+length*.52,r*1.04,.054,.056)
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

# Crown, facing and shoulder fall. The face opening is offset toward
# the player. The lower skirt stays with the mantle as the head turns.
from math import exp

def surface(name, points, n, mats, stripe, weights, portrait=False):
    faces=[]
    for row in range(len(points)//n-1):
        for j in range(n):
            p=row*n+j
            q=row*n+(j+1)%n
            faces.append((p,q,q+n,p+n))
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(points,[],faces)
    mesh.update()
    obj=bpy.data.objects.new(name,mesh)
    scene.collection.objects.link(obj)
    for m in mats:
        m.use_backface_culling=False
        mesh.materials.append(m)
    uv=mesh.uv_layers.new()
    for f in mesh.polygons:
        i,j=divmod(f.index,n)
        f.material_index=stripe(i,j)
        for k,l in enumerate(f.loop_indices):
            v=points[mesh.loops[l].vertex_index]
            if portrait:
                uv.data[l].uv=(.5+v.x/.755,1-(2.20-v.z)/(1.26+.08*min(1,max(0,(1.65-v.z)/.60))))
            else:
                uv.data[l].uv=((j+int(k in (1,2)))/n,(i+int(k>=2))/(len(points)//n-1))
    def skinning(v):
        w=weights[v.index]
        return {'Head':w,'Chest':1-w}
    bind(obj,skinning)

# One continuous skull, jaw and beard surface. Profile sections include
# the chin break, mouth, alar wings, orbital recesses and cheek planes.
profile=[
    (2.46,.01,.33,.03),(2.42,.19,.33,.16),(2.34,.272,.341,.233),
    (2.24,.309,.35,.266),(2.16,.312,.36,.26),(2.125,.306,.37,.248),
    (2.079,.297,.38,.232),(2.038,.289,.39,.238),(2.00,.282,.404,.238),
    (1.965,.271,.414,.229),(1.93,.264,.43,.217),(1.90,.255,.45,.205),
    (1.864,.259,.46,.232),(1.835,.266,.47,.219),(1.809,.27,.472,.215),
    (1.781,.271,.48,.22),(1.749,.278,.49,.21),(1.69,.289,.52,.226),
    (1.60,.28,.565,.204),(1.51,.265,.621,.178),(1.405,.236,.671,.142),
    (1.284,.204,.709,.126),(1.167,.169,.752,.094),(1.065,.122,.78,.061),
    (.963,.060,.802,.033),(.900,.003,.814,.003)]
points=[]
n=96
for y,w,c,d in profile:
    for j in range(n):
        a=tau*j/n
        x=w*sin(a)
        z=c+d*cos(a)
        def relief(cx,cy,rx,ry):
            return exp(-((abs(x)-cx)/rx)**2-((y-cy)/ry)**2)
        height=(.136*relief(0,2.019,.049,.123)+.099*relief(0,1.968,.060,.042)
                +.056*relief(.062,1.96,.033,.029)-.028*relief(.049,1.929,.023,.018)
                -.061*relief(.132,2.079,.082,.035)+.061*relief(.122,2.144,.095,.032)
                +.061*relief(.177,2.004,.059,.059)+.039*relief(.071,1.867,.056,.046)
                -.023*relief(.026,1.811,.12,.012))
        hair=min(1,max(0,(1.82-y)*6))
        z+=max(0,cos(a))**2*height+hair*w*.126*sin(15*a+5*y+sin(a*4))
        x+=hair*.019*sin(11*y)
        # Vary the hem of the beard without detaching separate strands.
        fall=hair*min(1,w/.085)*min(1,max(0,(1.5-y)/.38))
        delta=.061*fall*(sin(a*9+.65)+.42*cos(a*19))
        points.append(xyz((x+fall*.008*sin(a*13),y+delta,z)))
surface('Visage',points,n,[skin],lambda i,j:0,[1]*len(points),True)

hood=material('Midnight',(.011,.009,.017))
lining=material('Shadow',(.001,.0004,.0007))
binding=material('Oxblood',(.038,.004,.006))
# z, width, axis, upper radius, lower drop
rings=[(-.57,.02,2.1,.03,.03),(-.47,.395,2.11,.54,.65),
       (-.21,.55,2.10,.64,.76),(.08,.594,2.04,.65,.90),
       (.32,.62,2.02,.553,.92),(.52,.55,1.995,.49,.92),
       (.69,.47,1.98,.40,.84),(.79,.396,1.97,.323,.79),
       (.82,.382,1.97,.303,.78),(.818,.364,1.97,.286,.755),
       (.78,.357,1.97,.275,.73),(.65,.365,1.97,.269,.66),
       (.40,.366,1.97,.279,.54),(.19,.305,1.97,.31,.49),
       (.125,.015,1.97,.01,.01)]
points,weights=[],[]
for i,(z,w,y,top,low) in enumerate(rings):
    for j in range(n):
        a=tau*j/n
        t=cos(a)
        fall=max(0,-t)
        flare=fall**1.35 if 1<i<8 else 0
        ripple=(.066*sin(8*a+i*.28)+.027*sin(15*a-.28*i))*min(1,w*3)*(1 if i<7 else .32)
        h=y+t*(top if t>=0 else low)+.104*max(0,t)**16-.034*max(0,t)**3
        x=sin(a)*w*(1+ripple+.76*flare)
        forward=z+.153*max(0,t)**4*min(1,i/7)-.23*fall**3
        points.append(xyz((x,h+abs(t)*ripple*.42,forward)))
        weights.append(min(1,max(0,(h-1.21)/.63)))
# Raised piping on both sides of the oxblood facing. Interpolate the
# original skin weights so the binding follows the jaw during turns.
rows=[(i,0.) for i in range(7)]+[(6,.57),(6,.68),(7,0.),(7,.70),(8,0.)]+[(i,0.) for i in range(9,len(rings))]
rim=[]
blend=[]
for row,(i,t) in enumerate(rows):
    for j in range(n):
        a=i*n+j
        b=min(i+1,len(rings)-1)*n+j
        v=points[a].lerp(points[b],t)
        if row in (7,8,10,11):
            v.y-=.012
            v.x*=1.012
        rim.append(v)
        blend.append(weights[a]*(1-t)+weights[b]*t)
# Close the back of the opening with a pleated dark lining behind the cheeks.
# The last existing row is already a near-point. Return to the jaw at depth.
for width,depth in [(.28,.46),(.39,.52),(.405,.586),(.27,.575),(.018,.536)]:
    for j in range(n):
        a=tau*j/n
        h=1.91+cos(a)*(.39 if cos(a)>0 else .62)
        rim.append(xyz((width*sin(a),h,depth-.14*max(0,-cos(a)))))
        blend.append(min(1,max(0,(h-1.21)/.63)))
braid=material('Burnished',(.194,.087,.027),.46)
surface('Cowl',rim,n,[hood,binding,lining,braid],lambda i,j:3 if i in (7,10) else 2 if i>=12 else 1 if i>=8 or (i==6 and j%8==0) else 0,blend)

# Bias-cut shoulder cape set into the hood, with alternating deep folds.
points,weights=[],[]
for row in range(14):
    t=row/12 if row<12 else (.935 if row==12 else 1.)
    for j in range(n):
        a=tau*j/n
        fold=.067*sin(10*a+1.45*t)+.029*cos(16*a-2*t)
        x=sin(a)*(.389+.875*t)*(1+fold)
        front=max(0,cos(a))
        h=1.84+.06*t-.49*t*t-.52*t*front**6+fold*t+.094*sin(3.14*t)
        z=cos(a)*(.372+.26*t)+.187*front**4+fold*.7
        points.append(xyz((x,h,z)))
        weights.append(.58*(1-t)**2)
surface('Mantlet',points,n,[velvet,binding,braid],lambda i,j:2 if i==11 else int(i in (10,12)),weights)

bpy.ops.export_scene.gltf(filepath=sys.argv[-1],export_format='GLB',export_skins=True,export_animations=False)
