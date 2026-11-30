extends "res://scripts/battle/battle.gd"
## Provisional human encounters for the F6 deck. Red Sails keeps its own
## exact authored encounter resources and presentation.

const SHIELD := "res://resources/units/royal_deserter_shield.tres"
const GART_UNIT := "res://resources/units/gart.tres"
const CROSSBOW := "res://resources/units/road_deserter_crossbow.tres"
const SCOUT := "res://resources/units/road_scout.tres"
const MEDIC := "res://resources/units/road_field_medic.tres"
const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
const PLATES := [
	"res://assets/pixel/battle/arenas/act2_golden_harvest/two_uniforms.webp",
	"res://assets/pixel/act2_red_sails/crossing.webp",
	"res://assets/pixel/act2_red_sails/market.webp",
]
# Opt in only to user-accepted per-card arena plates. Other encounters retain
# their original tier fallback, native resource and placement contracts.
const APPROVED_ARENAS := {
	"act2_sack_under_canvas": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/sack_under_canvas.webp", "floor": Rect2(110, 310, 1060, 132)},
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
	"act2_convoy_in_ditch": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/convoy_in_ditch.webp", "floor": Rect2(110, 310, 1060, 132)},
	"act2_sealed_granary": {"plate": "res://assets/pixel/battle/arenas/act2_southern_road/sealed_granary.webp", "floor": Rect2(110, 310, 1060, 132)},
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
var objective_actor: BattleUnit
var objective_recovered := false
var objective_panel: Label

func _load_selected_encounter() -> EncounterData:
	var fight: Dictionary = road_card.fight
	if fight.get("native", false):
		return super._load_selected_encounter()
	var data := EncounterData.new()
	data.encounter_id = road_card.id
	data.title = road_card.title
	data.card_text = road_card.description
	data.wizard_line = road_card.description
	data.arena_id = "act2_golden_harvest"
	data.enemy_unit_paths = PackedStringArray(_paths(fight.pattern))
	data.enemy_names = PackedStringArray(_names(fight.pattern))
	data.enemy_positions = PackedVector2Array(FORMATIONS[int(fight.formation)].slice(0, fight.pattern.length()))
	if fight.get("alternate", false):
		data.alternate_enemy_positions = PackedVector2Array(FORMATIONS[2].slice(0, fight.pattern.length()))
		data.alternate_formation_hint = "Стрелок выходит с ближней стороны, заслон держит дальнюю."
	if fight.has("target"):
		var index := int(fight.target)
		data.enemy_names[index] = "Дозорный" if data.enemy_unit_paths[index] == SCOUT or fight.get("quiet_wave", false) else "Бегущий налётчик"
	var wave: String = fight.get("wave", "")
	if road_card.id == RUN.BOSS_ID and road_facts.has("deserters_left"):
		wave = "g"
	if not wave.is_empty():
		data.second_wave_unit_paths = PackedStringArray(_paths(wave))
		data.second_wave_names = PackedStringArray(_names(wave))
		data.second_wave_positions = PackedVector2Array(FORMATIONS[(int(fight.formation) + 1) % 3].slice(0, wave.length()))
		data.second_wave_hint = "Вторая группа выходит с соседней линии."
		data.wave_intermission_status = "ПЕРЕДЫШКА · проверьте новую линию противника."
		if MEDIC in data.second_wave_unit_paths:
			data.second_wave_hint = "Лекарь лечит раненых рядом. Охота позволит сосредоточиться на нём."
			data.wave_two_status = "ВОЛНА II · Полевой лекарь лечит своих."
		if road_card.id == RUN.BOSS_ID:
			data.second_wave_hint = "Гарт: широкий удар топора. Разведите бойцов; при 50% здоровья — ярость."
			data.wave_two_status = "ВОЛНА II — Гарт. Берегитесь широкого удара топора."
	return data

func _paths(pattern: String) -> Array[String]:
	var paths: Array[String] = []
	for token in pattern:
		match token:
			"c": paths.append(CROSSBOW)
			"a": paths.append(SCOUT)
			"m": paths.append(MEDIC)
			"g": paths.append(GART_UNIT)
			_: paths.append(SHIELD)
	return paths

func _names(pattern: String) -> Array[String]:
	var names: Array[String] = []
	for token in pattern:
		names.append({"c": "Арбалетчик", "s": "Щитоносец", "g": "Гарт", "a": "Дозорный", "m": "Полевой лекарь"}.get(token, "Налётчик"))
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

func _spawn_unit(data: UnitData, team: int, spawn_position: Vector2, name_override: String = "") -> void:
	if team == 1 and not road_card.fight.get("native", false) and data.visual_role in ["royal_deserter_shield", "road_deserter_crossbow"]:
		data = data.duplicate() as UnitData
		var tier := int(road_card.tier)
		var ranged := data.visual_role == "road_deserter_crossbow"
		data.max_hp = (41.0 if ranged else 69.0) + 8.0 * tier
		data.damage = (8.0 if ranged else 7.0) + tier
	super._spawn_unit(data, team, spawn_position, name_override)
	if team == 1 and data.visual_role == "gart":
		var gart: BattleUnit = units.back()
		gart.boss_enraged.connect(_on_gart_enraged)

func _on_gart_enraged(_gart: BattleUnit) -> void:
	# The human commander uses phase stats without Bone Warden summons,
	# giant scale, or Act I verdict logic.
	enemy_label.text = "ГАРТ · ЯРОСТЬ"
	_set_status("Гарт в ярости — удары сильнее и чаще!")

func _ready() -> void:
	super._ready()
	var profile := _active_arena_profile()
	battle_backdrop.texture = load(profile.plate if not profile.is_empty() else PLATES[int(road_card.tier)])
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

func _process(delta: float) -> void:
	super._process(delta)
	_update_objective()

func _update_objective() -> void:
	if not is_instance_valid(objective_panel):
		return
	var left := maxf(0.0, float(road_card.fight.time) - combat_elapsed)
	if objective_recovered:
		objective_panel.text = "ПЕРЕХВАТ УДАЛСЯ"
	elif left > 0.0:
		objective_panel.text = ("ДОЗОРНЫЙ · ПЕРЕХВАТ %.1f сек." if is_instance_valid(objective_actor) and objective_actor.visual_role == "road_scout" else "ПЕРЕХВАТ · %.1f сек.") % left
	else:
		objective_panel.text = "ВРЕМЯ ИСТЕКЛО · бой продолжается"

func _on_unit_died(dead_unit: BattleUnit) -> void:
	if is_instance_valid(objective_actor) and dead_unit == objective_actor and combat_elapsed < float(road_card.fight.time):
		objective_recovered = true
		if road_card.fight.get("quiet_wave", false):
			encounter.second_wave_unit_paths = encounter.second_wave_unit_paths.slice(0, 1)
			encounter.second_wave_names = encounter.second_wave_names.slice(0, 1)
			encounter.second_wave_positions = encounter.second_wave_positions.slice(0, 1)
	super._on_unit_died(dead_unit)

func _finish_battle(player_won: bool) -> void:
	if is_instance_valid(objective_panel):
		objective_panel.hide()
	super._finish_battle(player_won)
	if road_card.id == RUN.BOSS_ID and isolated_encounter_review:
		result_subtitle.text = "Гарт повержен. Дорога в город открыта." if player_won else "Гарт удержал ворота и обоз."
