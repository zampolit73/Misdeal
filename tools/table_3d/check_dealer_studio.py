"""Reopen a saved dealer studio and inspect the deforming surfaces.
blender -b Wizard33_Animated.blend --python-exit-code 1 -P tools/table_3d/check_dealer_studio.py
"""
import bpy
from mathutils.bvhtree import BVHTree

scene = bpy.context.scene
rig = bpy.data.objects['DealerBody']
bones = rig.pose.bones
assert len(bones) == 25 and rig.animation_data.action
assert scene.frame_start == 1 and scene.frame_end == 120 and scene.render.fps == 24
assert {o.name for o in scene.objects if o.type == 'CAMERA'} == {
    'Face and beard', 'Signet detail', 'Seated pose'}
images = {i.name: tuple(i.size) for i in bpy.data.images if i.packed_files}
assert images == {'face.png': (1024,1536), 'brocade.png': (1254,1254),
                  'Thorn embroidery': (4096,2048)}, images
curves = [o for o in scene.objects if o.type == 'CURVE']
fiber_count = sum(len(o.data.splines) for o in curves)
assert fiber_count >= 2800, fiber_count

def surface(name, graph):
    ob = bpy.data.objects[name].evaluated_get(graph)
    verts = [ob.matrix_world @ v.co for v in ob.data.vertices]
    return ob, verts

def check_contact(side, graph):
    hand, verts = surface('Hand'+side, graph)
    faces = [tuple(p.vertices) for p in hand.data.polygons]
    tree = BVHTree.FromPolygons(verts, faces)
    if min(v.z for v in verts) < .0537:
        raise RuntimeError(('Hand through leather', side, scene.frame_current))
    for i,j in tree.overlap(tree):
        if i < j and set(faces[i]).isdisjoint(faces[j]):
            raise RuntimeError(('Hand folds through itself', side, scene.frame_current, i,j))

    bands, gold = surface('Signets'+side, graph)
    shapes = [[] for i in range(3)]
    group_index = {bands.vertex_groups['Digit'+side+str(i)].index:i for i in range(3)}
    for poly in bands.data.polygons:
        if not bands.data.materials[poly.material_index].name.startswith('PatinatedBrass'):
            continue
        v = bands.data.vertices[poly.vertices[0]]
        digit = group_index[v.groups[0].group]
        shapes[digit].append(tuple(poly.vertices))
    for i,faces in enumerate(shapes):
        # The bezel is inset into the finger. An empty intersection means
        # the ring is floating or has lost its rigid weight.
        if not faces or not tree.overlap(BVHTree.FromPolygons(gold, faces)):
            raise RuntimeError(('Detached ring', side, i, scene.frame_current))

def check_action(frame):
    scene.frame_set(frame)
    graph = bpy.context.evaluated_depsgraph_get()
    if frame == 49:
        assert bones['LidL'].location.y < -.04
    if frame == 13:
        assert abs(bones['IrisL'].location.x)/.012 > abs(bones['Head'].rotation_quaternion.to_euler().y)/.17
    if frame in (32,78):
        assert abs(bones['Head'].rotation_quaternion.to_euler().y) > .15
    for ob in curves:
        b = bones[ob.parent_bone]
        expected = rig.matrix_world @ b.matrix @ b.bone.matrix_local.inverted()
        assert (ob.matrix_world.translation-expected.translation).length < .0001
    for side in ('L','R'):
        check_contact(side, graph)

for frame in range(1,121):
    check_action(frame)
scene.frame_set(1)
print('STUDIO_CONTACT_PASS', 120, 'frames,', fiber_count, 'fibers,', len(images), 'packed sources')
