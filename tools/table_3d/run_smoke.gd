extends SceneTree
const BODY := preload("res://scripts/qa/dealer_body.gd")
const FABRIC := preload("res://scripts/qa/dealer_fabric.gd")
const MODEL := "res://tools/table_3d/body.glb"
class Stand extends Node3D:
	var approved_art := Image.new()

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var stage := Stand.new()
	root.add_child(stage)
	if stage.approved_art.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://assets/pixel/table/d416_clean_center/table_clean.webp")) != OK:
		quit(2)
		return
	if FileAccess.get_sha256(MODEL) != "0362d2213991c2006141fcc620e44aeba4d69f837c20786ef07b3c27f6fc58a7":
		push_error("Packaged dealer differs from the pinned QA export")
		quit(3)
		return
	var dealer := BODY.new()
	stage.add_child(dealer)
	var start := Time.get_ticks_usec()
	if not dealer.mount() or not dealer.check_motion():
		quit(4)
		return
	# Cut B adds two clasp anchors and a suspended drop to the chest.
	var chain := ["KeeperPinL","KeeperPinR","KeeperDrop"]
	var expected := 25+7+30+18+2+1
	if dealer.mantle_cut=="B":
		expected += chain.size()
		for label: String in chain:
			var anchor := dealer.rig.find_bone(label)
			if anchor<0 or dealer.rig.get_bone_parent(anchor)!=dealer.chest:
				push_error("Missing or detached chain guide: "+label)
				quit(4)
				return
	if dealer.rig.get_bone_count()!=expected:
		push_error("Unexpected dealer skeleton size")
		quit(4)
		return
	var jaw := dealer.rig.find_bone("Mandible")
	var oral := dealer.rig.get_node_or_null("OralCavity") as MeshInstance3D
	if jaw<0 or dealer.rig.get_bone_parent(jaw)!=dealer.head or jaw!=dealer.performance.jaw:
		push_error("Missing jaw attachment")
		quit(28)
		return
	if oral==null or oral.mesh.get_surface_count()!=1 or oral.mesh.surface_get_array_len(0)!=2016:
		push_error("Incomplete oral cavity")
		quit(29)
		return
	if FABRIC.GOLDWORK.get_size()!=Vector2(1024,768):
		push_error("Wrong embroidery texture in dealer pack")
		quit(30)
		return
	# The original GLB is pinned above. Verify the live finger chains independently.
	for i in 8:
		if dealer.rig.get_bone_parent(dealer.hands.middle[i])!=dealer.digits[i] or dealer.rig.get_bone_parent(dealer.hands.tips[i])!=dealer.hands.middle[i]:
			push_error("Invalid phalanx chain")
			quit(18)
			return
	var first_plates := PackedVector3Array()
	for i in 2:
		var suffix := "L" if i==0 else "R"
		var hand := dealer.rig.get_node("Hand"+suffix) as MeshInstance3D
		var rings := dealer.rig.get_node("Signets"+suffix) as MeshInstance3D
		if hand.mesh.surface_get_array_len(0)!=6066 or rings.mesh.surface_get_array_len(0)!=1690:
			push_error("Keeper cast missing from dealer pack")
			quit(21)
			return
		var ids: PackedVector2Array = rings.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]
		var plates := {}
		for id in ids:
			plates[roundi(id.x)] = true
		if plates.size()!=5 or rings.mesh.get_surface_count()!=2+i:
			push_error("Invalid nail plates or setting on "+suffix)
			quit(22)
			return
		var margin: PackedVector2Array = hand.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]
		var inside := 0
		for field in margin:
			if field.x<0.0:
				inside+=1
		if margin.size()!=6066 or inside==0:
			push_error("Missing nail bed field on "+suffix)
			quit(23)
			return
		var fitted: PackedVector3Array = rings.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		if i==0:
			first_plates = fitted
		else:
			var independent := {}
			for j in fitted.size():
				var reflected := first_plates[j]*Vector3(-1,1,1)
				if fitted[j].distance_to(reflected)>0.001:
					independent[roundi(ids[j].x)] = true
			if independent.size()!=5:
				push_error("Keeper nail shapes were mirrored")
				quit(24)
				return
		# Check the silver band on the little finger and onyx seal on the index.
		var setting := dealer.rig.find_bone("SettingL" if i==0 else "SettingR")
		if setting<0 or dealer.hands.settings.size()!=2 or dealer.hands.settings[i]!=setting or dealer.rig.get_bone_parent(setting)!=dealer.digits[3 if i==0 else 4]:
			push_error("Invalid signet axle")
			quit(20)
			return
		if i==1:
			var mount := rings.mesh.surface_get_arrays(1)
			var face := rings.mesh.surface_get_arrays(2)
			var axle := rings.skin.get_bind_count()-1
			if rings.skin.get_bind_bone(axle)!=setting or rings.mesh.surface_get_array_index_len(1)!=16272 or rings.mesh.surface_get_array_index_len(2)!=984:
				push_error("Missing Sculta XIII mount or relief")
				quit(25)
				return
			for surface: Array in [mount,face]:
				var tags := {}
				var uv: PackedVector2Array = surface[Mesh.ARRAY_TEX_UV]
				var joints: PackedInt32Array = surface[Mesh.ARRAY_BONES]
				var weights: PackedFloat32Array = surface[Mesh.ARRAY_WEIGHTS]
				for j in uv.size():
					tags[roundi(uv[j].x)] = true
					if joints[4*j]!=axle or weights[4*j]<0.999:
						push_error("XIII detached from SettingR")
						quit(26)
						return
				if tags.size()!=2:
					push_error("Missing XIII finish")
					quit(27)
					return
			print("KEEPER_XIII_PASS triangles=5752")
		if dealer.rig.get_bone_parent(dealer.hands.thumbs[i])!=dealer.wrists[i]:
			push_error("Invalid thumb joint")
			quit(19)
			return
	var guides := ["HoodRim","HoodLeft","HoodRight","FoldLeft","FoldRight","FoldFrontL","FoldFrontR"]
	for i in range(30):
		guides.append("MantleFold%d" % i)
	for label: String in guides:
		var joint := dealer.rig.find_bone(label)
		if joint<25 or dealer.rig.get_bone_parent(joint)!=dealer.chest:
			push_error("Invalid cloth guide: "+label)
			quit(4)
			return
	var mount_us := Time.get_ticks_usec()-start
	var painted := 0
	var groom := -1
	for i: int in range(dealer.portrait.mesh.get_surface_count()):
		var finish := dealer.portrait.mesh.surface_get_material(i) as StandardMaterial3D
		if finish != null and finish.resource_name == "Filament":
			groom = i
		if finish != null and finish.albedo_texture != null:
			painted += 1
	if painted != 5:
		push_error("Missing embedded portrait textures")
		quit(6)
		return
	# A switch in focus must be able to lead the neck during a turn.
	dealer.aim(-0.04, 0.0, 0.12)
	dealer.pose(0.0, -1, 0.0)
	var eye: int = dealer.irises[0]
	if dealer.rig.get_bone_pose_position(eye).x <= dealer.rig.get_bone_rest(eye).origin.x:
		quit(7)
		return
	var ink := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = "shader_type spatial; uniform sampler2D portrait;"
	ink.shader = shader
	ink.set_shader_parameter("portrait", ImageTexture.create_from_image(stage.approved_art.get_region(Rect2i(589,103,103,145))))
	dealer.reveal_head(ink)
	if groom < 0 or dealer.portrait.mesh.surface_get_array_len(groom) != 16828 or dealer.portrait.get_surface_override_material(groom) == null:
		push_error("Missing or incomplete tapered hair strips")
		quit(11)
		return
	if FABRIC.apply(dealer.rig,stage) != 10:
		quit(5)
		return
	# Distinct panel uniforms drive the joints, but all cloth must reference
	# the same shader as the pelerine, including the hood and the facing.
	if dealer.mantle_cut=="B":
		var wrap := dealer.rig.get_node("ShoulderWrap") as MeshInstance3D
		var velvet := wrap.material_override as ShaderMaterial
		if not velvet or velvet.get_shader_parameter("pelerine")!=1.0 or not (wrap.layers & FABRIC.COSTUME_LAYER):
			push_error("Unlit or missing pelerine")
			quit(31)
			return
		var weave := velvet.get_shader_parameter("brocade") as Texture2D
		if not weave:
			quit(31)
			return
		var count := 0
		for part: String in ["Cowl","Mantle","Mantlet","SleeveL","SleeveR"]:
			var mesh := dealer.rig.get_node(part) as MeshInstance3D
			for i in mesh.mesh.get_surface_count():
				var source := mesh.mesh.surface_get_material(i)
				if not source: continue
				var lining := part=="Cowl" and source.resource_name=="Shadow"
				if not lining and not FABRIC.TONES.has(source.resource_name): continue
				var fabric := mesh.get_active_material(i) as ShaderMaterial
				if not fabric or fabric.shader!=velvet.shader or not (mesh.layers & FABRIC.COSTUME_LAYER) \
						or fabric.get_shader_parameter("brocade")!=weave or fabric.get_shader_parameter("inner_hood")!=lining:
					push_error("Different cloth on "+part)
					quit(31)
					return
				count += 1
		if count!=11:
			quit(31)
			return
		print("KEEPER_VELVET_SHARED ",count," + ShoulderWrap")
	dealer.sleeves = FABRIC.elbow_panels(dealer.rig)
	if dealer.sleeves.size() != 2 or dealer.sleeves[0] == dealer.sleeves[1]:
		push_error("Sleeves must gather independently")
		quit(12)
		return
	if dealer.face_layers.size() != dealer.portrait.mesh.get_surface_count():
		push_error("An expression layer is disconnected")
		quit(13)
		return
	for chosen: int in range(2):
		dealer.aim(-0.17 if chosen == 0 else 0.17,0.0)
		dealer.pose(0.50,chosen,1.0)
		var moving: Vector2 = dealer.sleeves[1-chosen].get_shader_parameter("strain")
		var pinned: Vector2 = dealer.sleeves[chosen].get_shader_parameter("strain")
		if moving.x != 1.0 or pinned.x != 0.0 or dealer.expression[chosen] <= dealer.expression[1-chosen]:
			push_error("Wrong side during dismissal")
			quit(14)
			return
		for layer in dealer.face_layers:
			if layer.get_shader_parameter("muscle") != dealer.expression:
				push_error("Expression out of sync")
				quit(15)
				return
	dealer.aim(0.0,0.0)
	dealer.pose(2.0,-1,0.0)
	if dealer.expression.w < 0.95 or dealer.expression.x != 0.0 or dealer.expression.y != 0.0:
		push_error("Blink or return to neutral failed")
		quit(16)
		return
	var has_return := false
	var has_tails := false
	var trims := 0
	var visibility_surfaces := 0
	var regalia := dealer.rig.get_node_or_null("KeeperRegalia") as MeshInstance3D
	if not dealer.mantle_cut.is_empty():
		if regalia==null or regalia.skin==null or not regalia.material_override is ShaderMaterial or regalia.mesh==null or regalia.mesh.get_surface_count()!=1:
			push_error("Missing mantle trim or its skin and shader")
			quit(9)
			return
		# Procedural metal uses vertex colour for dye and metalness,
		# unlike the four visibility channels in the imported body.
		var data := regalia.mesh.surface_get_arrays(0)
		var dye: PackedColorArray = data[Mesh.ARRAY_COLOR]
		if dye.is_empty() or dye.size()!=regalia.mesh.surface_get_array_len(0):
			push_error("Incomplete mantle trim colours")
			quit(9)
			return
	for node: Node in dealer.rig.get_children():
		var garment := node as MeshInstance3D
		if garment == null or garment == regalia:
			continue
		for i: int in range(garment.mesh.get_surface_count()):
			var base := garment.mesh.surface_get_material(i) as StandardMaterial3D
			if garment.mesh.surface_get_format(i) & Mesh.ARRAY_FORMAT_COLOR:
				var masks: PackedColorArray = garment.mesh.surface_get_arrays(i)[Mesh.ARRAY_COLOR]
				var low := Color.WHITE
				var high := Color(0,0,0,0)
				for m: Color in masks:
					for k: int in range(4):
						low[k] = minf(low[k],m[k])
						high[k] = maxf(high[k],m[k])
				for k: int in range(4):
					if high[k]-low[k] < 0.025:
						push_error("Empty visibility channel %d on %s" % [k,garment.name])
						quit(9)
						return
				visibility_surfaces += 1
			if base == null or base.resource_name not in ["Oxblood", "Madder"]:
				continue
			if base.albedo_texture != null and garment.get_surface_override_material(i) != null:
				trims += 1
				# The cowl return has its own UV range for plain red lining.
				if garment.name == &"Cowl":
					var arrays := garment.mesh.surface_get_arrays(i)
					var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
					var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
					var left_tail := false
					var right_tail := false
					for k in range(points.size()):
						has_return = has_return or uvs[k].y > 1.5
						if points[k].y < 0.0:
							left_tail = left_tail or points[k].x < -0.04
							right_tail = right_tail or points[k].x > 0.04
					has_tails = left_tail and right_tail
	if not has_return or not has_tails:
		push_error("Missing folded lining or open-front tails")
		quit(17)
		return
	if visibility_surfaces != 20:
		push_error("Missing dealer visibility data")
		quit(10)
		return
	if trims != 5:
		push_error("Missing embroidery on one or more panels")
		quit(8)
		return
	start = Time.get_ticks_usec()
	for i in range(240):
		dealer.aim(0.17*sin(i*0.06),0.03)
		dealer.pose(i/24.0,0 if i<120 else 1,absf(sin(i*PI/60.0)))
		dealer.rig.force_update_all_bone_transforms()
	print("DEALER_PACK_PASS os=",OS.get_name()," masks=",visibility_surfaces," mount_us=",mount_us," poses_240_us=",Time.get_ticks_usec()-start)
	stage.queue_free()
	await process_frame
	quit()
