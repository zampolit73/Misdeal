extends "res://scripts/dev/battery_campaign_formation_run.gd"
## 6.9d experiment: only healthy-guard rear release changes (4s -> 3s).
## Solo and spacing fallbacks, front release and all geometry stay identical.
func _preparation_modes() -> Array[String]:
	var modes := super._preparation_modes()
	modes.append("guarded3")
	return modes

func _guarded_mode() -> String:
	return "guarded3" if preparation=="guarded3" else super._guarded_mode()

func _rear_hold_seconds() -> int:
	return 3 if preparation=="guarded3" else super._rear_hold_seconds()
