extends "res://scripts/dev/d315_card_ds3_gallery.gd"
## Options-first art review using the real DS3 card widget and its full reader.
## No RunState alias, no campaign write and no candidate is selected here.
const CARD := preload("res://resources/cards/qa_combat_diversity/armory_trial.tres")
const ART_DIR := "res://assets/pixel/card_unification_v1/qa_armory/"
const VARIANTS := [
	["a","A · ПРОБУЖДЕНИЕ"],
	["b","B · ТРИ ЗАЩИТНИКА"],
	["c","C · ПЕРЕД ЗАМАХОМ"],
	["control","СЕЙЧАС · ФОН"],
]

func _ready() -> void:
	super._ready()
	get_node("GalleryHeading").text = "ПРОКЛЯТАЯ ОРУЖЕЙНАЯ · ИЛЛЮСТРАЦИЯ КАРТЫ"
	# The same four-column DS3 geometry, not a generated card/frame.
	details_label.text = "A / B / C — кандидаты на выбор · справа текущая временная подложка · нажмите карту для крупного просмотра"
	get_node("CardScroll").position.y = 115.0
	get_node("CardScroll").size.y = 545.0

func _populate() -> void:
	for item in VARIANTS:
		var key: String = item[0]
		var texture := load(CARD.art_path if key == "control" else ART_DIR+key+".webp") as Texture2D
		if texture == null or (key != "control" and texture.get_size() != Vector2(448,274)):
			missing_art.append(key)
			push_error("ARMORY_CARD_GALLERY_FAIL: invalid "+key)
		_card_widget(CARD.title, CARD.type_label + (" · " + key.to_upper() if key != "control" else ""), CARD.card_text, texture, key)
		var button := gallery_grid.get_node("Card_"+key) as Button
		var label := button.get_node("Hint") as Label
		label.text = item[1]
		SKIN.fit_table_copy(label,16,13,1)
		card_count += 1
