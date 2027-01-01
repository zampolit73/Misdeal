extends Node
## Local clock for live combat only. Keep the original 60 Hz ordering even
## when two combat updates land in one display frame. Never scale SceneTree.
const SPEED_CONTROL := preload("res://scripts/battle/battle_speed_control.gd")
const STEP := 1.0 / 60.0
const PACE := 0.65
const SPEEDS := [1.0, 1.5, 2.0]
const CHOICE := &"battle_speed_index"
var battle: Control
var selector: SPEED_CONTROL
var speed_index := 0
var engaged := false
var active := false
var ticks := 0
var _carry := 0.0
var _actors: Array[Node] = []
var _before: Array[Node] = []
var _after: Array[Node] = []
var _modes := {}
var _tweens: Array[Tween] = []

func bind(host: Control) -> void:
	battle = host
	process_priority = -5
	set_process(false)
	speed_index = clampi(int(RunState.get_meta(CHOICE, 0)), 0, SPEEDS.size() - 1)
	selector = SPEED_CONTROL.new()
	add_child(selector)
	selector.setup(speed_index, select_speed)

func select_speed(index: int) -> void:
	if index < 0 or index >= SPEEDS.size():
		return
	speed_index = index
	RunState.set_meta(CHOICE, index)
	selector.buttons[index].button_pressed = true
	_retime()

func rate() -> float:
	return PACE * SPEEDS[speed_index] if engaged else 1.0

func start_wave() -> void:
	# Isolated fixtures that already drive their own steps retain ownership.
	if active or not battle.is_processing():
		return
	active = true
	engaged = false
	_carry = 0.0
	battle.set_process(false)
	battle.units_layer.set_meta(&"combat_tempo", self)
	_take(battle.guard_fx, _before)
	_take(battle._readability_fx, _before)
	for actor in battle.units:
		register_actor(actor)
	for controller in [battle.shepherd_whistle_controller, battle.last_rite_controller,
			battle.laboratory_hazards_controller, battle.thread_tether_controller,
			battle.black_crossing_surge_controller, battle.black_lantern_light_controller,
			battle.court_verdict_controller, battle.bones_fx]:
		_take(controller, _after)
	selector.show()
	set_process(true)

func register_actor(actor: Node) -> void:
	if not active or not actor.is_processing():
		return
	actor.set_process(false)
	_actors.append(actor)
	if not actor.diagnostic_attack.is_connected(_contact):
		actor.diagnostic_attack.connect(_contact)
	for fx in [actor.knight_contact, actor.ranger_fx, actor.mage_fx]:
		_take(fx, _before)

# Layers can turn their own processing on/off as marks appear and expire.
# Preserve that flag, suppress only automatic dispatch while we own the clock.
func _take(node: Node, group: Array[Node]) -> void:
	if is_instance_valid(node) and not _modes.has(node):
		_modes[node] = node.process_mode
		node.process_mode = Node.PROCESS_MODE_DISABLED
		group.append(node)

func _contact(_source: Node, _victim: Node) -> void:
	if active and not engaged:
		engaged = true
		_retime()

func track(tween: Tween) -> void:
	tween.set_speed_scale(rate())
	_tweens.append(tween)
	if _tweens.size() > 64:
		_retime()

func _retime() -> void:
	for i in range(_tweens.size() - 1, -1, -1):
		if _tweens[i].is_valid():
			_tweens[i].set_speed_scale(rate())
		else:
			_tweens.remove_at(i)

func _process(delta: float) -> void:
	# Keep fractional time on a speed change. Re-evaluate on first contact.
	var remaining := minf(delta, 0.25)
	while active and remaining > 0.0:
		var required := (STEP - _carry) / rate()
		if remaining + 1e-9 < required:
			_carry += remaining * rate()
			return
		remaining -= required
		_carry = 0.0
		_step()

func _step() -> void:
	ticks += 1
	for actor in _actors:
		if is_instance_valid(actor):
			actor.combat_step = ticks
	_advance_layers(_before)
	var count := _actors.size()
	# Dispatch through the scene so Act II objectives and role effects run too.
	battle._process(STEP)
	for i in count:
		if not active:
			return
		var actor := _actors[i]
		if is_instance_valid(actor) and not actor.is_queued_for_deletion():
			actor._process(STEP)
	_advance_layers(_after)

func _advance_layers(group: Array[Node]) -> void:
	for node in group:
		if not active:
			return
		if is_instance_valid(node) and node.is_processing():
			node._process(STEP)

func stop_wave() -> void:
	if not active:
		return
	active = false
	set_process(false)
	selector.hide()
	battle.units_layer.remove_meta(&"combat_tempo")
	for actor in _actors:
		if is_instance_valid(actor):
			actor.combat_step = -1
			actor.diagnostic_attack.disconnect(_contact)
			actor.set_process(true)
	for layer in _modes:
		if is_instance_valid(layer):
			layer.process_mode = _modes[layer]
	_actors.clear()
	_modes.clear()
	_before.clear()
	_after.clear()
	_tweens.clear()
	battle.set_process(true)
