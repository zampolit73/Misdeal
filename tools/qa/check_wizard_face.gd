extends SceneTree
## Debug Godot. Require the PASS marker and check for script errors as in check_drape.gd.
## Covers the speech input separately from the rendered campaign.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var actor := preload("res://scripts/qa/dealer_body.gd").new()
	root.add_child(actor)
	assert(actor.mount())
	assert(actor.check_motion())
	var rig := actor.rig
	var ink := ShaderMaterial.new()
	ink.shader = Shader.new()
	ink.shader.code = "shader_type spatial; uniform sampler2D portrait;"
	actor.reveal_head(ink)
	_check_groom(actor)
	var inside := rig.get_node("OralCavity") as MeshInstance3D
	assert(inside!=null and inside.mesh.get_surface_count()==1)
	var jaw: int = actor.performance.jaw
	var v: Array=inside.mesh.surface_get_arrays(0)
	var pos: PackedVector3Array=v[Mesh.ARRAY_VERTEX]
	assert(pos.size()==2016)
	var sums: Array[int] = []
	for i in 3:
		var data: Array=actor.portrait.mesh.surface_get_arrays(i)
		var w: PackedFloat32Array=data[Mesh.ARRAY_WEIGHTS]
		var bones: PackedInt32Array=data[Mesh.ARRAY_BONES]
		var count:=0
		for j in int(w.size()/4.0):
			var n:int=j*4
			assert(absf(w[n]+w[n+1]+w[n+2]+w[n+3]-1.0)<0.0001)
			if bones[n+1]==actor.portrait.skin.get_bind_count()-1 and w[n+1]>0:
				count+=1
		sums.append(count)
		assert(count>0)
	print("Skin vertices driven by jaw ",sums)
	var rest:=rig.get_bone_global_rest(jaw)
	var a:=0.0
	for fps: int in [24,30,60,120]:
		var dt:=1.0/fps
		var left := rig.get_bone_global_pose(actor.wrists[0]).origin
		actor.say("")
		actor.act(0.5,true,false)
		actor.say("Одну карту сыграешь. Другую я сброшу.")
		var peak:=0.0
		var travel:=0.0
		for j in fps*5:
			a+=dt
			actor.act(dt,true,false)
			actor.aim(0.16*sin(a),0.028*cos(a))
			actor.pose(a,-1,0.0)
			rig.force_update_all_bone_transforms()
			var angle:=rig.get_bone_pose_rotation(jaw).get_angle()
			assert(is_finite(angle) and angle<=0.125)
			peak=maxf(peak,angle)
			var relative:=rig.get_bone_global_rest(actor.head)*rig.get_bone_global_pose(actor.head).affine_inverse()*rig.get_bone_global_pose(jaw)*rest.affine_inverse()
			travel=maxf(travel,(pos[480]-relative*pos[480]).y)
		print("Speech Hz ",fps," peak ",peak," drop ",travel," closed ",rig.get_bone_pose_rotation(jaw).get_angle())
		assert(peak>0.06 and travel>0.020 and rig.get_bone_pose_rotation(jaw).get_angle()<0.001)
		assert(rig.get_bone_global_pose(actor.wrists[0]).origin.distance_to(left)<0.00001)
	for cue: String in actor.EXPRESSION_KEYS:
		actor.react_to(cue)
		for i in 24:
			a+=1.0/24.0
			actor.act(1.0/24.0,true,false)
			actor.pose(a,-1,0.0)
			assert(actor.mouth_pose.is_finite() and rig.get_bone_pose(jaw).is_finite())
	actor.set_viseme(1,0.8)
	actor.act(0.5,true,false)
	actor.pose(a+0.5,-1,0)
	assert(rig.get_bone_pose_rotation(jaw).get_angle()>0.12)
	actor.set_viseme(-1,0)
	actor.act(0.5,true,false)
	actor.pose(a+1,-1,0)
	assert(rig.get_bone_pose_rotation(jaw).get_angle()<0.001)
	print("WIZARD_2_ARTICULATION_PASS ",actor.EXPRESSION_KEYS.size())
	actor.free()
	quit()


func _check_groom(actor) -> void:
	var surface: ArrayMesh = actor.portrait.mesh
	var handles := 0
	var point_count := 0
	for s in surface.get_surface_count():
		var material := surface.surface_get_material(s).resource_name
		if material not in ["IronGrey","Charcoal","Silver","Filament"]:
			continue
		var data := surface.surface_get_arrays(s)
		var vertices: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var rest: PackedVector2Array = data[Mesh.ARRAY_TEX_UV2]
		var joints: PackedInt32Array = data[Mesh.ARRAY_BONES]
		for i in vertices.size():
			assert(vertices[i].is_finite())
			var xy := Vector2(rest[i].x-0.5,3.0*(1.0-rest[i].y))
			var delta := Vector2(vertices[i].x,vertices[i].y)-xy
			assert(delta.length()<0.17)
			if joints[4*i]==actor.head and xy.y<1.89 and material=="Filament":
				if absf(xy.x)<0.037:
					assert(delta.length()<0.0001)
				if delta.length()>0.0001:
					handles+=1
		point_count+=vertices.size()
	assert(handles>2400 and handles<3536)
	for node in ["ChinBundles","BrowFibres"]:
		var patch := actor.rig.get_node(node) as MeshInstance3D
		var v: PackedVector3Array = patch.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		assert(v.size()==(18642 if node=="ChinBundles" else 4272))
		for point in v:
			assert(point.is_finite())
	print("WIZARD_2_GROOM_PASS hair=",point_count," swept=",handles)
