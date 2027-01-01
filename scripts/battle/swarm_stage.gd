extends "res://scripts/battle/bone_ritual_stage.gd"
## One common march speed for the two crowds. Only the live enemy instances
## receive the speed cap. Camera, impacts and readouts stay in canvas space.
const ORDINARY_THRALL := preload("res://resources/units/bone_thrall.tres")
# Entry points use the same authored depth coordinates as encounter resources.
const SWARM_ENTRY := [Vector2(1020,140), Vector2(1095,270), Vector2(1020,395)]
const CRUSH_ENTRY := [[Vector2(1070,175), Vector2(1010,390)], [Vector2(1010,135), Vector2(1070,345)]]
const SWARM_LANES := [Vector2(-12,-62),Vector2(20,0),Vector2(-12,62)]
const CRUSH_LANES := [Vector2(0,-56),Vector2(0,56)]
const WARNING_TIME := 0.65
var group := 1
var _crush := false
var _scouts: Array[Sprite2D] = []
var _walk: SpriteFrames
var _art_scale: Vector2
var _art_offset: Vector2

# Six attackers share pressure in the rush. A pair needs to survive
# two ordinary mage blasts. Preserve campaign modifiers and shared resources.
static func tune_enemy(actor: BattleUnit, card: String) -> void:
	if card == "bone_crush":
		actor.max_hp = 60.0
	else:
		actor.damage = 9.0

static func opening(card: String, variant: int) -> PackedVector2Array:
	if card == "bone_crush":
		return PackedVector2Array([Vector2(850,150),Vector2(890,385)])
	if variant == 1:
		return PackedVector2Array([Vector2(830,220),Vector2(911,264),Vector2(830,309)])
	return PackedVector2Array([Vector2(845,145),Vector2(956,266),Vector2(845,395)])

static func brief(card: String) -> String:
	return "Три пары. Подкрепления идут без передышки." if card == "bone_crush" else "Две тройки. Вторая выйдет через 3 секунды."

const BAR_PAD := Vector2(15,5)
const LABEL_AREA := Rect2(156,210,968,390)
var _feet := {}
var _blocks := {}
var _delta := 0.0
var _shot := Transform2D.IDENTITY
var _pan := 0.0

func mount(host: Control, with_impacts := true, ranged_poses := true, knight_poses := true) -> void:
	super.mount(host, with_impacts, ranged_poses, knight_poses)
	_crush = host.encounter.encounter_id == "bone_crush"
	var i := 0
	for u: BattleUnit in battle.units:
		u.staged_contact = true
		_feet[u] = u.position
		if u.team == 1:
			_stage_enemy(u, i)
			_walk = u.sprite_frames
			_art_scale = u.base_sprite_scale
			_art_offset = u._art_rest_position()
			i += 1

func _stage_enemy(u: BattleUnit, index: int) -> void:
	u.move_speed = minf(u.move_speed, ORDINARY_THRALL.move_speed)
	u.travel_speed_limit = u.move_speed
	routes[u] = CRUSH_LANES[index] if _crush else SWARM_LANES[index]
	u.health_bar.size.x = 42
	u.health_bar_anchor.x = -21

func has_reserves() -> bool:
	return group < (3 if _crush else 2)

func advance_groups(elapsed: float) -> void:
	if not has_reserves(): return
	var due := 3.0 * group
	if elapsed < due - WARNING_TIME: return
	var entry: Array = CRUSH_ENTRY[group - 1] if _crush else SWARM_ENTRY
	if elapsed + 0.00001 < due:
		_approach(entry, elapsed - due + WARNING_TIME)
		return
	for sprite in _scouts:
		sprite.queue_free()
	_scouts.clear()
	group += 1
	battle._set_enemy_label("ВОЛНА %d / %d" % [group, 3 if _crush else 2])
	var data := load(battle.encounter.enemy_unit_paths[0]) as UnitData
	for i in entry.size():
		battle._spawn_unit(data, 1, entry[i], data.unit_name)
		var u: BattleUnit = battle.units.back()
		u.staged_contact = true
		_stage_enemy(u, i)
		u.diagnostic_attack.connect(_strike)
		u.diagnostic_damage.connect(_contact)
		u.diagnostic_heal.connect(_mend)
		_feet[u] = u.position
		offsets[u] = u.position - view * u.position

func _approach(entry: Array, age: float) -> void:
	# Decorative silhouettes have no gameplay group, HP, target or hitbox.
	if _walk == null or not _walk.has_animation("walk"): return
	if _scouts.is_empty():
		battle._play_battle_audio("enemy_step")
		for point in entry:
			var ghost := Sprite2D.new()
			ghost.flip_h = true
			ghost.scale = _art_scale
			ghost.z_index = 180
			battle.units_layer.add_child(ghost)
			_scouts.append(ghost)
	var progress := clampf(age / WARNING_TIME, 0.0, 1.0)
	for i in _scouts.size():
		var sprite := _scouts[i]
		var frame := (int(age * _walk.get_animation_speed("walk")) + i) % _walk.get_frame_count("walk")
		sprite.texture = _walk.get_frame_texture("walk", frame)
		sprite.position = battle._project_spawn_on_floor(entry[i], 1) + _art_offset + Vector2(45, -12) * (1.0-progress)
		sprite.modulate = Color(0.19,0.16,0.18,0.0).lerp(Color.WHITE, progress)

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
