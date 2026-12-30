class_name ThreadTetherController
extends Node2D

# D153 encounter-only mechanic. No edits to global BattleUnit damage handling.
# A live skeletal puppeteer protects nearby bone marionettes with visible threads.
const LINK_RADIUS := 285.0
const LINK_DAMAGE_MULTIPLIER := 0.68

var puppeteer: BattleUnit
var marionettes: Array[BattleUnit] = []
var base_multiplier_by_id: Dictionary = {}
var linked_by_id: Dictionary = {}
var loft: Node2D
var front: BattleUnit
var shift := Vector2.ZERO
var running := false
var connections_made := 0
var connections_broken := 0
var master_death_breaks := 0


func _ready() -> void:
	set_process(false)
	z_index = 1250


func configure(master_unit: BattleUnit, puppet_units: Array[BattleUnit]) -> void:
	stop_threads()
	puppeteer = master_unit
	marionettes = puppet_units.duplicate()
	base_multiplier_by_id.clear()
	linked_by_id.clear()
	for puppet in marionettes:
		if not is_instance_valid(puppet):
			continue
		var key: int = puppet.get_instance_id()
		base_multiplier_by_id[key] = puppet.damage_taken_multiplier
		linked_by_id[key] = false
	if is_instance_valid(puppeteer) and not puppeteer.died.is_connected(_on_master_died):
		puppeteer.died.connect(_on_master_died)


func bind_stage(rig: Node2D, formation: int) -> void:
	loft = rig
	if is_instance_valid(loft):
		loft.controller = self
	if formation == 0 and marionettes.size() == 2:
		front = marionettes[0]
		project_cast(0.0)


func project_cast(seconds: float) -> void:
	if not is_instance_valid(front):
		return
	# The entire unit canvas carries its shadow, name and bar. Physics stays authoritative.
	shift.x = -146.0 * (1.0 - smoothstep(0.0, 1.35, seconds))
	var pose := front.transform
	pose.origin += shift
	RenderingServer.canvas_item_set_transform(front.get_canvas_item(), pose)
	if seconds >= 1.35:
		front = null


func start_threads() -> void:
	if not is_instance_valid(puppeteer) or not puppeteer.alive:
		return
	running = true
	refresh_links()
	set_process(true)


func stop_threads() -> void:
	running = false
	for puppet in marionettes:
		if is_instance_valid(puppet):
			var key: int = puppet.get_instance_id()
			if bool(linked_by_id.get(key, false)):
				puppet.damage_taken_multiplier = float(base_multiplier_by_id.get(key, 1.0))
				linked_by_id[key] = false
	set_process(false)
	queue_redraw()


func _process(_delta: float) -> void:
	refresh_links()


func refresh_links() -> void:
	if not running:
		return
	var master_active: bool = is_instance_valid(puppeteer) and puppeteer.alive
	for puppet in marionettes:
		if not is_instance_valid(puppet):
			continue
		var key: int = puppet.get_instance_id()
		var close_enough: bool = master_active and puppet.alive and puppet.global_position.distance_squared_to(puppeteer.global_position) <= LINK_RADIUS * LINK_RADIUS
		var was_linked: bool = bool(linked_by_id.get(key, false))
		if close_enough == was_linked:
			continue
		if close_enough:
			puppet.damage_taken_multiplier = float(base_multiplier_by_id.get(key, 1.0)) * LINK_DAMAGE_MULTIPLIER
			linked_by_id[key] = true
			connections_made += 1
		else:
			puppet.damage_taken_multiplier = float(base_multiplier_by_id.get(key, 1.0))
			linked_by_id[key] = false
			connections_broken += 1
	queue_redraw()


func _on_master_died(dead: BattleUnit) -> void:
	if dead != puppeteer or not running:
		return
	master_death_breaks += 1
	# Restores all linked minions immediately, not after their next frame.
	stop_threads()


func is_linked(puppet: BattleUnit) -> bool:
	if not is_instance_valid(puppet):
		return false
	return bool(linked_by_id.get(puppet.get_instance_id(), false))


func _draw() -> void:
	if not running or not is_instance_valid(puppeteer) or not puppeteer.alive:
		return
	var origin: Vector2 = to_local(puppeteer.global_position + Vector2(0.0, -56.0))
	for puppet in marionettes:
		if not is_linked(puppet) or not puppet.alive:
			continue
		var destination: Vector2 = to_local(puppet.global_position + Vector2(0.0, -47.0))
		if puppet == front:
			destination += shift
		if is_instance_valid(loft) and loft.visible:
			_draw_cord(origin, destination, 0.0 if puppet == marionettes[0] else PI)
			continue
		draw_line(origin, destination, Color(0.14, 0.08, 0.05, 0.91), 4.0, false)
		draw_line(origin, destination, Color(0.78, 0.76, 0.53, 0.93), 1.6, false)
		draw_circle(destination, 3.0, Color(0.90, 0.76, 0.49, 0.94))


func _draw_cord(a: Vector2, b: Vector2, phase: float) -> void:
	var span := a.distance_to(b)
	if span < 1.0:
		return
	var t: float = loft.clock
	var lift := 6.0 + minf(26.0, 0.14*span)
	var bend := Vector2.UP * minf(lift, span*0.38)
	var wave := 2.8*sin(phase + t*6.5)
	var path := PackedVector2Array()
	for j in 21:
		var f := j / 20.0
		var v := 4.0*f*(1.0-f)
		path.append(a.lerp(b, f) + v*(bend + Vector2(0,wave*sin(6.0*f+phase-t*2.0))))
	draw_polyline(path, Color("25101bec"), 4.6, true)
	draw_polyline(path, Color("c28245"), 2.4, true)
	draw_polyline(path, Color("ffdfa4"), 1.15, true)
	for idx in [5, 15]:
		draw_circle(path[idx], 2.8, Color("43232a"))
		draw_circle(path[idx], 1.7, Color("e9ad65"))
	var k := fposmod(t*0.72 + phase*0.18, 1.0)*19.0
	var glint := path[int(k)].lerp(path[int(k)+1], fmod(k,1.0))
	draw_circle(glint, 4.4, Color("ffa34d42"))
	draw_circle(glint, 1.95, Color("fff4c6"))
	draw_circle(b, 4.4, Color("311c21"))
	draw_circle(b, 3.0, Color("eab261"))
	draw_circle(b, 1.25, Color("fff2bb"))
