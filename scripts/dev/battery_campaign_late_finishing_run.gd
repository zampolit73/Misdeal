extends "res://scripts/dev/battery_campaign_front_pressure_run.gd"
## 6.9h: hold the audited depth40 geometry and nearest first DEFEND.
## Change only the rear second ASSAULT to the existing weakest priority.
func _preparation_modes() -> Array[String]:
	var modes := super._preparation_modes()
	modes.append("guarded_late_finish")
	return modes

func _guarded_mode() -> String:
	return "guarded_late_finish" if preparation=="guarded_late_finish" else super._guarded_mode()

func _uses_rear_depth() -> bool:
	return preparation=="guarded_late_finish" or super._uses_rear_depth()

func _guard_assault_priority(actor: BattleUnit) -> String:
	if preparation=="guarded_late_finish" and actor.visual_role in ["mage","ranger"]:
		return "weakest"
	return super._guard_assault_priority(actor)

func _tracks_outgoing() -> bool:
	return preparation=="guarded_late_finish" or super._tracks_outgoing()
