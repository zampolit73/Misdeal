extends Control
## Battle planning B+C. A reversible presentation over the production planner.
## UI seconds drive the fold and the hit glow only. Orders use the executor clock.
const PORTRAIT := preload("res://scripts/battle/planning/battle_portrait.gd")
const CROWN := preload("res://scripts/battle/planning/battle_crown.gd")
const SKIN := preload("res://scripts/battle/planning/battle_plan_skin.gd")
const PLAN := preload("res://scripts/battle/planning/hero_battle_plan.gd")
const CLASSIC := {"assault":"Натиск", "formation":"Строй", "hunt":"Охота",
	"sacrifice":"Жертва", "defiance":"Неповиновение"}
const FOLD_SECONDS := 0.68

var controller: Node
var battle: Control
var ui: CanvasLayer
var crown: CROWN
var start_button: Button
var cards := {}
var slots := {}
var collapse := 0.0
var _clock := 0.0
var _fold := 0.0
var _actors := {}
var _feedback := {}
var _readouts := {}
var _rimmed := {}
var _ledger: Button
var _classic := false
var _active := false
var _compact := false
var _scale := 1.0
var _floor_shade: TextureRect

func bind(owner_controller: Node) -> void:
	name = "BattleHybrid"
	controller = owner_controller
	battle = controller.battle
	ui = controller.ui
	size = Vector2(1280, 720)
	mouse_filter = MOUSE_FILTER_IGNORE
	ui.move_child(self, 0)
	_floor_shade = TextureRect.new()
	_floor_shade.mouse_filter = MOUSE_FILTER_IGNORE
	_floor_shade.texture = SKIN.frame(false).texture
	_floor_shade.size = Vector2(1280, 206)
	_floor_shade.position = Vector2(0, 514)
	add_child(_floor_shade)
	crown = CROWN.new()
	add_child(crown)
	crown.bind(battle, ui)
	start_button = ui.start_button
	# The existing controls keep their signal connections and keyboard actions.
	ui.field.reparent(ui, false)
	ui.field.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	ui.field.size = Vector2(1280, 130)
	start_button.reparent(ui, false)
	crown.layout_field()
	_ledger = ui.button(self, "Приказы", Vector2(1128, 73), Vector2(128, 31), _toggle_ledger)
	_ledger.name = "OrdersToggle"
	SKIN.action(_ledger, SKIN.serif())
	_ledger.tooltip_text = "Показать все действующие приказы и номера этапов."
	_ledger.toggle_mode = true
	_ledger.hide()
	for actor in battle.units:
		if actor.team == 0 and actor.visual_role in controller.plans:
			_add_actor(actor)
	ui.presentation_changed.connect(_mode_changed)
	_mode_changed()
	present(0.0)

func _add_actor(actor: BattleUnit) -> void:
	var role := actor.visual_role
	_actors[role] = actor
	_readouts[role] = [actor.name_label_anchor_y, actor.name_label.visible, actor.health_bar.visible]
	var card := PORTRAIT.new()
	card.name = "Portrait_" + role
	add_child(card)
	cards[role] = card
	var buttons: Array[Button] = []
	for index in 3:
		var item := Button.new()
		item.name = "Order%d" % (index + 1)
		item.position = PORTRAIT.SLOTS[index] - Vector2(21, 21)
		item.size = Vector2(42, 42)
		item.flat = true
		item.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		for state in ["normal", "hover", "pressed", "disabled"]:
			item.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		item.add_theme_stylebox_override("focus", SKIN.focus())
		item.pressed.connect(ui.select_order.bind(role, index))
		item.mouse_entered.connect(ui._hover_order.bind(role, index, item))
		item.mouse_exited.connect(ui._exit_plan_hover.bind(item))
		item.focus_entered.connect(ui._hover_order.bind(role, index, item))
		item.focus_exited.connect(ui._exit_plan_hover.bind(item))
		card.add_child(item)
		buttons.append(item)
	slots[role] = buttons
	_feedback[role] = {"hp":actor.hp, "trail":actor.hp / maxf(1, actor.max_hp),
		"flash":0.0, "stage":0, "change":1.0}

func _rim(bar: Control) -> void:
	# Draw in the actual readout so its collision lanes, phase notch,
	# team badge, perspective and visibility stay in the unit's space.
	var edge := Rect2(Vector2.ZERO, bar.size)
	bar.draw_rect(edge.grow(1.5), Color("130d0c"), false, 3.0)
	bar.draw_rect(edge.grow(1.5), Color("c2975f"), false, 1.0)
	bar.draw_line(Vector2(1, 1), Vector2(bar.size.x - 1, 1), Color("ffdda366"), 1.0)

func focus_slot(role: String, index: int) -> void:
	if slots.has(role) and index >= 0 and index < 3:
		var item: Button = slots[role][index]
		if item.is_visible_in_tree() and not item.disabled:
			item.grab_focus()

func _toggle_ledger() -> void:
	ui.hud.set_compact(not _ledger.button_pressed)
	_ledger.text = "Свернуть" if _ledger.button_pressed else "Приказы"

func _mode_changed() -> void:
	var field: bool = ui.field.visible
	crown.place_launch(field)
	if field:
		ui.preparation.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	ui.preparation.mouse_filter = MOUSE_FILTER_IGNORE if field else MOUSE_FILTER_STOP
	if not field and not ui.overview.visible and not ui.detail.visible and not ui.picker.visible:
		# The planner closes just before Battle starts its intro.
		if not controller.using_classic:
			return
	present(0.0)

func _apply_mode(active: bool, compact: bool) -> void:
	if active == _active and compact == _compact:
		return
	_active = active
	_compact = compact
	visible = active
	crown.display(active, compact)
	_ledger.set_pressed_no_signal(false)
	_toggle_ledger()
	for role in _actors:
		var actor: BattleUnit = _actors[role]
		if not is_instance_valid(actor) or not actor.alive:
			continue
		var saved: Array = _readouts[role]
		actor.name_label_anchor_y = actor.health_bar_anchor.y - 34 if active else float(saved[0])
		actor.name_label.visible = saved[1] and not compact
		actor.health_bar.visible = saved[2] and not compact
		if compact:
			var leader := actor.get_node_or_null("HealthLeader") as Line2D
			if leader != null:
				leader.hide()

func finish() -> void:
	visible = false
	crown.finish()

func present(delta: float) -> void:
	if controller.completed or battle.battle_finished:
		finish()
		return
	var live: bool = battle.combat_started and not battle.wave_intermission
	var field: bool = ui.field.visible and controller.editable()
	_classic = controller.using_classic
	_apply_mode(field or live, live)
	visible = _active
	if not _active:
		return
	_clock += delta
	if _classic:
		# Classic preparation has no glass cards to fold.
		_fold = 1.0
	_fold = move_toward(_fold, 1.0 if live else 0.0, delta / FOLD_SECONDS)
	collapse = smoothstep(0.0, 1.0, _fold)
	_ledger.visible = battle.combat_live and not _classic
	_floor_shade.position.y = 514 + 42 * collapse
	crown.update_text()
	var feet := 0.0
	var dragging := false
	for actor in battle.units:
		if actor.alive:
			var bar: Control = actor.health_bar
			if not _rimmed.has(bar.get_instance_id()):
				_rimmed[bar.get_instance_id()] = true
				bar.draw.connect(_rim.bind(bar))
				bar.queue_redraw()
			feet = maxf(feet, actor.global_position.y + 49.0)
			if actor.dragging:
				dragging = true
	_floor_shade.visible = not dragging
	# Low deployment floors (e.g. Court) keep the full playing area.
	var fit := clampf((715.0 - feet) / 175.0, 0.63, 1.0)
	if _clock == 0.0:
		_scale = fit
	_scale = minf(fit, _scale + delta * 1.8)
	# Use the full width for names and commands whenever only the arch
	# needs to shrink. Both the arch and the plaque stay below the feet.
	var plate_scale := minf(1.0, _scale * 1.16)
	var factor := lerpf(plate_scale, 1.0, collapse)
	var spacing := lerpf(418.0 * plate_scale, 320.0, collapse)
	var i := 0
	for role: String in cards:
		var actor: BattleUnit = _actors[role]
		if not is_instance_valid(actor):
			continue
		var card: Control = cards[role]
		card.visible = not dragging
		var center := 640.0 + (float(i) - 0.5 * (cards.size() - 1)) * spacing
		card.position = Vector2(roundf(center - 209 * factor), roundf(720 - 184 * factor))
		card.scale = Vector2.ONE * factor
		var data := _snapshot(role, actor, delta, field)
		card.set_data(data, collapse, _clock, _scale / plate_scale)
		i += 1
	queue_redraw()

func _snapshot(role: String, actor: BattleUnit, delta: float, field: bool) -> Dictionary:
	var runner: RefCounted = controller.executors.get(role)
	var executing: bool = not _classic and runner != null and runner.index >= 0 and not field
	var orders: Array = runner.orders if executing else controller.plans[role].orders
	var step: int = runner.index if executing else 0
	var order: Dictionary = orders[step]
	var tactic: String = battle.tactical_order if _classic else order.tactic
	var label: String = CLASSIC.get(tactic, tactic) if _classic else PLAN.TACTIC_NAMES[PLAN.TACTICS.find(tactic)]
	var timer := "до конца"
	if executing:
		timer = ui.timer_text(order, runner.elapsed, step == orders.size() - 1)
	elif not _classic and orders.size() > 1:
		var trigger: String = {"time":"через", "damage_dealt":"удар · до", "damage_taken":"урон · до",
			"personal_kill":"убийство · до", "hp_below_50":"½ HP · до"}.get(order.condition, "до")
		timer = "%s %d с" % [trigger, order.limit]
	var target := PLAN.target_of(order)
	var target_text := ""
	if not _classic:
		target_text = controller.enemy_label(target) if is_instance_valid(target) and target.alive else ui.PRIORITIES[PLAN.PRIORITIES.find(order.priority)]
	var fx: Dictionary = _feedback[role]
	var hp := maxf(0.0, actor.hp)
	var ratio := hp / maxf(actor.max_hp, 1.0)
	fx.flash = 1.0 if hp < fx.hp else move_toward(fx.flash, 0, 3.5 * delta)
	fx.hp = hp
	fx.trail = maxf(ratio, move_toward(fx.trail, ratio, delta * 0.75 if fx.flash < 0.45 else 0.0))
	fx.change = 0.0 if step != fx.stage else minf(1.0, fx.change + delta)
	fx.stage = step
	var actions: Array[String] = []
	var hover := -1
	for index in 3:
		var item: Button = slots[role][index]
		if _classic and index == 0:
			actions.append(tactic)
		elif not _classic and index < orders.size():
			actions.append(orders[index].tactic)
		item.visible = field and actor.alive and collapse < 0.04
		item.disabled = index > orders.size()
		if not item.visible or item.disabled:
			continue
		var help: String = "Добавить приказ " + ui.STAGES[index]
		if index < orders.size():
			var part: Dictionary = orders[index]
			var foe := PLAN.target_of(part)
			var priority: String = controller.enemy_label(foe) if is_instance_valid(foe) and foe.alive else ui.PRIORITIES[PLAN.PRIORITIES.find(part.priority)]
			help = "%s · %s · %s\n%s" % [ui.STAGES[index], PLAN.TACTIC_NAMES[PLAN.TACTICS.find(part.tactic)], priority, ui._summary_end(part, index == orders.size() - 1)]
		help = controller.role_name(role) + " · " + help
		if item.tooltip_text != help:
			item.tooltip_text = help
			item.accessibility_name = help
		if item.is_hovered() or item.has_focus():
			hover = index
	return {"role":role, "hero":controller.role_name(role), "hp":hp, "max_hp":actor.max_hp,
		"alive":actor.alive, "tactic":tactic, "label":label, "timer":timer, "target":target_text,
		"orders":actions, "step":step, "hover":hover, "editing":hover >= 0,
		"flash":fx.flash, "trail":fx.trail, "change":fx.change}

func _draw() -> void:
	if collapse <= 0.0:
		return
	for role in _actors:
		var actor: BattleUnit = _actors[role]
		if not is_instance_valid(actor) or not actor.alive:
			continue
		var at := actor.get_global_transform_with_canvas() * Vector2(0, 44)
		var points := PackedVector2Array([at + Vector2.LEFT * 5, at + Vector2.UP * 5,
			at + Vector2.RIGHT * 5, at + Vector2.DOWN * 5])
		draw_colored_polygon(points, Color(PORTRAIT.TINT[role], collapse))
		SKIN.diamond(self, at, Color(SKIN.PALE, collapse), 5)
