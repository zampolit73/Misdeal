"""Render the studio action with a portrait, hand insert and wide shot.
Blender 4.3.2. Writes PNGs only. No changes saved to the scene.
blender -b Wizard31_Animated.blend --python-exit-code 1 -P tools/table_3d/render_dealer_study.py -- new_directory
"""
from pathlib import Path
import sys
import bpy
from mathutils import Vector
s=bpy.context.scene
s.render.resolution_x=896
s.render.resolution_y=560
s.render.resolution_percentage=100
s.cycles.samples=10
s.cycles.use_denoising=False
s.cycles.max_bounces=2
s.cycles.diffuse_bounces=1
s.cycles.use_adaptive_sampling=True
s.render.use_persistent_data=True
s.render.image_settings.file_format='PNG'
s.render.image_settings.color_mode='RGB'
if '--' not in sys.argv:
    raise RuntimeError('Pass a new frame directory after --')
args=sys.argv[sys.argv.index('--')+1:]
out=Path(args[0]).resolve()
out.mkdir(parents=True,exist_ok=False)
frames=[int(i) for i in args[1:]] or range(1,121)
# A three-shot study of the existing 24fps action.
for i in frames:
    if not 1<=i<=120: raise ValueError(i)
    s.frame_set(i)
    if i<=46:
        t=(i-1)/45
        obj=bpy.data.objects['Face and beard']
        obj.location=Vector((1.03-1.85*t,-3.56+.43*t,1.97+.06*t))
        target=Vector((.011,-.725,1.861))
        obj.data.lens=42.5
    elif i<=77:
        t=(i-47)/30
        obj=bpy.data.objects['Signet detail']
        obj.location=Vector((1.30+.76*t,-3.83+.16*t,1.53))
        target=Vector((1.745,-1.84,.227))
        obj.data.lens=43.5
        obj.data.dof.focus_distance=(target-obj.location).length
    else:
        t=(i-78)/42
        obj=bpy.data.objects['Seated pose']
        obj.location=Vector((-1.07+1.31*t,-6.24-2.71*t,2.46+.58*t))
        target=Vector((0,-.68,1.43-.20*t))
    obj.rotation_euler=(target-obj.location).to_track_quat('-Z','Y').to_euler()
    s.camera=obj
    s.render.filepath=str(out/('%03d.png'%i))
    bpy.ops.render.render(write_still=True)
