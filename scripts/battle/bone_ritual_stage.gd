extends Node2D
## Shared encounter stage. Work in draw space after movement. Never write actor
## transforms, clocks, orders, targeting, damage, support or random state.
const FX := preload("res://scripts/battle/combat_readability_preview.gd")
const FLOOR := Vector2(0, BattleUnit.FLOOR_CONTACT_Y)
const CENTER := Vector2(640, 363)
const FOOTPRINT := Vector2(72, 99)
const ROUTES := [Vector2(-8,-36),Vector2(-5,38),Vector2(21,-3)]
# Keep the outer two thralls clear of the inner pair on their final approach.
const SWARM_ROUTES := [Vector2(-16,-24),Vector2(14,-69),Vector2(14,69),Vector2(-16,24)]
# The rear thrall approaches a little deeper, clear of the guard's shield.
const WAGER_ROUTES := [Vector2(-4,-60),Vector2(-4,60)]
const ROAD_ROUTES := {
	"lantern_bearer": Vector2(-18, -56),
	"road_sentinel": Vector2(-10, 58),
	"oil_acolyte": Vector2(24, 4),
}
var battle: Control
var view := Transform2D.IDENTITY
var lanes := {}
var offsets := {}
var routes := {}
var attacks := {}
var steps := {}
var clearance := {}
var passing := {}
var last_front := {}
var drawn_front := {}
var ranger_step := 0.0
var leading_thrall: BattleUnit
var circling_knight := false
var done := false
var pulses: Array[Dictionary] = []
var bounds := {}
var last_time := 0.0
var caster: BattleUnit

var impact_enabled := false
var responses := {}
var impact_shifts := {}

func mount(host: Control, with_impacts := false, ranged_poses := false, knight_poses := false) -> void:
	impact_enabled = with_impacts
	battle = host
	name = "RitualStage"
	z_index = 2030
	var approach := ROUTES
	match battle.encounter.encounter_id:
		"bone_swarm": approach = SWARM_ROUTES
		"death_wager": approach = WAGER_ROUTES
	for actor: BattleUnit in battle.units:
		if actor.visual_role == "bone_thrall":
			routes[actor] = approach[routes.size() % approach.size()]
		elif battle.encounter.encounter_id == "black_lantern_road" and ROAD_ROUTES.has(actor.visual_role):
			routes[actor] = ROAD_ROUTES[actor.visual_role]
		elif actor.visual_role == "mage":
			caster = actor
		if knight_poses and actor.team == 0 and actor.visual_role == "knight":
			actor.ritual_knight_poses = actor.ANIMATION_LIBRARY.is_live_c3_hero_frames(actor.visual_role, actor.sprite_frames)
		if ranged_poses and actor.team == 0 and actor.visual_role in ["mage", "ranger"]:
			actor.ritual_ranged_poses = actor.ANIMATION_LIBRARY.is_live_c3_hero_frames(actor.visual_role, actor.sprite_frames)
		actor.diagnostic_attack.connect(_strike)
		actor.diagnostic_damage.connect(_contact)
		actor.diagnostic_heal.connect(_mend)
	battle._jack_occlusion.projected_offsets = offsets
	battle.units_layer.add_child(self)
	RenderingServer.frame_pre_draw.connect(_submit)

func _exit_tree() -> void:
	if RenderingServer.frame_pre_draw.is_connected(_submit):
		RenderingServer.frame_pre_draw.disconnect(_submit)

func display_point(actor: BattleUnit) -> Vector2:
	return view * actor.position + Vector2(offsets.get(actor, Vector2.ZERO))

func _delta_at(actor: BattleUnit) -> Vector2:
	return display_point(actor) - actor.position

func _strike(actor: BattleUnit, target: BattleUnit) -> void:
	attacks[actor] = {"at":battle.combat_elapsed,"target":target}
	# Match the facing locked by BattleUnit for the whole attack.
	# Crossing the victim later must not start a new approach on recovery.
	if actor.visual_role == "bone_thrall" and target.visual_role == "knight" and target.position.x > actor.position.x + 0.5:
		attacks[actor].faces_right = true
	if actor.ritual_knight_poses:
		pulses.append({"kind":"swing","at":battle.combat_elapsed,"actor":actor,"victim":target})

func _contact(actor: BattleUnit, target: BattleUnit, amount: float) -> void:
	if amount <= 0.0 or not attacks.has(actor):
		return
	var direct: bool = attacks[actor].target == target
	if direct and actor.visual_role == "bone_thrall" and target.visual_role == "ranger" \
			and target.hp <= amount and battle.encounter.encounter_id == "death_wager":
		if target.alive:
			attacks[actor].pressed_ranger = true
		elif actor == leading_thrall:
			attacks[actor].pressed_ranger = true
			attacks[actor].finisher = true
	if direct and actor.visual_role == "bone_archer" and target.visual_role == "ranger" \
			and not target.alive and battle.encounter.encounter_id == "death_wager":
		attacks[actor].fell_ranger = true
	if impact_enabled and actor.team == 0 and target.team == 1:
		_react(actor, target, amount, direct)
		if actor != caster: return
	if actor == caster or (direct and actor.attack_range < 100.0):
		pulses.append({"kind":"spell" if actor == caster else "melee","at":battle.combat_elapsed,
			"actor":actor,"victim":target,"primary":direct})

func _mend(actor: BattleUnit, recipient: BattleUnit, amount: float) -> void:
	if amount > 0.0:
		pulses.append({"kind":"heal","at":battle.combat_elapsed,"actor":actor,"victim":recipient})

func _submit() -> void:
	if last_time <= 0.0:
		return
	for actor: BattleUnit in battle.units:
		if not is_instance_valid(actor) or not actor.is_inside_tree():
			continue
		var pose := actor.transform
		pose.origin = display_point(actor)
		RenderingServer.canvas_item_set_transform(actor.get_canvas_item(),pose)
		var depth := int(pose.origin.y) if actor.alive or actor.modulate.a > 0.74 else 1
		RenderingServer.canvas_item_set_z_index(actor.get_canvas_item(),depth)
	for child in get_parent().get_children():
		if child is Line2D and child.has_meta("ritual_shift"):
			var draw: Transform2D = child.transform
			draw.origin += Vector2(child.get_meta("ritual_shift"))
			RenderingServer.canvas_item_set_transform(child.get_canvas_item(),draw)

func _advance(living: Array[BattleUnit], dt: float) -> void:
	var open := smoothstep(0.0, 1.45, last_time)
	view = Transform2D(Vector2(1.0+0.04*open,0), Vector2(0.34*open,1.0+0.44*open), Vector2.ZERO)
	view.origin = CENTER - view * CENTER
	var goals := {}
	for actor in living:
		var base := view * actor.position
		var bias := Vector2.ZERO
		if routes.has(actor):
			# Keep each approach recognizable even if all thralls pursue the
			# same hero. Release part of the curve inside melee range.
			var gap := actor.position.distance_to(actor.target.position) if is_instance_valid(actor.target) else 160.0
			bias = Vector2(routes[actor]) * (0.54 + 0.46*smoothstep(65,190,gap))
		elif actor.visual_role == "crypt_guard":
			bias = Vector2(9,8)
		elif actor.visual_role == "grave_bellkeeper":
			bias = Vector2(14,-18)
		# Retain a little of the previous side when a pair crosses.
		goals[actor] = base + bias*open + Vector2(lanes.get(actor,Vector2.ZERO))*0.24
	for pass_index in 5:
		for i in living.size():
			for j in range(i+1,living.size()):
				_space_pair(living[i],living[j],goals)
	for actor in living:
		if actor.visual_role == "jack":
			offsets[actor] = Vector2.ZERO
			continue
		var base := view * actor.position
		var wanted: Vector2 = goals[actor]
		wanted.y = clampf(wanted.y,249,478)
		wanted.x = clampf(wanted.x,82,1198)
		var shift: Vector2 = lanes.get(actor,Vector2.ZERO)
		var destination := (wanted-base).limit_length(98.0)*open
		shift = shift.move_toward(shift.lerp(destination,1.0-exp(-14.0*dt)),230.0*dt)
		lanes[actor] = shift
		offsets[actor] = shift
	# Ease into the reach of the painted poses. Work on a snapshot so
	# simultaneous attacks never depend on which actor was drawn first.
	var shifts := {}
	var contacts := {}
	for actor in living:
		if actor.attack_range >= 100.0: continue
		var old: Vector2 = steps.get(actor, Vector2.ZERO)
		var goal := Vector2.ZERO
		var victim := actor.target
		var age: float = last_time-attacks[actor].at if attacks.has(actor) else INF
		var committed := age < 0.24
		if committed: victim = attacks[actor].target
		if is_instance_valid(victim):
			var distance := actor.position.distance_to(victim.position)
			var reach := actor.attack_range+victim.body_radius
			var closing := 1.0-smoothstep(reach,reach+38.0,distance)
			var prepare := closing*(1.0-smoothstep(0.05,0.29,actor.attack_cooldown))
			var weight := 1.0-smoothstep(0.065,0.24,age) if committed else prepare
			if weight > 0.0 and victim.alive:
				contacts[actor] = {"target": victim, "weight": weight}
			var gap := display_point(victim)-display_point(actor)
			var length := gap.length()
			var limit := 63.0 if actor.visual_role == "crypt_guard" else 57.0
			goal = gap.normalized()*clampf(length-limit,0,86.0)*weight
			# Approach a crowded vertical contact on the outside shoulder.
			if routes.has(actor) and absf(gap.y) > 65.0:
				var side := -signf(gap.x) if absf(gap.x) > 6.0 else signf(actor.position.x-victim.position.x)
				var flank := smoothstep(65,99,absf(gap.y))*(1.0-smoothstep(15,55,absf(gap.x)))
				goal.x = lerpf(goal.x, gap.x+side*50,flank*weight)
			if actor.visual_role == "jack":
				# Keep the short bite planted unless the projected gap needs a step.
				goal = goal.limit_length(26.0) * smoothstep(72.0, 100.0, length)
		var speed := 350.0 if committed else 230.0
		if actor.visual_role == "jack":
			speed = 170.0
		var step := old.move_toward(goal,dt*speed)
		steps[actor] = step
		shifts[actor] = step
	for actor: BattleUnit in shifts:
		offsets[actor] += shifts[actor]

	# Two actors can commit together. Reserve space for both silhouettes
	# after the steps so they cannot step through one another.
	for actor in living:
		goals[actor] = display_point(actor)
	# Balance reach against spacing. A neighbour pushing two actors apart
	# must not displace a planted attacker by the entire excess.
	for iteration in 5:
		for actor: BattleUnit in contacts:
			var target: BattleUnit = contacts[actor].target
			var weight: float = contacts[actor].weight
			if not goals.has(target): continue
			var delta: Vector2 = goals[target] - goals[actor]
			var pull := (delta - delta.limit_length(85.0)) * weight
			goals[actor] += pull * 0.35
			goals[target] -= pull * 0.65
		for i in living.size():
			for j in range(i+1,living.size()):
				_space_pair(living[i],living[j],goals,Vector2(63,90))
	for actor in living:
		if actor.visual_role == "jack": continue
		var gap: Vector2 = goals[actor] - display_point(actor)
		var previous: Vector2 = clearance.get(actor,Vector2.ZERO)
		# Preserve the planted foot when resolving a simultaneous step.
		var planted := clampf(Vector2(steps.get(actor,Vector2.ZERO)).length()/60.0,0.0,1.0)
		var correction := previous.move_toward(gap*open*(1.0-0.22*planted),dt*410.0)
		clearance[actor] = correction
		offsets[actor] += correction

	# Two allies can cross between their desired poses while the feet ease
	# into place. Keep a small clearance in the actual draw positions.
	var front: Array[BattleUnit] = []
	var melee: Array[BattleUnit] = []
	var wager: bool = battle.encounter.encounter_id == "death_wager"
	for actor in living:
		if wager and actor.team == 0 and actor.visual_role in ["jack", "knight"]:
			melee.append(actor)
		if routes.has(actor) or actor.visual_role == "crypt_guard":
			goals[actor] = display_point(actor)
			front.append(actor)
	for i in front.size():
		for j in range(i+1,front.size()):
			var both := routes.has(front[i]) and routes.has(front[j])
			var shape := Vector2(50, 68) if both else Vector2(46, 69)
			if impact_enabled and wager:
				# Allow for two crossing lunges and the taller shield silhouette.
				shape = Vector2(78, 100) if both else Vector2(80, 112)
			elif impact_enabled:
				shape = Vector2(60, 76) if both else Vector2(62, 94)
			_space_pair(front[i], front[j], goals, shape)
	for actor in front:
		if impact_enabled and routes.has(actor):
			# A hero can switch lanes during a coordinated attack. Reserve
			# torso space on the raider's side without moving the hero.
			for hero in living:
				if hero.team != 0: continue
				var shape := Vector2(47, 68)
				var diff: Vector2 = (goals[actor] - display_point(hero)) / shape
				if diff.length_squared() < 1.0:
					goals[actor] += (diff.normalized() - diff) * shape
		if actor.visual_role == "crypt_guard":
			var previous_foot: Vector2 = last_front.get(actor, display_point(actor))
			for ally in melee:
				goals[actor] = _guard_clearance(goals[actor], display_point(ally), previous_foot, ally.visual_role == "jack")
		if impact_enabled and contacts.has(actor) and contacts[actor].weight > 0.8:
			var end := display_point(contacts[actor].target)
			var gap: Vector2 = goals[actor] - end
			goals[actor] = end + gap.limit_length(98.0)
		var previous: Vector2 = passing.get(actor, Vector2.ZERO)
		var shift: Vector2 = goals[actor] - display_point(actor)
		passing[actor] = previous.move_toward(shift, dt * (630.0 if impact_enabled else 450.0))
		var foot := display_point(actor)
		var from: Vector2 = last_front.get(actor, foot)
		var next := from.move_toward(foot + Vector2(passing[actor]), dt * 840.0)
		if next != foot:
			offsets[actor] += next - foot
		last_front[actor] = next

# The guard's shield hides a low companion before their feet meet. Use the
# previous drawn side through a crossing, then let reach and easing limit the step.
func _guard_clearance(goal: Vector2, anchor: Vector2, previous: Vector2, pet: bool) -> Vector2:
	var gap := goal - anchor
	var room := 57.0 * (1.0 - smoothstep(42.0, 70.0, absf(gap.y)))
	if pet:
		room = 78.0 * smoothstep(-30.0, 0.0, gap.y) * (1.0 - smoothstep(36.0, 90.0, gap.y))
	if absf(gap.x) >= room:
		return goal
	var side := 1.0 if previous.x >= anchor.x else -1.0
	# Let the guard cross behind a moving pet once its goal clears the center.
	if pet and absf(gap.x) > 6.0:
		side = signf(gap.x)
	goal.x = anchor.x + side * room
	return goal

func _space_pair(a: BattleUnit, b: BattleUnit, goals: Dictionary, shape := FOOTPRINT) -> void:
	var diff: Vector2 = (goals[b]-goals[a])/shape
	var size := diff.length()
	if size >= 1.0:
		return
	var axis := diff/size if size > 0.001 else Vector2.RIGHT
	var push := axis*(1.0-size)*shape
	# Jack retains the projected ground anchor used by the pet contour.
	var weight := 0.5
	if a.visual_role == "jack": weight = 0.0
	elif b.visual_role == "jack": weight = 1.0
	elif a.team != b.team: weight = 0.39 if a.team == 0 else 0.61
	goals[a] -= push*weight
	goals[b] += push*(1.0-weight)

func layout() -> bool:
	if not battle.combat_live or battle.battle_finished:
		if last_time > 0 and battle.battle_finished and not done:
			done = true
			pulses.clear()
			responses.clear()
			queue_redraw()
		return false
	var dt: float = battle.combat_elapsed-last_time
	var living: Array[BattleUnit] = []
	for actor: BattleUnit in battle.units:
		if is_instance_valid(actor) and actor.alive:
			living.append(actor)
	if dt > 0.0:
		last_time = battle.combat_elapsed
		# Keep reaction offsets out of spacing calculations, including an
		# attacker finishing a step toward a target that has just fallen.
		for unit: BattleUnit in impact_shifts:
			offsets[unit] -= impact_shifts[unit]
		_advance(living,dt)
		if not responses.is_empty() or not impact_shifts.is_empty():
			_apply_reactions(living)
		if impact_enabled and battle.encounter.encounter_id == "death_wager":
			_guide_front(living, dt)
		if battle.black_lantern_light_controller != null:
			var light: BlackLanternLightController = battle.black_lantern_light_controller
			var weight := _light_constraint(light.elapsed)
			if weight > 0.0:
				_keep_lantern_contacts(living, light.get_pool_centers(), weight)
		while not pulses.is_empty() and last_time-pulses[0].at > 0.46:
			pulses.pop_front()
		queue_redraw()
	_follow_effects()
	_labels(living)
	if battle.jack_occlusion_enabled or battle.jack_occlusion_probe:
		battle._jack_occlusion.update(battle.units,get_parent(),battle.jack_occlusion_enabled,view)
	return true

# Resolve crowding at the shield after recoil. Keep ranged approaches
# clear of this extra push so the guard can still reach a lone caster.
func _guide_front(living: Array[BattleUnit], dt: float) -> void:
	var front: Array[BattleUnit] = []
	var goals := {}
	var guard: BattleUnit
	var jack: BattleUnit
	var ranger: BattleUnit
	var knight: BattleUnit
	for actor in living:
		goals[actor] = display_point(actor)
		if actor.visual_role == "knight":
			knight = actor
		if actor.visual_role == "ranger":
			ranger = actor
		if actor.visual_role == "jack":
			jack = actor
		if actor.visual_role == "crypt_guard":
			guard = actor
		if actor == guard or routes.has(actor):
			front.append(actor)
	if guard != null and is_instance_valid(guard.target) and guard.target.attack_range < 100.0:
		for actor in front:
			if actor != guard:
				_space_pair(guard, actor, goals, Vector2(76, 94))
	_relay_steps(front, knight, goals)
	_archer_handoff(front, knight, ranger, goals)
	# Ease into the initial formation before allowing full closing speed.
	var speed := lerpf(420.0, 840.0, smoothstep(0.0, 0.24, last_time))
	for actor in front:
		var foot := display_point(actor)
		var previous: Vector2 = drawn_front.get(actor, actor.position)
		var goal: Vector2 = goals[actor]
		if routes.has(actor):
			goal = previous.move_toward(goal, dt * speed)
			for hero in living:
				if hero.team != 0 or hero.attack_range >= 100.0: continue
				var shape := Vector2(53, 70)
				var delta: Vector2 = (goal - goals[hero]) / shape
				if delta.length_squared() < 1.0:
					goal += (delta.normalized() - delta) * shape
			if jack != null and attacks.has(jack) and attacks[jack].target == actor \
					and last_time - attacks[jack].at < 0.04:
				var reach: Vector2 = goal - goals[jack]
				goal = goals[jack] + reach.limit_length(108.0)
		var next := previous.move_toward(goal, dt * speed)
		drawn_front[actor] = next
		offsets[actor] += next - foot

	if ranger != null:
		_yield_to_front(ranger, front, dt)

# A Knight chasing an archer can walk between two waiting Thralls.
# The lower attacker circles below him. Leave room outside while
# the upper one passes, then approach at different heights.
func _split_pursuit(upper: BattleUnit, lower: BattleUnit, knight: BattleUnit, goals: Dictionary, continuing: bool) -> void:
	if upper.target != knight or lower.target != knight: return
	_close_pursuit(upper, lower, knight, goals)
	if not is_instance_valid(knight.target) or knight.target.visual_role != "bone_archer": return
	var low := lower.position - knight.position
	var high := upper.position - knight.position
	var anchor: Vector2 = goals[knight]
	_upper_reach(upper, lower, knight, goals, high, low)
	if anchor.x < 222.0 or anchor.y > 365.0 or low.y < 6.0 or high.y < 0.0: return
	if high.length() > upper.attack_range + knight.body_radius or low.length() > lower.attack_range + knight.body_radius + 6.0: return
	# Only start if the walking Knight can cross before the next swing.
	# Once moving, keep the route through hit stop and use the actual facing.
	var struck: bool = attacks.has(lower) and attacks[lower].target == knight
	if not continuing:
		_step_inside(upper, lower, knight, goals, high, low)
		# Start deep inside reach. A passing target at the edge may slip away.
		if low.length() > lower.attack_range: return
		if struck or lower.frame_state != "idle" or knight.frame_state != "walk": return
		if low.x > 16.0 or low.x < -18.0 or low.y < 38.0 or high.x < 15.0: return
		if lower.attack_cooldown < 0.12 or lower.attack_cooldown > 0.31: return
		if low.x - 0.5 > knight.move_speed * lower.attack_cooldown * 0.83: return
	if struck and not attacks[lower].has("faces_right"): return
	circling_knight = true
	var weight := 1.0 if struck else 1.0 - smoothstep(0.025, 0.31, lower.attack_cooldown)
	var enter := 1.0 - smoothstep(-2.0, 16.0, low.x)
	var turn := 1.0 - smoothstep(-15.0, 15.0, high.x)
	var release := smoothstep(6.0, 24.0, low.y)
	var outside := (1.0 - smoothstep(-4.0, 14.0, high.x)) * smoothstep(-16.0, -6.0, high.x)
	var foot := anchor + Vector2(-59, 16).lerp(Vector2(-55, 30), turn) + Vector2(-60, 45) * outside
	goals[lower] = Vector2(goals[lower]).lerp(foot, enter * release * weight)
	if turn > 0.0:
		var arc := Vector2.from_angle(lerpf(0.24, PI + 0.61, turn)) * Vector2(66, 74)
		var flank := anchor + arc
		goals[upper] = Vector2(goals[upper]).lerp(flank, smoothstep(0.0, 0.25, turn) * release)

		# Keep the swing above the Knight's feet until the Thrall passes him.
		var spread: Vector2 = goals[upper] - anchor
		if spread.y > 44.0 and high.x > 0.5:
			var hold := _pursuit_reach(upper, knight, false) * smoothstep(0.0, 8.0, high.x)
			goals[upper].y -= (spread.y - 44.0) * hold

# When both Thralls trail the Knight, separating their lanes can leave
# the upper hand just short. Ease in along the swing without turning.
func _upper_reach(upper: BattleUnit, lower: BattleUnit, knight: BattleUnit, goals: Dictionary, high: Vector2, low: Vector2) -> void:
	if high.x > -32.0 or high.y > -16.0 or low.x > -42.0 or low.y <= high.y: return
	if responses.has(upper) or high.length() > upper.attack_range + knight.body_radius + 6.0: return
	if not attacks.has(upper) or attacks[upper].target != knight: return
	# A walking Knight can still turn away during the partner's swing.
	var weight := _pursuit_reach(upper, knight, true, 0.18)
	if weight <= 0.0: return
	var foot: Vector2 = goals[upper]
	var gap: Vector2 = goals[knight] - foot
	if gap.x <= 0.0 or gap.y <= 0.0: return
	var step := 12.0 * smoothstep(70.0, 85.0, gap.length())
	var contact := foot + gap.normalized() * step
	var room := contact.distance_to(goals[lower])
	goals[upper] = foot.lerp(contact, weight * smoothstep(54.0, 68.0, room))

# If the Knight stays on this side of the pair, reach from the near
# shoulder. Once he has passed, use the space behind him instead.
func _step_inside(upper: BattleUnit, lower: BattleUnit, knight: BattleUnit, goals: Dictionary, high: Vector2, low: Vector2) -> void:
	# Let a hit reaction finish before adding a second approach.
	if responses.has(lower): return
	var anchor: Vector2 = goals[knight]
	var gap: Vector2 = goals[lower] - anchor
	if gap.y < 40.0 or low.y < 28.0 or low.length() > lower.attack_range + knight.body_radius: return
	# A moving pair in the same lane may dip in and out of range.
	# Wait for the lower actor to plant its feet before leaning in.
	if lower.frame_state not in ["idle", "attack"] or high.x - low.x < 26.0: return
	var behind := low.x < -32.0 and high.x < 4.0 and gap.x < 0.0
	if not behind and (low.x < -10.0 or high.x < 21.0 or gap.x < 0.0): return
	var contact := Vector2(-55, 30) if behind else Vector2(49, 37)
	var weight := _pursuit_reach(lower, knight, behind)
	if weight <= 0.0: return
	var space := (anchor + contact).distance_to(goals[upper])
	goals[lower] = anchor + gap.lerp(contact, weight * smoothstep(44.0, 62.0, space))

# Once both pursuers trail the same Knight, separation can push the
# lower Thrall's swing below his feet. Close only through the open lane.
func _close_pursuit(upper: BattleUnit, lower: BattleUnit, knight: BattleUnit, goals: Dictionary) -> void:
	var low := lower.position - knight.position
	var high := upper.position - knight.position
	if low.x > -48.0 or high.x > -48.0 or high.y > -12.0 or absf(low.y) > 26.0: return
	if low.length() > lower.attack_range + knight.body_radius + 6.0: return
	var anchor: Vector2 = goals[knight]
	var gap: Vector2 = goals[lower] - anchor
	if gap.x >= 0.0 or gap.y <= 33.0: return
	var weight := _pursuit_reach(lower, knight, true)
	if weight <= 0.0: return
	var contact := Vector2(clampf(gap.x, -55.0, -47.0), 33.0)
	goals[lower] = anchor + gap.lerp(contact, weight)


func _pursuit_reach(actor: BattleUnit, knight: BattleUnit, facing_right: bool, lead: float = 0.23) -> float:
	if attacks.has(actor) and attacks[actor].target == knight:
		var note: Dictionary = attacks[actor]
		var age: float = last_time - note.at
		if age < 0.24:
			if note.has("faces_right") != facing_right: return 0.0
			return 1.0 - smoothstep(0.065, 0.24, age)
	if actor.frame_state not in ["walk", "idle"]: return 0.0
	return 1.0 - smoothstep(0.04, lead, actor.attack_cooldown)

# Near vertical approaches can project a right-facing Thrall to the
# right of its victim. Let it pass below the Knight before the turn.
func _archer_handoff(front: Array[BattleUnit], knight: BattleUnit, ranger: BattleUnit, goals: Dictionary) -> void:
	if knight == null or leading_thrall != null: return
	var upper: BattleUnit
	for actor in front:
		if routes.has(actor) and Vector2(routes[actor]).y < 0.0:
			upper = actor
	if upper == null: return
	var gap := knight.position - upper.position
	if gap.x < -6.0 or gap.x > 35.0 or gap.y > -28.0: return
	if gap.length() > upper.attack_range + knight.body_radius: return
	var anchor: Vector2 = goals[knight]
	if anchor.x < 148.0 or anchor.y < 250.0: return
	if ranger != null:
		if upper.target != ranger or upper.attack_cooldown > 0.13 or upper.frame_state not in ["idle", "walk"]: return
		var spread: Vector2 = goals[ranger] - anchor
		if spread.y < 142.0 or absf(spread.x) > 50.0: return
		if ranger.hp > upper.damage or not _archer_due(ranger, upper, goals, true): return
		goals[upper] = anchor + Vector2(-53, 45)
		return

	# A lethal shot opens the route, but the actual strike determines
	# its side and the start of recovery. Leave other targets alone.
	for archer: BattleUnit in goals:
		if not attacks.has(archer) or not attacks[archer].has("fell_ranger"): continue
		var shot: Dictionary = attacks[archer]
		var age: float = last_time - shot.at
		if age > 0.52 or not is_instance_valid(shot.target): continue
		if upper.target != knight and upper.target != shot.target: continue
		var weight := 1.0 - smoothstep(0.24, 0.52, age)
		if attacks.has(upper) and attacks[upper].target == knight and attacks[upper].at >= shot.at:
			if not attacks[upper].has("faces_right"): return
			weight *= 1.0 - smoothstep(0.08, 0.35, last_time - attacks[upper].at)
		elif age > 0.22 or upper.attack_cooldown > 0.15 or upper.frame_state not in ["idle", "walk"]:
			return
		goals[upper] = Vector2(goals[upper]).lerp(anchor + Vector2(-58, 7), weight)
		return

# Two Thralls can finish their swings on opposite sides of the same
# Ranger. As the first recovers, leave the second a route between the
# Ranger and a nearby Knight. Only the last hit owns the contact pose.
func _relay_steps(front: Array[BattleUnit], knight: BattleUnit, goals: Dictionary) -> void:
	var continuing := circling_knight
	circling_knight = false
	leading_thrall = null
	if knight == null: return
	var upper: BattleUnit
	var lower: BattleUnit
	var first: BattleUnit
	var second: BattleUnit
	for actor in front:
		if not routes.has(actor): continue
		if Vector2(routes[actor]).y < 0.0:
			upper = actor
		else:
			lower = actor
		if attacks.has(actor) and attacks[actor].has("pressed_ranger") and last_time - attacks[actor].at < 0.42:
			first = actor
		else:
			second = actor
	if first == null:
		if upper != null and lower != null:
			_prepare_pair(upper, lower, knight, goals)
			_split_pursuit(upper, lower, knight, goals, continuing)
		return
	if second == null: return
	var age: float = last_time - attacks[first].at
	var rear: BattleUnit = attacks[first].target
	if not is_instance_valid(rear): return
	var finishing: bool = attacks[first].has("finisher")
	# When the lower Thrall is nearly ready, let it start closing
	# while its partner still holds the contact pose.
	var urgent: bool = second == lower and second.attack_cooldown <= 0.10 and second.frame_state == "idle"
	if age < 0.045 and not finishing:
		if not urgent or not _archer_due(rear, second, goals): return
	if second.position.distance_to(knight.position) > second.attack_range + knight.body_radius: return
	var anchor: Vector2 = goals[knight]
	var contact_age: float = INF
	if second.target != rear and (rear.alive or second.target != knight): return
	if attacks.has(second) and attacks[second].target == knight and attacks[second].at >= attacks[first].at:
		contact_age = last_time - attacks[second].at
	if contact_age >= 0.24 and second.attack_cooldown > 0.18: return
	var ranger_foot := display_point(rear)
	if ranger_foot.y - anchor.y < 76.0 or absf(ranger_foot.x - anchor.x) > 64.0: return
	# Only use the open right shoulder. Preserve a crossing or back-facing approach.
	if second.position.x <= knight.position.x + 0.5 or anchor.x > 1110.0: return
	if ranger_foot.x > 1153.0: return
	var near := anchor + Vector2(60.0, -5.0)
	if rear.alive:
		near = ranger_foot + Vector2(45.0, -68.0)
	var weight := 1.0 - smoothstep(0.265, 0.42, age)
	if contact_age < 0.24:
		weight *= 1.0 - smoothstep(0.07, 0.24, contact_age)
	if finishing:
		_clear_inside_lane(front, first, goals, ranger_foot, anchor, age, weight)
		if contact_age < 0.24:
			near += Vector2(-40, 65) * smoothstep(0.075, 0.17, contact_age)
	elif first == upper and age >= 0.045:
		var outside := Vector2(anchor.x + 88.0, maxf(249.0, anchor.y - 54.0))
		goals[first] = Vector2(goals[first]).lerp(outside, weight)
	goals[second] = Vector2(goals[second]).lerp(near, weight)

# Stay with the Ranger unless a shot is due by the second swing.
# This is a drawing cue only. The real hit still decides the handoff.
func _archer_due(rear: BattleUnit, second: BattleUnit, goals: Dictionary, include_hit_stop := false) -> bool:
	for actor: BattleUnit in goals:
		if actor.visual_role != "bone_archer" or actor.target != rear: continue
		# The two cooldowns can be equal with only the archer frozen.
		# Avoid a one-frame detour if the Thrall will strike first.
		var shot := actor.attack_cooldown + (actor.hit_stop_time if include_hit_stop else 0.0)
		var swing := second.attack_cooldown + (second.hit_stop_time if include_hit_stop else 0.0)
		if shot > swing + 0.0001: continue
		var distance := actor.position.distance_to(rear.position)
		if distance >= actor.minimum_range + rear.body_radius and distance <= actor.attack_range + rear.body_radius:
			return true
	return false

# If both swings are due together, let the upper Thrall take the low
# approach. Leave its partner between the two heroes until one falls.
func _prepare_pair(upper: BattleUnit, lower: BattleUnit, knight: BattleUnit, goals: Dictionary) -> void:
	var rear := upper.target
	if not is_instance_valid(rear) or rear != lower.target or not rear.alive or rear.visual_role != "ranger": return
	if lower.frame_state != "idle" or upper.frame_state not in ["idle", "walk"]: return
	if rear.hp > upper.damage + lower.damage or lower.attack_cooldown > 0.11: return
	var stagger := lower.attack_cooldown - upper.attack_cooldown
	if stagger < 0.0 or stagger > 0.05: return
	if upper.position.distance_to(rear.position) > upper.attack_range + rear.body_radius + 8.0: return
	if lower.position.distance_to(rear.position) > lower.attack_range + rear.body_radius: return
	if lower.position.distance_to(knight.position) > lower.attack_range + knight.body_radius: return
	if lower.position.x <= knight.position.x + 0.5: return
	if rear.hp > upper.damage and not _archer_due(rear, lower, goals): return
	var foot := display_point(rear)
	var anchor: Vector2 = goals[knight]
	if foot.y - anchor.y < 80.0 or foot.y - anchor.y > 152.0: return
	if absf(foot.x - anchor.x) > 64.0 or anchor.x > 1080.0: return
	leading_thrall = upper
	goals[upper] = foot + Vector2(23, -14)
	goals[lower] = foot + Vector2(64, -76)

# The finisher must go around the back of the next attacker. Sending
# them both straight home would put the two bodies on the same foot.
func _clear_inside_lane(front: Array[BattleUnit], first: BattleUnit, goals: Dictionary,
		foot: Vector2, anchor: Vector2, age: float, weight: float) -> void:
	var start := foot + Vector2(25, -14)
	var end := Vector2(anchor.x + 90.0, maxf(249.0, anchor.y - 35.0))
	var progress := smoothstep(0.04, 0.215, age)
	var arc := start.bezier_interpolate(start + Vector2(92, 0), end + Vector2(22, 86), end, progress)
	goals[first] = Vector2(goals[first]).lerp(arc, weight)
	for mate in front:
		if mate.visual_role != "crypt_guard": continue
		if mate.attack_cooldown < 0.25 or (attacks.has(mate) and last_time - attacks[mate].at < 0.18): continue
		var gap: Vector2 = goals[mate] - anchor
		if gap.x > 0.0 and gap.x < 180.0 and absf(gap.y) < 125.0:
			goals[mate].x += clampf(1198.0 - goals[mate].x, 0.0, 37.0) * smoothstep(0.0, 0.11, age) * weight

# At the back of the party the Ranger can yield one short step before
# the shield or a passing thrall covers the bow. Release more slowly.
func _yield_to_front(ranger: BattleUnit, front: Array[BattleUnit], dt: float) -> void:
	var foot := display_point(ranger)
	var wanted := 0.0
	for actor in front:
		var gap := display_point(actor) - foot
		var width := 54.0 if actor.visual_role == "crypt_guard" else 44.0
		var near := smoothstep(-10.0, 0.0, gap.y) * (1.0 - smoothstep(32.0, 94.0, gap.y))
		var room := clampf(width - gap.x, 0.0, 28.0) * smoothstep(-48.0, -15.0, gap.x)
		wanted = maxf(wanted, room * near)
	var speed := 270.0 if wanted > ranger_step else 120.0
	ranger_step = minf(move_toward(ranger_step, wanted, speed * dt), maxf(0.0, foot.x - 82.0))
	offsets[ranger] -= Vector2(ranger_step, 0)

# Ease off the constraint in darkness. The warning previews the destination
# of the pools. At ignition the light starts at the previous endpoints.
func _light_constraint(seconds: float) -> float:
	var phase := fposmod(seconds, BlackLanternLightController.CYCLE_SECONDS)
	var start := BlackLanternLightController.WARNING_SECONDS
	var end := start + BlackLanternLightController.ACTIVE_SECONDS
	return smoothstep(start - 0.42, start, phase) * (1.0 - smoothstep(end, end + 0.43, phase))

func _keep_lantern_contacts(living: Array[BattleUnit], centers: Array[Vector2], weight := 1.0) -> void:
	for actor in living:
		if actor.team != 1: continue
		var foot := actor.position + BlackLanternLightController.FOOT_OFFSET
		var nearest := INF
		for center in centers:
			nearest = minf(nearest, foot.distance_to(center))
		var edge := nearest - BlackLanternLightController.POOL_RADIUS
		var margin := maxf(0.0, absf(edge) - 0.5)
		var shift := _delta_at(actor)
		if shift.length_squared() <= margin * margin: continue
		# Inside, stay within the nearest disc. Outside, allow more lateral
		# travel as long as neither light's tangent is crossed.
		var allowed := shift.limit_length(margin)
		if edge > 0.5:
			var candidate := shift.limit_length(2.0 * margin)
			var scale := 1.0
			for center in centers:
				var toward := center - foot
				var approach := candidate.dot(toward.normalized())
				if approach > 0.0:
					scale = minf(scale, (toward.length() - BlackLanternLightController.POOL_RADIUS - 0.5) / approach)
			allowed = candidate * scale
		# Rebuild from the original point to avoid rounding across the rim.
		var pinned := actor.position - view * actor.position + allowed
		offsets[actor] = pinned if weight >= 1.0 else Vector2(offsets[actor]).lerp(pinned, weight)

func _labels(living: Array[BattleUnit]) -> void:
	var occupied: Array[Rect2] = []
	var boots := {}
	living.sort_custom(func(a: BattleUnit,b: BattleUnit) -> bool: return display_point(a).y < display_point(b).y)
	for actor in living:
		var sprite := actor.art_sprite
		var texture := sprite.texture
		if not bounds.has(texture):
			var img := texture.get_image()
			if img.is_compressed(): img.decompress()
			bounds[texture] = Rect2(img.get_used_rect())
		var rect: Rect2 = bounds[texture]
		if sprite.flip_h: rect.position.x = texture.get_width() - rect.end.x
		rect.position += sprite.get_rect().position
		rect = sprite.global_transform * rect
		rect.position += _delta_at(actor)
		occupied.append(rect)
		boots[actor] = rect.end.y
	for actor in living:
		var hp := actor.health_bar
		if not hp.is_visible_in_tree(): continue
		var shift := _delta_at(actor)
		var pad := Vector2(15,5)
		var anchor := actor.global_position + shift + actor.health_bar_anchor - pad
		var bar: Rect2 = battle._readout_rect(anchor,hp.size+Vector2(15,10),occupied,true)
		actor.place_health_readout(bar.position+pad-shift)
		occupied.append(bar)
	for actor in living:
		var label := actor.name_label
		if not label.is_visible_in_tree(): continue
		var extent: Vector2 = battle._name_readout_extent(label)
		var anchor := Vector2(actor.global_position.x+_delta_at(actor).x-extent.x*0.5,boots[actor]+3)
		var chosen: Rect2 = battle._readout_rect(anchor,extent,occupied,false)
		label.size = extent
		label.global_position = chosen.position-_delta_at(actor)
		occupied.append(chosen)
	battle._layout_float_readouts(occupied)

func _nearest(origin: Vector2, use_bar := false) -> BattleUnit:
	var chosen: BattleUnit
	var best := INF
	for actor: BattleUnit in battle.units:
		if not is_instance_valid(actor): continue
		var point := actor.position
		if use_bar: point.y += actor.health_bar_anchor.y-5.0
		var distance := point.distance_squared_to(origin)
		if distance < best:
			best = distance
			chosen = actor
	return chosen

func _follow_effects() -> void:
	for child in get_parent().get_children():
		if child is Line2D and not child.has_meta("ritual_shift"):
			if child.z_index == 1900:
				# Replace the two static heal lines with a tracked pulse.
				if is_equal_approx(child.width,1.8):
					child.hide()
				continue
			if child.z_index in [2040,2050] and child.get_point_count()>0:
				var origin: Vector2 = child.position+Vector2(0,10) if child.z_index==2040 else child.points[0]+Vector2(0,18)
				var recipient := _nearest(origin)
				if child.z_index == 2050 and responses.has(recipient):
					child.hide()
				child.set_meta("ritual_shift",_delta_at(recipient))
		elif child is Node2D and child.has_node("FloatLabel") and not child.has_meta("ritual_shift"):
			child.set_meta("ritual_shift",_delta_at(_nearest(child.position,true)))
	var fx: Node2D = battle._readability_fx
	if not is_instance_valid(fx): return
	for mark: Dictionary in fx.marks:
		if not mark.has("release") or mark.has("ritual"): continue
		mark.ritual = true
		var actor := _nearest(mark.source)
		var recipient := _nearest(mark.target)
		mark.release += _delta_at(actor)
		mark.source += _delta_at(actor)
		mark.target += _delta_at(recipient)
	fx._redraw()

func _draw() -> void:
	if not battle.combat_live or battle.battle_finished: return
	if not responses.is_empty(): _draw_reactions()
	if is_instance_valid(caster) and caster.alive and not caster.visual_moving and is_instance_valid(caster.target) and caster.target.alive:
		if (not caster.ritual_ranged_poses or not caster._facing_pose_locked()) and caster.attack_cooldown > 0.0 and caster.attack_cooldown < FX.WINDUP and caster.position.distance_to(caster.target.position) <= caster.attack_range+caster.target.body_radius:
			var t := 1.0-caster.attack_cooldown/FX.WINDUP
			var focus := caster._ritual_focus() if caster.ritual_ranged_poses else caster._readability_release_origin()
			var center := to_local(focus)+_delta_at(caster)
			for i in 3:
				var ray := Vector2.from_angle(i*TAU/3.0+t*1.3)
				_shard(center+ray*(18.0-12.0*t),ray,3.0+t*3.0,Color(FX.SPELL_CORE,t))
	for pulse in pulses:
		var target: BattleUnit = pulse.victim
		var source: BattleUnit = pulse.actor
		if not is_instance_valid(target) or not is_instance_valid(source): continue
		var age: float = last_time-pulse.at
		var foot := display_point(target)+FLOOR
		match pulse.kind:
			"swing":
				if age >= 0.0 and age < 0.09 and source.alive and source.frame_state == "attack":
					_knight_sweep(source, age / 0.09)
			"heal":
				_healing(display_point(source),foot,age/0.44)
			"spell":
				_crystal(foot,age/0.31,pulse.primary)
			"melee":
				if age < 0.11:
					var axis := display_point(source).direction_to(display_point(target))
					var tip := display_point(target)-axis*17.0+Vector2(0,-10)
					var arc := axis.rotated(-0.55)
					var fade := 1.0-age/0.11
					draw_line((tip-arc*22).round(),tip.round(),Color("e3af6f",fade),2.0)

# Short steel afterimage over the outer edge of D412 cel 3. Never draw a
# line to the victim or move the painted feet to simulate extra reach.
func _knight_sweep(actor: BattleUnit, t: float) -> void:
	var side := -1.0 if actor.art_sprite.flip_h else 1.0
	var pivot := Vector2(9.0, -6.0)
	var previous := Vector2.ZERO
	for i in 9:
		var u := float(i) / 8.0
		var angle := lerpf(lerpf(-1.3, -0.22, t), 0.30, u)
		var point := pivot + Vector2.from_angle(angle) * (34.0 + 1.5 * sin(PI*u))
		point.x *= side
		var tip := to_local(actor.art_sprite.to_global(point)) + _delta_at(actor)
		if i > 0:
			draw_line(previous.round(), tip.round(), Color(FX.STEEL, u * (1.0-t) * 0.78), 1.0 if i < 5 else 2.0)
		previous = tip


func _shard(center: Vector2, axis: Vector2, radius: float, tint: Color) -> void:
	var tip := axis*radius
	var width := tip.orthogonal()*0.42
	draw_colored_polygon(PackedVector2Array([center+tip,center+width,center-tip,center-width]),tint)

func _crystal(foot: Vector2,t: float,primary: bool) -> void:
	if t >= 1: return
	var fade := 1.0-smoothstep(0.34,1.0,t)
	var scale_factor := 1.0 if primary else 0.63
	for side in [-1.0,1.0]:
		var root := foot+Vector2(side*(12.0+15.0*t),-4)*scale_factor
		var tip := root+Vector2(side*9.0,-(16.0+27.0*smoothstep(0.0,0.42,t)))*scale_factor
		root = root.lerp(tip,t*t)
		if root.distance_to(tip)<1.0: continue
		var edge := root+Vector2(6.0*side*scale_factor,2.0)
		draw_colored_polygon(PackedVector2Array([root,edge,tip]),Color(FX.SPELL_ASH,fade))
		draw_line(root.round(),tip.round(),Color(FX.SPELL_SHARD,fade),2.0)
		_shard(tip,Vector2.UP,3.0,Color(FX.SPELL_CORE,fade))

func _healing(source: Vector2,foot: Vector2,t: float) -> void:
	if t >= 1: return
	var fade := 1.0-smoothstep(0.43,1.0,t)
	var start := source+Vector2(0,-19)
	var finish := foot-Vector2(0,51)
	var control := (start+finish)*0.5+Vector2(0,-38)
	var points := PackedVector2Array()
	for j in 15:
		points.append(start.bezier_interpolate(control,control,finish,j/14.0).round())
	draw_polyline(points,Color("91cc9e",fade*0.56),1.5)
	var pos := start.bezier_interpolate(control,control,finish,minf(t*1.9,1.0))
	_shard(pos,Vector2.UP,5.5,Color("ddf5bf",fade))
	draw_set_transform(foot,0.0,Vector2(1.0,0.36))
	for side in [0.0,PI]:
		draw_arc(Vector2.ZERO,20.0+t*15,side+t*2.5,side+t*2.5+2.45,18,Color("9de6b1",fade),3.0)
	draw_set_transform(Vector2.ZERO)

# Only a real loss of HP starts a response. Keep a single impulse per
# victim so a volley cannot accumulate displacement or a wall of sparks.
func _react(actor: BattleUnit, victim: BattleUnit, amount: float, direct: bool) -> void:
	var gap := display_point(victim) - display_point(actor)
	var side := signf(gap.x)
	if absf(gap.x) < 4.0:
		side = signf(victim.position.x - actor.position.x)
	if side == 0.0:
		side = 1.0
	var armor := victim.visual_role == "crypt_guard"
	var heavy := clampf(amount / maxf(1.0, victim.max_hp * 0.30), 0.0, 1.0)
	var power := lerpf(0.48, 1.0, heavy) * (1.0 if direct else 0.65)
	var start := 0.0
	if responses.has(victim):
		start = responses[victim].offset
	var distance := (6.0 if armor else 14.0) * power
	responses[victim] = {
		"time":battle.combat_elapsed, "side":side, "armor":armor,
		"start":start, "offset":start, "power":power, "arcane":actor == caster,
		"reach":distance * side, "duration":0.22 if armor else 0.32,
		"origin":display_point(victim), "fatal":not victim.alive
	}

func _apply_reactions(living: Array[BattleUnit]) -> void:
	# Freeze the last offset for the authored fall, then release the entry.
	for actor: BattleUnit in impact_shifts.keys():
		if not is_instance_valid(actor) or actor.alive or not actor.is_visible_in_tree():
			impact_shifts.erase(actor)
		else:
			offsets[actor] += impact_shifts[actor]
	for victim: BattleUnit in responses.keys():
		var hit: Dictionary = responses[victim]
		var age: float = last_time - hit.time
		if age >= hit.duration or not is_instance_valid(victim):
			responses.erase(victim)
			continue
		if hit.fatal or not victim.alive:
			continue
		# Quick compression, a short planted beat, then a slower recovery.
		var phase: float = age / hit.duration
		var shift := lerpf(hit.start, hit.reach, 1.0 - pow(1.0 - clampf(phase / 0.23, 0, 1), 2))
		shift *= 1.0 - smoothstep(0.31, 1.0, phase)
		var foot := display_point(victim)
		for other in living:
			if other == victim: continue
			var gap := display_point(other) - foot
			if gap.x * shift <= 0 or absf(gap.y) >= 86.0: continue
			var clear := 56.0 * sqrt(maxf(0.0, 1.0 - pow(gap.y / 86.0, 2)))
			shift = signf(shift) * minf(absf(shift), maxf(0.0, absf(gap.x) - clear))
		hit.offset = shift
		impact_shifts[victim] = Vector2(shift, 0)
		offsets[victim] += impact_shifts[victim]

func _draw_reactions() -> void:
	for victim: BattleUnit in responses:
		if not is_instance_valid(victim): continue
		var hit: Dictionary = responses[victim]
		var age: float = last_time - hit.time
		var side: float = hit.side
		var center: Vector2 = hit.origin if hit.fatal else display_point(victim)
		var contact := center + Vector2(-side * (24.0 if hit.armor else 16.0), FX.CHEST_Y)
		var power: float = hit.power
		# The Mage already paints the impact core and floor crystals.
		if not hit.arcane and age < 0.19:
			var t := age / 0.19
			var fade := 1.0 - smoothstep(0.32, 1.0, t)
			var light := Color("fff0bb") if hit.armor else Color("f2dfb8")
			var shade := Color("dd813e") if hit.armor else Color("ac7952")
			if t < 0.4:
				_shard(contact.round(), Vector2(side, -0.45).normalized(), 12.0 * power * (1.0-t), Color(light,fade))
			# Sparks glance off steel. Shorter bone fragments travel with the blow.
			for i in (5 if hit.armor else 3):
				var axis := Vector2(-side if hit.armor else side, 0).rotated(side * (0.92 - i * 0.46) * (1.0 if hit.armor else -1.0))
				var length := (44.0 if hit.armor else 33.0) * power * (1.0 if i%2 == 0 else 0.68)
				var tip := contact + axis * length * (1.0 - pow(1.0-t, 2)) + Vector2(0, 16*t*t)
				var tail := tip - axis * (10.0 if hit.armor else 5.0) * (1.0-t)
				draw_line(tail.round(),tip.round(),Color(shade,fade),3.0)
				draw_rect(Rect2(tip.round(),Vector2(3,2)),Color(light,fade))
		if hit.fatal or absf(hit.offset) < 1.5: continue
		# A pair of scuffs stays on the stone at the original foot height.
		var t: float = age / hit.duration
		var foot := center + FLOOR - Vector2(hit.offset, 0)
		for i in 2:
			var at := foot + Vector2(-side * (8.0 + t * (17.0 + 11.0*i)), 2.0 - i*4.0)
			var width := 15.0 * power * (1.0-t)
			draw_rect(Rect2(at.round(),Vector2(width,2)),Color("d0a878",0.72*(1.0-t)))
