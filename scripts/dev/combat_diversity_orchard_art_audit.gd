extends SceneTree
## Actual same-mechanics F6 battles. Art only; not native framebuffer QA.
const HUB := "res://scenes/dev/qa_hub.tscn"
const PRESETS := preload("res://scripts/battle/planning/battle_plan_presets.gd")
const PLATES := "res://assets/pixel/battle/arenas/qa_combat_diversity_orchard/"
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
		push_error("DIVERSITY15: "+message)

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
func _capture(b: Control, variant: String, formation: int) -> void:
	var dir := OS.get_environment("MISDEAL_ORCHARD_CAPTURE_DIR")
	if dir.is_empty() or variant == "base":
		return
	DirAccess.make_dir_recursive_absolute(dir)
	var frames: Array[Dictionary] = []
	var prefix := variant+"_"+str(formation)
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

func _natural(variant: String, formation: int) -> Dictionary:
	var entry: Dictionary = entries[variant].duplicate(true)
	entry.variant = formation
	seed(713)
	var launched: bool = session.launch_entry(entry, {"roles":PARTY,"gold":200,"upgrades":false,"recruitment":true})
	_check(launched, "actual F6 launch "+variant)
	if not launched:
		return {}
	var b := await _wait_scene(entry.scene) as Control
	_check(is_instance_valid(b) and is_instance_valid(b.orchard_tactics), "real Battle and tactics mounted")
	if not is_instance_valid(b):
		return {}
	var h: Node2D = b.orchard_tactics
	_check(b.enemy_formation_variant == formation and b.units.size() == 6 and h.enabled, "same trio / coordinated mode / formation")
	_check(b.isolated_encounter_review and b.combat_plan_controller.editable() and not state.has_active_card() and save.shared.path.is_empty(), "isolated editable plan")
	_check(b.units.all(func(u: BattleUnit) -> bool: return is_instance_valid(u.art_sprite) and u.art_sprite.texture != null), "actual actor textures")
	if variant != "base":
		var plate: Texture2D = b.battle_backdrop.texture
		_check(plate != null and plate.resource_path == PLATES+variant+".webp" and plate.get_size() == Vector2(1280,720), "exact candidate texture")
		_check(b.battle_backdrop.living_profile_id.is_empty() and b.battle_backdrop.living_material == null and b.battle_backdrop.material == null, "no inherited mask/source plate")
	PRESETS.apply(b.combat_plan_controller.plans,"assault")
	# Same real spread/hold opening as 1.4, to exercise the warning in actual combat.
	var heroes: Array[BattleUnit] = []
	for actor: BattleUnit in b.units:
		if actor.team == 0:
			heroes.append(actor)
	for i in range(heroes.size()):
		var actor := heroes[i]
		var desired := Vector2(265.0,398.0) if i == heroes.size()-1 else Vector2(505.0-45.0*i,345.0+45.0*(i%2))
		if i == heroes.size()-1:
			b.combat_plan_controller.plans[actor.visual_role].orders.assign([PRESETS.step("defense","nearest","time",3),PRESETS.step("assault")])
		actor.position = actor._clamp_to_placement_regions(desired)
		_check(actor.placement_enabled and actor.position == desired, "legal opening")
	_capture(b,variant,formation)
	var start := _actors(b)
	var bounds: Rect2 = b._get_combat_bounds()
	var deployment: Rect2 = b._get_placement_regions()[0]
	b.combat_plan_controller.start_planned_battle()
	for frame in range(6000):
		await _frame()
		if b.battle_finished:
			break
	_check(b.battle_finished and not h.running and h.marked == null and h.releases == h.focuses, "natural completion / focus cleanup")
	_check(not state.has_active_card() and state.cards_resolved == 0 and state.gold == 200 and save.shared.path.is_empty(), "no campaign card, reward or save")
	var mechanical := {"start":start,"bounds":[bounds.position.x,bounds.position.y,bounds.size.x,bounds.size.y],
		"deployment":[deployment.position.x,deployment.position.y,deployment.size.x,deployment.size.y],
		"end":_actors(b),"win":state.last_battle_won,"warnings":h.warnings,"focuses":h.focuses,"redirects":h.redirects,
		"cancellations":h.cancellations,"releases":h.releases,"ordinary_hits":h.ordinary_hits.duplicate(),
		"ordinary_damage":h.ordinary_damage.duplicate(),"focus_hits":h.focus_hits.duplicate(),"focus_damage":h.focus_damage.duplicate(),"seconds":b.combat_elapsed}
	print("DIVERSITY15_CASE "+JSON.stringify({"variant":variant,"formation":formation,"mechanical":mechanical}))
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
		if row.id == "diversity14:orchard_b":
			entries.base = row
		elif str(row.id).begins_with("diversity15:orchard_"):
			entries[str(row.id).right(1)] = row
	_check(entries.size() == 4, "baseline plus three art choices")
	if entries.size() != 4:
		quit(1)
		return
	for formation in [0,1]:
		var base := await _natural("base",formation)
		_check(not base.is_empty() and base.warnings > 0, "actual natural warning baseline")
		for candidate in ["a","b","c"]:
			var result := await _natural(candidate,formation)
			_check(not base.is_empty() and result == base, "exact mechanics "+candidate+" / "+str(formation))
			if not base.is_empty() and result == base:
				matched += 1
	_check(cases == 8 and matched == 6, "all natural comparisons")
	print("DIVERSITY15_RESULT "+JSON.stringify({"checks":checks,"failures":failures,"cases":cases,"matched":matched}))
	quit(0 if failures == 0 else 1)
