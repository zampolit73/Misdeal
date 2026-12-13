extends SceneTree
const ART := preload("res://scripts/ui/card_art_catalog.gd")
const FACE := preload("res://scripts/ui/tarot_printed_face.gd")
const ATLAS := preload("res://scripts/ui/cards51_atlas.gd")

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var failures := 0
	var pilot := OS.get_environment("MISDEAL_CARDS51") == "1"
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
			if pilot != (texture == ATLAS.region(id)) or texture.get_image() == null:
				failures += 1
	if FACE.seal() == null or (pilot and FACE.seal().get_image().get_pixel(0, 0).a > 0.1):
		failures += 1
	if FACE.aperture().get_size() != Vector2(382, 362):
		failures += 1
	failures += _check_road_titles(pilot)
	print("Cards51 pilot=", pilot, " resources=", total, " failures=", failures)
	quit(1 if failures or total == 0 else 0)

func _check_road_titles(pilot: bool) -> int:
	var deck = load("res://scripts/dev/act2_southern_road_deck.gd").new()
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
		if title.uppercase != pilot or title.text != original or data.title != original or lines > 2 or lines != title.get_visible_line_count() or point < 15:
			push_error("Heading overflow or mutation: " + original)
			failures += 1
		print("ROAD ", data.id, " ", point, "px ", lines, " lines ", original)
		card.free()
	deck.screen.free()
	deck.free()
	print("ROAD TITLES ", records.size(), " failures=", failures)
	return failures
