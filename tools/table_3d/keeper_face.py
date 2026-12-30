"""WIZARD 2.0 / I. Run in Blender 4.3.2 from project root.
blender -b --factory-startup -P tools/table_3d/keeper_face.py [-- output.blend]

The reference GLB is immutable. Weld the facial islands across material seams
in bind space, sculpt the unified skin and store a small corrective layer.
"""
from pathlib import Path
import bpy
import hashlib
import json
import math
import struct
import sys
from math import sin, cos, exp, pi, sqrt
from mathutils import Vector

src = Path('tools/table_3d/body.glb')
raw = src.read_bytes()
assert hashlib.sha256(raw).hexdigest() == '0362d2213991c2006141fcc620e44aeba4d69f837c20786ef07b3c27f6fc58a7'
size = struct.unpack_from('<I', raw, 12)[0]
doc = json.loads(raw[20:20+size])


def rows(index):
    a = doc['accessors'][index]
    v = doc['bufferViews'][a['bufferView']]
    base = 28 + size + v.get('byteOffset', 0) + a.get('byteOffset', 0)
    fmt = {'VEC3': '<3f', 'SCALAR': {5121:'<B',5123:'<H',5125:'<I'}.get(a['componentType'])}[a['type']]
    stride = v.get('byteStride', struct.calcsize(fmt))
    return [struct.unpack_from(fmt,raw,base+stride*i) for i in range(a['count'])]


def xyz(x,y,z):
    return x,-z,y


def godot(p):
    return p.x,p.z,-p.y


def smooth(a,b,x):
    u = min(1.0,max(0.0,(x-a)/(b-a)))
    return u*u*(3-2*u)


def pad(x,y):
    return exp(-x*x-y*y)


bpy.ops.wm.read_factory_settings(use_empty=True)
face = next(m for m in doc['meshes'] if m['name']=='Visage')
points, triangles, order = [], [], {}
for prim in face['primitives']:
    kind = doc['materials'][prim['material']]['name']
    if kind not in ('Weathered','Crease','Vermilion'):
        continue
    remap = []
    for p in rows(prim['attributes']['POSITION']):
        if p not in order:
            order[p] = len(points)
            points.append(xyz(*p))
        remap.append(order[p])
    ix = [remap[i] for i, in rows(prim['indices'])]
    triangles.extend(tuple(ix[i:i+3]) for i in range(0,len(ix),3) if len(set(ix[i:i+3]))==3)

mesh = bpy.data.meshes.new("Keeper · skin")
mesh.from_pydata(points,[],triangles)
mesh.update()
obj = bpy.data.objects.new("Visage",mesh)
bpy.context.scene.collection.objects.link(obj)
bpy.context.view_layer.objects.active = obj
obj.select_set(True)

# Preserve the optical aperture and the attachment at the hood. Carve
# an offset brow notch, two differently worn eye sockets and the folds
# running outwards from the alae. The old atlas stays in rest space.
def sculpt(x,y,z):
    a = abs(x)
    h = 1 if x>0 else -1
    mask = smooth(.52,.70,z)*smooth(.327,.254,a)*smooth(2.36,2.195,y)
    cheek = pad((a-.192)*12,(y-1.946-.16*(a-.17)-h*.005)*19)
    hollow = pad((a-.221)*16,(y-1.855+.24*(a-.19))*14)
    brow = pad((a-.108)*10,(y-2.11-.19*(a-.09)-.006*h)*23)
    orbital = pad((a-.146)*16,(y-2.007-.65*(a-.146)**2)*42)
    bag = pad((a-.139)*14,(y-1.979-1.4*(a-.139)**2)*55)
    fold = a-.080-.49*(1.853-y)+.004*h
    groove = pad(fold*85,(y-1.839)*16)
    jowl = pad((fold-.030)*38,(y-1.834)*14)
    radix = pad((x-.006)*30,(y-2.033)*14)
    arch = pad((a-.033-.16*(y-2.09))*102,(y-2.135)*18)
    nose = pad(x*23,(y-1.905)*14)*smooth(.79,.89,z)
    bridge = pad(x*28,(y-1.986)*13)
    tip = pad((a-.050)*55,(y-1.88)*42)*smooth(.77,.87,z)
    lip = pad(x*11,(y-1.724)*62)*smooth(.765,.790,z)
    lip_top = pad((a-.030)*45,(y-1.762)*85)*smooth(.79,.82,z)
    around_eye = smooth(.017,.052,abs(y-2.043)) if .055<a<.223 else 1.0
    jawline = pad((a-.179)*11,(y-1.668)*12)
    # Keep the lid margins and the corneal shell exactly registered.
    f = mask * (1-(1-around_eye)*smooth(.035,.069,a)*smooth(.241,.211,a))
    dx = h*(.009*cheek-.010*hollow+.005*brow+.006*jawline+.004*tip)+.006*bridge-.004*nose+.002*jowl
    dy = .006*cheek-.006*hollow-.005*bag+.009*h*brow-.005*tip-.012*nose-.003*lip+.002*lip_top
    dz = .015*cheek-.021*hollow+.018*brow-.008*orbital+.009*bag-.008*groove+.010*jowl
    dz += .011*nose+.006*bridge-.009*radix-.006*arch+.007*tip+.008*lip+.005*lip_top
    return Vector(xyz(dx*f,dy*f,dz*f))


def hinge(x,y,z):
    # The actual separation is above the painted centre. The two inner
    # loops are only 0.001 apart. Keep them on opposite sides of the bind.
    a=abs(x)
    seam=1.7471+.0026*exp(-((a-.043)*45)**2)-.005*smooth(.055,.096,a)
    lip=smooth(seam+.00048,seam-.00048,y)
    cheek=smooth(1.82,1.59,y)
    blend=smooth(.049,.110,a)
    wt=(lip*(1-blend)+cheek*blend)*smooth(.302,.180,a)*smooth(.43,.662,z)
    return round(255*wt)


import base64
import zlib
import io
out=io.BytesIO()
weights=[]
for vertex in mesh.vertices:
    x,y,z=godot(vertex.co)
    weights.append(hinge(x,y,z))
    vertex.co+=sculpt(x,y,z)
mesh.update()
jaw=obj.vertex_groups.new(name="Mandible")
for n,w in enumerate(weights):
    if w:
        jaw.add([n],w/255,'REPLACE')
for polygon in mesh.polygons:
    polygon.use_smooth=True
for prim in face['primitives']:
    kind = doc['materials'][prim['material']]['name']
    if kind not in ('Weathered','Crease','Vermilion'):
        continue
    p = rows(prim['attributes']['POSITION'])
    records=[]
    for i,q in enumerate(p):
        ix=order[q]
        v=mesh.vertices[ix]
        delta=tuple(round((u-w)*500000) for u,w in zip(godot(v.co),q))
        if not any(delta) and not weights[ix]:
            continue
        normal=tuple(round(t*127) for t in godot(v.normal))
        records.append(struct.pack('<H3h3bB',i,*delta,*normal,weights[ix]))
    signature=hashlib.sha256(b''.join(struct.pack('<3f',*xyz0) for xyz0 in p)).digest()
    out.write(signature+struct.pack('<I',len(records))+b''.join(records))
    print(kind,len(records),'corrections')


# One curved arcade per jaw. Rounded incisal edges, deeper canines and
# uneven wear. Faces share vertices within each crown, never across teeth.
oral=[]
def surface(name,rows,tone,mobility):
    n=len(rows[0])
    vs=[xyz(*p) for row in rows for p in row]
    fs=[]
    for i in range(len(rows)-1):
        for j in range(n):
            b=i*n+j
            c=i*n+(j+1)%n
            fs.append((b,c,c+n,b+n))
    fs.extend([tuple(reversed(range(n))),tuple(range(len(vs)-n,len(vs)))])
    m=bpy.data.meshes.new(name)
    m.from_pydata(vs,[],fs)
    m.update()
    if m.polygons[0].normal.y>0:
        m.flip_normals()
    m.calc_loop_triangles()
    part=bpy.data.objects.new(name,m)
    bpy.context.scene.collection.objects.link(part)
    for pol in m.polygons:
        pol.use_smooth=True
    oral.append((m,tone,mobility))


for lower in (0,1):
    for side in (-1,1):
        edge=.00085
        for k,width in enumerate((.027,.022,.020,.018) if not lower else (.021,.020,.020,.016)):
            x=side*(edge+width/2)
            edge+=width+.00085
            y=(1.728 if lower else 1.7335)+(.0007*side if k==0 else .0021*k*(-1 if lower else 1))
            z=.758-2.25*x*x-.011*lower
            arc=[]
            for t,w in [(0,.61),(.055,.91),(.22,1),(.70,.98),(1,.71)]:
                row=[]
                for j in range(12):
                    a=2*pi*j/12
                    def power(u):
                        return math.copysign(abs(u)**.65,u)
                    dx=width*.5*w*power(sin(a))
                    dy=(-1 if lower else 1)*(.038*t+.0013*abs(sin(a))+.00065*side*sin(a))
                    dz=.008*w*power(cos(a))-.005*t-4.5*x*dx
                    row.append((x+dx,y+dy,z+dz))
                arc.append(row)
            surface(('Lower' if lower else 'Upper')+'_%s_%d'%(side,k),arc,1,lower)

for name,center,radius,tone,wt in [
    ('Tongue',(0,1.705,.692),(.076,.022,.051),2,.86),
    ('Vault',(0,1.73,.635),(.138,.093,.067),0,.40),
    ('Gingiva',(0,1.781,.709),(.102,.023,.045),3,0),
    ('GumBase',(0,1.683,.7),(.094,.023,.040),3,1)]:
    x,y,z=center
    w,h,d=radius
    arc=[]
    for i in range(11):
        a=pi*(.02+.96*i/10)
        arc.append([(x+w*sin(a)*sin(2*pi*j/24),y-h*cos(a),z+d*sin(a)*cos(2*pi*j/24)) for j in range(24)])
    surface(name,arc,tone,wt)

count=sum(len(q.vertices) for q,t,w in oral)
out.write(struct.pack('<HH',count,sum(len(q.loop_triangles) for q,t,w in oral)))
for m,tone,weight in oral:
    for v in m.vertices:
        out.write(struct.pack('<3f3bBB',*godot(v.co),*[round(127*x) for x in godot(v.normal)],tone,round(weight*255)))
offset=0
for m,tone,w in oral:
    for tri in m.loop_triangles:
        out.write(struct.pack('<3H',*[offset+i for i in reversed(tri.vertices)]))
    offset+=len(m.vertices)

payload=out.getvalue()
blob=base64.b64encode(zlib.compress(payload,9)).decode('ascii')
Path('scripts/qa/keeper_face.tres').write_text(
    '[gd_resource type="Resource" format=3]\n\n[resource]\n'
    f'metadata/expanded = {len(payload)}\nmetadata/shape = PackedByteArray("{blob}")\n')
print('Keeper face',count,'oral vertices,',len(blob),'encoded bytes')
if '--' in sys.argv:
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(sys.argv[sys.argv.index('--')+1]).resolve()))
