extends SceneTree
## Targeted smoke: actual production overlay and its existing geometry, no state mutation.
const PREVIEW_PATH := "res://scenes/dev/act2_fate_roadside_preview.tscn"
const GEOMETRY := preload("res://scripts/table/fate_spread_geometry.gd")
const SOURCE_PATH := "res://assets/pixel/table/fate_spread/fate_spread_exact.webp"
const SOURCE_SHA := "e7cffa1b6b99cf7cda454881214023d08554f32b5eebb19556b97f70f75ddef4"
const ROAD_SHA := "20c323a3ac2d6396576ed15c0a3f7f881282cc55b9a814b42da2894627fee8c8"
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(value: bool, what: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(what)

func _state_snapshot(state: Node) -> Array:
	return [state.cards_resolved, state.resolved_card_ids.duplicate(),
		state.rejected_card_ids.duplicate(), state.active_card_id,
		state.held_card_id, state.boss_defeated, state.fate_hold_used]

func _run() -> void:
	var state := root.get_node_or_null("RunState")
	if state == null:
		push_error("RunState autoload required")
		quit(1)
		return
	var before := _state_snapshot(state)
	var packed := load(PREVIEW_PATH) as PackedScene
	if packed == null:
		push_error("Preview scene failed to load")
		quit(1)
		return
	var preview = packed.instantiate()
	root.add_child(preview)
	await process_frame
	var spread = preview._spread
	if not is_instance_valid(spread) or spread.get_script() == null:
		push_error("Production overlay failed to instantiate")
		quit(1)
		return
	_check(spread.get_script().resource_path == "res://scripts/table/fate_spread_overlay.gd", "Production overlay, not a replica")
	_check(FileAccess.get_sha256(SOURCE_PATH) == SOURCE_SHA, "Exact original Fate Spread")
	_check(FileAccess.get_sha256(preview.ROADSIDE.resource_path) == ROAD_SHA, "Exact approved Southern Road")
	_check(preview._window.webp_path == SOURCE_PATH and preview._window.texture.get_size() == Vector2(1280, 720), "Existing native backdrop")
	_check(preview.roadside_enabled and preview._window.material == preview._material, "Roadside default")
	_check(preview._material.get_shader_parameter("roadside") == preview.ROADSIDE, "Direct same approved plate")
	_check(preview._material.get_shader_parameter("window_matte") == preview.WINDOW_MATTE, "Registered matte")
	_check(spread.slot_panels.size() == 12, "12 real native slots")
	for i in range(12):
		var panel: Panel = spread.slot_panels[i]
		_check(panel.position == GEOMETRY.SLOT_CENTERS[i] - GEOMETRY.SLOT_SIZE * 0.5, "Original slot %d position" % (i + 1))
		_check(is_equal_approx(panel.rotation, deg_to_rad(float(GEOMETRY.SLOT_ROTATIONS_DEG[i]))), "Original slot %d rotation" % (i + 1))
	_check(spread.boss_panel.position == GEOMETRY.CENTER - spread.BOSS_SIZE * 0.5, "XIII at exact original center")
	var mask: Image = preview.WINDOW_MATTE.get_image()
	_check(mask.get_size() == Vector2i(1280, 720), "Matte dimensions")
	for p: Vector2i in [Vector2i(929, 32), Vector2i(600, 15), Vector2i(640, 190), Vector2i(640, 400), Vector2i(1000, 145), Vector2i(1100, 145), Vector2i(1215, 65), Vector2i(1264, 12), Vector2i(235, 150), Vector2i(1150, 665), Vector2i(900, 680)]:
		_check(mask.get_pixelv(p).a == 0.0, "Protected UI/props at %s" % p)
	for p: Vector2i in [Vector2i(990, 20), Vector2i(1050, 50), Vector2i(1120, 70), Vector2i(1160, 35)]:
		_check(mask.get_pixelv(p).a == 1.0, "New window at %s" % p)
	_check(mask.get_pixel(960, 20).a > 0.0 and mask.get_pixel(960, 20).a < 1.0, "Soft left edge")
	var original_texture: Texture2D = preview._window.texture
	var subtitle: String = spread.subtitle.text
	preview.set_roadside_enabled(false)
	_check(preview._window.material == null and preview._window.texture == original_texture, "Act I exact bypass, same texture")
	_check(spread.subtitle.text == subtitle and preview._spread == spread, "UI nodes/strings unchanged by A/B")
	preview.set_roadside_enabled(true)
	_check(preview._window.material == preview._material and preview._window.texture == original_texture, "Act II restored")
	_check(_state_snapshot(state) == before, "No RunState changes")
	if not OS.get_environment("MISDEAL_FATE_WINDOW_MATTE_DUMP").is_empty():
		mask.save_png(OS.get_environment("MISDEAL_FATE_WINDOW_MATTE_DUMP"))
	await create_timer(0.8).timeout
	spread.close()
	await create_timer(0.25).timeout
	_check(preview._spread == null, "Real production close")
	preview._open_spread()
	await process_frame
	_check(is_instance_valid(preview._spread) and preview._window.material == preview._material, "Reopen with same review mode")
	_check(_state_snapshot(state) == before, "State unchanged across close/reopen")
	await create_timer(0.8).timeout
	preview.queue_free()
	await process_frame
	print("ACT2_FATE_ROADSIDE: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
