extends "res://scripts/battle/bone_ritual_stage.gd"
## One common march speed for the two crowds. Only the live enemy instances
## receive the speed cap. Camera, impacts and readouts stay in canvas space.
const ORDINARY_THRALL := preload("res://resources/units/bone_thrall.tres")
const CRUSH_ROUTES := [Vector2(-10,-48),Vector2(18,-92),Vector2(46,0),Vector2(18,92),Vector2(-10,48)]
const BAR_PAD := Vector2(15,5)
const LABEL_AREA := Rect2(156,210,968,390)
var _feet := {}
var _blocks := {}
var _delta := 0.0
var _shot := Transform2D.IDENTITY
var _pan := 0.0

func mount(host: Control, with_impacts := true, ranged_poses := true, knight_poses := true) -> void:
	super.mount(host, with_impacts, ranged_poses, knight_poses)
	var i := 0
	for u: BattleUnit in battle.units:
		u.staged_contact = true
		if u.team == 1:
			u.move_speed = minf(u.move_speed, ORDINARY_THRALL.move_speed)
			u.travel_speed_limit = u.move_speed
			if host.encounter.encounter_id == "bone_crush":
				routes[u] = CRUSH_ROUTES[i % CRUSH_ROUTES.size()]
				i += 1
			u.health_bar.size.x = 42
			u.health_bar_anchor.x = -21
		_feet[u] = u.position

func layout() -> bool:
	# The first live render may precede the first simulation delta.
	if battle.combat_started and not battle.battle_finished and last_time == 0 and battle.combat_elapsed == 0:
		var living: Array[BattleUnit] = []
		for u: BattleUnit in battle.units:
			if u.alive: living.append(u)
		_labels(living)
		return true
	return super.layout()

func _advance(living: Array[BattleUnit], dt: float) -> void:
	_delta = dt
	super._advance(living,dt)
	# Keep the whole company in frame. Ease into the clash once, then
	# hold the axis through retargets and deaths. No impulse on damage.
	if last_time < 2.4 and not living.is_empty():
		var left := 1280.0
		var right := 0.0
		for actor in living:
			var x := display_point(actor).x + 20
			left = minf(left,x)
			right = maxf(right,x)
		var center := (left + right)*0.5
		var aim := clampf(640.0-center,-82.0,82.0)
		_pan = lerpf(_pan,aim,(1.0-exp(-3.0*dt))*(1.0-smoothstep(1.75,2.4,last_time)))
	var push := smoothstep(0.0,2.4,last_time)
	var zoom := 1.0 + 0.17*push
	var pivot := Vector2(640,500)
	_shot = Transform2D(0.0,Vector2.ONE*zoom,0.0,pivot*(1.0-zoom) + Vector2(_pan,-19)*push)

func _submit() -> void:
	super._submit()
	if last_time <= 0.0: return
	for layer: CanvasItem in [battle.battle_backdrop, battle.arena_visual, battle.units_layer]:
		RenderingServer.canvas_item_set_transform(layer.get_canvas_item(),_shot * layer.get_transform())

func _follow_effects() -> void:
	# The stage normally guesses the receiver by proximity. In these fights
	# two attackers can stand either side of the same target. Use its real
	# shift at emission for both the release and the point of contact.
	for actor: BattleUnit in battle.units:
		if not is_instance_valid(actor): continue
		_stage_swarm(actor)

func _stage_swarm(actor: BattleUnit) -> void:
	var old: Vector2 = _feet[actor]
	var foot := old
	if actor.alive:
		# Apply a single stride budget after lane placement, recoil and melee
		# approach. Never rush to catch up with a moving projection.
		var shift := (display_point(actor) - actor.position).limit_length(58.0)
		var goal := actor.position + shift
		var speed := minf(actor._get_current_move_speed(), actor.travel_speed_limit)
		foot = old.move_toward(old.lerp(goal, 1.0 - exp(-18.0 * _delta)), speed * _delta)
		_feet[actor] = foot
	offsets[actor] = foot - view * actor.position
	actor.combat_art_shift = foot - actor.position

func _labels(living: Array[BattleUnit]) -> void:
	# Hold the HP and name in a single block. Ignore animation bounds,
	# transient spell shapes and depth sorting when assigning neighbours.
	var occupied: Array[Rect2] = []
	var bodies: Array[Rect2] = []
	for u in living:
		var center := u.global_position+_delta_at(u)
		var top := 29.0 if u.visual_role == "jack" else (60.0 if u.team == 1 else 70.0)
		bodies.append(Rect2(center-Vector2(30,top),Vector2(60,top+30)))
	for i in living.size():
		var u := living[i]
		if not u.health_bar.is_visible_in_tree(): continue
		var shift := _delta_at(u)
		var label := u.name_label
		var text_size: Vector2 = battle._name_readout_extent(label) if label.visible else Vector2.ZERO
		var bar := u.health_bar.size + Vector2(15,10)
		var size := Vector2(maxf(bar.x,text_size.x),bar.y+text_size.y)
		var anchor := u.global_position + shift + u.health_bar_anchor - BAR_PAD
		var pad := Vector2((size.x - bar.x)*0.5, text_size.y)
		# The flanks stay out of the exchange. A lower rank can slide
		# alongside the feet above it without swapping with the upper rank.
		if u.team == 1:
			anchor.x += 6.0
		# Reserve the previous positions of those still to come. Even in
		# a tight pack every plate has a free starting point this frame.
		var reserved := occupied.duplicate()
		for j in range(i+1,living.size()):
			if _blocks.has(living[j]): reserved.append(_blocks[living[j]])
		var box := _place_block(u,anchor-pad,size,reserved,bodies)
		occupied.append(box)
		_blocks[u] = box
		u.place_health_readout(box.position+pad+BAR_PAD-shift)
		var leader := u.get_node("HealthLeader") as Line2D
		var end := u.health_bar.position + Vector2(u.health_bar.size.x*0.5,4)
		var start := u.health_bar_anchor + Vector2(u.health_bar.size.x*0.5,4)
		leader.visible = end.distance_to(start) > 17.0
		if leader.visible:
			var edge := start.clamp(end-Vector2(u.health_bar.size.x*0.5,4),end+Vector2(u.health_bar.size.x*0.5,4))
			leader.points = PackedVector2Array([start,edge])
		if label.visible:
			label.size = text_size
			label.global_position = box.position+Vector2((size.x-text_size.x)*0.5,0)-shift
	occupied.append_array(bodies)
	# Pick a free lane once. Retesting against new poses every frame
	# used to teleport a fading number to a different fighter.
	for node in get_tree().get_nodes_in_group("combat_float_readouts"):
		var number := node as Label
		if number == null or number.get_parent().get_parent() != get_parent(): continue
		var anchor := number.get_parent() as Node2D
		var ideal := anchor.global_position + Vector2(-number.size.x*0.5,-number.size.y)
		if not number.has_meta("lane_offset"):
			ideal.y = maxf(ideal.y,235.0)
			var rect: Rect2 = battle._readout_rect(ideal,number.size,occupied,true)
			number.position = rect.position-anchor.global_position
			number.set_meta("lane_offset",number.position)
		occupied.append(Rect2(number.global_position,number.size))

func _place_block(u: BattleUnit, anchor: Vector2, size: Vector2, placed: Array[Rect2], bodies: Array[Rect2]) -> Rect2:
	var old: Rect2 = _blocks.get(u,Rect2(anchor,size))
	var area := LABEL_AREA
	var goal := anchor.clamp(area.position,area.end-size)
	# Choose a nearby free edge using the last position to break ties.
	# The actor's own bar is already clear of its head in the resting pose.
	var obstacles: Array[Rect2] = bodies + placed
	var best := INF
	var ideal := goal
	var side := 1.0 if u.team == 1 else -1.0
	var candidates := [ideal,old.position]
	for obstacle in obstacles:
		var other := obstacle.grow(4)
		if not Rect2(ideal,size).grow(50).intersects(other): continue
		for x: float in [other.position.x-size.x,other.end.x]:
			candidates.append(Vector2(x,ideal.y))
			candidates.append(Vector2(x,old.position.y))
		for y: float in [other.position.y-size.y,other.end.y]:
			candidates.append(Vector2(ideal.x,y))
			candidates.append(Vector2(old.position.x,y))
	for point: Vector2 in candidates:
		var delta := point-ideal
		var score := delta.length_squared() + point.distance_squared_to(old.position)*0.48
		if delta.x*side < -6.0: score += 400
		if delta.y > 15.0: score += 600
		if score >= best or not battle._float_lane_clear(Rect2(point,size),area,obstacles): continue
		goal = point
		best = score
	if best == INF:
		goal = battle._readout_rect(ideal,size,obstacles,true).position
	if _blocks.has(u):
		goal = old.position.move_toward(goal, 360.0*_delta)
	var rect := Rect2(goal,size)
	if battle._float_lane_clear(rect,area,placed): return rect
	# Slide along a shared edge. Never teleport to another row because
	# our neighbour temporarily blocked a direct route.
	if _blocks.has(u):
		var cost := INF
		var nearest := old
		var xs := [old.position.x,goal.x]
		var ys := [old.position.y,goal.y]
		for other in placed:
			if not other.intersects(old.grow(16.0)): continue
			xs.append_array([other.position.x-size.x-3,other.end.x+3])
			ys.append_array([other.position.y-size.y-3,other.end.y+3])
		for x: float in xs:
			for y: float in ys:
				var candidate := Rect2(Vector2(x,y),size)
				var d := candidate.position.distance_squared_to(goal)
				if d >= cost or candidate.position.distance_to(old.position) > 420.0*_delta: continue
				if battle._float_lane_clear(candidate,area,placed):
					cost = d
					nearest = candidate
		return nearest
	return battle._readout_rect(goal,size,placed,true)
