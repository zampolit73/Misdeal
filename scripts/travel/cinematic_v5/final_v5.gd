extends "res://scripts/travel/cinematic_v5/relic_v5.gd"
## Final five continuous Travel V5 candidates; never implicitly opt into live play.
const FINAL_IDS := ["unsent_letters","banner_seamstress","false_weights","last_signal","faceless_card"]
const FINAL_ROOT := "res://assets/pixel/travel/cinematic_v5/final_batch/"
const FINAL_PROFILE := "res://resources/travel/cinematic_v5/final_batch.json"
const FINAL_PROPS := preload("res://scripts/travel/cinematic_v5/final_props_v5.gd")
const FINAL_ACTIONS := {
	"unsent_letters":["release","read","passed"],
	"banner_seamstress":["bandages","standard","passed"],
	"false_weights":["fair","silence","passed"],
	"last_signal":["truth","salvage","passed"]
}
var result_patch: Sprite2D

static func final_actions(id: String, party: Array) -> Array[String]:
	var result: Array[String] = []
	if id not in FINAL_IDS or party.is_empty() or party.size()>3: return result
	var seen := {}
	for role in party:
		if role not in ROLES or seen.has(role): return result
		seen[role]=true
	if id=="faceless_card":
		for key in CATALOG.scene_for(id).get("states",{}):
			if not CATALOG.action_for(id,str(key),party).is_empty(): result.append(str(key))
	else: result.assign(FINAL_ACTIONS[id])
	return result

func _pass_through() -> bool:
	return action in ["passed","leave"]

func configure_scene(id: String, party: Array, resolved_action: String, has_jack := false) -> bool:
	available=false
	result_patch=null
	if resolved_action not in final_actions(id,party): return false
	if not FileAccess.file_exists(FINAL_PROFILE): return false
	var data: Variant=JSON.parse_string(FileAccess.get_file_as_string(FINAL_PROFILE))
	if not data is Dictionary or not data.has(id): return false
	if not _configure_continuous(id,party,resolved_action,has_jack,data[id],FINAL_ROOT,FINAL_PROPS): return false
	if profile.has("result_rect"):
		var r := _mask("result_rect")
		var texture := _cached(FINAL_ROOT+id+"/resolved.webp",Vector2(r.z,r.w))
		if texture==null:
			available=false
			return false
		result_patch = _sprite(texture,world,3,Vector2(r.x,r.y),false)
		result_patch.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		result_patch.visible=false
	seek(0)
	return true

func seek(time: float) -> void:
	super.seek(time)
	if not available: return
	if scene_id=="last_signal" and action=="salvage" and is_instance_valid(npc_patch):
		npc_patch.modulate.a=smoothstep(2.47,2.79,elapsed)*(1.0-smoothstep(3.08,3.35,elapsed))
		npc_patch.visible=npc_patch.modulate.a>0.005
	if is_instance_valid(result_patch):
		var applies: bool = (scene_id=="false_weights" and action=="fair") or (scene_id=="last_signal" and action=="salvage") or (scene_id=="banner_seamstress" and action=="bandages")
		result_patch.modulate.a=smoothstep(HANDOFF,HANDOFF+0.28,elapsed) if applies else 0.0
		result_patch.visible=result_patch.modulate.a>0.005
