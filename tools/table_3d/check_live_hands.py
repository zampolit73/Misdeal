"""Blender 4.3.2: blender -b --factory-startup --python-exit-code 1 -P tools/table_3d/check_live_hands.py
Check the exported mesh against the live leather plane, excluding independent finger taps.
"""
from math import pi, sin
from pathlib import Path

import bpy
from mathutils import Quaternion

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(Path(__file__).with_name("body.glb")), bone_heuristic="BLENDER")
bones = bpy.data.objects["DealerBody"].pose.bones
for side in ("L", "R"):
    bones["Elbow" + side].location.y = -0.074
    bones["Wrist" + side].location.y = -0.169


def clearance(part, graph):
    obj = bpy.data.objects[part].evaluated_get(graph)
    return min(1.02 + 1.32 * (obj.matrix_world @ v.co).z - 1.086 for v in obj.data.vertices)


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
            for part in ("Hand", "Signets", "Sleeve"):
                gap = clearance(part + side, graph)
                lowest = min(lowest, gap)
                if gap < 0 or (part == "Hand" and index == chosen and gap > 0.015):
                    raise RuntimeError((chosen, frame, side, part, gap))
                if part == "Hand" and index != chosen and frame == 4 and gap < 0.20:
                    raise RuntimeError("Insufficient lift")
print(f"LIVE_HAND_PASS 18 poses, minimum gap {lowest:.5f}")
