extends "res://scripts/travel/cinematic_v5/forge_v5.gd"
## Approved road films. Actual post-resolution parties and action keys.
## Presentation only: no gameplay writes or new combat art.
const WELL_GIFT := preload("res://scripts/travel/cinematic_v5/well_gift.gd")
var well_gift: WELL_GIFT
const WELL_BLOOD := preload("res://scripts/travel/cinematic_v5/well_blood.gd")
var well_blood: WELL_BLOOD
var well_stage: Node2D
const MIST_SHADER := preload("res://shaders/travel_well_experiment_mist.gdshader")
static var _mist_texture_cache: Texture2D
var well_cinematic_mist: Sprite2D


const REAR := preload("res://scripts/travel/campfire_walk.gd")
const WELL_CATALOG := preload("res://scripts/travel/batch_03_catalog.gd")
const ROAD_ROOT := "res://assets/pixel/travel/cinematic_v5/road_batch/"
const BRIDGE := "res://assets/pixel/travel/batch_02/rattling_bridge/"
const WELL := "res://assets/pixel/travel/batch_03/scene_04_whispering_well/"
const PURSE := "res://assets/pixel/travel/pilot_01/lost_purse/"
const PROFILE := "res://resources/travel/cinematic_v5/road_batch.json"
const IDS := ["rattling_bridge","whispering_well","lost_purse"]
const BRIDGE_ACTIONS := ["rush_success","rush_failure","scavenge","careful","recruit","loot_recruitment","abandon"]
const WELL_ACTIONS := ["rescue_blood","rescue_gold","gift_upgrade","pay_relic","pay_upgrade","pay_refund","leave_lost","leave"]
const PURSE_ACTIONS := ["safe","greedy","all_in","untouched"]
const ARRIVAL := 2.55
const DEPARTURE := 3.95
const INSERT_IN := 2.48
const INSERT_OUT := 4.15
const MAGE_RIM := 3.48
const MAGE_EDGE := 3.74
const MAGE_LAND := 4.16
# Approved canonical Well Mage: both actual rescue outcomes and loss.
# Production and F6 opt in explicitly; the original layers remain for rollback.
const WELL_MAGE_ATLAS := ROAD_ROOT + "well_mage_recovery.webp.b64"
const WELL_MAGE_TIMES := [0.0, HANDOFF, 3.43, 3.68, 3.91, 4.18]
const WELL_MAGE_WALK := 4.42
const WELL_SINK_END := HANDOFF+0.85
var scene_id := ""
var profile: Dictionary
var joining := ""
var state_layer: Sprite2D
var waiting_layer: Sprite2D
var sink_layer: Sprite2D
var foreground: Sprite2D
var well_rim: Sprite2D
var well_grips: Array[Polygon2D] = []
const WELL_THROW := HANDOFF-0.60
var well_coin: Polygon2D
var insert: Node2D
var insert_base: Sprite2D
var insert_result: Sprite2D
var insert_grip: Sprite2D
var grip_shadow: Sprite2D
var reaching_hand: Polygon2D
var reach_shadow: Polygon2D
var ripple: Node2D
var rear_frames: Dictionary
var walk_heights: Dictionary = {}
var side_frames: Dictionary = {}
var side_heights: Dictionary = {}
var stop_point := Vector2.ZERO
var routes: Dictionary = {}
var visible_roles: Array[String] = []
var prop_changed := false
var shot := "wide"
var well_recovery_preview := false
var well_loss_preview := false
var well_waiting_origin := Vector2.ZERO
const RANGER_STRIDE := ROAD_ROOT + "bridge_ranger_walk.webp.b64"
var ranger_stride: Array[Texture2D] = []
const RANGER_ATLAS := ROAD_ROOT + "bridge_ranger_recovery.webp.b64"
const RISE_TIMES := [0.0,HANDOFF,3.40,3.60,3.82,4.07]
const RANGER_WALK := 4.24
var ranger_poses: Array[Texture2D] = []
var well_mage_poses: Array[Texture2D] = []

static func scene_actions(id: String, party: Array) -> Array[String]:
	var valid: Array[String] = []
	if id == "rattling_bridge":
		for key in BRIDGE_ACTIONS:
			if key == "recruit" and (not "ranger" in party or party.size()<2): continue
			if key in ["loot_recruitment","abandon"] and "ranger" in party: continue
			valid.append(key)
	elif id == "whispering_well":
		for key in WELL_ACTIONS:
			if not WELL_CATALOG.action_for(id,key,party).is_empty(): valid.append(key)
	elif id == "lost_purse":
		valid.assign(PURSE_ACTIONS)
	return valid

func _p(value: Array) -> Vector2:
	return Vector2(float(value[0]),float(value[1]))

func _load_poses(path: String, target: Array[Texture2D]) -> bool:
	if target.size()==6: return true
	if not FileAccess.file_exists(path): return false
	var image := Image.new()
	if image.load_webp_from_buffer(Marshalls.base64_to_raw(FileAccess.get_file_as_string(path).strip_edges()))!=OK or image.get_size()!=Vector2i(864,576): return false
	var poses: Array[Texture2D] = []
	for i in 6:
		var detail := image.get_region(Rect2i((i%3)*288,(i/3)*288,288,288))
		if detail.get_used_rect().size==Vector2i.ZERO: return false
		var logical := detail.duplicate() as Image
		logical.resize(96,96,Image.INTERPOLATE_LANCZOS)
		poses.append(VIS._texture(detail,ImageTexture.create_from_image(logical)))
	target.assign(poses)
	return true

func _well_pose(t: float) -> int:
	for i in range(WELL_MAGE_TIMES.size()-1,0,-1):
		if t>=float(WELL_MAGE_TIMES[i]): return i
	return 0

func configure_scene(id: String, party: Array, resolved_action: String, has_jack := false, preview_well_mage := false) -> bool:
	available = false
	well_cinematic_mist = null
	if id not in IDS or party.is_empty() or party.size()>3 or resolved_action not in scene_actions(id,party): return false
	roles.clear()
	for role in party:
		if role not in ROLES or role in roles: return false
		roles.append(role)
	if not FileAccess.file_exists(PROFILE): return false
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(PROFILE))
	if not data is Dictionary or not data.has(id): return false
	profile = data[id]
	scene_id = id
	action = resolved_action
	joining = "ranger" if id=="rattling_bridge" and action=="recruit" else ("mage" if id=="whispering_well" and action.begins_with("rescue_") else "")
	well_recovery_preview = preview_well_mage and id=="whispering_well" and joining=="mage"
	well_loss_preview = preview_well_mage and id=="whispering_well" and action=="leave_lost"
	if (well_recovery_preview or well_loss_preview) and (not _load_poses(WELL_MAGE_ATLAS,well_mage_poses) or profile.get("recovery_anchors",[]).size()!=6): return false
	order.assign(roles)
	if not joining.is_empty():
		order.erase(joining)
		order.append(joining)
	jack_present = has_jack and "ranger" in roles
	for node in [world,insert,well_stage]:
		if is_instance_valid(node): node.free()
	world = Node2D.new()
	world.name = "RoadWorld"
	add_child(world)
	insert = null
	insert_grip = null
	grip_shadow = null
	reaching_hand = null
	reach_shadow = null
	state_layer = null
	waiting_layer = null
	sink_layer = null
	foreground = null
	well_rim = null
	well_grips.clear()
	well_coin = null
	well_gift = null
	well_blood = null
	well_stage = null
	ripple = null
	jack = null
	jack_shadow = null
	walk_heights.clear()
	side_frames.clear()
	side_heights.clear()
	actors.clear()
	shadows.clear()
	tracks.clear()
	party_feet.clear()
	current_frame.clear()
	routes.clear()
	visible_roles.clear()
	stop_point = _p(profile.get("recruit_stop",profile.stop) if action=="recruit" else profile.stop)
	var path := BRIDGE+"layers/base_1280.png" if id=="rattling_bridge" else (WELL+"master/scene.webp" if id=="whispering_well" else ROAD_ROOT+"lost_purse/plate.webp")
	var base := _load_texture(path)
	if base==null or base.get_size()!=Vector2(1280,720): return false
	plate = _sprite(base,world,0,Vector2.ZERO,false)
	plate.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if id!="lost_purse":
		var material := ShaderMaterial.new()
		material.shader = LIGHT
		material.set_shader_parameter("scene_kind",2 if id=="rattling_bridge" else 1)
		plate.material = material
	_build_span()
	shadow_texture = _make_shadow()
	if not _load_scene_layers(): return false
	var rear := REAR.new()
	if id!="lost_purse" and not rear.build(): return false
	rear_frames = REAR.frames
	for role in order:
		var side := VIS.side_frames(role)
		if side==null or side.get_frame_count("walk")!=6 or side.get_frame_count("idle")!=4: return false
		if role=="ranger": side = _ranger_without_floor_marker(side)
		side_frames[role] = side
		side_heights[role] = _walk_height(side)
		var walk: SpriteFrames = side if id=="lost_purse" else rear_frames[role]
		walk_heights[role] = _walk_height(walk)
		actors[role] = _sprite(walk.get_frame_texture("walk",0),world,30,Vector2.ZERO)
		actors[role].texture_filter = VIS.filter_for(actors[role].texture)
		shadows[role] = _shadow(shadow_texture,Vector2.ZERO,170.0,20)
		routes[role] = _role_route(role)
		tracks[role] = V3.gait(_road_foot.bind(role),_road_height.bind(role),DURATION)
		tracks[role].pitch = maxf(0.076,float(tracks[role].total)/(DURATION*8.5))
	if jack_present:
		if joining=="ranger":
			tracks["jack"] = V3.gait(_rescue_dog_foot,_rescue_dog_height,DURATION,RANGER_WALK)
		jack_frames = VIS.side_frames("jack")
		if jack_frames==null or not jack_frames.has_animation("walk"): return false
		jack_body_px = VIS.DOG_REFERENCE_PX
		jack = _sprite(jack_frames.get_frame_texture("walk",0),world,30,Vector2.ZERO)
		jack.texture_filter = VIS.filter_for(jack.texture)
		jack_shadow = _shadow(shadow_texture,Vector2.ZERO,60.0,20)
	if scene_id == "whispering_well" and (well_recovery_preview or well_loss_preview):
		well_cinematic_mist = Sprite2D.new()
		well_cinematic_mist.name = "WellCinematicMist"
		well_cinematic_mist.texture = _mist_texture()
		well_cinematic_mist.centered = false
		well_cinematic_mist.position = Vector2.ZERO
		well_cinematic_mist.scale = Vector2(1280.0, 720.0)
		well_cinematic_mist.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		well_cinematic_mist.z_index = 22
		var material := ShaderMaterial.new()
		material.shader = MIST_SHADER
		well_cinematic_mist.material = material
		world.add_child(well_cinematic_mist)
	if well_loss_preview or is_instance_valid(well_gift) or is_instance_valid(well_blood):
		# Keep the metric party camera intact during a first-person insert.
		# Only the well and its props receive the close-up transform.
		well_stage = Node2D.new()
		well_stage.name = "WellScenery"
		add_child(well_stage)
		move_child(well_stage,world.get_index())
		for layer in [plate,ripple,state_layer,well_gift,well_blood,well_rim,waiting_layer,foreground,well_cinematic_mist]:
			if is_instance_valid(layer): layer.reparent(well_stage,false)
	available = true
	seek(0.0)
	return true

func _walk_height(set: SpriteFrames) -> float:
	var h := 1.0
	for i in set.get_frame_count("walk"):
		h = maxf(h,float(VIS.logical_image(set.get_frame_texture("walk",i)).get_used_rect().size.y))
	return h

func _layer(path: String, z: int) -> Sprite2D:
	var tex := _load_texture(path)
	if tex==null or tex.get_size()!=Vector2(1280,720): return null
	var sprite := _sprite(tex,world,z,Vector2.ZERO,false)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	return sprite

# The same rim-grip cel opens every trapped-Mage branch; register the
# loss branch at the identical anchor and perspective without a party actor.
func _place_well_waiting() -> bool:
	var frames := VIS.side_frames("mage")
	if frames==null or frames.get_frame_count("walk")!=6: return false
	var foot := _p(profile.recovery_anchors[0])
	var factor := float(STATURE_M["mage"])*_ppm(maxf(foot.y,float(profile.recruit_ground_y)))/_walk_height(frames)
	var bounds := VIS.logical_image(well_mage_poses[0]).get_used_rect()
	waiting_layer.scale = Vector2.ONE*factor
	well_waiting_origin = foot-Vector2(0,(float(bounds.end.y)-48)*factor)
	waiting_layer.position = well_waiting_origin
	waiting_layer.modulate = Color(0.88,0.91,1.0)
	return true

func _load_scene_layers() -> bool:
	match scene_id:
		"rattling_bridge":
			if action not in ["careful","abandon"]:
				state_layer = _layer(BRIDGE+"layers/"+action+"_state.png",2)
				if state_layer==null: return false
			if joining=="ranger":
				if not _load_poses(RANGER_ATLAS,ranger_poses): return false
				if not _load_poses(RANGER_STRIDE,ranger_stride): return false
				waiting_layer = _sprite(ranger_poses[0],world,530,Vector2.ZERO)
				waiting_layer.texture_filter = VIS.filter_for(waiting_layer.texture)
			elif action in ["loot_recruitment","abandon"]:
				if not _load_poses(RANGER_ATLAS,ranger_poses): return false
				var foot := _p(profile.recruit_foot)
				waiting_layer = _sprite(ranger_poses[0],world,30+int(foot.y),Vector2.ZERO)
				_shadow(shadow_texture,foot+Vector2(-4,-6),_road_height(foot,"ranger")*1.24,20)
		"whispering_well":
			if action!="leave" and not well_loss_preview:
				state_layer = _layer(WELL+"outcomes/"+action+".png",3)
				if state_layer==null: return false
			if action=="gift_upgrade" or (action=="rescue_blood" and well_recovery_preview):
				var glove := _load_texture(PURSE+"animation/safe_grip.png")
				if glove==null or glove.get_size()!=Vector2(330,451): return false
				if action=="gift_upgrade":
					well_gift = WELL_GIFT.new()
					well_gift.name = "WellGift"
					well_gift.z_index = 5
					world.add_child(well_gift)
					well_gift.setup(state_layer,glove,shadow_texture)
				else:
					well_blood = WELL_BLOOD.new()
					well_blood.name = "WellBlood"
					world.add_child(well_blood)
					well_blood.setup(state_layer.texture,glove)
			if action.begins_with("pay_") or action=="rescue_gold":
				if not _build_well_coin(): return false
			if not joining.is_empty() or action=="leave_lost":
				if well_recovery_preview or well_loss_preview:
					waiting_layer = _sprite(well_mage_poses[0],world,4,Vector2.ZERO)
					waiting_layer.texture_filter = VIS.filter_for(waiting_layer.texture)
					if not _place_well_waiting(): return false
					if well_loss_preview: _build_well_grips()
				else:
					waiting_layer = _layer(WELL+"layers/entry.png",4)
					if waiting_layer==null: return false
			if action=="leave_lost" and not well_loss_preview:
				sink_layer = _layer(WELL+"layers/sink.png",4)
				if sink_layer==null: return false
			foreground = _layer(WELL+"layers/foreground.png",1500)
			well_rim = _layer(WELL+"layers/handoff_occlusion.png",1000)
			if foreground==null or well_rim==null: return false
			# Ring geometry, existing authored well aperture. The same local
			# clock as actors and outcome drives the draw callback.
			ripple = Node2D.new()
			ripple.z_index = 2
			world.add_child(ripple)
			if action=="rescue_gold":
				# Only a narrow strip of water is visible beside the waiting Mage.
				ripple.scale = Vector2(0.26,0.53)
				ripple.position = Vector2(599,340)-Vector2(489,344)*ripple.scale
			ripple.draw.connect(_draw_ripples)
		"lost_purse":
			var before := _load_texture(PURSE+"outcomes/untouched.png")
			var after := _load_texture(PURSE+"outcomes/"+action+".png")
			if before==null or after==null or before.get_size()!=Vector2(1280,720) or after.get_size()!=Vector2(1280,720): return false
			insert = Node2D.new()
			insert.name = "PurseDetailShot"
			insert.z_index = 2000
			add_child(insert)
			insert_base = _sprite(before,insert,0,Vector2.ZERO,false)
			insert_result = _sprite(after,insert,1,Vector2.ZERO,false)
			insert_base.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			insert_result.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			if action!="untouched":
				var bag := action=="all_in"
				var grip_tex := _load_texture(PURSE+"animation/"+("purse_lift_grip.png" if bag else "safe_grip.png"))
				if grip_tex==null or grip_tex.get_size()!=(Vector2(640,500) if bag else Vector2(330,451)): return false
				# Trace the boundary of the painted glove in source pixels.
				# The reach and the loaded hand share the exact same wrist.
				var edge := PackedVector2Array([
					Vector2(241,0),Vector2(241,130),Vector2(264,127),Vector2(304,123),
					Vector2(316,134),Vector2(278,139),Vector2(265,145),Vector2(261,154),
					Vector2(267,174),Vector2(289,186),Vector2(319,207),Vector2(319,500),
					Vector2(640,500),Vector2(640,0)
				] if bag else [
					Vector2(115,0),Vector2(115,150),Vector2(118,160),Vector2(136,173),
					Vector2(118,180),Vector2(111,188),Vector2(112,200),Vector2(126,212),
					Vector2(126,451),Vector2(330,451),Vector2(330,0)
				])
				reaching_hand = _glove_cutout(grip_tex,edge,3)
				reach_shadow = _glove_cutout(grip_tex,edge,2)
				grip_shadow = _sprite(grip_tex,insert,2,Vector2.ZERO,false)
				grip_shadow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				insert_grip = _sprite(grip_tex,insert,3,Vector2.ZERO,false)
				insert_grip.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	return true

func _glove_cutout(tex: Texture2D, edge: PackedVector2Array, depth: int) -> Polygon2D:
	var glove := Polygon2D.new()
	glove.texture = tex
	glove.polygon = edge
	glove.uv = edge
	glove.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	glove.z_index = depth
	insert.add_child(glove)
	return glove

func _ppm(y: float) -> float:
	return maxf(1.0,(y-float(profile.horizon))*float(profile.ppm_per_y))

func _road_height(foot: Vector2, role: String) -> float:
	var support := foot.y
	if scene_id=="whispering_well" and role==joining:
		support = maxf(support,float(profile.recruit_ground_y))
	return float(STATURE_M[role])*_ppm(support)

# The vanishing point leaves little room for three depth-scaled silhouettes.
# Anchor each lane to the painted deck. Keep the leader's slip and exit marks.
const BRIDGE_LANES := [
	[[552,578],[636,573],[727,576],[823,585],[921,480],[1005,375],[1070,279]],
	[[357,615],[440,589],[537,560],[631,548],[772,470],[904,377],[1002,312]],
	[[171,674],[244,639],[330,605],[425,578],[617,502],[784,412],[921,354]]
]

func _on_crossing() -> bool:
	return scene_id=="rattling_bridge" and action in ["careful","rush_success","rush_failure"]

func _rescue_dog_foot(t: float) -> Vector2:
	# The deck narrows at the far end. Stay behind the Ranger's cloak
	# and inside the right rail while the group passes the broken boards.
	return _polyline([Vector2(811,565),Vector2(878,489),Vector2(945,407),Vector2(1000,335)],smoothstep(RANGER_WALK,DURATION,t))

func _rescue_dog_height(foot: Vector2) -> float:
	return _ppm(foot.y)*VIS.DOG_STATURE_M

func _bridge_dog_foot(ranger_foot: Vector2) -> Vector2:
	# Stay on the open, camera-facing side. The painted near rail cuts
	# diagonally across the right edge as the bridge recedes.
	var rank := order.find("ranger")
	var scale_at_depth := _ppm(ranger_foot.y)/_ppm(585.0)
	var forward := -105.0 if rank==0 else (42.0 if rank==1 else 95.0)
	var near_offset := 72.0 if rank==0 else (101.0 if rank==1 else 86.0)
	var lane := ranger_foot + Vector2(forward,near_offset)*scale_at_depth
	if lane.y>646.0:
		lane.y = 646.0 + 42.0*(1.0-exp(-(lane.y-646.0)/42.0))
	lane.x = minf(lane.x,1114.0-0.51*maxf(0.0,lane.y-275.0))
	return lane

# Stand on the path to the right. The nearest traveler needs a clear
# throwing lane, including with a full party and Jack on the near side.
func _well_route(rank: int) -> Array[Vector2]:
	var lane := order.size()-1-rank
	var entry := float(rank)
	var start := Vector2(70-170*entry,585+7*entry)
	var near := Vector2(255-145*entry,570)
	var turn := Vector2(510-130*entry,562)
	if lane==2:
		return [start,near,turn,Vector2(1080,422),Vector2(1148,374),Vector2(1210,325)]
	if lane==1:
		return [start,near,turn,Vector2(951,489),Vector2(1072,440),Vector2(1164,370)]
	return [start,near,turn,Vector2(782,543),Vector2(934,514),Vector2(1110,409)]

func _build_well_coin() -> bool:
	# Trace one of the existing painted return coins. Reuse the scene
	# layer for a refund, otherwise retain only the small face texture.
	var sheet := state_layer.texture.get_image() if action=="pay_refund" else _load_image(WELL+"outcomes/pay_refund.png")
	if sheet==null or sheet.get_size()!=Vector2i(1280,720): return false
	var coin := Polygon2D.new()
	coin.name = "WellOffering"
	coin.texture = ImageTexture.create_from_image(sheet.get_region(Rect2i(536,371,26,8)))
	coin.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var outline := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in 20:
		var unit := Vector2.from_angle(TAU*float(i)/20.0)
		outline.append(unit*10.0)
		uv.append(Vector2(13,3.9)+Vector2(11.5,3.0)*unit)
	coin.polygon = outline
	coin.uv = uv
	coin.z_index = 24
	world.add_child(coin)
	well_coin = coin
	return true

func _seek_well_offering(t: float) -> void:
	# The coin starts inside the nearest silhouette and clears the rim
	# before the existing audio and ripple cue. No extra gameplay events.
	var rescue := action=="rescue_gold"
	var role: String = order[order.size()-2 if rescue else order.size()-1]
	var foot: Vector2 = routes[role][3]
	var start := foot + Vector2(-0.19,-0.58)*_road_height(foot,role)
	var target := Vector2(599,340) if rescue else Vector2(489,344)
	var u := clampf((t-WELL_THROW)/(HANDOFF-WELL_THROW),0.0,1.0)
	well_coin.visible = t>=WELL_THROW and t<HANDOFF
	well_coin.position = start.lerp(target,u)-Vector2(0,4.0*u*(1.0-u)*137.0)
	well_coin.rotation = -0.58+u*2.2
	var face := absf(cos(u*TAU*1.5))
	well_coin.scale = Vector2(1.0,0.15+0.85*face)*lerpf(1.06,0.78,u)
	well_coin.modulate = Color(1.42,1.32,1.12).lerp(Color(2.3,2.1,1.7),pow(face,8.0))
	if rescue: return
	# Lift the committed illustration from the dark opening, then let
	# its painted base and contact shadow settle on their original pixels.
	var dt := t-HANDOFF
	var anchor := Vector2(564,375)
	if action=="pay_upgrade": anchor = Vector2(558,382)
	if action=="pay_refund": anchor = Vector2(535,384)
	var rise := smoothstep(0.05,0.39,dt)
	var land := smoothstep(0.32,0.62,dt)
	var drift := smoothstep(0.10,0.62,dt)
	var center := Vector2(489,344).lerp(anchor,drift)
	center.y -= (rise-land)*(33.0 if action=="pay_refund" else 55.0)
	var pose := Transform2D(-0.19*(rise-land),Vector2.ONE*lerpf(0.34,1.0,rise),0.0,center)
	pose.origin -= pose.basis_xform(anchor)
	state_layer.transform = pose
	state_layer.modulate = Color(0.38,0.56,0.66).lerp(Color.WHITE,rise)
	state_layer.modulate.a = smoothstep(0.05,0.28,dt)

func _role_route(role: String) -> Array[Vector2]:
	var rank := order.find(role)
	# Use the same approach to the waiting Ranger for every rescue decision.
	# The generic depth offset puts the second hero below the deck and behind captions.
	if scene_id=="rattling_bridge" and action in ["recruit","abandon","loot_recruitment"]:
		if role==joining:
			return [Vector2(966,500),Vector2(991,422),Vector2(1034,353),Vector2(1070,279)]
		if jack_present:
			# Stop one place farther back to leave the near deck for Jack.
			if rank==0:
				return [Vector2(380,608),Vector2(465,576),Vector2(544,549),Vector2(627,525),Vector2(744,455),Vector2(837,392),Vector2(921,338)]
			return [Vector2(172,665),Vector2(261,617),Vector2(344,583),Vector2(430,556),Vector2(588,488),Vector2(729,426),Vector2(836,377)]
		if rank==0:
			return [Vector2(552,578),Vector2(636,573),Vector2(727,560),Vector2(809,535),Vector2(895,460),Vector2(960,375),Vector2(995,316)]
		return [Vector2(357,615),Vector2(440,589),Vector2(537,560),Vector2(617,556),Vector2(762,476),Vector2(866,410),Vector2(914,357)]
	if _on_crossing():
		var lane: Array[Vector2] = []
		for point in BRIDGE_LANES[rank]: lane.append(_p(point))
		return lane
	if scene_id=="whispering_well" and joining.is_empty() and action!="leave_lost":
		return _well_route(rank)
	if (well_recovery_preview or well_loss_preview) and role!=joining:
		# Keep the climbing figure unobstructed. Both companions wait on
		# the real right-hand path, rather than in front of the rim.
		if rank==0:
			return [Vector2(109,579),Vector2(280,578),Vector2(500,568),Vector2(950,535),Vector2(1035,485),Vector2(1185,356)]
		return [Vector2(-35,621),Vector2(125,565),Vector2(345,567),Vector2(805,559),Vector2(950,555),Vector2(1130,420)]
	var points: Array[Vector2] = []
	for p in profile.entry: points.append(_p(p))
	points.append(stop_point)
	for p in profile.exit: points.append(_p(p))
	# Longitudinal separation in ground space contracts with distance, rather
	# than spreading a trio sideways over a narrow bridge or into the well.
	var offsets := [0.0,155.0,300.0]
	var depth: float = offsets[rank]
	for i in points.size():
		var pivot: Vector2 = points[i]
		var direction_vector := (points[mini(i+1,points.size()-1)]-points[maxi(i-1,0)]).normalized()
		var distance := depth*_ppm(pivot.y)/_ppm(stop_point.y)
		points[i] = pivot-direction_vector*distance
		if scene_id!="rattling_bridge" and rank==1 and role!=joining:
			points[i].y+=34.0*_ppm(pivot.y)/_ppm(stop_point.y)
	return points

func _polyline(points: Array, u: float) -> Vector2:
	var total := 0.0
	for i in range(1,points.size()): total+=points[i-1].distance_to(points[i])
	var distance := clampf(u,0.0,1.0)*total
	for i in range(1,points.size()):
		var length: float = points[i-1].distance_to(points[i])
		if distance<=length or i==points.size()-1: return points[i-1].lerp(points[i],clampf(distance/maxf(length,0.001),0.0,1.0))
		distance-=length
	return points[-1]

func _brake_time(rank: int) -> float:
	return HANDOFF-0.16+0.12*rank

func _resume_time(rank: int) -> float:
	return DEPARTURE+0.10*rank

func _road_foot(time: float, role: String) -> Vector2:
	var points: Array = routes[role]
	if joining=="ranger":
		if role==joining: return _polyline(points,smoothstep(RANGER_WALK,DURATION,time))
		if time>=ARRIVAL: return _polyline(points.slice(3),smoothstep(4.46,DURATION,time))
	if scene_id=="rattling_bridge" and action=="rush_success":
		# Carry the party across the loose span at speed. Keep travelling
		# at both ends so a successful crossing never cuts to a side idle.
		var u := clampf(time/DURATION,0.0,1.0)
		return _polyline(points,lerpf(u,smoothstep(0.16,0.82,u),0.48))
	if scene_id=="rattling_bridge" and action=="rush_failure":
		# Brake only at the slip. The rear ranks stop and resume in sequence.
		var rank := order.find(role)
		var brake := _brake_time(rank)
		var resume_at := _resume_time(rank)
		if time<brake:
			var run := time/brake
			return _polyline(points.slice(0,4),run*(0.58+0.42*run))
		if time<resume_at:
			var slip := sin(PI*smoothstep(HANDOFF-0.16,HANDOFF+0.48,time)) if rank==0 else 0.0
			return points[3]+Vector2(-13,10)*slip
		var recovery := smoothstep(resume_at,DURATION,time)
		return _polyline(points.slice(3),recovery)
	if scene_id=="rattling_bridge" and action=="careful":
		# Cautious crossing has no transaction/stop. Advance continuously
		# on the same safe deck with no reward or damage prop change.
		return _polyline(points,clampf(time/DURATION,0.0,1.0))
	if role==joining:
		var start := _p(profile.recruit_foot)
		if well_recovery_preview:
			if time<WELL_MAGE_WALK:
				return _p(profile.recovery_anchors[_well_pose(time)])
			return _polyline([_p(profile.recovery_anchors[-1]),Vector2(785,565),Vector2(935,545),Vector2(1060,469)],smoothstep(WELL_MAGE_WALK,DURATION,time))
		if time<=HANDOFF: return start
		if scene_id=="whispering_well":
			# Start submerged at the painted waiting torso height. Rise to
			# the near lip, cross its top, then step down onto the lane.
			if time<MAGE_RIM:
				return start.lerp(Vector2(520,375),smoothstep(HANDOFF,MAGE_RIM,time))
			if time<MAGE_EDGE:
				return Vector2(520,375).lerp(Vector2(625,390),smoothstep(MAGE_RIM,MAGE_EDGE,time))
			if time<MAGE_LAND:
				return Vector2(625,390).lerp(Vector2(650,550),smoothstep(MAGE_EDGE,MAGE_LAND,time))
			return _polyline([Vector2(650,550),Vector2(790,575),Vector2(995,520),Vector2(1150,402)],smoothstep(MAGE_LAND,DURATION,time))
		else:
			if time<DEPARTURE: return start.lerp(points[3],smoothstep(HANDOFF,DEPARTURE,time))
		return _polyline(points.slice(3),smoothstep(DEPARTURE,DURATION,time))
	if time<ARRIVAL:
		return _polyline(points.slice(0,4),smoothstep(0.0,ARRIVAL,time))
	if time<DEPARTURE:
		return points[3]
	if scene_id=="lost_purse":
		# The detail shot hides the small time ellipsis as the party moves
		# past the slab. The return shot excludes the obsolete baked purse.
		return _polyline(points.slice(4),smoothstep(DEPARTURE,DURATION,time))
	return _polyline(points.slice(3),smoothstep(DEPARTURE,DURATION,time))

# Plank corners traced on the approved 1280x720 plate, near edge last.
# UVs stay fixed. The two ends bear the weight; the middle bows independently.
const BOARDS := [
	[416,466,1000,508,491,536], [360,488,979,536,512,565],
	[302,508,944,562,535,592], [256,530,913,590,558,620],
	[210,554,878,617,585,651], [172,582,832,647,615,683],
	[145,613,787,678,648,716]
]
var planks: Array[Polygon2D] = []
var seams: Array[Polygon2D] = []

func _build_span() -> void:
	planks.clear()
	seams.clear()
	if not _on_crossing():
		return
	for b in BOARDS:
		var points := PackedVector2Array()
		for i in range(9):
			var u := i / 8.0
			points.append(Vector2(lerpf(b[0], b[2], u), lerpf(b[1], b[3], u)))
		for i in range(8,-1,-1):
			var u := i / 8.0
			points.append(Vector2(lerpf(b[0], b[2], u), lerpf(b[4], b[5], u)))
		var gap := Polygon2D.new()
		gap.color = Color(0.045,0.028,0.032,0.78)
		gap.polygon = points
		world.add_child(gap)
		seams.append(gap)
		var board := Polygon2D.new()
		board.texture = plate.texture
		board.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		board.uv = points
		board.polygon = points
		board.z_index = 1
		world.add_child(board)
		planks.append(board)

func _load_span(t: float) -> void:
	if planks.is_empty(): return
	var loads := PackedFloat32Array()
	loads.resize(planks.size())
	var slow := action == "careful"
	var impact := 0.0
	if action == "rush_failure":
		var dt := maxf(0.0, t - HANDOFF + 0.015)
		impact = sin(dt * 12.0) * exp(-dt * 3.8)
	var tension := 0.0
	for role in order:
		var foot: Vector2 = party_feet[role]
		var velocity := _road_foot(t, role).distance_to(_road_foot(maxf(t-0.08,0.0),role))
		var phase := float(current_frame[role].phase)
		var beat := (0.5 + 0.5 * cos(phase * TAU / 3.0)) * smoothstep(0.0,9.0,velocity)
		var weight := (0.65 + beat * (1.6 if slow else 4.2)) * smoothstep(420.0,570.0,foot.y)
		tension += weight
		for i in planks.size():
			var b: Array = BOARDS[i]
			var u := clampf(inverse_lerp(b[0],b[2],foot.x),0.0,1.0)
			var center := lerpf(b[1]+b[4],b[3]+b[5],u)*0.5
			loads[i] += weight * (1.0 - smoothstep(2.0,34.0,absf(foot.y-center)))
	loads[3] += impact * 15.0
	loads[2] += impact * 4.0
	for i in planks.size():
		var points := planks[i].uv
		var drop := clampf(loads[i],-4.0,11.0)
		for j in 9:
			var bend := drop * sin(PI*j/8.0)
			points[j].y += bend
			points[17-j].y += bend
		planks[i].polygon = points
		seams[i].visible = absf(drop)>0.03
		planks[i].visible = seams[i].visible
	# Keep feet and their contact shadows together without changing route data.
	for role in order:
		var foot: Vector2 = party_feet[role]
		var offset := 0.0
		for i in planks.size():
			var b: Array = BOARDS[i]
			var u := clampf(inverse_lerp(b[0],b[2],foot.x),0.0,1.0)
			var center := lerpf(b[1]+b[4],b[3]+b[5],u)*0.5
			offset += clampf(loads[i],-4.0,11.0) * sin(PI*u) * (1.0-smoothstep(4.0,26.0,absf(foot.y-center)))
		actors[role].position.y += offset
		shadows[role].position.y += offset
		party_feet[role] = foot + Vector2(0.0, offset)
		current_frame[role].foot = party_feet[role]
	(plate.material as ShaderMaterial).set_shader_parameter("chain_load", tension*0.48 + impact*18.0)

func _stranded_pose(t: float) -> int:
	# Reach for the deck as the strap falls, or try to follow the departing party.
	if action=="loot_recruitment":
		return 1 if t>=HANDOFF+0.08 else 0
	if t<DEPARTURE-0.12: return 0
	if t<DEPARTURE+0.15: return 1
	if t<DEPARTURE+0.64: return 2
	return 1

func _place_stranded_ranger(t: float) -> void:
	# Keep the boot line fixed. The failed rise never becomes a party actor.
	var frame := _stranded_pose(t)
	var foot := _p(profile.recruit_foot)
	var bounds := VIS.logical_image(ranger_poses[frame]).get_used_rect()
	var height := _road_height(foot,"ranger")*float([0.62,0.60,0.68][frame])
	var factor := height/float(bounds.size.y)
	waiting_layer.texture = ranger_poses[frame]
	waiting_layer.texture_filter = VIS.filter_for(waiting_layer.texture)
	waiting_layer.scale = Vector2.ONE*factor
	waiting_layer.position = foot-Vector2(6.0 if frame==2 else 0.0,(float(bounds.end.y)-48.0)*factor)
	waiting_layer.modulate = Color(0.90,0.91,0.95)

func _bridge_failure_camera(t: float) -> Transform2D:
	# Presentation only: emphasize the existing authored slip, without
	# moving the deck, actors, collision geometry or the resolution clock.
	var envelope := smoothstep(HANDOFF - 0.75, HANDOFF - 0.12, t) * (1.0 - smoothstep(HANDOFF + 0.65, 5.5, t))
	var base_envelope := smoothstep(0.7, ARRIVAL, t) * (1.0 - smoothstep(DEPARTURE, 6.4, t))
	var zoom := 1.012 + base_envelope * 0.09 + envelope * 0.045
	var focus := Vector2(640.0, 360.0).lerp(_p(profile.focus), clampf(0.7 * base_envelope + 0.15 * envelope, 0.0, 1.0))
	return Transform2D(0.0, Vector2.ONE * zoom, 0.0, Vector2(clampf(640.0 - focus.x * zoom, 1280.0 - 1280.0 * zoom, 0.0), clampf(360.0 - focus.y * zoom, 720.0 - 720.0 * zoom, 0.0)))


func _road_camera(t: float) -> Transform2D:
	if scene_id == "rattling_bridge" and action == "rush_failure":
		return _bridge_failure_camera(t)
	if scene_id=="lost_purse" and t>=INSERT_OUT:
		var z := lerpf(1.50,1.47,smoothstep(INSERT_OUT,DURATION,t))
		return Transform2D(0,Vector2.ONE*z,0,Vector2(1280*(1-z),-210*(z-1)))
	var focus := _p(profile.focus)
	var e := smoothstep(0.7,ARRIVAL,t)*(1.0-smoothstep(DEPARTURE,6.4,t))
	var zoom := 1.012+e*(0.09 if scene_id=="rattling_bridge" else 0.075)
	if joining=="ranger":
		focus = Vector2(900,435)
		zoom += 0.15*smoothstep(1.5,3.15,t)*(1.0-smoothstep(4.1,5.9,t))
	elif scene_id=="rattling_bridge" and action in ["abandon","loot_recruitment"]:
		# Hold the post and the Ranger in frame through the failed attempt.
		var close := smoothstep(1.5,3.15,t)*(1.0-smoothstep(4.72,6.35,t))
		focus = Vector2(900,435)
		zoom += 0.16*close
		e = maxf(e,close)
	elif is_instance_valid(well_coin) and joining.is_empty():
		var hold := smoothstep(1.30,2.68,t)*(1.0-smoothstep(4.18,6.2,t))
		zoom += hold*float([0.0,0.28,0.20,0.09][order.size()])
		focus = Vector2(590 if order.size()==1 else 636,388)
		e = maxf(e,hold)
	var camera_focus := Vector2(640,360).lerp(focus,0.7*e)
	return Transform2D(0,Vector2.ONE*zoom,0,Vector2(clampf(640-camera_focus.x*zoom,1280-1280*zoom,0),clampf(360-camera_focus.y*zoom,720-720*zoom,0)))

func _place_hero(role: String,t: float) -> void:
	var actor: Sprite2D = actors[role]
	var shadow: Sprite2D = shadows[role]
	var foot := _road_foot(t,role)
	var present := role!=joining or t>=HANDOFF
	var velocity := _road_foot(minf(DURATION,t+0.06),role)-_road_foot(maxf(0,t-0.06),role)
	# At the eased endpoints velocity can fall below the idle threshold.
	# Keep the turn committed through the first and last walking samples.
	var leaving_bridge := joining=="ranger" and t>=(RANGER_WALK if role==joining else 4.46)
	var moving := velocity.length()>0.7 or leaving_bridge
	if scene_id=="rattling_bridge" and action=="rush_failure":
		var rank := order.find(role)
		moving = t<_brake_time(rank) or t>=_resume_time(rank)
	var local_pose := well_recovery_preview and role==joining and t<WELL_MAGE_WALK
	var slipping := scene_id=="rattling_bridge" and action=="rush_failure" and role==order[0] and not moving
	# A planted foot reverses velocity at the slip apex. Never switch facing there.
	var is_rear := not slipping and scene_id!="lost_purse" and moving and not (role==joining and scene_id=="whispering_well" and t<(WELL_MAGE_WALK if well_recovery_preview else MAGE_LAND))
	# The recruited mage faces the actual route when clearing the rim;
	# the side pose is used only during the initial standing transition.
	var set: SpriteFrames = rear_frames[role] if is_rear else side_frames[role]
	var phase := V3.phase(tracks[role],t,float(order.find(role))*0.53)
	var label := "walk" if moving else "idle"
	var frame := int(phase)%6 if label=="walk" else int(t*2.7)%4
	var rescued := role=="ranger" and joining==role
	var rising := rescued and t<RANGER_WALK
	if rising:
		label="ranger_rise"
		frame=RISE_TIMES.bsearch(t,false)-1
		actor.texture=ranger_poses[frame]
	elif rescued:
		# Begin on the same contact foot regardless of party rank. Use distance
		# for the Ranger's longer stride.
		var distance := V3.phase(tracks[role],t)*float(tracks[role].pitch)
		frame = int(distance/0.14 + 0.5)%6
		actor.texture = ranger_stride[frame]
	elif local_pose:
		label="well_recovery"
		frame=_well_pose(t)
		actor.texture=well_mage_poses[frame]
	else:
		actor.texture = set.get_frame_texture(label,frame)
	actor.texture_filter = VIS.filter_for(actor.texture)
	var bounds := VIS.logical_image(actor.texture).get_used_rect()
	var height := _road_height(foot,role)
	var factor := height/float(walk_heights[role] if is_rear else side_heights[role])
	if rising:
		factor = height*float([0.62,0.60,0.68,0.83,1.0,1.0][frame])/float(bounds.size.y)
	elif rescued:
		factor = height*float([1.0,0.99,1.01,0.98,0.99,1.01][frame])/float(bounds.size.y)
	actor.position = foot-Vector2(0,(float(bounds.end.y)-48)*factor)
	if rising: actor.position.x += float([0,0,-6,-4,-5,-15][frame])
	elif rescued:
		# Register the hood, compensating for the asymmetric trailing hem.
		actor.position.x += height*float([-0.025,0.0,0.02,-0.025,0.055,0.075][frame])
	actor.scale = Vector2.ONE*factor
	actor.flip_h = not moving and not is_rear and scene_id=="whispering_well" and role!=joining
	actor.rotation = 0.0
	if is_instance_valid(well_coin) and role==order[order.size()-2 if action=="rescue_gold" else order.size()-1] and not moving:
		var cast := smoothstep(WELL_THROW-0.08,WELL_THROW+0.12,t)*(1.0-smoothstep(WELL_THROW+0.12,HANDOFF,t))
		actor.rotation = -0.075*cast
		actor.position.x += (foot.y-actor.position.y)*sin(actor.rotation)
	if slipping:
		var lean := sin(PI*smoothstep(HANDOFF-0.16,HANDOFF+0.48,t))
		actor.rotation = -lean*0.145
		# Counter the origin shift so the lean pivots near the boots.
		actor.position.x += (foot.y-actor.position.y)*sin(actor.rotation)
	actor.z_index = 30+int(foot.y)
	actor.modulate = Color(0.88,0.91,1.0) if scene_id=="whispering_well" else (Color(1.0,0.79,0.65) if scene_id=="lost_purse" else Color(0.90,0.91,0.95))
	if rescued:
		actor.modulate = actor.modulate.lerp(Color(1.12,1.27,1.08),smoothstep(3.22,4.15,t))
		if not rising:
			actor.modulate = Color(0.94,1.08,0.90).lerp(Color(0.91,0.98,0.94),smoothstep(4.3,5.9,t))
	actor.visible = present
	shadow.position = foot
	shadow.scale = Vector2(height*0.55/64,height*0.10/20)
	shadow.visible = present and not (role==joining and scene_id=="whispering_well" and t<(4.18 if well_recovery_preview else MAGE_LAND))
	if (local_pose or rising) and t<HANDOFF:
		waiting_layer.position=actor.position
		waiting_layer.scale=actor.scale
		waiting_layer.modulate=actor.modulate
	party_feet[role] = foot
	current_frame[role] = {"clip":label,"frame":frame,"phase":phase,"foot":foot,"height":height}
	if present: visible_roles.append(role)

func _draw_ripples() -> void:
	if not is_instance_valid(ripple) or action=="leave" or is_instance_valid(well_blood): return
	# Existing V3 ring geometry and timing, translated to the V5 handoff.
	# Wait for the drop into the water on refusal. The rescue cue stays put.
	var age := elapsed-HANDOFF-(0.56 if well_loss_preview else 0.0)
	V3.well_ripples(ripple,action,age+V3.action_time("whispering_well",action))

static func _mist_texture() -> Texture2D:
	if _mist_texture_cache == null:
		var image := Image.create(1, 1, false, Image.FORMAT_RGBA8)
		image.fill(Color.WHITE)
		_mist_texture_cache = ImageTexture.create_from_image(image)
	return _mist_texture_cache


func _well_cinematic_camera(time: float) -> Transform2D:
	# A longer, more deliberate hold on the well and the Mage's emergence.
	# The entry and exit still begin/end on the exact current V5 framing.
	var push := smoothstep(0.72, 2.45, time)
	var release := smoothstep(4.42, 6.35, time)
	var envelope := push * (1.0 - release)
	var handoff_breath := exp(-pow((time - 3.62) / 0.42, 2.0)) * 0.003
	var zoom := 1.012 + envelope * 0.128 + handoff_breath
	var focus := Vector2(530.0, 420.0)
	var camera_focus := Vector2(640.0, 360.0).lerp(focus, 0.82 * envelope)
	var origin := Vector2(
		clampf(640.0 - camera_focus.x * zoom, 1280.0 - 1280.0 * zoom, 0.0),
		clampf(360.0 - camera_focus.y * zoom, 720.0 - 720.0 * zoom, 0.0)
	)
	return Transform2D(0.0, Vector2.ONE * zoom, 0.0, origin)



# The two cuffs are the only parts of the first recovery cel in front
# of the stone. Use the original 288px detail for both cutouts.
func _build_well_grips() -> void:
	var cel := ImageTexture.create_from_image(waiting_layer.texture.get_image())
	for outline in [
		[Vector2(58,238),Vector2(78,232),Vector2(106,241),Vector2(121,253),
			Vector2(125,270),Vector2(56,270)],
		[Vector2(175,257),Vector2(188,243),Vector2(214,233),Vector2(232,244),
			Vector2(232,270),Vector2(175,270)]
	]:
		var grip := Polygon2D.new()
		grip.texture = cel
		grip.uv = PackedVector2Array(outline)
		grip.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		var points := PackedVector2Array()
		for point: Vector2 in outline:
			points.append(point/3.0-Vector2(48,48))
		grip.polygon = points
		grip.z_as_relative = false
		grip.z_index = 1001
		waiting_layer.add_child(grip)
		well_grips.append(grip)

func _seek_well_loss(dt: float) -> void:
	# Pivot about the last knuckles on screen right, then let go.
	var tip := smoothstep(0.01,0.35,dt)
	var fall := clampf((dt-0.30)/0.55,0.0,1.0)
	var pivot := Vector2(51,108)*waiting_layer.scale/3.0
	var angle := -0.155*tip+0.09*fall
	var offset := pivot-pivot.rotated(angle)+Vector2(-8.0*fall,114.0*fall*fall)
	waiting_layer.position = well_waiting_origin+offset
	waiting_layer.rotation = angle
	waiting_layer.modulate = Color(0.88,0.91,1.0).lerp(Color(0.21,0.26,0.33),fall)
	waiting_layer.visible = dt<WELL_SINK_END-HANDOFF
	well_rim.modulate.a = smoothstep(0.0,0.12,dt)
	for i in 2:
		var slip := smoothstep(0.22*i,0.22*i+0.15,dt)
		var grip := well_grips[i]
		grip.visible = dt>=0.0 and slip<1.0
		grip.position = Vector2(0.7 if i==0 else -0.7,-4.1)*slip
		grip.modulate.a = 1.0-smoothstep(0.32,1.0,slip)

func _well_loss_camera(time: float) -> Transform2D:
	# Hold on the original aperture through the authored sinking animation.
	var envelope := smoothstep(HANDOFF - 0.9, HANDOFF, time) * (1.0 - smoothstep(WELL_SINK_END + 0.35, 6.35, time))
	var zoom := 1.012 + envelope * 0.10
	var focus := Vector2(640.0, 360.0).lerp(Vector2(530.0, 420.0), envelope * 0.82)
	var origin := Vector2(
		clampf(640.0 - focus.x * zoom, 1280.0 - 1280.0 * zoom, 0.0),
		clampf(360.0 - focus.y * zoom, 720.0 - 720.0 * zoom, 0.0)
	)
	return Transform2D(0.0, Vector2.ONE * zoom, 0.0, origin)


func seek(time: float) -> void:
	if not available: return
	elapsed = clampf(time,0,DURATION)
	var t := elapsed
	shot = "detail" if scene_id=="lost_purse" and t>=INSERT_IN and t<INSERT_OUT else ("departure" if scene_id=="lost_purse" and t>=INSERT_OUT else "wide")
	prop_changed = t>=HANDOFF and action not in ["careful","abandon","leave","untouched"]
	world.transform = _road_camera(t)
	if is_instance_valid(well_cinematic_mist):
		world.transform = _well_loss_camera(t) if well_loss_preview else _well_cinematic_camera(t)
		var mist_material := well_cinematic_mist.material as ShaderMaterial
		mist_material.set_shader_parameter("elapsed", t)
	if plate.material is ShaderMaterial: plate.material.set_shader_parameter("elapsed",t)
	if is_instance_valid(state_layer):
		state_layer.visible = t>=HANDOFF and action!="leave_lost"
		state_layer.modulate.a = smoothstep(HANDOFF,HANDOFF+0.18,t)
	if is_instance_valid(well_stage):
		var dt := t-HANDOFF
		var detail: bool
		well_stage.transform = world.transform
		if well_loss_preview:
			detail = dt>=-0.76 and dt<1.37
			if detail:
				var push := smoothstep(-0.76,0.19,dt)
				var track := smoothstep(0.19,0.86,dt)
				var focus := Vector2(495,332).lerp(Vector2(487,398),track)
				var zoom := lerpf(2.20,2.48,push)-0.52*track
				well_stage.transform = Transform2D(0,Vector2.ONE*zoom,0,Vector2(640,360)-focus*zoom)
		elif is_instance_valid(well_gift):
			well_gift.seek(dt)
			detail = well_gift.close_up(dt)
			if detail: well_stage.transform = well_gift.camera(dt)
		else:
			well_blood.seek(dt)
			detail = well_blood.close_up(dt)
			if detail: well_stage.transform = well_blood.camera(dt)
			# The moving fold is already on its mark when the Mage takes hold.
			state_layer.modulate.a = 1.0
		if detail: shot = "detail"
		world.visible = not detail
	if is_instance_valid(well_coin): _seek_well_offering(t)
	if is_instance_valid(waiting_layer):
		waiting_layer.visible = (joining.is_empty() and action!="leave_lost") or t<HANDOFF
		waiting_layer.modulate.a = 1.0
		if scene_id=="rattling_bridge" and joining.is_empty(): _place_stranded_ranger(t)
		if well_loss_preview:
			_seek_well_loss(t-HANDOFF)
	if is_instance_valid(sink_layer):
		sink_layer.visible = t>=HANDOFF and t<HANDOFF+0.85
		sink_layer.modulate.a = 1.0-smoothstep(HANDOFF+0.22,HANDOFF+0.85,t)
	if is_instance_valid(well_rim):
		# The new torso cels terminate exactly at the source lip, with the
		# hands overlapping the stone. Do not draw a full rim over their fingers.
		well_rim.visible = (well_loss_preview and t>=HANDOFF and t<WELL_SINK_END) or (not well_recovery_preview and joining=="mage" and t>=HANDOFF and t<MAGE_RIM)
	if is_instance_valid(ripple): ripple.queue_redraw()
	visible_roles.clear()
	for role in order: _place_hero(role,t)
	_load_span(t)
	if is_instance_valid(jack):
		var rf: Dictionary = current_frame.ranger
		var foot: Vector2 = rf.foot
		var spacing := _ppm(foot.y)*0.60
		# Trail along the actual route, NOT to the outside of bridge rail.
		var dog_phase: float = rf.phase*1.3
		if joining=="ranger":
			foot = _rescue_dog_foot(t)
			dog_phase = V3.phase(tracks["jack"],t)
		else:
			# Jack is on a different board. Hold his own mark while the leader slips.
			if scene_id=="rattling_bridge" and action=="rush_failure" and order[0]=="ranger" and t>=_brake_time(0) and t<_resume_time(0):
				foot = routes["ranger"][3]
			foot = _bridge_dog_foot(foot) if _on_crossing() else foot+Vector2(-spacing*0.78,spacing*0.36)
		var h := _ppm(foot.y)*VIS.DOG_STATURE_M
		var clip: String = "idle" if rf.clip=="ranger_rise" else rf.clip
		var frame := int(dog_phase)%jack_frames.get_frame_count("walk") if clip=="walk" else 0
		jack.texture = jack_frames.get_frame_texture(clip,frame)
		jack.texture_filter = VIS.filter_for(jack.texture)
		var scale_factor := h/jack_body_px
		var bounds := VIS.logical_image(jack.texture).get_used_rect()
		jack.scale = Vector2.ONE*scale_factor
		jack.position = foot-Vector2(0,(float(bounds.end.y)-48)*scale_factor)
		jack.z_index = 30+int(foot.y)
		jack.modulate = Color(0.90,0.89,0.91)
		jack.visible = "ranger" in visible_roles
		jack_shadow.visible = jack.visible
		jack_shadow.position = foot
		jack_shadow.scale = Vector2(h/64,h*0.20/20)
	if is_instance_valid(insert):
		insert.visible = shot=="detail"
		world.visible = not insert.visible
		_seek_purse(t)

func _seek_purse(t: float) -> void:
	if action=="untouched":
		insert.transform = Transform2D(0,Vector2.ONE*1.025,0,Vector2(-2.5,-11.25))
		insert_result.visible = false
		return
	var bag := action=="all_in"
	var deep := action=="greedy"
	var reach := smoothstep(HANDOFF-(0.57 if bag else 0.49),HANDOFF,t)
	var lift := smoothstep(HANDOFF,HANDOFF+(0.32 if bag else 0.19),t)
	var pull := smoothstep(HANDOFF+(0.22 if bag else 0.08),HANDOFF+(0.78 if bag else (0.48 if deep else 0.66)),t)
	var zoom := lerpf(1.37,1.57,smoothstep(INSERT_IN,HANDOFF,t))
	if deep: zoom -= 0.13*smoothstep(HANDOFF,HANDOFF+0.20,t)
	if bag: zoom -= 0.15*pull
	insert.transform = Transform2D(0,Vector2.ONE*zoom,0,Vector2(65,414)*(1.0-zoom))

	# Move the pinch point, not the image origin. The greedy reach goes
	# deeper under the knuckles and the clench sends it straight back.
	var pinch := Vector2(260,148) if bag else Vector2(115,174)
	var contact := Vector2(332,461) if bag else (Vector2(301,490) if deep else Vector2(390,530))
	var wrist := contact+Vector2(222,292)*(1.0-reach)
	var angle := (0.31 if bag else 0.16) - 0.12*(1.0-reach)
	if bag:
		wrist += Vector2(28,-62)*lift + Vector2(298*pull,415*pull*pull)
		angle += 0.24*lift-0.26*pull
	elif deep:
		wrist += Vector2(42,-34)*lift + Vector2(305,262)*pull
		angle += 0.34*lift-0.38*pull
	else:
		wrist += Vector2(16,-38)*lift + Vector2(295*pull,296*pull*pull)
		angle += 0.10*lift-0.25*pull
	var ratio := Vector2(1280.0/1672.0,720.0/941.0)
	var pose := Transform2D(angle,ratio,0,wrist-(pinch*ratio).rotated(angle))
	var shadow := pose
	shadow.origin += Vector2(-9,10)+Vector2(-23,32)*(1.0-reach+lift)
	var shade := Color(0.045,0.018,0.012,0.50*reach*(1.0-lift))
	var loaded := t>=HANDOFF
	var in_frame := shot=="detail" and reach>0.0 and pull<1.0
	# Exchange the plate and grip together on the committed frame.
	insert_result.modulate.a = 1.0 if loaded else 0.0
	reaching_hand.transform = pose
	reach_shadow.transform = shadow
	reach_shadow.modulate = shade
	reaching_hand.visible = in_frame and not loaded
	reach_shadow.visible = reaching_hand.visible
	insert_grip.transform = pose
	grip_shadow.transform = shadow
	grip_shadow.modulate = shade
	insert_grip.visible = in_frame and loaded
	grip_shadow.visible = insert_grip.visible and lift<1.0
