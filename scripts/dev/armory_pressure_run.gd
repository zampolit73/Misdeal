extends "res://scripts/dev/armory_campaign_trial_run.gd"
## Actual campaign prefix, combat-first selection (no stats/HP/offer writes).
## Stop after the target's resolved reward or a genuine terminal outcome.

func _choose_control_offer(options: Array, default_pick: Array) -> Array:
	var position: int = state.cards_resolved + 1
	if position < target_slot:
		for option in options:
			if _eligible(option[1]):
				return option
		return default_pick
	if position == target_slot:
		var pick := super._choose_control_offer(options,default_pick)
		if target_card.is_empty():
			_log("pressure_end",{"status":"no_eligible_offer","state":_snapshot(),"offers":options.map(func(o):return o[1].card_id),"selected":selected})
			quit(0)
		return pick
	return default_pick

func _control_scene_action(scene: Node, path: String) -> bool:
	if path == "table" and state.cards_resolved >= target_slot:
		_log("checkpoint",_snapshot())
		_log("pressure_end",{"status":"resolved","state":_snapshot(),"selected":selected})
		quit(0)
		return true
	return super._control_scene_action(scene,path)

func _finish(status: String) -> void:
	if status == "ended":
		_log("pressure_end",{"status":"terminal","state":_snapshot(),"selected":selected})
	super._finish(status)

func _log(kind: String, fields: Dictionary = {}) -> void:
	super._log(kind,fields)
	if not is_instance_valid(state) or state.cards_resolved+1 != target_slot or target_card.is_empty() or state.active_card_id != target_card:
		return
	if kind == "battle_result" and trial_mode == "forge":
		var h: Node2D = current_scene.armory_hazard
		print("ARMORY_PRESSURE "+JSON.stringify({"kind":"sweep","warnings":h.warnings,"resolves":h.resolves,"hits":h.hits,"damage":h.damage_dealt,"cancellations":h.cancellations,"recovery_damage":h.recovery_damage}))
