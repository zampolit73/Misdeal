extends "res://scripts/dev/act2_crossing_stage_v16.gd"
## The two enemies use the same resource. Bind their identities once, in spawn
## order. Passing one another, changing target or dying must never swap lanes.
var near_start := 0.0
var far_start := 0.0
var guard: BattleUnit
var support: Array[BattleUnit] = []

func mount(host: Control, _impacts := false, _ranged := false, _knight := false) -> void:
	battle = host
	name = "MarksStage"
	var pair: Array[BattleUnit] = []
	for actor: BattleUnit in battle.units:
		if actor.team != 1:
			if actor.visual_role in ["ranger","mage"]: support.append(actor)
			continue
		if actor.visual_role==REAR: pair.append(actor)
		elif actor.visual_role=="royal_deserter_shield": guard=actor
	assert(pair.size()==2)
	support.sort_custom(func(a: BattleUnit,b: BattleUnit) -> bool: return a.position.x < b.position.x)
	front = pair[0]
	rear = pair[1]
	near_start = front.position.y
	far_start = rear.position.y
	battle.units_layer.add_child(self)
	RenderingServer.frame_pre_draw.connect(_submit)

func _advance(living: Array[BattleUnit], dt: float) -> void:
	# Spread on the opening walk. Project a small fraction of retreat depth
	# so a prolonged chase cannot fold both lanes back together.
	_lane(front,near_start,350.0,0.48,dt)
	_lane(rear,far_start,208.0,1.28,dt)
	# Leave the leading caster's reach intact. Let the second ranged hero
	# hold back only as much as needed when the two walking paths converge.
	if support.size()==2 and is_instance_valid(support[0]) and support[0].alive:
		var lead := support[1]
		var back := support[0]
		var hold := 0.0
		if is_instance_valid(lead) and lead.alive:
			hold = clampf(100.0-(lead.position.x-back.position.x),0.0,96.0)
		_guide(back,Vector2(-hold,0),115.0*dt)
	for hero in living:
		if hero.team!=0 or hero.visual_role!="knight": continue
		var target := hero.target
		var flank := false
		if is_instance_valid(guard) and guard.alive:
			var exposed := guard.target
			flank = target==guard and is_instance_valid(exposed) and exposed.alive and exposed in support
			var guard_goal := Vector2.ZERO
			if flank:
				# Split the two heroes around the shield when it presses a caster.
				# Keep both contacts inside one step, including a change of target.
				var weight := 1.0-smoothstep(80,190,guard.position.distance_to(exposed.position))
				var shoulder := display_point(exposed)+Vector2(48,-65)
				guard_goal = (shoulder-guard.position)*weight
			_guide(guard,guard_goal,154.0*dt)
		var goal := Vector2.ZERO
		# Step around allies on approach. At contact the actual target,
		# rather than a prescribed lane, owns the Knight's depth.
		for ally in support:
			if not is_instance_valid(ally) or not ally.alive: continue
			var beside := display_point(ally)-hero.position
			var proximity := 1.0-smoothstep(50.0,175.0,absf(beside.x))
			goal.y = minf(goal.y,clampf(beside.y-131.0,-146.0,0.0)*proximity)
		if is_instance_valid(target) and target.alive:
			var gap := hero.position.distance_to(target.position)
			var approach := 20.0 if target==rear else -12.0
			var depth := display_point(target).y+approach-hero.position.y
			var closed := 1.0-smoothstep(82.0,154.0,gap)
			goal.y = lerpf(goal.y,depth,closed)
			# A diagonal chase must still read as a full step before the hit.
			var dx := target.position.x-hero.position.x
			goal.x = -signf(dx)*clampf(70.0-absf(dx),0.0,40.0)*closed
			if flank:
				var shoulder := display_point(guard)+Vector2(-48,-65)-hero.position
				goal = goal.lerp(shoulder,1.0-smoothstep(80.0,155.0,gap))
		_guide(hero,goal,192.0*dt)

func _guide(unit: BattleUnit, goal: Vector2, step: float) -> void:
	var previous := Vector2(offsets.get(unit,Vector2.ZERO))
	offsets[unit] = previous.move_toward(goal,step)

func _lane(unit: BattleUnit, start: float, depth: float, duration: float, dt: float) -> void:
	if not is_instance_valid(unit) or not unit.alive: return
	var destination := depth+clampf((unit.position.y-start)*0.08,-4.0,4.0)
	var shift := (destination-unit.position.y)*smoothstep(0.0,duration,last_time)
	_guide(unit,Vector2(0,shift),200.0*dt)
