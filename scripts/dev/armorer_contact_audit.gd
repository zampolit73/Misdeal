extends "res://scripts/dev/armory_motion_capture.gd"
## Same 4.3/4.2 cases and exact mechanic digest. Only B uses candidate scene.
const DIRECTIONAL := preload("res://scripts/dev/armorer_contact_candidate.gd")

func _directional_route() -> String:
	return "diversity44:armory_contact_b"

func _open(candidate: String,formation: int,party: Array) -> Control:
	if candidate!="original_b":
		return await super._open(candidate,formation,party)
	var prior: Dictionary = entries[candidate]
	var hub := current_scene
	for row: Dictionary in hub.get_entries():
		if row.id==_directional_route():
			entries[candidate] = row
			break
	_check(entries[candidate].id==_directional_route(),"real new F6 route selected")
	var b := await super._open(candidate,formation,party)
	entries[candidate] = prior
	_check(is_instance_valid(b) and b.directional_ready,"exact four-cel directional armorer candidate installed")
	return b

func _weapon_region(attacker: BattleUnit) -> Rect2i:
	if attacker.visual_role=="bone_bailiff":
		if attacker.qa_attack_variant==DIRECTIONAL.FAR:
			return Rect2i(125,81,15,15)
		if attacker.qa_attack_variant==DIRECTIONAL.CLOSE:
			return Rect2i(99,65,16,16)
	return super._weapon_region(attacker)
