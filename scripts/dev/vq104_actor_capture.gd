extends SceneTree
## QA only: compare sprite midtone visibility on one paused live Battle.
## Do not change production art, arena shader, units, input, or campaign routes.

const BATTLE_SCENE := "res://scenes/battle/battle.tscn"
const ENCOUNTER := "res://resources/encounters/iron_wall.tres"
var _battle: Control
var _sprites: Array[Sprite2D] = []
var _materials: Array[ShaderMaterial] = []
var _originals: Array[Material] = []
var _output: String
var _size: Vector2i
var _initial_positions: Dictionary = {}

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
	if heroes != 1 or enemies != 2:
		_fail("unexpected original roster")
		return
	# Separate actor-only treatment. Leave original tint, scale, alpha and all UI intact.
	var shader := Shader.new()
	shader.code = """shader_type canvas_item;
uniform float amount = 0.32;
void fragment() {
	vec3 c = COLOR.rgb;
	COLOR.rgb = clamp(c + amount * c * (vec3(1.0) - c), vec3(0.0), vec3(1.0));
}
"""
	for amount in [0.32, 0.60]:
		var mat := ShaderMaterial.new()
		mat.shader = shader
		mat.set_shader_parameter("amount", amount)
		_materials.append(mat)
	for candidate in _battle.get("units"):
		var unit := candidate as BattleUnit
		var sprite := unit.get_node_or_null("ArtSprite") as Sprite2D
		if sprite == null or sprite.material != null or sprite.use_parent_material:
			_fail("unexpected actor material; refuse to override")
			return
		_sprites.append(sprite)
		_originals.append(sprite.material)
		_initial_positions[unit.get_instance_id()] = unit.position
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
	var movement := 0.0
	for candidate in _battle.get("units"):
		var unit := candidate as BattleUnit
		if _initial_positions.has(unit.get_instance_id()):
			movement = maxf(movement, unit.position.distance_to(_initial_positions[unit.get_instance_id()]))
	if movement < 2.0:
		_fail("live actors did not move")
		return
	print("VQ10_MOVEMENT_PX: ", movement)
	if not await _capture_group("combat"):
		return
	print("VQ10_CAPTURE_PASS: ", _size, " 8 original native frames, 2 frozen real battle states")
	_battle.queue_free()
	await process_frame
	quit(0)

func _snapshot() -> Array:
	var result: Array = [_battle.get("combat_started"), _battle.get("combat_live"), _battle.get("battle_finished")]
	for candidate in _battle.get("units"):
		var unit := candidate as BattleUnit
		if unit != null:
			result.append([unit.get_instance_id(), unit.position, unit.alive, unit.hp, unit.art_sprite.texture, unit.art_sprite.modulate, unit.art_sprite.flip_h, unit.art_sprite.scale])
	return result

func _capture_group(label: String) -> bool:
	paused = true
	var frozen := _snapshot()
	var frames: Array[PackedByteArray] = []
	for i in range(4):
		for j in range(_sprites.size()):
			_sprites[j].material = _materials[i - 1] if i == 1 or i == 2 else _originals[j]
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
		_fail("candidate actor material was not distinguishable in native output")
		return false
	if frames[0] != frames[3]:
		_fail("baseline return pixels differ")
		return false
	print("VQ10_GROUP: ", label, " frozen state identical; baseline return pixels identical=true")
	paused = false
	return true

func _fail(message: String) -> void:
	push_error("VQ10_CAPTURE_FAIL: " + message)
	paused = false
	quit(1)
