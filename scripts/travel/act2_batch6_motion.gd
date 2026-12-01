extends "res://scripts/travel/act2_batch4_motion.gd"
## City approach: authoritative outcome -> presentation-only staged film.
const CITY := preload("res://resources/travel/act2/batch6_motion.json")
const CITY_ROOT := "res://assets/pixel/travel/act2_batch6/"

static func supports_city_event(id: String, outcome: String) -> bool:
	return CITY.data.has(id) and CITY.data[id].branches.has(outcome)

func _event_profile(id: String) -> Dictionary:
	return CITY.data.get(id, {})

func _asset_root() -> String:
	return CITY_ROOT

func configure_event(id: String, party: Array, outcome: String) -> bool:
	if not super.configure_event(id,party,outcome):
		return false
	for spec in profile.get("foreground_parts",[]):
		var foreground := Polygon2D.new()
		foreground.name=spec.name
		var points:=PackedVector2Array()
		for point in spec.polygon:
			points.append(_vec(point))
		foreground.polygon=points
		foreground.uv=points
		foreground.texture=plate.texture
		foreground.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		foreground.z_index=int(spec.depth)
		world.add_child(foreground)
	return true

func _stage_layer(key: String, t: float) -> void:
	super._stage_layer(key,t)
	var spec: Dictionary = profile.layers[key]
	if not spec.get("ground_track",false):
		return
	# The wounded and released family move across the depth plane. Preserve the
	# measured real-world stature and sole contact as they emerge from the gate.
	var shadow: Sprite2D = npc_shadows[key]
	var foot := shadow.position
	var ratio := _adult_height(foot.y) / _adult_height(_vec(spec.at).y)
	var node: Sprite2D = layer_nodes[key]
	node.position = foot + (node.position-foot)*ratio
	node.scale *= ratio
	node.z_index = int(foot.y)+2
	shadow.z_index = int(foot.y)+1
	var adult := float(spec.height)*ratio
	shadow.scale = Vector2(adult*0.52/64.0,adult*0.105/20.0)
