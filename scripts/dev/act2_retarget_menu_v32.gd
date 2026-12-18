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

	party.add_item("V31 → V32 · Трое · Маг с 1 ОЗ")

func _paths_script() -> Script:
	if replay_version != 0:
		get_node("/root/RunState").set("active_card_id", replay_card)
		seed(283)
	if replay_version == 31:
		return preload("res://scripts/dev/act2_recovery_v31.gd")
	return preload("res://scripts/dev/act2_retarget_v32.gd")

func _launch_from_menu(id: String, formation: int = 0, deserters_left: bool = false) -> void:
	if wounded_index < 0 or party.selected < wounded_index:
		if is_instance_valid(error_label) and _safe(): error_label.text = ""
		super._launch_from_menu(id, formation, deserters_left)
		return
	if is_instance_valid(battle) or not _safe(): return
	var choice := party.selected - wounded_index
	var paired := choice == 2
	var reference: Array = []
	error_label.text = ""
	for version: int in ([31, 32] if paired else [31 + choice]):
		replay_card = id
		replay_version = version
		seed(283)
		var launched := launch_review(id, 3, formation, deserters_left)
		replay_version = 0
		if not launched:
			error_label.text = "Не удалось запустить V%d." % version
			return
		var trial := battle
		var hits: Array = []
		for frame in 12:
			await get_tree().process_frame
			if not is_instance_valid(trial) or battle != trial: return
		var mage: BattleUnit
		var slots := {}
		for actor: BattleUnit in trial.units:
			if actor.team == 0 and actor.visual_role == "mage": mage = actor
			if paired:
				slots[actor] = slots.size()
				actor.diagnostic_attack.connect(_record_hit.bind(hits, slots))
		if not is_instance_valid(mage):
			_return_to_menu()
			error_label.text = "В отряде нет Мага."
			return
		trial.combat_plan_controller.start_planned_battle()
		await get_tree().process_frame
		if not is_instance_valid(trial) or battle != trial: return
		if not is_instance_valid(mage):
			_return_to_menu()
			error_label.text = "Маг недоступен на первом кадре."
			return
		mage.hp = 1
		if not paired: return
		while not trial.battle_finished:
			await get_tree().process_frame
			if not is_instance_valid(trial) or battle != trial: return
		print("Arena V", version, " ", id, " ", hits)
		if version == 31:
			reference = hits
			await get_tree().create_timer(0.8).timeout
			if not is_instance_valid(trial) or battle != trial: return
			_return_to_menu()
		else:
			if hits.is_empty() or reference.is_empty():
				error_label.text = "V31 / V32 · Недостаточно данных об ударах."
			elif hits != reference:
				error_label.text = "V31 / V32 · Последовательности ударов различаются."
			else:
				error_label.text = "V31 / V32 · Совпали атакующие и цели всех ударов (%d)." % hits.size()

func _record_hit(attacker: BattleUnit, victim: BattleUnit, hits: Array, slots: Dictionary) -> void:
	hits.append([slots.get(attacker, -1), attacker.visual_role, slots.get(victim, -1), victim.visual_role])
