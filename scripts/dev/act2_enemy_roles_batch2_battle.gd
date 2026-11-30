extends "res://scripts/dev/act2_arena_pilot_battle.gd"
## Isolated pilot: four original roles, exact accepted arenas and native Battle.
## The normal Act II catalog stays unchanged until the player accepts the pack.

const TRAPPER := "res://resources/units/road_trapper.tres"
const CLEAVER := "res://resources/units/road_cleaver.tres"
const FIREPOT := "res://resources/units/road_firepot.tres"
const BANNER := "res://resources/units/road_banner.tres"
const TRAP_CENTER := Vector2(645, 375)
const TRAP_HALF_WIDTH := 60.0
const TRAP_HALF_HEIGHT := 26.0
const TRAP_ARM_TIME := 1.20
const TRAP_DURATION := 1.80
const TRAP_SLOW := 0.55
const BANNER_RADIUS := 185.0
const BANNER_INTERVAL_FACTOR := 0.80

var role_notice: Label
var trap_marker: Polygon2D
var trap_armed := false
var trap_consumed := false
var snared: BattleUnit
var snared_factor := 1.0
var snare_left := 0.0
var banner_actor: BattleUnit
var banner_links: Dictionary = {}
var banner_intervals: Dictionary = {}
var trap_hits := 0
var banner_peak := 0

func _load_selected_encounter() -> EncounterData:
	var data := super._load_selected_encounter()
	match String(road_card.id):
		"act2_snare_on_trail":
			data.enemy_unit_paths[0] = TRAPPER
			data.enemy_names[0] = "Ловчий"
		"act2_sack_under_canvas":
			data.enemy_unit_paths[0] = CLEAVER
			data.enemy_names[0] = "Рубака"
		"act2_burning_hay":
			data.second_wave_unit_paths[0] = FIREPOT
			data.second_wave_names[0] = "Поджигатель"
			data.second_wave_hint = "Поджигатель бросает горшки. Разведите героев по разным линиям."
			data.wave_two_status = "ВОЛНА II · Горшки бьют по площади."
		"act2_two_captains_yard":
			data.enemy_unit_paths[1] = BANNER
			data.enemy_names[1] = "Знаменосец"
		_:
			pass
	return data

func _ready() -> void:
	super._ready()
	role_notice = Label.new()
	role_notice.position = Vector2(25, 130)
	role_notice.size = Vector2(750, 40)
	role_notice.z_index = 15
	role_notice.add_theme_color_override("font_color", Color("f4d8ab"))
	role_notice.add_theme_color_override("font_shadow_color", Color("17100c"))
	role_notice.add_theme_constant_override("shadow_offset_y", 2)
	add_child(role_notice)
	match String(road_card.id):
		"act2_snare_on_trail":
			role_notice.text = "СИЛОК · обойдите отмеченную зону; 1,2 с до готовности."
			_create_trap_marker()
		"act2_sack_under_canvas":
			role_notice.text = "РУБАКА · сильный одиночный удар; держите его у рыцаря."
		"act2_burning_hay":
			role_notice.text = "ПОДЖИГАТЕЛЬ В РЕЗЕРВЕ · рассредоточьте отряд."
		"act2_two_captains_yard":
			role_notice.text = "ЗНАМЕНОСЕЦ · ускоряет атаки рядом; поставьте его целью."
			for actor: BattleUnit in units:
				if actor.team == 1 and actor.visual_role == "road_banner":
					banner_actor = actor
					break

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

func _process(delta: float) -> void:
	super._process(delta)
	if battle_finished or not combat_live:
		_restore_snare()
		_clear_banner()
		return
	if is_instance_valid(trap_marker):
		_update_trap(delta)
	if is_instance_valid(banner_actor):
		_update_banner()

func _update_trap(delta: float) -> void:
	if is_instance_valid(snared):
		snare_left -= delta
		if snare_left <= 0.0 or not snared.alive:
			_restore_snare()
	if trap_consumed:
		return
	trap_armed = combat_elapsed >= TRAP_ARM_TIME
	if not trap_armed:
		return
	trap_marker.color = Color(0.81, 0.29, 0.12, 0.21)
	role_notice.text = "СИЛОК ГОТОВ · замедляет первого героя в зоне."
	for actor: BattleUnit in units:
		if not actor.alive or actor.team != 0 or actor.visual_role == "jack":
			continue
		var d := actor.position - TRAP_CENTER
		if pow(d.x / TRAP_HALF_WIDTH, 2) + pow(d.y / TRAP_HALF_HEIGHT, 2) > 1.0:
			continue
		trap_consumed = true
		trap_hits += 1
		snared = actor
		snared_factor = actor.wave_move_speed_multiplier
		actor.wave_move_speed_multiplier = snared_factor * TRAP_SLOW
		snare_left = TRAP_DURATION
		trap_marker.hide()
		role_notice.text = "СИЛОК СРАБОТАЛ · %s замедлен." % actor.display_name
		actor._show_status_text("СИЛОК", Color("e4b17a"))
		break

func _restore_snare() -> void:
	if is_instance_valid(snared):
		snared.wave_move_speed_multiplier = snared_factor
		snared = null
		snare_left = 0.0
		if is_instance_valid(role_notice) and trap_consumed and not battle_finished:
			role_notice.text = "СИЛОК ИСЧЕРПАН"

func _update_banner() -> void:
	if not banner_actor.alive:
		_clear_banner()
		return
	for actor: BattleUnit in units:
		if actor == banner_actor or actor.team != 1 or not actor.alive:
			continue
		var in_range := actor.position.distance_to(banner_actor.position) <= BANNER_RADIUS
		if in_range and not banner_intervals.has(actor):
			banner_intervals[actor] = actor.attack_interval
			actor.attack_interval *= BANNER_INTERVAL_FACTOR
			var link := Line2D.new()
			link.width = 1.6
			link.default_color = Color(0.80, 0.61, 0.35, 0.45)
			link.z_index = 92
			units_layer.add_child(link)
			banner_links[actor] = link
			actor._show_status_text("ПОД ЗНАМЕНЕМ", Color("d9b77c"))
		if in_range and banner_links.has(actor):
			var line: Line2D = banner_links[actor]
			line.points = PackedVector2Array([banner_actor.position + Vector2(0, 29), actor.position + Vector2(0, 29)])
		elif not in_range:
			_restore_banner_actor(actor)
	for actor in banner_intervals.keys():
		if not is_instance_valid(actor) or not actor.alive:
			_restore_banner_actor(actor)
	banner_peak = maxi(banner_peak, banner_intervals.size())
	role_notice.text = "ЗНАМЯ · усилено: %d (атаки на 25%% чаще)" % banner_intervals.size()

func _restore_banner_actor(actor) -> void:
	if banner_intervals.has(actor):
		if is_instance_valid(actor):
			actor.attack_interval = float(banner_intervals[actor])
		banner_intervals.erase(actor)
	if banner_links.has(actor):
		if is_instance_valid(banner_links[actor]):
			banner_links[actor].queue_free()
		banner_links.erase(actor)

func _clear_banner() -> void:
	for actor in banner_intervals.keys():
		_restore_banner_actor(actor)

func _on_unit_died(dead_unit: BattleUnit) -> void:
	if is_instance_valid(banner_actor) and dead_unit == banner_actor:
		_clear_banner()
		role_notice.text = "ЗНАМЕНОСЕЦ ПАЛ · усиление снято"
	if is_instance_valid(snared) and dead_unit == snared:
		_restore_snare()
	super._on_unit_died(dead_unit)

func _finish_battle(player_won: bool) -> void:
	_restore_snare()
	_clear_banner()
	if is_instance_valid(trap_marker):
		trap_marker.hide()
	if is_instance_valid(role_notice):
		role_notice.hide()
	super._finish_battle(player_won)
