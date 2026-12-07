extends "res://scripts/dev/battery_campaign_formation_run.gd"
## 6.9e one-axis diagnostic: healthy front Knight holds through first impact.
## Identical source-side deployment, rear 4s, solo/spacing fallbacks.
func _preparation_modes() -> Array[String]:
	var modes := super._preparation_modes()
	modes.append("guarded_front4")
	return modes

func _guarded_mode() -> String:
	return "guarded_front4" if preparation=="guarded_front4" else super._guarded_mode()

func _front_hold_seconds() -> int:
	return 4 if preparation=="guarded_front4" else super._front_hold_seconds()
