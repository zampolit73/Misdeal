extends "res://scripts/dev/battery_campaign_rear_depth_run.gd"
## 6.9g: same legal depth and timings, rear DEFEND weakest only.
func _preparation_modes() -> Array[String]:
	var modes := super._preparation_modes()
	modes.append("guarded_finish")
	return modes

func _guarded_mode() -> String:
	return "guarded_finish" if preparation=="guarded_finish" else super._guarded_mode()

func _uses_rear_depth() -> bool:
	return preparation=="guarded_finish" or super._uses_rear_depth()

func _guard_priority(actor: BattleUnit) -> String:
	if preparation=="guarded_finish" and actor.visual_role in ["mage","ranger"]:
		return "weakest"
	return super._guard_priority(actor)
