extends SceneTree

# D289: load the real Table with actual RunState in Godot, then assert that
# the new DS3 chrome did not change two-card dealing, buttons or lore signals.
const SCENE := "res://scenes/table/table.tscn"

func _initialize() -> void:
	call_deferred("_verify")

func _verify() -> void:
	var state: Node = root.get_node_or_null("RunState")
	if state == null:
		state = (load("res://scripts/core/run_state.gd") as Script).new() as Node
		state.name = "RunState"
		root.add_child(state)
	state.call("reset_run")
	if not state.call("choose_protagonist", "knight"):
		_fail("Knight protagonist setup failed")
		return

	var packed := load(SCENE) as PackedScene
	if packed == null:
		_fail("could not load production Table")
		return
	var table := packed.instantiate() as Control
	if table == null:
		_fail("Table root is not a Control")
		return
	root.add_child(table)
	await process_frame

	var hud := table.get_node("HudPanel") as Panel
	var wizard := table.get_node("WizardLinePanel") as Panel
	var status := table.get_node("Stats") as Label
	var wizard_line := table.get_node("WizardLine") as Label
	var menu := preload("res://scripts/ui/system_dialog.gd")
	for panel in [hud, wizard]:
		var style := panel.get_theme_stylebox("panel") as StyleBoxTexture
		if style == null or style.texture != menu.plate_style(menu.SECONDARY).texture:
			_fail("HUD V2 must reuse the real menu material")
			return
	if hud.position != Vector2(312, 13) or hud.size != Vector2(656, 54) or wizard.position != Vector2(336, 66) or wizard.size != Vector2(608, 40):
		_fail("HUD V2 approved starting geometry changed")
		return
	if hud.get_node_or_null("MetricValue4") == null or wizard.get_node_or_null("Speaker") == null or status.visible:
		_fail("HUD V2 grouped metrics or speaker missing / duplicate source text")
		return
	for index in range(5):
		var value := hud.get_node("MetricValue%d" % index) as Label
		if value.text.is_empty() or not hud.get_global_rect().encloses(value.get_global_rect()):
			_fail("HUD V2 live metric missing or outside plate")
			return
	# D290 screenshot regression: avoid doubled DS2+DS3 brackets.
	for panel in [hud, wizard]:
		var old_chrome := panel.get_node_or_null("_MisdealChrome") as CanvasItem
		if old_chrome != null and old_chrome.visible:
			_fail("legacy thick DS2 corner chrome still double-drawn on DS3 bar")
			return
	# The original painterly table contains a fixed '22' in the left deck
	# footer. The live RunState number MUST be the only legible number there.
	var deck_mask := table.get_node("DeckCountMask") as ColorRect
	var deck_value := table.get_node("DeckCount") as Label
	if deck_mask.position.x > 149.0 or deck_mask.size.x < 69.0 or deck_mask.color.a < 0.97:
		_fail("D290 old printed deck number is not fully covered")
		return
	var expected_deck: int = state.remaining_card_ids.size()
	if not state.has_active_card():
		expected_deck = maxi(0, expected_deck - state.current_offer_ids.size())
	if deck_value.text != "%02d" % expected_deck:
		_fail("D290 real deck count accidentally changed while masking painted number")
		return
	if status.text.is_empty() or not status.text.contains("ЗОЛОТО") or wizard_line.text.is_empty():
		_fail("Table RunState live status/Wizard line missing")
		return

	var cards := [table.get_node("Cards/BonePatrolCard") as Button, table.get_node("Cards/GraveyardCard") as Button]
	var offers: Array = state.call("get_offer_cards")
	if offers.size() != 2:
		_fail("two-offer Fate Spread deal contract changed")
		return
	for card in cards:
		if not card.has_node("DS3CardFrame") or not card.has_node("DS3Roman") or card.get_node("Art").texture == null:
			_fail("approved painted encounter card art/paratext missing")
			return
		if not card.size.is_equal_approx(Vector2(211 if OS.get_environment("MISDEAL_CARDS51") == "0" else 185, 338)):
			_fail("approved B card size changed")
			return
		if not card.has_signal("inspect_requested") or card.pressed.get_connections().is_empty():
			_fail("original choose/inspect callback disconnected")
			return
	for name in ["HoldAButton", "HoldBButton"]:
		var hold := table.get_node("Cards/" + name) as Button
		if hold.pressed.get_connections().is_empty():
			_fail("Hold action disconnected: " + name)
			return
	var fate_button := table.get_node("FateSpreadButton") as Button
	var squad_button := table.get_node("SquadButton") as Button
	if fate_button.pressed.get_connections().is_empty() or squad_button.pressed.get_connections().is_empty():
		_fail("Fate Spread or Squad button lost its action")
		return
	if fate_button.get_theme_stylebox("normal") == null or squad_button.get_theme_stylebox("hover") == null:
		_fail("DS3 buttons have missing interaction states")
		return
	if table.get_node("CardInspectHint").text.is_empty():
		_fail("RMB card lore affordance missing")
		return

	var wager := table.get_node("WagerOverlay/Root/WagerPanel") as Panel
	var accept := table.get_node("WagerOverlay/Root/WagerPanel/AcceptButton") as Button
	var refuse := table.get_node("WagerOverlay/Root/WagerPanel/RefuseButton") as Button
	if not wager.get_node_or_null("WagerPlate") is TextureRect:
		_fail("Wizard Wager V1 plate missing")
		return
	if accept.pressed.get_connections().is_empty() or refuse.pressed.get_connections().is_empty():
		_fail("real Wager accept/refuse actions disconnected")
		return
	if accept.get_theme_stylebox("disabled") == null or refuse.get_theme_stylebox("hover") == null:
		_fail("Wager DS3 button state incomplete")
		return

	await create_timer(1.0).timeout
	# Physical Cards C 1.6 uses a projective visual plane on the ORIGINAL
	# live nodes; the authoritative button stays stationary.
	var physical_card: Button = cards[0]
	var home_position: Vector2 = physical_card.position
	var home_rotation: float = physical_card.rotation
	var stock := physical_card.get_node("DS3CardFrame/PaperStock") as Panel
	var stock_style := stock.get_theme_stylebox("panel") as StyleBoxFlat
	var rest_shadow := stock_style.shadow_size
	var shadow_factor := physical_card.size.x / 272.0
	var cut := physical_card.get_node("DS3CardFrame/PaperCut/EndGrain") as TextureRect
	var rest_cut := cut.position
	var lift = physical_card.get_node("TableCardLift")
	var art := physical_card.get_node("Art") as TextureRect
	var title := physical_card.get_node("Title") as Label
	var initial_art_material := art.material
	var title_clip := title.clip_text
	var title_size := title.size
	if not cut.is_visible_in_tree() or rest_cut.x <= 0.0 or rest_cut.y <= 0.0 or lift.cast_shadow.visible:
		_fail("Physical Cards C stock cut missing at rest")
		return
	physical_card.mouse_entered.emit()
	var lift_tween: Tween = lift._elevation_tween
	var audio: Node = table.table_audio
	var touch_time := int(audio._last_played_ms.get("card_touch", -1))
	var lift_sound := audio._streams.get("lift") as AudioStreamWAV
	var lay_sound := audio._streams.get("lay") as AudioStreamWAV
	if touch_time < 0 or lift_sound == null or lay_sound == null or lift_sound.get_length() > 0.13 or lay_sound.get_length() > 0.13:
		_fail("Pilot tactile cues missing or too long")
		return
	for i in 8:
		table._animate_offer_lean(physical_card, Vector2(lerpf(-1.0, 1.0, float(i) / 7.0), 0.6))
		if lift._elevation_tween != lift_tween:
			_fail("Pointer motion restarted Table elevation")
			return
		await create_timer(0.04).timeout
	await create_timer(0.14).timeout
	if int(audio._last_played_ms.get("card_touch", -1)) != touch_time:
		_fail("Pointer movement replayed tactile sound")
		return
	if physical_card.z_index != 20 or physical_card.position != home_position or physical_card.rotation != home_rotation or physical_card.scale != Vector2.ONE:
		_fail("Pilot moved the real Button hitbox")
		return
	if not is_equal_approx(float(lift.projection.get_shader_parameter("height_px")), 24.0) or absf(lift.angles.x) < 0.05 or absf(lift.angles.y) < 0.10:
		_fail("Pilot did not reach the independent X/Y perspective and lift")
		return
	if art.material != lift.projection or title.material != lift.projection or title.clip_text or not lift.cast_shadow.visible or stock.visible or lift.cast_shadow.get_parent() != physical_card.get_parent():
		_fail("Pilot must project live art and text together with separate table shadow")
		return
	if lift.cast_shadow.position.y <= home_position.y + 10.0 or lift.cast_style.shadow_size < roundi(20.0 * shadow_factor) or cut.position.y <= rest_cut.y:
		_fail("Pilot cast shadow must stay below the card with soft spread")
		return
	physical_card.button_down.emit()
	await create_timer(0.14).timeout
	if not is_equal_approx(float(lift.projection.get_shader_parameter("height_px")), -2.0 * shadow_factor) or not lift.angles.is_zero_approx() or lift.cast_style.shadow_size > 4 or cut.position.y >= rest_cut.y or cut.position.y <= 0.0:
		_fail("Pilot press did not return to contact")
		return
	physical_card.button_up.emit()
	await create_timer(0.22).timeout
	physical_card.mouse_exited.emit()
	await create_timer(0.24).timeout
	if physical_card.position != home_position or physical_card.rotation != home_rotation or physical_card.scale != Vector2.ONE or physical_card.z_index != 2 or stock_style.shadow_size != rest_shadow or cut.position != rest_cut or lift.cast_shadow.visible or not stock.visible or art.material != initial_art_material or title.clip_text != title_clip or title.size != title_size:
		_fail("Pilot did not restore original Table pose and materials")
		return
	# A second offer can independently lift, and modal opening must reset it.
	var other := cards[1] as Button
	other.mouse_entered.emit()
	await create_timer(0.22).timeout
	if other.get_node("TableCardLift").elevation < 0.95:
		_fail("Second offer lacks pilot")
		return
	var save = (load("res://scripts/core/run_save_service.gd") as Script).instance()
	var before: Dictionary = save.snapshot(state).state
	table.archive_button.pressed.emit()
	if other.get_node("TableCardLift").cast_shadow.visible or other.get_node("Art").material != null:
		_fail("Modal must reset lifted card and shadow")
		return
	if not table.has_table_modal() or not table._table_modal.opens_over_table:
		_fail("Archive must open over the live table")
		return
	table.get_node("MemoryTable").open_viewer()
	fate_button.pressed.emit()
	if is_instance_valid(table.get_node("MemoryTable").viewer) or is_instance_valid(table.fate_spread_overlay):
		_fail("Archive must own all table navigation")
		return
	table.close_table_modal()
	await process_frame
	await process_frame
	if table.has_table_modal() or save.snapshot(state).state != before:
		_fail("Closing the Archive changed run state")
		return

	print("D289_DS3_TABLE_NATIVE_PASS: exactly two live painted offers, real counters/Wizard, Fate Spread, Hold, Squad, Wager actions and DS3 peripheral chrome")
	table.queue_free()
	await process_frame
	quit(0)

func _fail(reason: String) -> void:
	push_error("D289_DS3_TABLE_FAIL: " + reason)
	quit(1)
