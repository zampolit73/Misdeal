extends SceneTree
## Actual same-mechanics F6 battles. Art only; not native framebuffer QA.
const HUB := "res://scenes/dev/qa_hub.tscn"
const PRESETS := preload("res://scripts/battle/planning/battle_plan_presets.gd")
const PLATES := "res://assets/pixel/battle/arenas/qa_combat_diversity_kennels/"
const PARTY := ["knight","ranger","mage"]
var entries := {}
var state: Node
var session: Node
var save: GDScript
var checks := 0
var failures := 0
var cases := 0
var matched := 0

func _initialize() -> void:
	_run.call_deferred()

func _frame() -> void:
	await process_frame
	if DisplayServer.get_name() == "headless":
		RenderingServer.frame_post_draw.emit()

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("DIVERSITY17: "+message)

func _wait_scene(path: String) -> Node:
	for frame in range(180):
		await _frame()
		if is_instance_valid(current_scene) and current_scene.scene_file_path == path:
			await _frame()
			return current_scene
	return null

func _actors(b: Control) -> Array[Dictionary]:
	var snapshots: Array[Dictionary] = []
	for u: BattleUnit in b.units:
		snapshots.append({"team":u.team,"role":u.visual_role,"hp":u.hp,"max_hp":u.max_hp,
			"damage":u.damage,"interval":u.attack_interval,"range":u.attack_range,"min_range":u.minimum_range,"speed":u.move_speed,
			"position":[u.position.x,u.position.y]})
	return snapshots

# Exact actor source frames and transforms for optional diagnostic composite.
# This does not capture HUD, shaders, particles, renderer or animations.
func _capture(b: Control, variant: String, formation: int, policy: String) -> void:
	var dir := OS.get_environment("MISDEAL_KENNELS_CAPTURE_DIR")
	if dir.is_empty() or variant == "base":
		return
	DirAccess.make_dir_recursive_absolute(dir)
	var frames: Array[Dictionary] = []
	var prefix := variant+"_"+str(formation)+"_"+policy
	for i in range(b.units.size()):
		var u: BattleUnit = b.units[i]
		var sprite: Sprite2D = u.art_sprite
		var img := sprite.texture.get_image()
		if img == null or img.is_empty():
			continue
		var name := prefix+"_"+str(i)+".png"
		if img.save_png(dir.path_join(name)) != OK:
			continue
		var rect := sprite.get_rect()
		var origin := sprite.to_global(rect.position)
		var end := sprite.to_global(rect.end)
		frames.append({"file":name,"role":u.visual_role,"team":u.team,"origin":[origin.x,origin.y],
			"size":[end.x-origin.x,end.y-origin.y],"flip_h":sprite.flip_h,"flip_v":sprite.flip_v,
			"foot":[u.global_position.x,u.global_position.y]})
	var file := FileAccess.open(dir.path_join(prefix+".json"),FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(frames))

func _opening(b: Control, policy: String) -> void:
	var controller: Node = b.combat_plan_controller
	PRESETS.apply(controller.plans,"assault")
	var heroes: Array[BattleUnit] = []
	for actor: BattleUnit in b.units:
		if actor.team == 0 and actor.visual_role != "jack":
			heroes.append(actor)
	for i in range(heroes.size()):
		var actor := heroes[i]
		var desired := Vector2(500.0-35.0*i,350.0+35.0*(i%2))
		if policy == "spread" and heroes.size() > 1:
			desired = Vector2(265.0,398.0) if i == heroes.size()-1 else Vector2(505.0-45.0*i,345.0+45.0*(i%2))
			if i == heroes.size()-1:
				controller.plans[actor.visual_role].orders.assign([PRESETS.step("defense","nearest","time",3),PRESETS.step("assault")])
		if policy == "flank":
			var other: BattleUnit = b.kennels_tactics.hounds[1]
			var upper: bool = other.position.y < b.kennels_tactics.hounds[0].position.y
			var region: Rect2 = actor.placement_regions[0]
			var edge := region.position.y+actor.body_radius if upper else region.end.y-actor.body_radius
			desired = Vector2(500.0-42.0*i,edge+23.0*i if upper else edge-23.0*i)
			if b.enemy_formation_variant == 0:
				# From the rear the party is still moving when the second lunge
				# commits, so that lunge lands on empty ground.
				desired = Vector2(290.0-42.0*i,region.position.y+actor.body_radius+23.0*i)
			# Hunt strikes hounds on the way and ends the fight before a second
			# lunge. Assault runs past them, which these paths need.
			var order := PRESETS.step("assault","farthest")
			order.target = weakref(other)
			controller.plans[actor.visual_role].orders.assign([order])
		actor.position = actor._clamp_to_placement_regions(desired)
		_check(actor.placement_enabled and actor.position == desired,"legal actual opening "+actor.visual_role)

func _natural(variant: String, formation: int, policy: String) -> Dictionary:
	var entry: Dictionary = entries[variant].duplicate(true)
	entry.variant = formation
	seed(713)
	var launched: bool = session.launch_entry(entry, {"roles":PARTY,"gold":200,"upgrades":false,"recruitment":true})
	_check(launched, "actual F6 launch "+variant)
	if not launched:
		return {}
	var b := await _wait_scene(entry.scene) as Control
	_check(is_instance_valid(b) and is_instance_valid(b.kennels_tactics), "real Battle and tactics mounted")
	if not is_instance_valid(b):
		return {}
	var h: Node2D = b.kennels_tactics
	_check(b.enemy_formation_variant == formation and b.units.size() == 6 and h.enabled, "same trio / lunges / formation")
	_check(b.isolated_encounter_review and b.combat_plan_controller.editable() and not state.has_active_card() and save.shared.path.is_empty(), "isolated editable plan")
	_check(b.units.all(func(u: BattleUnit) -> bool: return is_instance_valid(u.art_sprite) and u.art_sprite.texture != null), "actual actor textures")
	if variant != "base":
		var plate: Texture2D = b.battle_backdrop.texture
		_check(plate != null and plate.resource_path == PLATES+variant+".webp" and plate.get_size() == Vector2(1280,720), "exact candidate texture")
		_check(b.battle_backdrop.living_profile_id.is_empty() and b.battle_backdrop.living_material == null and b.battle_backdrop.material == null, "no inherited mask/source plate")
	_opening(b,policy)
	_capture(b,variant,formation,policy)
	var start := _actors(b)
	var bounds: Rect2 = b._get_combat_bounds()
	var deployment: Rect2 = b._get_placement_regions()[0]
	b.combat_plan_controller.start_planned_battle()
	for frame in range(6000):
		await _frame()
		if b.battle_finished:
			break
	_check(b.battle_finished and not h.running and h.phase == h.WAIT and h.source == null and h.marked == null and not h.held, "natural completion / cleanup")
	_check(h.warnings == h.launches+h.cancellations and h.launches == h.contacts+h.misses+h.interrupted, "exact warning and path resolution")
	_check(not state.has_active_card() and state.cards_resolved == 0 and state.gold == 200 and save.shared.path.is_empty(), "no campaign card, reward or save")
	var mechanical := {"start":start,"bounds":[bounds.position.x,bounds.position.y,bounds.size.x,bounds.size.y],
		"deployment":[deployment.position.x,deployment.position.y,deployment.size.x,deployment.size.y],
		"end":_actors(b),"win":state.last_battle_won,"warnings":h.warnings,"launches":h.launches,
		"contacts":h.contacts,"misses":h.misses,"cancellations":h.cancellations,"interrupted":h.interrupted,
		"intercepts":h.intercepts,"lunge_hits":h.lunge_hits,"lunge_damage":h.lunge_damage,
		"ordinary_hits":h.ordinary_hits,"ordinary_damage":h.ordinary_damage,"paths":h.paths.duplicate(true),"seconds":b.combat_elapsed}
	print("DIVERSITY17_CASE "+JSON.stringify({"variant":variant,"formation":formation,"policy":policy,"mechanical":mechanical}))
	cases += 1
	session.return_to_hub()
	_check(is_instance_valid(await _wait_scene(HUB)), "back to F6 hub")
	return mechanical

func _run() -> void:
	state = root.get_node("RunState")
	save = load("res://scripts/core/run_save_service.gd")
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if not is_instance_valid(hub):
		quit(1)
		return
	session = hub.session
	for row: Dictionary in hub.get_entries():
		if row.id == "diversity16:kennels_b":
			entries.base = row
		elif str(row.id).begins_with("diversity17:kennels_"):
			entries[str(row.id).right(1)] = row
	_check(entries.size() == 4, "baseline plus three art choices")
	if entries.size() != 4:
		quit(1)
		return
	var natural_miss := false
	var natural_intercept := false
	for formation in [0,1]:
		for policy in ["spread","flank"]:
			var base := await _natural("base",formation,policy)
			_check(not base.is_empty() and base.warnings > 0 and base.contacts > 0, "actual native strike baseline")
			if not base.is_empty():
				natural_miss = natural_miss or base.misses > 0
				natural_intercept = natural_intercept or base.intercepts > 0
			for candidate in ["a","b","c"]:
				var result := await _natural(candidate,formation,policy)
				_check(not base.is_empty() and result == base, "exact mechanics "+candidate+" / "+str(formation)+" / "+policy)
				if not base.is_empty() and result == base:
					matched += 1
	_check(cases == 16 and matched == 12, "all natural comparisons")
	_check(natural_miss and natural_intercept, "actual miss and interception exercised")
	print("DIVERSITY17_RESULT "+JSON.stringify({"checks":checks,"failures":failures,"cases":cases,"matched":matched}))
	quit(0 if failures == 0 else 1)
