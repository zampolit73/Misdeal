extends CanvasLayer

# Persistent transition layer. The next PackedScene is loaded while the old
# scene is still alive, then swapped manually under an already-rendered veil.
# This avoids SceneTree's empty-scene frame and keeps runtime WebP decoding
# hidden behind a stable frame.

const VEIL_COLOR := Color(0.006, 0.004, 0.009, 1.0)
const FADE_OUT_TIME := 0.10
const FADE_IN_TIME := 0.16

var _veil: ColorRect
var _busy := false
var _presentation_to_dismiss: WeakRef
var _qa_armory_trial_resolver: Callable
var _qa_battery_trial_resolver: Callable
var _qa_battery_trial_factor := 0
var _qa_kennels_natural_trial_resolver: Callable
var _qa_kennels_natural_trial_hound_hp_percent := 0

# 6.12: only the measured route destinations; never warm the game's entire
# scene inventory. Persistent references are limited to external scripts.
const BOOT_STAGED_SCENES := [
	"res://scenes/table/table.tscn",
	"res://scenes/battle/battle.tscn",
	"res://scenes/battle/last_battery/battle.tscn",
	"res://scenes/reward/reward.tscn",
]
const BOOT_NATIVE_ADDITIONAL_SCENES := [
	"res://scenes/main/main.tscn", # actual Main Continue roundtrips
	"res://scenes/intro/intro.tscn",
	"res://scenes/class_select/class_select.tscn",
	"res://scenes/event/act_choice.tscn",
	"res://scenes/event/whispering_well.tscn",
	"res://scenes/run_end/run_end.tscn",
	"res://scenes/battle/cursed_armory/battle.tscn",
	"res://scenes/battle/cursed_kennels/battle.tscn",
	"res://scenes/dev/battery_campaign_trial/battle.tscn",
]
var _boot_scene_scripts: Dictionary = {}
var _boot_prepared_paths: Array[String] = []

# Explicit, process-local headless test seam. Never available to normal F5 or release.
func set_qa_armory_trial_resolver(resolver: Callable) -> bool:
	if not OS.is_debug_build() or DisplayServer.get_name() != "headless" or not OS.get_user_data_dir().begins_with("/tmp/misdeal-control-"):
		return false
	_qa_armory_trial_resolver = resolver
	return true

# Natural Battery experiment remains process-local and disposable.
# Native X11 is explicitly limited to the actual CI driver; an ordinary game
# launch, unrelated script, production profile or release cannot opt in.
static func _qa_battery_environment_allowed(debug: bool, data_dir: String, display: String, args: PackedStringArray, native_opt_in: String) -> bool:
	if not debug or not data_dir.begins_with("/tmp/misdeal-control-"):
		return false
	if display == "headless":
		return true
	if display != "X11" or native_opt_in != "1" or not data_dir.simplify_path().begins_with("/tmp/misdeal-control-"):
		return false
	var script_index := args.find("--script")
	return script_index>=0 and script_index==args.rfind("--script") and not args.has("-s") and script_index+1<args.size() and args[script_index+1]=="res://scripts/dev/battery_campaign_guarded_native_run.gd"

func _qa_battery_environment() -> bool:
	return _qa_battery_environment_allowed(OS.is_debug_build(),OS.get_user_data_dir(),DisplayServer.get_name(),OS.get_cmdline_args(),OS.get_environment("MISDEAL_BATTERY_NATIVE_QA"))

func set_qa_battery_trial_resolver(resolver: Callable, factor: int) -> bool:
	if factor not in [135,170] or not _qa_battery_environment():
		return false
	_qa_battery_trial_resolver = resolver
	_qa_battery_trial_factor = factor if resolver.is_valid() else 0
	return true

func qa_battery_trial_factor() -> int:
	if not _qa_battery_environment():
		return 0
	if _qa_battery_trial_resolver.is_valid() and bool(_qa_battery_trial_resolver.call()):
		return _qa_battery_trial_factor
	return 0

# Shared by table selection and ordinary save/retry reconstruction. No QA alias.
func last_battery_active() -> bool:
	var state := get_tree().root.get_node_or_null("RunState")
	return state != null and state.active_card_id == "last_battery" and state.selected_encounter_path == "res://resources/encounters/last_battery.tres" and state.has_chosen_protagonist()

func cursed_kennels_active() -> bool:
	var state := get_tree().root.get_node_or_null("RunState")
	return state != null and state.active_card_id == "cursed_kennels" and state.selected_encounter_path == "res://resources/encounters/cursed_kennels.tres" and state.has_chosen_protagonist()

func cursed_armory_active() -> bool:
	var state := get_tree().root.get_node_or_null("RunState")
	return state != null and state.active_card_id == "cursed_armory" and state.selected_encounter_path == "res://resources/encounters/cursed_armory.tres" and state.has_chosen_protagonist()

# Separate headless-only seam: never install a resolver in a player profile.
func set_qa_kennels_natural_trial_resolver(resolver: Callable, hound_hp_percent: int = 0) -> bool:
	if hound_hp_percent not in [0, 50] or not OS.is_debug_build() or DisplayServer.get_name() != "headless" or not OS.get_user_data_dir().begins_with("/tmp/misdeal-control-"):
		return false
	_qa_kennels_natural_trial_resolver = resolver
	_qa_kennels_natural_trial_hound_hp_percent = hound_hp_percent if resolver.is_valid() else 0
	return true

func qa_kennels_natural_trial_active() -> bool:
	return OS.is_debug_build() and DisplayServer.get_name() == "headless" and OS.get_user_data_dir().begins_with("/tmp/misdeal-control-") and _qa_kennels_natural_trial_resolver.is_valid() and bool(_qa_kennels_natural_trial_resolver.call())

func qa_kennels_natural_trial_hound_hp_percent() -> int:
	return _qa_kennels_natural_trial_hound_hp_percent if qa_kennels_natural_trial_active() else 0

func qa_kennels_trial_active() -> bool:
	if qa_kennels_natural_trial_active():
		return true
	if not OS.is_debug_build():
		return false
	var session := get_tree().root.get_node_or_null("QAHubSession")
	return is_instance_valid(session) and session.has_method("kennels_trial_matches") and session.kennels_trial_matches()

func qa_armory_trial_active() -> bool:
	if _qa_armory_trial_resolver.is_valid() and bool(_qa_armory_trial_resolver.call()):
		return true
	# Manual F6 entry is guarded by the dedicated, active QA profile.
	if not OS.is_debug_build():
		return false
	var session := get_tree().root.get_node_or_null("QAHubSession")
	return is_instance_valid(session) and session.has_method("armory_trial_matches") and session.armory_trial_matches()



func present_overlay(presentation: CanvasLayer) -> void:
	# Travel's local clock cross-dissolves the incoming world over the result;
	# do not overlap an already active scene swap or insert a black hold.
	while _busy: await get_tree().process_frame
	get_tree().root.add_child(presentation)


func dismiss_presentation_on_swap(presentation: CanvasLayer) -> void:
	# Remove the overlay under the existing opaque veil, BEFORE Table fades in.
	_presentation_to_dismiss = weakref(presentation)


func _ready() -> void:
	layer = 128
	process_mode = Node.PROCESS_MODE_ALWAYS
	RenderingServer.set_default_clear_color(VEIL_COLOR)

	_veil = ColorRect.new()
	_veil.name = "SceneVeil"
	_veil.color = VEIL_COLOR
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veil.z_index = 4095
	add_child(_veil)

	_sync_veil_rect()
	get_viewport().size_changed.connect(_sync_veil_rect)

	_veil.modulate.a = 0.0
	_veil.visible = false
	if _qa_scene_script_boot_enabled():
		_prepare_boot_scene_scripts()


func change_to(scene_path: String) -> void:
	if _busy or scene_path.is_empty():
		return

	_busy = true

	# Block duplicate input immediately, but keep the current scene fully
	# visible while the next PackedScene is prepared in the background.
	_veil.visible = true
	_veil.color = _get_veil_color(scene_path)
	_veil.modulate.a = 0.0
	_veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_sync_veil_rect()

	var load_path := scene_path
	if scene_path == "res://scenes/battle/battle.tscn":
		if cursed_armory_active():
			load_path = "res://scenes/battle/cursed_armory/battle.tscn"
		elif cursed_kennels_active():
			load_path = "res://scenes/battle/cursed_kennels/battle.tscn"
		elif last_battery_active():
			load_path = "res://scenes/battle/last_battery/battle.tscn"
		elif qa_battery_trial_factor() != 0:
			load_path = "res://scenes/dev/battery_campaign_trial/battle.tscn"
		elif qa_kennels_trial_active():
			load_path = "res://scenes/dev/kennels_campaign_trial/battle.tscn"
		elif qa_armory_trial_active():
			load_path = "res://scenes/dev/armory_campaign_trial/battle.tscn"
	var profiling := _qa_natural_profile_enabled()
	var load_started := Time.get_ticks_usec() if profiling else 0
	var packed_scene: PackedScene = await _load_scene(load_path)
	var load_us := Time.get_ticks_usec()-load_started if profiling else 0
	if packed_scene == null:
		_reset_veil()
		return

	# Instantiate before the blackout. _ready() does not run until the node is
	# added to the tree, so this removes another chunk of work from the swap.
	var instantiate_started := Time.get_ticks_usec() if profiling else 0
	var next_scene: Node = packed_scene.instantiate()
	var instantiate_us := Time.get_ticks_usec()-instantiate_started if profiling else 0
	if next_scene == null:
		push_error("Could not instantiate scene: %s" % scene_path)
		_reset_veil()
		return

	var fade_out: Tween = create_tween()
	fade_out.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade_out.tween_property(_veil, "modulate:a", 1.0, FADE_OUT_TIME)
	await fade_out.finished

	# Ensure at least one completely covered frame reaches the renderer before
	# any scene-tree mutation or runtime image decoding can block the main loop.
	await RenderingServer.frame_post_draw

	var tree: SceneTree = get_tree()
	var old_scene: Node = tree.current_scene

	# Add the new scene while the old one still exists. There is never a frame
	# where the viewport has no scene beneath the persistent autoload layer.
	var ready_started := Time.get_ticks_usec() if profiling else 0
	tree.root.add_child(next_scene)
	var ready_us := Time.get_ticks_usec()-ready_started if profiling else 0
	tree.current_scene = next_scene
	# D369: chapter transitions retain the same persistent ambience mixer.
	# Table and Battle select their precise location in their own _ready().
	if scene_path.contains("/event/") or scene_path.contains("/reward/"):
		SoundDirector.set_location("castle")
	elif scene_path.contains("/run_end/") or scene_path.contains("/intro/") or scene_path.contains("/class_select/") or scene_path.contains("/main/"):
		SoundDirector.set_location("silence")

	if old_scene != null and old_scene != next_scene:
		old_scene.queue_free()
	if _presentation_to_dismiss != null:
		var presentation: Node = _presentation_to_dismiss.get_ref()
		if is_instance_valid(presentation): presentation.queue_free()
		_presentation_to_dismiss = null

	# Incoming _ready() work (including FileAccess/WebP decoding) runs while the
	# veil is fully opaque. Give layout/runtime art another frame to settle,
	# then wait for an actually rendered incoming frame before revealing it.
	await tree.process_frame
	await tree.process_frame
	await RenderingServer.frame_post_draw

	var fade_in: Tween = create_tween()
	fade_in.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade_in.tween_property(_veil, "modulate:a", 0.0, FADE_IN_TIME)
	await fade_in.finished

	if profiling:
		print("BATTERY_PROFILE_SWAP ", JSON.stringify({"scene":load_path,"load_wall_us":load_us,"instantiate_us":instantiate_us,"add_child_ready_us":ready_us,"transition_wall_us":Time.get_ticks_usec()-load_started}))
	_reset_veil()


func reload_current() -> void:
	var current: Node = get_tree().current_scene
	if current == null:
		return

	var scene_path: String = current.scene_file_path
	if scene_path.is_empty():
		return

	change_to(scene_path)


# 6.9j: explicit disposable headless Battery QA diagnostic only.
# Ordinary F5, native builds and the normal asynchronous path are unchanged.
static func _qa_battery_direct_load_allowed(debug: bool, data_dir: String, display: String, args: PackedStringArray, opt_in: String, has_resolver: bool) -> bool:
	if not debug or display != "headless" or not data_dir.simplify_path().begins_with("/tmp/misdeal-control-") or opt_in != "1" or not has_resolver:
		return false
	var index := args.find("--script")
	return index >= 0 and index == args.rfind("--script") and not args.has("-s") and index + 1 < args.size() and args[index + 1].begins_with("res://scripts/dev/battery_campaign_") and args[index + 1].simplify_path() == args[index + 1]

func _qa_battery_direct_load_enabled() -> bool:
	return _qa_battery_direct_load_allowed(OS.is_debug_build(), OS.get_user_data_dir(), DisplayServer.get_name(), OS.get_cmdline_args(), OS.get_environment("MISDEAL_QA_DIRECT_LOAD"), _qa_battery_trial_resolver.is_valid())

# 6.11: opt-in candidate for measuring main-thread script preparation while
# retaining the existing async scene load, exact veil and ordinary input path.
# This cannot be enabled by F5/F6 or by a release/player profile.
static func _qa_natural_profile_allowed(debug: bool, data_dir: String, display: String, args: PackedStringArray) -> bool:
	if not debug or display not in ["headless","X11"] or not data_dir.simplify_path().begins_with("/tmp/misdeal-control-battery-profile-"):
		return false
	var index := args.find("--script")
	return index>=0 and index==args.rfind("--script") and not args.has("-s") and index+1<args.size() and args[index+1]=="res://scripts/dev/battery_natural_profile_run.gd"

func _qa_natural_profile_enabled() -> bool:
	return _qa_natural_profile_allowed(OS.is_debug_build(),OS.get_user_data_dir(),DisplayServer.get_name(),OS.get_cmdline_args())

static func _qa_scene_script_warm_allowed(debug: bool, data_dir: String, display: String, args: PackedStringArray, opt_in: String) -> bool:
	if not debug or opt_in not in ["1", "boot"] or display not in ["headless", "X11"]:
		return false
	var index := args.find("--script")
	if index < 0 or index != args.rfind("--script") or args.has("-s") or index+1 >= args.size():
		return false
	var driver := args[index+1]
	var profile := data_dir.simplify_path()
	if driver == "res://scripts/dev/battery_registered_smoke.gd":
		return profile.begins_with("/tmp/misdeal-battery610-") and (display == "headless" or (display == "X11" and opt_in == "boot"))
	if driver == "res://scripts/dev/battery_natural_campaign_run.gd":
		return display == "headless" and opt_in == "1" and profile.begins_with("/tmp/misdeal-control-")
	if driver == "res://scripts/dev/battery_natural_profile_run.gd":
		return _qa_natural_profile_allowed(debug,data_dir,display,args)
	if driver == "res://scripts/dev/battery_campaign_guarded_native_run.gd":
		return display == "X11" and profile.begins_with("/tmp/misdeal-control-")
	return false

static func _warm_scene_scripts(scene_path: String) -> Array[Resource]:
	# Keep the script resources alive through the background request. A script
	# compiled on the main thread also resolves its own preloads there.
	var retained: Array[Resource] = []
	var pending: Array[String] = [scene_path]
	var visited: Dictionary = {}
	while not pending.is_empty():
		var path: String = pending.pop_back()
		if visited.has(path): continue
		visited[path] = true
		for dependency: String in ResourceLoader.get_dependencies(path):
			var dep := dependency.get_slice("::", dependency.get_slice_count("::")-1)
			if not dep.begins_with("res://") or visited.has(dep): continue
			if dep.get_extension() == "gd":
				visited[dep] = true
				var script := ResourceLoader.load(dep, "Script")
				if script == null:
					push_error("Scene script warmup failed: " + dep)
				else:
					retained.append(script)
			elif dep.get_extension() in ["tscn", "tres", "scn", "res"]:
				pending.append(dep)
	return retained

func _qa_scene_script_boot_enabled() -> bool:
	return OS.get_environment("MISDEAL_QA_WARM_SCENE_SCRIPTS") == "boot" and _qa_scene_script_warm_allowed(OS.is_debug_build(), OS.get_user_data_dir(), DisplayServer.get_name(), OS.get_cmdline_args(), "boot")

func _prepare_boot_scene_scripts() -> void:
	# Before the first visible scene (autoload _ready). Never rewarm each Main
	# Continue, and never emit input, load saves or instantiate a scene here.
	var start := Time.get_ticks_usec()
	var memory_before := OS.get_static_memory_usage()
	var before_scene := get_tree().current_scene == null
	var initial_frames := Engine.get_process_frames()
	var paths: Array[String] = []
	paths.assign(BOOT_STAGED_SCENES)
	var args := OS.get_cmdline_args()
	var driver := args[args.find("--script")+1]
	if DisplayServer.get_name() == "X11" and driver == "res://scripts/dev/battery_campaign_guarded_native_run.gd":
		paths.append_array(BOOT_NATIVE_ADDITIONAL_SCENES)
	elif driver == "res://scripts/dev/battery_natural_profile_run.gd":
		for path: String in BOOT_NATIVE_ADDITIONAL_SCENES:
			if not path.begins_with("res://scenes/dev/"):
				paths.append(path)
	for path: String in paths:
		var scripts := _warm_scene_scripts(path)
		for script: Resource in scripts:
			_boot_scene_scripts[script.resource_path] = script
		_boot_prepared_paths.append(path)
	print("SCENE_SCRIPT_BOOT ", JSON.stringify({"before_scene": before_scene, "initial_frames": initial_frames, "paths": _boot_prepared_paths, "unique_scripts": _boot_scene_scripts.size(), "main_thread_us": Time.get_ticks_usec()-start, "static_memory_delta_bytes": OS.get_static_memory_usage()-memory_before}))

func _load_scene(scene_path: String) -> PackedScene:
	if _qa_battery_direct_load_enabled():
		return ResourceLoader.load(scene_path, "PackedScene") as PackedScene
	var kennels_loader := preload("res://scripts/dev/qa_kennels_scene_loader.gd")
	var kennels_warm: bool = kennels_loader.enabled()
	var prepared_scripts: Array[Resource] = []
	var warm_enabled := _qa_scene_script_warm_allowed(OS.is_debug_build(), OS.get_user_data_dir(), DisplayServer.get_name(), OS.get_cmdline_args(), OS.get_environment("MISDEAL_QA_WARM_SCENE_SCRIPTS"))
	var warm_us := 0
	if kennels_warm or warm_enabled:
		var start := Time.get_ticks_usec()
		prepared_scripts = kennels_loader.prepare(scene_path) if kennels_warm else _warm_scene_scripts(scene_path)
		warm_us = Time.get_ticks_usec()-start
	var request_start := Time.get_ticks_usec()
	# Threaded loading keeps the outgoing scene on screen instead of freezing on
	# an empty viewport. Cached scenes may report ERR_BUSY; load_threaded_get()
	# still resolves them through the existing request/cache.
	var request_error: Error = ResourceLoader.load_threaded_request(
		scene_path,
		"PackedScene",
		not (warm_enabled or kennels_warm)
	)

	if request_error != OK and request_error != ERR_BUSY:
		push_warning(
			"Threaded scene load request failed for '%s': %s. Falling back to cached/direct load."
			% [scene_path, error_string(request_error)]
		)
		return ResourceLoader.load(scene_path, "PackedScene") as PackedScene

	var progress: Array = []
	while true:
		var status: int = ResourceLoader.load_threaded_get_status(scene_path, progress)
		match status:
			ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				await get_tree().process_frame
			ResourceLoader.THREAD_LOAD_LOADED:
				var loaded := ResourceLoader.load_threaded_get(scene_path) as PackedScene
				if kennels_warm:
					print("KENNELS_SCRIPT_WARM ", JSON.stringify({"scene":scene_path,"scripts":prepared_scripts.size(),"prepare_us":warm_us,"threaded_wait_us":Time.get_ticks_usec()-request_start,"subthreads":false,"loaded":loaded!=null}))
				elif warm_enabled:
					print("SCENE_SCRIPT_WARM ", JSON.stringify({"scene": scene_path, "scripts": prepared_scripts.size(), "main_thread_us": warm_us, "threaded_wait_us": Time.get_ticks_usec()-request_start, "subthreads": false, "loaded": loaded != null, "boot_prepared": _boot_prepared_paths.has(scene_path)}))
				return loaded
			ResourceLoader.THREAD_LOAD_FAILED:
				push_error("Threaded scene load failed: %s" % scene_path)
				return null
			ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				# A cached resource may not have an active threaded request.
				return ResourceLoader.load(scene_path, "PackedScene") as PackedScene
			_:
				push_error("Unexpected threaded load state for: %s" % scene_path)
				return null

	return null


func _sync_veil_rect() -> void:
	if _veil == null:
		return
	_veil.position = Vector2.ZERO
	_veil.size = get_viewport().get_visible_rect().size


func _get_veil_color(scene_path: String) -> Color:
	if scene_path.contains("/battle/"):
		return Color(0.026, 0.006, 0.010, 1.0)
	if scene_path.contains("/reward/"):
		return Color(0.022, 0.013, 0.006, 1.0)
	if scene_path.contains("/event/"):
		return Color(0.020, 0.006, 0.014, 1.0)
	if scene_path.contains("/run_end/"):
		return Color(0.012, 0.006, 0.020, 1.0)
	return VEIL_COLOR


func _reset_veil() -> void:
	_presentation_to_dismiss = null
	_veil.color = VEIL_COLOR
	_veil.modulate.a = 0.0
	_veil.visible = false
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false
