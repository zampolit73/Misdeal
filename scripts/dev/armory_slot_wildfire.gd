extends RefCounted
## Only for the isolated 4.7 / 5.7 / 5.8 historical comparisons. Those
## recordings check exact damage ledgers while varying the encounter alone.
## Check the shipped upgrade first. Never save this process-local fixture.
var _wildfire: HeroUpgradeData = preload("res://resources/upgrades/mage_wildfire.tres")
var _original: Array[float]
var _active := false

func begin() -> bool:
	if _active or _wildfire.damage_multiplier != 0.90 or _wildfire.splash_damage_bonus != 0.28 or _wildfire.splash_radius_bonus != 75.0:
		push_error("Unexpected live Wildfire coefficients before historical replay")
		return false
	_original = [_wildfire.damage_multiplier, _wildfire.splash_damage_bonus]
	_active = true
	_wildfire.damage_multiplier = 0.82
	_wildfire.splash_damage_bonus = 0.35
	print("Historical slot replay: Wildfire 0.82 / +0.35, live 0.90 / +0.28 verified")
	return true

func restore() -> void:
	if _active:
		_wildfire.damage_multiplier = _original[0]
		_wildfire.splash_damage_bonus = _original[1]
		_active = false
