extends "res://scripts/battle/cursed_armory/stage.gd"
## Spread approach paths and plant melee steps in screen space only.
## BattleUnit owns all simulation positions, stats, targeting and clocks.

const MAX_SPEED := 180.0
const BOTTOM := 464.0
var flank: BattleUnit
var knight: BattleUnit
var lanes := {}
var _side := 0

const MELEE := ["knight","bone_thrall","bone_bailiff"]
const TIP := {"knight":Vector2(40,6), "bone_thrall":Vector2(51,-9),
	"bone_bailiff":Vector2(42,0), "qa_attack_down_close":Vector2(26,21),
	"qa_attack_down_far":Vector2(51,38)}
var steps := {}
var projected := {}
var swings := {}
var braced_at := -10.0
var _guard_point := Vector2.ZERO
var _guard_side := 1.0
var _last_step := 0.0

func _ready() -> void:
	super._ready()
	if not directional_ready:
		return
	for u: BattleUnit in units:
		if u.visual_role == "bone_thrall":
			flank = u
		if u.visual_role == "knight":
			knight = u
	_jack_occlusion.projected_offsets = projected

func _footwork_display_point(actor: BattleUnit) -> Vector2:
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
	if armory_hazard.phase == SWEEP.RECOVER and suit.alive:
		for u: BattleUnit in units:
			if not u.alive or (u != suit and u.visual_role not in ["mage","ranger"]):
				continue
			var gap := point - view*u.position
			var pass_by := (1.0-smoothstep(14.0,72.0,absf(gap.x)))*smoothstep(0.0,24.0,gap.y)
			lift = maxf(lift, clampf(86.0-gap.y,0.0,42.0)*pass_by)
	_steer(knight,Vector2(0,minf(lift,BOTTOM-point.y)),delta)
	var free := smoothstep(0.05,0.40,armory_hazard.remaining) if armory_hazard.phase == SWEEP.RECOVER else 1.0
	var max_step := 42.0 * free
	if armory_hazard.phase == SWEEP.WARN:
		max_step = 0.0
	elif armory_hazard.impact_remaining > 0.0:
		max_step = minf(max_step,9.0 * smoothstep(0.0,0.08,SWEEP.IMPACT_SECONDS-armory_hazard.impact_remaining))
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
	if armory_hazard.warnings == 0 or (armory_hazard.phase == SWEEP.WARN and armory_hazard.warnings == 1):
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

func _footwork_feedback_offset(actor: BattleUnit) -> Vector2:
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

func display_point(actor: BattleUnit) -> Vector2:
	return _footwork_display_point(actor) + Vector2(steps.get(actor,Vector2.ZERO))

func _feedback_offset(actor: BattleUnit) -> Vector2:
	return _footwork_feedback_offset(actor) + Vector2(steps.get(actor,Vector2.ZERO))

func _on_hit(actor: BattleUnit, victim: BattleUnit, loss: float) -> void:
	super._on_hit(actor,victim,loss)
	if loss <= 0.0 or not is_instance_valid(actor):
		return
	# Capture the primary contact once. Do not chase a new target in recovery.
	if actor.visual_role in MELEE and targets.get(actor) == victim and strikes.get(actor) == combat_elapsed:
		swings[actor] = {"at":combat_elapsed, "reach":_reach(actor,victim,actor.qa_attack_variant)}
	if victim == knight and victim.alive and actor.team == 1:
		var nominal := actor.damage
		if actor == armory_hazard.source and _sweep_at == combat_elapsed:
			nominal *= SWEEP.SWEEP_DAMAGE_FACTOR
		# Overkill and a cancelled sweep must never read as a guard.
		if loss < nominal - 0.001:
			braced_at = combat_elapsed
			# The lower-line Knight can counter on the very next tick.
			# Detach the glint at the shield edge without holding the pose.
			var shield := knight.art_sprite
			_guard_side = -1.0 if shield.flip_h else 1.0
			var offset := Vector2(26.0*_guard_side,-4.0)*shield.scale + Vector2(4.0*_guard_side,0)
			_guard_point = (display_point(knight)+shield.position+offset).round()

# Aim each authored contact cel at the near edge of the opposing torso.
# Shorten the step in a crowd. Oblique swings can close some depth too.
func _reach(actor: BattleUnit, victim: BattleUnit, clip: String) -> Vector2:
	var sprite := actor.art_sprite
	var side := signf(victim.position.x-actor.position.x)
	var tip: Vector2 = TIP.get(clip,TIP[actor.visual_role])
	var gap := _approach_point(victim) - _approach_point(actor)
	if gap.x * side < 0.0:
		return Vector2.ZERO
	var edge := sprite.position + tip * sprite.scale * Vector2(side,1.0)
	var forward := gap.x*side - absf(edge.x)
	var depth := gap.y + victim.art_sprite.position.y - edge.y
	var limit := 60.0 if actor == smith else 38.0
	var step := Vector2(side*clampf(forward-16.0,0.0,limit), signf(depth)*maxf(absf(depth)-22.0,0.0))
	step.y = clampf(step.y,-30.0,58.0 if actor == smith else 30.0)
	if actor == smith:
		var start := _approach_point(actor)
		var suit: BattleUnit = armory_hazard.source
		if suit.alive:
			var space := start-_approach_point(suit)
			var weight := 1.0-smoothstep(20.0,58.0,absf(space.y+step.y))
			if space.x > 0.0:
				step.x = maxf(step.x,minf(0.0,54.0*weight-space.x))
		if is_instance_valid(knight) and knight.alive and knight != victim:
			var space := start-_approach_point(knight)
			if absf(space.x)<78.0 and space.y<0.0:
				if space.x>40.0 and step.y>36.0:
					step.x = maxf(step.x,minf(28.0,90.0-space.x))
				else:
					step.y = minf(step.y,maxf(0.0,-space.y-12.0))
		# Let the watchman stay on the near side when both converge.
		# The small depth change keeps both sets of hands visible.
		if is_instance_valid(flank) and flank.alive:
			var span := start-_approach_point(flank)
			if span.x>0.0 and span.x+step.x<44.0 and absf(span.y+step.y)<24.0:
				step.y = minf(step.y,-span.y-8.0)
	if actor == flank and step.y < 0.0:
		for ally: BattleUnit in units:
			if ally.visual_role == "jack" and ally.alive and ally != victim:
				var gap_to_pet := _approach_point(actor)-_approach_point(ally)
				if gap_to_pet.y>0.0 and absf(gap_to_pet.x+step.x)<38.0:
					step.y = maxf(step.y,minf(0.0,4.0-gap_to_pet.y))
	return step.limit_length(limit)

# Predict only the load and first part of the stride. The extended cel,
# full reach and reaction require a real damage event.
func _lead(actor: BattleUnit) -> float:
	var victim := actor.target
	if not is_instance_valid(victim) or not victim.alive or not actor.combat_started:
		return INF
	var gap := actor.position.distance_to(victim.position)-actor.attack_range-victim.body_radius
	# Separation can alternate by a fraction of a pixel at the edge of reach.
	if gap > 1.6:
		if actor.attack_cooldown > 0.0 or (actor == knight and not actor.visual_moving):
			return INF
		return gap/maxf(1.0,actor.move_speed)
	return actor.attack_cooldown

func _stride(actor: BattleUnit) -> Vector2:
	if swings.has(actor):
		var swing: Dictionary = swings[actor]
		var age: float = combat_elapsed - swing.at
		if age <= 0.36:
			return Vector2(swing.reach)*(1.0-smoothstep(0.075,0.36,age))
	var lead := _lead(actor)
	if lead >= 0.145:
		return Vector2.ZERO
	var clip := "attack"
	if actor == smith:
		clip = DIRECTIONAL.choose(_approach_point(actor),_approach_point(actor.target))
	return _reach(actor,actor.target,clip)*(1.0-smoothstep(0.0,0.145,lead))*0.82

func _plant_speed(_actor: BattleUnit) -> float:
	return 620.0

func _plant_limit(free: float) -> float:
	return 38.0*free

func _layout_unit_captions() -> void:
	if combat_live and not battle_finished and directional_ready:
		var dt := maxf(0.0,combat_elapsed-_last_step)
		_last_step = combat_elapsed
		var h := armory_hazard
		for actor: BattleUnit in units:
			if actor.alive and actor.visual_role in MELEE:
				var origin := _approach_point(actor)
				var goal := _stride(actor)
				goal = (origin+goal).clamp(Vector2(80,202),Vector2(1160,BOTTOM))-origin
				var previous: Vector2 = steps.get(actor,Vector2.ZERO)
				var shift := previous.move_toward(goal,dt*_plant_speed(actor))
				# Keep the feet on every gameplay landmark, including the hit tick.
				if actor == knight and h.source.alive:
					var free := smoothstep(0.04,0.23,h.remaining) if h.phase == SWEEP.RECOVER else 0.0
					if h.impact_remaining > 0.0:
						free = 0.0
					shift = shift.limit_length(_plant_limit(free))
				elif actor == smith and (h.warnings == 0 or (h.phase == SWEEP.WARN and h.warnings == 1)):
					shift = Vector2.ZERO
				steps[actor] = shift
			projected[actor] = display_point(actor) - view*actor.position
	super._layout_unit_captions()

func _pose(actor: BattleUnit) -> void:
	super._pose(actor)
	if not combat_live or battle_finished or not actor.alive or actor.visual_role not in MELEE:
		return
	var sprite := actor.art_sprite
	var side := -1.0 if sprite.flip_h else 1.0
	var cel := -1
	var lean := Vector2.ZERO
	var age: float = combat_elapsed-strikes.get(actor,-10.0)
	if impacts.has(actor) and actor.frame_state == "hit":
		var hit: Dictionary = contacts[actor]
		var t: float = combat_elapsed-hit.at
		if actor == knight and hit.at == braced_at and t < 0.21:
			cel = 1
			lean.x = side*(4.0-7.0*smoothstep(0.0,0.08,t))*(1.0-smoothstep(0.08,0.21,t))
		else:
			var kick := smoothstep(0.0,0.055,t)*(1.0-smoothstep(0.055,0.23,t))
			lean = Vector2(hit.direction) * (14.0 if hit.strong else 9.0) * kick
			lean.y *= 0.38
	elif age < 0.34 and swings.has(actor) and swings[actor].at == strikes[actor]:
		var extra := Vector2(swings[actor].reach)-Vector2(steps.get(actor,Vector2.ZERO))
		lean = extra.limit_length(14.0)*(1.0-smoothstep(0.05,0.18,age))
		lean.y = clampf(lean.y,-6.0,6.0)
		lean.x += side*4.0*(1.0-smoothstep(0.06,0.19,age))
		cel = 3 if age < (0.055 if actor == knight else 0.085) else (4 if age < 0.17 else 5)
	elif actor.frame_state in ["walk","idle"] and actor.hit_stop_time <= 0.0:
		var lead := _lead(actor)
		if lead >= 0.26:
			return
		# Separation can turn a walking body away on every other tick.
		# Aim the revocable load at the same side as the real contact.
		actor._face_contact_target(actor.target)
		side = -1.0 if sprite.flip_h else 1.0
		cel = 1 if lead > 0.135 else 2
		lean.x = -side*6.0*smoothstep(0.01,0.12,lead)*(1.0-smoothstep(0.14,0.26,lead))
	else:
		return
	if cel >= 0:
		sprite.texture = actor._enemy_attack_texture(cel) if actor.team == 1 else actor.sprite_frames.get_frame_texture("attack",cel)
		actor._sync_rim_visual()
	sprite.offset = lean.round()/sprite.scale
	actor.rim_sprite.offset = lean.round()/actor.rim_sprite.scale

func guard_glint_active() -> bool:
	return combat_live and not battle_finished and is_instance_valid(knight) and knight.alive \
			and combat_elapsed-braced_at < 0.16

func _draw_contact() -> void:
	super._draw_contact()
	if not guard_glint_active():
		return
	var progress := (combat_elapsed-braced_at)/0.16
	var fade := 1.0-progress
	for angle in [-1.2,-0.46,0.64]:
		var ray := Vector2(_guard_side*cos(angle),sin(angle))
		var tail := _guard_point + ray*(2.0+progress*19.0)
		var head := _guard_point + ray*(18.0+progress*12.0)
		_chip(tail,head,2.8*fade,Color(0.80,0.93,0.96,fade))
	if progress < 0.36:
		_ink.draw_rect(Rect2(_guard_point-Vector2(2,2),Vector2(5,5)),Color("e0f5ff"))
