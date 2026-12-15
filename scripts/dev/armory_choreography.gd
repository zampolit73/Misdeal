extends "res://scripts/dev/armory_link_trial.gd"
## F6 only. Oblique view of the same floor, with upright, unscaled sprites.
## No simulation position, order, timer, hit test or gameplay RNG is written.
const FOCUS := Vector2(640, 360)
var view := Transform2D.IDENTITY
var strikes: Dictionary = {}
var impacts: Dictionary = {}
var posed := 0
var reactions := 0
var _sweep_at := -10.0

func _ready() -> void:
	super._ready()
	if not directional_ready:
		return
	deal_label.text = "C · ДВИЖЕНИЕ В БОЮ"
	HUD.fit_battle_progress(deal_label)
	for actor: BattleUnit in units:
		actor.diagnostic_attack.connect(_on_attack)
		actor.diagnostic_damage.connect(_on_hit)
	armory_hazard.sweep_resolving.connect(_on_sweep)
	armory_hazard.sweep_damage.connect(_on_sweep_hit)
	# Godot writes its normal Node2D transforms during movement and tweens.
	# Submit our *drawing* transform after those writes, even on a paused redraw.
	RenderingServer.frame_pre_draw.connect(_submit_actors)

func _exit_tree() -> void:
	if RenderingServer.frame_pre_draw.is_connected(_submit_actors):
		RenderingServer.frame_pre_draw.disconnect(_submit_actors)
	super._exit_tree()

func _select_armorer_pose(attacker: BattleUnit, victim: BattleUnit) -> void:
	attacker.select_qa_attack_variant(DIRECTIONAL.choose(display_point(attacker),display_point(victim)))

func _on_attack(actor: BattleUnit, _victim: BattleUnit) -> void:
	strikes[actor] = combat_elapsed
	impacts.erase(actor)

func _on_hit(actor: BattleUnit, victim: BattleUnit, loss: float) -> void:
	if loss > 0.0 and victim.alive:
		impacts[victim] = {"at":combat_elapsed, "source":actor, "heavy":loss >= 18.0}
		reactions += 1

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

func display_point(actor: BattleUnit) -> Vector2:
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

func _pose(actor: BattleUnit) -> void:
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
	# Authoritative sweep contacts only. A broken link cannot produce a thrust.
	if held and armory_hazard.phase == LINK.WARN:
		travel = -side * 4.0 * smoothstep(0.0, 0.8, LINK.WARNING_SECONDS - armory_hazard.remaining)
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
		posed += 1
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

func _project_effects() -> void:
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
