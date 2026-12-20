extends SceneTree

const SKIN := preload("res://scripts/table/table_offer_skin.gd")
const CARD := preload("res://scripts/ui/unified_card_skin.gd")
const STOCK := preload("res://scripts/ui/tarot_printed_face.gd")
const UI := preload("res://scripts/ui/misdeal_ui_kit.gd")
const LORE_SCENE := preload("res://scenes/table/card_lore_inspect.tscn")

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
	for card in [a, b]:
		var skin := card.get_node_or_null("DS3CardFrame") as TextureRect
		valid = valid and skin != null and skin.texture != null
		if skin != null and skin.texture != null:
			var pixels: Image = skin.texture.get_image()
			valid = valid and skin.texture == STOCK.rank_face(card.get_node("Type").text, OS.get_environment("MISDEAL_CARDS51") == "0") and pixels.get_size() == Vector2i(422, 676) and CARD.is_open_face(skin)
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
	var legacy := OS.get_environment("MISDEAL_CARDS51") == "0"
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
	if not valid:
		push_error("D274_TABLE_UI_FAIL: material or clickable nodes invalid")
		table.free()
		quit(1)
		return
	table.free()
	print("D278_TABLE_UI_PASS: current shared physical face and stock on both real Buttons, live copy and LMB/RMB preserved")
	quit(0)
