extends Node2D
## Isolated F6 pilot: two fixed, alternating floor bands and repeated pulses.
## A retains the exact same actors with ordinary AI. No production hooks.
const WAIT := 0
const WARN := 1
const ACTIVE := 2
const RECOVER := 3
const FIRST_DELAY := 0.35
const WARNING_SECONDS := 1.05
const PULSE_INTERVAL := 0.55
const PULSE_COUNT := 3
const RECOVERY_SECONDS := 0.8
const REST_SECONDS := 0.45
const DAMAGE_FACTOR := 1.0

var bounds: Rect2
var participants: Array[BattleUnit] = []
var source: BattleUnit
var enabled := false
var rest_seconds := REST_SECONDS
# Observation only: real normal release timestamps, not planned times.
var native_release_times: Array[float] = []
var native_release_points: Array[Vector2] = []
var warning_points: Array[Vector2] = []
var running := false
var started := false
var phase := WAIT
var remaining := FIRST_DELAY
var elapsed := 0.0
var next_lane := 0
var active_lane := -1
var held := false
var prior_combat_started := false
var warnings := 0
var completed := 0
var cancellations := 0
var interruptions := 0
var pulses := 0
var hits := 0
var empty_pulses := 0
var damage_dealt := 0.0
var ordinary_hits := 0
var ordinary_damage := 0.0
var cycles: Array[Dictionary] = []
var active_cycle: Dictionary = {}
var cycle_pulses := 0
var flash := 0.0

func configure(arena: Rect2, actors: Array[BattleUnit], light_enabled: bool, first_lane: int) -> void:
	bounds = arena
	participants.assign(actors)
	enabled = light_enabled
	next_lane = clampi(first_lane,0,1)
	for actor in participants:
		if actor.team == 1:
			source = actor
			break
	if is_instance_valid(source):
		source.died.connect(_on_source_died)
		source.diagnostic_damage.connect(_observe_ordinary_damage)
	z_index = 20
	queue_redraw()

func start() -> void:
	started = true
	running = enabled and is_instance_valid(source) and source.alive
	remaining = FIRST_DELAY

func lane_rect(lane: int) -> Rect2:
	var half := bounds.size.y * 0.5
	return Rect2(bounds.position + Vector2(0.0,half*lane),Vector2(bounds.size.x,half))

func contains(point: Vector2) -> bool:
	return active_lane >= 0 and lane_rect(active_lane).has_point(point)

func _on_source_died(_actor: BattleUnit) -> void:
	stop("servant_died")

func stop(reason: String = "terminal_or_exit") -> void:
	if running and phase == WARN:
		cancellations += 1
		active_cycle.status = "cancelled"
		active_cycle.reason = reason
	elif running and phase == ACTIVE:
		interruptions += 1
		active_cycle.status = "interrupted"
		active_cycle.reason = reason
	running = false
	_release()
	active_cycle = {}
	active_lane = -1
	phase = WAIT
	remaining = 0.0
	flash = 0.0
	queue_redraw()

func _observe_ordinary_damage(_attacker: BattleUnit, _victim: BattleUnit, loss: float) -> void:
	if loss > 0.0:
		ordinary_hits += 1
		ordinary_damage += loss

func advance(delta: float) -> void:
	if not running:
		return
	if not is_instance_valid(source) or not source.alive:
		stop("servant_died")
		return
	var dt := maxf(delta,0.0)
	elapsed += dt
	remaining -= dt
	flash = maxf(0.0,flash-dt)
	if remaining > 0.0:
		queue_redraw()
		return
	# One transition per update. In a stalled frame do not replay multiple
	# damaging pulses at the same instantaneous occupant positions.
	match phase:
		WAIT:
			_try_warning()
		WARN:
			phase = ACTIVE
			_pulse()
		ACTIVE:
			_pulse()
		RECOVER:
			phase = WAIT
			remaining = rest_seconds
			native_release_times.append(elapsed)
			native_release_points.append(source.position)
			active_lane = -1
			flash = 0.0
			_release()
	queue_redraw()

func _try_warning() -> void:
	if not source.combat_started or source.attack_animating or source.hit_stop_time > 0.0:
		return
	active_lane = next_lane
	next_lane = 1-next_lane
	prior_combat_started = source.combat_started
	source.combat_started = false
	source.visual_moving = false
	held = true
	phase = WARN
	remaining = WARNING_SECONDS
	cycle_pulses = 0
	warnings += 1
	warning_points.append(source.position)
	active_cycle = {"lane":active_lane,"warning_time":elapsed,"status":"warning","reason":"","pulses":[]}
	cycles.append(active_cycle)

func _pulse() -> void:
	# Count actual pulse starts even if the first contact ends the battle.
	# Keep the dictionary reference when stop() synchronously clears ownership.
	var cycle := active_cycle
	var record := {"index":cycle_pulses,"time":elapsed,"victims":[],"safe":[]}
	cycle.pulses.append(record)
	cycle.status = "active"
	cycle_pulses += 1
	pulses += 1
	flash = 0.18
	remaining = PULSE_INTERVAL
	for actor in participants:
		if not running:
			break
		if not is_instance_valid(actor) or not actor.alive or actor.team != 0 or not actor.combat_started:
			continue
		var specimen := {"role":actor.visual_role,"position":[actor.position.x,actor.position.y],"loss":0.0}
		if not contains(actor.position):
			record.safe.append(specimen)
			continue
		var before := actor.hp
		actor.take_damage(source.damage*DAMAGE_FACTOR,source.visual_role,source.global_position,source)
		var loss := before-actor.hp
		specimen.loss = loss
		record.victims.append(specimen)
		hits += 1
		damage_dealt += loss
	if record.victims.is_empty():
		empty_pulses += 1
	if not running:
		return
	if cycle_pulses == PULSE_COUNT:
		cycle.status = "completed"
		completed += 1
		active_cycle = {}
		phase = RECOVER
		remaining = RECOVERY_SECONDS
		# Channel is over. Continue holding source through recovery, then
		# suppress an immediate ordinary strike on release.

func _release() -> void:
	if not held:
		return
	if is_instance_valid(source) and source.alive:
		source.combat_started = prior_combat_started
		source.target = null
		source.attack_cooldown = maxf(source.attack_cooldown,source.attack_interval)
	held = false

func _draw() -> void:
	if not enabled or not is_instance_valid(source) or not source.alive:
		return
	if not running:
		# Preview the deterministic first band in the actual planning view.
		# No damage and no active VFX before Start.
		if not started:
			var preview := lane_rect(next_lane)
			draw_rect(preview,Color(0.92,0.67,0.31,0.065))
			draw_rect(preview,Color(0.92,0.67,0.31,0.4),false,1.0)
		return
	if phase != WARN and phase != ACTIVE and not (phase == RECOVER and flash > 0.0):
		return
	var band := lane_rect(active_lane)
	var fill := Color(0.93,0.62,0.27,0.15) if phase == WARN else Color(1.0,0.45,0.18,0.26 if flash > 0.0 else 0.13)
	draw_rect(band,fill)
	# Boundary + regular short marks are readable without relying on colour.
	draw_rect(band,Color(1.0,0.78,0.4,0.85),false,2.0)
	for i in range(0,int(band.size.x),48):
		var x := band.position.x+float(i)
		draw_line(Vector2(x,band.position.y),Vector2(x+8.0,band.position.y+8.0),Color(1.0,0.78,0.4,0.8),2.0)
		draw_line(Vector2(x,band.end.y),Vector2(x+8.0,band.end.y-8.0),Color(1.0,0.78,0.4,0.8),2.0)
