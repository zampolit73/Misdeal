extends "res://scripts/dev/armory_footwork.gd"
## F6 only. Follow a confirmed melee swing through the projected space.
## The unit owns range, facing, HP, animation clocks and the next target.
const MELEE := ["knight","bone_thrall","bone_bailiff"]
const TIP := {"knight":Vector2(40,6), "bone_thrall":Vector2(51,-9),
	"bone_bailiff":Vector2(42,0), "qa_attack_down_close":Vector2(26,21),
	"qa_attack_down_far":Vector2(51,38)}
var steps := {}
var projected := {}
var swings := {}
var guarded := 0
var braced_at := -10.0
var _guard_point := Vector2.ZERO
var _guard_side := 1.0
var _last_step := 0.0

func _ready() -> void:
	super._ready()
	if not directional_ready:
		return
	deal_label.text = "F · БЛИЖНИЙ БОЙ"
	HUD.fit_battle_progress(deal_label)
	_jack_occlusion.projected_offsets = projected

func display_point(actor: BattleUnit) -> Vector2:
	return super.display_point(actor) + Vector2(steps.get(actor,Vector2.ZERO))

func _feedback_offset(actor: BattleUnit) -> Vector2:
	return super._feedback_offset(actor) + Vector2(steps.get(actor,Vector2.ZERO))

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
			nominal *= LINK.SWEEP_DAMAGE_FACTOR
		# Overkill and a cancelled sweep must never read as a guard.
		if loss < nominal - 0.001:
			braced_at = combat_elapsed
			guarded += 1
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
					var free := smoothstep(0.04,0.23,h.remaining) if h.phase == LINK.RECOVER else 0.0
					if h.impact_remaining > 0.0:
						free = 0.0
					shift = shift.limit_length(_plant_limit(free))
				elif actor == smith and (h.warnings == 0 or (h.phase == LINK.WARN and h.warnings == 1)):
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
