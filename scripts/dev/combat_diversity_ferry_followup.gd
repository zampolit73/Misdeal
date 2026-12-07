extends "res://scripts/dev/combat_diversity_ferry_hook.gd"
## Isolated C: one guard attempts one native hit after a successful landing.
const FOLLOWUP_SECONDS := 2.5
var follow_guard: BattleUnit
var follow_target: BattleUnit
var follow_remaining := 0.0
var follow_record: Dictionary = {}
var follow_records: Array[Dictionary] = []
var pending_follow: Dictionary = {}
var pending_attacker_id := 0
var pending_target_id := 0

func configure(deck: Rect2, actors: Array[BattleUnit], special_enabled: bool) -> void:
	super.configure(deck, actors, special_enabled)
	for actor in participants:
		if actor.team == 1 and actor != carrier:
			actor.diagnostic_attack.connect(_follow_attack)
			actor.diagnostic_damage.connect(_follow_damage)

func _arrival(guard: BattleUnit, target: BattleUnit) -> float:
	var distance := guard.global_position.distance_to(target.global_position)
	var outer := guard.attack_range + target.body_radius
	var inner := guard.minimum_range + target.body_radius if guard.minimum_range > 0.0 else 0.0
	var travel := maxf(maxf(distance - outer, inner - distance), 0.0)
	return travel / maxf(guard._get_current_move_speed(), 1.0) + maxf(guard.attack_cooldown, 0.0) + maxf(guard.hit_stop_time, 0.0)

func _end_cast(status: String, reason: String) -> void:
	var landed := victim
	super._end_cast(status, reason)
	if status == "completed" and running and _opponent(landed):
		_begin_followup(landed)

func _begin_followup(landed: BattleUnit) -> void:
	var best: BattleUnit
	var best_time := INF
	for guard in participants:
		if not _alive(guard) or guard.team != 1 or guard == carrier or not guard.combat_started:
			continue
		var estimate := _arrival(guard, landed)
		if estimate > FOLLOWUP_SECONDS or estimate >= best_time:
			continue
		best = guard
		best_time = estimate
	if not is_instance_valid(best):
		return
	follow_guard = best
	follow_target = landed
	follow_remaining = FOLLOWUP_SECONDS
	var prior := best.target
	var redirected := _alive(prior) and prior != landed
	follow_record = {"cast_index":records.size()-1,"guard":best.visual_role,"victim":landed.visual_role,
		"prior":prior.visual_role if _alive(prior) else "", "redirected":redirected,
		"estimate":best_time,"start_time":elapsed,"status":"active","hits":0,"loss":0.0}
	follow_records.append(follow_record)
	_assign_followup()

func _assign_followup() -> void:
	follow_guard.target = follow_target
	follow_guard.target_refresh_cooldown = 0.35

func _clear_followup(reason: String) -> void:
	if follow_record.is_empty():
		return
	follow_record.status = reason
	if _alive(follow_guard) and follow_guard.target == follow_target:
		follow_guard.target = null
		follow_guard.target_refresh_cooldown = 0.0
	follow_guard = null
	follow_target = null
	follow_remaining = 0.0
	follow_record = {}

func _try_warning() -> void:
	# No overlapping hook while a guard's limited native attempt is active.
	if follow_record.is_empty():
		super._try_warning()

func advance(delta: float) -> void:
	if not follow_record.is_empty():
		follow_remaining -= maxf(delta, 0.0)
		if not running or not _alive(carrier) or not _alive(follow_guard) or not follow_guard.combat_started or not _opponent(follow_target):
			_clear_followup("invalid")
		elif follow_remaining <= 0.0:
			_clear_followup("expired")
		else:
			_assign_followup()
	super.advance(delta)

func stop(reason: String = "terminal_or_exit") -> void:
	_clear_followup(reason)
	super.stop(reason)

func _on_actor_died(actor: BattleUnit) -> void:
	if actor == follow_guard or actor == follow_target:
		_clear_followup("actor_died")
	super._on_actor_died(actor)

func _follow_attack(attacker: BattleUnit, target: BattleUnit) -> void:
	# A lethal blow may synchronously clear the live controller before the
	# damage signal. Keep a reference to the exact record and actor IDs.
	if not follow_record.is_empty() and attacker == follow_guard and target == follow_target:
		pending_follow = follow_record
		pending_attacker_id = attacker.get_instance_id()
		pending_target_id = target.get_instance_id()

func _follow_damage(attacker: BattleUnit, target: BattleUnit, loss: float) -> void:
	if pending_follow.is_empty() or attacker.get_instance_id() != pending_attacker_id or target.get_instance_id() != pending_target_id:
		return
	var record := pending_follow
	pending_follow = {}
	pending_attacker_id = 0
	pending_target_id = 0
	if loss > 0.0:
		record.hits = 1
		record.loss = loss
	if not follow_record.is_empty():
		_clear_followup("hit" if loss > 0.0 else "no_loss")
	record.status = "hit" if loss > 0.0 else "no_loss"

func _draw() -> void:
	super._draw()
	if not follow_record.is_empty() and _alive(follow_guard) and _alive(follow_target):
		draw_dashed_line(follow_guard.position, follow_target.position, Color(0.95,0.54,0.25,0.88), 2.0, 9.0)
		draw_arc(follow_target.position, follow_target.body_radius+7.0, 0.0, TAU, 32, Color(0.95,0.54,0.25,0.88), 2.0, true)
