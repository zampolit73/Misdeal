extends "res://scripts/dev/combat_diversity_hazard.gd"
## C: stage the actual cleaver during the visible warning instead of
## asking a distant fighter to sprint after the net has already landed.
const FIRST_DELAY := 0.50
const MAX_THROW := 360.0
const AIM_LEAD := 30.0
const STAGING_DISTANCE := 48.0
const READY_COOLDOWN := 0.80

var source_held := false
var cleaver_held := false
var source_prior := false
var cleaver_prior := false
var stage_goal := Vector2.ZERO
var elapsed := 0.0
var records: Array[Dictionary] = []
var active: Dictionary = {}
var pending_record: Dictionary = {}
var pending_contact: Dictionary = {}
var staged_distance := 0.0
var warning_native_hits := 0
var stage_interrupts := 0

func configure(mode: String, arena: Rect2, actors: Array[BattleUnit], enable_link := false) -> void:
	super.configure(mode,arena,actors,enable_link)
	if is_instance_valid(source):
		source.died.connect(_on_partner_died)
	if is_instance_valid(cleaver):
		cleaver.died.connect(_on_partner_died)
	for actor in participants:
		if actor.team == 0:
			actor.died.connect(_on_caught_died)

func _living(actor: BattleUnit) -> bool:
	return is_instance_valid(actor) and actor.alive

func start() -> void:
	super.start()
	running = running and _living(cleaver)
	remaining = FIRST_DELAY

func _on_partner_died(_actor: BattleUnit) -> void:
	stop()

func _on_caught_died(actor: BattleUnit) -> void:
	if followup_active and actor == followup_target:
		_release_followup()

func _hold() -> void:
	source_prior = source.combat_started
	cleaver_prior = cleaver.combat_started
	source.combat_started = false
	cleaver.combat_started = false
	source.visual_moving = false
	cleaver.visual_moving = false
	source_held = true
	cleaver_held = true
	source._set_facing_left(locked_point.x < source.position.x)

func _release_prep() -> void:
	if source_held and _living(source):
		source.combat_started = source_prior
		source.target = null
		source.target_refresh_cooldown = 0.0
	if cleaver_held and _living(cleaver):
		cleaver.combat_started = cleaver_prior
		cleaver.target = null
		cleaver.target_refresh_cooldown = 0.0
		cleaver.visual_moving = false
	source_held = false
	cleaver_held = false

func _xy(point: Vector2) -> Array:
	return [point.x,point.y]

func _try_prepare() -> bool:
	if not source.combat_started or not cleaver.combat_started or source.attack_animating or cleaver.attack_animating or source.hit_stop_time > 0.0 or cleaver.hit_stop_time > 0.0 or cleaver.attack_cooldown > READY_COOLDOWN:
		return false
	var best := INF
	var intended: BattleUnit
	var center := Vector2.ZERO
	var goal := Vector2.ZERO
	var speed := cleaver._get_current_move_speed()
	for actor: BattleUnit in participants:
		if not _living(actor) or actor.team != 0 or not actor.combat_started or actor.visual_role == "jack":
			continue
		var distance := cleaver.position.distance_to(actor.position)
		# Small, fixed forward lead: both static and advancing heroes can
		# dodge; no retargeting after the marker appears.
		var point := actor.position.move_toward(cleaver.position,minf(AIM_LEAD,distance*0.3))
		if source.position.distance_to(point) > MAX_THROW:
			continue
		var staging := cleaver.position
		if staging.distance_to(point) > STAGING_DISTANCE:
			staging = point+point.direction_to(staging)*STAGING_DISTANCE
		staging = cleaver._clamped_combat_position(staging)
		if cleaver.position.distance_to(staging) > speed*WARNING_SECONDS or distance >= best:
			continue
		best = distance
		intended = actor
		center = point
		goal = staging
	if not is_instance_valid(intended):
		return false
	locked_point = center
	stage_goal = goal
	phase = WARN
	remaining = WARNING_SECONDS
	warnings += 1
	var prior_target := cleaver.target.visual_role if is_instance_valid(cleaver.target) else ""
	_hold()
	active = {"aim":intended.visual_role,"aim_at":_xy(intended.position),"center":_xy(center),
		"source":_xy(source.position),"stage_start":_xy(cleaver.position),"stage_goal":_xy(goal),"stage_final":_xy(cleaver.position),
		"speed":speed,"cooldown":cleaver.attack_cooldown,"prior_target":prior_target,"warning_time":elapsed,"resolve_time":-1.0,
		"status":"warning","caught":[],"linked":"","strikes":[],"staged":0.0,"blocked_steps":0}
	records.append(active)
	return true

func _obstructed(from: Vector2,to: Vector2) -> bool:
	for actor: BattleUnit in participants:
		if actor == cleaver or not _living(actor):
			continue
		var nearest := Geometry2D.get_closest_point_to_segment(actor.position,from,to)
		var radius := cleaver.body_radius+actor.body_radius
		if nearest.distance_to(actor.position) < radius-0.1:
			# Existing native separation may leave touching bodies. Permit
			# walking out of an existing overlap, never deeper through it.
			if from.distance_to(actor.position) >= radius-0.1 or to.distance_to(actor.position) <= from.distance_to(actor.position)+0.0001:
				return true
	return false

func _stage(delta: float) -> void:
	if cleaver.hit_stop_time > 0.0:
		cleaver.visual_moving = false
		return
	var from := cleaver.position
	var to := cleaver._clamped_combat_position(from.move_toward(stage_goal,cleaver._get_current_move_speed()*delta))
	if to.distance_to(from) < 0.001:
		cleaver.visual_moving = false
		return
	if _obstructed(from,to):
		active.blocked_steps += 1
		cleaver.visual_moving = false
		return
	cleaver.position = to
	cleaver.z_index = int(to.y)
	cleaver._set_facing_left(to.x < from.x)
	cleaver.visual_moving = true
	if cleaver.sprite_frames != null and cleaver.sprite_frames.has_animation("walk") and not cleaver._facing_pose_locked():
		if cleaver.frame_state != "walk":
			cleaver.frame_state = "walk"
			cleaver.frame_time = 0.0
		cleaver.frame_one_shot_time = maxf(cleaver.frame_one_shot_time,delta+0.01)
	active.stage_final = _xy(to)
	active.staged += from.distance_to(to)
	staged_distance += from.distance_to(to)

func stop() -> void:
	if running and phase == WARN and not active.is_empty():
		active.status = "cancelled"
		stage_interrupts += 1
	_release_prep()
	super.stop()
	active = {}

func advance(delta: float) -> void:
	if not running:
		return
	if not _living(source) or not _living(cleaver):
		stop()
		return
	var dt := maxf(delta,0.0)
	elapsed += dt
	match phase:
		WAIT:
			remaining -= dt
			if remaining <= 0.0:
				_try_prepare()
		WARN:
			# At most a full remaining warning's movement, no teleport
			# on a large update and no duplicate phase resolution.
			_stage(minf(dt,remaining))
			remaining -= dt
			if remaining <= 0.0:
				active.status = "resolved"
				active.resolve_time = elapsed
				_release_prep()
				phase = RECOVER
				remaining = NET_SECONDS
				resolves += 1
				_resolve()
		RECOVER:
			if followup_active and not _living(followup_target):
				_release_followup()
			remaining -= dt
			if remaining <= 0.0:
				_restore_speed()
				active = {}
				phase = WAIT
				remaining = REST_SECONDS
	queue_redraw()

func _resolve() -> void:
	# Actual base net circle, speed factor and exact speed restoration.
	super._resolve()
	for actor in slowed:
		active.caught.append({"role":actor.visual_role,"point":_xy(actor.position)})

func _begin_followup() -> void:
	if not _living(cleaver) or not cleaver.combat_started:
		return
	var nearest: BattleUnit
	var distance := INF
	for actor: BattleUnit in participants:
		if not slowed.has(actor) or not _living(actor) or actor.visual_role == "jack":
			continue
		var d := cleaver.position.distance_to(actor.position)
		if d <= cleaver.attack_range+actor.body_radius+cleaver._get_current_move_speed()*NET_SECONDS and d < distance:
			nearest = actor
			distance = d
	if not is_instance_valid(nearest):
		return
	followup_target = nearest
	followup_active = true
	followup_starts += 1
	if cleaver.target != nearest:
		# Compare native target before holding? A released target is cleared;
		# report true pre-warning redirection instead (recorded below).
		followup_redirects += int(active.get("prior_target","") != "" and active.prior_target != nearest.visual_role)
	previous_cleaver_speed = cleaver.wave_move_speed_multiplier
	# No speed bonus. Native movement, target and cooldown remain authority.
	cleaver.target = nearest
	active.linked = nearest.visual_role

func _observe_cleaver_attack(attacker: BattleUnit, victim: BattleUnit) -> void:
	super._observe_cleaver_attack(attacker,victim)
	if running and phase == WARN:
		warning_native_hits += 1
	if _pending_linked:
		pending_record = active
		pending_contact = {"role":victim.visual_role,"attacker":_xy(attacker.position),"victim":_xy(victim.position),
			"range":attacker.attack_range+victim.body_radius,"time":elapsed,"loss":0.0}

func _observe_cleaver_damage(attacker: BattleUnit, victim: BattleUnit, loss: float) -> void:
	var linked := _pending_linked and victim.get_instance_id() == _pending_victim_id
	super._observe_cleaver_damage(attacker,victim,loss)
	if linked and not pending_record.is_empty() and loss > 0.0:
		pending_contact.loss = loss
		pending_record.strikes.append(pending_contact)
		# One real linked strike per catch; no repeated forced target.
		_release_followup()
	pending_record = {}
	pending_contact = {}

func _draw() -> void:
	super._draw()
	if running and phase == WARN:
		var ink := Color(0.96,0.69,0.34,0.88)
		draw_dashed_line(cleaver.position,stage_goal,ink,2.0,8.0)
		draw_arc(stage_goal,cleaver.body_radius+4.0,0,TAU,32,ink,2.0,true)
		draw_line(source.position,locked_point,Color(0.96,0.69,0.34,0.37),1.5,true)
