extends "res://scripts/dev/combat_diversity_hazard.gd"
## A: ordinary only. B: exact legacy supplemental bolt. C: same bolt,
## but the crew owns either its committed special or native combat.
var variant := "a"
var held := false
var previous_combat_started := false
var elapsed := 0.0
var ordinary_hits := 0
var ordinary_damage := 0.0
var ordinary_during_hold := 0
var bolt_damage := 0.0
var cycles: Array[Dictionary] = []
var active_cycle: Dictionary = {}

func configure(mode: String, arena: Rect2, actors: Array[BattleUnit], enable_link := false) -> void:
	super.configure(mode,arena,actors,enable_link)
	source.diagnostic_damage.connect(_observe_ordinary)
	if variant == "c":
		source.died.connect(_source_died)

func start() -> void:
	if variant != "a":
		super.start()

func advance(delta: float) -> void:
	if running:
		elapsed += maxf(0.0,delta)
	super.advance(delta)

func _warning_started() -> void:
	var lane := _lane_rect()
	active_cycle = {"warning_time":elapsed,"resolve_time":-1.0,"release_time":-1.0,
		"lane":[lane.position.x,lane.position.y,lane.size.x,lane.size.y],
		"lock":[locked_point.x,locked_point.y],"status":"warning","contacts":[],"safe":[]}
	cycles.append(active_cycle)
	if variant == "c":
		previous_combat_started = source.combat_started
		source.combat_started = false
		source.visual_moving = false
		held = true

func _resolve() -> void:
	active_cycle.resolve_time = elapsed
	active_cycle.status = "resolved"
	for actor: BattleUnit in participants:
		if is_instance_valid(actor) and actor.team == 0 and actor.alive and actor.combat_started and not contains(actor.position):
			active_cycle.safe.append({"role":actor.visual_role,"point":[actor.position.x,actor.position.y]})
	super._resolve()

func _battery_hit(actor: BattleUnit) -> void:
	# Keep the live cycle reference even if the lethal hit ends the battle
	# synchronously, clearing active_cycle in stop().
	var cycle := active_cycle
	var point := actor.position
	var before := actor.hp
	super._battery_hit(actor)
	var loss := before-actor.hp
	cycle.contacts.append({"role":actor.visual_role,"point":[point.x,point.y],"loss":loss})
	bolt_damage += loss

func _recovery_finished() -> void:
	if not active_cycle.is_empty():
		active_cycle.release_time = elapsed
	_release_crew(true)
	active_cycle = {}

func _release_crew(after_bolt: bool) -> void:
	if held and is_instance_valid(source) and source.alive:
		source.combat_started = previous_combat_started
		if after_bolt:
			# The bolt consumes an attack opportunity, not an extra free arrow.
			source.attack_cooldown = maxf(source.attack_cooldown,source.attack_interval)
	held = false

func _source_died(_actor: BattleUnit) -> void:
	stop()

func stop() -> void:
	if running and phase == WARN:
		active_cycle.status = "cancelled"
	_release_crew(false)
	active_cycle = {}
	super.stop()

func _observe_ordinary(_attacker: BattleUnit, _victim: BattleUnit, loss: float) -> void:
	if loss > 0.0:
		ordinary_hits += 1
		ordinary_damage += loss
		if held:
			ordinary_during_hold += 1
