extends "res://scripts/battle/battle.gd"
## Encounter-specific objectives; only attached by the isolated Red Sails host.

const RULES := preload("res://scripts/event/act2_red_sails_rules.gd")
const BOOK_LIMIT := 9.0

var toll_leader: BattleUnit
var book_recovered := false
var objective_caption: Label
var market_screen: Sprite2D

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
	var plate_name := "crossing" if is_receipt else "market"
	battle_backdrop.texture = load("res://assets/pixel/act2_red_sails/%s.webp" % plate_name)
	enemy_label.text = "ЛЮДИ ПЕРЕПРАВЫ" if is_receipt else "ЛЮДИ РЫНКА"
	if not is_receipt:
		_add_market_screen()
		return
	for actor in units:
		if actor.team == 1:
			toll_leader = actor
	objective_caption = Label.new()
	objective_caption.add_theme_color_override("font_color", Color("f2d6a6"))
	objective_caption.add_theme_color_override("font_shadow_color", Color("17100c"))
	objective_caption.add_theme_constant_override("shadow_offset_y", 2)
	objective_caption.text = "КНИГА ПОБОРОВ · перехватите главаря за 9 сек."
	objective_caption.position = Vector2(25, 130)
	objective_caption.z_index = 15
	add_child(objective_caption)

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

func _begin_wave_intermission() -> void:
	super._begin_wave_intermission()
	if is_instance_valid(market_screen) and wave_intermission:
		var lift := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		lift.tween_property(market_screen, "scale:y", 0.18, 0.45)

func _process(delta: float) -> void:
	super._process(delta)
	if not is_instance_valid(objective_caption) or not combat_started or battle_finished:
		return
	if book_recovered:
		objective_caption.text = "КНИГА У ОТРЯДА · завершите бой"
	elif combat_elapsed >= BOOK_LIMIT:
		objective_caption.text = "КНИГА УШЛА НА ПАРОМ · бой продолжается"
	else:
		objective_caption.text = "ПЕРЕХВАТИТЕ ГЛАВАРЯ · %.1f сек." % (BOOK_LIMIT - combat_elapsed)

func _on_unit_died(dead_unit: BattleUnit) -> void:
	if not battle_finished and dead_unit == toll_leader and combat_elapsed < BOOK_LIMIT:
		book_recovered = true
	super._on_unit_died(dead_unit)

func _finish_battle(player_won: bool) -> void:
	if is_instance_valid(objective_caption):
		objective_caption.hide()
	super._finish_battle(player_won)
