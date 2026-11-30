extends "res://scripts/travel/cinematic_v5/forge_v5.gd"
## Act II candidate films. Only resolved scene/action and actual party enter.
## Coordinates and prop state are presentation data; seek is pure and replayable.
const PROFILES := preload("res://resources/travel/act2/batch1.json")
const ASSETS := "res://assets/pixel/travel/act2_batch1/"
const LENGTH := 8.4
const ARRIVE := 3.1
const EXCHANGE := 3.8
const LEAVE := 4.8
const EVENT_IDS := ["act2_southern_ruts", "act2_seed_sack", "act2_horseshoe_on_door"]

var event_id := ""
var profile: Dictionary
var npc: Sprite2D
var npc_shadow: Sprite2D
var prop: Sprite2D
var extra: Sprite2D
var purse: Sprite2D
var cels: Array[Texture2D] = []
var foot_anchors: Array[float] = []
var npc_pose := 0
var actor_heights: Dictionary = {}
var prop_state := ""

static func supports(id: String, choice: String) -> bool:
	return id in EVENT_IDS and choice in PROFILES.data[id].actions

func _point(key: String) -> Vector2:
	var p: Array = profile[key]
	return Vector2(float(p[0]), float(p[1]))

func _height(role: String, y: float) -> float:
	var stature := 1.80 if role == "npc" else float(STATURE_M[role])
	return (float(profile.npc_height) + (y - _point("npc_foot").y) * 0.42) * stature / 1.80

# The route approaches the roadside interaction from its open side, then
# returns to the same unobstructed lane. Followers queue away from the NPC;
# they never occupy the focal action zone, even with all three roles.
func _path(t: float, rank: int) -> Vector2:
	var side := float(profile.approach_side)
	var offset := Vector2(side * float(profile.gap) * rank, 7.0 * rank)
	var start := Vector2(1340.0 if side > 0 else -60.0, float(profile.lane_y)) + offset
	var stop := _point("lead_stop") + offset
	var finish := Vector2(1460.0 if side > 0 else -180.0, float(profile.lane_y)) + offset
	if t < ARRIVE:
		return start.lerp(stop, t / ARRIVE)
	if t <= LEAVE:
		return stop
	var u := clampf((t - LEAVE) / (LENGTH - LEAVE), 0.0, 1.0)
	return stop.lerp(finish, u)

# The exact approved side Knight, Ranger and Mage idle/walk sheets face RIGHT.
# Walking mirrors only for negative horizontal velocity. When stationary every
# hero looks toward the local interaction; no change to shared atlas or Act I.
func _looks_left(t: float, rank: int, foot: Vector2, walking: bool) -> bool:
	if not walking:
		return _point("npc_foot").x < foot.x
	var before := _path(maxf(0.0,t-0.02),rank)
	var after := _path(minf(LENGTH,t+0.02),rank)
	return after.x < before.x

func _read_cel(path: String) -> Texture2D:
	var tex := _load_texture(path)
	return tex if tex != null and tex.get_size().x > 0 and tex.get_size().y > 0 else null

func configure_event(id: String, party: Array, choice: String) -> bool:
	available = false
	if not supports(id, choice) or party.is_empty() or party.size() > 3:
		return false
	var unique := {}
	for role in party:
		if role not in ROLES or unique.has(role):
			return false
		unique[role] = true
	event_id = id
	action = choice
	profile = PROFILES.data[id]
	roles.assign(party)
	order.assign(party)
	if is_instance_valid(world):
		world.free()
	actors.clear()
	shadows.clear()
	frames.clear()
	tracks.clear()
	party_feet.clear()
	current_frame.clear()
	actor_heights.clear()
	cels.clear()
	foot_anchors.clear()
	var root_path := ASSETS + str(profile.asset) + "/"
	var base := _load_texture(root_path + "plate.webp")
	if base == null or base.get_size() != Vector2(1280,720):
		return false
	for i in 6:
		var cel := _read_cel(root_path + "cel_%d.webp" % i)
		if cel == null:
			return false
		cels.append(cel)
		# Register sole centre from the lowest silhouette strip, not from the
		# changing hand/hammer width. Preserves stance across authored poses.
		var img := cel.get_image()
		var h := img.get_height()
		var strip := img.get_region(Rect2i(0,maxi(0,h-12),img.get_width(),mini(12,h)))
		var bounds := strip.get_used_rect()
		foot_anchors.append(float(bounds.position.x)+float(bounds.size.x)*0.5)
	world = Node2D.new()
	add_child(world)
	plate = _sprite(base,world,0,Vector2.ZERO,false)
	plate.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if event_id == EVENT_IDS[2]:
		var material := ShaderMaterial.new()
		material.shader = LIGHT
		material.set_shader_parameter("scene_kind", -1)
		material.set_shader_parameter("local_lights", PackedVector4Array([Vector4(154,271,42,45),Vector4.ZERO,Vector4.ZERO]))
		plate.material = material
	shadow_texture = _make_shadow()
	npc = _sprite(cels[0],world,10,Vector2.ZERO)
	npc_shadow = _shadow(shadow_texture,Vector2.ZERO,170,1)
	prop = _sprite(cels[4] if event_id != EVENT_IDS[1] else cels[3],world,11,Vector2.ZERO)
	extra = _sprite(cels[5] if event_id == EVENT_IDS[2] else cels[4],world,11,Vector2.ZERO)
	purse = _sprite(cels[5],world,12,Vector2.ZERO)
	for node in [npc,prop,extra,purse]:
		node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	for role in roles:
		var set := VIS.side_frames(role)
		if set == null or set.get_frame_count("walk") != 6 or set.get_frame_count("idle") != 4:
			return false
		if role == "ranger":
			set = VIS.without_ranger_floor_marker(set)
		frames[role] = set
		actor_heights[role] = V3.walk_height(set)
		actors[role] = _sprite(set.get_frame_texture("walk",0),world,30,Vector2.ZERO)
		shadows[role] = _shadow(shadow_texture,Vector2.ZERO,200,1)
		var rank := order.find(role)
		tracks[role] = V3.gait(_path.bind(rank),func(point): return _height(role,point.y),LENGTH)
		tracks[role].pitch = maxf(0.083,float(tracks[role].total)/(LENGTH*8.5))
	available = true
	seek(0.0)
	return true

func _place(node: Sprite2D, foot: Vector2, height: float, depth: int) -> void:
	var tex_size := node.texture.get_size()
	node.scale = Vector2.ONE * height / tex_size.y
	node.position = foot - Vector2(0,height*0.5)
	node.z_index = depth

func _hero(role: String, rank: int, t: float) -> void:
	var foot := _path(t,rank)
	var walking := t < ARRIVE or t > LEAVE
	var clip := "walk" if walking else "idle"
	var phase := V3.phase(tracks[role],t,rank*0.61)
	var frame := int(phase)%6 if walking else int((t-ARRIVE)*3.0+rank)%4
	var node: Sprite2D = actors[role]
	node.texture = frames[role].get_frame_texture(clip,frame)
	node.texture_filter = VIS.filter_for(node.texture)
	node.flip_h = _looks_left(t,rank,foot,walking)
	var height := _height(role,foot.y)
	var ratio := height / float(actor_heights[role])
	var bounds := VIS.logical_image(node.texture).get_used_rect()
	node.scale = Vector2.ONE*ratio
	node.position = foot - Vector2(0,(float(bounds.end.y)-48.0)*ratio)
	node.z_index = int(foot.y)+30
	var tone: Array = profile.tone
	node.modulate = Color(tone[0],tone[1],tone[2])
	var shadow: Sprite2D = shadows[role]
	shadow.position = foot
	shadow.scale = Vector2(height*0.52/64.0,height*0.105/20.0)
	party_feet[role] = foot
	current_frame[role] = {"clip":clip,"frame":frame,"foot":foot,"height":height}

func seek(time: float) -> void:
	if not available:
		return
	elapsed = clampf(time,0.0,LENGTH)
	var t := elapsed
	var emphasis := smoothstep(1.0,ARRIVE,t)*(1.0-smoothstep(LEAVE,LENGTH,t))
	var zoom := 1.0+0.038*emphasis
	var focus := _point("lead_stop")
	world.transform = Transform2D(0.0,Vector2.ONE*zoom,0.0,Vector2(clampf(640.0-focus.x*zoom,1280.0-1280.0*zoom,0.0),-(zoom-1.0)*360.0))
	if plate.material is ShaderMaterial:
		plate.material.set_shader_parameter("elapsed",t)
	for i in roles.size():
		_hero(roles[i],i,t)
	var lead: Vector2 = party_feet[roles[0]]
	var npc_foot := _point("npc_foot")
	var base_prop := _point("prop_foot")
	var base_extra := _point("extra_foot")
	var handoff := smoothstep(EXCHANGE-0.22,EXCHANGE+0.28,t)
	npc_pose = 0
	extra.visible = event_id != EVENT_IDS[0]
	purse.visible = false
	prop.visible = true
	prop.rotation = 0.0
	prop_state = "waiting"
	match event_id:
		"act2_southern_ruts":
			if action == "guide":
				npc_pose = 1 if t < EXCHANGE else 2
				purse.visible = t >= ARRIVE and t <= EXCHANGE+0.36
				var coin_foot := (lead-Vector2(55,87)).lerp(npc_foot+Vector2(24,-100),handoff)
				_place(purse,coin_foot,23,int(lead.y)+50)
				prop_state = "deserter_helped" if t >= EXCHANGE else "waiting"
				_place(prop,base_prop,float(profile.prop_height),499)
			else:
				npc_pose = 1 # pose 0 has a baked wheel, kept in the source only
				var roll := base_prop.lerp(lead+Vector2(-85,5),handoff)
				_place(prop,roll,float(profile.prop_height),int(roll.y)+40)
				prop.rotation = (roll.x-base_prop.x)/maxf(1.0,float(profile.prop_height)*0.5)
				prop_state = "wheel_removed" if t >= EXCHANGE else "waiting"
		"act2_seed_sack":
			npc_pose = 0 if t < ARRIVE else (1 if t < EXCHANGE+0.25 else 2)
			_place(prop,base_prop,float(profile.prop_height),520)
			var supply := base_extra
			if action == "rations":
				supply = base_extra.lerp(lead+Vector2(45,-78),handoff)
				extra.visible = t < EXCHANGE+0.28
				prop_state = "ration_taken" if t >= EXCHANGE else "waiting"
			else:
				purse.visible = t >= ARRIVE and t <= EXCHANGE+0.36
				_place(purse,(lead+Vector2(45,-95)).lerp(npc_foot+Vector2(-28,-105),handoff),23,int(lead.y)+50)
				prop_state = "seed_saved" if t >= EXCHANGE else "waiting"
			_place(extra,supply,float(profile.extra_height),int(lead.y)+45 if action == "rations" and t >= EXCHANGE-0.22 else int(supply.y)+36)
		"act2_horseshoe_on_door":
			npc_pose = 0
			if action == "repair":
				if t > ARRIVE and t < EXCHANGE+0.28:
					npc_pose = 1 if t < EXCHANGE-0.10 else 2
				var buckle := base_prop.lerp(lead+Vector2(-55,-100),handoff)
				_place(prop,buckle,float(profile.prop_height),int(lead.y)+45)
				prop.visible = t < EXCHANGE+0.4
				prop_state = "equipment_repaired" if t >= EXCHANGE else "waiting"
			else:
				npc_pose = 3 if t >= ARRIVE and t < LEAVE else 0
				_place(prop,base_prop,float(profile.prop_height),500)
				base_extra = base_extra.lerp(npc_foot+Vector2(60,-90),handoff).lerp(base_prop+Vector2(12,-2),smoothstep(EXCHANGE+0.25,LEAVE,t))
				prop_state = "road_iron_left" if t >= EXCHANGE else "waiting"
			_place(extra,base_extra,float(profile.extra_height),505)
	npc.texture = cels[npc_pose]
	_place(npc,npc_foot,float(profile.npc_pose_heights[npc_pose]),int(npc_foot.y)+30)
	npc.position.x += (npc.texture.get_size().x*0.5-foot_anchors[npc_pose])*npc.scale.x
	npc_shadow.position = npc_foot
	npc_shadow.scale = Vector2(float(profile.npc_height)*0.52/64.0,float(profile.npc_height)*0.105/20.0)
