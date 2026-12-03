class_name LastRiteController
extends Node2D

# Encounter-scoped ritual. Does not affect the old Grave Bellkeeper, Whistle,
# global targeting rules, party-size scalers, or any other card.
const IDLE := 0
const WAITING := 1
const TELEGRAPH := 2
const FURY := 3

# Small encounter-local caption, using the existing unit font and reserved
# readout lanes. The plate is not a new phase or a new effect asset.
const WARNING_TEXT := "ПОСЛЕДНИЙ ОБРЯД"
const WARNING_FONT_SIZE := 16
const WARNING_HEIGHT := 30.0
const WARNING_MARGIN := 6.0
var _warning_rect := Rect2()

var data: LastRiteData
var priest: BattleUnit
var bearers: Array[BattleUnit] = []
var phase: int = IDLE
var seconds_remaining := 0.0
var revival_spent := false
var warning_count := 0
var revive_count := 0
var fury_count := 0
var cancelled_count := 0
var _base_attack_intervals: Dictionary = {}


func _ready() -> void:
	set_process(false)
	z_index = 1600


func configure(leader: BattleUnit, attendants: Array[BattleUnit], tuning: LastRiteData) -> void:
	stop_rite()
	priest = leader
	bearers = attendants.duplicate()
	data = tuning
	revival_spent = false
	warning_count = 0
	revive_count = 0
	fury_count = 0
	cancelled_count = 0
	if is_instance_valid(priest) and not priest.died.is_connected(_on_priest_died):
		priest.died.connect(_on_priest_died)


func start_rite() -> void:
	if data == null or not is_instance_valid(priest) or not priest.alive:
		return
	if bearers.size() != 2:
		push_warning("Last Rite expects exactly two authored pallbearers.")
		return
	phase = WAITING
	seconds_remaining = data.initial_delay
	set_process(true)


func _process(delta: float) -> void:
	advance_battle(delta)


func advance_battle(delta: float) -> void:
	if phase == IDLE or data == null:
		return
	if not is_instance_valid(priest) or not priest.alive:
		stop_rite()
		return
	seconds_remaining -= maxf(0.0, delta)
	if phase == TELEGRAPH:
		queue_redraw()
	if seconds_remaining > 0.0:
		return
	match phase:
		WAITING:
			phase = TELEGRAPH
			_warning_rect = warning_readout_request()
			warning_count += 1
			seconds_remaining = data.telegraph_seconds
			queue_redraw()
		TELEGRAPH:
			_resolve_rite()
		FURY:
			_finish_fury()


func _resolve_rite() -> void:
	if not priest.alive:
		stop_rite()
		return
	if not revival_spent:
		for bearer in bearers:
			if is_instance_valid(bearer) and not bearer.alive:
				if bearer.revive_from_last_rite(data.revive_hp_fraction):
					get_tree().call_group("combat_audio", "play_event", "last_rite", "funeral_priest")
					revival_spent = true
					revive_count += 1
					phase = WAITING
					seconds_remaining = data.cooldown_seconds
					queue_redraw()
					return
	# Revive is unavailable or not needed: speed up only living pallbearers
	# for one short window; restore their original cadence afterwards.
	_base_attack_intervals.clear()
	for bearer in bearers:
		if not is_instance_valid(bearer) or not bearer.alive:
			continue
		_base_attack_intervals[bearer.get_instance_id()] = bearer.attack_interval
		bearer.attack_interval = maxf(0.25, bearer.attack_interval * data.fury_attack_interval_multiplier)
	if _base_attack_intervals.is_empty():
		phase = WAITING
		seconds_remaining = data.cooldown_seconds
		queue_redraw()
		return
	fury_count += 1
	get_tree().call_group("combat_audio", "play_event", "last_rite", "funeral_priest")
	phase = FURY
	seconds_remaining = data.fury_seconds
	queue_redraw()


func _finish_fury() -> void:
	_restore_fury()
	phase = WAITING
	seconds_remaining = maxf(0.1, data.cooldown_seconds - data.fury_seconds)
	queue_redraw()


func _restore_fury() -> void:
	for bearer in bearers:
		if is_instance_valid(bearer) and _base_attack_intervals.has(bearer.get_instance_id()):
			bearer.attack_interval = float(_base_attack_intervals[bearer.get_instance_id()])
	_base_attack_intervals.clear()


func stop_rite() -> void:
	_warning_rect = Rect2()
	if phase == TELEGRAPH:
		cancelled_count += 1
	_restore_fury()
	phase = IDLE
	seconds_remaining = 0.0
	set_process(false)
	queue_redraw()


func _on_priest_died(dead: BattleUnit) -> void:
	if dead == priest:
		stop_rite()


# The battle caption allocator runs after all HP/name positions are settled,
# before transient damage/status labels. These methods expose only visual
# geometry; no unit, phase duration, target or outcome is modified.
func warning_readout_request() -> Rect2:
	if phase != TELEGRAPH or not is_instance_valid(priest) or not priest.alive or not priest.health_bar.is_visible_in_tree():
		return Rect2()
	var font := priest.name_label.get_theme_font("font")
	var width := ceilf(font.get_string_size(WARNING_TEXT, HORIZONTAL_ALIGNMENT_LEFT, -1, WARNING_FONT_SIZE).x) + 38.0
	var bar := priest.health_bar.get_global_rect()
	return Rect2(Vector2(bar.get_center().x - width * 0.5, bar.position.y - WARNING_HEIGHT - WARNING_MARGIN), Vector2(width, WARNING_HEIGHT))


func place_warning_readout(rect: Rect2) -> void:
	_warning_rect = rect
	queue_redraw()


func warning_readout_rect() -> Rect2:
	return _warning_rect if phase == TELEGRAPH and is_instance_valid(priest) and priest.alive else Rect2()


func _draw() -> void:
	var rect := warning_readout_rect()
	if not rect.has_area():
		return
	var plate := Rect2(to_local(rect.position), rect.size)
	var font := priest.name_label.get_theme_font("font")
	var border := Color("ab7053")
	var ember := Color("efb68b")
	# Preserve the pentagram ritual identity, with enough contrast against
	# both the wet flagstones and the red cathedral drapes.
	draw_rect(plate, Color(0.045, 0.026, 0.024, 0.94))
	draw_rect(plate, border, false, 1.0)
	var center := plate.position + Vector2(16.0, 14.5)
	draw_arc(center, 9.0, 0.0, TAU, 24, border, 1.2, true)
	for i in range(5):
		var start := center + Vector2.from_angle(-PI * 0.5 + float(i) * TAU / 5.0) * 8.0
		var end := center + Vector2.from_angle(-PI * 0.5 + float((i + 2) % 5) * TAU / 5.0) * 8.0
		draw_line(start, end, ember, 1.2, true)
	var baseline := plate.position + Vector2(30.0, (WARNING_HEIGHT - font.get_height(WARNING_FONT_SIZE)) * 0.5 + font.get_ascent(WARNING_FONT_SIZE) - 1.0)
	draw_string(font, baseline, WARNING_TEXT, HORIZONTAL_ALIGNMENT_LEFT, -1, WARNING_FONT_SIZE, ember)
	# Drain with the existing telegraph clock; never time the ritual by the UI.
	var fraction := clampf(seconds_remaining / maxf(0.01, data.telegraph_seconds), 0.0, 1.0)
	draw_rect(Rect2(plate.position + Vector2(2.0, plate.size.y - 3.0), Vector2((plate.size.x - 4.0) * fraction, 2.0)), border)
