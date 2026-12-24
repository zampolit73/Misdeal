"""Original Misdeal tabletop studies. Run inside finish.py with Blender 4."""
from pathlib import Path
import json
from math import pi, sin, cos
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree


def build(scene, finish):
    mods={}
    sets=[]
    def group(name,x,y):
        nonlocal collection,origin
        origin=Vector((x,y,0))
        collection=bpy.data.collections.new(name)
        scene.collection.children.link(collection)
        collection.asset_mark()
        sets.append(collection)
    collection=origin=None

    def part(kind,key,pos,size,angle=0):
        loc=origin+Vector(pos)
        if kind=='box':
            bpy.ops.mesh.primitive_cube_add(size=1,location=loc)
        elif kind=='rim':
            bpy.ops.mesh.primitive_torus_add(major_radius=size[0],minor_radius=size[1],location=loc)
        elif kind=='ball':
            bpy.ops.mesh.primitive_uv_sphere_add(radius=.5,location=loc)
        else:
            bpy.ops.mesh.primitive_cylinder_add(vertices=64,radius=.5,depth=1,location=loc)
        obj=bpy.context.object
        obj.name=collection.name+'_'+key
        for old in list(obj.users_collection):
            old.objects.unlink(obj)
        collection.objects.link(obj)
        if kind!='rim':
            obj.scale=size
            bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
        if kind in ('box','cyl'):
            m=obj.modifiers.new('Soft edges','BEVEL')
            m.width=min(.025,min(size)*.18)
            m.segments=3
            m.harden_normals=True
        else:
            for polygon in obj.data.polygons:
                polygon.use_smooth=True
        obj.rotation_euler.z=angle
        mat=finish(key)
        obj.data.materials.append(mat)
        if key not in mods and key not in ('rune','onyx','card'):
            mods[key]=weather(mat,key)
        return obj

    group('Ledger',-1.68,.12)
    part('box','parchment',(0,0,.18),(1.32,1.84,.24))
    for z in (.035,.325):
        part('box','folio',(0,0,z),(1.46,1.94,.07))
    part('box','charred',(-.69,0,.18),(.13,1.94,.36))
    for y in [-.78,-.48,.48,.78]:
        part('box','bronze',(-.69,y,.19),(.16,.07,.38))
    for x in [-.55,.55]:
        for y in [-.81,.81]:
            part('box','old_gold',(x,y,.37),(.18,.18,.023),pi/4)
            part('ball','bronze',(x,y,.39),(.058,.058,.04))
    for radius in [.31,.36]:
        part('rim','old_gold',(0,0,.36),(radius,.012))
    part('box','bronze',(0,0,.365),(.35,.35,.025),pi/4)
    part('ball','onyx',(0,0,.387),(.24,.24,.072))

    group('Votive',0,.51)
    for z,d,h in [(.05,.94,.1),(.16,.47,.18),(.29,.69,.08),(.37,.57,.14)]:
        part('cyl','bronze',(0,0,z),(d,d,h))
        part('rim','old_gold',(0,0,z+h/2),(d/2,.018))
    part('cyl','parchment',(0,0,.99),(.48,.48,1.16))
    for i in range(13):
        h=.13+.3*(i%4)/3
        part('ball','parchment',(.23*cos(2*i),.23*sin(2*i),1.55-h/2),(.08,.08,h))
    part('cyl','charred',(0,0,1.605),(.028,.028,.11))
    part('ball','rune',(0,0,1.76),(.14,.14,.32))

    group('Reliquary',1.35,.53)
    for z,d,h,key in [(.07,1.1,.14,'bronze'),(.29,.99,.34,'charred'),(.49,1.1,.11,'bronze'),(.56,.93,.06,'old_gold')]:
        part('cyl',key,(0,0,z),(d,d,h))
        part('rim','old_gold',(0,0,z),(d/2,.021))
    for i in range(16):
        a=2*pi*i/16
        part('box','bronze',(.49*cos(a),.49*sin(a),.285),(.056,.046,.34),a)
    part('ball','onyx',(0,0,.57),(.84,.84,.25))
    part('rim','old_gold',(0,0,.63),(.38,.024))

    group('Signet',-.19,-.74)
    part('rim','bronze',(0,0,.075),(.27,.075))
    part('box','old_gold',(0,-.26,.129),(.44,.33,.13))
    part('box','onyx',(0,-.26,.194),(.37,.27,.04))
    for x in [-.045,.04,.125]:
        part('box','old_gold',(x,-.26,.216),(.019,.14,.009))
    for a in [-.54,.54]:
        part('box','old_gold',(-.124,-.26,.216),(.016,.154,.009),a)

    group('Seal',1.03,-.77)
    part('cyl','wax',(0,0,.044),(.86,.86,.088))
    part('rim','wax',(0,0,.085),(.373,.053))
    for i in range(8):
        a=pi*i/4
        part('box','old_gold',(.19*cos(a),.19*sin(a),.091),(.19,.028,.016),a)
    part('ball','onyx',(0,0,.103),(.22,.22,.063))
    bpy.context.view_layer.update()
    report=inspect(sets)
    Path('geometry.json').write_text(json.dumps(report,indent=2))
    if report['issues']:
        raise ValueError(str(report['issues']))

    # Collection instance insertion points stay on the contact plane.
    for c in sets:
        c.instance_offset=Vector((c.objects[0].location.x,c.objects[0].location.y,0))
    target=Vector((-.28,0,.32))
    def aim(o):
        o.rotation_euler=(target-o.location).to_track_quat('-Z','Y').to_euler()
    bpy.ops.object.camera_add(location=(1.35,-6,6.2))
    scene.camera=bpy.context.object
    aim(scene.camera)
    scene.camera.data.type='ORTHO'
    scene.camera.data.ortho_scale=5.59
    for xyz,col,w in [((-3,-3,4),(1,.72,.43),490),((3,2,4),(.55,.68,1),355)]:
        bpy.ops.object.light_add(type='AREA',location=xyz)
        o=bpy.context.object
        o.data.energy=w
        o.data.size=3
        o.data.color=col
        aim(o)
    scene.render.engine='CYCLES'
    scene.cycles.samples=12
    scene.cycles.use_denoising=False
    scene.render.film_transparent=True
    scene.render.resolution_x=960
    scene.render.resolution_y=600
    scene.render.resolution_percentage=100
    for i,name in enumerate(['before','after']):
        for factor in mods.values():
            factor.default_value=i
        scene.render.filepath=str(Path(name+'.png').resolve())
        bpy.ops.render.render(write_still=True)
    scene.render.filepath='//shelf.png'
    bpy.ops.wm.save_as_mainfile(filepath=str(Path('shelf.blend').resolve()),compress=True)


def weather(mat,key):
    tree=mat.node_tree
    link=tree.links.new
    def node(t,x,y):
        a=tree.nodes.new('ShaderNode'+t)
        a.location=(x,y)
        return a
    shader=tree.nodes.get('Principled BSDF')
    base=shader.inputs['Base Color']
    old=base.links[0].from_socket
    coord=node('TexCoord',-1350,-600)
    vec=node('VectorMath',-1150,-600)
    vec.operation='MULTIPLY'
    vec.inputs[1].default_value=(3,85,11)
    link(coord.outputs['Generated'],vec.inputs[0])
    marks=node('TexNoise',-920,-600)
    link(vec.outputs[0],marks.inputs[0])
    grain=node('TexNoise',-920,-950)
    link(coord.outputs['Generated'],grain.inputs[0])
    mask=node('ValToRGB',-675,-700)
    mask.color_ramp.elements[0].position=.39
    mask.color_ramp.elements[1].position=.69
    mask.color_ramp.elements[0].color=(.009,.006,.005,1)
    mask.color_ramp.elements[1].color=(.045,.145,.11,1) if key in ('bronze','old_gold') else (.19,.08,.025,1)
    link(grain.outputs[0],mask.inputs[0])
    scratches=node('Math',-680,-410)
    scratches.operation='GREATER_THAN'
    scratches.inputs[1].default_value=.69
    link(marks.outputs[0],scratches.inputs[0])
    tint=node('MixRGB',-370,-700)
    link(scratches.outputs[0],tint.inputs[0])
    link(mask.outputs[0],tint.inputs[1])
    tint.inputs[2].default_value=(.8,.53,.25,1)
    amount=node('Value',-380,-1130)
    amount.label='Age 0–1'
    amount.name='Age'
    power=node('Math',-155,-850)
    power.operation='MULTIPLY'
    power.inputs[1].default_value=.56 if key!='parchment' else .27
    link(amount.outputs[0],power.inputs[0])
    mix=node('MixRGB',-110,-540)
    link(power.outputs[0],mix.inputs[0])
    link(old,mix.inputs[1])
    link(tint.outputs[0],mix.inputs[2])
    link(mix.outputs[0],base)
    return amount.outputs[0]


def inspect(sets):
    graph=bpy.context.evaluated_depsgraph_get()
    issues=[]
    groups={}
    trees={}
    for c in sets:
        pts,faces=[],[]
        for obj in c.objects:
            if obj.type!='MESH':
                continue
            ev=obj.evaluated_get(graph)
            mesh=ev.to_mesh()
            if not mesh.uv_layers.active:
                issues.append([obj.name,'missing UV'])
            start=len(pts)
            pts.extend(ev.matrix_world@v.co for v in mesh.vertices)
            faces.extend(tuple(start+i for i in f.vertices) for f in mesh.polygons)
            ev.to_mesh_clear()
        if not pts:
            continue
        floor=min(p.z for p in pts)
        if abs(floor)>.002:
            issues.append([c.name,'floating' if floor>0 else 'below floor'])
        tree=BVHTree.FromPolygons(pts,faces)
        for name,other in trees.items():
            if tree.overlap(other):
                issues.append([name,c.name,'surface intersection'])
        trees[c.name]=tree
        groups[c.name]=dict(floor=floor,triangles=sum(len(f)-2 for f in faces))
    return dict(groups=groups,issues=issues)
