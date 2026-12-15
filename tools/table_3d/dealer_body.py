"""Misdeal seated upper body with CC0 hm08 anatomy. Blender 4.3.2, factory empty scene.
blender -b --factory-startup -t 2 --python-exit-code 1 -P tools/table_3d/dealer_body.py -- /tmp/body.glb
Coordinates below are the table prototype's local axes, before WIZARD_SCALE.
"""
import sys
from math import sin, cos, tau, exp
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
rows=[(-.88,1.17,.86),(-.37,1.26,.77),(-.11,1.38,.68),(.36,1.41,.54),(.71,1.22,.53),(.96,1.08,.51),
      (1.23,.98,.49),(1.42,.93,.43),(1.51,.77,.38),(1.63,.48,.30)]
for i,(y,w,d) in enumerate(rows):
    for j in range(n):
        a=tau*j/n
        fold=1+.065*cos(12*a+.42*i)+.03*sin(21*a-.3*i)
        pts.append(xyz((w*sin(a)*fold,y-.10*cos(a)**4,d*cos(a)*fold)))
garment('Mantle',pts,n,[{'Chest':1}]*len(rows),
        lambda i,j: 1 if min(j,63-j) in (5,) else 0)

from pathlib import Path
import runpy
source=Path(__file__).resolve().parent
anatomy=runpy.run_path(str(source/'dealer_anatomy.py'))

def make_hand(side,s):
    lengths=[.419,.454,.409,.328]
    def shaft(i,t):
        x=1.724+(i-1.5)*(.091+.025*min(1,max(0,t*1.48)))
        return x,1.738+lengths[i]*t
    mesh=bpy.data.meshes.new("Palm"+s)
    points,faces=anatomy['palm'](side,xyz)
    mesh.from_pydata(points,[],faces)
    mesh.update()
    hand=bpy.data.objects.new("Hand"+s,mesh)
    scene.collection.objects.link(hand)
    bpy.context.view_layer.objects.active=hand
    hand.data.materials.append(skin)
    # Bind-space coordinates for warm knuckles and flexion creases.
    while hand.data.uv_layers:
        hand.data.uv_layers.remove(hand.data.uv_layers[0])
    uv=hand.data.uv_layers.new(name='HandRest')
    for loop in hand.data.loops:
        point=hand.data.vertices[loop.vertex_index].co
        uv.data[loop.index].uv=(abs(point.x)-1.33,1.0-(-point.y-1.30))
    # Recess short curved creases at the two joints on the dorsal surface.
    # Taper them around the sides of the phalanx, outside the nail beds.
    for v in hand.data.vertices:
        x,h,z=abs(v.co.x),v.co.z,-v.co.y
        if x<1.501 or z<1.78:continue
        pitch=.091+.025*min(1,max(0,(z-1.738)*3.54))
        i=min(3,max(0,round((x-1.724)/pitch+1.5)))
        d=(x-1.724)/pitch-(i-1.5)
        t=(z-1.738)/lengths[i]
        middle=.43-.10*t
        mask=max(0,min(1,(h-middle)*22))*max(0,1-(2.4*d)**2)
        w=t-.22*d*d+.008*sin(x*95+i)
        loss=sum(strength*exp(-((w-loc)/width)**2) for loc,width,strength in
                 [(.423,.021,.004),(.472,.019,.006),(.506,.018,.004),(.558,.019,.003),(.742,.018,.0046),(.784,.016,.0032)])
        v.co.z-=mask*loss
    hand.data.update()
    def finger_weights(v):
        x,z=abs(v.co.x),-v.co.y
        spacing=.091+.025*min(1,max(0,(z-1.738)*3.54))
        i=min(3,max(0,round((x-1.724)/spacing+1.5)))
        # Distal to the thumb, the curved index pad crosses the x cut.
        # Keep all of that pad on its digit, including the medial edge.
        t=min(1,max(0,(z-1.721)/.08)) if (x>1.508 or z>1.940) else 0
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
    # Fit the plates directly onto the relaxed knuckle surface. Sink the perimeter
    # slightly so each free edge meets its pad even during a tap.
    from mathutils.bvhtree import BVHTree
    shell=BVHTree.FromPolygons([v.co for v in hand.data.vertices],
                               [tuple(f.vertices) for f in hand.data.polygons])
    def nail_plate(x,z,width,length,tilt,digit):
        normal=Vector((tilt,-.28,1.)).normalized()
        cross=Vector((1,0,-tilt)).normalized()
        along=cross.cross(normal)
        if digit<0:
            # Follow the dorsal axis of the oblique thumb instead of using
            # the projection plane of the other four fingers.
            normal=Vector((tilt,-.08,1.)).normalized()
            tangent=Vector((-.465*side,-1.,-.12))
            cross=normal.cross(tangent).normalized()
            along=cross.cross(normal)
        center=xyz((x,.392 if digit<0 else .330,z))
        plate=[]
        for row,taper in enumerate((.48,.81,.94,.995,1.,.99,.961,.889,.68)):
            t=(row-4)/4
            for j in range(9):
                f=(j-4)/4
                origin=center+normal*.16+cross*(f*width*taper)+along*((t-.10*f*f*(.65+.35*t))*length)
                point,_,_,_=shell.ray_cast(origin,-normal,.32)
                if point is None:
                    raise RuntimeError(('Nail outside pad',digit,row,j))
                crown=.0054*(1-f*f)*(1-t*t)-.0008
                plate.append(point+normal*crown)
        m=bpy.data.meshes.new("Nail bed")
        m.from_pydata(plate,[],[(k,k+9,k+10,k+1) for k in range(72) if k%9!=8])
        # UV tracks nail growth, including the cuticle and the distal edge.
        nail_uv=m.uv_layers.new(name="Keratin")
        for loop in m.loops:
            row,col=divmod(loop.vertex_index,9)
            nail_uv.data[loop.index].uv=(col/8.,1.-row/8.)
        o=bpy.data.objects.new("Nail bed",m)
        scene.collection.objects.link(o)
        bpy.context.view_layer.objects.active=o
        if digit<0:
            o.data.materials.append(nail)
            o.vertex_groups.new(name='Wrist'+s).add([v.index for v in m.vertices],1.,'REPLACE')
            parts.append(o)
        else:
            mount(digit,nail)
    nail_plate(side*1.401,1.859,.022,.031,-.285*side,-1)
    for i,length in enumerate(lengths):
        nail_plate(side*([1.549,1.664,1.781,1.899][i]+anatomy["curl"](i,.902,side)),1.738+length*.902,
                   .018 if i<3 else .014,.027 if i<3 else .021,0,i)
        if i==3: continue
        x=side*(shaft(i,.246)[0]+[.006,.006,.006][i])
        z=shaft(i,.246)[1]
        for offset in (-.014,.014,0):
            bpy.ops.mesh.primitive_torus_add(major_segments=24,minor_segments=6,major_radius=[.044,.048,.047][i],
                minor_radius=.011 if not offset else .005,location=xyz((x,.422-offset*.20,z+offset)))
            bpy.context.object.rotation_euler.x=1.29
            bpy.context.object.scale.x=.96
            mount(i,brass)
        if i==1:
            # Thin stepped bezel around an oval garnet, with eight claws.
            for h,r,mat in [(.468,.048,brass),(.486,.033,gem)]:
                bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=r,location=xyz((x,h,z)))
                bpy.context.object.scale=(.94,1.17,.54)
                mount(i,mat)
            bpy.ops.mesh.primitive_torus_add(major_segments=24,minor_segments=6,major_radius=.037,minor_radius=.0045,location=xyz((x,.485,z)))
            bpy.context.object.scale.y=1.22
            mount(i,brass)
            for k in range(8):
                a=tau*k/8
                bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=.0065,location=xyz((x+.036*cos(a),.490,z+.040*sin(a))))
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
            # Compression near the elbow breaks the bore into overlapping folds.
            drag=sin(3*a+u*.68+.36*side)
            lip=exp(-((u-14.45-.09*drag)/.23)**2)+exp(-((u-18.36)/.26)**2)
            pinch=exp(-((u-11.0+.61*drag)/.38)**2)
            expansion=.045+.205*crest-.057*sin(phase)+.23*lip-.135*pinch
            expansion+=.054*cos(16*a+u*.46+side*.76)*(.5+.5*drag)
            drape.append(base+strength*((base-center)*expansion-axis*.032*crest))
    drape=runpy.run_path(str(source/'dealer_cloth.py'))['settle'](drape,n,'Drape'+s)
    garment('Sleeve'+s,drape,n,skin_rows,lambda i,j:2 if i in (15,20,43,55) else 1 if 44<=i<=54 else 0)
    make_hand(side,s)

# Crown, facing and shoulder fall. The face opening is offset toward
# the player. The lower skirt stays with the mantle as the head turns.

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
# Coordinates are local to the seated figure. Independent rest-space shading coordinates.
from math import pi, sqrt
flesh=material('Weathered',(.192,.088,.056))
lips=material('Vermilion',(.081,.026,.018))
crease=material('Crease',(.065,.017,.011))
dark=material('Pupil',(.003,.001,.001))
white=material('Sclera',(.13,.084,.057))
amber=material('Iris',(.096,.046,.012))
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

# Fitted hm08 surface. Bind the orbital rim to the same moving eyelid
# as the foreground lashes, leaving the bony brow stationary.
head_points,head_faces=anatomy["head"](xyz)
P.extend(head_points)
F.extend(head_faces)
for face in head_faces:
    v=sum((P[i] for i in face),Vector())/len(face)
    area=(v.x/.119)**2+((v.z-1.735+.013*(v.x/.119)**2)/.030)**2
    M.append((crease if -v.y<.776 else lips) if area<1 and -v.y>.754 else flesh)
W.extend(['Head']*len(P))
cranium=len(P)
for side in (-1,1):
    suffix='L' if side<0 else 'R'
    blink='Blink'+suffix
    iris='Iris'+suffix
    lid='Lid'+suffix
    # The sclera and iris sit behind the natural opening of the lids.
    oval(side*.137,2.043,.658,.082,.069,.056,white,blink)
    x,y,z=side*.135,2.042,.693
    oval(x,y+.001,z+.012,.023,.016,.008,dark,iris)
    oval(x,y+.001,z+.015,.019,.018,.008,amber,iris)
    oval(x,y+.001,z+.020,.0105,.012,.006,dark,iris)
    oval(x-.008,y+.005,z+.027,.0025,.0025,.0025,glint,iris)
    oval(x+.009,y-.006,z+.026,.0017,.0017,.002,glint,iris)
    # Catch the light along the lower waterline and darken the lash root.
    for upper in (True,False):
        line=[]
        for j in range(21):
            t=j/20
            u=sin(pi*t)
            xx=.075+t*.126
            yy=2.041+.004*t+(.017 if upper else -.016)*u+.002*side
            zz=.695+.021*u+.010*(.50-t)
            line.append((side*xx,yy,zz,.0002+.0018*u,.0018*u))
        sweep(line,crease if upper else flesh,5,lid if upper else 'Head')
    # Raised brows: a dark underlayer and individual salt-and-pepper hairs.
    for j in range(22):
        strand=[]
        u=j/21
        for k in range(10):
            t=k/9
            xx=.043+.208*t+.007*sin(12*j+t)
            yy=2.067+.028*u+.031*sin(t*2.65)-.019*t*t+.006*sin(6*t+3*u)+side*.004+.005*sin(7*j+t*8)
            zz=.789-.135*t**2+.019*sin(t*3.1415)+.004*cos(j*5+t)-.025*t+.007*sin(pi*t)
            r=(.0002+.00365*sin(pi*t)**.67)*(1+.4*sin(j))
            strand.append((side*xx,yy,zz,r,r*.73))
        sweep(strand,coal if j%4 else ash,4,'Brow'+suffix)

# Jaw and beard base and tapered locks.
for i in range(17):
    t=i/16
    x=.254*(1-.94*t**2.05)
    z=.562+.206*t
    row=[(x*sin(a*tau/48),1.673-.590*t,z+(.24-.195*t)*cos(a*tau/48)) for a in range(48)]
    if i==0: beard=[]
    beard.append(row)
loft(beard[::-1],coal,'Beard')
# Overlapping layers of tapered locks, not a single conical beard.
guides=[]
for i in range(-22,23):
    u=i/22
    start=1.68+.285*abs(u)**2+.006*cos(i*4)
    end=1.082+.196*abs(u)**1.85+.037*sin(7*i)+.023*cos(1.7*i)
    path=[]
    for j in range(16):
        t=j/15
        curl=.023*sin(t*10+u*4)+.009*sin(14*t+i*.67)
        x=.294*u*(1-.43*t**2.25)+curl*t+.011*sin(pi*t)*u+.008*sin(11*t+3*u)
        z=.849-.167*abs(u)**2+.057*t+.018*cos(7*t+i)+.020*sin(pi*t*1.3+u*5)-.062*max(0,1-t*7)**2
        r=.027*(1-t**1.89)*min(1,.48+7*t)+.00032
        path.append((x,start+(end-start)*t,z,r,r*.70))
    guides.append((path,'Beard'))
    sweep(path,[ash,coal,ash,ash,coal][i%5],7,'Beard')
    for k in (-1,1):
        strand=[]
        for j,(x,y,z,r,d) in enumerate(path):
            t=j/15
            flick=.013*sin(9*t+i*1.48+k)*t**2
            strand.append((x+k*r*.43+flick,y-.021*t**3*(1+k*.7),z+d*.92,
                           r*(.057+.022*cos(i*4.3+k)),d*.087))
        sweep(strand,[ash,coal,salt,ash,ash][(i+k)%5],4,'Beard')
for side in [-1,1]:
    for j in range(17):
        u=j/16
        path=[]
        for k in range(13):
            t=k/12
            x=.002+.186*t**.76+.019*u*t+.007*sin(3*u+t*6)
            y=1.841-.074*u-.032*t-.151*t**2.8+.009*cos(7*t+u*2)+.005*side+.006*sin(5*j+5*t)
            z=.827+.037*sin(t*pi)-.051*t+.014*u+.009*cos(j*3)+.044*t**4
            r=.00035+.010*sin(pi*t)**.72
            path.append((x*side,y,z,r,r*.94))
        guides.append((path,'Head'))
        sweep(path,hair[j%5],6)
        # Foreground guard hairs break up the edges of each moustache lock.
        whisker=[(x+.002*sin(j*7+k),y-.009*sin(j*3+k*.46),z+.010,
                  .00027+.0011*sin(pi*k/12),.0011) for k,(x,y,z,r,d) in enumerate(path)]
        sweep(whisker,coal if j%3 else salt,4)
for j in range(-7,8):
    u=j/7
    sweep([(.092*u,1.691-.012*abs(u),.788,.002,.003),
           (.119*u,1.653,.843,.009,.012),
           (.136*u,1.605,.869,.012,.014),
           (.142*u+.009*sin(j),1.52+.026*cos(j),.876,.001,.001)],hair[j%5],5,'Beard')
# True tapered hair strips, attached to the existing beard, temple and brow
# groups. Width is in bind space. UV0 carries strand tone and root-to-tip age.
from random import Random
rng=Random(2759)
fiber=material('Filament',(.31,.28,.238))
fibres={}
def wisp(path,group,width,tone):
    path=[Vector(v) for v in path]
    rows=[]
    for i,p in enumerate(path):
        t=i/(len(path)-1)
        tangent=path[min(len(path)-1,i+1)]-path[max(0,i-1)]
        axis=Vector((tangent.y,-tangent.x,0)).normalized()
        radius=width*(.23+.77*min(1.,t*6.))*(1.-.97*t*t)
        rows.append([p-axis*radius,p+axis*radius])
        base=len(P)+2*i
        fibres[base]=fibres[base+1]=(tone,1.-t)
    loft(rows,fiber,group,False)

# Follow the curvature of the sculpted guides. Dark roots stay in the
# mass, bright tips occasionally leave the silhouette.
for guide,group in guides:
    for j in range(6 if group=='Beard' else 4):
        u=rng.uniform(-.90,.90)
        phase=rng.random()*tau
        tip=rng.uniform(-.017,.025)
        fly=rng.uniform(.005,.023) if j==0 else rng.uniform(.002,.008)
        path=[]
        for i,(x,y,z,r,d) in enumerate(guide):
            t=i/(len(guide)-1)
            arc=sin(phase+9*t+.8*sin(7*t+phase))
            path.append((x+u*r+fly*(t**1.8)*arc+.002*sin(17*t+phase),
                         y+tip*t*t+.0025*cos(phase+10*t),
                         z+d*(1.0-.36*u*u)+.0035*sin(pi*t)+fly*.4*t))
        wisp(path,group,rng.uniform(.00047,.00136),rng.random())

for side in [-1,1]:
    # The temples feather into the beard.
    for j in range(63):
        u=(j+rng.random())/63.
        phase=rng.uniform(0,tau)
        reach=rng.uniform(.19,.42)
        path=[]
        for i in range(11):
            t=i/10
            x=.185+.095*u+.030*sin(3.2*t+u)-.017*t+.009*sin(9*t+phase)
            y=1.821+.101*u+.013*cos(phase)-reach*t
            z=.725-.087*u+.14*sin(1.8*t)+.020*cos(phase+4*t)
            path.append((side*x,y,z))
        wisp(path,'Head',rng.uniform(.00062,.00169),rng.uniform(.07,.88))
    # Short flyaways along the swept brow.
    for j in range(26):
        path=[]
        u=rng.random()
        root=.042+.123*rng.random()
        extent=rng.uniform(.041,.088)
        for i in range(7):
            t=i/6
            x=root+extent*t
            q=(x-.043)/.208
            y=2.068+.029*u+.032*sin(q*2.65)-.019*q*q+side*.004+.017*sin(2.51*t)-.010
            z=.789-.135*q*q+.026*sin(pi*q)-.025*q+.005*sin(pi*t)
            path.append((side*x,y,z))
        wisp(path,'Brow'+('L' if side<0 else 'R'),rng.uniform(.00058,.0011),.54*rng.random())
    # Feather the soul patch over the border of the lip.
    for j in range(36):
        path=[]
        u=rng.uniform(0,1)
        phase=rng.random()*tau
        for i in range(8):
            t=i/7
            path.append((side*(.013+.089*u+.018*t+.005*sin(phase+6*t)),
                         1.711-.014*(1-u)+.005*sin(phase)-.156*t,
                         .793+.083*sin(1.6*t)+.012*u+.008*sin(phase+3*t)))
        wisp(path,'Beard',rng.uniform(.00064,.00142),rng.random())
print("GROOM_STATIONS",len(fibres)//2)

mesh=bpy.data.meshes.new('Visage')
mesh.from_pydata(P,[],F)
mesh.update()
obj=bpy.data.objects.new('Visage',mesh)
scene.collection.objects.link(obj)
materials=list(dict.fromkeys(M))
for m in materials:
    m.use_backface_culling=False
    mesh.materials.append(m)
# Reserve UV0 for the material. UV1 carries rig-space hood occlusion.
uv=mesh.uv_layers.new(name="Complexion")
rest=mesh.uv_layers.new(name="Occlusion")
def map_color(v,index,mat):
    if index in fibres: return fibres[index]
    x,y=v.x,v.z
    column=512+x*1290
    line=429+(2.044-y)*(1410 if y>2.044 else 1398)
    if y<1.727:
        line=872+(1.727-y)*966
        column=512+x*1400
    joint=W[index]
    if mat in (ash,coal,salt) and joint.startswith("Brow"):
        line=max(341,min(394,line))
    if mat==flesh and .055<abs(x)<.23 and 2.012<y<2.073:
        # Keep irises off the moving lids and the back of the sockets.
        line=max(466,line) if y<2.042 else min(398,line)
        if index>=cranium:
            line=(407 if joint.startswith('Lid') else 461)+abs(x)*20
    if mat==lips: line=max(854,min(918,line))
    if mat in (ash,coal,salt) and joint=='Beard':
        line=max(line,944-min(1,abs(x)*4.1)**4*328)
        column=max(172,min(852,column))
    if mat in (ash,coal,salt) and joint=='Head':
        line=max(766,min(828+310*abs(x),line))
    return (min(.99,max(.01,column/1024)),1-min(.99,max(.01,line/1536)))
for f,m in zip(mesh.polygons,M):
    f.material_index=materials.index(m)
    for l in f.loop_indices:
        index=mesh.loops[l].vertex_index
        v=mesh.vertices[index].co
        uv.data[l].uv=map_color(v,index,m)
        rest.data[l].uv=(.5+v.x,v.z/3)
mesh.uv_layers.active_index=0
mesh.uv_layers[0].active_render=True
def face_weight(v):
    joint=W[v.index]
    if v.index<cranium:
        x,y,z=abs(v.co.x),v.co.z,-v.co.y
        t=anatomy['smooth']
        side='L' if v.co.x<0 else 'R'
        w=t(.061,.102,x)*t(.219,.171,x)*t(.654,.697,z)
        lid=t(2.042,2.055,y)*t(2.113,2.059,y)*w
        brow=t(2.059,2.094,y)*t(2.16,2.116,y)*w*.44
        return {'Head':1-lid-brow,'Lid'+side:lid,'Brow'+side:brow}
    if joint.startswith('Lid') or joint.startswith('Brow'):
        t=max(0,min(1,(abs(v.co.x)-.071)/.142))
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
        ripple=(.070*sin(8*a+i*.28)+.030*sin(15*a-.28*i)+.015*sin(22*a-.42*i+.4))*min(1,w*3)*(1 if i<7 else .32)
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
        if row in (6,7,8,10,11):
            v.y-=(.016 if row in (6,11) else .006)
            v.x*=1.022 if row in (6,11) else 1.006
        if row==9:
            v.y-=.008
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
# The shallow folds soften towards the crown. Keep the front opening pinned.
for _ in range(2):
    original=rim[:]
    for row in range(1,6):
        for j in range(n):
            i=row*n+j
            rim[i]=original[i].lerp((original[i-n]+original[i+n])*.5,.32)
surface('Cowl',rim,n,[hood,binding,lining,braid],lambda i,j:3 if i in (7,10) else 2 if i>=12 else 1 if i>=8 or (i==6 and j%8==0) else 0,blend)

# Bias-cut shoulder cape set into the hood, with alternating deep folds.
points,weights=[],[]
for row in range(14):
    t=row/12 if row<12 else (.935 if row==12 else 1.)
    for j in range(n):
        a=tau*j/n
        fold=.08*sin(10*a+1.45*t)+.035*cos(16*a-2*t)+.017*sin(23*a+.8*t)
        x=sin(a)*(.398+.72*t)*(1+fold)
        front=max(0,cos(a))
        h=1.85-.09*t-.64*t*t-.62*t*front**5+fold*t+.094*sin(3.14*t)
        # A turned edge and a second narrow welt sit proud of the shoulder.
        lift=(.041 if row in (6,10,12) else .021 if row in (7,9) else -.009 if row==11 else 0)
        z=cos(a)*(.398+.212*t)+.225*front**4+fold*.7+lift*front
        x+=sin(a)*lift
        h+=lift*.57-.087*front**4*t
        points.append(xyz((x,h,z)))
        weights.append(.58*(1-t)**2)
surface('Mantlet',points,n,[velvet,binding,braid],lambda i,j:2 if i==11 else int(i in (10,12)),weights)

# Keep image source paths relative to this script. Both resources ship inside
# the QA GLB. The player import graph has no dependency on the authoring PNGs.
bpy.app.driver_namespace['misdeal_guides']=guides
face_tex=bpy.data.images.load(str(source/'face.png'))
weave_tex=bpy.data.images.load(str(source/'brocade.png'))
def map_material(m,img):
    m.use_nodes=True
    nodes=m.node_tree.nodes
    image=nodes.new('ShaderNodeTexImage')
    image.image=img
    shader=nodes.get('Principled BSDF')
    shader.inputs['Roughness'].default_value=.65 if img==face_tex else .86
    m.node_tree.links.new(image.outputs['Color'],shader.inputs['Base Color'])
for m in (flesh,lips,ash,coal,salt):
    map_material(m,face_tex)
for m in (velvet,hood):
    map_material(m,weave_tex)
runpy.run_path(str(source/'dealer_regalia.py'))['tailor'](material,bind,xyz,map_material)
bpy.ops.export_scene.gltf(filepath=sys.argv[-1],export_format='GLB',export_skins=True,
    export_animations=False,export_image_format='JPEG',export_jpeg_quality=92)

