extends "res://scripts/dev/act2_grain_menu_v23.gd"

var wounded_index := -1
var replay_card := ""
var replay_version := 0

func _ready() -> void:
	super._ready()
	if not is_instance_valid(party): return
	wounded_index = party.item_count
	for version in [31, 32]:
		party.add_item("V%d · Трое · Маг с 1 ОЗ · Автобой" % version)

func _paths_script() -> Script:
	if replay_version != 0:
		var state := get_node("/root/RunState")
		state.set("active_card_id", replay_card)
		seed(283)
	if replay_version == 31:
		return preload("res://scripts/dev/act2_recovery_v31.gd")
	return preload("res://scripts/dev/act2_retarget_v32.gd")

func _launch_from_menu(id: String, formation: int = 0, deserters_left: bool = false) -> void:
	if wounded_index < 0 or party.selected < wounded_index:
		super._launch_from_menu(id, formation, deserters_left)
		return
	if is_instance_valid(battle) or not _safe(): return
	replay_card = id
	replay_version = 31 + party.selected - wounded_index
	seed(283)
	var launched := launch_review(id, 3, formation, deserters_left)
	replay_version = 0
	if not launched: return
	var trial := battle
	for frame in 12:
		await get_tree().process_frame
		if not is_instance_valid(trial) or battle != trial: return
	for actor: BattleUnit in trial.units:
		if actor.team == 0 and actor.visual_role == "mage":
			trial.combat_plan_controller.start_planned_battle()
			await get_tree().process_frame
			if is_instance_valid(actor) and is_instance_valid(trial) and battle == trial:
				actor.hp = 1
			return
	push_error("Wounded replay requires Mage")
	_return_to_menu()
