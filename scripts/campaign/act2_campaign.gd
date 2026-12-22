extends "res://scripts/dev/act2_campaign_handoff_preview.gd"
## Production route. The same comic/deck, now from the one atomic campaign slot.
const ROUTER := preload("res://scripts/core/scene_router.gd")

func _ready() -> void:
	if not _entry_allowed():
		_show_error("Сохранение кампании недоступно.")
		return
	var data: Dictionary=SAVE.instance().read_slot(RunState)
	if data.is_empty():
		_show_error(SAVE.instance().error_message)
		return
	if data.version==SAVE.CAMPAIGN_SCHEMA:
		var candidate: Control=DECK.instantiate()
		_configure_deck(candidate)
		add_child(candidate)
		candidate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if not candidate.resume_campaign(data):
			candidate.queue_free()
			_show_error("Не удалось восстановить кампанию. Файл не изменён.")
			return
		deck=candidate
		return
	checkpoint_path=SAVE.instance().path
	super._ready()
	if is_instance_valid(comic):
		comic.enable_player_presentation()

func _entry_allowed() -> bool:
	return not SAVE.instance().path.is_empty()

func _configure_deck(candidate: Control) -> void:
	candidate.campaign_live=true
	# Both fresh landing and Continue instantiate the same holder before setup.
	candidate.route.road_favors_enabled = true
	candidate.route.market_build_choices_enabled = true

func campaign_checkpoint_available() -> bool:
	return is_instance_valid(deck) and deck.campaign_checkpoint_available()

func campaign_checkpoint() -> bool:
	return is_instance_valid(deck) and deck.campaign_checkpoint()

func _show_error(message: String) -> void:
	super._show_error(message if not message.is_empty() else "Сохранение не найдено.")
	error_label.text=(message if not message.is_empty() else "Сохранение не найдено.")+"\n\nИсходный файл не изменён."
	var back:=Button.new()
	back.text="В ГЛАВНОЕ МЕНЮ"
	back.position=Vector2(470,540)
	back.size=Vector2(340,58)
	back.pressed.connect(func(): ROUTER.change_to(self,"res://scenes/main/main.tscn"))
	add_child(back)
	back.grab_focus()

func has_table_modal() -> bool:
	return is_instance_valid(deck) and deck.has_table_modal()

func close_table_modal() -> bool:
	return is_instance_valid(deck) and deck.close_table_modal()
