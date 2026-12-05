extends Node
## F6 only: exact legal 13.1/13.2 fixtures, live effects, real controls.
## No auto-start, timer changes, forced targets, damage, VFX, or player save changes.
const CASES := {
	"positive": {"tactic":"assault","y":0.0,"title":"Суд Безмолвных · смена цели",
		"desc":"Маг впереди, Рыцарь сзади. Оба пристава сначала преследуют Мага, затем по приговору меняют цель на Рыцаря."},
	"negative": {"tactic":"hunt","y":1.0,"title":"Суд Безмолвных · без смены цели",
		"desc":"Контрольный бой: обратная высота расстановки и охота Рыцаря на Писаря. Метка Мага не должна менять цель приставов."}
}
var case_id := ""

static func append_entries(rows: Array[Dictionary]) -> void:
	var original: Dictionary = {}
	for row in rows:
		if row.id == "card:court_of_the_mute":
			original = row
			break
	if original.is_empty():
		push_error("Court 13.3 live card missing")
		return
	for key: String in CASES:
		var entry := original.duplicate(true)
		entry.id = "court133:"+key
		entry.title = CASES[key].title+" · QA"
		entry.desc = CASES[key].desc+" Seed 713, протагонист Маг, Рыцарь, без улучшений. Не меняйте расстановку/план для точного повтора. Нажмите «Начать бой». F9 — повтор, F10 — хаб."
		entry.search = "court133 court redirect verdict "+key
		entry.post = "court_redirect133"
		entry.court133 = key
		entry.variant_label = "Печать (только QA):"
		entry.variants = [{"label":"A · Исходная печать","value":"baseline"},{"label":"B · Компактная печать","value":"candidate"}]
		rows.append(entry)

static func fixed_options(options: Dictionary) -> Dictionary:
	var result := options.duplicate(true)
	result.merge({"roles":["mage","knight"],"seed":713,"gold":200,
		"upgrades":false,"facts":false,"recruitment":true},true)
	return result

func setup(b: Control, key: String) -> bool:
	if not CASES.has(key) or not is_instance_valid(b) or not is_instance_valid(b.court_verdict_controller):
		return false
	if b.combat_started or b.combat_readability_preview or b.enemy_formation_variant != 1:
		return false
	var front := "mage"
	var tactic: String = CASES[key].tactic
	var front_y: float = CASES[key].y
	var heroes: Array[BattleUnit] = []
	var points: Dictionary = {}
	var scribe: BattleUnit
	for u: BattleUnit in b.units:
		if u.team == 1 and u.visual_role == "ash_scrivener":
			scribe = u
		if u.team != 0 or not u.alive:
			continue
		if not u.placement_enabled or u.combat_started or u.placement_regions.size()!=1 or u.visual_role not in [front,"knight"]:
			return false
		var region: Rect2 = u.placement_regions[0]
		var margin := Vector2(u.body_radius,u.body_radius)
		var frac := Vector2(1.0,front_y) if u.visual_role==front else Vector2(0.845,1.0-front_y)
		var p := region.position+margin+(region.size-2.0*margin)*frac
		if not u._clamp_to_placement_regions(p).is_equal_approx(p):
			return false
		for other in heroes:
			var old: Vector2 = points[other.visual_role]
			if p.distance_to(old)<u.body_radius+other.body_radius+10.0:
				return false
		heroes.append(u)
		points[u.visual_role]=p
	if heroes.size()!=2 or not is_instance_valid(scribe):
		return false
	var plan: Node=b.combat_plan_controller
	if not is_instance_valid(plan) or not plan.editable() or plan.plans.size()!=2:
		return false
	if not plan.plans.has(front) or not plan.plans.has("knight"):
		return false
	var hold: Array[Dictionary]=[{"tactic":"defense","priority":"nearest","condition":"time","limit":12,"target":null},
		{"tactic":"assault","priority":"nearest","condition":"time","limit":4,"target":null}]
	var move: Array[Dictionary]=[]
	if tactic=="hunt":
		var slot: int=plan.first_wave_enemies.find(scribe)
		if slot<0:
			return false
		move.append({"tactic":"hunt","priority":"support","condition":"time","limit":4,"target":weakref(scribe),"spawn_slot":slot})
	else:
		move.append({"tactic":"assault","priority":"nearest","condition":"time","limit":4,"target":null})
	for u in heroes:
		u.position=points[u.visual_role]
		u.z_index=int(u.position.y)
		u.queue_redraw()
	for u in heroes:
		if u._overlaps_friendly_unit():
			return false
	plan.plans[front].orders.assign(hold)
	plan.plans["knight"].orders.assign(move)
	plan.ui.refresh_board()
	case_id = key
	return true

