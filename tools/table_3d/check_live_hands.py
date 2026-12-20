"""Blender 4.3.2: blender -b --factory-startup --python-exit-code 1 -P tools/table_3d/check_live_hands.py
Check the exported mesh against the live leather plane, including a separate idle tap cycle.
"""
from math import isfinite, pi, sin
from pathlib import Path

import bpy
from mathutils import Quaternion
from mathutils.bvhtree import BVHTree

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(Path(__file__).with_name("body.glb")), bone_heuristic="BLENDER")
rig = bpy.data.objects["DealerBody"]
bones = rig.pose.bones
# The Blender importer adds an Icosphere as the bone display shape.
# Check only the skinned mesh nodes on the exported dealer.
parts = [obj for obj in rig.children if obj.type == "MESH"]
if len(bones) != 25 or len(parts) != 10:
    raise RuntimeError("Unexpected dealer skeleton or mesh count")
vertices = 0
for obj in parts:
    if obj.find_armature() != rig or not obj.data.uv_layers:
        raise RuntimeError(("Missing skin or UVs", obj.name))
    if obj.name in ("Cowl", "SleeveL", "SleeveR", "Mantlet", "Mantle"):
        mats={m.name:m for m in obj.data.materials}
        trim=mats["Oxblood" if obj.name in ("Cowl","Mantlet") else "Madder"]
        art=next(n.image for n in trim.node_tree.nodes if n.type=="TEX_IMAGE")
        if tuple(art.size)!=(1024,512):
            raise RuntimeError(("Missing trim repeat",obj.name))
        if obj.name=="Mantlet":
            for name in ("GarnetClasp","PatinatedBrassClasp","BlackSilver"):
                if name not in mats:
                    raise RuntimeError(("Missing clasp",name))
            # All rigid fasteners must follow the chest, including the recessed pins.
            group=obj.vertex_groups["Chest"]
            for poly in obj.data.polygons:
                mat=obj.data.materials[poly.material_index]
                if mat.name in ("GarnetClasp","PatinatedBrassClasp","BlackSilver"):
                    if any(group.weight(i)<.999 for i in poly.vertices):
                        raise RuntimeError("Detached collar hardware")
        print("GARMENT_PASS",obj.name)
    if obj.name == "Visage":
        # Count continuous strips and verify root-to-tip coordinates.
        groom = next(i for i,m in enumerate(obj.data.materials) if m.name=="Filament")
        strands = [poly for poly in obj.data.polygons if poly.material_index == groom]
        root_count = tip_count = 0
        for poly in strands:
            ts = [obj.data.uv_layers[0].data[j].uv.y for j in poly.loop_indices]
            root_count += sum(y>.9999 for y in ts)==2
            tip_count += sum(y<.0001 for y in ts)==2
        if root_count!=656 or tip_count!=656:
            raise RuntimeError(("Truncated hair sections",root_count,tip_count))
        print("GROOM_PASS",root_count,"strips",len(strands),"triangles")
        if len(obj.data.uv_layers) != 2:
            raise RuntimeError("Expected separate complexion and rest-space UVs")
        textured = {m.name for m in obj.data.materials if any(
            n.type == 'TEX_IMAGE' and n.image and n.image.size[0] > 0
            for n in m.node_tree.nodes)}
        if textured != {"Weathered", "Vermilion", "IronGrey", "Charcoal", "Silver"}:
            raise RuntimeError(("Missing embedded portrait textures", textured))
    if obj.name.startswith("Hand"):
        if len(obj.data.uv_layers) != 1:
            raise RuntimeError(("Ambiguous hand UV", obj.name))
        for loop in obj.data.loops:
            uv = obj.data.uv_layers[0].data[loop.index].uv
            point = obj.data.vertices[loop.vertex_index].co
            z = 1.30 + 1 - uv.y
            u = max(0, min(1, (z - 1.46) / .265))
            x = 1.33 + uv.x
            x += ((x - 1.724) * .148 + .063) * u * u * (3 - 2 * u)
            if abs(abs(point.x) - x) > .0001 or abs(-point.y - z - max(0,z-1.46)*.056) > .0001:
                raise RuntimeError(("Rest UV mismatch", obj.name, loop.index))
        if len(obj.data.vertices) < 6000:
            raise RuntimeError(("Missing refined palm", obj.name))
        # All four fingers have distinct tap controls. A missing or empty
        # group would otherwise slip through the height-only clearance check.
        for digit in range(4):
            name="Digit"+obj.name[-1]+str(digit)
            key=obj.vertex_groups[name].index
            tips=[v for v in obj.data.vertices if any(
                g.group==key and g.weight>.99 for g in v.groups)]
            if len(tips)<50 or max(-v.co.y for v in tips)<2.04:
                raise RuntimeError(("Incomplete finger", name, len(tips)))
        print("HAND_REST_UV_PASS", obj.name)
    for v in obj.data.vertices:
        total = sum(g.weight for g in v.groups)
        if not isfinite(total) or abs(1 - total) > 0.0001 or len(v.groups) > 4:
            raise RuntimeError(("Invalid weights", obj.name, v.index, total))
        if not all(isfinite(x) for x in v.co):
            raise RuntimeError(("Invalid vertex", obj.name, v.index))
        vertices += 1
print(f"GLB_WEIGHT_PASS {vertices} vertices")
for side in ("L", "R"):
    bones["Elbow" + side].location.y = -0.074
    bones["Wrist" + side].location.y = -0.169
    bones["Elbow" + side].location.z = -.10 if side == "L" else .025
    bones["Wrist" + side].location.z = -.14 if side == "L" else .035


def clearance(part, graph):
    obj = bpy.data.objects[part].evaluated_get(graph)
    return min(1.02 + 1.32 * (obj.matrix_world @ v.co).z - 1.086 for v in obj.data.vertices)


# Check all vertices of the nail plates against the moving skin. The plate
# edges are deliberately seated just beneath the surface.
def check_nails(side, graph):
    skin = bpy.data.objects["Hand" + side].evaluated_get(graph)
    bands = bpy.data.objects["Signets" + side].evaluated_get(graph)
    mesh = bands.data
    horn = next(i for i,m in enumerate(mesh.materials) if m.name.startswith("Horn"))
    verts = {v for p in mesh.polygons if p.material_index == horn for v in p.vertices}
    if len(verts) != 405:
        raise RuntimeError(("Plate vertex count", side, len(verts)))
    # Detect folded skin, even if the whole palm clears the table.
    faces = [tuple(p.vertices) for p in skin.data.polygons]
    tree = BVHTree.FromPolygons([v.co for v in skin.data.vertices], faces, all_triangles=True)
    for a, b in tree.overlap(tree):
        if a < b and set(faces[a]).isdisjoint(faces[b]):
            raise RuntimeError(("Palm self-intersection", side, a, b))
    transform = skin.matrix_world.inverted() @ bands.matrix_world
    # Each ring should meet the skin of its own finger during a tap.
    gold = [transform @ v.co for v in mesh.vertices]
    bands_by_digit = [[] for _ in range(3)]
    groups = {bands.vertex_groups["Digit"+side+str(i)].index:i for i in range(3)}
    for poly in mesh.polygons:
        if mesh.materials[poly.material_index].name.startswith("PatinatedBrass"):
            digit = groups[mesh.vertices[poly.vertices[0]].groups[0].group]
            bands_by_digit[digit].append(tuple(poly.vertices))
    for digit, tris in enumerate(bands_by_digit):
        if not tris:
            raise RuntimeError(("Missing ring", side, digit))
        overlaps = tree.overlap(BVHTree.FromPolygons(gold, tris, all_triangles=True))
        target = skin.vertex_groups["Digit"+side+str(digit)].index
        if not any(any(g.group==target and g.weight>.5 for g in
                       skin.data.vertices[faces[a][0]].groups) for a,b in overlaps):
            raise RuntimeError(("Ring off its finger", side, digit))
    distances = []
    for index in verts:
        pt = transform @ mesh.vertices[index].co
        nearest, normal, _, _ = tree.find_nearest(pt)
        distances.append((pt-nearest).dot(normal))
    if min(distances) < -.004 or max(distances) > .009:
        raise RuntimeError(("Plate separation",side,min(distances),max(distances)))

lowest = 100.0
for chosen in range(2):
    for frame in range(9):
        for index, side in enumerate(("L", "R")):
            k = sin(frame * pi / 8) if chosen != index else 0.0
            sign = 1 if index == 0 else -1
            bones["Elbow" + side].rotation_quaternion = (
                Quaternion((0, 1, 0), sign * 0.14 * k) @ Quaternion((1, 0, 0), -0.19 * k))
            bones["Wrist" + side].rotation_quaternion = (
                Quaternion((1, 0, 0), 0.115 * k) @ Quaternion((0, 0, 1), sign * 0.12 * k))
        bpy.context.view_layer.update()
        graph = bpy.context.evaluated_depsgraph_get()
        for index, side in enumerate(("L", "R")):
            check_nails(side, graph)
            for part in ("Hand", "Signets", "Sleeve"):
                gap = clearance(part + side, graph)
                lowest = min(lowest, gap)
                if gap < 0 or (part == "Hand" and index == chosen and gap > 0.015):
                    raise RuntimeError((chosen, frame, side, part, gap))
                if part == "Hand" and index != chosen and frame == 4 and gap < 0.20:
                    raise RuntimeError("Insufficient lift")
for side in ("L", "R"):
    for joint in ("Elbow", "Wrist"):
        bones[joint + side].rotation_quaternion = Quaternion()
for frame in range(120):
    for index, side in enumerate(("L", "R")):
        for digit in range(4):
            phase = (frame / 24 + digit * .12 + index * 2.5) % 5
            t = min(1., abs(phase - 1.42) / .36)
            lift = 1 - t * t * (3 - 2 * t)
            bones["Digit" + side + str(digit)].rotation_quaternion = Quaternion((1, 0, 0), -.21 * lift)
    bpy.context.view_layer.update()
    graph = bpy.context.evaluated_depsgraph_get()
    for side in ("L", "R"):
        check_nails(side, graph)
        for part in ("Hand", "Signets"):
            gap = clearance(part + side, graph)
            lowest = min(lowest, gap)
            if gap < 0:
                raise RuntimeError(("idle", frame, side, part, gap))
print("RING_AND_PALM_PASS 6 bands, 2 palms, 138 pose samples")
print(f"LIVE_HAND_PASS 18 gesture samples, 120 idle samples, minimum gap {lowest:.5f}")

