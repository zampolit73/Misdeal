extends "res://scripts/travel/cinematic_v5/relic_v5.gd"
## Approved Batch03 films. Exact committed result, continuous scene.
const RITUAL_IDS := ["bone_tax","moon_seal","echo_crypt"]
const RITUAL_PROFILE := "res://resources/travel/cinematic_v5/ritual_batch.json"
const RITUAL_ROOT := "res://assets/pixel/travel/cinematic_v5/ritual_batch/"
const RITUAL_PROPS := preload("res://scripts/travel/cinematic_v5/ritual_props_v5.gd")
var resolved_patch: Sprite2D
var middle_patch: Sprite2D

static func ritual_actions(id: String, party: Array) -> Array[String]:
	var result: Array[String] = []
	if id not in RITUAL_IDS: return result
	for key in CATALOG.scene_for(id).get("states",{}):
		if not CATALOG.action_for(id,str(key),party).is_empty(): result.append(str(key))
	return result

func configure_scene(id: String, party: Array, resolved_action: String, has_jack := false) -> bool:
	available=false
	_frame_bounds.clear()
	resolved_patch=null
	middle_patch=null
	if resolved_action not in ritual_actions(id,party): return false
	if not FileAccess.file_exists(RITUAL_PROFILE): return false
	var json: Variant=JSON.parse_string(FileAccess.get_file_as_string(RITUAL_PROFILE))
	if not json is Dictionary or not json.has(id): return false
	var data: Dictionary=json[id].duplicate(true)
	if id=="echo_crypt" and (resolved_action.begins_with("relic_") or resolved_action.begins_with("empty_")):
		data.wait_slots=data.door_wait_slots
		data.look_at=data.door_look_at
	if not _configure_continuous(id,party,resolved_action,has_jack,data,RITUAL_ROOT,RITUAL_PROPS): return false
	if data.has("resolved_rect"):
		resolved_patch=_registered_patch("resolved_rect","resolved.webp")
		if resolved_patch==null:
			available=false
			return false
	if data.has("middle_rect"):
		middle_patch=_registered_patch("middle_rect","middle.webp")
		if middle_patch==null:
			available=false
			return false
	seek(0.0)
	return true

func _registered_patch(key: String, file: String) -> Sprite2D:
	var r := _mask(key)
	var tex := _cached(RITUAL_ROOT+scene_id+"/"+file,Vector2(r.z,r.w))
	if tex==null: return null
	var node := _sprite(tex,world,2,Vector2(r.x,r.y),false)
	node.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	node.visible=false
	return node

func seek(time: float) -> void:
	super.seek(time)
	if not available: return
	var t := elapsed
	if scene_id=="bone_tax":
		if is_instance_valid(npc_patch):
			# A real receiving pose, followed by withdrawal from the path.
			var receive := smoothstep(2.43,2.74,t)*(1.0-smoothstep(3.08 if action=="force" else 3.75,3.27 if action=="force" else 4.12,t))
			npc_patch.modulate.a=receive
			npc_patch.visible=receive>0.005
		if is_instance_valid(resolved_patch):
			resolved_patch.modulate.a=smoothstep(3.12,3.28,t) if action=="force" else 0.0
			resolved_patch.visible=resolved_patch.modulate.a>0.005
	elif scene_id=="echo_crypt":
		var opening := action.begins_with("relic_") or action.begins_with("empty_")
		var mid := smoothstep(2.96,3.12,t) if opening else 0.0
		var final_pose := smoothstep(3.14,3.42,t) if opening else 0.0
		if is_instance_valid(middle_patch):
			middle_patch.modulate.a=mid*(1.0-final_pose)
			middle_patch.visible=middle_patch.modulate.a>0.005
		if is_instance_valid(resolved_patch):
			# Draw the final pose over the intermediate pose, same registered
			# arch and ground. No second camera or full-screen insert.
			resolved_patch.modulate.a=final_pose
			resolved_patch.visible=final_pose>0.005
