extends "res://scripts/battle/battle.gd"
## Shared human encounters for the Act II F6 deck and arena reviews.
## Red Sails keeps its own exact authored resources and presentation.

const SHIELD := "res://resources/units/royal_deserter_shield.tres"
const GART_UNIT := "res://resources/units/gart.tres"
const CROSSBOW := "res://resources/units/road_deserter_crossbow.tres"
const SCOUT := "res://resources/units/road_scout.tres"
const MEDIC := "res://resources/units/road_field_medic.tres"
const TRAPPER := "res://resources/units/road_trapper.tres"
const CLEAVER := "res://resources/units/road_cleaver.tres"
const FIREPOT := "res://resources/units/road_firepot.tres"
const BANNER := "res://resources/units/road_banner.tres"
const SPEARMAN := "res://resources/units/road_spearman.tres"
const CUTTHROAT := "res://resources/units/road_cutthroat.tres"
const TRAP_CENTER := Vector2(645, 375)
const TRAP_HALF_WIDTH := 60.0
const TRAP_HALF_HEIGHT := 26.0
const TRAP_ARM_TIME := 1.20
const TRAP_DURATION := 1.80
const TRAP_SLOW := 0.55
const BANNER_RADIUS := 185.0
const BANNER_INTERVAL_FACTOR := 0.80
const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
const PLATES := [
	"res://assets/pixel/battle/arenas/act2_golden_harvest/two_uniforms.webp",
	"res://assets/pixel/act2_red_sails/crossing.webp",
	"res://assets/pixel/act2_red_sails/market.webp",
]
# Opt in only to user-accepted per-card arena plates. Other encounters retain
# their original tier fallback, native resource and placement contracts.
const APPROVED_ARENAS := {
	"act2_sack_under_canvas": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/sack_under_canvas_v7.webp", "floor": Rect2(110, 310, 1060, 132)},
	"act2_broken_signpost": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/broken_signpost.webp", "floor": Rect2(110, 310, 1060, 132)},
	"act2_night_collectors": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/night_collectors.webp", "floor": Rect2(110, 310, 1060, 132)},
	"act2_mill_channel": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/mill_channel_scale_v2.webp", "floor": Rect2(110, 310, 1060, 132)},
	"act2_flour_on_boots": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/flour_on_boots_scale_v2.webp", "floor": Rect2(110, 310, 1060, 132)},
	"act2_water_gate": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/water_gate_scale_v2.webp", "floor": Rect2(110, 310, 1060, 132)},
	"act2_watchtower_whistle": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/watchtower_whistle.webp", "floor": Rect2(110, 310, 1060, 132)},
	"act2_snare_on_trail": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/snare_on_trail.webp", "floor": Rect2(110, 310, 1060, 132)},
	"act2_pine_marks": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/pine_marks.webp", "floor": Rect2(110, 310, 1060, 132)},
	"act2_white_dust": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/white_dust.webp", "floor": Rect2(110, 310, 1060, 132)},
	"act2_three_stone_knocks": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/three_stone_knocks.webp", "floor": Rect2(110, 310, 1060, 132)},
	"act2_convoy_in_ditch": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/convoy_in_ditch_road_v2.webp", "floor": Rect2(110, 310, 1060, 132)},
	"act2_sealed_granary": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/sealed_granary_v7.webp", "floor": Rect2(110, 310, 1060, 132)},
	"act2_burning_hay": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/burning_hay.webp", "floor": Rect2(110, 310, 1060, 132)},
	"act2_guard_change": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/guard_change.webp", "floor": Rect2(110, 310, 1060, 132)},
	"act2_signal_horn": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/signal_horn.webp", "floor": Rect2(110, 310, 1060, 132)},
	"act2_false_pass": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/false_pass.webp", "floor": Rect2(110, 310, 1060, 132)},
	"act2_two_captains_yard": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/two_captains_yard.webp", "floor": Rect2(110, 310, 1060, 132)},
	"act2_gart_xiii": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/gart_xiii.webp", "floor": Rect2(110, 310, 1060, 132)},
}
const FORMATIONS := [
	[Vector2(825, 258), Vector2(1010, 220), Vector2(1090, 345)],
	[Vector2(855, 343), Vector2(1030, 176), Vector2(1070, 305)],
	[Vector2(870, 162), Vector2(1000, 375), Vector2(1100, 246)],
]

var road_card: Dictionary
var road_facts: Dictionary
var granary_formation_preview := false
var objective_actor: BattleUnit
var objective_recovered := false
var scout_objective_visual := true
var _intercept_ring: Line2D
var objective_panel: Label
var role_notice: Label
var trap_marker: Polygon2D
var trap_armed := false
var trap_consumed := false
var _trapper_fallen := false
var snared: BattleUnit
var snared_factor := 1.0
var snare_left := 0.0
var banner_actor: BattleUnit
var medic_actor: BattleUnit
var granary_crossbow: BattleUnit
const DOUBLE_CROSSBOW := ["act2_pine_marks", "act2_white_dust"]
const PAIRED_ENCOUNTERS := ["act2_two_uniforms", "act2_false_pass", "act2_broken_signpost", "act2_sack_under_canvas", "act2_mill_channel", "act2_flour_on_boots", "act2_night_collectors", "act2_convoy_in_ditch"] + DOUBLE_CROSSBOW
var paired_melee: BattleUnit
var paired_partner: BattleUnit
var gart_second_shooter: BattleUnit
var _shown_second_target: BattleUnit
var _shown_blade_target: BattleUnit
var _shown_partner_target: BattleUnit
var gart_actor: BattleUnit
var _axe_radius := 0.0
var _firepot_radius := 0.0
var banner_links: Dictionary = {}
var banner_intervals: Dictionary = {}
var trap_hits := 0
var banner_peak := 0
var _banner_notice_dirty := true
var road_support_visuals := true
var mill_water_living := true
var burning_hay_living := true
var water_gate_living := true
var watchtower_rain_living := true
var night_collectors_living := true
var captains_yard_living := true
var _trap_progress: Line2D
var _snare_ring: Line2D

func _load_selected_encounter() -> EncounterData:
	var fight: Dictionary = road_card.fight
	if fight.get("native", false):
		return super._load_selected_encounter()
	var opening := _opening_pattern()
	var data := EncounterData.new()
	data.encounter_id = road_card.id
	data.title = road_card.title
	data.card_text = road_card.description
	data.wizard_line = road_card.description
	data.planning_hint = road_card.get("planning_hint", "")
	data.planning_hint_detail = road_card.get("planning_hint_detail", "")
	data.arena_id = "act2_golden_harvest"
	data.enemy_unit_paths = PackedStringArray(_paths(opening))
	data.enemy_names = PackedStringArray(_names(opening))
	data.enemy_positions = PackedVector2Array(FORMATIONS[int(fight.formation)].slice(0, opening.length()))
	if fight.get("alternate", false):
		data.alternate_enemy_positions = PackedVector2Array(FORMATIONS[2].slice(0, opening.length()))
		data.alternate_formation_hint = "Щитоносец меняет подход, стрелок и знаменосец меняют линии." if BANNER in data.enemy_unit_paths else "Стрелок выходит с ближней стороны, заслон держит дальнюю."
	# F6-only controlled tactical comparison: same roster, a nearer medic.
	if granary_formation_preview and road_card.id == "act2_sealed_granary":
		data.alternate_enemy_positions = PackedVector2Array([Vector2(935, 350), Vector2(805, 170), Vector2(1100, 390)])
		data.alternate_formation_hint = "Лекарь ближе к отряду, щитоносец держит другой фланг, стрелок остаётся в тылу."
	if fight.has("target"):
		var index := int(fight.target)
		if fight.has("target_name"):
			data.enemy_names[index] = fight.target_name
			data.planning_hint = "%s с щитом · перехват за %d сек." % [fight.target_name, int(fight.time)]
			data.planning_hint_detail = "Кольцо под целью показывает оставшееся время. После его исчезновения бой продолжается."
	if road_card.id == "act2_watchtower_whistle":
		data.planning_hint = "До свистка %d сек. · цель — дозорный" % int(fight.time)
		data.planning_hint_detail = "Кольцо под дозорным показывает, сколько времени осталось до сигнала."
	var wave: String = fight.get("wave", "")
	if road_card.id == RUN.BOSS_ID and road_facts.has("deserters_left"):
		wave = "g"
	if not wave.is_empty():
		data.second_wave_unit_paths = PackedStringArray(_paths(wave))
		data.second_wave_names = PackedStringArray(_names(wave))
		data.second_wave_positions = PackedVector2Array(FORMATIONS[(int(fight.formation) + 1) % 3].slice(0, wave.length()))
		data.second_wave_hint = "Вторая группа выходит с соседней линии."
		data.wave_intermission_status = "ПЕРЕДЫШКА · проверьте новую линию противника."
		if road_card.id == "act2_two_captains_yard":
			data.second_wave_planning_hint = "Волна II · два арбалетчика. Проверьте расстановку."
			data.second_wave_hint = "Оба арбалетчика выбирают ближайшего бойца. Переставьте отряд, чтобы разделить огонь."
			data.wave_intermission_status = "ПЕРЕДЫШКА · Два арбалетчика на подходе."
			data.wave_two_status = "ВОЛНА II · Два арбалетчика."
		if road_card.id == "act2_water_gate":
			data.second_wave_planning_hint = "Волна II · «Натиск» поможет догнать арбалетчика"
			data.second_wave_hint = "Арбалетчик стреляет издали. В обороне герои могут до него не достать."
			data.wave_intermission_status = "ВОЛНА II · Арбалетчик на соседнем настиле."
			data.wave_two_status = "ВОЛНА II · Арбалетчик отступает при сближении."
		if fight.get("quiet_wave", false):
			if data.planning_hint.is_empty():
				data.planning_hint = "До сигнала %d сек. · цель — дозорный" % int(fight.time)
				data.planning_hint_detail = "Успейте убить дозорного, чтобы арбалетчик вышел без щитоносца."
			_describe_horn_reserve(data)
		if MEDIC in data.second_wave_unit_paths:
			data.second_wave_hint = "Лекарь лечит арбалетчика рядом с собой. Выберите приоритет «Поддержка», чтобы бить лекаря."
			data.second_wave_planning_hint = "Лекарь во второй волне · приоритет «Поддержка»"
			data.wave_intermission_status = "ПЕРЕДЫШКА · На уступ выходят арбалетчик и лекарь."
			data.wave_two_status = "ВОЛНА II · Лекарь может лечить арбалетчика."
		if FIREPOT in data.second_wave_unit_paths:
			data.second_wave_hint = "Поджигатель бросает горшки с огнём. Разведите бойцов, чтобы пламя не задело соседей."
			data.second_wave_planning_hint = "Волна II · поджигатель. Разведите бойцов."
			data.wave_intermission_status = "ПЕРЕДЫШКА · Из дыма выходит поджигатель."
			data.wave_two_status = "ВОЛНА II · Горшки бьют по площади."
		if road_card.id == RUN.BOSS_ID:
			data.planning_hint = "Сначала щитоносец и арбалетчик"
			var reserve := "Гарт и арбалетчик" if CROSSBOW in data.second_wave_unit_paths else "Гарт один"
			if road_card.get("late_escort",false) and CROSSBOW in data.second_wave_unit_paths:
				reserve = "Гарт и ослабленный арбалетчик"
			data.planning_hint_detail = "Во второй волне — %s. Перед ней можно переставить отряд." % reserve
			if opening == "scc":
				data.planning_hint = "Щитоносец и два арбалетчика"
				data.planning_hint_detail = "Против стрелков попробуйте «Охоту на поддержку». " + data.planning_hint_detail
			data.second_wave_planning_hint = "Разведите бойцов · топор заденет соседей"
			data.second_wave_hint = "%s. Топор заденет соседей цели. При 50%% здоровья Гарт впадает в ярость." % reserve
			if RunState.party_roles == ["mage"]:
				data.second_wave_planning_hint = "Маг · оставьте дистанцию до Гарта"
				data.second_wave_hint = reserve + ". Отведите Мага к левой границе. При 50% здоровья Гарт впадает в ярость."
			data.wave_two_status = "ВОЛНА II — Гарт. Берегитесь широкого удара топора."
	return data

func _describe_horn_reserve(data: EncounterData) -> void:
	var roster := " и ".join(data.second_wave_names).to_lower()
	data.second_wave_planning_hint = "Волна II · " + roster
	data.second_wave_hint = "Дозорный подал сигнал. Арбалетчика прикрывает щитоносец." if SHIELD in data.second_wave_unit_paths else "Сигнал сорван. Арбалетчик остался без прикрытия."

func _paths(pattern: String) -> Array[String]:
	var paths: Array[String] = []
	for token in pattern:
		match token:
			"c": paths.append(CROSSBOW)
			"a": paths.append(SCOUT)
			"m": paths.append(MEDIC)
			"t": paths.append(TRAPPER)
			"k": paths.append(CLEAVER)
			"f": paths.append(FIREPOT)
			"b": paths.append(BANNER)
			"p": paths.append(SPEARMAN)
			"d": paths.append(CUTTHROAT)
			"g": paths.append(GART_UNIT)
			_: paths.append(SHIELD)
	return paths

func _names(pattern: String) -> Array[String]:
	var names: Array[String] = []
	for token in pattern:
		names.append({"c": "Арбалетчик", "s": "Щитоносец", "g": "Гарт", "a": "Дозорный", "m": "Полевой лекарь", "t": "Ловчий", "k": "Рубака", "f": "Поджигатель", "b": "Знаменосец", "p": "Копейщик", "d": "Головорез"}.get(token, "Налётчик"))
	return names

func _arena_profile() -> Dictionary:
	return APPROVED_ARENAS.get(road_card.id, {})

func _active_arena_profile() -> Dictionary:
	var profile := _arena_profile()
	# If the texture is absent, retain BOTH the old floor and old plate.
	if not profile.is_empty() and ResourceLoader.exists(String(profile.plate)):
		return profile
	return {}

func _get_combat_bounds() -> Rect2:
	var profile := _active_arena_profile()
	if not profile.is_empty():
		return profile.floor
	if int(road_card.tier) == 1 and not road_card.fight.get("native", false):
		return Rect2(110.0, 311.0, 1060.0, 101.0)
	return super._get_combat_bounds()

func _get_placement_regions() -> Array[Rect2]:
	var profile := _active_arena_profile()
	if not profile.is_empty():
		var region: Rect2 = profile.get("placement", PLAYER_PLACEMENT_BOUNDS)
		return [region.intersection(_get_combat_bounds())]
	if int(road_card.tier) == 1 and not road_card.fight.get("native", false):
		return [PLAYER_PLACEMENT_BOUNDS.intersection(_get_combat_bounds())]
	return super._get_placement_regions()

func _opening_pattern() -> String:
	if road_card.id == RUN.BOSS_ID and RunState.get_party_size() > 1:
		return "scc"
	return road_card.fight.pattern

# Only a crossbow covered by a shield or medic in this wave gets the bonus.
# Gart's reserve is governed solely by the horn and the deserters.
const LINE_HP := [1.0, 1.10, 1.20, 1.25]
const LINE_RANGE := [0.0, 20.0, 40.0, 65.0]
const LINE_INTERVAL := [0.0, 0.10, 0.15, 0.25]

func _line_rank() -> int:
	if RunState.get_party_size() < 2 or int(road_card.tier) == 0:
		return 0
	if road_card.id == RUN.BOSS_ID:
		return 0 if battle_wave_index == 2 else 3
	var pattern: String = road_card.fight.get("wave", "") if battle_wave_index == 2 else _opening_pattern()
	if pattern.contains("c") and (pattern.contains("s") or pattern.contains("m")):
		return int(road_card.tier)
	return 0

func _patrol_unit_data(data: UnitData) -> UnitData:
	if road_card.fight.get("native", false):
		return data
	if data.visual_role not in ["royal_deserter_shield", "road_deserter_crossbow"]:
		return data
	var rank := _line_rank()
	var base := _base_patrol_data(data)
	if rank == 0:
		return base
	if base == data:
		base = data.duplicate() as UnitData
		base.set_meta("archive_enemy_id", data.resource_path.get_file().get_basename())
	if base.visual_role == "royal_deserter_shield":
		base.max_hp *= LINE_HP[rank]
	else:
		base.damage += rank
		base.attack_range += LINE_RANGE[rank]
		base.attack_interval -= LINE_INTERVAL[rank]
	return base

func _base_patrol_data(data: UnitData) -> UnitData:
	if road_card.fight.get("garrison", false):
		return data
	var source_id := data.resource_path.get_file().get_basename()
	data = data.duplicate() as UnitData
	data.set_meta("archive_enemy_id", source_id)
	var tier := int(road_card.tier)
	var ranged := data.visual_role == "road_deserter_crossbow"
	# Patrols ramp up after the first chapter. Keep Gart's escort
	# on its own curve so the boss and escort do not scale twice.
	var escort: bool = road_card.id == RUN.BOSS_ID
	data.max_hp = (41.0 if ranged else 69.0) + (8.0 if escort else 16.0) * tier
	data.damage = (8.0 if ranged else 7.0) + (1.0 if escort else 3.0) * tier
	if ranged and not escort:
		# A firing line or a fresh reserve can cover more of the approach.
		# Lone shooters in ambushes keep their short-range cadence.
		if road_card.id in DOUBLE_CROSSBOW or battle_wave_index == 2:
			data.attack_range += 45.0 * tier
			data.attack_interval -= 0.15 * tier
		if road_card.get("alerted", false):
			data.damage += 2.0
	if ranged and escort and battle_wave_index == 2 and road_card.get("late_escort", false):
		data.damage -= RUN.HORN_DAMAGE_PENALTY
		data.max_hp -= RUN.HORN_HP_PENALTY
	return data

func _spawn_unit(data: UnitData, team: int, spawn_position: Vector2, name_override: String = "") -> void:
	if team == 1:
		data = _patrol_unit_data(data)
	super._spawn_unit(data, team, spawn_position, name_override)
	if team == 1 and data.visual_role == "gart":
		gart_actor = units.back()
		gart_actor.boss_enraged.connect(_on_gart_enraged)
		# Movement or retargeting can occur after the HUD tick, before impact.
		gart_actor.diagnostic_attack.connect(_update_gart_notice.unbind(2))
		gart_actor.diagnostic_attack.connect(_remember_gart_strike)
		for ally: BattleUnit in units:
			if ally.visual_role == "jack":
				ally.diagnostic_attack.connect(_remember_gart_strike)

func _on_gart_enraged(_gart: BattleUnit) -> void:
	# The human commander uses phase stats without Bone Warden summons,
	# giant scale, or Act I verdict logic.
	_set_enemy_label("ГАРТ · ЯРОСТЬ")
	_set_status("Гарт в ярости — удары сильнее и чаще!")
	_show_boss_phase_flash()

func _ready() -> void:
	super._ready()
	var profile := _active_arena_profile()
	battle_backdrop.texture = load(profile.plate if not profile.is_empty() else PLATES[int(road_card.tier)])
	if road_card.id == "act2_burning_hay":
		battle_backdrop.call("configure_burning_hay_living", burning_hay_living)
	if road_card.id == "act2_mill_channel":
		battle_backdrop.call("configure_mill_water_living", mill_water_living)
	if road_card.id == "act2_water_gate" and water_gate_living:
		battle_backdrop.call("configure_water_gate_living", true)
	if road_card.id == "act2_watchtower_whistle" and watchtower_rain_living:
		battle_backdrop.call("configure_watchtower_rain_living", true)
	if road_card.id == "act2_night_collectors" and night_collectors_living:
		battle_backdrop.call("configure_night_collectors_living", true)
	if road_card.id == "act2_two_captains_yard" and captains_yard_living:
		battle_backdrop.call("configure_captains_yard_living", true)
	_setup_role_notice()
	if not road_card.fight.has("target"):
		return
	var enemies: Array[BattleUnit] = []
	for unit in units:
		if unit.team == 1:
			enemies.append(unit)
	objective_actor = enemies[int(road_card.fight.target)]
	objective_panel = Label.new()
	objective_panel.position = Vector2(25, 130)
	objective_panel.z_index = 15
	objective_panel.add_theme_color_override("font_color", Color("f4d8ab"))
	objective_panel.add_theme_color_override("font_shadow_color", Color("17100c"))
	objective_panel.add_theme_constant_override("shadow_offset_y", 2)
	add_child(objective_panel)
	_update_objective()

func _setup_role_notice() -> void:
	var paths := encounter.enemy_unit_paths
	if road_card.id not in PAIRED_ENCOUNTERS and road_card.id != RUN.BOSS_ID and TRAPPER not in paths and CLEAVER not in paths and BANNER not in paths and SPEARMAN not in paths and CUTTHROAT not in paths and MEDIC not in paths and FIREPOT not in encounter.second_wave_unit_paths and MEDIC not in encounter.second_wave_unit_paths:
		return
	role_notice = Label.new()
	role_notice.position = Vector2(25, 156 if road_card.fight.has("target") else 130)
	role_notice.size = Vector2(750, 40)
	role_notice.z_index = 15
	role_notice.add_theme_color_override("font_color", Color("f4d8ab"))
	role_notice.add_theme_color_override("font_shadow_color", Color("17100c"))
	role_notice.add_theme_constant_override("shadow_offset_y", 2)
	add_child(role_notice)
	if road_card.id == RUN.BOSS_ID:
		var data := load(GART_UNIT) as UnitData
		_axe_radius = data.splash_radius
		for actor: BattleUnit in units:
			if actor.team == 1:
				if actor.visual_role == "royal_deserter_shield":
					paired_melee = actor
				elif actor.visual_role == "road_deserter_crossbow":
					if paired_partner == null:
						paired_partner = actor
					else:
						gart_second_shooter = actor
		role_notice.hide()
		_update_pair_notice()
	elif TRAPPER in paths:
		role_notice.text = "СИЛОК · обойдите овал по краю тропы."
		_create_trap_marker()
	elif CLEAVER in paths and road_card.id not in PAIRED_ENCOUNTERS:
		role_notice.text = "РУБАКА · сильный одиночный удар; держите его у рыцаря."
	elif MEDIC in encounter.second_wave_unit_paths:
		role_notice.text = "В РЕЗЕРВЕ · арбалетчик и полевой лекарь"
	elif FIREPOT in encounter.second_wave_unit_paths:
		_firepot_radius = (load(FIREPOT) as UnitData).splash_radius
		role_notice.text = "ПОДЖИГАТЕЛЬ В РЕЗЕРВЕ · огонь бьёт по площади."
	elif SPEARMAN in paths and road_card.id not in PAIRED_ENCOUNTERS:
		role_notice.text = "КОПЕЙЩИК · держит дистанцию; используйте дальний урон."
	elif road_card.id in PAIRED_ENCOUNTERS:
		var has_knight := false
		var has_ranged := false
		var fighters := 0
		for actor: BattleUnit in units:
			if actor.team == 0:
				fighters += 1
				has_knight = has_knight or actor.visual_role == "knight"
				has_ranged = has_ranged or actor.visual_role in ["ranger", "mage"]
			elif road_card.id in DOUBLE_CROSSBOW:
				if actor.visual_role != "road_deserter_crossbow":
					continue
				# Preserve left and right spawn identities throughout combat.
				if paired_partner == null or actor.position.x > paired_partner.position.x:
					paired_melee = paired_partner
					paired_partner = actor
				else:
					paired_melee = actor
			elif actor.visual_role == "road_deserter_crossbow" or (actor.visual_role == "royal_deserter_shield" and (CLEAVER in paths or CUTTHROAT in paths)):
				paired_partner = actor
			else:
				paired_melee = actor
		if road_card.id in DOUBLE_CROSSBOW and fighters == 1:
			encounter.planning_hint = "Оба арбалетчика целятся в вашего бойца."
			encounter.planning_hint_detail = "Пока у отряда один боец, оба арбалетчика выбирают его."
		if road_card.id == "act2_flour_on_boots" and fighters == 1:
			encounter.planning_hint = "Оба противника целятся в вашего бойца."
			encounter.planning_hint_detail = "Арбалетчик держит дальний проход, щитоносец — ближний."
		if road_card.id == "act2_convoy_in_ditch":
			encounter.planning_hint_detail = "Кольцо под носильщиком показывает, сколько времени осталось. Рубака бьёт по одной цели. Даже если зерно потеряно, за победу вы получите золото."
		if road_card.id == "act2_night_collectors":
			encounter.planning_hint_detail = "Кольцо под сборщиком показывает время до потери пайка. Головорез охотится за Следопытом и Магом."
			if has_knight and has_ranged:
				encounter.planning_hint_detail += " Рыцарь может перехватить головореза вблизи."
		if road_card.id == "act2_false_pass" and has_knight and has_ranged:
			encounter.planning_hint = "Выдвиньте Рыцаря навстречу головорезу."
			encounter.planning_hint_detail = "Когда Рыцарь подойдёт вплотную, головорез переключится на него."
		if not encounter.planning_hint.is_empty() and is_instance_valid(combat_plan_controller):
			combat_plan_controller.ui.field_hint.text = encounter.planning_hint
			combat_plan_controller.ui.refresh_board()
		role_notice.hide()
		_update_pair_notice()
	elif CUTTHROAT in paths:
		role_notice.text = "ГОЛОВОРЕЗ · ищет стрелка или мага; перехватите рыцарем."
	elif MEDIC in paths:
		role_notice.text = "ЛЕКАРЬ · лечит раненых союзников рядом"
		if road_card.id == "act2_sealed_granary":
			_bind_medic()
			for actor: BattleUnit in units:
				if actor.team == 1 and actor.visual_role == "road_deserter_crossbow":
					granary_crossbow = actor
					break
			_update_granary_notice()
	elif BANNER in paths:
		role_notice.text = "ЗНАМЕНОСЕЦ · ускоряет атаки рядом; сначала сближение." if road_card.fight.get("garrison", false) else "ЗНАМЕНОСЕЦ · ускоряет атаки рядом; поставьте его целью."
		for actor: BattleUnit in units:
			if actor.team == 1 and actor.visual_role == "road_banner":
				banner_actor = actor
				break
		if road_card.id == "act2_guard_change" and is_instance_valid(banner_actor):
			_guard_banner_notice(true)

func _bind_medic() -> void:
	for actor: BattleUnit in units:
		if actor.alive and actor.team == 1 and actor.visual_role == "road_field_medic":
			medic_actor = actor
			role_notice.text = "ЛЕКАРЬ · лечит раненых союзников рядом"
			role_notice.show()
			return

func _create_trap_marker() -> void:
	# This is a warning on the actual walkable floor, not scenery or collision.
	trap_marker = Polygon2D.new()
	trap_marker.position = TRAP_CENTER + Vector2(0, BattleUnit.FLOOR_CONTACT_Y)
	trap_marker.z_index = 90
	var points := PackedVector2Array()
	for i in range(49):
		var angle := TAU * float(i) / 48.0
		points.append(Vector2(cos(angle) * TRAP_HALF_WIDTH, sin(angle) * TRAP_HALF_HEIGHT))
	trap_marker.polygon = points
	trap_marker.color = Color(0.75, 0.37, 0.16, 0.14)
	units_layer.add_child(trap_marker)
	var rope := Line2D.new()
	rope.points = points
	rope.width = 2.0
	rope.default_color = Color(0.78, 0.57, 0.35, 0.86)
	trap_marker.add_child(rope)
	if road_support_visuals:
		_trap_progress = Line2D.new()
		_trap_progress.name = "TrapArmingProgress"
		_trap_progress.width = 3.0
		_trap_progress.default_color = Color("f2c68c")
		trap_marker.add_child(_trap_progress)

func _process(delta: float) -> void:
	_gart_step = minf(delta, 0.05)
	super._process(delta)
	_update_objective()
	_process_role_effects(delta)

# Use the same target-centred distance and inclusive edge as BattleUnit._attack_target.
func _axe_pair() -> String:
	for i in units.size():
		var first: BattleUnit = units[i]
		if not first.alive or first.team != 0:
			continue
		for j in range(i + 1, units.size()):
			var other: BattleUnit = units[j]
			if other.alive and other.team == 0 and first.global_position.distance_to(other.global_position) <= _axe_radius:
				return first.display_name + " и " + other.display_name
	return ""

func _update_gart_notice() -> void:
	if battle_finished:
		role_notice.hide()
	elif wave_intermission:
		var pair := _axe_pair()
		role_notice.visible = not pair.is_empty()
		if role_notice.visible:
			role_notice.text = "Под один удар могут попасть " + pair
	elif battle_wave_index == 1:
		_update_pair_notice()
	else:
		var lines := PackedStringArray()
		if is_instance_valid(gart_actor) and gart_actor.alive:
			var status := "ГАРТ В ЯРОСТИ" if gart_actor.enraged else "ГАРТ"
			var primary := _paired_target(gart_actor)
			if primary != null:
				status += " → " + primary.display_name
				var nearby := PackedStringArray()
				for ally: BattleUnit in units:
					if ally.team == 0 and ally.alive and ally != primary and ally.global_position.distance_to(primary.global_position) <= _axe_radius:
						nearby.append(ally.display_name)
				if not nearby.is_empty():
					status += " · Топор → " + ", ".join(nearby)
			else:
				status += " · удары сильнее и чаще" if gart_actor.enraged else " · ярость при 50% здоровья"
			lines.append(status)
		for actor: BattleUnit in units:
			if actor.team == 1 and actor.visual_role == "road_deserter_crossbow":
				var aimed := _paired_target(actor)
				if aimed != null:
					lines.append("Арбалетчик → " + aimed.display_name)
		role_notice.visible = not lines.is_empty()
		role_notice.text = "    ".join(lines)

func _paired_target(actor: BattleUnit) -> BattleUnit:
	if not is_instance_valid(actor) or not actor.alive:
		return null
	if not combat_started:
		return actor._find_preferred_enemy()
	return actor.target if is_instance_valid(actor.target) and actor.target.alive else null

func _update_pair_notice() -> void:
	if battle_finished:
		role_notice.hide()
		return
	var blade := _paired_target(paired_melee)
	var partner_target := _paired_target(paired_partner)
	var second := _paired_target(gart_second_shooter)
	if blade == _shown_blade_target and partner_target == _shown_partner_target and second == _shown_second_target:
		return
	_shown_blade_target = blade
	_shown_second_target = second
	_shown_partner_target = partner_target
	if road_card.id in DOUBLE_CROSSBOW:
		role_notice.visible = blade != null or partner_target != null
		if blade != null and blade == partner_target:
			role_notice.text = "Оба арбалетчика → " + blade.display_name
		elif blade != null and partner_target != null:
			role_notice.text = "Левый арбалетчик → %s    Правый → %s" % [blade.display_name, partner_target.display_name]
		elif role_notice.visible:
			var remaining := blade if blade != null else partner_target
			role_notice.text = "Арбалетчик → " + remaining.display_name
		return
	var lines := PackedStringArray()
	if blade != null:
		lines.append(paired_melee.display_name.to_upper() + " → " + blade.display_name)
	if second != null and partner_target == second:
		lines.append("ОБА АРБАЛЕТЧИКА → " + second.display_name)
	elif second != null and partner_target != null:
		lines.append("СТРЕЛКИ → %s / %s" % [partner_target.display_name, second.display_name])
	elif second != null:
		lines.append("АРБАЛЕТЧИК → " + second.display_name)
	elif partner_target != null:
		lines.append(paired_partner.display_name.to_upper() + " → " + partner_target.display_name)
	role_notice.visible = not lines.is_empty()
	if role_notice.visible:
		role_notice.text = "    ".join(lines)

func _granary_wounded() -> PackedStringArray:
	var names := PackedStringArray()
	if not is_instance_valid(medic_actor) or not medic_actor.alive:
		return names
	for ally: BattleUnit in units:
		if ally == medic_actor or ally.team != medic_actor.team or not ally.alive or ally.hp >= ally.max_hp:
			continue
		if medic_actor.global_position.distance_to(ally.global_position) <= medic_actor.support_heal_radius:
			names.append(ally.display_name)
	return names

func _update_granary_notice() -> void:
	if battle_finished:
		return
	var text := "ЛЕКАРЬ ПАЛ · лечение прекращено"
	if is_instance_valid(medic_actor) and medic_actor.alive:
		text = "ЛЕКАРЬ · лечит раненых рядом"
		if combat_live:
			# Current eligibility only. Units may move before the next attempt.
			var wounded := _granary_wounded()
			var nearby := "нет раненых рядом" if wounded.is_empty() else ", ".join(wounded)
			text = "ЛЕКАРЬ · %s сек. · %s" % [_objective_seconds(medic_actor.support_cooldown), nearby]
	var aimed := _paired_target(granary_crossbow)
	if aimed != null:
		text += "    Арбалетчик → " + aimed.display_name
	if role_notice.text != text:
		role_notice.text = text

func _process_role_effects(delta: float) -> void:
	if not is_instance_valid(role_notice):
		return
	if road_card.id == "act2_sealed_granary":
		_update_granary_notice()
		return
	if road_card.id in PAIRED_ENCOUNTERS:
		_update_pair_notice()
		return
	if road_card.id == RUN.BOSS_ID:
		_update_gart_notice()
		return
	if battle_finished or not combat_live:
		_restore_snare()
		_clear_banner()
		return
	if is_instance_valid(medic_actor) and medic_actor.alive:
		role_notice.text = "ЛЕКАРЬ · до попытки лечения %s сек." % _objective_seconds(medic_actor.support_cooldown)
	if is_instance_valid(trap_marker):
		_update_trap(delta)
	if is_instance_valid(banner_actor):
		_update_banner()

func _inside_trap(pos: Vector2) -> bool:
	var d := pos - TRAP_CENTER
	return pow(d.x / TRAP_HALF_WIDTH, 2) + pow(d.y / TRAP_HALF_HEIGHT, 2) <= 1.0

func _update_trap(delta: float) -> void:
	if is_instance_valid(snared):
		snare_left -= delta
		if snare_left <= 0.0 or not snared.alive:
			_restore_snare()
		else:
			_update_snare_notice()
	if road_support_visuals:
		_update_snare_ring()
	if trap_consumed:
		return
	trap_armed = combat_elapsed >= TRAP_ARM_TIME
	if is_instance_valid(_trap_progress):
		_trap_progress.points = _support_ellipse(TRAP_HALF_WIDTH, TRAP_HALF_HEIGHT, clampf(combat_elapsed / TRAP_ARM_TIME, 0.0, 1.0))
		_trap_progress.default_color = Color("e8a16b") if trap_armed else Color("f2c68c")
	if not trap_armed:
		role_notice.text = "СИЛОК · взведётся через %s с" % _objective_seconds(TRAP_ARM_TIME - combat_elapsed)
		return
	trap_marker.color = Color(0.81, 0.29, 0.12, 0.21)
	role_notice.text = "ЛОВЧИЙ ПАЛ · силок всё ещё взведён" if _trapper_fallen else "СИЛОК ГОТОВ · замедлит первого героя в овале."
	for actor: BattleUnit in units:
		if not actor.alive or actor.team != 0 or actor.visual_role == "jack":
			continue
		if not _inside_trap(actor.position):
			continue
		trap_consumed = true
		trap_hits += 1
		snared = actor
		snared_factor = actor.wave_move_speed_multiplier
		actor.wave_move_speed_multiplier = snared_factor * TRAP_SLOW
		snare_left = TRAP_DURATION
		trap_marker.hide()
		_update_snare_notice()
		actor._show_status_text("СИЛОК", Color("e4b17a"))
		if road_support_visuals:
			_update_snare_ring()
		break

func _update_snare_notice() -> void:
	role_notice.text = "СИЛОК · %s · скорость −%d%% · ещё %s с" % [
		snared.display_name, roundi(100.0 * (1.0 - TRAP_SLOW)), _objective_seconds(snare_left)]

func _restore_snare() -> void:
	if is_instance_valid(_snare_ring):
		_snare_ring.hide()
	if is_instance_valid(snared):
		var recovered := snared.alive and snare_left <= 0.0
		snared.wave_move_speed_multiplier = snared_factor
		snared = null
		snare_left = 0.0
		if is_instance_valid(role_notice) and trap_consumed and not battle_finished:
			role_notice.text = "СИЛОК ИСЧЕРПАН · скорость восстановлена" if recovered else "СИЛОК ИСЧЕРПАН"

func _in_banner_range(actor: BattleUnit) -> bool:
	return actor.position.distance_to(banner_actor.position) <= BANNER_RADIUS

func _guard_banner_notice(preview: bool = false) -> void:
	_banner_notice_dirty = preview
	var names := PackedStringArray()
	for actor: BattleUnit in units:
		if actor == banner_actor or actor.team != 1 or not actor.alive:
			continue
		var boosted := _in_banner_range(actor) if preview else banner_intervals.has(actor)
		if boosted:
			names.append(actor.display_name)
	if names.is_empty():
		role_notice.text = "ЗНАМЯ · рядом нет союзников"
	else:
		var prefix := "В начале боя под знаменем" if preview else "Под знаменем"
		role_notice.text = prefix + " · " + " и ".join(names) + " · атаки на 25% чаще"

func _update_banner() -> void:
	if not banner_actor.alive:
		_clear_banner()
		return
	for actor: BattleUnit in units:
		if actor == banner_actor or actor.team != 1 or not actor.alive:
			continue
		var in_range := _in_banner_range(actor)
		if in_range and not banner_intervals.has(actor):
			_banner_notice_dirty = true
			banner_intervals[actor] = actor.attack_interval
			actor.attack_interval *= BANNER_INTERVAL_FACTOR
			var link := Line2D.new()
			link.width = 1.6
			link.default_color = Color(0.80, 0.61, 0.35, 0.45)
			link.z_index = 92
			if road_support_visuals:
				link.width = 2.5
				link.default_color = Color(0.86, 0.66, 0.37, 0.78)
				var knot := Polygon2D.new()
				knot.name = "BannerRecipient"
				knot.polygon = PackedVector2Array([Vector2(-5,0),Vector2(0,-4),Vector2(5,0),Vector2(0,4)])
				knot.color = Color("d9b77c")
				link.add_child(knot)
			units_layer.add_child(link)
			banner_links[actor] = link
			actor._show_status_text("ПОД ЗНАМЕНЕМ", Color("d9b77c"))
		if in_range and banner_links.has(actor):
			var line: Line2D = banner_links[actor]
			line.points = PackedVector2Array([banner_actor.position + Vector2(0, 29), actor.position + Vector2(0, 29)])
			var knot := line.get_node_or_null("BannerRecipient") as Polygon2D
			if knot != null:
				knot.position = line.points[1]
		elif not in_range:
			_restore_banner_actor(actor)
	for actor in banner_intervals.keys():
		if not is_instance_valid(actor) or not actor.alive:
			_restore_banner_actor(actor)
	banner_peak = maxi(banner_peak, banner_intervals.size())
	if road_card.id == "act2_guard_change":
		if _banner_notice_dirty:
			_guard_banner_notice()
		return
	role_notice.text = "ЗНАМЯ · усилено: %d (атаки на 25%% чаще)" % banner_intervals.size()

func _restore_banner_actor(actor) -> void:
	if banner_intervals.has(actor):
		if is_instance_valid(actor):
			actor.attack_interval = float(banner_intervals[actor])
		_banner_notice_dirty = true
		banner_intervals.erase(actor)
	if banner_links.has(actor):
		if is_instance_valid(banner_links[actor]):
			banner_links[actor].queue_free()
		banner_links.erase(actor)

func _clear_banner() -> void:
	for actor in banner_intervals.keys():
		_restore_banner_actor(actor)

func _update_snare_ring() -> void:
	if not is_instance_valid(snared) or not snared.alive or snare_left <= 0.0:
		if is_instance_valid(_snare_ring):
			_snare_ring.hide()
		return
	if not is_instance_valid(_snare_ring):
		_snare_ring = Line2D.new()
		_snare_ring.name = "SnareTimeRemaining"
		_snare_ring.width = 2.5
		_snare_ring.default_color = Color("e8b477")
		_snare_ring.z_index = 93
		units_layer.add_child(_snare_ring)
	_snare_ring.position = snared.position + Vector2(0, BattleUnit.FLOOR_CONTACT_Y)
	_snare_ring.points = _support_ellipse(maxf(24.0, snared.body_radius + 7.0), 9.0, clampf(snare_left / TRAP_DURATION, 0.0, 1.0))
	_snare_ring.show()

# Formation preview only. BattleUnit evaluates the actual impact after movement.
func _preview_firepot() -> void:
	var primary := _nearest_hero_to_second_wave_spawn(0)
	var nearby := PackedStringArray()
	if primary != null:
		for ally: BattleUnit in units:
			if ally.team == 0 and ally.alive and ally != primary and ally.global_position.distance_to(primary.global_position) <= _firepot_radius:
				nearby.append(ally.display_name)
	role_notice.visible = not nearby.is_empty()
	if role_notice.visible:
		nearby.insert(0, primary.display_name)
		role_notice.text = "В зоне риска · " + ", ".join(nearby)


func _refresh_wave_briefing() -> void:
	super._refresh_wave_briefing()
	if wave_intermission and road_card.get("id") == "act2_signal_horn" and is_instance_valid(objective_panel):
		# Both reserve variants put the crossbowman in slot zero.
		var target_hero := _nearest_hero_to_second_wave_spawn(0)
		var outcome := "ПЕРЕХВАТ УДАЛСЯ" if objective_recovered else "СИГНАЛ ПОДАН"
		objective_panel.text = outcome if target_hero == null else outcome + " · Цель арбалетчика — " + target_hero.display_name
		return
	if not wave_intermission or not is_instance_valid(role_notice):
		return
	if _firepot_radius > 0.0:
		_preview_firepot()
		return
	if road_card.get("id") == "act2_three_stone_knocks":
		var first := _nearest_hero_to_second_wave_spawn(0)
		role_notice.visible = first != null
		if first != null:
			role_notice.text = "Цель арбалетчика · " + first.display_name
		return
	if road_card.get("id") != "act2_two_captains_yard":
		return
	# Reuse the projected spawns and nearest living ally rule of the classic preview.
	var near := _nearest_hero_to_second_wave_spawn(0)
	var far := _nearest_hero_to_second_wave_spawn(1)
	role_notice.visible = near != null and far != null
	if not role_notice.visible:
		return
	if near == far:
		role_notice.text = "Общая цель арбалетчиков · " + near.display_name
	else:
		role_notice.text = "Ближний арбалетчик → %s    Дальний → %s" % [near.display_name, far.display_name]


func _begin_wave_intermission() -> void:
	# Set advice before the planner rebuilds both deployment views.
	if _firepot_radius > 0.0:
		var survivors := 0
		var knight_alive := false
		for actor: BattleUnit in units:
			if actor.team == 0 and actor.alive:
				survivors += 1
				if actor.visual_role == "knight":
					knight_alive = true
		if survivors == 1:
			encounter.second_wave_planning_hint = "Волна II · поджигатель бросает горшки с огнём."
			encounter.second_wave_hint = "Из дыма выходит поджигатель. Он бросает горшки с огнём."
		elif knight_alive:
			encounter.second_wave_planning_hint = "Волна II · поджигатель. Поставьте Рыцаря впереди."
			encounter.second_wave_hint = "Поставьте Рыцаря впереди, а остальных отведите назад. Огонь задевает соседей цели."
	if road_card.id == "act2_signal_horn" and is_instance_valid(_intercept_ring):
		_intercept_ring.hide()
	super._begin_wave_intermission()
	# The spear is gone. The field and planning board now show the reserve.
	if wave_intermission and road_card.id == "act2_water_gate" and is_instance_valid(role_notice):
		role_notice.hide()

func _start_second_wave() -> void:
	var bind_reserve: bool = wave_intermission and battle_wave_index == 1 and road_card.id == "act2_three_stone_knocks"
	super._start_second_wave()
	if bind_reserve and battle_wave_index == 2:
		role_notice.hide()
		_bind_medic()
	if battle_wave_index == 2 and is_instance_valid(role_notice) and (_firepot_radius > 0.0 or road_card.id == "act2_two_captains_yard"):
		role_notice.hide()
	if battle_wave_index == 2 and is_instance_valid(objective_panel):
		objective_panel.hide()

func _update_objective() -> void:
	if not is_instance_valid(objective_panel) or not objective_panel.visible:
		return
	# Deployment owns this line until the second wave starts.
	if wave_intermission and road_card.id == "act2_signal_horn":
		return
	var left := maxf(0.0, float(road_card.fight.time) - combat_elapsed)
	_update_intercept_cue(left)
	if road_card.id == "act2_watchtower_whistle":
		var status := "ДОЗОРНЫЙ · до свистка %.1f сек." % (ceilf(left * 10.0) / 10.0)
		if objective_recovered:
			status = "СИГНАЛ СОРВАН · выиграйте бой"
		elif left <= 0.0:
			status = "СИГНАЛ ПОДАН · бой продолжается"
		for actor: BattleUnit in units:
			if actor.team == 1 and actor.visual_role == "royal_deserter_shield":
				var aimed := _paired_target(actor)
				if aimed != null:
					status += "    Щитоносец → " + aimed.display_name
				break
		objective_panel.text = status
		return
	if objective_recovered:
		match road_card.id:
			"act2_convoy_in_ditch":
				objective_panel.text = "НОСИЛЬЩИК ПЕРЕХВАЧЕН · победите, чтобы сохранить зерно"
			"act2_night_collectors":
				objective_panel.text = "СБОРЩИК ПЕРЕХВАЧЕН · выиграйте бой за паёк"
			_:
				objective_panel.text = "ПЕРЕХВАТ УДАЛСЯ"
	elif left > 0.0:
		var target_name := String(encounter.enemy_names[int(road_card.fight.target)])
		objective_panel.text = "%s · ПЕРЕХВАТ %.1f сек." % [target_name.to_upper(), ceilf(left * 10.0) / 10.0]
	elif road_card.id == "act2_convoy_in_ditch":
		objective_panel.text = "ЗЕРНО ПОТЕРЯНО · награда за победу сохранена"
	elif road_card.id == "act2_night_collectors":
		objective_panel.text = "ПАЁК ПОТЕРЯН · бой продолжается"
	elif road_card.fight.get("quiet_wave", false):
		objective_panel.text = "СИГНАЛ ПОДАН"
	else:
		objective_panel.text = "ВРЕМЯ ИСТЕКЛО · бой продолжается"

# Use the exact objective actor even when the carrier shares a shield unit resource.
# Read-only countdown: do not modify the objective clock, targeting or reward.
func _update_intercept_cue(left: float) -> void:
	var deploying := not combat_started
	var active := (combat_live or deploying) and not battle_finished and not objective_recovered and left > 0.0 and is_instance_valid(objective_actor) and objective_actor.alive
	if active and objective_actor.visual_role == "road_scout":
		active = scout_objective_visual
	if not active:
		if is_instance_valid(_intercept_ring):
			_intercept_ring.hide()
		return
	if not is_instance_valid(_intercept_ring):
		_intercept_ring = Line2D.new()
		_intercept_ring.name = "ScoutInterceptTime" if objective_actor.visual_role == "road_scout" else "CarrierInterceptTime"
		_intercept_ring.width = 2.5
		_intercept_ring.default_color = Color("e4b17a")
		_intercept_ring.z_index = 93
		_intercept_ring.z_as_relative = false
		objective_actor.add_child(_intercept_ring)
	_intercept_ring.position = Vector2(0, BattleUnit.FLOOR_CONTACT_Y)
	_intercept_ring.points = _support_ellipse(maxf(25.0, objective_actor.body_radius + 7.0), 10.0, clampf(left / float(road_card.fight.time), 0.0, 1.0))
	_intercept_ring.show()

func _on_unit_died(dead_unit: BattleUnit) -> void:
	if dead_unit.team == 1 and dead_unit.visual_role == "road_trapper":
		_trapper_fallen = true
	if road_card.id in PAIRED_ENCOUNTERS:
		_update_pair_notice()
	if dead_unit == objective_actor and is_instance_valid(_intercept_ring):
		_intercept_ring.hide()
	if road_card.id == "act2_three_stone_knocks" and dead_unit.team == 1 and dead_unit.visual_role == "road_deserter_crossbow":
		medic_actor = null
		role_notice.hide()
	if is_instance_valid(medic_actor) and dead_unit == medic_actor:
		role_notice.text = "ЛЕКАРЬ ПАЛ · лечение прекращено"
	if road_card.id == "act2_sealed_granary":
		_update_granary_notice()
	if road_card.id == "act2_guard_change" and banner_intervals.has(dead_unit):
		_restore_banner_actor(dead_unit)
		_guard_banner_notice()
	if is_instance_valid(banner_actor) and dead_unit == banner_actor:
		_clear_banner()
		role_notice.text = "ЗНАМЕНОСЕЦ ПАЛ · усиление снято"
	if is_instance_valid(snared) and dead_unit == snared:
		_restore_snare()
	if is_instance_valid(objective_actor) and dead_unit == objective_actor and combat_elapsed < float(road_card.fight.time):
		objective_recovered = true
		if road_card.fight.get("quiet_wave", false):
			encounter.second_wave_unit_paths = encounter.second_wave_unit_paths.slice(0, 1)
			encounter.second_wave_names = encounter.second_wave_names.slice(0, 1)
			encounter.second_wave_positions = encounter.second_wave_positions.slice(0, 1)
			_describe_horn_reserve(encounter)
	super._on_unit_died(dead_unit)

func _finish_battle(player_won: bool) -> void:
	if is_instance_valid(_intercept_ring):
		_intercept_ring.hide()
	_restore_snare()
	_clear_banner()
	if is_instance_valid(trap_marker):
		trap_marker.hide()
	if is_instance_valid(role_notice):
		role_notice.hide()
	if is_instance_valid(objective_panel):
		objective_panel.hide()
	super._finish_battle(player_won)
	if road_card.id == RUN.BOSS_ID and isolated_encounter_review and (player_won or not campaign_result_callback.is_valid()):
		result_subtitle.text = "Гарт повержен. Дорога в город открыта." if player_won else "Гарт удержал ворота и обоз."

# QC-08: Mill-only presentation; no actor state or combat rule changes.
var mill_stable_captions := true
const MILL_RETAIN_MAX_OFFSET := 100.0
var _mill_paint_cache: Dictionary = {}
var _mill_idle_cache: Dictionary = {}
# B2: transient geometry of the visible owners in this caption pass only.
var _mill_owner_ink: Dictionary = {}
# B3: previous safe slot relative to the actor, presentation-only.
var _mill_previous_hp_offset: Dictionary = {}

func _mill_painted(texture: Texture2D) -> Rect2:
	var id := texture.get_instance_id()
	if not _mill_paint_cache.has(id):
		var image := texture.get_image()
		_mill_paint_cache[id] = Rect2(image.get_used_rect()) if image != null else Rect2(Vector2.ZERO,texture.get_size())
	return _mill_paint_cache[id]

func _mill_idle_envelope(actor: BattleUnit) -> Rect2:
	var frames := actor.sprite_frames
	if frames == null or not frames.has_animation("idle") or frames.get_frame_count("idle")==0:
		return _mill_painted(actor.art_sprite.texture)
	var id := frames.get_instance_id()
	if not _mill_idle_cache.has(id):
		var envelope := Rect2()
		for cel in range(frames.get_frame_count("idle")):
			var painted := _mill_painted(frames.get_frame_texture("idle",cel))
			if painted.has_area():
				envelope = envelope.merge(painted) if envelope.has_area() else painted
		_mill_idle_cache[id] = envelope
	return _mill_idle_cache[id]

func _caption_obstacles() -> Array[Rect2]:
	var result: Array[Rect2] = super._caption_obstacles()
	_mill_owner_ink.clear()
	if not mill_stable_captions or road_card.get("id","") != "act2_mill_channel" or battle_finished:
		_mill_previous_hp_offset.clear()
		return result
	for actor: BattleUnit in units:
		if not is_instance_valid(actor) or not actor.alive:
			continue
		var sprite := actor.art_sprite
		if not sprite.is_visible_in_tree() or sprite.texture == null:
			continue
		var tex := sprite.texture
		var painted := _mill_painted(tex) if combat_live else _mill_idle_envelope(actor)
		if not painted.has_area():
			continue
		if sprite.flip_h:
			painted.position.x = tex.get_size().x-painted.end.x
		if sprite.flip_v:
			painted.position.y = tex.get_size().y-painted.end.y
		painted.position += sprite.get_rect().position
		var ink := sprite.global_transform * painted
		result.append(ink)
		_mill_owner_ink[actor] = ink
	return result

# Only intercept an actual HP placement request. Name, warning and transient
# readouts still use the inherited layout. All actor/gameplay state is untouched.
func _readout_rect(anchor: Vector2, extent: Vector2, occupied: Array[Rect2], prefer_up: bool) -> Rect2:
	if _mill_owner_ink.is_empty():
		return super._readout_rect(anchor, extent, occupied, prefer_up)
	var owner: BattleUnit = null
	for actor: BattleUnit in units:
		if not _mill_owner_ink.has(actor) or not actor.health_bar.is_visible_in_tree():
			continue
		var desired := actor.global_position + actor.health_bar_anchor - Vector2(15.0, 5.0)
		var expected_extent := actor.health_bar.size + Vector2(15.0, 10.0)
		if anchor.is_equal_approx(desired) and extent.is_equal_approx(expected_extent):
			owner = actor
			break
	if owner == null:
		return super._readout_rect(anchor, extent, occupied, prefer_up)
	var area := Rect2(8.0, 145.0, 1264.0, 411.0)
	var own_ink: Rect2 = _mill_owner_ink[owner]
	# Hysteresis: retain a safe owner-relative slot, rather than re-optimize
	# every animation cel. Replan immediately if it becomes unsafe.
	if _mill_previous_hp_offset.has(owner):
		var retained := Rect2(owner.global_position + Vector2(_mill_previous_hp_offset[owner]), extent)
		if retained.position.distance_to(anchor) <= MILL_RETAIN_MAX_OFFSET and _float_lane_clear(retained, area, occupied) and _mill_owner_risk(retained, owner, own_ink) <= 0.0:
			return retained
	var baseline := super._readout_rect(anchor, extent, occupied, prefer_up)
	var best := baseline
	var best_score := INF
	if _float_lane_clear(baseline, area, occupied):
		best_score = _mill_owner_score(baseline, owner, own_ink, anchor)
	# Preserve the original collision-safe fallback, but search horizontal
	# alternatives and positions just above/below the actual painted body.
	# The collision extent includes the badge and padding; the score uses HP only.
	var ys: Array[float] = [anchor.y, own_ink.position.y - extent.y - 4.0, own_ink.end.y + 4.0]
	for lane in range(1, 9):
		ys.append(anchor.y - lane * (extent.y + 5.0))
		ys.append(anchor.y + lane * (extent.y + 5.0))
	var xs: Array[float] = [anchor.x, own_ink.position.x - extent.x - 4.0, own_ink.end.x + 4.0, own_ink.get_center().x - extent.x * 0.5]
	if _mill_previous_hp_offset.has(owner):
		var previous: Vector2 = owner.global_position + _mill_previous_hp_offset[owner]
		xs.append(previous.x)
		ys.append(previous.y)
	for lane in range(1, 6):
		xs.append(anchor.x - lane * 25.0)
		xs.append(anchor.x + lane * 25.0)
	for y: float in ys:
		for x: float in xs:
			var candidate := Rect2(Vector2(clampf(x, area.position.x, area.end.x - extent.x), clampf(y, area.position.y, area.end.y - extent.y)), extent)
			if not _float_lane_clear(candidate, area, occupied):
				continue
			var score := _mill_owner_score(candidate, owner, own_ink, anchor)
			if score < best_score:
				best_score = score
				best = candidate
	if _float_lane_clear(best, area, occupied):
		_mill_previous_hp_offset[owner] = best.position - owner.global_position
	else:
		_mill_previous_hp_offset.erase(owner)
	return best

func _mill_rect_gap(a: Rect2, b: Rect2) -> float:
	var dx := maxf(0.0, maxf(a.position.x - b.end.x, b.position.x - a.end.x))
	var dy := maxf(0.0, maxf(a.position.y - b.end.y, b.position.y - a.end.y))
	return Vector2(dx, dy).length()

func _mill_owner_risk(candidate: Rect2, owner: BattleUnit, own_ink: Rect2) -> float:
	var bar := Rect2(candidate.position + Vector2(15.0, 5.0), owner.health_bar.size)
	var own_gap := _mill_rect_gap(bar, own_ink)
	var other_gap := INF
	for actor in _mill_owner_ink:
		if actor != owner:
			var other_ink: Rect2 = _mill_owner_ink[actor]
			other_gap = minf(other_gap, _mill_rect_gap(bar, other_ink))
	return maxf(0.0, own_gap - other_gap - 15.0)

func _mill_owner_score(candidate: Rect2, owner: BattleUnit, own_ink: Rect2, anchor: Vector2) -> float:
	var risk := _mill_owner_risk(candidate, owner, own_ink)
	var own_gap := _mill_rect_gap(Rect2(candidate.position + Vector2(15.0, 5.0), owner.health_bar.size), own_ink)
	var movement := 0.0
	if _mill_previous_hp_offset.has(owner):
		var previous: Vector2 = owner.global_position + _mill_previous_hp_offset[owner]
		movement = candidate.position.distance_to(previous)
	# Hard ownership priority stays intact. Prefer the authored anchor and
	# avoid gratuitous lane hops; an unsafe old lane never gets retained.
	return (100000.0 if risk > 0.0 else 0.0) + risk * 100.0 + own_gap * 0.5 + candidate.position.distance_to(anchor) * 2.0 + movement * 3.0


# Gart's second wave only. Keep the simulation, hit tests and attack radius
# in world space. Project each complete canvas item including shadow and HUD.
var _gart_offsets: Dictionary = {}
var _gart_step := 0.0
var _gart_opening := 0.0

# Close the remaining screen-space gap during the existing windup. Use
# independent resting offsets so recovery never ratchets the party forward.
var _gart_rest: Dictionary = {}
var _gart_strikes: Dictionary = {}

func _remember_gart_strike(source: BattleUnit, victim: BattleUnit) -> void:
	if battle_wave_index == 2:
		_gart_strikes[source] = [victim, 0.0]

func _gart_contact_shift(actor: BattleUnit, rest: Vector2) -> Vector2:
	var pet := actor.visual_role == "jack"
	if not pet and actor != gart_actor:
		return rest
	var victim := actor.target
	var blend := 0.0
	if _gart_strikes.has(actor):
		var strike: Array = _gart_strikes[actor]
		# Lock the lunge once at impact. Recovery must not track a moving
		# victim or inherit motion from the other attacker's recovery.
		if strike.size() == 2:
			strike.append(_gart_reach(actor, strike[0], rest))
			# A kill starts pursuit while the formation is relaxing. Blend
			# from the impact point so the two velocities cannot stack.
			if not pet and is_instance_valid(strike[0]) and not strike[0].alive:
				strike.append(actor.position + rest + strike[2])
		var elapsed := float(strike[1])
		strike[1] += _gart_step
		# Let the last part of a killing swing blend into pursuit.
		var pursuit := strike.size() == 4
		var release := 0.36 if pursuit else 0.28
		if strike[1] >= release:
			_gart_strikes.erase(actor)
		var extension: Vector2 = strike[2]
		if pursuit:
			extension = strike[3] - actor.position - rest
		return rest + extension * (1.0 - smoothstep(0.025 if pursuit else 0.05, release, elapsed))
	elif is_instance_valid(victim) and victim.alive:
		var gap := actor.position.distance_to(victim.position) - actor.attack_range - victim.body_radius
		blend = (1.0 - smoothstep(0.0, 0.19, actor.attack_cooldown)) * (1.0 - smoothstep(0.5, 32.0 if pet else 21.0, gap))
	if blend <= 0.0 or not is_instance_valid(victim):
		return rest
	return rest + _gart_reach(actor, victim, rest) * blend

func _gart_reach(actor: BattleUnit, victim: BattleUnit, rest: Vector2) -> Vector2:
	if not is_instance_valid(victim):
		return Vector2.ZERO
	var pet := actor.visual_role == "jack"
	var reach := 57.0 if pet else 74.0
	var side := -1.0 if victim.position.x < actor.position.x else 1.0
	var delta := victim.position + victim.combat_art_shift - actor.position - rest
	var dx := side * maxf(0.0, side * delta.x - reach)
	var dy := clampf(delta.y + 38.0, -42.0, 0.0) if pet else clampf(delta.y - 27.0, -12.0, 14.0)
	return Vector2(dx, dy).limit_length(38.0 if pet else 54.0)


func _layout_unit_captions() -> void:
	if road_card.get("id", "") != RUN.BOSS_ID or battle_wave_index != 2:
		super._layout_unit_captions()
		return
	var active := combat_live and not battle_finished and is_instance_valid(gart_actor) and gart_actor.alive
	var pet: BattleUnit
	if active:
		_gart_opening += _gart_step
	var opening := 1.0 - smoothstep(0.32, 0.86, _gart_opening)
	for actor: BattleUnit in units:
		if not is_instance_valid(actor):
			continue
		var shift: Vector2 = _gart_rest.get(actor, Vector2.ZERO)
		if not actor.alive:
			continue
		var desired := Vector2.ZERO
		if active:
			var pressure := 0.0
			var crossing := 0.0
			var near_edge := 0.0
			for other: BattleUnit in units:
				if other == actor or not other.alive:
					continue
				var gap := (actor.position - other.position) * Vector2(1.0, 0.55)
				var weight := 1.0 - smoothstep(65.0, 145.0, gap.length())
				# Leave a path in front of the mage while Jack runs down
				# from the back row. Fade the detour before the first bite.
				if opening > 0.0 and actor.visual_role == "mage" and other.visual_role == "jack":
					crossing = opening * smoothstep(0.0, 22.0, gap.y) * smoothstep(-24.0, 16.0, gap.x)
				pressure = maxf(pressure, weight)
				near_edge = maxf(near_edge, weight * (other.position.y - actor.position.y + 32.0))
			match actor.visual_role:
				"knight": desired = Vector2(4, -14)
				"ranger":
					# Keep the archer inside the visible blade arc when he is
					# the primary victim. Ease back via the same rest limiter.
					desired = Vector2(-40 if gart_actor.target == actor else -62, 4)
				"mage": desired = Vector2(-42, 24).lerp(Vector2(16, -15), crossing)
				"jack": desired = Vector2(-12, 0)
				"gart": desired = Vector2(20, -8)
			desired *= pressure
			if actor.visual_role == "jack":
				desired.y = minf(near_edge, minf(92.0, 462.0 - actor.position.y))
		shift = shift.move_toward(desired, (300.0 if actor.visual_role == "jack" else 175.0) * _gart_step)
		if shift.is_zero_approx() and not _gart_offsets.has(actor):
			continue
		_gart_rest[actor] = shift
		if active and actor.visual_role != "jack":
			shift = _gart_contact_shift(actor, shift)
		elif not active and actor.visual_role == "jack":
			# If Gart dies mid-bite, release the last rendered pose gradually.
			shift = actor.combat_art_shift.move_toward(Vector2.ZERO, 300.0 * _gart_step)
		if active and actor.visual_role == "jack":
			pet = actor
			continue
		_project_gart_unit(actor, shift)
	# Resolve the foreground lane against the current axe pose, even when
	# Jack precedes Gart in the simulation order.
	if pet != null:
		var shift := _gart_contact_shift(pet, _gart_rest[pet])
		if pet.target == gart_actor:
			var boss := gart_actor.position + gart_actor.combat_art_shift
			var gap := boss.x - pet.position.x - shift.x
			var crowd := 1.0 - smoothstep(55.0, 76.0, gap)
			shift.x -= maxf(0.0, 57.0 - gap)
			shift.y += crowd * maxf(0.0, minf(462.0, boss.y + 39.0) - pet.position.y - shift.y)
		shift = pet.combat_art_shift.move_toward(shift, 435.0 * _gart_step)
		_project_gart_unit(pet, shift)
	_jack_occlusion.project_offsets_only = true
	_jack_occlusion.projected_offsets = _gart_offsets
	super._layout_unit_captions()

func _project_gart_unit(actor: BattleUnit, shift: Vector2) -> void:
	_gart_offsets[actor] = shift
	actor.combat_art_shift = shift
	var pose := actor.transform
	pose.origin += shift
	RenderingServer.canvas_item_set_transform(actor.get_canvas_item(), pose)
	RenderingServer.canvas_item_set_z_index(actor.get_canvas_item(), int(pose.origin.y))

func _caption_shift(unit: BattleUnit) -> Vector2:
	return _gart_offsets.get(unit, Vector2.ZERO)

func _caption_bounds() -> Rect2:
	if not _gart_offsets.is_empty() and combat_live and not battle_finished:
		return Rect2(8, 145, 1264, 490)
	return super._caption_bounds()

func _join_enemy_caption(unit: BattleUnit) -> bool:
	# The knight stands behind the ranged line in this view. Keep his
	# name above his bar instead of across the mage's face.
	if not _gart_offsets.is_empty() and combat_live and unit.visual_role == "knight":
		return true
	return super._join_enemy_caption(unit)
