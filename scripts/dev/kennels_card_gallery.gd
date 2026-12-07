extends "res://scripts/dev/d315_card_ds3_gallery.gd"
## Selected original B, QA-only, actual DS3 card skin and reader.
const CARD := preload("res://resources/cards/qa_combat_diversity/kennels_trial.tres")

func _ready() -> void:
	super._ready()
	get_node("GalleryHeading").text = "КАРАУЛЬНАЯ ПСАРНЯ · ИЛЛЮСТРАЦИЯ КАРТЫ"
	details_label.text = "B — утверждено · исходная композиция без обрезки · ЛКМ/ПКМ — раскрыть карту"
	gallery_grid.columns = 1
	gallery_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	# Preserve the wide authored illustration in the full reader, not a portrait crop.
	detail_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

func _populate() -> void:
	var texture := load(CARD.art_path) as Texture2D
	if texture == null or texture.get_size() != Vector2(448, 274):
		missing_art.append("b")
		push_error("KENNELS_CARD_GALLERY_FAIL: selected B texture")
		return
	_card_widget(CARD.title, CARD.type_label, CARD.card_text, texture, "b")
	var button := gallery_grid.get_node("Card_b") as Button
	var hint := button.get_node("Hint") as Label
	hint.text = "B · УТВЕРЖДЕНО"
	SKIN.fit_table_copy(hint, 16, 13, 1)
	button.gui_input.connect(_card_right_click.bind(button, texture))
	card_count += 1

func _card_right_click(event: InputEvent, button: Button, texture: Texture2D) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		_show_full_copy(CARD.title, CARD.type_label, CARD.card_text, texture)
		button.accept_event()
