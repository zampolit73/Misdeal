"""Fit the CC0 MakeHuman hm08 patches to the Misdeal table rig, in Blender.
See PROVENANCE.md for upstream pins and extract.py for the mesh selection.
"""
import json
from pathlib import Path
from math import exp, sin, cos
import bpy
import numpy as np
from mathutils import Vector

BASE=json.loads(Path(__file__).with_name('hm08.json').read_text())
def smooth(a,b,t):
    t=min(1.,max(0.,(t-a)/(b-a)))
    return t*t*(3-2*t)

def warped(p,source,target):
    # Polyharmonic spline with affine precision in three dimensions.
    a=np.array(source)
    b=np.array(target)
    def basis(x):
        return np.column_stack((np.linalg.norm(x[:,None]-a,axis=-1),x,np.ones(len(x))))
    m=basis(a)
    co=np.linalg.solve(np.vstack((m,np.column_stack((m[:,-4:].T,np.zeros((4,4)))))),
                       np.vstack((b,np.zeros((4,3)))))
    return basis(p)@co

def norm(p):
    return p/np.linalg.norm(p)

def refine(points,faces):
    me=bpy.data.meshes.new("Authoring cage")
    me.from_pydata(points,[],faces)
    me.update()
    ob=bpy.data.objects.new('Authoring cage',me)
    bpy.context.scene.collection.objects.link(ob)
    bpy.context.view_layer.objects.active=ob
    mod=ob.modifiers.new("Limit surface","SUBSURF")
    mod.levels=1
    bpy.ops.object.modifier_apply(modifier=mod.name)
    pts=[v.co.copy() for v in ob.data.vertices]
    polys=[tuple(f.vertices) for f in ob.data.polygons]
    mesh=ob.data
    bpy.data.objects.remove(ob,do_unlink=True)
    bpy.data.meshes.remove(mesh)
    return pts,polys

def curl(i,t,side):
    # Splay the outer fingers past the rings. Use the same offset to
    # position the nail plates on the cage.
    return ([-.014,-.002,.010,.032][i]+side*[.003,.002,.003,.006][i])*smooth(.35,.91,t)

def palm(side,xyz):
    points,faces=BASE['hand']
    root=np.array(BASE['wrist'])
    bones=np.array(BASE['joints'])
    forward=norm(bones[2,0]-root)
    across=bones[4,0]-bones[1,0]
    across=norm(across-forward*(across@forward))
    up=np.cross(forward,across)
    frame=np.array([across,up,forward]).T
    q=(np.array(points)-root)@frame
    chain=(bones-root)@frame
    src=[]
    dst=[]
    def pin(a,b):
        src.append(a)
        dst.append(b)
    # Preserve the wrist ellipse and the transverse arch. Independent targets
    # at each phalanx spread the fingertips and flatten the four pads.
    for depth in [-.6,0,.30]:
        for x,h in [(0,0),(-.26,0),(.26,0),(0,.18),(0,-.18)]:
            pin([x,h,depth],[1.704+.435*x+.021*depth,.445+h*.434,1.342+.401*depth])
    for a,b in zip(chain[0],[(1.604,.431,1.477),(1.535,.387,1.56),
                             (1.471,.366,1.725),(1.445,.347,1.893)]):
        pin(a,b)
    for i,finger in enumerate(chain[1:]):
        length=[.419,.454,.409,.328][i]
        for j,a in enumerate(finger):
            t=[0,.495,.773,1.0][j]
            x=1.724+(i-1.5)*(.091+.025*min(1,t*1.48))
            height=[.465-.007*i,.418,.37,.342][j]
            pin(a,(x,height,1.738+length*t))
    # Stabilise the cross sections while rotating from a relaxed hand
    # to pronation. Protect the distal pads from compression by the pose.
    for i,finger in enumerate(chain):
        to=np.array(dst[15+4*i:19+4*i])
        for j in range(1,4):
            def axes(row):
                long=norm(row[min(j+1,3)]-row[j-1])
                lateral=norm(np.cross([0,1,0],long))
                return np.array([lateral,np.cross(long,lateral)])
            a=axes(finger)
            b=axes(to)
            for k in range(2):
                for sign in [-1,1]:
                    pin(finger[j]+a[k]*.075*sign,to[j]+b[k]*.075*sign*(.446 if i!=4 else .418))
    p=warped(q,src,dst)
    pts,faces=refine(p,faces)
    # Condition the contact of each pad independently. Do not flatten the nail.
    def which(x,z):
        pitch=.091+.025*min(1,max(0,(z-1.738)*3.54))
        return min(3,max(0,round((x-1.724)/pitch+1.5))) if x>1.510 else -1
    corrections={}
    for i in [-1,0,1,2,3]:
        floor=min(h for x,h,z in pts if z>1.81 and which(x,z)==i)
        corrections[i]=.2982-floor
    for k,(x,h,z) in enumerate(pts):
        i=which(x,z)
        h+=corrections[i]*smooth(1.725,1.85 if i<0 else 2.0,z)
        # Retain the raised extensor tendons, slight lateral asymmetry and
        # softer webbing towards the cuff. Match the groove phase to the UV.
        u=max(0,min(1,(z-1.36)/.38))
        tendon=0.
        for d in range(4):
            line=1.704+.02*u+(.054+.037*u)*(d-1.5)+.006*sin(10*z+d)
            tendon+=.010*exp(-((x-line)/.018)**2)
        # Tighten the wrist inside the facing. Lift the knuckles into a low
        # arcade, with each extensor pulling to its own metacarpal.
        h+=smooth(.435,.495,h)*sin(3.14159*u)*tendon*1.72
        if i>=0:
            pitch=.091+.025*min(1,max(0,(z-1.738)*3.54))
            centre=1.724+(i-1.5)*pitch+[.006,.004,.006,.0][i]
            t=(z-1.738)/[.419,.454,.409,.328][i]
            arch=smooth(.413,.468,h)*exp(-((x-centre)/.040)**2-((z-1.724+.010*i)/.057)**2)
            h+=arch*(.029-i*.0027)
            spread=smooth(.24,.46,t)
            x+=(x-centre)*spread*(.092+.14*exp(-((t-.48)/.11)**2))
            # A more pronounced curl over the middle joint. Leave all
            # points on the last pad undisturbed for the leather test.
            h+=.021*exp(-((t-.426)/.219)**2)+.006*exp(-((t-.75)/.083)**2)
            h+=.009*exp(-((t-.48)/.088)**2)*smooth(.384,.422,h)
            h+=.006*exp(-((t-.744)/.048)**2)*smooth(.344,.390,h)
            h+=.015*smooth(.354,.413,h)*smooth(1.58,1.728,z)*(1-smooth(.61,.98,t))
            x+=curl(i,t,side)
            h+=smooth(.337,.396,h)*exp(-((t-.532)/.173)**2)*[.014,.006,.003,.020][i]
            h-=smooth(.348,.38,h)*.006*exp(-((t-.662)/.091)**2)
        else:
            x-=.043*smooth(1.52,1.829,z)
            x+=(x-1.421)*.36*smooth(1.72,1.845,z)
            h+=.036*smooth(.321,.365,h)*smooth(1.51,1.74,z)
            # Round the distal thumb pad about its oblique axis. Preserve
            # contact with the leather and roll the nail to the outer side.
            pad=smooth(1.706,1.86,z)
            axis=1.426-.52*(z-1.837)
            x+=pad*((x-axis)*.23-.008+.007*smooth(.348,.390,h))
            h+=pad*smooth(.316,.368,h)*(.007-.006*exp(-((z-1.813)/.015)**2))
            z+=pad*(.010-.016*smooth(.030,.061,abs(x-axis)))
            # The distal pad is oval when viewed over the wrist. Move
            # fullness toward the inner pad without moving it through the desk.
            cap=smooth(1.82,1.906,z)
            x+=cap*(.007+(x-1.397)*.19)
            z+=cap*(.004-.011*smooth(.015,.049,abs(x-1.404)))
            h+=cap*.004*smooth(.316,.355,h)
        h+=.003*side*cos(x*26)*smooth(.40,.46,h)*smooth(1.44,1.69,z)
        pts[k]=xyz((x*side,h,z))
    # Relax small changes in the tangent field over the knuckles and webbing.
    original=np.array(pts)
    edges=np.array([(a,b) for f in faces for a,b in zip(f,f[1:]+f[:1])])
    coords=original.copy()
    mask=np.array([smooth(1.47,1.68,-p.y)*smooth(.350,.427,p.z)
                   *smooth(2.05,1.900,-p.y) for p in pts])[:,None]
    for step in range(2):
        sums=np.zeros_like(coords)
        np.add.at(sums,edges[:,0],coords[edges[:,1]])
        avg=sums/np.maximum(1,np.bincount(edges[:,0],minlength=len(pts)))[:,None]
        coords+=.52*mask*(avg-coords)
    pts=[Vector(p) for p in coords]
    return pts,[f if side>0 else f[::-1] for f in faces]

def head(xyz):
    points,faces=BASE['head']
    pts,faces=refine(points,faces)
    for i,(x,y,z) in enumerate(pts):
        # A mild forward tilt from forehead to chin. Keep the recessed orbit
        # at the original rig centre so the eye animation can lead the turn.
        a=x*.455
        b=2.044+(y-7.806)*(.436 if y<7.806 else .40)
        depth=.713+.485*(z-1.345)+.165*(2.044-b)
        u=abs(a)
        mask=smooth(.90,1.30,z)
        def bump(mx,my,rx,ry):
            return exp(-((u-mx)/rx)**2-((b-my)/ry)**2)
        # Compress the glabella, lean the nose and hollow the cheeks.
        furrow=.021+.15*(b-2.1)+.003*sin(60*b)
        relief=(.027*bump(.116,2.096,.120,.046)-.030*bump(.221,1.839,.058,.112)
                +.022*bump(.173,1.956,.097,.059)+.022*bump(.003,1.876,.056,.051)
                +.016*bump(.001,1.988,.035,.115)-.009*bump(furrow,2.15,.008,.062)
                -.014*bump(.078+.49*(1.872-b),1.808,.013,.071)
                +.010*bump(.088+.49*(1.872-b),1.810,.019,.086))
        for r in range(3):
            relief-=.0046*bump(.11,2.161+r*.029+.006*cos(36*a+r)+.18*u*u,.124,.006)
            relief-=.0042*bump(.224,2.028-.013*r+(.35-.29*r)*(u-.216),.044,.0037)
        depth+=relief*mask
        a+=.0065*bump(0.,1.89,.055,.124)*mask
        b+=mask*(.007*sin(13*a)*bump(.15,2.12,.16,.060)
                -.018*bump(.050,2.097,.081,.052)+.007*bump(.199,2.073,.056,.056)
                -.013*bump(.129,1.735,.054,.045))
        pts[i]=xyz((a,b,depth))
    return pts,faces
