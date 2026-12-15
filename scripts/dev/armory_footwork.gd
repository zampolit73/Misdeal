extends "res://scripts/dev/armory_impact.gd"
## F6 only. Carry the same fight through three distinct, continuous approach paths.
## No simulation positions, collision radii, target choices or timers change.
const MAX_SPEED := 180.0
const BOTTOM := 464.0
var flank: BattleUnit
var knight: BattleUnit
var lanes := {}
var _side := 0
var trial_guard := false

func _ready() -> void:
	super._ready()
	if not directional_ready:
		return
	deal_label.text = "E · ДВИЖЕНИЕ ОТРЯДА"
	HUD.fit_battle_progress(deal_label)
	_jack_occlusion.projected_offsets = lanes
	for u: BattleUnit in units:
		if u.visual_role == "bone_thrall":
			flank = u
		if u.visual_role == "knight":
			knight = u

# Optional local loadout for matched E/F replays. No RunState write.
func _unhandled_key_input(event: InputEvent) -> void:
	super._unhandled_key_input(event)
	if event is InputEventKey and event.pressed and not event.echo and not event.get_modifiers_mask() \
			and (event.keycode == KEY_B or event.physical_keycode == KEY_B):
		if toggle_trial_guard():
			get_viewport().set_input_as_handled()

func toggle_trial_guard() -> bool:
	var plan := combat_plan_controller
	if not isolated_encounter_review or not is_instance_valid(knight) or not is_instance_valid(plan) \
			or not plan.editable() or plan.picking_target or plan.ui.detail.visible:
		return false
	if not trial_guard and knight.relic_effects.has("opening_guard"):
		return false
	knight.relic_effects = knight.relic_effects.duplicate()
	trial_guard = not trial_guard
	if trial_guard:
		knight.relic_effects["opening_guard"] = preload("res://resources/artifacts/iron_rosary.tres")
		_set_status("Железные чётки у Рыцаря. Первый удар слабее на 20% при здоровье от 90%. B — снять.")
	else:
		knight.relic_effects.erase("opening_guard")
		_set_status("Железные чётки сняты. B — надеть.")
	return true

func display_point(actor: BattleUnit) -> Vector2:
	return _approach_point(actor)

func _approach_point(actor: BattleUnit) -> Vector2:
	return super.display_point(actor) + Vector2(lanes.get(actor,Vector2.ZERO))

func _process(delta: float) -> void:
	super._process(delta)
	if not combat_live or battle_finished or not directional_ready:
		return
	var suit: BattleUnit = armory_hazard.source
	if not is_instance_valid(suit):
		return
	var center: Vector2 = view * suit.position
	if is_instance_valid(flank) and flank.alive:
		_steer(flank, _watchman_route(suit, center), delta)
	if is_instance_valid(knight) and knight.alive:
		_pass_allies(suit, delta)
	if is_instance_valid(smith) and smith.alive:
		_space_armorer(suit, delta)

# Commit to one side of the suit before the silhouettes meet. Re-evaluating
# the side on every target turn makes the watchman dart across the armor.
func _watchman_route(suit: BattleUnit, center: Vector2) -> Vector2:
	var point := view * flank.position
	var gap := point - center
	var offset := Vector2.ZERO
	if suit.alive:
		var opponent: BattleUnit = flank.target
		var goal := view * opponent.position if is_instance_valid(opponent) else center
		var crossing := is_instance_valid(knight) and knight.alive and knight != opponent and goal.y < center.y + 18.0
		var behind := (goal.y < center.y - 12.0 or crossing) and gap.y < -13.0
		if _side == 0 and gap.x < 66.0:
			_side = -1 if behind else 1
		if _side == -1:
			var rear := 1.0-smoothstep(33.0,67.0,absf(gap.x))
			offset.y = minf(-80.0-gap.y,0.0)*rear
			offset.x = clampf(36.0-gap.x,0.0,44.0)*rear if is_instance_valid(smith) and smith.alive else 0.0
		else:
			var arc := 1.0 - smoothstep(27.0,104.0,absf(gap.x))
			if gap.x < 0.0:
				arc = 1.0 - smoothstep(64.0,130.0,absf(gap.x))
			if _side == 0 and behind:
				arc = 0.0
			offset.y = clampf((81.0-gap.y)*arc,0.0,minf(134.0,BOTTOM-point.y))
			offset.x = clampf(goal.x+76.0-point.x,0.0,46.0)*arc
			if is_instance_valid(knight) and knight.alive and knight != opponent:
				var front := view * knight.position
				var crowd := 1.0 - smoothstep(36.0,94.0,absf(front.y-(point.y+offset.y)))
				offset.x = maxf(offset.x, clampf(front.x+68.0-point.x,0.0,65.0)*crowd*arc)
				offset.y = maxf(offset.y,(center.y+81.0-point.y)*crowd*arc)
	elif not flank.visual_moving:
		offset = lanes.get(flank,Vector2.ZERO)
	return offset

# Only step through the foreground during recovery. Leave the complete
# warning and damage frame on the shared, authoritative floor projection.
func _pass_allies(suit: BattleUnit, delta: float) -> void:
	var point := view * knight.position
	var lift := 0.0
	if armory_hazard.phase == LINK.RECOVER and suit.alive:
		for u: BattleUnit in units:
			if not u.alive or (u != suit and u.visual_role not in ["mage","ranger"]):
				continue
			var gap := point - view*u.position
			var pass_by := (1.0-smoothstep(14.0,72.0,absf(gap.x)))*smoothstep(0.0,24.0,gap.y)
			lift = maxf(lift, clampf(86.0-gap.y,0.0,42.0)*pass_by)
	_steer(knight,Vector2(0,minf(lift,BOTTOM-point.y)),delta)
	var free := smoothstep(0.05,0.40,armory_hazard.remaining) if armory_hazard.phase == LINK.RECOVER else 1.0
	var max_step := 42.0 * free
	if armory_hazard.phase == LINK.WARN:
		max_step = 0.0
	elif armory_hazard.impact_remaining > 0.0:
		max_step = minf(max_step,9.0 * smoothstep(0.0,0.08,LINK.IMPACT_SECONDS-armory_hazard.impact_remaining))
	lanes[knight].y = minf(lanes[knight].y,max_step)

# The armorer's end of the first tether is a fixed gameplay landmark.
func _space_armorer(suit: BattleUnit, delta: float) -> void:
	var point := view * smith.position
	var spread := 0.0
	for u: BattleUnit in [suit,flank]:
		if is_instance_valid(u) and u.alive:
			var gap := point - _approach_point(u)
			spread = maxf(spread, (82.0-gap.x)*(1.0-smoothstep(16.0,88.0,absf(gap.y)))*smoothstep(2.0,34.0,gap.x))
	if is_instance_valid(smith.target):
		var reach := point.distance_to(_approach_point(smith.target))
		spread = minf(spread, maxf(13.0,150.0-reach))
	if armory_hazard.warnings == 0 or (armory_hazard.phase == LINK.WARN and armory_hazard.warnings == 1):
		spread = 0.0
	_steer(smith, Vector2(minf(spread,22.0),0),delta)

func _steer(actor: BattleUnit, desired: Vector2, delta: float) -> void:
	var shift: Vector2 = lanes.get(actor, Vector2.ZERO)
	var point := view * actor.position
	var bounded := (point + desired).clamp(Vector2(80,202), Vector2(1160,BOTTOM))
	var step := shift.lerp(bounded - point, 1.0 - exp(-14.0 * delta))
	lanes[actor] = shift.move_toward(step, MAX_SPEED * delta)

# The local sparks and rising numbers detach from their owner at the
# instant of contact. Resolve once, before an actor can cross another.
func _effect_point(node: Node2D, origin: Vector2) -> Vector2:
	if not node.has_meta("lane_start"):
		node.set_meta("lane_start", _offset_at(origin))
	return view * origin + Vector2(node.get_meta("lane_start"))

func _offset_at(origin: Vector2) -> Vector2:
	var best := 8.0 * 8.0
	var offset := Vector2.ZERO
	for u: BattleUnit in units:
		if not is_instance_valid(u):
			continue
		var dist := u.position.distance_squared_to(origin)
		if dist < best:
			best = dist
			offset = _feedback_offset(u)
	return offset

func _feedback_offset(actor: BattleUnit) -> Vector2:
	return lanes.get(actor,Vector2.ZERO)

func _project_effects() -> void:
	super._project_effects()
	if not is_instance_valid(_readability_fx):
		return
	for mark: Dictionary in _readability_fx.marks:
		if not mark.has("source") or not mark.has("target"):
			continue
		if not mark.has("stage_source"):
			mark.stage_source = mark.source
			mark.stage_target = mark.target
		if not mark.has("lane_start"):
			mark.lane_start = _offset_at(mark.stage_target)
		mark.source = view * Vector2(mark.stage_source)
		mark.target = view * Vector2(mark.stage_target) + Vector2(mark.lane_start)
