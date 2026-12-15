"""Costume construction for dealer_body.py. All coordinates are in the bind pose."""
from math import sin, cos, pi, tau, sqrt
from mathutils import Vector
from mathutils.bvhtree import BVHTree
import bpy
import numpy as np


def jacquard(width=1024):
    """Weave a symmetrical two-to-one repeat. Card diamonds, crimson couching and fine gilt thread."""
    height=width//2
    Y,X=np.mgrid[:height,:width].astype(np.float32)
    X=(X+.5)/height-1
    Y=(Y+.5)/height-.5
    u,v=np.abs(X),np.abs(Y)
    gold=np.zeros_like(u)
    silk=np.zeros_like(u)
    # A continuous lozenge braid around a pointed ruby, flanked
    # by two forked barbs. The couched red cord is wider than the metal.
    def stroke(x,y,xx,yy,w):
        a,b=xx-x,yy-y
        t=np.clip(((u-x)*a+(v-y)*b)/(a*a+b*b),0.,1.)
        r=((u-x-t*a)**2+(v-y-t*b)**2)/(w*w)
        return np.sqrt(np.maximum(0,1.-r))
    for x,y,xx,yy,w in [(0,.352,.43,0,.022),(.235,.259,.669,.061,.016),
                         (.65,.058,1.,.34,.024),(.465,.033,.75,.024,.016),
                         (0,.235,.221,0,.019),(.346,.32,.51,.232,.015),
                         (.505,.239,.472,.303,.012),(.98,.23,.82,.10,.012)]:
        silk=np.maximum(silk,stroke(x,y,xx,yy,w))
    for x,y,xx,yy,w in [(0,.300,.35,.0,.006),(.712,.05,1.,.278,.006),
                         (0,.148,.070,0,.012),(.576,.312,.61,.25,.007),
                         (.61,.25,.658,.309,.007)]:
        gold=np.maximum(gold,stroke(x,y,xx,yy,w))
    silk=np.maximum(silk,np.sqrt(np.maximum(0.,1.-(u/.115+v/.193)**2)))
    silk=np.maximum(silk,np.maximum(0.,1.-((u-.636)**2+v**2)/.0022)**.5)
    for rail,rad,scale in [(.464,.007,.88),(.385,.006,.81)]:
        gold=np.maximum(gold,scale*np.sqrt(np.maximum(0,1-((v-rail)/rad)**2)))
    silk=np.maximum(silk,np.clip(1-np.abs(v-.423+.016*np.sin(2*pi*X*16))/.019,0,1))
    # Diagonal plies, wear in the high spots and a dark stitched outline.
    rng=np.random.default_rng(3443)
    nap=rng.normal(0,.041,u.shape).astype(np.float32)
    threads=.83+.09*np.cos(tau*(X*151+Y*54))+.095*np.sin(tau*(X*87-Y*132))+nap
    if width>=4096:
        # Individually resolved fine silk filaments and cross-plies on the
        # studio repeat. Stay below Nyquist at 2048 texels per unit.
        threads+=.082*np.sin(tau*(X*628+Y*221+gold*1.7))
        threads+=.053*np.cos(tau*(X*104-Y*577+silk*1.9))
    cloth=(.80+.15*np.cos(v*53)+.12*np.cos(X*11*pi)+nap)[...,None]*np.array([49.,3.,9.],np.float32)
    cloth*=1-.65*(v>.369)[...,None]
    cloth+=silk[...,None]*threads[...,None]*np.array([209.,26.,31.])
    wear=.96+.14*np.sin(43*X+32*Y)*np.sin(21*X-18*Y)
    crest=gold*.92+.37*(np.roll(gold,width//512,0)-np.roll(gold,-width//512,0))
    alloy=((.38+.80*crest)*threads*wear)[...,None]*np.array([196.,95.,53.],np.float32)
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
    """Paired garnet pins fitted to the shoulder cloth."""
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
    # Pin a pair of long diamond brooches directly to the shoulder folds.
    # A tapered pin extends under the convex plate. Leave the beard clear.
    for sign in (-1,1):
        x,h=.681*sign,1.413
        # A shallow support plate sits just proud of the highest local fold.
        z=max(skin(x+dx,h+dy)+sign*.32*dx+.29*dy
              for dx,dy in [(0,0),(.055,0),(-.055,0),(0,.084),(0,-.084)])
        center=xyz((x,h,z+.009))
        N=Vector((sign*.32,-1.,.29)).normalized()
        A=Vector((1.,sign*.32,0.)).normalized()
        B=N.cross(A).normalized()
        def at(u,v,d):
            return center+.85*(u*A+v*B)+d*N
        def diamond(w,h,d):
            return [at(0,h,d),at(w,0,d),at(0,-h,d),at(-w,0,d)]
        def contour(w,h,d):
            corners=diamond(w,h,d)
            return [p.lerp(corners[(i+1)%4],f)
                    for i,p in enumerate(corners) for f in [0.,.17,.5,.83]]
        strips([diamond(w,h,d) for w,h,d in [
            (.009,.012,-.178),(.043,.084,-.064),(.076,.126,-.020),
            (.076,.126,.004),(.052,.087,.019),(.002,.003,.024)]],2,False)
        for w,h,d,r in [(.074,.124,.005,.0042),(.054,.087,.018,.0024),(.033,.054,.028,.004)]:
            wire(contour(w,h,d),r,N,res=6)
        strips([diamond(.032,.054,.026),diamond(.019,.030,.043),diamond(.003,.004,.048),diamond(.001,.001,.046)],1,False)
        for k in (-1,1):
            for end in (-1,1):
                lobe=[at(k*(.036+.016*cos(tau*i/14)),end*(.044-.025*cos(tau*i/14)+.010*sin(tau*i/14)),.017) for i in range(14)]
                wire(lobe,.0025,N)
            path=[at(k*.041+.009*cos(tau*i/12),.017*sin(tau*i/12),.016) for i in range(12)]
            wire(path,.0028,N)
        for k in (-1,1):
            strips([[at(.006*cos(tau*i/8)*r,k*.079+.009*sin(tau*i/8)*r,d) for i in range(8)]
                  for r,d in [(1.,.013),(.89,.024),(.1,.029)]],0,False)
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
        bands('Sleeve'+suffix,64,[(44,55,1,6)],(2,2))
    robe=bpy.data.objects['Mantle'].data
    for poly in robe.polygons:
        for li in poly.loop_indices:
            uv=robe.uv_layers[0].data[li].uv
            if poly.material_index==1:
                uv.xy=(uv.y*9.,(min(uv.x,1.-uv.x)-5/64)*64.)
            else:
                uv.xy=(uv.x*4.,uv.y*2.)
    for suffix in ['L','R']:
        welt('Sleeve'+suffix,64,[(44,.008),(55,.007)],'OldGold',bind)
    closures(make_material,bind,xyz)

