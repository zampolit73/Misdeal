extends SceneTree
const ART := preload("res://scripts/ui/card_art_catalog.gd")
const FACE := preload("res://scripts/ui/tarot_printed_face.gd")


func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var failures := 0
	var pilot := OS.get_environment("MISDEAL_CARDS51") != "0"
	var files := DirAccess.get_files_at("res://resources/cards")
	var total := 0
	for file in files:
		if not file.ends_with(".tres"):
			continue
		var data := load("res://resources/cards/" + file)
		var id := str(data.card_id)
		var texture := ART.get_run_card_texture(id)
		total += 1
		if texture == null:
			print("CHECK RESOURCE FALLBACK ", id, " ", data.art_path)
			var path := "res://assets/pixel/intro/act2_gateway/gart_mill.webp" if id == "act2_bread_with_crown" else str(data.art_path)
			if not ResourceLoader.exists(path):
				failures += 1
			continue
		print("CARD ", id, " ", texture.get_size(), " ", data.title)
		if id in ["lost_purse", "whispering_well"]:
			if texture.get_image() == null:
				failures += 1
	if FACE.seal() == null or (pilot and FACE.seal().get_image().get_pixel(0, 0).a > 0.1):
		failures += 1
	if FACE.aperture().get_size() != Vector2(382, 362):
		failures += 1
	failures += _check_road_titles(pilot)
	failures += _check_first_act(files)
	print("Cards51 pilot=", pilot, " resources=", total, " failures=", failures)
	quit(1 if failures or total == 0 else 0)

func _check_road_titles(pilot: bool) -> int:
	var deck = load("res://scripts/dev/act2_southern_road_deck.gd").new()
	# Detached fixture skips the deck's _ready. Victory previews use RunState.
	deck.state = root.get_node("RunState")
	deck.screen = Control.new()
	root.add_child(deck.screen)
	var records: Array = deck.RUN.CATALOG.data.duplicate()
	records.append(deck.RUN.BOSS)
	var failures := 0
	for data: Dictionary in records:
		var original := String(data.title)
		var card: Button = deck._offer_card(data, Vector2.ZERO, 1)
		var title := card.get_node("Title") as Label
		var point := title.get_theme_font_size("font_size")
		var lines := title.get_line_count()
		var copy := card.get_node("Description") as Label
		if copy.get_visible_line_count() != copy.get_line_count() or copy.get_line_count() > 3:
			push_error("Body overflow: " + original)
			failures += 1
		if card.has_node("PrintedOfferRule") != pilot or title.uppercase or title.text != original or data.title != original or lines > 2 or lines != title.get_visible_line_count() or point < 15:
			push_error("Heading overflow or mutation: " + original)
			failures += 1
		if data.has("fight") and data.id != deck.RUN.BOSS_ID:
			var expected := "ЗА ПОБЕДУ +%d%% HP" % roundi(deck.state.VICTORY_HEAL_FRACTION * 100)
			if card.get_node("Hint").text != expected:
				push_error("Incorrect first victory preview: " + original)
				failures += 1
		print("ROAD ", data.id, " ", point, "px ", lines, " lines ", original)
		card.free()
	deck.screen.free()
	deck.free()
	print("ROAD TITLES ", records.size(), " failures=", failures)
	return failures

func _check_first_act(files: PackedStringArray) -> int:
	var skin = load("res://scripts/ui/card_ds3_skin.gd")
	var offers = load("res://scripts/table/table_offer_skin.gd")
	var button := Button.new()
	root.add_child(button)
	var art := TextureRect.new()
	art.name = "Art"
	button.add_child(art)
	for key in ["Title", "Type", "Description", "Hint", "Mark"]:
		var label := Label.new()
		label.name = key
		button.add_child(label)
	skin.apply_table(button, false, true)
	var title := button.get_node("Title") as Label
	var body := button.get_node("Description") as Label
	var failures := 0
	var count := 0
	for file in files:
		if not file.ends_with(".tres") or file.begins_with("act2_"):
			continue
		var data := load("res://resources/cards/" + file)
		count += 1
		title.text = data.title
		var preview: String = offers.authored_printed_preview(data)
		body.text = offers.short_description(data.card_text if preview.is_empty() else preview, 56)
		skin.fit_table_copy(title, 18, 15, 2)
		skin.fit_table_copy(body, 16, 13, 3)
		for label: Label in [title, body]:
			if label.get_line_count() > label.max_lines_visible or label.get_visible_line_count() != label.get_line_count():
				push_error(file + " overflow " + label.text)
				failures += 1
	button.free()
	print("ACT I ", count, " failures=", failures)
	return failures
