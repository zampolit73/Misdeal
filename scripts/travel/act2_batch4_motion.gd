extends "res://scripts/travel/act2_batch2_motion.gd"
## Presentation-only films for the three road-side trade/debt events.
const MARKET := preload("res://resources/travel/act2/batch4_motion.json")
const MARKET_ROOT := "res://assets/pixel/travel/act2_batch4/"

static func supports_market_event(id: String, outcome: String) -> bool:
	return MARKET.data.has(id) and MARKET.data[id].branches.has(outcome)

func _event_profile(id: String) -> Dictionary:
	return MARKET.data.get(id, {})

func _asset_root() -> String:
	return MARKET_ROOT

## Calibrate against measured plate geometry rather than the last NPC sprite.
func _adult_height(y: float) -> float:
	var reference: Dictionary = profile.scale_reference
	return float(reference.px) * 1.8 / float(reference.metres) + (y - float(reference.floor_y)) * float(reference.depth_slope)

func _hero_height(role: String, y: float) -> float:
	return _adult_height(y) * float(STATURE_M[role]) / 1.8

func configure_event(id: String, party: Array, outcome: String) -> bool:
	if not super.configure_event(id, party, outcome):
		return false
	if profile.has("foreground"):
		var spec: Dictionary = profile.foreground
		var foreground := Polygon2D.new()
		foreground.name = spec.name
		var points := PackedVector2Array()
		for point in spec.polygon:
			points.append(_vec(point))
		foreground.polygon = points
		# Same plate, same UV coordinates: exact foreground pixels, no duplicated art.
		foreground.uv = points
		foreground.texture = plate.texture
		foreground.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		foreground.z_index = int(spec.depth)
		world.add_child(foreground)
	return true

func _stage_layer(key: String, t: float) -> void:
	super._stage_layer(key, t)
	if profile.folder == "market" and key == "merchant":
		# His soles and floor shadow are behind the opaque counter.
		(npc_shadows[key] as Sprite2D).hide()

func _route(t: float, rank: int) -> Vector2:
	# Stagger the formation on the actual road instead of shrinking the party to fit.
	var foot := super._route(t, rank)
	foot.y += (float(profile.get("rank_depth", 7.0)) - 7.0) * rank
	return foot
