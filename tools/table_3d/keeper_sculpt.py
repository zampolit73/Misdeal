"""Misdeal Keeper. Blender 4.3.2 --background --factory-startup -P tools/table_3d/keeper_sculpt.py
Build a continuous quad cage, bake the subdivision and fit separate nail shells.
Coordinates in the tables below are in the rest space of the dealer skeleton.
"""
import base64, sys, struct, zlib
from math import sin,cos,pi,exp,sqrt
from pathlib import Path
import bpy, bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree

OUT=Path(__file__).resolve().parents[2]/'scripts/qa/keeper_cast.tres'
bpy.ops.wm.read_factory_settings(use_empty=True)
def mix(a,b,t): return a+(b-a)*t
def smooth(a,b,t):
    t=min(1,max(0,(t-a)/(b-a)))
    return t*t*(3-2*t)
def gauss(t):return exp(-t*t)
def xyz(p):return Vector((p[0],-p[2],p[1]))
def engine(p):return Vector((p.x,p.z,-p.y))
def new(name,pts,faces):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata([xyz(p) for p in pts],[],faces)
    mesh.update()
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    return obj

verts=[]; faces=[]; labels=[]
def add(p,id=-1,t=0):
    verts.append(p);labels.append((id,t))
    return len(verts)-1
def link(a,b):
    assert len(a)==len(b)
    for k in range(len(a)):
        faces.append((a[k-1],a[k],b[k],b[k-1]))
# z, radial and ulnar borders, heel, dorsal height. The cuff closes behind
# the embroidered lining. Keep the metacarpal heads on a shallow arc.
rows=[
(1.11,1.581,1.777,.346,.520),(1.24,1.578,1.786,.354,.519),
(1.326,1.590,1.805,.363,.510),(1.362,1.592,1.815,.367,.507),
(1.392,1.588,1.835,.362,.515),(1.45,1.555,1.865,.342,.520),
(1.498,1.532,1.885,.330,.518),(1.55,1.521,1.906,.333,.522),
(1.605,1.521,1.930,.345,.532),(1.661,1.535,1.956,.360,.545),
(1.711,1.552,1.978,.375,.556),(1.754,1.566,1.998,.384,.547),
(1.796,1.571,2.008,.395,.527)]
palm=[]
for row,(z,lo,hi,bot,top) in enumerate(rows):
    a=[];b=[]
    for j in range(17):
        u=j/16
        taper=smooth(1.55,1.79,z)
        q=mix(0.5-0.5*cos(pi*(.07+.86*u)),u,taper)
        x=mix(lo,hi,q)
        d=abs(2*q-1)
        roundness=mix(sqrt(max(.0,1-d*d)),1-.23*d*d,taper)
        height=(top-bot)*.5*roundness
        y=(top+bot)*.5-.018*u*taper
        tendon=sin(j*pi/4)**2
        ridge=(.008*gauss((z-1.6)/.17)+.016*gauss((z-1.73)/.043))*tendon
        zz=z+taper*(.009*sin(u*4)-.013*u*u)
        a.append(add((x,y+height+ridge,zz)))
        b.append(add((x,y-height-.011*taper*cos(u*pi*2),zz)))
    left=add((lo-.005,(top+bot)*.5,z))
    right=add((hi+.004,(top+bot)*.5-.018*taper,zz))
    loop=a+[right]+b[::-1]+[left]
    if row:
        prior=palm[-1][0]
        for j in range(36):
            if 6<row<=10 and j in [34,35]:continue
            k=(j+1)%36
            faces.append((prior[j],prior[k],loop[k],loop[j]))
    else:faces.append(loop[::-1])
    palm.append((loop,a,b,left,right))
# Remove four unused vertices along the web when compacting the cage.
_,a,b,left,right=palm[-1]
web=[left]+[add(tuple((x+y)/2 for x,y in zip(verts[a[j]],verts[b[j]]))) for j in [4,8,12]]+[right]
lengths=[.419,.454,.409,.328]
ends=[2.247,2.303,2.246,2.142]
bases=[1.619,1.733,1.848,1.962]
tips=[1.576,1.715,1.855,1.985]
def finger_axis(i,f):
    return mix(bases[i],tips[i],smooth(.172,.98,f))
def depth(i,f):return 1.753568+1.056*lengths[i]*f+[.042,.066,.053,.031][i]*smooth(.325,.89,f)
def grow(start,profiles,i):
    prev=start
    for t,x,y,z,w,h,ang in profiles:
        ring=[]
        for k in range(12):
            phi=(k-2)*pi/6
            lateral=sin(phi)*w
            radial=cos(phi)*h
            if radial<0: radial*=1.0+.11*sin(phi)**2
            ring.append(add((x+lateral*cos(ang),y+radial,z+lateral*sin(ang)),i,t))
        link(prev,ring);prev=ring
    faces.append(prev)
# Dorsal and palmar section heights vary independently. Support loops control
# the middle and distal folds, the hyponychium and the rounded fingertip.
sections=[(.16,.467,.051,.061),(.219,.466,.047,.054),(.29,.462,.046,.052),
 (.352,.458,.043,.049),(.405,.453,.043,.049),(.456,.442,.046,.051),
 (.482,.436,.046,.050),(.517,.424,.044,.047),(.604,.398,.041,.045),
 (.683,.379,.039,.043),(.734,.367,.040,.043),(.771,.359,.039,.041),
 (.818,.349,.037,.039),(.87,.341,.036,.038),(.924,.334,.036,.036),
 (.958,.330,.033,.032),(.98,.330,.029,.028),(.999,.331,.021,.020),(1.009,.331,.009,.009)]
for i in range(4):
    j=4*i
    start=a[j:j+5]+[web[i+1]]+b[j:j+5][::-1]+[web[i]]
    profile=[]
    for f,y,w,h in sections:
        weight=[1.03,1.02,.962,.84][i]
        shank=gauss((f-.28)/.13)
        if i==3:weight+=.061*shank
        h*=weight
        y+=([.004,.003,-.002,-.004][i])*(1-smooth(.34,.85,f))
        y+=max(.0,.2985+h*.955-y)
        z=depth(i,f)
        profile.append((f,finger_axis(i,f),y,z,w*weight,h,0))
    grow(start,profile,i)
# The thumb emerges from the radial border, opposed to the index. Its
# topology shares all twelve vertices of the first web rather than a seam.
start=[palm[r][1][0] for r in range(6,11)]+[palm[10][3]]+[palm[r][2][0] for r in range(10,5,-1)]+[palm[6][3]]
grow(start,[
(.10,1.503,.418,1.633,.102,.087,1.18),(.20,1.477,.418,1.678,.079,.077,.91),
(.32,1.457,.413,1.724,.063,.071,.66),(.43,1.444,.399,1.763,.056,.063,.49),
(.52,1.435,.389,1.796,.052,.059,.42),(.58,1.428,.381,1.815,.054,.059,.402),
(.64,1.421,.374,1.835,.051,.057,.375),(.72,1.415,.368,1.855,.049,.054,.35),
(.82,1.404,.359,1.889,.049,.057,.34),(.89,1.397,.354,1.913,.048,.052,.32),
(.94,1.392,.352,1.933,.042,.044,.31),(.98,1.389,.350,1.946,.032,.033,.31),
(1.,1.386,.351,1.955,.015,.017,.31)],4)
obj=new('Keeper_R',verts,faces)
mesh=obj.data
for n in range(5):
    att=mesh.attributes.new("Digit"+str(n),"FLOAT","POINT")
    for k,(i,t) in enumerate(labels):att.data[k].value=float(i==n)
bm=bmesh.new();bm.from_mesh(mesh)
bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_edges],context='VERTS')
bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
assert all(e.is_manifold for e in bm.edges)
if bm.calc_volume(signed=True)<0:bmesh.ops.reverse_faces(bm,faces=list(bm.faces))
bm.to_mesh(mesh);bm.free()
bpy.context.view_layer.objects.active=obj
obj.select_set(True)
mod=obj.modifiers.new('Articulation loops','SUBSURF')
mod.levels=1
bpy.ops.object.modifier_apply(modifier=mod.name)
print('SUBDIV',len(mesh.vertices),len(mesh.polygons))
# The five painted cage fields survive Catmull-Clark subdivision. No
# nearest-finger assignment at the web, even as the index crosses the thumb.
# Snapshot attributes before adding UV layers or groups relocates Blender data.
fields=[[v.value for v in mesh.attributes['Digit'+str(i)].data] for i in range(5)]
def sample(k):
    vals=[a[k] for a in fields]
    i=vals.index(max(vals))
    return i,vals
def parameter(i,z):
    lo,hi=0.,1.02
    for _ in range(13):
        m=(lo+hi)*.5
        if depth(i,m)<z:lo=m
        else:hi=m
    return (lo+hi)*.5
def influence(k,p):
    x,y,z=p
    i,values=sample(k)
    if i==4:
        return (0,13,smooth(1.69,1.835,z)*values[4])
    t=parameter(i,z)
    if t<.343:return (0,1+i,smooth(1.697,1.912,z))
    if t<.62:return (1+i,5+2*i,smooth(.353,.58,t))
    return (5+2*i,6+2*i,smooth(.672,.805,t))
def coordinates(k,p):
    x,y,z=p
    i,vals=sample(k)
    uv=(.394+(x-1.787)/1.148,.438+(z-1.753568)/1.056)
    if i==4:
        return (mix(uv[0],.083+(x-1.41+.36*(z-1.88))*.79,vals[4]),uv[1])
    t=parameter(i,z)
    pitch=.091+.025*min(1,3.54*t*lengths[i])
    return (mix(uv[0],.394+(i-1.5)*pitch+.81*(x-finger_axis(i,t)),vals[i]),
            mix(uv[1],.438+t*lengths[i],vals[i]))
# Per-side fit in the unmirrored bind space: half width, plate length,
# setback from tip, root arc, distal arc, lateral rake, offset, crown.
# Index is worn short by the cards, middle is long and gently convex,
# ring tapers towards the middle, little finger has a narrow hooked edge.
beds={
    'R':[(.0234,.069,.015,.013,.008, .0028,-.0012,.0033),
         (.0225,.081,.013,.015,.012,-.0014, .0008,.0038),
         (.0209,.074,.013,.014,.013,-.0031,-.0006,.0041),
         (.0166,.059,.011,.011,.012, .0023,-.0013,.0036),
         (.0283,.075,.027,.014,.010,-.0030, .0030,.0036)],
    'L':[(.0229,.066,.017,.011,.006,-.0035,.0006,.0032),
         (.0231,.079,.014,.014,.012, .0011,.0013,.0043),
         (.0204,.076,.012,.014,.011,-.0014,.0002,.0040),
         (.0169,.056,.014,.012,.009,-.0022,.0007,.0038),
         (.0272,.073,.028,.015,.012, .0029,.0032,.0041)]}
def centre(i,z):
    return 1.406-.366*(z-1.88) if i==4 else finger_axis(i,parameter(i,z))
def border(i,side):
    half,length,gap,root,lip,rake,offset,crown=beds[side][i]
    start=(1.955 if i==4 else ends[i])-gap-length
    return half,length,start,root,lip,rake,offset,crown
def margin(i,x,z,side):
    half,length,start,root,lip,rake,offset,crown=border(i,side)
    local=x-centre(i,z)
    dz=z-start-(.34*local if i==4 else 0)
    f=dz/length
    a=(x-centre(i,z)-offset-rake*(f-.5))/half
    edge=max(abs(a)-1,(root*a*a-dz)/half,(dz-length+lip*a*a)/half)
    return edge,f
def skin_field(k,v,side):
    x,y,z=engine(v.co)
    i,vals=sample(k)
    if vals[i]<.9 or z<(1.80 if i==4 else 1.90):return (1.,-1.)
    edge,f=margin(i,x,z,side)
    upper=smooth(.324,.351,y) if i!=4 else smooth(.365,.414,y)
    return (mix(1.,min(edge,1.),upper),min(1.6,max(-1.,f)))
def sculpt(k,p,side):
    x,y,z=p; i,vals=sample(k)
    u,v=coordinates(k,p)
    # Model the two wrist creases and the healed seam into the dorsal surface.
    seam=v-.355-.55*(u-.389)-.008*sin(41*u)
    back=smooth(.441,.505,y)
    y+=(side=="L")*back*(.004*gauss(seam/.014)-.002*gauss((seam-.018)/.011))*smooth(.215,.27,u)*(1-smooth(.505,.54,u))
    y-=back*.0035*sum(gauss((z-f-.009*sin(x*26))/.013) for f in [1.341,1.394])
    if i==4:
        y+=.0235*gauss((z-1.865)/.045)*smooth(.345,.418,y)
    if i!=4 and vals[i]>.95:
        t=parameter(i,z)
        d=(x-finger_axis(i,t))/.044
        y-=.0028*sum(gauss((t-t0-.017*d*d)/.018) for t0 in [.462,.497,.743])*max(0,1-d*d)*smooth(.33,.391,y)
    # Seat the translucent plate between a rounded fold at the matrix and
    # two low lateral walls. Leave the underside and ring bores untouched.
    if vals[i]>.95 and z>(1.80 if i==4 else 1.90):
        local=x-centre(i,z)
        if i!=4:
            # Broader working joint on the index, a tapered ring finger,
            # and an inward curve on the fifth finger.
            t=parameter(i,z)
            waist=gauss((t-.623)/.13)
            knuckle=gauss((t-.469)/.067)
            tuft=smooth(.74,.97,t)
            width=1+[.052,.071,.016,-.024][i]*knuckle-[.055,.084,.093,.068][i]*waist
            width+=[.003,-.012,-.041,-.052][i]*tuft
            bow=[-.002,.0016,-.0046,-.0067][i]*(1.0 if side=='L' else .76)
            x+=local*(width-1)+bow*gauss((t-.66)/.164)
            y+=smooth(.34,.425,y)*([.005,.008,.003,.004][i]*knuckle-.0026*waist)
        else:
            x-=local*.093*smooth(1.84,1.91,z)
        edge,f=margin(i,x,z,side)
        bed=smooth(-.21,.02,-edge)
        fold=gauss((edge-.055)/.176)*(1-smooth(.62,.95,f))
        # Thumb opposition and the index grip are measured at these pads.
        mask=smooth(.317,.349,y) if i!=4 else smooth(.365,.414,y)
        y+=mask*(.0024*fold-.0020*bed)
    return (x,y,z)
raw=[engine(v.co) for v in mesh.vertices]
def cast(side):
    for v,p in zip(mesh.vertices,raw):v.co=xyz(sculpt(v.index,p,side))
    mesh.update()
cast('R')
def check(m):
    m.calc_loop_triangles()
    tree=BVHTree.FromPolygons([v.co for v in m.vertices],[tuple(f.vertices) for f in m.loop_triangles],all_triangles=True)
    intersections=[(a,b) for a,b in tree.overlap(tree) if a<b and not set(m.loop_triangles[a].vertices).intersection(m.loop_triangles[b].vertices)]
    print('OVERLAPS',len(intersections))
    for a,b in intersections[:3]: print(engine(m.vertices[m.loop_triangles[a].vertices[0]].co))
    assert not intersections, "Intersecting triangles in "+m.name
    return tree
def fit_plates(side):
    tree=check(mesh)
    # Nail shells curve over the actual subdivided beds, with a tucked root,
    # a lifted centre, individual corners, a rounded lip and a closed underside.
    npts=[];nfaces=[];nuv=[];nweights=[]
    for i in range(5):
        thumb=i==4
        half,length,start,root,lip,rake,offset,rise=border(i,side)
        origin=len(npts); cols=13; rows=13
        for layer in [0,1]:
            for j in range(rows):
                f=j/(rows-1)
                for k in range(cols):
                    a=k/(cols-1)*2-1
                    # Oval proximal arch and asymmetric free edge. A tiny
                    # chip at the corner of the dealing index interrupts the lip.
                    chip=.0037*gauss((a+.5)/.19) if side=='L' and i==0 else 0
                    u=a*half*(1-.32*(1-f)**4-(.19+.03*i)*f**6)
                    z=start+f*length+mix(root,-lip,f)*(u/half)**2
                    z+=rake*(u/half)*f+(.00065*sin(6*a+i)-chip)*f**6
                    x=centre(i,z)+u+offset+rake*(f-.5)
                    if thumb:z+=.34*u
                    hit,n,_,_=tree.ray_cast(xyz((x,.65,z)),Vector((0,0,-1)),.4)
                    assert hit is not None,(i,x,z)
                    crown=.0013+rise*(1-a*a)*sin(pi*f)**.75
                    crown-=.0029*a**6+.0028*(1-f)**6
                    crown+=.00135*f**6*(1-.64*a*a)
                    q=engine(hit)+Vector((0,max(-.00175,crown) if not layer else -.0034,0))
                    npts.append(q);nuv.append(((a+1)*.5,f));nweights.append((13 if thumb else 6+2*i,0,0))
                    r=len(npts)-1
                    if j and k:
                        face=(r-cols-1,r-1,r,r-cols)
                        nfaces.append(face[::-1] if layer else face)
        boundary=list(range(cols))+[cols*j+cols-1 for j in range(1,rows)]+list(range(rows*cols-2,(rows-1)*cols-1,-1))+[cols*j for j in range(rows-2,0,-1)]
        for j,k in enumerate(boundary):
            a,b=origin+boundary[j-1],origin+k
            nfaces.append((a,b,b+cols*rows,a+cols*rows))
    nails=new('Keratin_'+side,npts,nfaces)
    check(nails.data)
    return nails,nuv,nweights
cast('L')
other,_,_=fit_plates('L')
left_skin=mesh.copy()
cast('R')
nails,nuv,nweights=fit_plates('R')
left={'skin':left_skin,'nail':other.data}
bpy.data.objects.remove(other,do_unlink=True)
# Store typed little-endian arrays as a text Godot Resource. Shared topology,
# binding and UVs, with independent positions and normals on each side.
out=['[gd_resource type="Resource" format=3]','','[resource]']
def pack(key,fmt,data):
    binary=b''.join(struct.pack('<'+fmt,*v) for v in data)
    blob=base64.b64encode(zlib.compress(binary,9)).decode()
    out.append('metadata/'+key+' = PackedByteArray("'+blob+'")')
    out.append('metadata/'+key+'_bytes = '+str(len(binary)))
for ob,prefix in [(obj,'skin'),(nails,'nail')]:
    m=ob.data;m.update();m.calc_loop_triangles()
    points=[engine(v.co) for v in m.vertices]
    norms=[engine(v.normal) for v in m.vertices]
    uv=[coordinates(k,p) for k,p in enumerate(points)] if ob==obj else nuv
    links=[influence(k,p) for k,p in enumerate(points)] if ob==obj else nweights
    layer=m.uv_layers.new(name='HandRest' if ob==obj else 'Keratin')
    for loop in m.loops:
        u,v=uv[loop.vertex_index];layer.data[loop.index].uv=(u,1-v)
    for f in m.polygons:f.use_smooth=True
    for j in range(14):
        group=ob.vertex_groups.new(name=(['Wrist']+['Digit'+str(i) for i in range(4)]+[n+str(i) for i in range(4) for n in ('Middle','Distal')]+['ThumbTip'])[j])
        for k,(a,b,f) in enumerate(links):
            w=(1-f if a==j else 0)+(f if b==j else 0)
            if w:group.add([k],w,'REPLACE')
    pack(prefix+'_pos','fff',points)
    pack(prefix+'_normal','fff',norms)
    alt=left[prefix]
    alt.update()
    if ob==obj:
        for surface,side in [(mesh,'R'),(alt,'L')]:
            folds=[skin_field(v.index,v,side) for v in surface.vertices]
            assert any(edge<0 for edge,_ in folds)
            pack('fold_'+side,'ff',folds)
    pack(prefix+'_left_pos','fff',[engine(v.co) for v in alt.vertices])
    pack(prefix+'_left_normal','fff',[engine(v.normal) for v in alt.vertices])
    pack(prefix+'_uv','ff',uv)
    pack(prefix+'_bind','BBH',[(a,b,round(f*65535)) for a,b,f in links])
    pack(prefix+'_index','iii',[list(tri.vertices)[::-1] for tri in m.loop_triangles])
    print(prefix,len(points),len(m.loop_triangles))
OUT.write_text('\n'.join(out)+'\n')
# Optional editable studio file. Mirror the bind space, not the pose.
if '--' in sys.argv:
    for ob,label,tint in [(obj,'Umber',(.255,.125,.082,1)),(nails,'Horn',(.405,.235,.159,1))]:
        mat=bpy.data.materials.new(label)
        mat.diffuse_color=tint
        ob.data.materials.append(mat)
    for side in [1,-1]:
        suffix='R' if side>0 else 'L'
        parts=[]
        for ob in (obj,nails):
            if side==1:
                parts.append(ob)
            else:
                copy=ob.copy();copy.data=ob.data.copy()
                copy.modifiers.clear()  # do not inherit the opposite armature
                alt=left['skin' if ob==obj else 'nail']
                for v in copy.data.vertices:
                    v.co=alt.vertices[v.index].co
                    v.co.x*=-1
                copy.data.flip_normals()
                copy.name=ob.name[:-1]+suffix
                bpy.context.collection.objects.link(copy)
                parts.append(copy)
        arm=bpy.data.armatures.new('KeeperRig_'+suffix)
        rig=bpy.data.objects.new(arm.name,arm)
        bpy.context.collection.objects.link(rig)
        bpy.context.view_layer.objects.active=rig
        rig.select_set(True)
        bpy.ops.object.mode_set(mode='EDIT')
        def bone(name,base,end,parent=None):
            b=arm.edit_bones.new(name)
            b.head=xyz(base);b.tail=xyz(end)
            if parent:b.parent=parent
            return b
        wrist=bone('Wrist',(side*1.7,.435,1.45),(side*1.78,.454,1.72))
        for i in range(4):
            def pivot(f,h):
                pitch=.091+.025*min(1,1.48*f)
                bend=[-.014,-.002,.01,.032][i]+side*[.003,.002,.003,.006][i]
                x=1.787+1.148*((i-1.5)*pitch+bend*smooth(.35,.91,f))
                return (side*x,.3+1.31*(h-.30),depth(i,f))
            a=pivot(.476,.423);b=pivot(.752,.366)
            root=bone('Digit'+str(i),(side*(1.787+1.148*(i-1.5)*.091),.44672,1.757792),a,wrist)
            mid=bone('Middle'+str(i),a,b,root)
            bone('Distal'+str(i),b,(side*tips[i],.331,ends[i]),mid)
        bone('ThumbTip',(side*1.458672,.39039,1.794752),(side*1.386,.351,1.955),wrist)
        bpy.ops.object.mode_set(mode='OBJECT')
        for ob in parts:
            rigmod=ob.modifiers.new('Finger articulation','ARMATURE')
            rigmod.object=rig
        rig.show_in_front=False
        arm.display_type='STICK'
    bpy.ops.object.select_all(action='DESELECT')
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(sys.argv[-1]).resolve()),compress=True)
