extends CanvasLayer
## Only confirmed profile commits feed this queue. No gameplay/input ownership.
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const CATALOG := preload("res://scripts/core/achievement_catalog.gd")
const UI := preload("res://scripts/ui/wizard_reliquary.gd")

var _archive: RefCounted
var _queue: Array[String] = []
var _panel: Panel
var _heading: Label
var _names: Label
var _timer: Timer


func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	var surface := Control.new()
	surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(surface)
	_panel = UI.VISUAL.plaque(surface, Rect2(22, 142, 398, 118))
	_panel.name = "AchievementToast"
	_heading = UI.caption(_panel, Rect2(12, 8, 374, 25), "", 16, UI.GOLD)
	_names = UI.caption(_panel, Rect2(12, 34, 374, 75), "", 18, UI.COPY)
	_panel.hide()
	_timer = Timer.new()
	_timer.one_shot = true
	add_child(_timer)
	_timer.timeout.connect(_show_next)
	bind_archive(ARCHIVE.instance())

func _presentation_blocked() -> bool:
	var transition := get_tree().root.get_node_or_null("SceneTransition")
	if transition != null and bool(transition.get("_busy")):
		return true
	for blocker in get_tree().get_nodes_in_group("achievement_notice_blocker"):
		if blocker is CanvasItem and blocker.is_visible_in_tree():
			return true
	var scene := get_tree().current_scene
	if scene == null:
		return false
	var path := scene.scene_file_path
	if path.begins_with("res://scenes/event/") or path.begins_with("res://scenes/reward/") or path.begins_with("res://scenes/travel/") or path.begins_with("res://scenes/intro/") or path.begins_with("res://scenes/run_end/"):
		return true
	# The Act II controller embeds Travel, epilogue and battles in one scene.
	if "comic" in scene and is_instance_valid(scene.comic):
		return true
	var deck: Node = scene
	if "deck" in scene and is_instance_valid(scene.deck):
		deck = scene.deck
	# A queued batch occupies the upper-left card art at 1280×720. Keep it
	# pending during decisions and the table's exclusive reading windows.
	if deck.has_method("has_table_modal") and deck.has_table_modal():
		return true
	return "phase" in deck and deck.phase in ["card", "travel", "epilogue", "done"]


func _process(_delta: float) -> void:
	if _timer == null:
		return
	var blocked := _presentation_blocked()
	_timer.paused = blocked
	# Keep the lower edge above the lifted-card caption on the open road.
	if not blocked and (not _timer.is_stopped() or not _queue.is_empty()):
		_panel.position.y = 72 if get_tree().get_first_node_in_group("road_table_hud") != null else 142
	if blocked:
		_panel.hide()
	elif not _timer.is_stopped():
		_panel.show()
	elif not _queue.is_empty():
		_show_next()


func bind_archive(archive: RefCounted) -> void:
	# Never carry test-profile toasts into the player profile (or vice versa).
	if _archive != archive and _timer != null:
		_queue.clear()
		_timer.stop()
		_panel.hide()
	if _archive != null and _archive.achievements_unlocked.is_connected(enqueue):
		_archive.achievements_unlocked.disconnect(enqueue)
	_archive = archive
	_archive.achievements_unlocked.connect(enqueue)


func enqueue(ids: Array[String]) -> void:
	_queue.append_array(ids)
	if _timer.is_stopped() and not _presentation_blocked():
		_show_next()


func _show_next() -> void:
	if _presentation_blocked():
		_panel.hide()
		return
	if _queue.is_empty():
		_panel.hide()
		return
	var batch: Array[String] = []
	while not _queue.is_empty() and batch.size() < 3:
		batch.append(CATALOG.title(_queue.pop_front()))
	_heading.text = "ДОСТИЖЕНИЕ ОТКРЫТО" if batch.size() == 1 else "ДОСТИЖЕНИЯ ОТКРЫТЫ · %d" % batch.size()
	_names.text = "\n".join(batch)
	_panel.show()
	_panel.modulate.a = 0.0
	create_tween().tween_property(_panel, "modulate:a", 1.0, 0.16)
	_timer.start(3.4)
