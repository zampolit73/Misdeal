extends "res://scripts/dev/combat_diversity_battery_original_hazard.gd"
## One-factor QA candidate. Original timing, geometry, ownership, damage
## recipient and visuals are inherited; only the supplemental factor differs.
var damage_percent := 135
var pressure_contacts: Array[Dictionary] = []

func _battery_damage_multiplier() -> float:
	return float(damage_percent)/100.0

func _battery_hit(actor: BattleUnit) -> void:
	var before := actor.hp
	var native_damage := source.damage
	var factor := _battery_damage_multiplier()
	var taken := actor.damage_taken_multiplier
	var role := actor.visual_role
	var cycle_index := cycles.size()-1
	super._battery_hit(actor)
	# Use actual HP delta after the native take_damage pipeline, including
	# relic mitigation and lethal cap. Do not apply damage a second time.
	pressure_contacts.append({"cycle":cycle_index,"role":role,"source_damage":native_damage,
		"factor":factor,"raw":native_damage*factor,"incoming_multiplier":taken,
		"before":before,"after":actor.hp,"loss":before-actor.hp})
