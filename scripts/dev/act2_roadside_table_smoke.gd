extends SceneTree
## godot --headless --path . --script res://scripts/dev/act2_roadside_table_smoke.gd
const PREVIEW := preload("res://scenes/dev/act2_roadside_table.tscn")
const SOURCE_PATH := "res://assets/pixel/class_select/keeper_45.webp"
const EXPECTED_SHA := "c420c660b5df361c24296e9c2aac09537f355954f0b5278ab1e501259a8ec692"
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(label)

func _run() -> void:
	var screen = PREVIEW.instantiate()
	root.add_child(screen)
	await process_frame
	_check(FileAccess.get_sha256(SOURCE_PATH) == EXPECTED_SHA, "Keeper 4.5 derivative matches its reviewed bytes")
	_check(screen.SOURCE.resource_path == SOURCE_PATH, "Direct Keeper portrait reference")
	_check(screen.SOURCE.get_size() == Vector2(1280, 720), "Source resolution")
	_check(FileAccess.get_sha256(screen.BACKGROUND.resource_path) == "20c323a3ac2d6396576ed15c0a3f7f881282cc55b9a814b42da2894627fee8c8", "Unchanged background bytes")
	_check(FileAccess.get_sha256(screen.MATTE.resource_path) == "829e0ebf8d929825fbd9984bfe15e8ad56ff7fe5cd338c387119ad813b511eb3", "Unchanged source matte bytes")
	_check(screen.BACKGROUND.get_size() == Vector2(1280, 720), "Plate resolution")
	_check(screen.MATTE.get_size() == Vector2(1280, 720), "Matte resolution")
	var mask: Image = screen.MATTE.get_image()
	# Face, hood, beard, robes, both hands, wax, props and tabletop use source pixels.
	for p: Vector2i in [Vector2i(635, 40), Vector2i(635, 112), Vector2i(650, 201), Vector2i(510, 215), Vector2i(450, 270), Vector2i(903, 295), Vector2i(55, 246), Vector2i(108, 245), Vector2i(222, 256), Vector2i(1103, 273), Vector2i(1172, 260), Vector2i(1235, 249), Vector2i(50, 500), Vector2i(640, 450), Vector2i(1240, 660)]:
		_check(mask.get_pixelv(p).a == 1.0, "Opaque original region %s" % p)
	# Old stone architecture and sky must not leak into the new scene.
	for p: Vector2i in [Vector2i(200, 40), Vector2i(310, 100), Vector2i(404, 124), Vector2i(470, 80), Vector2i(510, 20), Vector2i(750, 45), Vector2i(825, 84), Vector2i(850, 140), Vector2i(1000, 184), Vector2i(1110, 150), Vector2i(1200, 50), Vector2i(270, 250)]:
		_check(mask.get_pixelv(p).a == 0.0, "Transparent background region %s" % p)
	_check(screen.layer == 0 and screen._front.visible and screen._background.visible, "Default composite")
	_check(screen._front.texture == screen.SOURCE, "Original texture used for foreground")
	_check(screen._front.material.get_shader_parameter("source_matte") == screen.MATTE, "Registered matte")
	_check(screen._background.material == screen._wind, "Only background has wind")
	_check(screen.muted_palette and screen._wind.get_shader_parameter("muted_palette") == true, "Muted grade default")
	var original_front_material = screen._front.material
	screen.set_muted_palette(false)
	_check(not screen.muted_palette and screen._wind.get_shader_parameter("muted_palette") == false, "Original palette bypass")
	_check(screen._front.material == original_front_material and screen._front.texture == screen.SOURCE, "Foreground unaffected by grade")
	screen.set_muted_palette(true)
	_check(screen._wind.get_shader_parameter("muted_palette") == true, "Muted grade restored")
	for i in range(4):
		screen.set_review_layer(i)
		_check(screen._wind.get_shader_parameter("muted_palette") == true, "Grade survives layer changes")
		_check(screen._wind.get_shader_parameter("backdrop_offset_px") == (40.0 if i == 0 else 0.0), "Backdrop registration")
		_check(screen._background.visible == (i == 0 or i == 2), "Background visibility")
		_check(screen._front.visible == (i == 0 or i == 1), "Foreground visibility")
		_check(screen._matte_debug.visible == (i == 3), "Matte diagnostic visibility")
		_check((screen._front.material == null) == (i == 1), "Source compare bypasses matte")
	screen.set_review_layer(0)
	screen.set_motion(false)
	_check(screen._wind.get_shader_parameter("motion_strength") == 0.0, "Motion disabled")
	_check(screen._wind.get_shader_parameter("muted_palette") == true, "Grade independent of motion")
	screen.set_motion(true)
	_check(screen._wind.get_shader_parameter("motion_strength") == 1.0, "Motion enabled")
	screen.set_paused(true)
	var before: float = screen.elapsed
	screen._process(0.5)
	_check(screen.elapsed == before, "Pause freezes time")
	screen.set_paused(false)
	screen._process(0.5)
	_check(is_equal_approx(screen.elapsed, before + 0.5), "Time resumes")
	screen.restart_motion()
	_check(screen.elapsed == 0.0 and screen._wind.get_shader_parameter("elapsed") == 0.0, "Reset motion")
	# Optional offline QA contact sheet. Does not rerender/replace any source artwork.
	if OS.get_environment("MISDEAL_ROADSIDE_MATTE_DUMP") != "":
		mask.save_png(OS.get_environment("MISDEAL_ROADSIDE_MATTE_DUMP"))
	screen.queue_free()
	await process_frame
	print("ACT2_ROADSIDE_TABLE: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
