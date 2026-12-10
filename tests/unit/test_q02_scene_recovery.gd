extends GutTest

const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")

var original_scene: Node
var fixture_owner: Node
var recovered: Node
var target_path := ""
var old_save: RefCounted
var old_memory: RefCounted
var old_archive: RefCounted

func before_each() -> void:
	original_scene = get_tree().current_scene
	old_save = SAVE.shared
	old_memory = MEMORY.shared
	old_archive = ARCHIVE.shared
	SAVE.shared = SAVE.new()
	MEMORY.shared = MEMORY.new()
	ARCHIVE.shared = ARCHIVE.new()
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.current_offer_ids.assign(["debtor_bones", "ash_rest"])
	RunState.wizard_mark_card_id = "debtor_bones"
	target_path = "user://q02_scene_recovery_%d.tscn" % Time.get_ticks_usec()
	fixture_owner = Node.new()
	fixture_owner.name = "Q02OutgoingScene"
	get_tree().root.add_child(fixture_owner)
	get_tree().current_scene = fixture_owner

func after_each() -> void:
	get_tree().current_scene = original_scene
	SceneTransition._clear_scene_retry()
	if is_instance_valid(fixture_owner): fixture_owner.free()
	if is_instance_valid(recovered): recovered.free()
	if FileAccess.file_exists(target_path): DirAccess.remove_absolute(target_path)
	RunState.reset_run()
	SAVE.shared = old_save
	MEMORY.shared = old_memory
	ARCHIVE.shared = old_archive

func _retry() -> Button:
	return SceneTransition.get_node_or_null("SceneRetryLayer/SceneRetryDialog/Panel/RetrySceneButton") as Button

func test_failed_scene_load_retries_same_route_without_reapplying_choice() -> void:
	assert_true(RunState.choose_card("debtor_bones"))
	var selected: Dictionary = SAVE.instance().snapshot(RunState).state
	assert_false(ResourceLoader.exists(target_path))
	await SceneTransition.change_to(target_path)
	assert_false(SceneTransition._busy)
	assert_false(SceneTransition._veil.visible)
	assert_eq(get_tree().current_scene, fixture_owner)
	assert_eq(SAVE.instance().snapshot(RunState).state, selected)
	var retry := _retry()
	assert_not_null(retry)
	if retry == null: return
	retry.pressed.emit()
	await get_tree().process_frame
	assert_false(SceneTransition._busy)
	assert_eq(get_tree().current_scene, fixture_owner)
	assert_eq(SAVE.instance().snapshot(RunState).state, selected)
	retry = _retry()
	assert_not_null(retry)
	if retry == null: return
	# Restore the missing destination using a real, isolated PackedScene.
	var target := Node.new()
	target.name = "Q02RecoveredScene"
	var packed := PackedScene.new()
	assert_eq(packed.pack(target), OK)
	target.free()
	assert_eq(ResourceSaver.save(packed, target_path), OK)
	retry.pressed.emit()
	# Existing headless campaign drivers emit frame_post_draw explicitly;
	# keep the real threaded load, fade and scene swap, not a router mock.
	for index in range(100):
		await get_tree().create_timer(0.02).timeout
		if DisplayServer.get_name() == "headless":
			RenderingServer.frame_post_draw.emit()
		if not SceneTransition._busy:
			break
	assert_false(SceneTransition._busy, "Recovered scene swap completed")
	recovered = get_tree().current_scene
	if recovered == fixture_owner:
		recovered = null
	assert_not_null(recovered)
	if recovered != null:
		assert_eq(recovered.scene_file_path, target_path)
		assert_eq(String(recovered.name), "Q02RecoveredScene")
	assert_null(_retry())
	assert_eq(SAVE.instance().snapshot(RunState).state, selected, "No second payment, discard, or new RNG draw")
