extends "res://scripts/travel/act2_batch2_motion.gd"
## Forest production profiles reuse the exact batch 2 actor and track sampler.
const FOREST := preload("res://resources/travel/act2/batch3_motion.json")
const FOREST_ROOT := "res://assets/pixel/travel/act2_batch3/"

static func supports_forest_event(id: String, outcome: String) -> bool:
	return FOREST.data.has(id) and FOREST.data[id].branches.has(outcome)

func _event_profile(id: String) -> Dictionary:
	return FOREST.data.get(id, {})

func _asset_root() -> String:
	return FOREST_ROOT

func _stage_layer(key: String,t: float) -> void:
	super._stage_layer(key,t)
	# Preserve the stationary logs, only the flame luminance varies.
	if key == "fire":
		var value := 0.94 + 0.045*sin(t*8.4) + 0.035*sin(t*13.1)
		layer_nodes[key].modulate=Color(value,value,value,1.0)

# Reuse the already approved Act I living kneel/rise cels; never use death frames.
const LIVING_ATLAS := "res://assets/pixel/travel/cinematic_v5/rescue_batch/living_poses.webp.b64"
var rest_poses: Dictionary = {}

func configure_event(id: String,party: Array,outcome: String) -> bool:
	rest_poses.clear()
	if not super.configure_event(id,party,outcome):
		return false
	if id != "act2_hunter_shelter" or outcome != "rest":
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
