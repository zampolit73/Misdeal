extends SceneTree
## Run only on a disposable profile. This records real Reward scenes, input,
## disk save and Table return without playing the fight on every capture.
const REWARD := "res://scenes/reward/reward.tscn"
const TABLE := "res://scenes/table/table.tscn"
const IDS: Array[String] = ["knight_executioner", "ranger_longshot", "mage_glass_heart"]
const PATHS := {
	"knight": ["knight_iron_oath", "knight_executioner", "knight_cleaver"],
	"ranger": ["ranger_arrowstorm", "ranger_longshot", "ranger_beast_trail"],
	"mage": ["mage_wildfire", "mage_glass_heart", "mage_overload"]
}
var state: Node
var compact := false
var frame_number := 0

func _initialize() -> void:
	if OS.get_environment("MISDEAL_GLASS_REVIEW") != "1":
		quit(2)
		return
	compact = "--compact" in OS.get_cmdline_user_args()
	create_timer(55.0).timeout.connect(func(): quit(1))
	call_deferred("review")

func frames(count: int) -> void:
	for j in count:
		await process_frame
		await RenderingServer.frame_post_draw
		frame_number += 1

func point(at: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = at
	event.global_position = at
	root.push_input(event, true)

func click(at: Vector2, button := MOUSE_BUTTON_LEFT) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = button
		event.position = at
		event.global_position = at
		event.pressed = down
		root.push_input(event, true)

func key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.pressed = down
		event.keycode = code
		root.push_input(event, true)

func still(tag: String) -> void:
	print("A1_FRAME ", tag, " ", frame_number)
	var prefix := "small_" if compact else "full_"
	var path := "/tmp/review/" + prefix + tag + ".jpg"
	assert(root.get_texture().get_image().save_jpg(path,0.94) == OK)

func open_reward() -> Control:
	var scene := load(REWARD).instantiate() as Control
	root.add_child(scene)
	current_scene = scene
	return scene.get_node("HeroDevelopment") as Control

func check_copy(panel: Control) -> void:
	for label in panel.find_children("*", "Label",true,false):
		if label.text.is_empty():
			continue
		var font: Font = label.get_theme_font("font")
		var pt: int = label.get_theme_font_size("font_size")
		for line in str(label.text).split("\n"):
			assert(font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x <= label.size.x+1, str(label.get_path())+" "+line)

func solo(role: String, count: int) -> void:
	state.reset_run()
	assert(state.choose_protagonist(role))
	state.active_card_id = "graveyard_ambush"
	state.last_battle_won = true
	var offers: Array = PATHS[role].duplicate()
	while offers.size() > count:
		assert(state.add_hero_upgrade(offers.pop_back()))
	state.current_major_upgrade_offer_ids.assign(offers)
	var panel := open_reward()
	assert(panel._buttons.size() == count)
	var seen := {}
	for i in count:
		var option := panel.get_node("Option%d" % i) as Button
		var art_id: int = option.get_meta("glass_id")
		assert(not seen.has(art_id))
		seen[art_id] = true
		assert(option.get_node("Title").text == state.get_hero_upgrade(offers[i]).title)
		if compact:
			option.grab_focus()
		else:
			point(option.get_global_rect().get_center())
		await frames(6 if compact else 26)
		assert(panel._active == i)
		if i == 0:
			check_copy(panel)
			still(role+str(count))
	assert(state.hero_upgrade_ids.size() == 3-count)
	var old := current_scene
	current_scene = null
	old.queue_free()
	await frames(1)

func review() -> void:
	state = root.get_node("RunState")
	# --script loads before autoloads. Resolve this dependency only once
	# RunState and its pause menu can be referenced by the save service.
	var save: RefCounted = load("res://scripts/core/run_save_service.gd").instance()
	save.path = ""
	for role in PATHS:
		await solo(role,3)
	if compact:
		await solo("mage",2)
		await solo("knight",1)
		print("SMOKED_GLASS_COMPACT_PASS ",root.size)
		quit()
		return

	state.reset_run()
	assert(state.choose_protagonist("knight"))
	assert(state.recruit_companion("ranger", "QA"))
	assert(state.recruit_companion("mage", "QA"))
	state.active_card_id = "iron_wall"
	state.remaining_card_ids.erase("iron_wall")
	state.selected_encounter_path = state.get_active_card().target_path
	state.last_battle_won = true
	state.gold = 65
	state.cards_resolved = 4
	state.mark_fate_milestone_shown(4)
	state.current_major_upgrade_offer_ids.assign(IDS)
	save.path = "user://glass_review_slot.json"
	assert(save.write_slot(state,REWARD,"major_upgrade"))
	state.current_major_upgrade_offer_ids.clear()
	assert(save.continue_scene(state,save.read_slot(state)) == REWARD)
	var panel := open_reward()
	assert(current_scene.option_ids == IDS and panel.has_node("SmokedGlass"))
	check_copy(panel)
	var ranger := panel.get_node("Option1") as Button
	var at := ranger.get_global_rect().get_center()
	var preview: Dictionary = state.get_effective_hero_stats("ranger",0.,null,state.get_hero_upgrade(IDS[1]))
	print("A1_TRIO ",frame_number)
	point(panel.get_node("Option0").get_global_rect().get_center())
	await frames(32)
	point(panel.get_node("Option2").get_global_rect().get_center())
	await frames(32)
	point(at)
	await frames(32)
	still("trio")
	click(at,MOUSE_BUTTON_RIGHT)
	await frames(13)
	var reader: Control = current_scene._details
	assert(is_instance_valid(reader) and reader.lore_title.text == ranger.get_node("Title").text)
	assert(reader.lore_body.text == ranger.accessibility_description)
	still("details")
	await frames(35)
	key(KEY_END)
	await frames(7)
	still("details_end")
	await frames(40)
	key(KEY_ESCAPE)
	await frames(6)
	assert(current_scene._details == null and root.gui_get_focus_owner() == ranger)
	key(KEY_RIGHT)
	assert(panel._active == 2)
	key(KEY_LEFT)
	assert(panel._active == 1)
	key(KEY_F)
	await frames(3)
	assert(is_instance_valid(current_scene._details))
	key(KEY_ESCAPE)
	await frames(5)
	assert(state.hero_upgrade_ids.is_empty() and state.gold == 65)
	assert(panel._active == 1)
	await frames(22)
	print("A1_CLICK ",frame_number)
	click(at)
	click(at)
	await frames(12)
	still("seal")
	for i in 260:
		await frames(1)
		if current_scene != null and current_scene.scene_file_path == TABLE and not root.get_node("SceneTransition")._busy:
			break
	assert(current_scene != null and current_scene.scene_file_path == TABLE)
	await frames(53)
	still("return")
	var disk: Dictionary = save.read_slot(state)
	assert(not disk.is_empty() and disk.scene == TABLE)
	assert(disk.state.hero_upgrade_ids == [IDS[1]] and disk.state.claimed_upgrade_tiers.count(1) == 1)
	assert(disk.state.gold == 90 and disk.state.cards_resolved == 5 and disk.state.active_card_id.is_empty())
	var actual: Dictionary = state.get_effective_hero_stats("ranger")
	for field in ["damage","attack_rate","attack_range","minimum_range"]:
		assert(is_equal_approx(actual[field],preview[field]))
	assert(state.hero_upgrade_ids == [IDS[1]] and state.gold == 90)
	print("SMOKED_GLASS_PASS ",disk.state.hero_upgrade_ids," ",disk.state.gold," ",disk.scene)
	quit()
