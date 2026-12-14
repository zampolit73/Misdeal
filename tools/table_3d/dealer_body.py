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
for side,s in [(-1,'L'),(1,'R')]:
    joint('Shoulder'+s,(side*.69,1.39,0),'Chest')
    joint('Elbow'+s,(side*1.33,.56,.48),'Shoulder'+s)
    joint('Wrist'+s,(side*1.70,.435,1.45),'Elbow'+s)
    for i in range(4):
        joint('Digit'+s+str(i),(side*(1.724+(i-1.5)*.091),.412,1.742),'Wrist'+s)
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
    pad(1.49,.369,1.764,.061,.062,.141,.24)
    pad(1.555,.39,1.675,.078,.07,.134)
    for i,length in enumerate([.419,.454,.409,.328]):
        x=1.724+(i-1.5)*.091
        outer=x+(i-1.5)*.025
        r=.043 if i<3 else .037
        pad(x,.424,1.732,r*1.23,.102-.004*i,.10)
        pad(x,.467-i*.004,1.64,r*.44,.040,.135,-.16)
        pad(outer,.394,1.738+length*.52,r*1.04,.054,.056)
        pad(x,.403,1.738+length*.28,r,.054,length*.38,.20)
        pad(outer,.368,1.738+length*.706,r*.94,.048,length*.26,.36)
        pad(outer,.345,1.738+length*.916,r*.91,.043,length*.138,.18)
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
    dec.ratio=.095
    bpy.ops.object.modifier_apply(modifier=dec.name)
    hand.data.materials.append(skin)
    # Bind-space coordinates for warm knuckles and flexion creases.
    uv=hand.data.uv_layers.new(name='HandRest')
    for loop in hand.data.loops:
        point=hand.data.vertices[loop.vertex_index].co
        uv.data[loop.index].uv=(abs(point.x)-1.33,1.0-(-point.y-1.30))
    def finger_weights(v):
        x,z=abs(v.co.x),-v.co.y
        i=min(3,max(0,round((x-1.724)/.091+1.5)))
        t=min(1,max(0,(z-1.721)/.08)) if x>1.524 else 0
        return {'Digit'+s+str(i):t,'Wrist'+s:1-t}
    bind(hand,finger_weights)
    # Separate hard surfaces follow each articulated digit.
    parts=[]
    brass=material('PatinatedBrass'+s,(.37,.18,.066),.65)
    gem=material('Garnet'+s,(.44,.009,.012),.26)
    nail=material('Horn'+s,(.169,.087,.06))
    def mount(i,mat):
        piece=bpy.context.object
        piece.data.materials.append(mat)
        piece.vertex_groups.new(name='Digit'+s+str(i)).add([v.index for v in piece.data.vertices],1.,'REPLACE')
        parts.append(piece)
    for i,length in enumerate([.419,.454,.409,.328]):
        x=side*(1.724+(i-1.5)*.116)
        bpy.ops.mesh.primitive_uv_sphere_add(segments=12,ring_count=8,location=xyz((x,.386,1.738+length*.935)))
        bpy.context.object.scale=(.025,.032,.0045)
        bpy.context.object.rotation_euler.x=.24
        mount(i,nail)
        if i==3: continue
        x=side*(1.724+(i-1.5)*.091)
        bpy.ops.mesh.primitive_torus_add(major_segments=20,minor_segments=8,major_radius=.061,
            minor_radius=.013 if i==1 else .009,location=xyz((x,.428,1.832)))
        bpy.context.object.rotation_euler.x=1.36
        mount(i,brass)
        if i==1:
            for h,r,mat in [(.488,.052,brass),(.508,.034,gem)]:
                bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=r,location=xyz((x,h,1.84)))
                bpy.context.object.scale=(1,1.1,.62)
                mount(i,mat)
    bpy.ops.object.select_all(action='DESELECT')
    for piece in parts: piece.select_set(True)
    bpy.context.view_layer.objects.active=parts[0]
    bpy.ops.object.join()
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    piece=bpy.context.object
    piece.name='Signets'+s
    bind(piece,lambda v:{})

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
        rows.append([(x,y+(v-.45)*.045*sin(pi*t),z+.012*sin(pi*t)*sin(pi*v)) for v in [0,.25,.5,.75,1]])
    loft(rows[::-1] if side>0 else rows,white,blink,False)
    for upper in [True,False]:
        line=[]
        for i in range(13):
            t=i/12
            x,y,z=eye(t)
            line.append((x,y+(.031 if upper else -.024)*sin(pi*t),z,.003+(.012 if upper else .009)*sin(pi*t),.015))
        sweep(line,flesh,7,lid if upper else 'Head')
        if upper:
            sweep([(x,y-r*.84,z+.009,r*.36,.005) for x,y,z,r,d in line],crease,7,lid)
    x,y,z=eye(.46)
    oval(x,y,z+.014,.025,.021,.009,dark,iris)
    oval(x,y,z+.017,.020,.019,.009,amber,iris)
    oval(x,y,z+.022,.012,.018,.007,dark,iris)
    oval(x-.007,y+.009,z+.030,.006,.006,.004,glint,iris)
    for j in range(4):
        sweep([(side*(.038+.008*j),2.087+j*.01,.791,.002,.002),
          (side*.088,2.091+j*.013,.796,.018,.022),
          (side*.164,2.117+j*.011,.763,.019,.022),
          (side*.222,2.129+j*.008,.711,.014,.014),
          (side*(.279+j*.007),2.119+j*.01,.624,.001,.001)], [coal,ash,ash,salt][j],7,'Brow'+suffix)
    oval(side*.054,1.91,.876,.024,.009,.011,crease)
    for j in range(3):
        sweep([(side*.06,2.005-j*.01,.742,.001,.002),
          (side*.133,1.994-j*.009,.742,.005,.006),
          (side*.215,2.006-j*.009,.69,.001,.002)],crease if j==1 else flesh)
# Jaw and beard base and tapered locks.
for i in range(17):
    t=i/16
    x=.242*(1-.95*t**1.28)
    z=.562+.206*t
    row=[(x*sin(a*tau/48),1.751-.696*t,z+(.24-.195*t)*cos(a*tau/48)) for a in range(48)]
    if i==0: beard=[]
    beard.append(row)
loft(beard[::-1],coal,'Beard')
# Curved cheek locks sweep together toward the chin. Their roots enter
# the skin and every wisp thins independently before its tip.
for i in range(-19,20):
    u=i/19
    start=1.782+.224*abs(u)**2+.012*cos(i*4)
    end=1.084+.237*abs(u)**1.55+.052*sin(7*i)
    path=[]
    for j in range(15):
        t=j/14
        curl=.022*sin(t*9+u*4)+.009*sin(14*t+i*.67)
        x=.289*u*(1-.56*t**1.7)+curl*t-.024*sin(pi*t)*u
        z=.836-.165*abs(u)**2+.047*t+.012*cos(7*t+i)-.105*max(0,1-t*6)**2
        r=.030*(1-t**2.1)*min(1,.10+7*t)+.00035
        path.append((x,start+(end-start)*t,z,r,r*.88))
    sweep(path,[ash,coal,ash,ash,coal][i%5],8,'Beard')
    for k in (1,):
        strand=[(x+k*r*.41,y,z+d*.91,r*.084,d*.098) for x,y,z,r,d in path]
        sweep(strand,salt if (i+k)%4==0 else ash,4,'Beard')
for side in [-1,1]:
    for j in range(8):
        sweep([(side*.004,1.889-.005*j,.848,.004,.005),
          (side*.066,1.868-.007*j,.828,.018,.019),
          (side*.132,1.859-.009*j,.808,.017,.02),
          (side*.19,1.81-.010*j,.773,.016,.017),
          (side*(.185+.009*j),1.742-.013*j,.788,.001,.001)],hair[j%5])
for dy,r,mat in [(.017,.018,lips),(-.012,.017,lips),(0,.005,crease)]:
    sweep([(i*.012,1.787+dy-.024*(i/10)**2,.801-.042*(i/10)**2+(.014 if dy==0 else 0),r*(1-(i/11)**2),r) for i in range(-10,11)],mat)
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
        h=y+t*(top if t>=0 else low)+.125*max(0,t)**16-.034*max(0,t)**3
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
        h=1.85-.09*t-.64*t*t-.62*t*front**6+fold*t+.094*sin(3.14*t)
        z=cos(a)*(.375+.17*t)+.214*front**4+fold*.7
        points.append(xyz((x,h,z)))
        weights.append(.58*(1-t)**2)
surface('Mantlet',points,n,[velvet,binding,braid],lambda i,j:2 if i==11 else int(i in (10,12)),weights)

bpy.ops.export_scene.gltf(filepath=sys.argv[-1],export_format='GLB',export_skins=True,export_animations=False)
