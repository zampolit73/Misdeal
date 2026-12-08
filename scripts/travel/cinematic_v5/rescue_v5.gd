extends "res://scripts/travel/cinematic_v5/forge_v5.gd"
## Approved V5 ritual/rescue/companion films; presentation only.
## Scene-owned world paths and exact existing painted outcome states.
const CATALOG := preload("res://scripts/travel/batch_03_catalog.gd")
const REAR := preload("res://scripts/travel/campfire_walk.gd")
const PROFILE := "res://resources/travel/cinematic_v5/rescue_batch.json"
const IDS := ["black_altar", "chained_prisoner", "jack"]
const ARRIVAL := 2.45
const DEPARTURE := 4.02
const RISE_END := 3.86
const ALTAR_WALK_START := 4.34
const ALTAR_LAND := 4.66
const ALTAR_CONTACT := 3.96
const ALTAR_RECOVERY_ATLAS := "res://assets/pixel/travel/cinematic_v5/rescue_batch/altar_recovery.webp.b64"
# The abandoned outcome adds only this pouch to the original entry cel.
const ALTAR_LOOT_REGION := Rect2i(916, 298, 90, 50)
const ALTAR_POSE_TIMES := [0.0, HANDOFF, 3.44, 3.70, ALTAR_CONTACT, 4.16]
const DOG_JOIN := 5.10
# The four open-cell outcomes share the exact original open painting.
# The moving grille samples the closed master itself (no generated overlay).
const GATE_OPEN_ACTIONS := ["recruit", "mentor", "chains_relic", "chains_empty"]
const GATE_OPEN_END := 3.86
const GATE_HINGE_X := 1128.0
# Standing head-to-ground stature, not the tallest mid-stride bounding box.
# At the shelter the original 69-pixel-wide idle silhouette projects to 115 px,
# matching the existing painted animal (114 px). The same scale follows him.
const JACK_STATURE_M := VIS.DOG_STATURE_M
const JACK_ROUTE_SPACING_M := 0.67
const POSE_ATLAS := "res://assets/pixel/travel/cinematic_v5/rescue_batch/living_poses.webp.b64"
const POSE_ROWS := ["knight", "ranger", "mage", "jack"]
const POSE_CELL := 96
var scene_id := ""
var profile: Dictionary
var scene_data: Dictionary
var joining := ""
var action_role := ""
var waiting_layer: Sprite2D
var state_layer: Sprite2D
var treatment_layer: Sprite2D
var foreground: Sprite2D
var side_frames: Dictionary = {}
var living_poses: Dictionary = {}
var rear_frames: Dictionary
var walk_heights: Dictionary = {}
var rear_heights: Dictionary = {}
var routes: Dictionary = {}
var visible_roles: Array[String] = []
var prop_changed := false
var dog_foot := Vector2.ZERO
var dog_height := 0.0
var dog_clip := "idle"
var dog_track: Dictionary = {}
var dog_pose_index := 0
var iron_gate: Node2D
var gate_opening := 0.0
var altar_recovery: Array[Texture2D] = []
var altar_abandoned := false

static func scene_actions(id: String, party: Array) -> Array[String]:
	var result: Array[String] = []
	if id not in IDS: return result
	for key in CATALOG.scene_for(id).get("states", {}):
		if not CATALOG.action_for(id, str(key), party).is_empty(): result.append(str(key))
	return result

func _p(v: Array) -> Vector2:
	return Vector2(float(v[0]), float(v[1]))

func _path(points: Array, u: float) -> Vector2:
	var distance := 0.0
	for i in range(1, points.size()): distance += points[i-1].distance_to(points[i])
	var remaining := clampf(u, 0.0, 1.0) * distance
	for i in range(1, points.size()):
		var length: float = points[i-1].distance_to(points[i])
		if remaining <= length or i == points.size()-1:
			return points[i-1].lerp(points[i], clampf(remaining / maxf(length, 0.001), 0.0, 1.0))
		remaining -= length
	return points[-1]

func _points(values: Array) -> Array[Vector2]:
	var result: Array[Vector2] = []
	for value in values: result.append(_p(value))
	return result

func _layer(path: String, z: int) -> Sprite2D:
	var tex := _load_texture(CATALOG.ROOT.path_join(scene_data.folder).path_join(path))
	if tex == null or tex.get_size() != Vector2(1280,720): return null
	var sprite := _sprite(tex, world, z, Vector2.ZERO, false)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	return sprite

func _walk_height(set: SpriteFrames) -> float:
	var h := 1.0
	for i in set.get_frame_count("walk"):
		h = maxf(h, float(_logical_frame_bounds(set.get_frame_texture("walk", i)).size.y))
	return h

func _load_living_poses(party: Array, companion: bool) -> bool:
	# The committed post-resolution party already includes a joining hero.
	# Retain only immutable rows used by configurations of this film, never
	# upload a third hero or the dog solely because their art is in the atlas.
	var needed: Array = party.duplicate()
	if companion: needed.append("jack")
	if needed.all(func(role): return living_poses.has(role)): return true
	if not FileAccess.file_exists(POSE_ATLAS): return false
	var image := Image.new()
	if image.load_webp_from_buffer(Marshalls.base64_to_raw(FileAccess.get_file_as_string(POSE_ATLAS).strip_edges())) != OK: return false
	if image.get_size() != Vector2i(4*POSE_CELL,4*POSE_CELL): return false
	var decoded: Dictionary = {}
	for y in POSE_ROWS.size():
		var role: String = POSE_ROWS[y]
		var row: Array[Texture2D] = []
		var build_row := role in needed and not living_poses.has(role)
		for x in 4:
			var cel := image.get_region(Rect2i(x*POSE_CELL,y*POSE_CELL,POSE_CELL,POSE_CELL))
			# Preserve validation of the full original logical atlas, even
			# when some roles are not used by this movie.
			if cel.get_used_rect().size == Vector2i.ZERO: return false
			if build_row:
				row.append(VIS.living_texture(role,x,ImageTexture.create_from_image(cel)))
		if build_row: decoded[role] = row
	living_poses.merge(decoded)
	return true

func _load_altar_recovery() -> bool:
	if altar_recovery.size() == 6: return true
	if not FileAccess.file_exists(ALTAR_RECOVERY_ATLAS): return false
	var atlas := Image.new()
	if atlas.load_webp_from_buffer(Marshalls.base64_to_raw(FileAccess.get_file_as_string(ALTAR_RECOVERY_ATLAS).strip_edges())) != OK: return false
	if atlas.get_size() != Vector2i(864,576): return false
	var decoded: Array[Texture2D] = []
	for i in 6:
		var detail := atlas.get_region(Rect2i((i%3)*288,(i/3)*288,288,288))
		if detail.get_used_rect().size == Vector2i.ZERO: return false
		var logical := detail.duplicate() as Image
		logical.resize(96,96,Image.INTERPOLATE_LANCZOS)
		decoded.append(VIS._texture(detail,ImageTexture.create_from_image(logical)))
	altar_recovery = decoded
	return true

# Original abandon_loot contains the old dark-haired body plus the pouch.
# Within the exact pouch bounds, remove pixels shared with the old entry.
# This preserves the approved local prop without bringing back the old body.
func _altar_loot_layer(path: String) -> Sprite2D:
	var folder := CATALOG.ROOT.path_join(scene_data.folder)
	var outcome := _load_image(folder.path_join(path))
	var entry := _load_image(folder.path_join(str(scene_data.phases.entry)))
	if outcome == null or entry == null or outcome.get_size() != Vector2i(1280,720) or entry.get_size() != outcome.get_size(): return null
	var pouch := outcome.get_region(ALTAR_LOOT_REGION)
	var old_body := entry.get_region(ALTAR_LOOT_REGION)
	pouch.convert(Image.FORMAT_RGBA8)
	old_body.convert(Image.FORMAT_RGBA8)
	for y in pouch.get_height():
		for x in pouch.get_width():
			if pouch.get_pixel(x,y) == old_body.get_pixel(x,y):
				pouch.set_pixel(x,y,Color.TRANSPARENT)
	if pouch.get_used_rect().size == Vector2i.ZERO: return null
	var sprite := _sprite(ImageTexture.create_from_image(pouch),world,4,Vector2(ALTAR_LOOT_REGION.position),false)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	return sprite

func _place_altar_waiting() -> bool:
	# Exactly the same cel, anchor, projection and warm lighting used by the
	# approved rescue opening, even when Mage never joins the actual party.
	var source := VIS.side_frames("mage")
	if source == null or source.get_frame_count("walk") != 6: return false
	var foot := _p(profile.recovery_anchors[0])
	var factor := _ppm(maxf(foot.y,float(profile.elevated_support))) * float(STATURE_M["mage"]) / _walk_height(source)
	var bounds := _logical_frame_bounds(altar_recovery[0])
	waiting_layer.position = foot-Vector2(0,(float(bounds.end.y)-48.0)*factor)
	waiting_layer.scale = Vector2.ONE*factor
	waiting_layer.modulate = Color(0.88,0.82,0.78)
	return true

func _altar_pose(t: float) -> int:
	for i in range(ALTAR_POSE_TIMES.size()-1,0,-1):
		if t >= float(ALTAR_POSE_TIMES[i]): return i
	return 0

func configure_scene(id: String, party: Array, resolved_action: String, has_jack := false) -> bool:
	available = false
	_frame_bounds.clear()
	var state := CATALOG.action_for(id, resolved_action, party)
	if id not in IDS or state.is_empty() or resolved_action not in scene_actions(id,party): return false
	var companion := resolved_action == "recruited" if id == "jack" else has_jack and "ranger" in party
	if not FileAccess.file_exists(PROFILE) or not _load_living_poses(party, companion): return false
	var json: Variant = JSON.parse_string(FileAccess.get_file_as_string(PROFILE))
	if not json is Dictionary or not json.has(id): return false
	profile = json[id]
	scene_data = CATALOG.scene_for(id)
	scene_id = id
	action = resolved_action
	roles.assign(party)
	order.assign(roles)
	joining = str(state.party).substr(1) if str(state.party).begins_with("+") and id != "jack" else ""
	altar_abandoned = id == "black_altar" and str(state.party) == "mage lost"
	if id == "black_altar" and (joining == "mage" or altar_abandoned):
		if not _load_altar_recovery() or profile.get("recovery_anchors",[]).size()!=6: return false
	action_role = "ranger" if id == "jack" else (action if action in roles else "")
	if not action_role.is_empty():
		order.erase(action_role)
		order.push_front(action_role)
	if not joining.is_empty():
		order.erase(joining)
		order.append(joining)
	if action_role.is_empty() and action not in ["leave","passed","abandon"]:
		action_role = order[0]
	# The Jack card's committed outcome is authoritative, never the preview toggle.
	jack_present = action == "recruited" if id == "jack" else has_jack and "ranger" in roles
	if is_instance_valid(world): world.free()
	world = Node2D.new()
	world.name = "RescueWorld"
	add_child(world)
	waiting_layer = null
	iron_gate = null
	gate_opening = 0.0
	state_layer = null
	treatment_layer = null
	jack = null
	jack_shadow = null
	for dict in [actors, shadows, tracks, party_feet, current_frame, side_frames, walk_heights, rear_heights, routes]:
		dict.clear()
	visible_roles.clear()
	dog_track.clear()
	var texture := _load_texture(CATALOG.ROOT.path_join(scene_data.folder).path_join(scene_data.master))
	if texture == null or texture.get_size() != Vector2(1280,720): return false
	plate = V3.base_sprite(world, texture, id)
	plate.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	# The outcome layers are registered to the exact approved plate. Only the
	# three action-dependent layers can replace the current state.
	if not str(state.overlay).is_empty():
		state_layer = _altar_loot_layer(str(state.overlay)) if altar_abandoned else _layer(str(state.overlay), 2)
		if state_layer == null: return false
	if id == "chained_prisoner" and action in GATE_OPEN_ACTIONS:
		_build_iron_gate(texture)
	if not joining.is_empty() or str(state.party).ends_with(" lost") or id == "jack":
		if scene_id == "black_altar" and (joining == "mage" or altar_abandoned):
			# Match the actual playable Mage from the opening shot, not an
			# unrelated dark-haired painted stand-in. No second body on the altar.
			waiting_layer = _sprite(altar_recovery[0],world,3,Vector2.ZERO)
			waiting_layer.texture_filter = VIS.filter_for(waiting_layer.texture)
			if not _place_altar_waiting(): return false
		else:
			waiting_layer = _layer(str(scene_data.phases.entry), 3)
			if waiting_layer == null: return false
	if id == "jack" and action == "recruited":
		treatment_layer = _layer(str(scene_data.phases.treatment), 4)
		if treatment_layer == null: return false
	foreground = _layer(str(scene_data.planes.foreground), 1500)
	if foreground == null: return false
	shadow_texture = _make_shadow()
	if id in IDS:
		var rear := REAR.new()
		if not rear.build_for(order): return false
		rear_frames = REAR.frames
	for role in order:
		var source := VIS.side_frames(role)
		if source == null or source.get_frame_count("walk") != 6: return false
		var side := _ranger_without_floor_marker(source) if role == "ranger" else source
		side_frames[role] = side
		walk_heights[role] = _walk_height(side)
		rear_heights[role] = _walk_height(rear_frames[role])
		actors[role] = _sprite(side.get_frame_texture("idle", 0), world, 30, Vector2.ZERO)
		actors[role].texture_filter = VIS.filter_for(actors[role].texture)
		shadows[role] = _shadow(shadow_texture, Vector2.ZERO, 170.0, 20)
		routes[role] = _route(role)
		tracks[role] = V3.gait(_hero_foot.bind(role), _height.bind(role), DURATION)
		tracks[role].pitch = maxf(0.068, float(tracks[role].total)/(DURATION*8.5))
	if jack_present:
		jack_frames = VIS.side_frames("jack")
		if jack_frames == null or jack_frames.get_frame_count("walk") != 6: return false
		jack_body_px = VIS.DOG_REFERENCE_PX
		jack = _sprite(jack_frames.get_frame_texture("idle",0), world, 30, Vector2.ZERO)
		jack.texture_filter = VIS.filter_for(jack.texture)
		jack_shadow = _shadow(shadow_texture, Vector2.ZERO, 60.0, 20)
		dog_track = V3.gait(_dog_foot, _dog_height, DURATION)
		dog_track.pitch = maxf(0.06, float(dog_track.total)/(DURATION*9.0))
	available = true
	seek(0.0)
	return true

# Registered ironwork strips from the approved closed-cell master. Their
# UVs are the original pixel coordinates, so no new raster painting or
# opaque rectangle is carried with the leaf. Frame/hinge/lantern stay in the
# settled outcome plate. Transform the strips together toward the right jamb.
func _gate_strip(texture: Texture2D, points: Array) -> void:
	var strip := Polygon2D.new()
	strip.polygon = PackedVector2Array(points)
	strip.uv = strip.polygon
	strip.texture = texture
	strip.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	strip.antialiased = true
	iron_gate.add_child(strip)

func _build_iron_gate(texture: Texture2D) -> void:
	iron_gate = Node2D.new()
	iron_gate.name = "SourceIronGrille"
	# The kneeling prisoner is behind the leaf; the approaching visitor is
	# on the corridor side. This is the threshold's existing depth plane.
	iron_gate.z_index = 610
	world.add_child(iron_gate)
	# The arched transom and fixed hinge post are part of the station,
	# not the rectangular hinged leaf.
	for bar in [[527,538],[573,585],[625,637],[679,692],[735,747],[793,805],[852,866],[916,930],[980,996],[1046,1061],[1115,1127]]:
		var x := float(bar[0])
		var r := float(bar[1])
		var top := 161.0 - (x-527.0)*0.142
		var bottom := 551.0 + (x-527.0)*0.059
		_gate_strip(texture,[Vector2(x,top),Vector2(r,top-2.0),Vector2(r,bottom+4.0),Vector2(x,bottom+3.0)])
	for points in [
		[Vector2(529,147),Vector2(1126,63),Vector2(1126,78),Vector2(528,161)],
		[Vector2(526,258),Vector2(1127,212),Vector2(1127,229),Vector2(526,274)],
		[Vector2(526,538),Vector2(1127,574),Vector2(1127,590),Vector2(526,554)]
	]:
		_gate_strip(texture,points)
	iron_gate.hide()

func _seek_iron_gate(t: float) -> void:
	if not is_instance_valid(iron_gate): return
	gate_opening = smoothstep(HANDOFF,GATE_OPEN_END,t)
	iron_gate.visible = t >= HANDOFF and t < GATE_OPEN_END
	# Right hinge is fixed; slight downward perspective as the leaf swings
	# toward the corridor. At the end use the exact source open-edge painting.
	var angle := gate_opening*deg_to_rad(86.0)
	var scale_x := cos(angle)
	var slope := -0.045*sin(angle)
	iron_gate.transform = Transform2D(Vector2(scale_x,slope),Vector2(0.0,1.0),Vector2(GATE_HINGE_X*(1.0-scale_x),-GATE_HINGE_X*slope))

func _ppm(y: float) -> float:
	return maxf(1.0, (y - float(profile.horizon)) * float(profile.ppm_per_y))

func _height(foot: Vector2, role: String) -> float:
	var support := foot.y
	# The tabletop/steps elevate the sole without moving the figure deeper.
	if scene_id == "black_altar" and (role == joining or role == order[0]):
		support = maxf(support, float(profile.elevated_support))
	return _ppm(support) * float(STATURE_M[role])

func _route(role: String) -> Dictionary:
	var rank := order.find(role)
	var wait := _p(profile.wait[rank])
	var approach := _points(profile.entry)
	# At Jack's shelter companions continue along the road while Ranger
	# peels off toward the dog. Enter in their final longitudinal order;
	# starting the faster companions behind him made them walk through him.
	if scene_id == "jack" and order.size() > 1:
		var entry: Vector2 = approach[0]
		var trailing := order.size()-1-rank
		entry.x -= 180.0*trailing
		if rank == 0:
			approach[0] = entry
			approach.append_array(_points(profile.approach))
		else:
			entry.y = wait.y+12.0
			approach.assign([entry,Vector2(100,wait.y+6.0),wait])
	# Trailing heroes stay on the open lane instead of climbing into props.
	elif rank == 0:
		approach.append_array(_points(profile.approach))
	else:
		var offset := Vector2(180.0*rank, 14.0*rank)
		for i in approach.size(): approach[i] -= Vector2(offset.x, -offset.y)
		approach.append(wait)
	if approach[-1] != wait: approach.append(wait)
	var exit: Array[Vector2] = [wait]
	if scene_id == "jack":
		var road := _points(profile.exit)
		var tail := order.size()-1-rank
		if rank == 0: exit.append_array(road.slice(0,road.size()-tail))
		else: exit.append_array(road.slice(rank+1,road.size()-tail))
	elif scene_id == "black_altar":
		if rank == 0: exit.append_array(_points(profile.exit))
		elif rank == 1: exit.append_array([Vector2(450,607),Vector2(315,553),Vector2(218,492)])
		else: exit.append_array([Vector2(285,575),Vector2(220,505),Vector2(186,445)])
	else:
		if rank == 0: exit.append_array(_points(profile.exit))
		elif rank == 1: exit.append_array([Vector2(430,617),Vector2(285,585),Vector2(170,535),Vector2(100,500)])
		else: exit.append_array([Vector2(285,585),Vector2(170,535),Vector2(100,500),Vector2(60,474)])
	return {"in":approach, "wait":wait, "out":exit}

func _hero_foot(time: float, role: String) -> Vector2:
	if role == joining:
		var path := _points(profile.join)
		if scene_id == "black_altar":
			# Recline and sit at the table edge, lower to the upper dais,
			# regain balance there, then walk the existing two stone steps.
			if time < ALTAR_WALK_START:
				return _p(profile.recovery_anchors[_altar_pose(time)])
			if time < ALTAR_LAND:
				return _path(path.slice(0,3), smoothstep(ALTAR_WALK_START,ALTAR_LAND,time))
			return _path(path.slice(2), smoothstep(ALTAR_LAND,DURATION,time))
		if time <= RISE_END: return path[0]
		return _path(path, smoothstep(RISE_END, DURATION, time))
	var route: Dictionary = routes[role]
	if time < ARRIVAL:
		return _path(route["in"], smoothstep(0.0, ARRIVAL, time))
	if time < DEPARTURE: return route.wait
	return _path(route.out, smoothstep(DEPARTURE, DURATION, time))

func _dog_height(foot: Vector2) -> float:
	return _ppm(foot.y) * JACK_STATURE_M

func _dog_foot(time: float) -> Vector2:
	var ranger_foot := _hero_foot(time, "ranger")
	var h := _ppm(ranger_foot.y) * JACK_ROUTE_SPACING_M
	var follow := ranger_foot + Vector2(-h*0.56, h*0.90)
	if scene_id == "black_altar": follow.y = maxf(follow.y, 565.0)
	if scene_id == "jack":
		var delayed := _hero_foot(maxf(0.0,time-0.24), "ranger")
		var dh := _ppm(delayed.y) * JACK_ROUTE_SPACING_M
		follow = delayed + Vector2(-dh*0.18,dh*0.73)
		var path := _points(profile.join)
		if time <= RISE_END: return path[0]
		if time < DOG_JOIN:
			# Join the Ranger's actual route, not an invented hero-slot.
			var target := _hero_foot(DOG_JOIN-0.24, "ranger")
			var th := _ppm(target.y) * JACK_ROUTE_SPACING_M
			target += Vector2(-th*0.18, th*0.73)
			return _path([path[0],path[1],path[2],path[3],target], smoothstep(RISE_END,DOG_JOIN,time))
	return follow

func _camera(t: float) -> Transform2D:
	var e := smoothstep(0.65,ARRIVAL,t)*(1.0-smoothstep(DEPARTURE,6.35,t))
	var zoom := 1.012 + e*(0.16 if scene_id == "jack" else 0.12)
	var focus := Vector2(640,360).lerp(_p(profile.focus), 0.82*e)
	return Transform2D(0, Vector2.ONE*zoom, 0, Vector2(
		clampf(640-focus.x*zoom,1280-1280*zoom,0), clampf(360-focus.y*zoom,720-720*zoom,0)))

func _place_hero(role: String, t: float) -> void:
	var actor: Sprite2D = actors[role]
	var shade: Sprite2D = shadows[role]
	var foot := _hero_foot(t,role)
	var velocity := _hero_foot(minf(DURATION,t+0.055),role) - _hero_foot(maxf(0,t-0.055),role)
	var moving := velocity.length()>0.7
	var present := role != joining or t >= HANDOFF
	var phase := V3.phase(tracks[role], t, float(order.find(role))*0.53)
	var facing := velocity
	if not moving and t>DEPARTURE:
		facing = foot - _hero_foot(maxf(0,t-0.24),role)
	var rear := facing.y < -0.25 and ((scene_id == "jack" and foot.x > 890) or (scene_id != "jack" and t>DEPARTURE and foot.x < 330 and facing.x < 0))
	var set: SpriteFrames = rear_frames[role] if rear else side_frames[role]
	var clip := "walk" if moving else "idle"
	var frame := int(phase)%6 if moving else int(t*2.4)%4
	# Dedicated living poses are independent of the combat animation library.
	# A planted kneel and a supported rise retain the physical limb lengths.
	var pose_index := -1
	var altar_pose := role == joining and scene_id == "black_altar" and t < ALTAR_WALK_START
	if altar_pose:
		clip = "altar_recovery"
		pose_index = _altar_pose(t)
	elif role == joining and t >= HANDOFF and t < RISE_END:
		clip = "rise"
		pose_index = 2 if t < HANDOFF+0.23 else (3 if t < RISE_END-0.15 else 0)
	elif role == action_role and t > ARRIVAL+0.11 and t < HANDOFF+0.45 and action not in ["passed","leave","abandon"]:
		if role == "mage":
			# Preserve the previously authored staff-cast, not a defeat pose.
			clip = "attack"
			var u := sin(PI*smoothstep(ARRIVAL+0.11,HANDOFF+0.45,t))
			frame = mini(4,int(u*4.8))
		else:
			clip = "kneel"
			pose_index = 1 if t < 2.82 else (2 if t < HANDOFF+0.12 else 3)
	var height := _height(foot, role)
	var factor := height / float(rear_heights[role] if rear and pose_index < 0 else walk_heights[role])
	if pose_index >= 0:
		frame = pose_index
		actor.texture = altar_recovery[pose_index] if altar_pose else living_poses[role][pose_index]
		actor.texture_filter = VIS.filter_for(actor.texture)
	else:
		actor.texture = set.get_frame_texture("walk", 0) if rear and clip == "idle" else set.get_frame_texture(clip, frame)
		actor.texture_filter = VIS.filter_for(actor.texture)
	var bounds := _logical_frame_bounds(actor.texture)
	actor.position = foot - Vector2(0,(float(bounds.end.y)-48.0)*factor)
	actor.scale = Vector2.ONE*factor
	# Hold the action-facing orientation when velocity drops to zero.
	actor.flip_h = false if altar_pose else (facing.x < -0.5 if moving or t > DEPARTURE else false)
	# On the altar steps his movement is mostly along the depth axis. Keep
	# his exit-facing side rather than turn toward the wall for one stride.
	if scene_id == "black_altar" and role == joining and not altar_pose:
		actor.flip_h = true
	actor.visible = present
	actor.z_index = 30+int(foot.y)
	actor.modulate = Color(0.88,0.82,0.78) if scene_id == "black_altar" else (Color(0.94,0.86,0.78) if scene_id == "chained_prisoner" else Color(0.94,0.92,0.89))
	shade.position = foot
	shade.scale = Vector2(height*0.55/64.0,height*0.10/20.0)
	shade.visible = present and not (role == joining and scene_id == "black_altar" and t < ALTAR_CONTACT)
	if altar_pose and t < HANDOFF:
		waiting_layer.position = actor.position
		waiting_layer.scale = actor.scale
		waiting_layer.modulate = actor.modulate
	party_feet[role] = foot
	current_frame[role] = {"clip":clip,"frame":frame,"phase":phase,"foot":foot,"height":height}
	if present: visible_roles.append(role)

func _place_dog(t: float) -> void:
	dog_foot = _dog_foot(t)
	dog_height = _dog_height(dog_foot)
	var velocity := _dog_foot(minf(DURATION,t+0.055)) - _dog_foot(maxf(0,t-0.055))
	var moving := velocity.length()>0.7
	dog_clip = "walk" if moving else "idle"
	var index := int(V3.phase(dog_track,t))%6 if moving else int(t*2.4)%4
	dog_pose_index = -1
	if scene_id == "jack" and t >= HANDOFF and t < RISE_END:
		dog_clip = "rise"
		var u := (t-HANDOFF)/(RISE_END-HANDOFF)
		dog_pose_index = 1 if u < 0.25 else (2 if u < 0.55 else (3 if u < 0.80 else 0))
	jack.texture = living_poses["jack"][dog_pose_index] if dog_pose_index >= 0 else jack_frames.get_frame_texture(dog_clip,index)
	jack.texture_filter = VIS.filter_for(jack.texture)
	var factor := dog_height/jack_body_px
	var bounds := _logical_frame_bounds(jack.texture)
	jack.scale = Vector2.ONE*factor
	jack.position = dog_foot-Vector2(0,(float(bounds.end.y)-48.0)*factor)
	jack.z_index = 30+int(dog_foot.y)
	jack.flip_h = velocity.x < -0.5
	jack.modulate = Color(0.95,0.90,0.85)
	jack.visible = ("ranger" in visible_roles) and (scene_id != "jack" or t >= HANDOFF)
	jack_shadow.visible = jack.visible
	jack_shadow.position = dog_foot
	jack_shadow.scale = Vector2(dog_height/64.0,dog_height*0.19/20.0)

func seek(time: float) -> void:
	if not available: return
	elapsed = clampf(time,0,DURATION)
	var t := elapsed
	var after := t>=HANDOFF
	prop_changed = after and is_instance_valid(state_layer) and action not in ["leave","passed"]
	world.transform = _camera(t)
	(plate.material as ShaderMaterial).set_shader_parameter("elapsed",t)
	# Never show a painted recruit and the matching live one together.
	if is_instance_valid(state_layer):
		state_layer.visible = after
		# The original open-cell state is the clean interior behind the moving grille.
		state_layer.modulate.a = 1.0 if scene_id == "chained_prisoner" or is_instance_valid(waiting_layer) else smoothstep(HANDOFF,HANDOFF+0.18,t)
	if is_instance_valid(waiting_layer):
		waiting_layer.visible = altar_abandoned or not after
		if is_instance_valid(treatment_layer):
			waiting_layer.visible = t < ARRIVAL
			treatment_layer.visible = t >= ARRIVAL and not after
	_seek_iron_gate(t)
	visible_roles.clear()
	for role in order: _place_hero(role,t)
	if is_instance_valid(jack): _place_dog(t)
