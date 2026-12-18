extends "res://scripts/battle/battle.gd"
## Shared by campaign battles and the isolated Red Sails review.
## Keep the chapter and travel illustrations independent of the arena plates.

const RULES := preload("res://scripts/event/act2_red_sails_rules.gd")
const MARKET_PLATE := "res://assets/pixel/battle/arenas/act2_southern_road/closing_market_v5.webp"
const RECEIPT_PLATE := "res://assets/pixel/battle/arenas/act2_southern_road/false_receipt_v5.webp"
const BOOK_LIMIT := 9.0
const MARKET_SHADER := preload("res://shaders/closing_market_pilot.gdshader")

var toll_leader: BattleUnit
var toll_guard: BattleUnit
var book_recovered := false
var objective_caption: Label
var book_ring: Line2D
var market_screen: Sprite2D
var market_motion_preview := false
var market_motion_elapsed := 0.0
var _market_wind := 1.0
var _market_motion_material: ShaderMaterial

func _get_combat_bounds() -> Rect2:
	# The planks start lower than the market stones in the source paintings.
	# Values are local to UnitsLayer; soles sit below the unit origin.
	if encounter != null and encounter.encounter_id == RULES.RECEIPT:
		return Rect2(110.0, 311.0, 1060.0, 101.0)
	return Rect2(110.0, 265.0, 1060.0, 149.0)

func _get_placement_regions() -> Array[Rect2]:
	var placement := PLAYER_PLACEMENT_BOUNDS.intersection(_get_combat_bounds())
	return [placement]

func _ready() -> void:
	super._ready()
	var is_receipt: bool = encounter.encounter_id == RULES.RECEIPT
	battle_backdrop.texture = load(RECEIPT_PLATE if is_receipt else MARKET_PLATE)
	_set_enemy_label("ЛЮДИ ПЕРЕПРАВЫ" if is_receipt else "ЛЮДИ РЫНКА")
	objective_caption = Label.new()
	objective_caption.add_theme_color_override("font_color", Color("f2d6a6"))
	objective_caption.add_theme_color_override("font_shadow_color", Color("17100c"))
	objective_caption.add_theme_constant_override("shadow_offset_y", 2)
	objective_caption.position = Vector2(25, 130)
	objective_caption.z_index = 15
	add_child(objective_caption)
	if not is_receipt:
		_add_market_screen()
		_refresh_market_notice()
		if market_motion_preview:
			set_market_motion(true)
		return
	# Both slots use the same shield resource. Bind the authored names at spawn.
	for actor in units:
		if actor.team != 1:
			continue
		if actor.display_name == encounter.enemy_names[1]:
			toll_leader = actor
		elif actor.display_name == encounter.enemy_names[0]:
			toll_guard = actor
	if is_instance_valid(toll_leader):
		book_ring = Line2D.new()
		book_ring.name = "BookInterceptTime"
		book_ring.width = 2.5
		book_ring.default_color = Color("e4b17a")
		book_ring.z_index = 93
		book_ring.z_as_relative = false
		book_ring.position = Vector2(0, BattleUnit.FLOOR_CONTACT_Y)
		toll_leader.add_child(book_ring)
	_refresh_book_notice()

func _add_market_screen() -> void:
	if battle_backdrop.texture == null:
		return
	# Hang part of the source-painted blue awning over the shutter in wave I.
	# The raised screen stays clear of the combat floor and its indicators.
	market_screen = Sprite2D.new()
	market_screen.texture = battle_backdrop.texture
	market_screen.region_enabled = true
	market_screen.region_rect = Rect2(866, 75, 225, 44)
	market_screen.centered = false
	market_screen.position = Vector2(203, 109)
	market_screen.scale = Vector2(1.05, 3.18)
	market_screen.modulate = Color(0.74, 0.75, 0.76)
	battle_backdrop.add_child(market_screen)

# QA comparison. The authored wave screen above remains independent because
# use_parent_material is off; neither this action nor V changes battle rules.
func set_market_motion(enabled: bool) -> void:
	if not market_motion_preview or encounter.encounter_id != RULES.MARKET or battle_finished:
		return
	if enabled:
		if _market_motion_material == null:
			_market_motion_material = ShaderMaterial.new()
			_market_motion_material.shader = MARKET_SHADER
			_market_motion_material.set_shader_parameter("source_plate", battle_backdrop.texture)
		market_motion_elapsed = 0.0
		_market_wind = 0.38 if combat_live else 1.0
		_market_motion_material.set_shader_parameter("elapsed", market_motion_elapsed)
		_market_motion_material.set_shader_parameter("wind_strength", _market_wind)
		if combat_started:
			# A/B during an ongoing fight must not reopen the shutters.
			market_motion_elapsed = 1.5
			_market_motion_material.set_shader_parameter("elapsed", market_motion_elapsed)
		battle_backdrop.material = _market_motion_material
	else:
		battle_backdrop.material = null


func _unhandled_key_input(event: InputEvent) -> void:
	if market_motion_preview and encounter.encounter_id == RULES.MARKET and not battle_finished \
			and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_V:
		set_market_motion(battle_backdrop.material == null)
		get_viewport().set_input_as_handled()


func _advance_market_motion(delta: float) -> void:
	if _market_motion_material == null or battle_backdrop.material != _market_motion_material or battle_finished or get_tree().paused:
		return
	market_motion_elapsed += delta
	var intensity := 0.38 if combat_started and not wave_intermission else 1.0
	_market_wind = move_toward(_market_wind, intensity, delta * 1.8)
	_market_motion_material.set_shader_parameter("elapsed", market_motion_elapsed)
	_market_motion_material.set_shader_parameter("wind_strength", _market_wind)


func _begin_wave_intermission() -> void:
	super._begin_wave_intermission()
	if is_instance_valid(market_screen) and wave_intermission:
		objective_caption.hide()
		var lift := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		lift.tween_property(market_screen, "scale:y", 0.18, 0.45)

func _process(delta: float) -> void:
	super._process(delta)
	_advance_market_motion(delta)
	if encounter.encounter_id == RULES.MARKET:
		_refresh_market_notice()
	else:
		_refresh_book_notice()

func _refresh_market_notice() -> void:
	if battle_finished or not is_instance_valid(objective_caption):
		return
	if wave_intermission:
		objective_caption.hide()
		return
	var lines := PackedStringArray()
	for actor: BattleUnit in units:
		if actor.team != 1 or not actor.alive:
			continue
		var aimed := actor.target if combat_started else actor._find_preferred_enemy()
		if is_instance_valid(aimed) and aimed.alive:
			var title := "Щитоносец"
			if actor.visual_role == "road_deserter_crossbow":
				title = "Верхний стрелок" if battle_wave_index == 1 else "Нижний стрелок"
			lines.append(title + " → " + aimed.display_name)
	objective_caption.visible = not lines.is_empty()
	objective_caption.text = "    ".join(lines)

func _refresh_book_notice() -> void:
	if not is_instance_valid(objective_caption) or battle_finished:
		return
	_update_book_ring()
	var status := "КНИГА ПОБОРОВ · главарь отмечен кольцом · 9 с"
	if book_recovered:
		status = "ГЛАВАРЬ ПАЛ · победите, чтобы забрать книгу"
	elif combat_elapsed >= BOOK_LIMIT:
		status = "КНИГУ УВЕЗЛИ · бой продолжается"
	elif combat_started:
		status = "ПЕРЕХВАТИТЕ ГЛАВАРЯ · %s с" % _objective_seconds(BOOK_LIMIT - combat_elapsed)
	if is_instance_valid(toll_guard) and toll_guard.alive:
		var aimed := toll_guard.target if combat_started else toll_guard._find_preferred_enemy()
		if is_instance_valid(aimed) and aimed.alive:
			status += "    Щитоносец → " + aimed.display_name
	objective_caption.text = status

func _update_book_ring() -> void:
	if not is_instance_valid(book_ring):
		return
	var left := BOOK_LIMIT - combat_elapsed
	book_ring.visible = not battle_finished and not book_recovered and toll_leader.alive and left > 0.0
	if book_ring.visible:
		book_ring.points = _support_ellipse(maxf(25.0, toll_leader.body_radius + 7.0), 10.0, left / BOOK_LIMIT)

func _on_unit_died(dead_unit: BattleUnit) -> void:
	if dead_unit == toll_leader and is_instance_valid(book_ring):
		book_ring.hide()
	if not battle_finished and dead_unit == toll_leader and combat_elapsed < BOOK_LIMIT:
		book_recovered = true
	super._on_unit_died(dead_unit)

func _finish_battle(player_won: bool) -> void:
	if is_instance_valid(book_ring):
		book_ring.hide()
	if is_instance_valid(objective_caption):
		objective_caption.hide()
	super._finish_battle(player_won)
