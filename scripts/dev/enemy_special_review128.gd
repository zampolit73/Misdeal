extends Node
## F6-only review fixtures. Does not start combat, advance timers, write
## enemies, change gameplay, or grant a live opt-in. Use the normal fight UI.
const CASES := {
	"shepherd_knight_rear_bottom": {
		"scene": "card:bone_shepherd",
		"roles": [
			"knight"
		],
		"kind": "whistle",
		"seed": 714,
		"layout": {
			"knight": [
				0.0,
				1.0
			]
		},
		"hold": 12
	},
	"firepot_trio_front_knight": {
		"scene": "road_battle:act2_burning_hay",
		"roles": [
			"knight",
			"ranger",
			"mage"
		],
		"kind": "road",
		"seed": 715,
		"wave2_layout": {
			"knight": [
				0.99,
				0.5
			],
			"ranger": [
				0.82,
				0.11
			],
			"mage": [
				0.82,
				0.89
			]
		},
		"wave2_hold": 12
	},
	"court_staggered_hunt": {
		"scene": "card:court_of_the_mute",
		"roles": [
			"knight",
			"ranger",
			"mage"
		],
		"kind": "court",
		"seed": 720,
		"layout": {
			"knight": [
				1.0,
				0
			],
			"mage": [
				0.843,
				1
			],
			"ranger": [
				0.6859999999999999,
				0
			]
		},
		"hunt": {
			"knight": 0,
			"mage": 6,
			"ranger": 8
		},
		"hold": 12
	},
	"court_all_hunt_delay8": {
		"scene": "card:court_of_the_mute",
		"roles": [
			"knight",
			"ranger",
			"mage"
		],
		"kind": "court",
		"seed": 715,
		"layout": {
			"mage": [
				1.0,
				0.5
			],
			"ranger": [
				0.84,
				0.5
			],
			"knight": [
				0.68,
				0.5
			]
		},
		"hunt": {
			"knight": 8,
			"ranger": 8,
			"mage": 8
		},
		"hold": 12
	}
}
const LABELS := {
	"shepherd_knight_rear_bottom": [
		"ПАСТУХ · РЫВОК (A/B)",
		"Рыцарь, нижняя задняя точка. 12 секунд обороны, затем натиск. Смотрите янтарные метки ягнят."
	],
	"firepot_trio_front_knight": [
		"ПОДЖИГАТЕЛЬ · ОБЛАСТЬ ПОРАЖЕНИЯ (A/B)",
		"Три героя. Во второй волне автоматически готовится передняя расстановка и 12 секунд обороны. Смотрите контур попадания."
	],
	"court_staggered_hunt": [
		"СУД · ПРИГОВОР (A/B)",
		"Три героя, охота с задержками 0/6/8 с. Смотрите печать Рыцаря и исчезновение после гибели Писаря."
	],
	"court_all_hunt_delay8": [
		"СУД · ПЛОТНАЯ СХВАТКА (A/B)",
		"Три героя, охота через 8 с. Сравните печать Мага рядом с подписями и полосами здоровья."
	]
}

var battle: Control
var case_id := ""
var mode := "baseline"
var wave2_prepared := false
var setup_error := ""

static func append_entries(rows: Array[Dictionary]) -> void:
	for key: String in CASES:
		var spec: Dictionary = CASES[key]
		var source: Dictionary = {}
		for row in rows:
			if row.id == spec.scene:
				source = row.duplicate(true)
				break
		if source.is_empty():
			push_error("Missing live source for review128: "+key)
			continue
		source["id"] = "review128:"+key
		source["title"] = LABELS[key][0]+" · QA"
		source["desc"] = LABELS[key][1]+" Фиксированные контрольные параметры. Начните бой обычной кнопкой. F10 — хаб, F9 — повтор."
		source["search"] = "review128 enemy special vfx "+key
		source["post"] = "enemy_special_review128"
		source["review128"] = key
		source["fixed_roles"] = spec.roles.duplicate()
		source["fixed_seed"] = spec.seed
		source["variant_label"] = "Эффект (только QA):"
		source["variants"] = [{"label":"A · Исходный эффект","value":"baseline"},{"label":"B · Новый эффект","value":"candidate"}]
		rows.append(source)

static func fixed_options(entry: Dictionary, options: Dictionary) -> Dictionary:
	var spec: Dictionary = CASES[entry.review128]
	var result := options.duplicate(true)
	result.merge({"roles":spec.roles.duplicate(),"seed":spec.seed,"gold":200,
		"upgrades":false,"facts":false,"recruitment":true},true)
	return result

func setup(b: Control, key: String, variant: String) -> bool:
	if not CASES.has(key) or variant not in ["baseline","candidate"] or not is_instance_valid(b):
		return false
	battle = b
	case_id = key
	mode = variant
	var kind: String = CASES[key].kind
	match kind:
		"whistle":
			if not is_instance_valid(b.shepherd_whistle_controller):
				return false
			for lamb: BattleUnit in b.shepherd_whistle_controller.lambs:
				if not is_instance_valid(lamb):
					return false
		"road":
			if not is_instance_valid(b.units_layer):
				return false
		"court":
			if not is_instance_valid(b.court_verdict_controller):
				return false
		_:
			return false
	if not _prepare_special_plan(b,1):
		return false
	match kind:
		"whistle":
			for lamb: BattleUnit in b.shepherd_whistle_controller.lambs:
				lamb.set_meta("qa_lamb_floor_rush124",mode=="candidate")
		"road":
			b.units_layer.set_meta("qa_firepot_ground125",mode=="candidate")
		"court":
			b.court_verdict_controller.set_meta("qa_court_seal127_mode",mode)
	set_process(kind=="road")
	return true

func _process(_delta: float) -> void:
	if not is_instance_valid(battle) or battle.battle_finished:
		set_process(false)
		return
	# The exact legal wave-II fixture is prepared once, while the real UI
	# permits placing units. Player still controls both Fight buttons.
	if battle.wave_intermission and battle.battle_wave_index==1 and not wave2_prepared:
		if _prepare_special_plan(battle,2):
			wave2_prepared = true
			set_process(false)
		else:
			setup_error = "Не удалось подготовить контрольную расстановку волны II."
			push_error(setup_error)
			set_process(false)

func _prepare_legal_layout(b: Control, layout: Dictionary) -> bool:
	var heroes: Array[BattleUnit] = []
	var requested: Dictionary = {}
	for u: BattleUnit in b.units:
		if u.team != 0 or not u.alive:
			continue
		if not u.placement_enabled or u.combat_started or not layout.has(u.visual_role) or u.placement_regions.size() != 1:
			return false
		var region: Rect2 = u.placement_regions[0]
		var fraction: Array = layout[u.visual_role]
		var margin := Vector2(u.body_radius, u.body_radius)
		var point := region.position + margin + (region.size - 2.0 * margin) * Vector2(float(fraction[0]),float(fraction[1]))
		if not u._clamp_to_placement_regions(point).is_equal_approx(point):
			return false
		for other: BattleUnit in heroes:
			var other_point: Vector2 = requested[other.visual_role]
			if point.distance_to(other_point) < u.body_radius + other.body_radius + 10.0:
				return false
		heroes.append(u)
		requested[u.visual_role] = point
	if heroes.is_empty():
		return false
	for u in heroes:
		u.position = requested[u.visual_role]
		u.z_index = int(u.position.y)
		u.queue_redraw()
	for u in heroes:
		if u._overlaps_friendly_unit():
			return false
	return true


# Use existing plan resources and executor, not direct ability/timer calls.
func _prepare_special_plan(b: Control, wave: int) -> bool:
	var plan: Node = b.combat_plan_controller
	if not is_instance_valid(plan) or not plan.editable() or plan.plans.is_empty():
		return false
	var spec: Dictionary = CASES[case_id]
	var layout: Dictionary = spec.get("layout" if wave == 1 else "wave2_layout", {})
	if not layout.is_empty() and not _prepare_legal_layout(b, layout):
		return false
	var hunt: Dictionary = spec.get("hunt", {}) if wave == 1 else {}
	var target: BattleUnit
	if not hunt.is_empty():
		for u: BattleUnit in b.units:
			if u.team == 1 and u.visual_role == "ash_scrivener" and u.alive:
				target = u
				break
		if target == null:
			return false
	for role in plan.plans:
		var orders: Array[Dictionary] = []
		var delay: int = int(hunt.get(role, spec.get("hold" if wave == 1 else "wave2_hold", 0)))
		if delay > 0:
			orders.append({"tactic":"defense","priority":"nearest","condition":"time","limit":delay,"target":null})
		if hunt.has(role):
			orders.append({"tactic":"hunt","priority":"support","condition":"time","limit":4,"target":weakref(target),"spawn_slot":plan.first_wave_enemies.find(target)})
		else:
			orders.append({"tactic":"assault","priority":"nearest","condition":"time","limit":4,"target":null})
		plan.plans[role].orders.assign(orders)
	plan.ui.refresh_board()
	return true
