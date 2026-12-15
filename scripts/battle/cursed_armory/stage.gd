extends "res://scripts/dev/combat_diversity_armory_arena_battle.gd"
## Project the floor and synchronize the actors, shadows, feedback and hit effects.
## BattleUnit owns all simulation positions, stats, targeting and clocks.

var smith: BattleUnit
const FOCUS := Vector2(640, 360)
var view := Transform2D.IDENTITY
var strikes: Dictionary = {}
var impacts: Dictionary = {}
var _sweep_at := -10.0

const HEROES := ["knight", "ranger", "mage"]
const SLIDE := {"crypt_guard":20.0, "bone_bailiff":30.0, "bone_thrall":43.0}
var falls := {}
var contacts := {}
var targets := {}
var _ink: Node2D

func _ready() -> void:
	super._ready()
	if not directional_ready:
		return
	for actor: BattleUnit in units:
		if actor.team == 1 and actor.visual_role == "bone_bailiff":
			smith = actor
		actor.diagnostic_attack.connect(_on_attack)
		actor.diagnostic_damage.connect(_on_hit)
	armory_hazard.sweep_resolving.connect(_on_sweep)
	armory_hazard.sweep_damage.connect(_on_sweep_hit)
	# Godot writes its normal Node2D transforms during movement and tweens.
	# Submit our *drawing* transform after those writes, even on a paused redraw.
	RenderingServer.frame_pre_draw.connect(_submit_actors)
	_ink = Node2D.new()
	_ink.name = "ArmoryContact"
	_ink.z_index = 2060
	units_layer.add_child(_ink)
	_ink.draw.connect(_draw_contact)

func _exit_tree() -> void:
	if RenderingServer.frame_pre_draw.is_connected(_submit_actors):
		RenderingServer.frame_pre_draw.disconnect(_submit_actors)
	super._exit_tree()

func _select_armorer_pose(attacker: BattleUnit, victim: BattleUnit) -> void:
	attacker.select_qa_attack_variant(DIRECTIONAL.choose(display_point(attacker),display_point(victim)))

func _choreography_on_attack(actor: BattleUnit, _victim: BattleUnit) -> void:
	strikes[actor] = combat_elapsed
	impacts.erase(actor)

func _choreography_on_hit(actor: BattleUnit, victim: BattleUnit, loss: float) -> void:
	if loss > 0.0 and victim.alive:
		impacts[victim] = {"at":combat_elapsed, "source":actor, "heavy":loss >= 18.0}

func _on_sweep() -> void:
	_sweep_at = combat_elapsed

func _on_sweep_hit(victim: BattleUnit, loss: float) -> void:
	_on_hit(armory_hazard.source, victim, loss)

func _process(delta: float) -> void:
	super._process(delta)
	if not combat_live or battle_finished or not directional_ready:
		return
	# Ease into the arena depth. Turn the sight line only as the formations
	# converge. All actors and the sector receive the exact same linear map.
	var weight := smoothstep(0.0, 2.15, combat_elapsed)
	var left := INF
	var right := -INF
	for u: BattleUnit in units:
		if is_instance_valid(u):
			left = minf(left,u.position.x)
			right = maxf(right,u.position.x)
	var angle := 0.49 * weight * (1.0 - smoothstep(220,450,right - left))
	var basis := Transform2D(Vector2(1.0 + 0.19*weight, -angle), Vector2(0.99*weight, 1.0 + 0.92*weight), Vector2.ZERO)
	basis.origin = FOCUS - basis * FOCUS - Vector2(0, 30*weight)
	# Keep extreme legal deployments on the painted floor by reducing
	# the projection as a whole. Never clamp just one projected actor.
	var limit := Vector2.ONE
	for u: BattleUnit in units:
		if not is_instance_valid(u):
			continue
		var shift := basis * u.position - u.position
		for axis in [0,1]:
			if absf(shift[axis]) > 0.01:
				var edge := Vector2(1160,452) if shift[axis] > 0 else Vector2(80,213)
				limit[axis] = minf(limit[axis],clampf((edge[axis]-u.position[axis])/shift[axis],0.0,1.0))
	basis.x = Vector2.RIGHT + (basis.x - Vector2.RIGHT) * limit
	basis.y = Vector2.DOWN + (basis.y - Vector2.DOWN) * limit
	basis.origin *= limit
	view = basis
	armory_hazard.floor_view = view

func _choreography_display_point(actor: BattleUnit) -> Vector2:
	return view * actor.position

func _submit_actors() -> void:
	if view == Transform2D.IDENTITY:
		return
	for actor: BattleUnit in units:
		if not is_instance_valid(actor) or not actor.is_inside_tree():
			continue
		var draw := actor.transform
		draw.origin = display_point(actor)
		RenderingServer.canvas_item_set_transform(actor.get_canvas_item(), draw)
		RenderingServer.canvas_item_set_z_index(actor.get_canvas_item(), int(draw.origin.y))

	for child in units_layer.get_children():
		if child is Line2D and child.has_meta("armory_origin"):
			var origin: Vector2 = child.get_meta("armory_origin")
			var transform_2d: Transform2D = child.transform
			transform_2d.origin += _effect_point(child, origin) - origin
			RenderingServer.canvas_item_set_transform(child.get_canvas_item(), transform_2d)

func _choreography_pose(actor: BattleUnit) -> void:
	var sprite := actor.art_sprite
	var role := actor.visual_role
	sprite.offset = Vector2.ZERO
	actor.rim_sprite.offset = Vector2.ZERO
	if not actor.alive or actor.sprite_frames == null:
		return
	var side := -1.0 if sprite.flip_h else 1.0
	var travel := 0.0
	var pose := -1
	var held: bool = actor == armory_hazard.source and armory_hazard.held
	# Authoritative sweep contacts only.
	if held and armory_hazard.phase == SWEEP.WARN:
		travel = -side * 4.0 * smoothstep(0.0, 0.8, SWEEP.WARNING_SECONDS - armory_hazard.remaining)
	elif held and combat_elapsed - _sweep_at < 0.24:
		travel = side * 6.0 * (1.0 - smoothstep(0.055,0.24,combat_elapsed - _sweep_at))
	elif impacts.has(actor) and actor.frame_state == "hit":
		var impact: Dictionary = impacts[actor]
		var t: float = combat_elapsed - impact.at
		var incoming: BattleUnit = impact.source
		if is_instance_valid(incoming) and t < 0.22:
			var angle := display_point(incoming).direction_to(display_point(actor))
			var distance := 5.0 if impact.heavy else 3.0
			travel = angle.x * distance * (1.0 - smoothstep(0.04,0.22,t))
	elif not held and strikes.has(actor) and actor.frame_state == "attack":
		var elapsed: float = combat_elapsed - strikes[actor]
		if role == "mage":
			# The bright release is followed by two painted lowering poses.
			pose = 2 if elapsed < 0.085 else (3 if elapsed < 0.16 else (4 if elapsed < 0.24 else 5))
		elif role == "ranger":
			pose = 4 if elapsed < 0.085 else (5 if elapsed < 0.18 else 0)
		elif role in ["knight","bone_bailiff","bone_thrall"]:
			var weight := 6.0 if role == "bone_bailiff" else 4.0
			travel = side * weight * (1.0 - smoothstep(0.05,0.21,elapsed))
	elif not held and actor.combat_started and actor.frame_state in ["walk","idle"] and actor.hit_stop_time <= 0.0:
		# Use the first painted draw pose before the existing two-stage aim.
		if is_instance_valid(actor.target) and actor.target.alive:
			var gap := actor.position.distance_to(actor.target.position) - actor.attack_range - actor.target.body_radius
			if role in ["mage","ranger"] and actor.attack_cooldown <= 0.0 and gap > 0.0 and gap < 27.0 and actor.visual_moving:
				pose = (1 if gap < 14.0 else 0) if role == "mage" else (3 if gap < 9.0 else (2 if gap < 18.0 else 1))
			elif role == "ranger" and gap <= 0.0 and actor.attack_cooldown > 0.22 and actor.attack_cooldown < 0.32:
				pose = 1
	if pose >= 0 and actor.sprite_frames.get_frame_count("attack") == 6:
		sprite.texture = actor.sprite_frames.get_frame_texture("attack", pose)
		actor._sync_rim_visual()
	if absf(travel) >= 0.5:
		sprite.offset.x = roundf(travel) / sprite.scale.x
		actor.rim_sprite.offset.x = sprite.offset.x

func _pose_actors() -> void:
	for actor: BattleUnit in units:
		if is_instance_valid(actor):
			_pose(actor)

func _layout_unit_captions() -> void:
	if view == Transform2D.IDENTITY:
		super._layout_unit_captions()
		return
	_pose_actors()
	var visible_actors: Array[BattleUnit] = []
	var soles := {}
	var occupied: Array[Rect2] = []
	for actor: BattleUnit in units:
		if not is_instance_valid(actor):
			continue
		if not actor.alive:
			continue
		visible_actors.append(actor)
		var sprite := actor.art_sprite
		var rect := _painted_rect(sprite.texture)
		if sprite.flip_h:
			rect.position.x = sprite.texture.get_size().x - rect.end.x
		rect.position += sprite.get_rect().position
		var ink := sprite.global_transform * rect
		ink.position += display_point(actor) - actor.position
		occupied.append(ink)
		soles[actor] = Vector2(actor.global_position.x + display_point(actor).x - actor.position.x, ink.end.y)
	visible_actors.sort_custom(func(a: BattleUnit, b: BattleUnit) -> bool: return display_point(a).y < display_point(b).y)
	for actor in visible_actors:
		var shift := display_point(actor) - actor.position
		var hp := actor.health_bar
		if hp.is_visible_in_tree():
			var pad := Vector2(15,5)
			var chosen := _readout_rect(actor.global_position + shift + actor.health_bar_anchor - pad, hp.size + Vector2(15,10), occupied, true)
			actor.place_health_readout(chosen.position + pad - shift)
			occupied.append(chosen)
	for actor in visible_actors:
		var label := actor.name_label
		if label.is_visible_in_tree():
			var shift := display_point(actor) - actor.position
			var extent := _name_readout_extent(label)
			var chosen := _name_by_feet(soles[actor],extent,occupied)
			label.size = extent
			label.global_position = chosen.position - shift
			occupied.append(chosen)
	_project_effects()
	_layout_projected_floats(occupied)
	if combat_live and not battle_finished and (jack_occlusion_enabled or jack_occlusion_probe):
		_jack_occlusion.update(units,units_layer,jack_occlusion_enabled,view)
	else:
		_jack_occlusion.clear()

# The oblique view can put boots below the default readout band. In this
# scene the floor remains clear below them. Search nearby, including the
# two sides, before considering a lane above the party.
func _name_by_feet(foot: Vector2, extent: Vector2, occupied: Array[Rect2]) -> Rect2:
	var area := Rect2(8,145,1264,493)
	var anchor := (foot + Vector2(-extent.x * 0.5,4.0)).round()
	var best := Rect2(anchor,extent)
	var cost := INF
	for dy in [0, 26, -26, 52, -52, 78, -78, 104, -104, 130]:
		if dy * dy >= cost:
			continue
		for dx in [0, -20, 20, -40, 40, -60, 60, -80, 80, -100, 100, -120, 120, -140, 140]:
			var distance := float(dx * dx + dy * dy)
			if distance >= cost:
				break
			var candidate := Rect2(anchor + Vector2(dx,dy),extent)
			if _float_lane_clear(candidate,area,occupied):
				cost = distance
				best = candidate
	if cost == INF:
		return _readout_rect(anchor,extent,occupied,false)
	return best

func _layout_projected_floats(occupied: Array[Rect2]) -> void:
	var area := Rect2(8,145,1264,411)
	for node in get_tree().get_nodes_in_group("combat_float_readouts"):
		var label := node as Label
		if not label or label.get_parent().get_parent() != units_layer:
			continue
		var anchor := label.get_parent() as Node2D
		var origin: Vector2 = anchor.get_meta("armory_origin",anchor.position)
		var ideal := anchor.global_position + (_effect_point(anchor, origin) - origin) - Vector2(label.size.x * 0.5,label.size.y)
		var chosen := Rect2(ideal + label.get_meta("lane_offset",Vector2.ZERO),label.size)
		if not _float_lane_clear(chosen,area,occupied):
			chosen = _readout_rect(ideal,label.size,occupied,true)
		label.global_position = chosen.position
		label.set_meta("lane_offset",chosen.position - ideal)
		occupied.append(chosen)

func _effect_point(_node: Node2D, origin: Vector2) -> Vector2:
	return view * origin

func _choreography_project_effects() -> void:
	# Detached numbers keep their original rises. Shift their labels after
	# measuring the motion anchor against the same floor as the actor.
	for child in units_layer.get_children():
		if child is Line2D and child.get_point_count() > 0:
			if not child.has_meta("armory_origin"):
				var origin: Vector2 = child.position if child.z_index == 2040 else child.points[0]
				origin.y += 10.0 if child.z_index == 2040 else 18.0
				child.set_meta("armory_origin",origin)
		elif child is Node2D and child.has_node("FloatLabel"):
			if not child.has_meta("armory_origin"):
				var best := INF
				for u: BattleUnit in units:
					var distance := (u.position + Vector2(0,u.health_bar_anchor.y - 5)).distance_squared_to(child.position)
					if distance < best:
						best = distance
						child.set_meta("armory_origin",u.position)
	if not is_instance_valid(_readability_fx):
		return
	for mark: Dictionary in _readability_fx.marks:
		if not mark.has("release"):
			continue
		if not mark.has("stage_source"):
			mark.stage_source = mark.source
			mark.stage_target = mark.target
			mark.stage_release = mark.release - mark.source
		mark.source = view * Vector2(mark.stage_source)
		mark.target = view * Vector2(mark.stage_target)
		mark.release = mark.source + mark.stage_release
	_readability_fx._redraw()

func _on_attack(actor: BattleUnit, victim: BattleUnit) -> void:
	_choreography_on_attack(actor, victim)
	targets[actor] = victim

func _on_hit(actor: BattleUnit, victim: BattleUnit, loss: float) -> void:
	if loss <= 0.0 or not is_instance_valid(actor):
		return
	_choreography_on_hit(actor, victim, loss)
	# On survivors HP loss equals applied damage. A killing blow can be
	# capped by remaining HP and has its own reaction, regardless of size.
	var strong := victim.alive and loss >= maxf(18.0, victim.max_hp * 0.18)
	var bearing := display_point(actor).direction_to(display_point(victim))
	if bearing.is_zero_approx():
		bearing = Vector2.RIGHT if actor.team == 0 else Vector2.LEFT
	contacts[victim] = {"at":combat_elapsed, "direction":bearing, "strong":strong,
		"role":actor.visual_role, "lethal":not victim.alive}
	if victim.alive:
		impacts[victim].heavy = strong
	elif victim.team == 1 and SLIDE.has(victim.visual_role):
		# The art already includes a six-cel collapse. Slide the contact
		# shadow and body together along the floor, with more drag on armor.
		var planar := Vector2(bearing.x, bearing.y * 0.46)
		var delta := planar * float(SLIDE[victim.visual_role])
		var origin := display_point(victim)
		var end := (origin + delta).clamp(Vector2(72,185),Vector2(1208,478))
		falls[victim] = {"travel":end-origin,"at":combat_elapsed}

func display_point(actor: BattleUnit) -> Vector2:
	var point := _choreography_display_point(actor)
	if not actor.alive and falls.has(actor):
		# The death animation clock also runs after the final result.
		var t := clampf(actor.frame_time / 0.38, 0.0, 1.0)
		point += (Vector2(falls[actor].travel) * (t * (2.0 - t))).round()
	return point

func _pose(actor: BattleUnit) -> void:
	_choreography_pose(actor)
	if not actor.alive or actor.sprite_frames == null or not combat_live or battle_finished:
		return
	var role := actor.visual_role
	var sprite := actor.art_sprite
	var side := -1.0 if sprite.flip_h else 1.0
	var held: bool = actor == armory_hazard.source and armory_hazard.held
	var dx := 0.0
	var cel := -1
	if contacts.has(actor) and impacts.has(actor) and (actor.frame_state == "hit" or held):
		var contact: Dictionary = contacts[actor]
		var age: float = combat_elapsed - contact.at
		if age < 0.25:
			# Rise on contact, catch the weight, then settle. A held suit
			# keeps its real sweep animation even during the recoil.
			var reach := 12.0 if contact.strong else 6.0
			var ease := (0.52 + 0.48 * smoothstep(0.0,0.045,age)) * (1.0 - smoothstep(0.07,0.25,age))
			dx = contact.direction.x * reach * ease
			if held:
				dx += sprite.offset.x * sprite.scale.x
	elif held or role not in HEROES:
		return
	elif actor.frame_state == "attack" and strikes.has(actor):
		var age: float = combat_elapsed - strikes[actor]
		match role:
			"knight":
				# The tip of the blade is already extended in cels 3 and 4.
				dx = side * (7.0 + 4.0*smoothstep(0.0,0.045,age)) * (1.0-smoothstep(0.08,0.26,age))
				if age < 0.26:
					cel = 3 if age < 0.055 else (4 if age < 0.15 else 5)
			"ranger":
				cel = 4 if age < 0.11 else (5 if age < 0.23 else 0)
				dx = -side * 6.0 * (1.0-smoothstep(0.025,0.16,age))
			"mage":
				# Peak extension on release, then lower the painted staff.
				cel = 4 if age < 0.11 else (3 if age < 0.19 else (5 if age < 0.29 else 0))
				dx = side * 5.0 * (1.0-smoothstep(0.075,0.29,age))
	elif actor.combat_started and actor.frame_state in ["walk","idle"] and actor.hit_stop_time <= 0.0:
		var target := actor.target
		if not is_instance_valid(target) or not target.alive or (target.position.x-actor.position.x)*side < 0.0:
			return
		var gap := actor.position.distance_to(target.position) - actor.attack_range - target.body_radius
		var window := 0.23 if role == "knight" else 0.30
		# Cooldown only ticks in range. Approach poses remain revocable.
		var remaining := actor.attack_cooldown
		if gap > 0.0:
			if not actor.visual_moving or remaining > 0.0:
				return
			remaining = gap / maxf(actor.move_speed,1.0)
		if remaining >= window:
			return
		var progress := clampf(1.0-remaining/window,0.0,1.0)
		match role:
			"knight":
				cel = 1 if progress < 0.47 else 2
				dx = -side * 4.0 * progress
			"ranger":
				cel = 1 if progress < 0.25 else (2 if progress < 0.63 else 3)
				dx = -side * 3.0 * progress
			"mage":
				cel = 1 if progress < 0.48 else 2
				dx = -side * 3.0 * progress
	else:
		return
	if cel >= 0 and actor.sprite_frames.get_frame_count("attack") == 6:
		sprite.texture = actor.sprite_frames.get_frame_texture("attack",cel)
		actor._sync_rim_visual()
	sprite.offset.x = roundf(dx)/sprite.scale.x
	actor.rim_sprite.offset.x = sprite.offset.x

func _project_effects() -> void:
	_choreography_project_effects()
	if is_instance_valid(_ink):
		_ink.queue_redraw()

func _draw_contact() -> void:
	if not combat_live or battle_finished:
		return
	for actor: BattleUnit in contacts:
		var mark: Dictionary = contacts[actor]
		var age: float = combat_elapsed - mark.at
		if age > 0.48:
			continue
		var point := display_point(actor)
		if age < 0.15 and (mark.strong or mark.lethal):
			_draw_hit_accent(point,mark,age)
		if falls.has(actor) and age > 0.23:
			# A few low stone chips follow the falling knees, below the body.
			var ground := point + Vector2(0,BattleUnit.FLOOR_CONTACT_Y)
			var t := clampf((age-0.23)/0.25,0.0,1.0)
			for i in 5:
				var offset := Vector2((i-2)*(6.0+13.0*t),-(7+i%3*4)*4.0*t*(1.0-t))
				var p := (ground+offset).round()
				_ink.draw_rect(Rect2(p,Vector2(4,2)),Color(0.80,0.66,0.48,0.95*(1.0-t)))
	# The existing Knight contact texture carries the blade. Its small
	# trailing edge follows the painted tip and disappears before recovery.
	for actor: BattleUnit in strikes:
		if actor.visual_role != "knight" or not actor.alive or actor.frame_state != "attack":
			continue
		var age: float = combat_elapsed - strikes[actor]
		if age >= 0.105 or not targets.has(actor):
			continue
		var victim: BattleUnit = targets[actor]
		if not contacts.has(victim) or contacts[victim].at != strikes[actor] or contacts[victim].role != "knight":
			continue
		var s := actor.art_sprite
		var side := -1.0 if s.flip_h else 1.0
		var tip := _knight_edge(actor,side,age)
		var f := age/0.105
		var tail := tip + Vector2(-side*13,-38)*(1.0-f)
		var middle := tip + Vector2(-side*2,-20)*(1.0-f)
		_chip(tail,middle,1.4,Color(0.78,0.72,0.61,0.48*(1.0-f)))
		_chip(middle,tip,2.3,Color(1.0,0.88,0.68,0.88*(1.0-f)))

func _draw_hit_accent(point: Vector2, mark: Dictionary, age: float) -> void:
	var bearing: Vector2 = mark.direction
	# A local broken glint complements the existing arrow or spell.
	var at := (point + Vector2(0,-18) - bearing*13.0).round()
	var tint := Color("f7bd70") if mark.role != "mage" else Color("cea4ff")
	var f := age/0.15
	for i in 4:
		var ray := Vector2.from_angle(0.35 + i*PI*0.5)
		var head := at + ray * ((1.0-f) * (16.0 if i%2 == 0 else 10.0) + 8.0)
		var base := at + ray * (3.0 + f*5.0)
		_chip(base,head,2.6*(1.0-f),Color(tint,1.0-f))
	if f < 0.38:
		_ink.draw_rect(Rect2(at-Vector2(2,2),Vector2(5,5)),Color("fff3cd"))

func _knight_edge(actor: BattleUnit, side: float, age: float) -> Vector2:
	var s := actor.art_sprite
	return display_point(actor)+s.position+s.offset*s.scale+Vector2(side*40.0,6.0 if age < 0.055 else 2.0)*s.scale

func _chip(start: Vector2, end: Vector2, width: float, color: Color) -> void:
	if width < 0.6 or start.distance_squared_to(end) < 4.0:
		return
	var normal := start.direction_to(end).orthogonal()*width
	_ink.draw_colored_polygon(PackedVector2Array([start+normal,start-normal,end]),color)
