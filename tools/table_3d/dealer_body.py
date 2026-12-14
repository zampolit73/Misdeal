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

velvet=material('Aubergine',(.009,.008,.011))
wine=material('Madder',(.035,.003,.007))
edge=material('OldGold',(.18,.046,.017),.64)
skin=material('Umber',(.107,.049,.034))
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
joint('Beard',(0,1.76,.72),'Head')
for s in ['L','R']:
    joint('Blink'+s,(0,2.044,.73),'Head')
    joint('Iris'+s,(0,2.044,.73),'Blink'+s)
    joint('Lid'+s,(0,2.044,.73),'Head')
    joint('Brow'+s,(0,2.044,.73),'Head')
def hand_form(x,h,z):
    # Widen the metacarpal arch gradually from the fixed cuff. Brace each
    # finger on its pad, raising the proximal joint off the playing surface.
    arch=max(0,min(1,(z-1.46)/.265))
    arch=arch*arch*(3-2*arch)
    spread=(abs(x)-1.724)*.148+.063
    return ((abs(x)+spread*arch)*(1 if x>0 else -1),
            h+arch*.31*(h-.300),z+max(0,z-1.46)*.056)

for side,s in [(-1,'L'),(1,'R')]:
    joint('Shoulder'+s,(side*.69,1.39,0),'Chest')
    joint('Elbow'+s,(side*1.33,.56,.48),'Shoulder'+s)
    joint('Wrist'+s,(side*1.70,.435,1.45),'Elbow'+s)
    for i in range(4):
        joint('Digit'+s+str(i),hand_form(side*(1.724+(i-1.5)*.091),.412,1.742),'Wrist'+s)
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
    if name.startswith('Sleeve'):
        # Sample the cubic B-spline limit at existing rings. The fixed camera
        # needs the rolled silhouette but not four triangles per input triangle.
        rows=len(points)//count
        def smoothed(row,col):
            def ring(i):
                start=i*count
                return (points[start+(col-1)%count]+4*points[start+col]+points[start+(col+1)%count])/6
            if row==0 or row==rows-1:
                return ring(row)
            return (ring(row-1)+4*ring(row)+ring(row+1))/6
        for vertex in mesh.vertices:
            vertex.co=smoothed(*divmod(vertex.index,count))
        mesh.update()
        return
    # Smooth the drape before export, keeping normalized joint weights.
    smooth=obj.modifiers.new('Cloth','SUBSURF')
    smooth.levels=1
    smooth.render_levels=1
    bpy.context.view_layer.objects.active=obj
    bpy.ops.object.modifier_move_up(modifier=smooth.name)
    bpy.ops.object.modifier_apply(modifier=smooth.name)

n=64
pts=[]
rows=[(-.12,1.08,.52),(.36,1.41,.54),(.71,1.22,.53),(.96,1.08,.51),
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
    pad(1.48,.384,1.76,.071,.074,.148,.26)
    pad(1.456,.353,1.848,.056,.052,.086,.34)
    pad(1.555,.406,1.675,.077,.081,.151)
    # Continuous digit sections. Raised proximal joints, flexion valleys,
    # flattened nail bed and a rounded pad at the leather contact point.
    lengths=[.419,.454,.409,.328]
    def shaft(i,t):
        x=1.724+(i-1.5)*(.091+.025*min(1,max(0,t*1.48)))
        return x,1.738+lengths[i]*t
    for i,length in enumerate(lengths):
        x=1.724+(i-1.5)*.091
        pad(x,.439,1.717,.058,.103-.004*i,.094)
        pad(x,.49-i*.004,1.632,.023,.032,.141,-.19)
        sections=[(-.16,.428,.035,.041),(.0,.447,.052,.074),
          (.16,.446,.049,.061),(.32,.425,.046,.054),(.402,.42,.045,.051),
          (.46,.417,.05,.058),(.512,.412,.048,.052),(.55,.404,.043,.046),
          (.68,.384,.042,.044),(.726,.376,.044,.047),(.77,.37,.043,.045),
          (.83,.358,.041,.044),(.91,.348,.040,.048),(.976,.341,.038,.041),
          (1.016,.34,.031,.037),(1.044,.34,.02,.026),(1.057,.34,.005,.009)]
        contour=[]
        for t,h,w,d in sections:
            x,z=shaft(i,t)
            h+=(.014-.005*i)*max(0,1-abs(t-.46)*2.1)
            for k in range(16):
                a=tau*k/16
                contour.append(xyz((side*(x+w*cos(a)*(.89 if i==3 else 1)),h+d*sin(a),z)))
        last=len(contour)-16
        polygons=[(j+k,j+(k+1)%16,j+16+(k+1)%16,j+16+k) for j in range(0,last,16) for k in range(16)]
        polygons.extend([tuple(reversed(range(16))),tuple(range(last,last+16))])
        m=bpy.data.meshes.new("Digit form")
        m.from_pydata(contour,[],polygons)
        if side<0: m.flip_normals()
        o=bpy.data.objects.new("Digit form",m)
        scene.collection.objects.link(o)
        parts.append(o)
    bpy.ops.object.select_all(action='DESELECT')
    for p in parts:
        p.select_set(True)
    hand=parts[0]
    bpy.context.view_layer.objects.active=hand
    bpy.ops.object.join()
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    hand.name='Hand'+s
    hand.data.remesh_voxel_size=.009
    bpy.ops.object.voxel_remesh()
    smooth=hand.modifiers.new('Tendons','SMOOTH')
    smooth.factor=.75
    smooth.iterations=4
    bpy.ops.object.modifier_apply(modifier=smooth.name)
    dec=hand.modifiers.new('Reduce','DECIMATE')
    dec.ratio=.135
    bpy.ops.object.modifier_apply(modifier=dec.name)
    hand.data.materials.append(skin)
    # Bind-space coordinates for warm knuckles and flexion creases.
    # The remesh may keep a UV map from the original palm sphere. Godot
    # samples TEXCOORD_0, so export only the authored rest coordinates.
    while hand.data.uv_layers:
        hand.data.uv_layers.remove(hand.data.uv_layers[0])
    uv=hand.data.uv_layers.new(name='HandRest')
    for loop in hand.data.loops:
        point=hand.data.vertices[loop.vertex_index].co
        uv.data[loop.index].uv=(abs(point.x)-1.33,1.0-(-point.y-1.30))
    def finger_weights(v):
        x,z=abs(v.co.x),-v.co.y
        spacing=.091+.025*min(1,max(0,(z-1.738)*3.54))
        i=min(3,max(0,round((x-1.724)/spacing+1.5)))
        t=min(1,max(0,(z-1.721)/.08)) if x>1.508 else 0
        return {'Digit'+s+str(i):t,'Wrist'+s:1-t}
    bind(hand,finger_weights)
    # Separate hard surfaces follow each articulated digit.
    parts=[]
    brass=material('PatinatedBrass'+s,(.34,.166,.048),.78)
    gem=material('Garnet'+s,(.38,.008,.011),.46)
    nail=material('Horn'+s,(.144,.078,.059))
    def mount(i,mat):
        piece=bpy.context.object
        piece.data.materials.append(mat)
        piece.vertex_groups.new(name='Digit'+s+str(i)).add([v.index for v in piece.data.vertices],1.,'REPLACE')
        parts.append(piece)
    # Fit the plates directly onto the smoothed remesh. Sink the perimeter
    # slightly so each free edge meets its pad even during a tap.
    from mathutils.bvhtree import BVHTree
    shell=BVHTree.FromPolygons([v.co for v in hand.data.vertices],
                               [tuple(f.vertices) for f in hand.data.polygons])
    def nail_plate(x,z,width,length,tilt,digit):
        normal=Vector((tilt,-.28,1.)).normalized()
        cross=Vector((1,0,-tilt)).normalized()
        along=cross.cross(normal)
        center=xyz((x,.384,z))
        plate=[]
        for row,taper in enumerate((.36,.78,.94,1.,1.,.99,.96,.92,.73)):
            t=(row-4)/4
            for j in range(9):
                f=(j-4)/4
                origin=center+normal*.16+cross*(f*width*taper)+along*(t*length)
                point,_,_,_=shell.ray_cast(origin,-normal,.32)
                if point is None:
                    raise RuntimeError(('Nail outside pad',digit,row,j))
                crown=.0054*(1-f*f)*(1-t*t)-.0008
                plate.append(point+normal*crown)
        m=bpy.data.meshes.new("Nail bed")
        m.from_pydata(plate,[],[(k,k+9,k+10,k+1) for k in range(72) if k%9!=8])
        o=bpy.data.objects.new("Nail bed",m)
        scene.collection.objects.link(o)
        bpy.context.view_layer.objects.active=o
        if digit<0:
            o.data.materials.append(nail)
            o.vertex_groups.new(name='Wrist'+s).add([v.index for v in m.vertices],1.,'REPLACE')
            parts.append(o)
        else:
            mount(digit,nail)
    nail_plate(side*1.442,1.877,.030,.038,-.36*side,-1)
    for i,length in enumerate(lengths):
        nail_plate(side*shaft(i,.94)[0],1.738+length*.934,
                   .025 if i<3 else .021,.037 if i<3 else .030,0,i)
        if i==3: continue
        x=side*shaft(i,.219)[0]
        z=shaft(i,.219)[1]
        for offset in (-.014,.014,0):
            bpy.ops.mesh.primitive_torus_add(major_segments=24,minor_segments=6,major_radius=.058,
                minor_radius=.011 if not offset else .005,location=xyz((x,.451-offset*.29,z+offset)))
            bpy.context.object.rotation_euler.x=1.29
            bpy.context.object.scale.x=.89
            mount(i,brass)
        if i==1:
            # Thin stepped bezel around an oval garnet, with eight claws.
            for h,r,mat in [(.505,.052,brass),(.523,.036,gem)]:
                bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=r,location=xyz((x,h,z)))
                bpy.context.object.scale=(.94,1.17,.54)
                mount(i,mat)
            bpy.ops.mesh.primitive_torus_add(major_segments=24,minor_segments=6,major_radius=.037,minor_radius=.0045,location=xyz((x,.522,z)))
            bpy.context.object.scale.y=1.22
            mount(i,brass)
            for k in range(8):
                a=tau*k/8
                bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=.0065,location=xyz((x+.036*cos(a),.527,z+.043*sin(a))))
                mount(i,brass)
    bpy.ops.object.select_all(action='DESELECT')
    for piece in parts: piece.select_set(True)
    bpy.context.view_layer.objects.active=parts[0]
    bpy.ops.object.join()
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    piece=bpy.context.object
    piece.name='Signets'+s
    bind(piece,lambda v:{})
    for obj in (piece,hand):
        for v in obj.data.vertices:
            v.co=xyz(hand_form(v.co.x,v.co.z,-v.co.y))
        obj.data.update()

for side,s in [(-1,'L'),(1,'R')]:
    stations=[(.38,1.36,-.10,.18),(.54,1.36,-.05,.32),(.72,1.32,.0,.385),
              (.85,1.26,.055,.40),(.98,1.15,.12,.39),(1.09,1.02,.18,.36),
              (1.22,.97,.24,.39),(1.31,.84,.33,.32),(1.39,.72,.49,.35),
              (1.45,.63,.64,.295),(1.51,.60,.75,.332),(1.55,.53,.84,.29),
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
            fold=(.14*sin(6*a+i*.39)+.054*cos(11*a-i*.52)+.045*cos(3*a+i))
            r=stations[i][-1]*(1+fold)*(1.21 if 3<=i<=13 else 1.08 if i<16 else 1.)
            # Ease the lower cuff over the raised book cover.
            if i >= 12 and sin(a) < 0:
                r *= 1-min(.25,(i-11)*.06)
            pts.append(p+r*(cos(a)*u+.86*sin(a)*v))
    # Model gathered velvet as overlapping diagonal rolls. Preserve the
    # original 21-station UV range and the cuff's contact envelope.
    drape=[]
    skin_rows=[]
    for row in range(64):
        i=min(row//3,20)
        t=row/3-i
        skin_rows.append({k:w*(1-t)+weights[i+1][k]*t for k,w in weights[i].items()})
        for j in range(n):
            a=tau*j/n
            u=row/3
            base=pts[i*n+j].lerp(pts[(i+1)*n+j],t)
            center=centers[i].lerp(centers[i+1],t)
            axis=(centers[i+1]-centers[i]).normalized()
            strength=max(0,min(1,(u-1)/6,(18-u)/4))*max(0,min(1,1+sin(a)))
            phase=tau*(.472*u+.19*sin(2*a+u*.31)+side*.08*cos(3*a-u*.64))
            crest=(.5+.5*cos(phase))**2
            expansion=.055+.185*crest-.048*sin(phase)
            drape.append(base+strength*((base-center)*expansion-axis*.032*crest))
    garment('Sleeve'+s,drape,n,skin_rows,lambda i,j:2 if i in (46,53) else 1 if 45<=i<=54 else 0)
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

# Continuous facial planes plus inset eyes, lids and swept locks.
# Coordinates are local to the seated figure. No image projection.
from math import pi, sqrt
flesh=material('Weathered',(.192,.088,.056))
lips=material('Vermilion',(.081,.026,.018))
crease=material('Crease',(.065,.017,.011))
dark=material('Pupil',(.003,.001,.001))
white=material('Sclera',(.375,.30,.227))
amber=material('Iris',(.146,.061,.021))
glint=material('Catchlight',(.97,.83,.59))
ash=material('IronGrey',(.161,.145,.127))
salt=material('Silver',(.274,.24,.201))
coal=material('Charcoal',(.062,.049,.042))
hair=[ash,coal,ash,salt,ash]
P,F,M,W=[],[],[],[]
def loft(rows,mat,bone='Head',closed=True):
    m=len(rows[0])
    start=len(P)
    for row in rows:
        for v in row:
            P.append(xyz(v))
            W.append(bone)
    for i in range(len(rows)-1):
        for j in range(m if closed else m-1):
            p=start+i*m+j
            q=start+i*m+(j+1)%m
            F.append((p,q,q+m,p+m))
            M.append(mat)
def sweep(path,mat,k=7,bone='Head'):
    if len(path)<=6:
        for _ in range(2):
            path=[path[0]]+[tuple(u*(1-t)+v*t for u,v in zip(a,b)) for a,b in zip(path,path[1:]) for t in (.25,.75)]+[path[-1]]
    rows=[]
    for i,(x,y,z,r,d) in enumerate(path):
        u=path[max(i-1,0)]
        v=path[min(i+1,len(path)-1)]
        dx,dy=v[0]-u[0],v[1]-u[1]
        length=max(.00001,sqrt(dx*dx+dy*dy))
        rows.append([(x-r*dy/length*cos(a*tau/k),y+r*dx/length*cos(a*tau/k),z+d*sin(a*tau/k)) for a in range(k)])
    loft(rows,mat,bone)
def oval(x,y,z,w,h,d,mat,bone='Head'):
    rows=[]
    for i in range(9):
        a=pi*(i+.01)/8.02
        rows.append([(x+w*sin(a)*cos(tau*j/16),y+h*cos(a),z+d*sin(a)*sin(tau*j/16)) for j in range(16)])
    loft(rows,mat,bone)

profile=[(2.47,.01,.4,.02),(2.40,.225,.41,.22),(2.31,.31,.42,.29),
 (2.21,.322,.426,.306),(2.14,.32,.435,.30),(2.09,.316,.44,.288),
 (2.04,.312,.45,.263),(1.99,.313,.46,.267),(1.935,.304,.47,.27),
 (1.89,.289,.48,.263),(1.825,.276,.49,.267),(1.765,.269,.498,.26),
 (1.69,.248,.516,.249),(1.625,.209,.535,.246),(1.56,.136,.56,.211),
 (1.52,.015,.56,.03)]
rows=[]
for i in range(len(profile)-1):
    for q in range(4):
        y,w,c,d=[a+(b-a)*q/4 for a,b in zip(profile[i],profile[i+1])]
        row=[]
        for j in range(80):
            a=tau*j/80
            x=w*sin(a)
            u=abs(x)
            def hill(cx,cy,rx,ry):
                return exp(-((u-cx)/rx)**2-((y-cy)/ry)**2)
            relief=(.073*hill(.13,2.106+.20*u,.12,.042)-.032*hill(.131,2.052,.086,.037)
              +.066*hill(.181,1.982,.087,.055)-.032*hill(.21,1.871,.057,.08)
              +.157*hill(0,2.00,.044,.164)+.164*hill(0,1.943,.053,.052)
              +.102*hill(.062,1.924,.037,.034)+.034*hill(.058,1.836,.109,.055)
              -.021*hill(.085+.54*(1.92-y),1.861,.014,.071)
              -.023*hill(.021,2.147,.009,.056)-.009*hill(.08,2.21+.018*cos(15*x),.15,.008)-.008*hill(.08,2.245+.018*cos(15*x),.16,.007)+.047*hill(.01,1.665,.111,.049))
            row.append((x,y,c+d*cos(a)+max(0,cos(a))**2*relief))
        rows.append(row)
loft(rows[::-1],flesh)
for side in (-1,1):
    suffix='L' if side<0 else 'R'
    blink='Blink'+suffix
    iris='Iris'+suffix
    lid='Lid'+suffix
    # Almond-shaped palpebral opening slopes up toward the temple.
    def eye(t):
        return side*(.052+.166*t),2.032+.025*t,.754-.069*t+.017*sin(pi*t)
    rows=[]
    for i in range(19):
        t=i/18
        x,y,z=eye(t)
        rows.append([(x,y+(v-.49)*.038*sin(pi*t),z+.012*sin(pi*t)*sin(pi*v)) for v in [0,.25,.5,.75,1]])
    loft(rows[::-1] if side>0 else rows,white,blink,False)
    for upper in [True,False]:
        line=[]
        for i in range(13):
            t=i/12
            x,y,z=eye(t)
            line.append((x,y+(.023 if upper else -.023)*sin(pi*t),z,.003+(.014 if upper else .009)*sin(pi*t),.015))
        sweep(line,flesh,7,lid if upper else 'Head')
        if upper:
            sweep([(x,y-r*.84,z+.009,r*.36,.005) for x,y,z,r,d in line],crease,7,lid)
    x,y,z=eye(.46)
    oval(x,y,z+.014,.025,.021,.009,dark,iris)
    oval(x,y,z+.017,.020,.019,.009,amber,iris)
    oval(x,y,z+.022,.012,.018,.007,dark,iris)
    oval(x-.007,y+.008,z+.030,.0044,.0044,.004,glint,iris)
    for j in range(4):
        sweep([(side*(.038+.008*j),2.087+j*.01,.791,.002,.002),
          (side*.088,2.091+j*.013,.796,.018,.022),
          (side*.164,2.117+j*.011,.763,.019,.022),
          (side*.222,2.129+j*.008,.711,.014,.014),
          (side*(.279+j*.007),2.119+j*.01,.624,.001,.001)], [coal,ash,ash,salt][j],7,'Brow'+suffix)
    oval(side*.054,1.91,.876,.024,.009,.011,crease)
    # Tear trough, crow's feet and the ridge that frames the nose.
    for j in range(3):
        sweep([(side*.203,2.045,.707,.001,.002),
               (side*.238,2.053-.015*j,.691,.003,.004),
               (side*.277,2.074-.033*j,.617,.0004,.001)],crease,5)
    sweep([(side*.072,1.94,.823,.002,.003),
           (side*.109,1.91,.799,.009,.012),
           (side*.153,1.87,.778,.012,.012),
           (side*.176,1.814,.756,.002,.003)],flesh)
    for j in range(6):
        sweep([(side*.047,2.11+.002*j,.798,.001,.001),
               (side*.117,2.117+.011*j,.792,.003,.003),
               (side*.188,2.136+.008*j,.756,.0025,.003),
               (side*.25,2.144+.012*j,.679,.0003,.0003)],ash if j%3 else salt,4,'Brow'+suffix)
    for j in range(3):
        sweep([(side*.06,2.005-j*.01,.742,.001,.002),
          (side*.133,1.994-j*.009,.742,.005,.006),
          (side*.215,2.006-j*.009,.69,.001,.002)],crease if j==1 else flesh)
# Jaw and beard base and tapered locks.
for i in range(17):
    t=i/16
    x=.254*(1-.94*t**2.05)
    z=.562+.206*t
    row=[(x*sin(a*tau/48),1.751-.668*t,z+(.24-.195*t)*cos(a*tau/48)) for a in range(48)]
    if i==0: beard=[]
    beard.append(row)
loft(beard[::-1],coal,'Beard')
# Curved cheek locks sweep together toward the chin. Their roots enter
# the skin and every wisp thins independently before its tip.
for i in range(-19,20):
    u=i/19
    start=1.756+.246*abs(u)**2+.012*cos(i*4)
    end=1.075+.158*abs(u)**2.1+.043*sin(7*i)+.025*cos(1.7*i)
    path=[]
    for j in range(15):
        t=j/14
        curl=.022*sin(t*9+u*4)+.009*sin(14*t+i*.67)
        x=.293*u*(1-.43*t**2.25)+curl*t+.012*sin(pi*t)*u+.006*sin(11*t+3*u)
        z=.841-.142*abs(u)**2+.058*t+.017*cos(7*t+i)+.021*sin(pi*t*1.3+u*5)-.105*max(0,1-t*6)**2
        r=.032*(1-t**1.82)*min(1,.10+7*t)+.00035
        path.append((x,start+(end-start)*t,z,r,r*.88))
    sweep(path,[ash,coal,ash,ash,coal][i%5],8,'Beard')
    # Split the ends and break up the silver highlights in the outer layer.
    for k in (-1,1):
        strand=[]
        for j,(x,y,z,r,d) in enumerate(path):
            t=j/14
            flick=.012*sin(9*t+i*1.48+k)*t**2
            strand.append((x+k*r*.43+flick,y-.024*t**3*(1+k*.7),z+d*.92,
                           r*(.082+.034*cos(i*4.3+k)),d*.109))
        sweep(strand,[ash,coal,salt,ash,ash][(i+k)%5],4,'Beard')
for side in [-1,1]:
    for j in range(8):
        sweep([(side*.001,1.894-.005*j,.881,.004,.005),
          (side*.066,1.874-.007*j,.871,.017,.021),
          (side*.132,1.864-.009*j,.85,.017,.022),
          (side*.187,1.813-.010*j,.847,.015,.022),
          (side*(.182+.009*j),1.735-.013*j,.86,.001,.001)],hair[j%5])
for j in range(-8,9):
    u=j/8
    sweep([(.105*u,1.764-.012*abs(u),.799,.002,.003),
           (.114*u,1.737,.833,.009,.012),
           (.129*u,1.691,.863,.012,.014),
           (.143*u+.009*sin(j),1.60+.026*cos(j),.876,.001,.001)],hair[j%5],5,'Beard')
for dy,r,mat in [(.017,.018,lips),(-.012,.017,lips),(0,.005,crease)]:
    sweep([(i*.012,1.793+dy-.027*(i/10)**2+.005*sin(i*.36),.823-.042*(i/10)**2+(.014 if dy==0 else 0),r*(1-(i/11)**2),r) for i in range(-10,11)],mat)
mesh=bpy.data.meshes.new('Visage')
mesh.from_pydata(P,[],F)
mesh.update()
obj=bpy.data.objects.new('Visage',mesh)
scene.collection.objects.link(obj)
materials=list(dict.fromkeys(M))
for m in materials:
    m.use_backface_culling=False
    mesh.materials.append(m)
# Bind hood occlusion coordinates to the moving face, including blink poses.
uv=mesh.uv_layers.new()
for loop in mesh.loops:
    v=mesh.vertices[loop.vertex_index].co
    uv.data[loop.index].uv=(.5+v.x,v.z/3)
for f,m in zip(mesh.polygons,M):
    f.material_index=materials.index(m)
def face_weight(v):
    joint=W[v.index]
    if joint.startswith('Lid') or joint.startswith('Brow'):
        t=max(0,min(1,(abs(v.co.x)-.052)/.166))
        w=sin(t*pi) if joint.startswith('Lid') else 1-.65*t
        return {joint:w,'Head':1-w}
    return {joint:1}
bind(obj,face_weight)
n=96

hood=material('Midnight',(.008,.006,.008))
lining=material('Shadow',(.001,.0004,.0007))
binding=material('Oxblood',(.038,.004,.006))
# z, width, axis, upper radius, lower drop
rings=[(-.57,.02,2.1,.03,.03),(-.47,.395,2.11,.54,.65),
       (-.21,.55,2.10,.64,.76),(.08,.594,2.04,.65,.90),
       (.32,.62,2.02,.553,.92),(.52,.55,1.995,.49,.92),
       (.69,.47,1.98,.40,.84),(.79,.396,1.97,.323,.84),
       (.82,.382,1.97,.303,.82),(.818,.364,1.97,.286,.79),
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
        h=y+t*(top if t>=0 else low)+.125*max(0,t)**16-.034*max(0,t)**3
        x=sin(a)*w*(1+ripple+.90*flare)
        forward=z+.153*max(0,t)**4*min(1,i/7)-.19*fall**3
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
            v.y-=.018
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
braid=material('Burnished',(.099,.005,.006),.46)
surface('Cowl',rim,n,[hood,binding,lining,braid],lambda i,j:3 if i in (7,10) else 2 if i>=12 else 1 if i>=8 or (i==6 and j%8==0) else 0,blend)

# Bias-cut shoulder cape set into the hood, with alternating deep folds.
points,weights=[],[]
for row in range(14):
    t=row/12 if row<12 else (.935 if row==12 else 1.)
    for j in range(n):
        a=tau*j/n
        fold=.067*sin(10*a+1.45*t)+.029*cos(16*a-2*t)
        x=sin(a)*(.398+.72*t)*(1+fold)
        front=max(0,cos(a))
        h=1.85-.09*t-.64*t*t-.62*t*front**5+fold*t+.094*sin(3.14*t)
        # A turned edge and a second narrow welt sit proud of the shoulder.
        lift=(.041 if row==10 else .012 if row==11 else .038 if row==12 else 0)
        z=cos(a)*(.375+.17*t)+.225*front**4+fold*.7+lift*front
        x+=sin(a)*lift
        h+=lift*.57-.087*front**4*t
        points.append(xyz((x,h,z)))
        weights.append(.58*(1-t)**2)
surface('Mantlet',points,n,[velvet,binding,braid],lambda i,j:2 if i==11 else int(i in (10,12)),weights)

bpy.ops.export_scene.gltf(filepath=sys.argv[-1],export_format='GLB',export_skins=True,export_animations=False)
