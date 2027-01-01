from pathlib import Path
import subprocess,shutil
out=Path('pressure')
dst=out/'scripts/qa'
dst.mkdir(exist_ok=True,parents=True)
src=Path('scripts/qa')
for name in ['table_3d_stonework.gd','keeper_creak.gd']:shutil.copy(src/name,dst)
for name in ['pressure.gd','well.tsv']:shutil.copy(Path('tools/seat29')/name,out)
(out/'project.godot').write_text('config_version=5\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n')
for mode in ['before','after']:
 def get(name):
  f=src/('table_3d_'+name+'.gd')
  if mode=='before':return subprocess.check_output(['git','show','38890457b929038b77c6094dab992033f53ca220:'+str(f)]).decode()
  return f.read_text()
 hall=get('hall')
 stage=get('stage')
 setup="""extends Node3D
var roadside := false
var clock := 0.0
var menu_view := true
class LoadPose:
	var rig := Skeleton3D.new()
	var chest := 0
var body_study := LoadPose.new()
"""
 s=setup+hall[hall.index('const SeatMesh'):hall.index('func _candle')].replace('func _build_throne','func _castle')
 s+=stage[stage.index('var _chair_finish'):stage.index('func _update_castle')]
 (out/(mode+'.gd')).write_text(s)
