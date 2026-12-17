extends "res://scripts/travel/act2_batch6_motion.gd"
## Gate approach: local staging only, with true catalog outcomes.
const GATE := preload("res://resources/travel/act2/batch7_motion.json")
const GATE_ROOT := "res://assets/pixel/travel/act2_batch7/"
const LIVING_ATLAS := "res://assets/pixel/travel/cinematic_v5/rescue_batch/living_poses.webp.b64"
var rest_poses: Dictionary = {}
var _transport_only := false

func show_transport_only() -> void:
	_transport_only = event_id == "act2_gart_last_offer" and action == "evacuate"
	seek(elapsed)

static func supports_gate_event(id: String, outcome: String) -> bool:
	return GATE.data.has(id) and GATE.data[id].branches.has(outcome)

func _event_profile(id: String) -> Dictionary:
	return GATE.data.get(id, {})

func _asset_root() -> String:
	return GATE_ROOT

func configure_event(id: String, party: Array, outcome: String) -> bool:
	_transport_only = false
	rest_poses.clear()
	if not super.configure_event(id,party,outcome):
		return false
	if id != "act2_last_lodging" or outcome != "rest":
		return true
	var image := Image.new()
	if image.load_webp_from_buffer(Marshalls.base64_to_raw(FileAccess.get_file_as_string(LIVING_ATLAS).strip_edges())) != OK or image.get_size()!=Vector2i(384,384):
		available=false
		return false
	for role in roles:
		var row := ROLES.find(role)
		var cels: Array[Texture2D] = []
		for index in [1,2,3]:
			var cel := image.get_region(Rect2i(index*96,row*96,96,96))
			cels.append(VIS.living_texture(role,index,ImageTexture.create_from_image(cel)))
		rest_poses[role]=cels
	return true

func _route(t: float, rank: int) -> Vector2:
	# Stay with the carters, instead of taking Gart's private way through the gate.
	if event_id=="act2_gart_last_offer" and action=="stay":
		return super._route(minf(t,OUT_START),rank)
	var foot := super._route(t,rank)
	if event_id=="act2_last_lodging":
		# The broad kneeling ranger needs more space than the upright formation.
		if rank==1:
			foot.x-=5.0
		elif rank==2:
			foot.x-=42.0
	return foot

func _hero_moving(t: float, rank: int) -> bool:
	if event_id=="act2_gart_last_offer" and action=="stay" and t>=IN_END:
		return false
	return super._hero_moving(t,rank)

func _stage_hero(role: String,rank: int,t: float) -> void:
	super._stage_hero(role,rank,t)
	var begin := 3.6+rank*0.12
	var end := 5.48-rank*0.06
	if not rest_poses.has(role) or t<begin or t>=end:
		return
	var pose := 0 if t<begin+0.22 else (2 if t>=end-0.20 else 1)
	var actor: Sprite2D=actors[role]
	actor.texture=rest_poses[role][pose]
	actor.texture_filter=VIS.filter_for(actor.texture)
	var foot: Vector2=party_feet[role]
	var bounds := VIS.logical_image(actor.texture).get_used_rect()
	actor.position=foot-Vector2(0,(float(bounds.end.y)-48.0)*actor.scale.y)
	current_frame[role].clip="kneel"
	current_frame[role].frame=pose

func _stage_layer(key: String,t: float) -> void:
	if _transport_only and key == "carters":
		layer_nodes[key].hide()
		npc_shadows[key].hide()
		return
	super._stage_layer(key,t)
	var spec: Dictionary = profile.layers[key]
	var node: Sprite2D = layer_nodes[key]
	if spec.has("seat_pose") and node.texture==layer_frames[key][int(spec.seat_pose)]:
		# Seated passengers are on a raised deck, not shrinking into the road.
		var seat_y: float=float(spec.seat_floor_y)
		var foot: Vector2=npc_shadows[key].position
		var base_y: float=_vec(spec.at).y
		var ratio: float=_adult_height(seat_y)/_adult_height(foot.y) if spec.get("ground_track",false) else _adult_height(seat_y)/_adult_height(base_y)
		node.position=foot+(node.position-foot)*ratio
		node.scale*=ratio
		npc_shadows[key].hide()
		node.z_index=int(spec.get("seat_depth",seat_y+2))

	if event_id=="act2_gart_last_offer" and action=="evacuate" and key=="carters" and t>=5.0:
		var foot: Vector2=npc_shadows[key].position
		var factor := _adult_height(619.0)/_adult_height(foot.y)
		node.position=foot+(node.position-foot)*factor
		node.scale*=factor
		node.z_index=599
		npc_shadows[key].hide()
