extends SceneTree
## Ordinary F6 battle, fixed formation and isolated QA profile.
## Native capture only at fixed 30 fps; --logic-only explicitly writes no images.
const HUB := "res://scenes/dev/qa_hub.tscn"
const CARD := "funeral_procession"
const SIZE := Vector2i(1280, 720)
const MAX_FRAMES := 1800
var _out: String
var _logic_only := false
var _ledger: FileAccess
var _frames := 0
var _keys: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 3 or args.size() > 4 or not args[0].is_absolute_path() or args[1] not in ["solo", "trio"] or args[2] not in ["0", "1"] or not OS.get_user_data_dir().begins_with("/tmp/misdeal-control-"):
		_fail("Use an isolated /tmp/misdeal-control-* XDG_DATA_HOME; -- /absolute/output solo|trio 0|1 [--logic-only]")
		return
	_logic_only = args.size() == 4 and args[3] == "--logic-only"
	if (args.size() == 4 and not _logic_only) or _logic_only != (DisplayServer.get_name() == "headless"):
		_fail("Explicit logic-only mode required for headless; native mode requires a renderer")
		return
	_out = args[0]
	DirAccess.make_dir_recursive_absolute(_out.path_join("frames"))
	DirAccess.make_dir_recursive_absolute(_out.path_join("keyframes"))
	_ledger = FileAccess.open(_out.path_join("telemetry.jsonl"), FileAccess.WRITE)
	if _ledger == null:
		_fail("Could not write telemetry")
		return
	root.size = SIZE
	seed(713)
	change_scene_to_file(HUB)
	var hub: Node
	for i in range(120):
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path == HUB and is_instance_valid(current_scene.session):
			hub = current_scene
			break
	if hub == null:
		_fail("F6 hub unavailable")
		return
	var session: Node = hub.session
	var entry: Dictionary = {}
	for row: Dictionary in hub.get_entries():
		if row.id == "card:" + CARD:
			entry = row
			break
	var roles: Array[String] = []
	roles.assign(["knight"] if args[1] == "solo" else ["knight", "ranger", "mage"])
	var formation := int(args[2])
	if entry.is_empty() or not str(entry.get("post", "")).is_empty() or not session.prepare(entry, {"roles": roles, "gold": 200, "upgrades": false, "seed": 713}):
		_fail("Ordinary F6 released card unavailable")
		return
	session.hidden_panel = true
	var state := root.get_node("RunState")
	state.combat_formation_by_card[CARD] = formation
	if change_scene_to_file(entry.scene) != OK:
		_fail("Could not load ordinary Battle")
		return
	for i in range(5):
		await process_frame
	var b: Control = current_scene
	if not is_instance_valid(b) or b.scene_file_path != entry.scene or b.encounter.encounter_id != CARD or b.enemy_formation_variant != formation or b.encounter.arena_id != "graveyard":
		_fail("Wrong scene, encounter or formation")
		return
	var expected := Image.new()
	if expected.load_webp_from_buffer(FileAccess.get_file_as_bytes(b.battle_backdrop.FUNERAL_PROCESSION_PLATE_PATH)) != OK or b.battle_backdrop.texture.get_image().get_data() != expected.get_data() or not b.battle_backdrop.living_profile_id.is_empty() or b.battle_backdrop.material != null or b.get_node_or_null("FuneralProcessionArenaArtPreview") != null:
		_fail("Ordinary B pixels / static mask / comparison isolation failed")
		return
	var rite: LastRiteController = b.last_rite_controller
	if not is_instance_valid(rite) or rite.priest.visual_role != "funeral_priest" or rite.bearers.size() != 2 or rite.phase != rite.IDLE or b.units.size() != roles.size() + 3:
		_fail("Wrong Last Rite or roster")
		return
	var actual_roles: Array[String] = []
	var enemies: Array[String] = []
	for u: BattleUnit in b.units:
		if u.team == 0:
			actual_roles.append(u.visual_role)
		else:
			enemies.append(u.visual_role)
		if not u.combat_bounds.has_point(u.position):
			_fail("Actor outside arena bounds at deployment")
			return
	actual_roles.sort()
	roles.sort()
	enemies.sort()
	if actual_roles != roles or enemies != ["funeral_priest", "pallbearer", "pallbearer"]:
		_fail("Wrong actor identity")
		return
	var plan: Node = b.combat_plan_controller
	if not is_instance_valid(plan) or not plan.editable():
		_fail("Current Combat Planning unavailable")
		return
	# Capture the real initial mode, then full plan with no comparison overlay.
	if not await _capture(["00_preparation"], true):
		return
	var ui: CanvasLayer = plan.ui
	if ui.field.is_visible_in_tree():
		if not ui.open_plan_button.is_visible_in_tree() or ui.open_plan_button.disabled:
			_fail("Cannot open the real plan")
			return
		ui.open_plan_button.pressed.emit()
		await process_frame
	if not ui.start_button.is_visible_in_tree() or ui.start_button.disabled:
		_fail("Cannot start the real plan")
		return
	if not await _capture(["01_plan"], true):
		return
	ui.start_button.pressed.emit()
	var prior_phase := rite.IDLE
	var prior_revives := 0
	var prior_furies := 0
	var prior_cancelled := 0
	var warning_samples := 0
	var revival_readout_samples := 0
	var first_live := -1
	var first_positions: Dictionary = {}
	var moved := 0.0
	for u: BattleUnit in b.units:
		first_positions[u.get_instance_id()] = u.position
	for i in range(MAX_FRAMES):
		await process_frame
		if not is_instance_valid(b) or not is_instance_valid(rite):
			_fail("Battle disappeared before a real result")
			return
		var keys: Array[String] = []
		if b.combat_live and first_live < 0:
			first_live = i
			keys.append("02_combat_start")
		if first_live >= 0 and i - first_live in [30, 90]:
			keys.append("combat_%04dms" % ((i - first_live)*1000/30))
		if rite.phase != prior_phase and rite.phase == rite.TELEGRAPH:
			keys.append("warning_%02d" % rite.warning_count)
		if rite.revive_count > prior_revives:
			keys.append("revive_%02d" % rite.revive_count)
		if rite.fury_count > prior_furies:
			keys.append("fury_%02d" % rite.fury_count)
		if rite.cancelled_count > prior_cancelled:
			keys.append("cancelled_%02d" % rite.cancelled_count)
		prior_phase = rite.phase
		prior_revives = rite.revive_count
		prior_furies = rite.fury_count
		prior_cancelled = rite.cancelled_count
		var warning_rect := rite.warning_readout_rect()
		if rite.phase == rite.TELEGRAPH:
			if not warning_rect.has_area() or not Rect2(8.0, 145.0, 1264.0, 411.0).encloses(warning_rect):
				_fail("Active Last Rite warning is missing or outside the caption area")
				return
			warning_samples += 1
		elif warning_rect.has_area():
			_fail("Last Rite warning survived its phase")
			return
		var actors: Array[Dictionary] = []
		var active_captions: Array[Rect2] = []
		for u: BattleUnit in b.units:
			var p: Vector2 = u.global_position
			moved = maxf(moved, u.position.distance_to(first_positions.get(u.get_instance_id(), u.position)))
			var sole := u.art_sprite.to_global(Vector2(0, u.get_animation_sole_y() - 48.0))
			var label := u.name_label.get_global_rect()
			var hp := u.health_bar.get_global_rect()
			if u.alive and u.health_bar.is_visible_in_tree():
				active_captions.append(Rect2(hp.position - Vector2(15.0, 5.0), hp.size + Vector2(15.0, 10.0)))
			if u.alive and u.name_label.is_visible_in_tree():
				active_captions.append(label)
			if warning_rect.has_area() and u.alive:
				if u.health_bar.is_visible_in_tree() and warning_rect.intersects(hp.grow(2.0)):
					_fail("Last Rite warning intersects a living HP readout")
					return
				if u.name_label.is_visible_in_tree() and warning_rect.intersects(label.grow(2.0)):
					_fail("Last Rite warning intersects a living name")
					return
			actors.append({"id": u.get_instance_id(), "role": u.visual_role, "team": u.team, "alive": u.alive, "hp": u.hp, "position": [p.x, p.y], "pose": u.frame_state, "sole_error": sole.y - p.y - u.FLOOR_CONTACT_Y, "name_rect": [label.position.x, label.position.y, label.size.x, label.size.y], "name_visible": u.name_label.is_visible_in_tree(), "hp_rect": [hp.position.x, hp.position.y, hp.size.x, hp.size.y], "hp_visible": u.health_bar.is_visible_in_tree()})
		var revival_label_visible := false
		var revival_rect := Rect2()
		var transient_rects: Array[Rect2] = []
		for node in get_nodes_in_group("combat_float_readouts"):
			var floating := node as Label
			if floating == null or floating.get_parent().get_parent() != b.units_layer or floating.get_parent().modulate.a <= 0.12:
				continue
			var float_rect := floating.get_global_rect()
			if floating.text == "ВОСКРЕШЁН":
				revival_label_visible = true
				revival_rect = float_rect
			else:
				transient_rects.append(float_rect)
			if warning_rect.has_area() and warning_rect.intersects(float_rect):
				_fail("Last Rite warning intersects a transient combat readout")
				return
		if revival_label_visible:
			for caption in active_captions + transient_rects:
				if revival_rect.intersects(caption):
					_fail("Revival readout intersects another combat readout")
					return
			revival_readout_samples += 1
		if b.battle_finished:
			keys.append("99_result")
		_ledger.store_line(JSON.stringify({"frame": i, "combat_live": b.combat_live, "finished": b.battle_finished, "rite_phase": rite.phase, "warnings": rite.warning_count, "revives": rite.revive_count, "furies": rite.fury_count, "cancelled": rite.cancelled_count, "actors": actors, "keyframes": keys.duplicate(), "warning_rect": [warning_rect.position.x, warning_rect.position.y, warning_rect.size.x, warning_rect.size.y], "revival_readout_visible": revival_label_visible, "revival_rect": [revival_rect.position.x, revival_rect.position.y, revival_rect.size.x, revival_rect.size.y]}))
		if not await _capture(keys, i % 2 == 0 or b.battle_finished):
			return
		if b.battle_finished:
			if first_live < 0 or moved < 2.0 or (rite.warning_count > 0 and warning_samples == 0) or (rite.revive_count > 0 and revival_readout_samples == 0):
				_fail("Missing authentic combat motion or expected ritual readout")
				return
			# Show the actual settled result for one second in the 15 fps recording.
			if not _logic_only:
				for hold in range(30):
					await process_frame
					if hold % 2 == 0 and not await _capture([], true):
						return
			var summary := {"mode": "logic-only" if _logic_only else "native", "roster": args[1], "formation": formation, "seed": 713, "frames": _frames, "keyframes": _keys, "combat_frames": i-first_live, "movement_px": moved, "result": b.result_label.text, "warnings": rite.warning_count, "revives": rite.revive_count, "furies": rite.fury_count, "cancelled": rite.cancelled_count, "warning_samples": warning_samples, "revival_readout_samples": revival_readout_samples}
			_ledger.close()
			var file := FileAccess.open(_out.path_join("summary.json"), FileAccess.WRITE)
			if file == null:
				_fail("Could not write summary")
				return
			file.store_string(JSON.stringify(summary, "  "))
			file.close()
			print("D151_CAPTURE_PASS ", JSON.stringify(summary))
			quit(0)
			return
	_fail("Real battle exceeded fixed 60-second capture window")

func _capture(keys: Array[String], sequence: bool) -> bool:
	if _logic_only or (keys.is_empty() and not sequence):
		return true
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image == null or image.is_empty() or image.get_size() != SIZE:
		_fail("Native framebuffer unavailable")
		return false
	if sequence:
		if image.save_jpg(_out.path_join("frames/%05d.jpg" % _frames), 0.9) != OK:
			_fail("Native motion frame write failed")
			return false
		_frames += 1
	for key in keys:
		if image.save_png(_out.path_join("keyframes/" + key + ".png")) != OK:
			_fail("Native keyframe write failed")
			return false
		_keys.append(key)
	return true

func _fail(message: String) -> void:
	push_error("D151_CAPTURE_FAIL: " + message)
	if _ledger != null:
		_ledger.close()
	quit(1)
