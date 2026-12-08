extends "res://scripts/dev/battery_campaign_support_focus_run.gd"
## 6.9k diagnostic only. Same depth40 geometry, healthy front hold and
## nearest → support priorities as 6.9i; rear release 4s → 2s.
## Solo/wounded fallback, actor data, damage, and RNG are unchanged.

func _preparation_modes() -> Array[String]:
	var modes := super._preparation_modes()
	modes.append("guarded_early_support")
	return modes

func _guarded_mode() -> String:
	return "guarded_early_support" if preparation == "guarded_early_support" else super._guarded_mode()

func _uses_rear_depth() -> bool:
	return preparation == "guarded_early_support" or super._uses_rear_depth()

func _guard_assault_priority(actor: BattleUnit) -> String:
	if preparation == "guarded_early_support" and actor.visual_role in ["mage", "ranger"]:
		return "support"
	return super._guard_assault_priority(actor)

func _rear_hold_seconds() -> int:
	return 2 if preparation == "guarded_early_support" else super._rear_hold_seconds()

func _tracks_outgoing() -> bool:
	return preparation == "guarded_early_support" or super._tracks_outgoing()
