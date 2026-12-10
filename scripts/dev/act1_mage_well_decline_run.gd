extends "res://scripts/dev/act1_control_run.gd"
## Only one changed decision: decline the initial Well offer. All later
## decisions use the unchanged recruit/staged control policy.
var declined_first_well := false

func _control_scene_action(scene: Node, path: String) -> bool:
	if role != "mage" or path != "whispering_well" or state.cards_resolved != 0 or state.active_card_id != "whispering_well":
		return false
	if not declined_first_well:
		var before: Dictionary = _snapshot()
		if _click(scene.leave_button, "well_choice", before):
			declined_first_well = true
			_log("well_decline_policy", {"state": before})
	return true
