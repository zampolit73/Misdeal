extends CanvasLayer
const SAVE := preload("res://scripts/core/run_save_service.gd")
const PAUSE_VISUAL := preload("res://scripts/ui/pause_menu_visual.gd")
const SYSTEM_DIALOG := preload("res://scripts/ui/system_dialog.gd")
const ROUTER := preload("res://scripts/core/scene_router.gd")
var menu: Control
var _exiting := false
var timer := 0.0
var last_signature := ""
var status: Label
var previous_focus: Control

func _ready() -> void:
	layer=100
	process_mode=Node.PROCESS_MODE_ALWAYS

func safe_scene() -> String:
	var scene := get_tree().current_scene
	if scene == null: return ""
	var path := scene.scene_file_path
	if path==SAVE.CAMPAIGN:
		return path if scene.campaign_checkpoint_available() else ""
	if path==SAVE.TABLE:
		var encounter := scene.get_node_or_null("TableEncounter")
		if encounter != null:
			return SAVE.TABLE if encounter.scene_file_path == "res://scenes/event/act_choice.tscn" and encounter.get("resolved") else ""
		if not RunState.camp_stop.is_empty(): return path
		if scene.get("selection_locked") or scene.get("deal_in_progress"): return ""
		return path
	if path==SAVE.REWARD:
		for button in scene.get("reward_buttons"):
			if not button.disabled: return path
	if path=="res://scenes/event/act_choice.tscn" and scene.get("resolved"):
		return SAVE.TABLE
	if path=="res://scenes/run_end/run_end.tscn": return SAVE.TABLE
	return ""

func checkpoint(automatic: bool = false) -> bool:
	var path := safe_scene()
	if path.is_empty(): return false
	if path == SAVE.CAMPAIGN:
		return false if automatic else get_tree().current_scene.campaign_checkpoint()
	var phase := str(get_tree().current_scene.get("reward_mode")) if path == SAVE.REWARD else ""
	var service := SAVE.instance()
	var key := _signature(service.snapshot(RunState, path, phase))
	if automatic:
		if key == last_signature:
			return true
		# Continue can enter a settled scene before this menu has a cached key.
		# Do not rotate a distinct backup just to update the timestamp.
		if not service.path.is_empty() and FileAccess.file_exists(service.path):
			var stored: Dictionary = service.read_slot(RunState)
			if stored.is_empty():
				return false
			if stored.version == SAVE.SCHEMA and _signature(stored) == key:
				last_signature = key
				return true
	var preview := ""
	if phase == "elite_artifact":
		preview = get_tree().current_scene.elite_preview_id()
	if not service.write_slot(RunState, path, phase, preview):
		return false
	last_signature = key
	return true


func _signature(snapshot: Dictionary) -> String:
	# Both inputs are disposable snapshots. Keep scene, reward phase and run UID.
	snapshot.erase("saved_at")
	snapshot.erase("elite_preview")
	return var_to_bytes(snapshot).hex_encode()


func _process(delta: float) -> void:
	if get_tree().paused: return
	timer += delta
	if timer < 0.5: return
	timer = 0
	if RunState.has_chosen_protagonist():
		checkpoint(true)


func _unhandled_key_input(event: InputEvent) -> void:
	if _exiting: return
	if not(event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE): return
	var transition := get_tree().root.get_node_or_null("SceneTransition")
	if transition != null and transition.get("_busy"): return
	var scene:=get_tree().current_scene
	if scene==null or scene.scene_file_path.contains("/main/") or scene.scene_file_path.contains("/intro/") or scene.scene_file_path.contains("/archive/"): return
	if is_instance_valid(menu):
		var dialog := menu.get_node_or_null("SystemDialog")
		if is_instance_valid(dialog) and dialog.visible:
			dialog.cancel()
		else:
			close_menu()
	elif scene.has_method("close_table_modal") and scene.close_table_modal():
		get_viewport().set_input_as_handled()
		return
	else:
		# Existing modal owners always close before the pause menu can open.
		for key in ["card_lore_inspect","fate_spread_overlay","squad_status","_details"]:
			var modal: Variant=scene.get(key)
			if is_instance_valid(modal):
				if modal.has_method("close"): modal.close()
				else: modal.queue_free()
				get_viewport().set_input_as_handled()
				return
		open_menu()
	get_viewport().set_input_as_handled()

func open_menu() -> void:
	if is_instance_valid(menu): return
	var scene := get_tree().current_scene
	if scene != null and scene.has_method("has_table_modal") and scene.has_table_modal():
		return
	previous_focus = get_viewport().gui_get_focus_owner()
	menu=Control.new()
	menu.name = "PauseMenuVisualV1"
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(menu)
	var can_save := not safe_scene().is_empty()
	var message := "В бою загрузка вернёт\nк контрольной точке."
	if not can_save:
		message = "Сохранение недоступно сейчас.\nЗагрузка вернёт к контрольной точке."
	if not SAVE.instance().error_message.is_empty():
		message = SAVE.instance().error_message
	var callbacks: Array[Callable] = [close_menu, save_now, load_now, save_exit, main_menu]
	status = PAUSE_VISUAL.build(menu, callbacks, can_save, message)
	RunState.get_node("PlayerSettings").mount(menu, Vector2(558, 655))
	get_tree().paused=true

func close_menu() -> void:
	get_tree().paused=false
	if is_instance_valid(menu):
		menu.hide()
		menu.queue_free()
	menu=null
	if is_instance_valid(previous_focus): previous_focus.grab_focus()
	previous_focus=null

func save_now() -> void:
	status.text="Сохранено." if checkpoint() else SAVE.instance().error_message

func save_exit() -> void:
	if _exiting: return
	if not checkpoint():
		status.text=SAVE.instance().error_message
		return
	_exiting = true
	var audio := get_tree().current_scene.get_node_or_null("TableAudio")
	menu.process_mode = Node.PROCESS_MODE_DISABLED
	if audio != null:
		await audio.release_for_exit()
	else:
		await SoundDirector.release_for_exit()
	get_tree().quit()

func load_now() -> void:
	var data: Dictionary=SAVE.instance().read_slot(RunState)
	var target: String=SAVE.instance().continue_scene(RunState,data)
	if target.is_empty():
		status.text=SAVE.instance().error_message if not SAVE.instance().error_message.is_empty() else "Нет незавершённого сохранения."
		return
	close_menu()
	ROUTER.change_to(self,target)

func main_menu() -> void:
	if not is_instance_valid(menu) or menu.get_node_or_null("SystemDialog") != null:
		return
	var confirm := SYSTEM_DIALOG.new()
	confirm.name = "SystemDialog"
	menu.add_child(confirm)
	confirm.present_return_to_menu(func():
		close_menu()
		ROUTER.change_to(self,"res://scenes/main/main.tscn"))
