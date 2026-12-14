extends "res://scripts/travel/cinematic_v5/forge_v5.gd"
## Isolated Act II batch 2 motion candidate. No RunState or live routing.
## The approved card is a reference, never a baked background with duplicated actors.
const MANIFEST := preload("res://resources/travel/act2/batch2_motion.json")
const MILL_MOTION := preload("res://shaders/act2_batch2_mill_motion.gdshader")
const ASSET_ROOT := "res://assets/pixel/travel/act2_batch2/"
const FILM_END := 9.6
const IN_END := 3.2
const OUT_START := 5.6
const BOARD_START := 4.8
const SAIL_START := 7.6
var profile: Dictionary = {}
var motion: Dictionary = {}
var event_id := ""
var missing_assets: Array[String] = []
var layer_nodes: Dictionary = {}
var layer_frames: Dictionary = {}
var hero_body: Dictionary = {}
var boarded: Dictionary = {}
var npc_shadows: Dictionary = {}
var texture_bounds: Dictionary = {}
var flour_particles: Array[Sprite2D] = []

static func supports_event(id: String, outcome: String) -> bool:
	return MANIFEST.data.has(id) and MANIFEST.data[id].branches.has(outcome)

# Data-source hooks let later staged packages reuse identical pose/gait logic.
func _event_profile(id: String) -> Dictionary:
	return MANIFEST.data.get(id, {})

func _asset_root() -> String:
	return ASSET_ROOT

func required_missing(id: String) -> Array[String]:
	var result: Array[String] = []
	var config := _event_profile(id)
	if config.is_empty():
		return result
	var folder := _asset_root() + str(config.folder) + "/"
	if not FileAccess.file_exists(folder+"plate.webp"):
		result.append(folder+"plate.webp")
	for key in config.layers:
		for file in config.layers[key].files:
			var path := _layer_path(folder,str(file))
			if not FileAccess.file_exists(path):
				result.append(path)
	return result

func _layer_path(folder: String, file: String) -> String:
	return file if file.begins_with("res://") else folder+file

func _vec(value: Array) -> Vector2:
	return Vector2(float(value[0]),float(value[1]))

func configure_event(id: String, party: Array, outcome: String) -> bool:
	available = false
	missing_assets.clear()
	var candidate := _event_profile(id)
	if candidate.is_empty() or not candidate.branches.has(outcome) or party.is_empty() or party.size()>3:
		return false
	var seen := {}
	for role in party:
		if role not in ROLES or seen.has(role):
			return false
		seen[role] = true
	missing_assets = required_missing(id)
	if not missing_assets.is_empty():
		return false
	event_id = id
	action = outcome
	profile = candidate
	motion = profile.branches[outcome]
	roles.assign(party)
	if is_instance_valid(world):
		world.free()
	actors.clear()
	shadows.clear()
	frames.clear()
	tracks.clear()
	party_feet.clear()
	current_frame.clear()
	layer_nodes.clear()
	layer_frames.clear()
	hero_body.clear()
	boarded.clear()
	npc_shadows.clear()
	texture_bounds.clear()
	flour_particles.clear()
	var folder := _asset_root() + str(profile.folder) + "/"
	var background := _load_texture(folder+"plate.webp")
	if background == null or background.get_size()!=Vector2(1280,720):
		return false
	world = Node2D.new()
	add_child(world)
	plate = _sprite(background,world,0,Vector2.ZERO,false)
	plate.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if profile.folder=="mill":
		var material := ShaderMaterial.new()
		material.shader=MILL_MOTION
		plate.material=material
		var grain := Image.create(3,3,false,Image.FORMAT_RGBA8)
		grain.fill(Color(0.88,0.78,0.62,0.65))
		var grain_texture := ImageTexture.create_from_image(grain)
		for i in 20:
			var particle := _sprite(grain_texture,world,530,Vector2.ZERO)
			particle.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
			flour_particles.append(particle)
	shadow_texture = _make_shadow()
	for key in profile.layers:
		var spec: Dictionary = profile.layers[key]
		var textures: Array[Texture2D] = []
		for file in spec.files:
			var tex := _load_texture(_layer_path(folder,str(file)))
			if tex == null or tex.get_size().x <= 0 or tex.get_size().y <= 0:
				return false
			textures.append(tex)
			var image := tex.get_image()
			if image.get_used_rect().size == Vector2i.ZERO:
				return false
			var h := image.get_height()
			var sole := image.get_region(Rect2i(0,maxi(0,h-12),image.get_width(),mini(12,h))).get_used_rect()
			texture_bounds[tex] = float(sole.position.x)+float(sole.size.x)*0.5
		layer_frames[key] = textures
		var node := _sprite(textures[0],world,int(spec.depth),Vector2.ZERO)
		node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		layer_nodes[key] = node
		if spec.get("actor",false):
			npc_shadows[key] = _shadow(shadow_texture,Vector2.ZERO,float(spec.height),int(spec.depth)-1)
	for role in roles:
		var set := VIS.side_frames(role)
		if set == null or set.get_frame_count("walk")!=6 or set.get_frame_count("idle")!=4:
			return false
		if role=="ranger":
			set=VIS.without_ranger_floor_marker(set)
		frames[role]=set
		hero_body[role]=V3.walk_height(set)
		actors[role]=_sprite(set.get_frame_texture("idle",0),world,620,Vector2.ZERO)
		shadows[role]=_shadow(shadow_texture,Vector2.ZERO,180,1)
		var rank := roles.find(role)
		tracks[role]=V3.gait(_gait_route.bind(rank),func(point): return _hero_height(role,point.y),FILM_END)
		tracks[role].pitch=maxf(0.083,float(tracks[role].total)/(FILM_END*8.5))
	available=true
	seek(0.0)
	return true

func _hero_height(role: String, y: float) -> float:
	return (float(profile.npc_height)+(y-_vec(profile.npc_foot).y)*0.42)*float(STATURE_M[role])/1.80

func _boat_offset(t: float) -> Vector2:
	return _vec(profile.get("sail",[-780,-36]))*smoothstep(SAIL_START,FILM_END,t)

func _board_time(rank: int) -> float:
	return BOARD_START+rank*0.52

func _route(t: float, rank: int) -> Vector2:
	var side := float(profile.side)
	var offset := Vector2(side*float(profile.gap)*rank,7.0*rank)
	var start := Vector2(1350.0 if side>0 else -80.0,float(profile.road_y))+offset
	var stop := _vec(profile.stop)+offset
	if t<IN_END:
		return start.lerp(stop,t/IN_END)
	if motion.get("boat_route",false):
		var board_at := _board_time(rank)
		var deck := _vec(profile.seats[rank])
		if t<=board_at:
			return stop
		if t<SAIL_START:
			var edge := Vector2(lerpf(stop.x,deck.x,0.35),495.0)
			var u := clampf((t-board_at)/1.45,0.0,1.0)
			return stop.lerp(edge,u/0.35) if u<0.35 else edge.lerp(deck,(u-0.35)/0.65)
		return deck+_boat_offset(t)
	if t<=OUT_START:
		return stop
	var finish := Vector2(1470.0 if side>0 else -190.0,float(profile.road_y))+offset
	return stop.lerp(finish,clampf((t-OUT_START)/(FILM_END-OUT_START),0.0,1.0))

func _gait_route(t: float, rank: int) -> Vector2:
	# Boat displacement is not locomotion. Exclude it from the gait distance.
	return _route(minf(t,SAIL_START) if motion.get("boat_route",false) else t,rank)

func _hero_moving(t: float, rank: int) -> bool:
	if t<IN_END:
		return true
	if motion.get("boat_route",false):
		var board_at := _board_time(rank)
		return t>board_at and t<minf(board_at+1.45,SAIL_START)
	return t>OUT_START

func _stage_hero(role: String, rank: int, t: float) -> void:
	var foot := _route(t,rank)
	var moving := _hero_moving(t,rank)
	var clip := "walk" if moving else "idle"
	var frame := posmod(int(V3.phase(tracks[role],t,rank*0.61)),6) if moving else posmod(int(t*3.0)+rank,4)
	var node: Sprite2D=actors[role]
	node.texture=frames[role].get_frame_texture(clip,frame)
	node.texture_filter=VIS.filter_for(node.texture)
	var before := _route(maxf(0.0,t-0.01),rank)
	var after := _route(minf(FILM_END,t+0.01),rank)
	var on_boat: bool = motion.get("boat_route",false) and t>=minf(_board_time(rank)+1.45,SAIL_START)
	node.flip_h=after.x<before.x if moving and absf(after.x-before.x)>0.001 else true if on_boat or motion.get("boat_route",false) and t>=_board_time(rank) else _vec(profile.npc_foot).x<foot.x
	var height := _hero_height(role,_vec(profile.seats[rank]).y if on_boat else foot.y)
	if motion.get("boat_route",false) and t>=_board_time(rank):
		height=lerpf(_hero_height(role,(_vec(profile.stop)+Vector2(0,7.0*rank)).y),float(profile.get("passenger_height",140))*float(STATURE_M[role])/1.8,smoothstep(_board_time(rank),_board_time(rank)+1.45,t))
	var ratio := height/float(hero_body[role])
	var used := VIS.logical_image(node.texture).get_used_rect()
	node.scale=Vector2.ONE*ratio
	node.position=foot-Vector2(0,(float(used.end.y)-48.0)*ratio)
	node.z_index=660 if on_boat else int(foot.y)+30
	var tone: Array=profile.get("tone",[1.0,1.0,1.0])
	node.modulate=Color(tone[0],tone[1],tone[2])
	var shadow: Sprite2D=shadows[role]
	shadow.position=foot
	shadow.scale=Vector2(height*0.52/64.0,height*0.105/20.0)
	shadow.visible=not on_boat and (not motion.get("boat_route",false) or t<_board_time(rank)+0.5)
	boarded[role]=on_boat
	party_feet[role]=foot
	current_frame[role]={"clip":clip,"frame":frame,"foot":foot,"height":height}

## Pose switches are discrete; coordinates interpolate, visibility is a held state.
func _sample(keys: Array,t: float,base: Dictionary) -> Dictionary:
	if keys.is_empty() or t<float(keys[0][0]):
		return base
	var prev: Array=keys[0]
	var following: Array=prev
	for key in keys:
		if float(key[0])<=t:
			prev=key
			following=key
		else:
			following=key
			break
	var result := base.duplicate()
	result.pose=int(prev[1])
	if prev.size()>=5:
		var a := Vector2(float(prev[2]),float(prev[3]))
		var b := Vector2(float(following[2]),float(following[3])) if following.size()>=5 else a
		var f := clampf((t-float(prev[0]))/maxf(0.001,float(following[0])-float(prev[0])),0.0,1.0)
		result.at=a.lerp(b,smoothstep(0.0,1.0,f))
		result.show=bool(prev[4])
	return result

# Integral of a linear run-up. Gear, stone and flour use one replayable clock.
func _drive_seconds(t: float) -> float:
	var since := maxf(0.0,t-4.9)
	const RUN_UP := 0.84
	return since*since/(2.0*RUN_UP) if since<RUN_UP else since-RUN_UP*0.5

func _stage_layer(key: String,t: float) -> void:
	var spec: Dictionary=profile.layers[key]
	var base := {"pose":0,"at":_vec(spec.at),"show":not bool(spec.get("hidden",false))}
	var value := _sample(motion.get(key,[]),t,base)
	var movement: Array=motion.get(key+"_motion",[])
	if not movement.is_empty() and t>=float(movement[0][0]):
		# Motion tracks change position/visibility, not the authored pose track.
		var moved := _sample(movement,t,value)
		value.at=moved.at
		value.show=moved.show
	var spin: bool=motion.get("spin",false) and t>=4.9
	if key=="smoke":
		value.at+=Vector2(sin(t*0.8)*8.0,-sin(t*0.55)*6.0)
	if key=="boatman" and value.show and t>=SAIL_START:
		value.pose=posmod(int((t-SAIL_START)*3.2),2)
	if motion.get("boat_route",false) and key in ["boat","hull_front","boatman"]:
		value.at+=_boat_offset(t)
	var node: Sprite2D=layer_nodes[key]
	var textures: Array=layer_frames[key]
	node.texture=textures[clampi(int(value.pose),0,textures.size()-1)]
	var height: float=float(spec.height)
	if spec.has("pose_heights"):
		height=float(spec.pose_heights[int(value.pose)])
	var size_px:=node.texture.get_size()
	node.scale=Vector2.ONE*height/size_px.y
	node.position=value.at if spec.get("center",false) else value.at-Vector2(0,height*0.5)
	if spec.get("actor",false):
		if spec.has("anchors"):
			var anchor := _vec(spec.anchors[int(value.pose)])
			node.position=value.at+(Vector2(0.5,0.5)-anchor)*size_px*node.scale
		else:
			node.position.x+=(size_px.x*0.5-float(texture_bounds[node.texture]))*node.scale.x
		var shadow: Sprite2D=npc_shadows[key]
		shadow.position=value.at
		shadow.visible=value.show and not (key=="boatman")
	node.visible=value.show
	node.rotation=_drive_seconds(t)*1.5 if key=="gear" and spin else 0.0
	if key=="smoke":
		node.modulate.a=0.65+0.15*sin(t*2.0)

func seek(time: float) -> void:
	if not available:
		return
	elapsed=clampf(time,0.0,FILM_END)
	for i in roles.size():
		_stage_hero(roles[i],i,elapsed)
	for key in layer_nodes:
		_stage_layer(key,elapsed)
	if profile.folder=="mill":
		var spin_time := _drive_seconds(elapsed) if motion.get("spin",false) else 0.0
		(plate.material as ShaderMaterial).set_shader_parameter("turns",spin_time)
		for i in flour_particles.size():
			var particle := flour_particles[i]
			var age := maxf(0.0,elapsed-5.06)
			var u := fposmod(age*(1.46+0.08*float(i%4))+i*0.073,1.0)
			var spread := sin(i*7.13)
			var release := smoothstep(0.0,0.45,age-u*0.55)
			particle.visible=spin_time>0.0
			particle.position=Vector2(1010.0+spread*(6.0+u*17.0)+u*u*11.0,461.0+u*u*76.0)
			particle.modulate.a=sin(u*PI)*release*0.85
			particle.scale=Vector2.ONE*(0.45+float(i%3)*0.28)
