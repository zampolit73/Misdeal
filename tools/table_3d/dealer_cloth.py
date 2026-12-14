"""Offline gravity settle for the Misdeal sleeves. Export only the rest positions."""
from math import pi, sin
import bpy

def settle(points,count,name):
    # Simulate a coarse control cage and transport its displacement onto
    # the dense folds. This keeps the collar, cuff and rolled piping crisp.
    assert count==64 and len(points)==64*64
    n=32
    drape=[points[i*count+j] for i in range(0,49,2) for j in range(0,count,2)]
    scene=bpy.context.scene
    mesh=bpy.data.meshes.new(name)
    rows=len(drape)//n
    faces=[]
    for i in range(rows-1):
        for j in range(n):
            a=i*n+j
            b=i*n+(j+1)%n
            faces.append((a,b,b+n,a+n))
    mesh.from_pydata(drape,[],faces)
    mesh.update()
    obj=bpy.data.objects.new(name,mesh)
    scene.collection.objects.link(obj)
    group=obj.vertex_groups.new(name='Cuff, arm and shoulder supports')
    for i in range(rows):
        # Fixed embroidered cuff, seam and armhole. Distribute the load to
        # the upper arm through pins on the dorsal ridge.
        for j in range(n):
            d=min(1.,max(0.,(i-4)/3),max(0.,(21-i)/4))
            d*=min(1.,max(0.,(.99-sin(2*pi*j/n))*1.9))
            group.add([i*n+j],1.-d,'REPLACE')
    cloth=obj.modifiers.new('Velvet','CLOTH')
    cloth.settings.quality=4
    cloth.settings.mass=.32
    cloth.settings.air_damping=4
    cloth.settings.tension_stiffness=29
    cloth.settings.compression_stiffness=25
    cloth.settings.shear_stiffness=9
    cloth.settings.bending_stiffness=.21
    cloth.settings.vertex_group_mass=group.name
    cloth.settings.pin_stiffness=1.
    cloth.collision_settings.use_collision=False
    saved=scene.frame_current
    for frame in range(1,7):
        scene.frame_set(frame)
        model=obj.evaluated_get(bpy.context.evaluated_depsgraph_get())
        settled=[v.co.copy() for v in model.data.vertices]
    offsets=[(p-q).length for p,q in zip(settled,drape)]
    print('CLOTH_SETTLE',name,len(drape),max(offsets),sum(offsets)/len(drape))
    if not (.002<max(offsets)<.32):
        raise ValueError('Invalid cloth displacement')
    if max(offsets[21*n:])>.0001:
        raise ValueError('Moved embroidered wrist')
    bpy.data.objects.remove(obj,do_unlink=True)
    bpy.data.meshes.remove(mesh)
    scene.frame_set(saved)
    delta=[p-q for p,q in zip(settled,drape)]
    result=points[:]
    for k,p in enumerate(points[:42*count]):
        row,col=divmod(k,count)
        i,j=row//2,col//2
        def interp(r):
            return delta[r*n+j].lerp(delta[r*n+(j+1)%n],(col%2)/2)
        result[k]=p+interp(i).lerp(interp(i+1),(row%2)/2)
    return result
