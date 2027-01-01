extends SceneTree

const CHAPEL := preload("res://scripts/table/chapel_face.gd")
const SKIN := preload("res://scripts/table/table_offer_skin.gd")
const CARD := preload("res://scripts/ui/unified_card_skin.gd")
const STOCK := preload("res://scripts/ui/tarot_printed_face.gd")
const UI := preload("res://scripts/ui/misdeal_ui_kit.gd")
const LORE_SCENE := preload("res://scenes/table/card_lore_inspect.tscn")

# Shared by the two live-deal tests and by the native capture matrix.
# Inspect only an open offer, after R3 has restored its visible layers.
static func chapel_issue(card: Button, expected_title: String, grade: int) -> String:
	if not card.get_meta("chapel_v23", false) or not card.size.is_equal_approx(Vector2(185, 338)):
		return "Chapel layout"
	var frame := card.get_node("DS3CardFrame") as TextureRect
	if frame.texture != CHAPEL.FACE or not CARD.is_open_face(frame):
		return "open stock"
	for key in ["Type", "Description", "DS3Roman", "Hint", "TarotTypeMark", "PrintedOfferRule", "PrintedWear", "DS3ArtWell"]:
		var layer := card.get_node_or_null(key) as CanvasItem
		if layer == null or layer.visible:
			return "legacy layer " + key
	var glass := card.get_node_or_null("PrintedAperture/Glass") as TextureRect
	var reflection := card.get_node_or_null("PrintedAperture/Glass/Reflection") as TextureRect
	if glass == null or glass.texture != CHAPEL.GLASS or not glass.is_visible_in_tree() or not glass.size.is_equal_approx(card.size):
		return "round arch"
	if reflection == null or reflection.texture == null or reflection.size != glass.size:
		return "rose reflection"
	var art := card.get_node("Art") as TextureRect
	var portrait := art.get_node_or_null("Portrait") as TextureRect
	if portrait == null or not portrait.is_visible_in_tree() or not portrait.size.is_equal_approx(art.size) or not art.get_rect().is_equal_approx(CHAPEL.AREA):
		return "portrait window"
	for surface in [portrait, glass, reflection]:
		if surface.mouse_filter != Control.MOUSE_FILTER_IGNORE:
			return "input intercepted by " + String(surface.name)
	var crop := portrait.texture as AtlasTexture
	if crop == null or art.texture == null or crop.atlas != art.texture:
		return "original painting"
	if not Rect2(Vector2.ZERO, art.texture.get_size()).encloses(crop.region) or absf(crop.region.size.aspect() - art.size.aspect()) > 0.005:
		return "portrait crop"
	var heading := card.get_node("Title") as Label
	if not heading.is_visible_in_tree() or heading.text != expected_title or heading.get_theme_font_size("font_size") < 15:
		return "title"
	if heading.get_line_count() not in [1, 2] or heading.get_visible_line_count() != heading.get_line_count():
		return "title clipping"
	var seal := card.get_node("PrintedFooterSeal") as TextureRect
	if card.get_meta("frame_grade", -1) != grade or not seal.is_visible_in_tree() or seal.texture != CHAPEL.SEALS[grade]:
		return "risk seal"
	var bounds := Rect2(heading.position, heading.size * heading.scale)
	if bounds.intersects(art.get_rect()) or bounds.intersects(seal.get_rect()) or not Rect2(23, 220, 139, 56).encloses(bounds):
		return "title spacing"
	return ""

func _initialize() -> void:
	call_deferred("_verify")

func _verify() -> void:
	var scene := load("res://scenes/table/table.tscn") as PackedScene
	if scene == null:
		push_error("D274_TABLE_UI_FAIL: cannot load Table scene")
		quit(1)
		return
	var table := scene.instantiate() as Control
	if table == null:
		push_error("D274_TABLE_UI_FAIL: invalid Table root")
		quit(1)
		return
	var a := table.get_node("Cards/BonePatrolCard") as Button
	var b := table.get_node("Cards/GraveyardCard") as Button
	var ha := table.get_node("Cards/HoldAButton") as Button
	var hb := table.get_node("Cards/HoldBButton") as Button
	# Verify the actual mounted production Table, not off-tree Controls whose
	# minimum-size changes have not settled yet.
	var run := root.get_node("RunState")
	run.call("reset_run")
	run.call("choose_protagonist", "knight")
	var offers: Array[String] = ["bone_patrol", "whispering_well"]
	run.set("current_offer_ids", offers)
	root.add_child(table)
	current_scene = table
	await create_timer(0.85).timeout
	print("D274_LIVE: ", a.size, " / ", b.size, " Hold ", ha.position, " / ", hb.position)
	# D315: approval superseded the historical DS2 parchment art.
	var valid := a.has_node("DS3CardFrame") and b.has_node("DS3CardFrame")
	valid = valid and a.size.is_equal_approx(Vector2(211 if OS.get_environment("MISDEAL_CARDS51") == "0" else 185, 338)) and b.size.is_equal_approx(Vector2(211 if OS.get_environment("MISDEAL_CARDS51") == "0" else 185, 338))
	var legacy := OS.get_environment("MISDEAL_CARDS51") == "0"
	for card: Button in [a, b]:
		var skin := card.get_node_or_null("DS3CardFrame") as TextureRect
		valid = valid and skin != null and skin.texture != null
		if skin != null and skin.texture != null:
			var pixels: Image = skin.texture.get_image()
			if legacy:
				valid = valid and skin.texture == STOCK.rank_face(card.get_node("Type").text, true)
			else:
				var data := run.call("get_card", card.get_meta("card_id")) as RunCardData
				var grade := int(table.call("_risk", data)) if data.resolution_type == "combat" else 0
				var issue := chapel_issue(card, data.title, grade)
				if not issue.is_empty():
					push_error("D274_TABLE_UI_FAIL: " + data.card_id + " " + issue)
					valid = false
			valid = valid and pixels.get_size() == Vector2i(422, 676) and CARD.is_open_face(skin)
			valid = valid and skin.get_node_or_null("PaperStock") is Panel
			valid = valid and pixels.get_pixel(200, 200).a > 0.95 and pixels.get_pixel(0, 0).a < 0.01
			valid = valid and skin.size.is_equal_approx(card.size)
			valid = valid and skin.get_node("PaperCut/EndGrain").texture == STOCK.textures()["cut"]
			valid = valid and card.get_node_or_null("TarotTypeMark") is TextureRect
			valid = valid and skin.mouse_filter == Control.MOUSE_FILTER_IGNORE
		valid = valid and card.get_node_or_null("DS3Roman") != null
		valid = valid and card.visible and not card.disabled
		print("D274_CARD: ", card.name, " size=", card.size, " valid=", valid)
	valid = valid and a.get_node("Art") is TextureRect and a.get_node("Hint") is Label
	# The wider Hold plates grow outwards. Keep both inside edges fixed.
	var spread := table.get_node("FateSpreadButton") as Button
	valid = valid and ha.position.is_equal_approx(Vector2(388 if legacy else 398, 247))
	valid = valid and hb.position.is_equal_approx(Vector2(776, 247))
	valid = valid and ha.size.is_equal_approx(Vector2(116 if legacy else 106, 37))
	valid = valid and hb.size.is_equal_approx(ha.size)
	valid = valid and is_equal_approx(spread.position.x - ha.get_rect().end.x, 12.0)
	valid = valid and is_equal_approx(hb.position.x - spread.get_rect().end.x, 12.0)
	valid = valid and SKIN.short_description("Длинное описание должно быть доступно для просмотра на карте.") != ""
	var lore := "ЛУННАЯ ПЕЧАТЬ\nСОБЫТИЕ\n\nВ погребальной чаше лежит серебряная печать. Она ещё помнит, кому должны были открыть склеп."
	valid = valid and a.has_signal("inspect_requested") and b.has_signal("inspect_requested")
	var inspect := LORE_SCENE.instantiate() as Control
	root.add_child(inspect)
	inspect.call("present", "ЛУННАЯ ПЕЧАТЬ", "СОБЫТИЕ", lore, null, "")
	# Verify the settled DS3 position after the production entrance tween.
	await create_timer(0.55).timeout
	var body := inspect.get_node_or_null("Frame/FullDescription") as RichTextLabel
	valid = valid and body != null and body.text == lore
	valid = valid and inspect.get_node_or_null("Frame/CloseButton") != null
	var modal_frame := inspect.get_node_or_null("Frame") as Panel
	valid = valid and modal_frame != null
	if modal_frame != null:
		print("D274_READER: ", modal_frame.size, " at ", modal_frame.position, " body=", body != null and body.text == lore)
		valid = valid and modal_frame.size.is_equal_approx(Vector2(900.0, 452.0))
		valid = valid and modal_frame.position.distance_to(Vector2(190.0, 134.0)) < 0.5
		valid = valid and modal_frame.get_node_or_null("ArtHint") == null
		valid = valid and modal_frame.get_node_or_null("DS3InspectCardHint") != null
		valid = valid and modal_frame.get_node_or_null("ReaderPlate") != null
		valid = valid and modal_frame.get_node_or_null("RuleSeal") != null
	valid = valid and a.tooltip_text.is_empty() and b.tooltip_text.is_empty()
	valid = valid and ha.z_index > 20 and hb.z_index > 20
	inspect.queue_free()
	table.process_mode = Node.PROCESS_MODE_DISABLED
	var voices: Array[AudioStreamPlayer] = []
	voices.assign(table.find_children("*", "AudioStreamPlayer", true, false))
	await root.get_node("SoundDirector").release_for_exit(voices)
	if not valid:
		push_error("D274_TABLE_UI_FAIL: material or clickable nodes invalid")
		table.free()
		quit(1)
		return
	table.free()
	print("D278_TABLE_UI_PASS: current shared physical face and stock on both real Buttons, live copy and LMB/RMB preserved")
	quit(0)
