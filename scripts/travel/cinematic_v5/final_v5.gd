extends "res://scripts/travel/cinematic_v5/relic_v5.gd"
## Approved final-five continuous Travel V5; production selects only its explicit allowlist.
const FINAL_IDS := ["unsent_letters","banner_seamstress","false_weights","last_signal","faceless_card"]
const FINAL_ROOT := "res://assets/pixel/travel/cinematic_v5/final_polish/"
const FINAL_PROFILE := "res://resources/travel/cinematic_v5/final_polish.json"
const FINAL_PROPS := preload("res://scripts/travel/cinematic_v5/final_polish_props_v5.gd")
const FINAL_ACTIONS := {
	"unsent_letters":["release","read","passed"],
	"banner_seamstress":["bandages","standard","passed"],
	"false_weights":["fair","silence","passed"],
	"last_signal":["truth","salvage","passed"]
}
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
	_frame_bounds.clear()
	if resolved_action not in final_actions(id,party): return false
	if not FileAccess.file_exists(FINAL_PROFILE): return false
	var data: Variant=JSON.parse_string(FileAccess.get_file_as_string(FINAL_PROFILE))
	if not data is Dictionary or not data.has(id): return false
	return _configure_continuous(id,party,resolved_action,has_jack,data[id],FINAL_ROOT,FINAL_PROPS)

func _dog_foot(t: float) -> Vector2:
	var foot := _hero_foot(maxf(0.0,t-0.12),"ranger")
	var gap := _ppm(foot.y)*JACK_ROUTE_SPACING_M
	return foot+Vector2(float(profile.get("dog_side",-1))*gap*0.70,gap*0.46)
