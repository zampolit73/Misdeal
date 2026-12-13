extends SceneTree
## QA only: compare three background light treatments on one paused live Battle.
## Do not change production art, arena shader, units, input, or campaign routes.

const BATTLE_SCENE := "res://scenes/battle/battle.tscn"
const ENCOUNTER := "res://resources/encounters/graveyard_ambush.tres"
var _battle: Control
var _overlay: TextureRect
var _output: String
var _size: Vector2i
var _textures: Array[Texture2D] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or not args[0].is_absolute_path() or args[1] not in ["1280", "960"]:
		_fail("use -- <absolute output directory> <1280|960>")
		return
	_output = args[0]
	_size = Vector2i(1280, 720) if args[1] == "1280" else Vector2i(960, 540)
	root.size = _size
	DirAccess.make_dir_recursive_absolute(_output)
	var state := root.get_node_or_null("RunState")
	if state == null:
		_fail("RunState missing")
		return
	state.call("reset_run")
	if not state.call("choose_protagonist", "knight"):
		_fail("Knight selection failed")
		return
	state.call("select_encounter", ENCOUNTER)
	# Load only after autoloads are registered, as in the existing CI4 harness.
	var packed := load(BATTLE_SCENE) as PackedScene
	if packed == null:
		_fail("production Battle scene could not be loaded")
		return
	_battle = packed.instantiate() as Control
	if _battle == null:
		_fail("production Battle scene could not be instantiated")
		return
	root.add_child(_battle)
	await process_frame
	var encounter := _battle.get("encounter") as EncounterData
	if encounter == null or encounter.encounter_id != "graveyard_ambush":
		_fail("wrong live encounter")
		return
	var heroes := 0
	var enemies := 0
	for candidate in _battle.get("units"):
		var unit := candidate as BattleUnit
		if unit == null or unit.sprite_frames == null:
			_fail("invalid live actor")
			return
		if unit.team == 0:
			heroes += 1
		elif unit.team == 1:
			enemies += 1
	if heroes != 1 or enemies != 3:
		_fail("unexpected original roster")
		return
	var backdrop := _battle.get_node_or_null("BattleBackdrop") as TextureRect
	if backdrop == null or backdrop.texture == null:
		_fail("original backdrop missing")
		return
	_textures = [_light_texture(0.62), _light_texture(1.0)]
	_overlay = TextureRect.new()
	_overlay.name = "QACompositionLight"
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_overlay.stretch_mode = TextureRect.STRETCH_SCALE
	_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_overlay.hide()
	backdrop.add_child(_overlay)
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await create_timer(0.5).timeout
	if not await _capture_group("prep"):
		return
	var fight := _battle.get_node_or_null("FightButton") as Button
	if fight == null or fight.pressed.get_connections().is_empty():
		_fail("Fight signal missing")
		return
	fight.pressed.emit()
	var waited := 0.0
	while not bool(_battle.get("combat_live")) and waited < 4.0:
		await create_timer(0.05).timeout
		waited += 0.05
	if not bool(_battle.get("combat_live")):
		_fail("live combat did not start")
		return
	await create_timer(1.05).timeout
	if not bool(_battle.get("combat_live")) or bool(_battle.get("battle_finished")):
		_fail("combat sample is not live")
		return
	if not await _capture_group("combat"):
		return
	print("VQ10_CAPTURE_PASS: ", _size, " 8 original native frames, 2 frozen real battle states")
	_battle.queue_free()
	await process_frame
	quit(0)

func _spot(p: Vector2, center: Vector2, radius: Vector2) -> float:
	var q := (p - center) / radius
	return exp(-q.length_squared() * 2.0)

func _light_texture(strength: float) -> Texture2D:
	var img := Image.create_empty(320, 180, false, Image.FORMAT_RGBA8)
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var p := Vector2((float(x) + 0.5) / 320.0, (float(y) + 0.5) / 180.0)
			# Existing graveyard plate: three fire sources, moon and wet central path.
			# Keep the tactical center free of a global darkening/sepia filter.
			var edges := smoothstep(0.31, 0.53, absf(p.x - 0.5))
			var near := smoothstep(0.79, 1.0, p.y)
			var shadow := clampf((edges * 0.11 + near * 0.13) * strength, 0.0, 0.20)
			var c := Color(0.018, 0.024, 0.036, shadow)
			var moon := _spot(p, Vector2(0.63, 0.58), Vector2(0.18, 0.40))
			c = c.blend(Color(0.36, 0.48, 0.65, moon * 0.085 * strength))
			var fire := maxf(_spot(p, Vector2(0.041, 0.48), Vector2(0.15, 0.19)),
				_spot(p, Vector2(0.205, 0.36), Vector2(0.11, 0.19)))
			fire = maxf(fire, _spot(p, Vector2(0.963, 0.48), Vector2(0.15, 0.19)))
			c = c.blend(Color(0.78, 0.38, 0.14, fire * 0.15 * strength))
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)

func _snapshot() -> Array:
	var result: Array = [_battle.get("combat_started"), _battle.get("combat_live"), _battle.get("battle_finished")]
	for candidate in _battle.get("units"):
		var unit := candidate as BattleUnit
		if unit != null:
			result.append([unit.get_instance_id(), unit.position, unit.alive])
	return result

func _capture_group(label: String) -> bool:
	paused = true
	var frozen := _snapshot()
	var frames: Array[PackedByteArray] = []
	for i in range(4):
		if i == 1 or i == 2:
			_overlay.texture = _textures[i - 1]
			_overlay.show()
		else:
			_overlay.hide()
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.is_empty() or frame.get_size() != _size:
			_fail("invalid real renderer output: " + label)
			return false
		if _snapshot() != frozen:
			_fail("battle state moved during comparison")
			return false
		var suffix: String = ["A-baseline", "B-restrained", "C-atmospheric", "A-return"][i]
		if frame.save_png(_output.path_join(label + "-" + suffix + ".png")) != OK:
			_fail("cannot save " + suffix)
			return false
		frames.append(frame.get_data())
	if frames[0] == frames[1] or frames[0] == frames[2] or frames[1] == frames[2]:
		_fail("candidate layer was not distinguishable in native output")
		return false
	print("VQ10_GROUP: ", label, " frozen state identical; baseline return pixels identical=", frames[0] == frames[3])
	paused = false
	return true

func _fail(message: String) -> void:
	push_error("VQ10_CAPTURE_FAIL: " + message)
	paused = false
	quit(1)
