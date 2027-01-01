extends SceneTree
## Disposable XDG profile. Use -- --table-2d [/absolute/output] to save each face.
## Uses both actual deal paths, including the two different XIII rules.
const ROAD := preload("res://scripts/core/act2_southern_road_run.gd")
const TABLE := "res://scenes/table/table.tscn"
const SOUTH := "res://scenes/dev/act2_southern_road_deck.tscn"
const QA_ONLY := "cursed_kennels"
var failed := false
var folder := ""
var state
var north_seen := {}
var south_seen := {}
var levels := {}
var seals := {}
var snapshots := 0
var widest := 0.0
var animated := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, detail: String) -> void:
	if not ok:
		push_error("CHAPEL " + detail)
		failed = true

func _title(t: Label, id: String, expected: String) -> void:
	var point := t.get_theme_font_size("font_size")
	var font := t.get_theme_font("font")
	var lines := t.get_line_count()
	var width := t.size.x * t.scale.x
	var height := font.get_height(point) * lines + t.get_theme_constant("line_spacing") * maxi(0, lines - 1)
	_check(t.is_visible_in_tree() and t.text == expected and not t.text.is_empty(), id + " title")
	_check(lines in [1, 2] and lines == t.get_visible_line_count() and height <= t.size.y + .5, id + " clipped lines " + str(lines))
	_check(point >= 15 and width <= 137.5 and t.position.x >= 23 and t.position.x + width <= 162, id + " title bounds")
	# Reproduce Label's smart wrapping without any clipping or ellipsis,
	# using the actual face, point size, tracking and horizontal scale.
	var paragraph := TextParagraph.new()
	paragraph.width = t.size.x
	paragraph.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE | TextServer.BREAK_TRIM_START_EDGE_SPACES | TextServer.BREAK_TRIM_END_EDGE_SPACES
	paragraph.add_string(t.text.to_upper() if t.uppercase else t.text, font, point, t.language)
	var longest := 0.0
	for line in paragraph.get_line_count():
		longest = maxf(longest, paragraph.get_line_width(line) * t.scale.x)
	_check(longest <= width + .5 and paragraph.get_line_count() <= 2, "%s %.2f/%.2f px %d lines" % [id, longest, width, paragraph.get_line_count()])
	widest = maxf(widest, longest)

func _face(slot: Button, id: String, title: String, grade: int) -> void:
	_check(slot.visible and not slot.disabled and slot.get_meta("card_id", "") == id, id + " slot")
	_check(slot.size.is_equal_approx(Vector2(185, 338)) and slot.get_meta("chapel_v23", false), id + " chapel")
	_check(slot.get_meta("frame_grade", -1) == grade, id + " grade")
	levels[grade] = true
	_title(slot.get_node("Title"), id, title)
	for key in ["Description", "Type", "Hint", "DS3Roman", "TarotTypeMark", "PrintedOfferRule", "R3DealBack"]:
		var layer := slot.get_node_or_null(key) as CanvasItem
		_check(layer == null or not layer.visible, id + " visible " + key)
	var glass := slot.get_node_or_null("PrintedAperture/Glass") as TextureRect
	var seal := slot.get_node("PrintedFooterSeal") as TextureRect
	var art := slot.get_node("Art") as TextureRect
	var portrait := art.get_node_or_null("Portrait") as TextureRect
	_check(glass != null and glass.is_visible_in_tree() and glass.texture != null, id + " aperture")
	_check(seal.is_visible_in_tree() and seal.texture != null, id + " seal")
	if seals.has(grade):
		_check(seals[grade] == seal.texture, id + " wrong seal")
	else:
		_check(not seals.values().has(seal.texture), id + " ambiguous seal")
		seals[grade] = seal.texture
	var toggle := "MISDEAL_CARDS80" if south_seen.has(id) else "MISDEAL_CARDS71"
	var live := DisplayServer.get_name() != "headless" and OS.get_environment(toggle) != "0"
	_check((art.texture is ViewportTexture) == live and art.material == null, id + " live illustration")
	if live and art.texture is ViewportTexture:
		animated += 1
		_check(art.texture.has_meta("journey_source"), id + " missing illustration for history")
	if portrait == null or not portrait.texture is AtlasTexture or art.texture == null:
		_check(false, id + " portrait")
		return
	var crop := portrait.texture as AtlasTexture
	_check(portrait.is_visible_in_tree() and crop.atlas == art.texture, id + " source")
	_check(Rect2(Vector2.ZERO, art.texture.get_size()).encloses(crop.region), id + " crop")
	_check(art.get_rect().is_equal_approx(Rect2(16, 48, 153, 147)) and portrait.size == art.size, id + " window")
	_check(absf(crop.region.size.aspect() - portrait.size.aspect()) < .005, id + " aspect")

func _snapshot(slot: Button) -> SubViewport:
	# Magnify the real layers together. Share the viewport with the original slot.
	var view := SubViewport.new()
	view.size = Vector2i(390, 700)
	view.transparent_bg = true
	view.disable_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR
	root.add_child(view)
	var sheet := Control.new()
	view.add_child(sheet)
	sheet.size = slot.size
	sheet.position = Vector2(10, 9)
	sheet.scale = Vector2(2, 2)
	for layer in slot.get_children():
		if layer is Control and layer.visible and layer.name != "CardCastShadow":
			var copy := layer.duplicate(0) as Control
			sheet.add_child(copy)
			copy.position = layer.position
			copy.size = layer.size
			copy.scale = layer.scale
			if layer.name == "Art":
				copy.texture = layer.texture
	return view

func _capture(cards: Array) -> void:
	if folder.is_empty():
		return
	var pictures := {}
	for slot: Button in cards:
		pictures[slot.get_meta("card_id")] = _snapshot(slot)
	await RenderingServer.frame_post_draw
	for id: String in pictures:
		var view: SubViewport = pictures[id]
		var image := view.get_texture().get_image()
		_check(image != null and not image.is_empty() and image.save_png(folder.path_join(id + ".png")) == OK, id + " snapshot")
		view.queue_free()
		snapshots += 1

func _slips(host: Control, cards: Array) -> void:
	var reader := host.get_node("ChapelReader")
	var gold: int = state.gold
	var relics: Array = state.artifact_ids.duplicate()
	reader.compare = true
	await process_frame
	for i in cards.size():
		var slip = reader.slips[i]
		var id: String = cards[i].get_meta("card_id")
		_check(slip.visible and slip.source == cards[i], id + " reader target")
		_check(not slip.copy.text.is_empty() and not slip.heading.text.is_empty(), id + " preview")
		_check(slip._card_id == id and slip.terms.get_child_count() > 0, id + " payoff")
		_check(slip.rank.text.begins_with(cards[i].get_node("DS3Roman").text), id + " numeral")
		var grade: int = cards[i].get_meta("frame_grade")
		if grade > 0:
			_check(slip.rank.text.contains("Риск %d/3" % grade), id + " risk")
		if id == "death_wager":
			for j in 3:
				_check(slip.terms.get_node("Award" + str(j)).text == ["60 золота", "Реликвия", "Развитие"][j], id + " choice")
		if id == "act2_grain_ledger":
			_check(slip.terms.get_node("Price0").text == "14 золота", id + " verification")
			_check(slip.terms.get_node("Price1").text == "12 золота", id + " hire")
		for label: Label in slip.find_children("*", "Label", true, false):
			_check(label.get_visible_line_count() == label.get_line_count(), id + " clipped " + String(label.name))
			if label.autowrap_mode == TextServer.AUTOWRAP_OFF:
				var point := label.get_theme_font_size("font_size")
				var width := label.get_theme_font("font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x
				_check(width <= label.size.x, id + " too wide " + label.text)
		for node: Control in slip.find_children("*", "Control", true, false):
			_check(node.mouse_filter == Control.MOUSE_FILTER_IGNORE, id + " input " + String(node.name))
	_check(state.gold == gold and state.artifact_ids == relics, "reading changed rewards")
	reader.compare = false
	for slip in reader.slips:
		slip.conceal()

func _settle(cards: Array) -> void:
	root.gui_release_focus()
	for slot: Button in cards:
		slot.get_node("TableCardLift" if slot.has_node("TableCardLift") else "PhysicalCardLift").reset()
	await process_frame

func _north() -> void:
	var ids: Array = state.ACT1_CARD_IDS.duplicate()
	_check(ids.size() == 46 and not ids.has(QA_ONLY), "Act I draw pool")
	ids.sort()
	var groups := []
	for i in range(0, ids.size(), 2):
		groups.append(ids.slice(i, i + 2))
	groups.append([QA_ONLY]) # Test its registered art without changing the live pool.
	groups.append([state.BOSS_CARD_ID])
	var table
	for group: Array in groups:
		state.cards_resolved = state.ACT_CARD_TARGET if group.has(state.BOSS_CARD_ID) else 0
		state.mark_fate_milestone_shown(state.cards_resolved)
		state.current_offer_ids.assign([] if state.is_boss_due() else group)
		if table == null:
			table = load(TABLE).instantiate()
			root.add_child(table)
			current_scene = table
		else:
			table._refresh_table(false)
		for tick in 60:
			await process_frame
			if tick >= 2 and table.can_open_table_modal():
				break
		_check(table.can_open_table_modal(), "deal timeout " + str(group))
		_check(table.offer_buttons[1].visible == (group.size() == 2), "extra card " + str(group))
		var slots: Array = table.offer_buttons.slice(0, group.size())
		await _settle(slots)
		for j in group.size():
			var id: String = group[j]
			var card = state.get_card(id)
			var hint: String = table._get_hint_text(card)
			var grade: int = table._risk(card) if hint.begins_with("РИСК ") else 0
			_check(not north_seen.has(id) and slots[j].get_node("Hint").text == hint, id + " hint")
			north_seen[id] = true
			_face(slots[j], id, card.title, grade)
		await _slips(table, slots)
		await _capture(slots)
		_check(state.active_card_id == "" and state.current_offer_ids == group, "passive " + str(group))
		print("CHAPEL I ", group, " ", north_seen.size())
	for id in state.CARD_PATHS:
		_check(north_seen.has(id), "missing " + id)
	_check(levels.size() == 4, "expected moon and all three grades " + str(levels))
	const STAKES := preload("res://scripts/table/chapel_stakes.gd")
	state.claimed_upgrade_tiers.assign([0, 1, 2])
	state.artifact_ids.assign(state.ARTIFACT_PATHS.keys())
	state.extra_hero_upgrade_ids.assign(state.HERO_UPGRADE_PATHS.keys().slice(0, state.MAX_EXTRA_HERO_UPGRADES))
	state.wizard_debt_active = true
	var wager := STAKES.describe(table, "death_wager")
	_check(wager.awards == [["gold", "60 золота"], ["gold", "50 золота"], ["gold", "45 золота"]], "elite fallbacks")
	_check(STAKES.describe(table, "bone_patrol").awards == [["gold", "50 золота"]], "ordinary double reward")
	_check(state.wizard_debt_active and state.pending_wager_artifact_id.is_empty(), "reading spent the wager")
	unload_current_scene()
	await process_frame
	await process_frame

func _south() -> void:
	var deck = load(SOUTH).instantiate()
	root.add_child(deck)
	current_scene = deck
	_check(deck.start_review(1, 8051), "Act II deck")
	var catalog: Array = ROAD.CATALOG.data
	_check(catalog.size() == 45, "Act II catalog")
	var groups := []
	for i in range(0, catalog.size(), 2):
		groups.append(catalog.slice(i, i + 2))
	groups.append([ROAD.BOSS])
	for group: Array in groups:
		var road = deck.route
		road.setup(8051)
		var steps := ROAD.ACT_LENGTH if group[0].id == ROAD.BOSS_ID else 4 * int(group[0].tier) + 2
		for i in steps:
			var pair: Array = road.deal()
			_check(road.choose(pair[0].id), "history")
			road._complete("fixture")
		if steps < ROAD.ACT_LENGTH:
			road.offered.assign(group)
		deck._show_offers()
		var slots := []
		for data: Dictionary in group:
			slots.append(deck.screen.get_node("Offer_" + data.id))
		for tick in 60:
			await process_frame
			if tick >= 2 and not slots[0].disabled:
				break
		await _settle(slots)
		for j in group.size():
			var data: Dictionary = group[j]
			var id: String = data.id
			_check(not south_seen.has(id), "duplicate " + id)
			south_seen[id] = true
			_face(slots[j], id, data.title, 0)
			var art := slots[j].get_node("Art") as TextureRect
			var ink := slots[j].get_node_or_null("SouthernPrint/Ink") as TextureRect
			if art.texture is ViewportTexture:
				_check(ink != null and ink.texture == deck._offer_art(data) and art.texture == ink.get_viewport().get_texture(), id + " original")
			else:
				_check(art.texture == deck._offer_art(data), id + " original still")
		await _slips(deck.screen, slots)
		await _capture(slots)
		_check(road.active.is_empty() and road.deal() == group, "passive " + str(steps))
		print("CHAPEL II ", group[0].id, " ", south_seen.size())
	_check(south_seen.size() == catalog.size() + 1 and south_seen.has(ROAD.BOSS_ID), "II coverage")
	const STAKES := preload("res://scripts/table/chapel_road_stakes.gd")
	deck.route.setup(8051)
	for card: Dictionary in catalog:
		if card.id in ["act2_closing_market", "act2_grain_ledger"]:
			deck.route.offered.append(card)
	deck.route.history.assign([{"id": "act2_southern_ruts"}, {"id": "act2_white_dust"}])
	deck.route.debt = 9
	state.wizard_debt_active = true
	state.set_event_outcome("act2_bread_with_crown", "pay_for_family")
	var market := STAKES.describe(deck, "act2_closing_market")
	_check(market.awards == [["gold", "9 золота"], ["+5%", "Здоровье"]], "chain heal and two debts")
	_check(STAKES.describe(deck, "act2_grain_ledger").rows[0][1] == "5 золота", "witness discount")
	_check(state.wizard_debt_active and deck.route.debt == 9 and deck.route.active.is_empty(), "passive comparison")
	deck.process_mode = Node.PROCESS_MODE_DISABLED
	var voices: Array[AudioStreamPlayer] = []
	voices.assign(deck.find_children("*", "AudioStreamPlayer", true, false))
	await root.get_node("SoundDirector").release_for_exit(voices)
	unload_current_scene()
	await process_frame
	await process_frame

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("--table-2d"):
		args.remove_at(args.find("--table-2d"))
	if not args.is_empty():
		folder = args[0]
		if not folder.is_absolute_path() or DirAccess.make_dir_recursive_absolute(folder) != OK or DisplayServer.get_name() == "headless":
			push_error("Use a graphical display and an absolute output folder for snapshots")
			quit(2)
			return
	root.disable_3d = true
	Engine.time_scale = 3.0 # Accelerate the repeated flights. Timing is covered separately.
	state = root.get_node("RunState")
	state.reset_run()
	_check(state.choose_protagonist("ranger"), "protagonist")
	seed(7203)
	await _north()
	seed(88031)
	await _south()
	_check(folder.is_empty() or snapshots == north_seen.size() + south_seen.size(), "snapshot count")
	print("CHAPEL_DECK ", "FAIL" if failed else "PASS", " I=", north_seen.size() - 1, " QA=1 II=", south_seen.size(), " live=", animated, " grades=", levels.keys(), " widest=", widest, " shots=", snapshots)
	quit(1 if failed else 0)
