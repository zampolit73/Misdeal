"""Costume construction for dealer_body.py. All coordinates are in the bind pose."""
from math import sin, cos, pi, tau, sqrt
from mathutils import Vector
from mathutils.bvhtree import BVHTree
import bpy
import numpy as np


def jacquard(width=1024):
    """Weave a symmetrical two-to-one repeat. Red silk, gold leaf and couching."""
    height=width//2
    Y,X=np.mgrid[:height,:width].astype(np.float32)
    X=(X+.5)/height-1
    Y=(Y+.5)/height-.5
    u,v=np.abs(X),np.abs(Y)
    gold=np.zeros_like(u)
    silk=np.zeros_like(u)
    # Draw variable-width Bezier strokes in one quadrant. Use distance to
    # the thread axis for the rounded surface, then reflect the entire repeat.
    def stitch(layer,pts,r1,r2=None,relief=1.):
        if r2 is None:r2=r1
        a,b,c,d=pts
        count=max(6,int(height*1.48*sum(np.hypot(i[0]-j[0],i[1]-j[1])
                            for i,j in zip(pts,pts[1:]))))
        for step in range(count+1):
            t=step/count
            s=1-t
            x,y=[s*s*s*k+3*s*s*t*l+3*s*t*t*m+t*t*t*n for k,l,m,n in zip(a,b,c,d)]
            h=(r1*s+r2*t)*height
            px,py=(1+x)*height-.5,(.5+y)*height-.5
            x0,x1=max(width//2,int(px-h)),min(width,int(px+h+2))
            y0,y1=max(height//2,int(py-h)),min(height,int(py+h+2))
            if x0>=x1 or y0>=y1:continue
            bnd=layer[y0:y1,x0:x1]
            dsq=(np.arange(x0,x1)-px)**2+(np.arange(y0,y1)[:,None]-py)**2
            np.maximum(bnd,relief*np.maximum(0,1-dsq/max(.28,h*h))**.53,out=bnd)
    def vine(pts,r,w,layer=gold):
        stitch(layer,pts,r,w)
    vine([(0,.361),(.197,.332),(.248,.026),(.485,.018)],.013,.009)
    vine([(0,.321),(.174,.269),(.230,.003),(.438,.001)],.007,.004)
    vine([(.485,.018),(.670,.001),(.731,.232),(.612,.277)],.009,.014)
    vine([(.612,.277),(.466,.329),(.444,.144),(.55,.136)],.014,.007)
    vine([(.55,.136),(.611,.13),(.610,.212),(.567,.194)],.007,.015)
    vine([(.38,.076),(.33,.207),(.437,.306),(.48,.336)],.005,.018)
    vine([(.48,.336),(.362,.338),(.301,.286),(.32,.15)],.019,.001)
    vine([(.46,.308),(.416,.287),(.36,.248),(.38,.12)],.007,.001)
    vine([(.3,.211),(.278,.296),(.196,.316),(.125,.348)],.018,.002)
    vine([(.50,.061),(.391,.071),(.376,.167),(.47,.209)],.003,.022,silk)
    vine([(.68,.164),(.775,.255),(.7,.324),(.598,.354)],.009,.004)
    vine([(.708,.26),(.782,.26),(.83,.315),(.833,.352)],.002,.014,silk)
    vine([(.708,.148),(.818,.22),(.929,.154),(1.,.323)],.007,.018)
    vine([(.69,.09),(.849,.138),(.961,.114),(1.,.222)],.004,.007)
    vine([(.77,.04),(.741,.117),(.901,.096),(.891,.016)],.001,.023,silk)
    vine([(0,.262),(.039,.164),(.194,.116),(.193,0.)],.012,.006)
    vine([(.039,.176),(.081,.068),(.102,.064),(.147,0.)],.008,.003)
    vine([(.002,.127),(.032,.065),(.061,.067),(.038,.006)],.003,.026,silk)
    vine([(.231,.057),(.248,.104),(.292,.018),(.34,.015)],.009,.002)
    for layer in [gold,silk]:
        layer[:, :width//2]=layer[:, :width//2-1:-1]
        layer[:height//2]=layer[:height//2-1:-1]
    def bead(x,y,r):
        return np.sqrt(np.maximum(0,1-((u-x)**2+(v-y)**2)/r**2))
    for x,y,r in [(0,0,.031),(.558,.190,.024),(.241,.042,.014),(.885,.262,.014),
                  (.706,.330,.009),(.309,.313,.012),(.144,.207,.009),(.958,.087,.009)]:
        gold=np.maximum(gold,bead(x,y,r))
    for rail,rad,scale in [(.474,.006,.84),(.453,.009,1.),(.391,.006,.9),(.372,.003,.52)]:
        gold=np.maximum(gold,scale*np.sqrt(np.maximum(0,1-((v-rail)/rad)**2)))
    braid=np.abs(v-.421-.015*np.sin(2*pi*X*16))
    gold=np.maximum(gold,.94*np.sqrt(np.maximum(0,1-(braid/.006)**2)))
    silk=np.maximum(silk,np.clip(1-np.abs(v-.42+.015*np.sin(2*pi*X*16))/.012,0,1))
    # Diagonal plies, wear in the high spots and a dark stitched outline.
    rng=np.random.default_rng(3443)
    nap=rng.normal(0,.041,u.shape).astype(np.float32)
    threads=.83+.09*np.cos(tau*(X*151+Y*54))+.095*np.sin(tau*(X*87-Y*132))+nap
    if width>=4096:
        # Individually resolved fine silk filaments and cross-plies on the
        # studio repeat. Stay below Nyquist at 2048 texels per unit.
        threads+=.082*np.sin(tau*(X*628+Y*221+gold*1.7))
        threads+=.053*np.cos(tau*(X*104-Y*577+silk*1.9))
    cloth=(.80+.15*np.cos(v*53)+.12*np.cos(X*11*pi)+nap)[...,None]*np.array([83.,8.,16.],np.float32)
    cloth*=1-.65*(v>.369)[...,None]
    cloth+=np.exp(-((u+v*.58-.163)*53)**2)[...,None]*[58,10,7]
    cloth+=silk[...,None]*threads[...,None]*np.array([155.,22.,20.])
    wear=.96+.14*np.sin(43*X+32*Y)*np.sin(21*X-18*Y)
    crest=gold*.92+.37*(np.roll(gold,width//512,0)-np.roll(gold,-width//512,0))
    alloy=((.38+.80*crest)*threads*wear)[...,None]*np.array([211.,121.,53.],np.float32)
    amount=np.minimum(1,gold*3.5)[...,None]
    rgb=cloth*(1-amount)+amount*alloy
    tex=bpy.data.images.new("Thorn embroidery",width,height,alpha=False)
    rgba=np.ones((height,width,4),np.float32)
    rgba[:,:,:3]=np.clip(rgb/255.,0,1)
    tex.pixels.foreach_set(rgba.ravel())
    tex.update()
    tex.pack()
    return tex


def bands(name,cols,sections,tile):
    """Parameterize strips by edge length so the repeat turns with the fabric."""
    mesh=bpy.data.objects[name].data
    layer=mesh.uv_layers.active.data
    for start,end,index,repeats in sections:
        ring=[mesh.vertices[((start+end)//2)*cols+j].co for j in range(cols)]
        distance=[0.]
        for j in range(cols):
            distance.append(distance[-1]+(ring[j]-ring[(j+1)%cols]).length)
        lengths=np.zeros((cols,end-start+1))
        for j in range(cols):
            for row in range(start,end):
                a=mesh.vertices[row*cols+j].co
                b=mesh.vertices[(row+1)*cols+j].co
                lengths[j,row-start+1]=lengths[j,row-start]+(a-b).length
        lengths/=np.maximum(1.e-6,lengths[:,-1:])
        for row in range(start,end):
            for j in range(cols):
                poly=mesh.polygons[row*cols+j]
                poly.material_index=index
                for corner,li in enumerate(poly.loop_indices):
                    u=distance[j+int(corner in (1,2))]/distance[-1]
                    v=lengths[(j+int(corner in (1,2)))%cols,row-start+int(corner>1)]
                    layer[li].uv=(u*repeats+.5,v)
    # A smaller repeat on the body cloth. Preserve the seam UVs of the trim.
    for poly in mesh.polygons:
        if poly.material_index==0:
            for li in poly.loop_indices:
                uv=layer[li].uv
                uv.x*=tile[0]
                uv.y*=tile[1]

def closures(make_material,bind,xyz):
    """Rigid double morse pinned to the upper chest, with two courses of links."""
    brass=make_material('PatinatedBrassClasp',(.38,.168,.046),.78)
    gemstone=make_material('GarnetClasp',(.275,.0045,.009),.26)
    oxide=make_material('BlackSilver',(.029,.015,.012),.59)
    pos,faces,indices=[],[],[]
    def strips(rings,mat,closed=True):
        start=len(pos)
        n=len(rings[0])
        for row in rings:pos.extend(row)
        for i in range(len(rings)-(0 if closed else 1)):
            for j in range(n):
                a=start+i*n
                b=start+((i+1)%len(rings))*n
                k=(j+1)%n
                faces.append((a+j,a+k,b+k,b+j))
                indices.append(mat)
    def wire(path,radius,normal,mat=0,res=5):
        rings=[]
        for i,p in enumerate(path):
            axis=(path[(i+1)%len(path)]-path[i-1]).normalized()
            tangent=axis.cross(normal).normalized()
            rings.append([p+radius*(normal*cos(tau*j/res)+tangent*sin(tau*j/res)) for j in range(res)])
        strips(rings,mat)
    trees=[]
    for part in ['Mantlet','SleeveL','SleeveR','Mantle','Cowl']:
        mesh=bpy.data.objects[part].data
        trees.append(BVHTree.FromPolygons([v.co for v in mesh.vertices],[tuple(p.vertices) for p in mesh.polygons]))
    def skin(x,h):
        hits=[t.ray_cast(xyz((x,h,1.8)),Vector((0,1,0)),2.)[0] for t in trees]
        return max((-p.y for p in hits if p is not None),default=.425)
    eyelets=[]
    for sign in (-1,1):
        x,h=.705*sign,1.428
        z=max(skin(x+dx,h+dy) for dx in (-.078,0,.078) for dy in (-.072,0,.072))
        z=min(.66,max(z,.574))
        center=xyz((x,h,z+.048))
        N=Vector((sign*.25,-1.,.31)).normalized()
        A=Vector((1.,sign*.25,0.)).normalized()
        B=N.cross(A).normalized()
        def at(u,v,offset):
            return center+u*A+v*B+offset*N
        def point(a,r,d):
            return at(r*cos(a),r*sin(a),d)
        def jewel(u,v,r,d,m,segments=10):
            rings=[]
            for height,scale in [(-.42,.16),(-.16,.89),(.08,1.),(.58,.62),(.63,.009)]:
                rings.append([at(u+r*scale*cos(tau*i/segments),v+r*scale*sin(tau*i/segments),d+r*height) for i in range(segments)])
            strips(rings,m,False)
        # Deep shank through the cloth, fluted back plate, rolled bezel.
        rings=[]
        for r,d,flute in [(.001,-.322,0),(.075,-.275,0),(.09,-.036,.012),
                          (.112,-.023,.017),(.112,.002,.017),(.098,.015,.01),(.001,.022,0)]:
            rings.append([point(tau*i/64,r+flute*cos(8*tau*i/64),d) for i in range(64)])
        strips(rings,2,False)
        for radius,depth,rad,flute in [(.113,.005,.006,.017),(.091,.015,.004,0),
                                         (.053,.028,.007,0),(.043,.035,.003,0)]:
            wire([point(tau*i/64,radius+flute*cos(8*tau*i/64),depth) for i in range(64)],rad,N)
        jewel(0,0,.043,.039,1,12)
        for i in range(8):
            a=i*pi/4
            path=[]
            for k in range(14):
                t=tau*k/14
                r=.089+.036*cos(t)
                path.append(point(a+.185*sin(t)*(1-.45*cos(t)),r,.023+.009*sin(t)**2))
            wire(path,.0043,N)
            jewel(.092*cos(a),.092*sin(a),.011,.022,0 if i%2 else 1,7)
            jewel(.045*cos(a),.045*sin(a),.006,.042,0,6)
        # End links share these holes with the clasps.
        eyelets.append(at(-sign*.078,-.049,.04))
    left,right=eyelets
    for count,drop in [(35,.284),(39,.413)]:
        def chain(t):
            x=left.lerp(right,t)
            sag=(1-(2*t-1)**2)
            x.z-=drop*sag
            x.y-=(1-(2*t-1)**4)*(.994+(left.y+right.y)*.5)
            return x
        # Sample by arc length. Alternating links thread through each other.
        table=[chain(i/192) for i in range(193)]
        arc=[0.]
        for a,b in zip(table,table[1:]):arc.append(arc[-1]+(b-a).length)
        stride=arc[-1]/(count-1)
        for i in range(count):
            t=float(np.interp(i*stride,arc,np.arange(193)/192))
            C=chain(t)
            T=(chain(t+.002)-chain(t-.002)).normalized()
            H=T.cross(Vector((0,-1,0))).normalized()
            D=T.cross(H).normalized()
            angle=.31 if i%2 else -1.13
            V=H*cos(angle)+D*sin(angle)
            path=[C+T*stride*.653*cos(tau*j/12)+V*.014*sin(tau*j/12) for j in range(12)]
            wire(path,.0048,T.cross(V).normalized(),res=5)
    mesh=bpy.data.meshes.new('Morse')
    mesh.from_pydata(pos,[],faces)
    mesh.update()
    ob=bpy.data.objects.new('Morse',mesh)
    bpy.context.scene.collection.objects.link(ob)
    for m in (brass,gemstone,oxide):
        m.use_backface_culling=False
        mesh.materials.append(m)
    for f,i in zip(mesh.polygons,indices):f.material_index=i
    bind(ob,lambda vertex:{'Chest':1.})
    for f in mesh.polygons:
        if f.material_index==1:f.use_smooth=False
    # The metalwork and cape are a single skinned object for the QA loader.
    cape=bpy.data.objects["Mantlet"]
    bpy.ops.object.select_all(action='DESELECT')
    for o in [ob,cape]:o.select_set(True)
    bpy.context.view_layer.objects.active=cape
    bpy.ops.object.join()



def welt(name,cols,rows,material,bind):
    """Trace cords on the seam vertices and use their actual blended skin weights."""
    parent=bpy.data.objects[name]
    src=parent.data
    coords,faces,weights=[],[],[]
    for row,radius in rows:
        start=len(coords)
        for j in range(cols):
            idx=cols*row+j
            v=src.vertices[idx]
            axis=(src.vertices[cols*row+(j+1)%cols].co-src.vertices[cols*row+(j-1)%cols].co).normalized()
            side=axis.cross(v.normal).normalized()
            groups={parent.vertex_groups[g.group].name:g.weight for g in v.groups}
            for k in range(6):
                turn=k*pi/3
                coords.append(v.co+radius*(v.normal*cos(turn)+side*sin(turn)))
                weights.append(groups)
                a=start+j*6
                b=start+((j+1)%cols)*6
                faces.append((a+k,a+(k+1)%6,b+(k+1)%6,b+k))
    mesh=bpy.data.meshes.new('Rolled binding')
    mesh.from_pydata(coords,[],faces)
    mesh.materials.append(bpy.data.materials[material])
    mesh.update()
    obj=bpy.data.objects.new('Rolled binding',mesh)
    bpy.context.scene.collection.objects.link(obj)
    bind(obj,lambda v:weights[v.index])
    bpy.ops.object.select_all(action='DESELECT')
    for o in [obj,parent]:o.select_set(True)
    bpy.context.view_layer.objects.active=parent
    bpy.ops.object.join()


def tailor(make_material,bind,xyz,map_material):
    lace=jacquard()
    for name in ['Oxblood','Madder']:
        map_material(bpy.data.materials[name],lace)
    for suffix in ['L','R']:
        bands('Sleeve'+suffix,64,[(16,20,1,12),(44,55,1,5)],(2,2))
    bands('Cowl',96,[(6,11,1,12),(11,12,3,1)],(3,2))
    bands('Mantlet',96,[(7,10,1,9),(10,11,0,1),(11,12,2,1),(12,13,1,18)],(4,1))
    robe=bpy.data.objects['Mantle'].data
    for poly in robe.polygons:
        for li in poly.loop_indices:
            uv=robe.uv_layers[0].data[li].uv
            if poly.material_index==1:
                uv.xy=(uv.y*9.,(min(uv.x,1.-uv.x)-5/64)*64.)
            else:
                uv.xy=(uv.x*4.,uv.y*2.)
    for suffix in ['L','R']:
        welt('Sleeve'+suffix,64,[(16,.008),(20,.009),(44,.008),(55,.007)],'OldGold',bind)
    welt('Cowl',96,[(6,.007),(11,.005)],'Burnished',bind)
    welt('Mantlet',96,[(7,.008),(10,.007),(12,.007)],'Burnished',bind)
    closures(make_material,bind,xyz)

