extends "res://scripts/ui/main_menu_table.gd"
## Debug-only wrapper. All synthetic persistence belongs here, never in the table presentation.
const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
@export_enum("empty", "valid", "corrupt") var preview_mode: String = "valid"
var fixture_path := ""
var fixture_ready := false
var _menu_caption: Label

func _ready() -> void:
	if not OS.is_debug_build():
		queue_free()
		return
	_prepare_isolated_profile()
	if not fixture_ready:
		push_error("MENU_V3: isolated profile setup failed")
		return
	super._ready()
	_menu_caption = CARD_SKIN.label(self, "PreviewCaption", "V3 · КАНДИДАТ АРТА" if motion_preview and canonical_art_preview else ("V3 · ПРОБА АНИМАЦИИ · ВРЕМЕННЫЙ АРТ" if motion_preview else "V3 · ПРОТОТИП КОМПОНОВКИ · ВРЕМЕННЫЙ АРТ"), Rect2(815, 14, 445, 28), 14, CARD_SKIN.MUTED)

func _prepare_isolated_profile() -> void:
	# Do not open any real save, memory, or archive path, even when launched
	# directly from the editor. Fresh unique synthetic slot per preview.
	SAVE.shared = SAVE.new()
	MEMORY.shared = MEMORY.new()
	ARCHIVE.shared = ARCHIVE.new()
	fixture_path = "user://qa_menu_v3_%s_%s.json" % [str(OS.get_process_id()), str(Time.get_ticks_usec())]
	SAVE.shared.path = fixture_path
	RunState.reset_run()
	# Choosing a protagonist writes a checkpoint automatically. Only the
	# valid fixture may do so; empty must have no file at all.
	if preview_mode == "valid":
		RunState.choose_protagonist("ranger")
		RunState.get_offer_cards()
		fixture_ready = SAVE.shared.write_slot(RunState)
	elif preview_mode == "corrupt":
		var file := FileAccess.open(fixture_path, FileAccess.WRITE)
		if file != null:
			file.store_string("invalid synthetic checkpoint")
			file.close()
			fixture_ready = true
	else:
		fixture_ready = not FileAccess.file_exists(fixture_path)

