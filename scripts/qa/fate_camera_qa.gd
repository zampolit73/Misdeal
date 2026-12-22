extends Node
## CI-only autoload. Each take starts in an isolated, disposable profile.
const THREAD := preload("res://scripts/table/journey_thread.gd")
const IDS := ["whispering_well", "moon_seal", "bone_patrol", "ash_rest",
	"rattling_bridge", "bone_crush", "black_altar", "chained_prisoner",
	"iron_wall", "last_bell", "bone_tax", "echo_crypt"]
const REJECTED := ["false_weights", "grave_bell", "jack", "debtor_bones", "candle_seller",
	"bone_shepherd", "bone_swarm", "gallows_volley", "last_camp", "wizard_tithe", "faceless_card", "curse_forge"]
var out := OS.get_environment("MISDEAL_FATE_TEST")

func _ready() -> void:
	if not out.is_empty() and OS.get_user_data_dir().begins_with("/tmp/misdeal-fate-"):
		_test.call_deferred()
		get_tree().create_timer(32.0).timeout.connect(func(): get_tree().quit(2))

func _frames(n: int, movie := "") -> void:
	for i in n:
		await RenderingServer.frame_post_draw
		if not movie.is_empty():
			var image := get_viewport().get_texture().get_image()
			assert(image.save_jpg(out.path_join("%s_%03d.jpg" % [movie, i]), 0.95) == OK)

func _snap(label: String) -> void:
	await RenderingServer.frame_post_draw
	assert(get_viewport().get_texture().get_image().save_png(out.path_join(label+".png")) == OK)
	print("CAPTURE ", label)

func _key(key: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = key
		e.physical_keycode = key
		e.pressed = pressed
		Input.parse_input_event(e)
		await get_tree().process_frame

func _take(n: int, automatic: bool) -> void:
	RunState.reset_run()
	assert(RunState.choose_protagonist("knight"))
	RunState.gold = 37
	RunState.wizard_wager_slots.clear()
	RunState.wizard_meddling_slots.clear()
	for i in n:
		RunState.active_card_id = IDS[i]
		RunState.active_rejected_card_id = REJECTED[i]
		RunState.last_battle_won = true
		RunState.complete_active_card()
		RunState.camp_stop.clear()
	RunState.fate_spread_last_milestone_shown = n - 4 if automatic else n
	RunState.current_offer_ids.assign(["lost_purse", "graveyard_ambush"] if n < 12 else ["bone_warden"])
	if automatic:
		var prior := THREAD.snapshot(RunState, 1, n, IDS[n-1])
		prior.art = null
		prior.session = RunState.get_meta("battle_plan_drafts", {})
		RunState.set_meta(THREAD.KEY, prior)
	var offers := RunState.current_offer_ids.duplicate()
	var history := RunState.fate_choice_history.duplicate(true)
	assert(get_tree().change_scene_to_file("res://scenes/table/table.tscn") == OK)
	await get_tree().scene_changed
	var table := get_tree().current_scene
	var tag := str(n)
	if not automatic:
		await _frames(48)
		assert(table.can_open_table_modal())
		await _snap("table"+tag)
		await _key(KEY_R)
	await _frames(96 if automatic else 54, "zoom"+tag)
	assert(is_instance_valid(table.fate_spread_overlay))
	await _snap("open"+tag)
	await _key(KEY_ESCAPE)
	await _frames(23, "back"+tag)
	assert(table.can_open_table_modal() and offers == RunState.current_offer_ids)
	assert(history == RunState.fate_choice_history)
	await _snap("return"+tag)

func _test() -> void:
	await _frames(24)
	await _take(4, false)
	await _take(8, true)
	await _take(12, true)
	print("FATE_CAMERA_PASS")
	get_tree().quit()
