extends RefCounted
## Scene04-only rear walk along the curved road, with depth projection.
## No RunState/save writes; the V2 owner still supplies clock, pause and finish.
const DIR := "res://assets/pixel/travel/campfire_without_master/rear_walk/"
const ROAD_CONTROL_NEAR := Vector2(1125,555)
const ROAD_CONTROL_FAR := Vector2(1055,430)
const GATE_EXIT := Vector2(1135,315)
const DEPTH_TRAVEL := 0.65
const ROAD_HORIZON_Y := 210.0
const VIS := preload("res://scripts/travel/travel_actor_visuals.gd")
const V3 := preload("res://scripts/travel/travel_v3_motion.gd")
const HAZE := preload("res://shaders/dressing_station_walk.gdshader")
static var frames: Dictionary = {}
static var soles: Dictionary = {}
var road := Curve2D.new()
var road_origin := Vector2.INF
var road_length := 0.0

func _prepare_road(origin: Vector2) -> void:
	if road_origin==origin: return
	road_origin=origin
	road.clear_points()
	road.bake_interval=2.0
	road.add_point(origin,Vector2.ZERO,ROAD_CONTROL_NEAR-origin)
	road.add_point(GATE_EXIT,ROAD_CONTROL_FAR-GATE_EXIT,Vector2.ZERO)
	road_length=road.get_baked_length()

func _road_sample(distance: float) -> Vector2:
	return road.sample_baked(clampf(distance,0.0,road_length),true)

func _road_tangent(distance: float) -> Vector2:
	return (_road_sample(distance+2.0)-_road_sample(distance-2.0)).normalized()

func build() -> bool:
	return build_for(["knight","ranger","mage"])

# Legacy callers still request all roles. V5 knows the exact committed party.
func build_for(party: Array) -> bool:
	if party.is_empty() or not party.all(func(role): return role in ["knight","ranger","mage"]): return false
	if not FileAccess.file_exists(DIR+"soles.json"): return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR+"soles.json"))
	if not parsed is Dictionary: return false
	for role in ["knight","ranger","mage"]:
		if not parsed.get(role) is Array or parsed[role].size()!=6: return false
		if frames.has(role): continue
		if not FileAccess.file_exists(DIR+role+".png"): return false
		var image := Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(DIR+role+".png"))!=OK or image.get_size()!=Vector2i(576,96): return false
		# Preserve source validation even for a role that is not being uploaded.
		if role not in party: continue
		var texture := ImageTexture.create_from_image(image)
		var animation := SpriteFrames.new()
		animation.remove_animation("default")
		animation.add_animation("walk")
		animation.set_animation_speed("walk",6.5)
		animation.set_animation_loop("walk",true)
		for cell in range(6):
			var atlas := AtlasTexture.new()
			atlas.atlas = texture
			atlas.region = Rect2(cell*96,0,96,96)
			animation.add_frame("walk",atlas)
		frames[role]=VIS.rear_frames(role,"ne",animation)
	soles=parsed
	return true

func _camp_gait_point(time: float, duration: float, index: int, count: int, depth_interval: float) -> Vector2:
	var depth := 1.0 + time / duration * DEPTH_TRAVEL + (count - 1 - index) * depth_interval
	if count == 1:
		depth += depth_interval
	var factor := 1.0 / depth
	var distance := clampf((1.0 - factor) / DEPTH_TRAVEL, 0.0, 1.0) * road_length
	var tangent := _road_tangent(distance)
	var lane := 0.0 if count == 1 or index == count - 1 else (-42.0 if index % 2 == 0 else 42.0)
	return _road_sample(distance) + Vector2(-tangent.y, tangent.x) * lane * factor

func stage(actors: Array[AnimatedSprite2D], roles: Array[String], contacts: Array[Vector2], ground: Node2D, time: float, duration: float, road_offset: Vector2, layout: Resource) -> void:
	_prepare_road(layout.party_origin)
	ground.contact_scales.resize(actors.size())
	ground.gait_phases.resize(actors.size())
	# Near-road screen spacing is converted once to longitudinal depth spacing.
	var depth_interval := float(layout.party_spacing)/road_length*0.65
	var trail := Vector2.ZERO
	for i in range(actors.size()):
		var actor := actors[i]
		var role := roles[i]
		if actor.sprite_frames!=frames[role]:
			actor.sprite_frames=frames[role]
			actor.texture_filter = VIS.frame_filter(actor.sprite_frames)
			actor.animation="walk"
			actor.modulate=Color.WHITE
			var material := ShaderMaterial.new()
			material.shader=HAZE
			actor.material=material
		# Arc-length sampling keeps bends smooth; reciprocal depth slows screen
		# travel and contracts intervals as the party approaches the gate.
		var depth := 1.0+time/duration*DEPTH_TRAVEL+(actors.size()-1-i)*depth_interval
		if actors.size()==1: depth+=depth_interval
		var factor := 1.0/depth
		var distance := clampf((1.0-factor)/DEPTH_TRAVEL,0.0,1.0)*road_length
		var tangent := _road_tangent(distance)
		var lane := 0.0 if actors.size()==1 or i==actors.size()-1 else (-42.0 if i%2==0 else 42.0)
		var normal := Vector2(-tangent.y,tangent.x)
		var foot := _road_sample(distance)+normal*lane*factor+road_offset
		trail-=tangent
		var path := _camp_gait_point.bind(duration, i, actors.size(), depth_interval)
		var height := V3.walk_height(frames[role]) * float(layout.party_scale) if not ground.gait_tracks.has(i) else 1.0
		var stature := func(p: Vector2) -> float: return height * (p.y - ROAD_HORIZON_Y) / (layout.party_origin.y - ROAD_HORIZON_Y)
		var phase := V3.actor_phase(ground, i, time, duration, path, stature)
		actor.frame=int(phase)%6
		# Ground-plane projection: equally tall people scale with sole height
		# above the road horizon, rather than shrinking independently of position.
		var ground_factor: float = (foot.y-road_offset.y-ROAD_HORIZON_Y)/(layout.party_origin.y-ROAD_HORIZON_Y)
		actor.scale=Vector2.ONE*float(layout.party_scale)*ground_factor
		actor.flip_h=false
		actor.position=foot-Vector2(0,(float(soles[role][actor.frame])-48.0)*actor.scale.y)
		contacts[i]=foot
		ground.contact_scales[i]=actor.scale.x*0.65
		(actor.material as ShaderMaterial).set_shader_parameter("haze_amount",clampf(0.04+(1.0-ground_factor)*0.42,0.04,0.34))
	ground.dust_direction=trail.normalized()
	# Keep nearer feet in front, while leaving the foreground/caption above all.
	var order: Array[int] = []
	var first := actors[0].get_index()
	for i in range(actors.size()):
		order.append(i)
		first=mini(first,actors[i].get_index())
	order.sort_custom(func(a: int,b: int) -> bool: return contacts[a].y<contacts[b].y)
	for index in range(order.size()): actors[order[index]].get_parent().move_child(actors[order[index]],first+index)

