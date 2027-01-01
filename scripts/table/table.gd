extends Control

const THREAD := preload("res://scripts/table/journey_thread.gd")
const SCENE_ROUTER := preload("res://scripts/core/scene_router.gd")
const RUN_SAVE := preload("res://scripts/core/run_save_service.gd")

const SQUAD_STATUS_SCENE := preload("res://scenes/table/squad_status.tscn")
const FATE_SPREAD_SCENE := preload("res://scenes/table/fate_spread_overlay.tscn")
const CARD_ART_CATALOG := preload("res://scripts/ui/card_art_catalog.gd")
const MISDEAL_UI_KIT := preload("res://scripts/ui/misdeal_ui_kit.gd")
const MISDEAL_DS2_ROLLOUT := preload("res://scripts/ui/misdeal_ds2_rollout.gd")
const TABLE_DS3_PASS := preload("res://scripts/table/table_ds3_pass.gd")
const HUD := preload("res://scripts/ui/hud_visual_v2.gd")
const TABLE_OFFER_SKIN := preload("res://scripts/table/table_offer_skin.gd")
const CHAPEL := preload("res://scripts/table/chapel_face.gd")
const CHAPEL_READER := preload("res://scripts/table/chapel_reader.gd")
const CARD_DS3_SKIN := preload("res://scripts/ui/card_ds3_skin.gd")
const CARD_LORE_INSPECT_SCENE := preload("res://scenes/table/card_lore_inspect.tscn")
const UNIFIED := preload("res://scripts/ui/unified_card_skin.gd")
const CARD_LIFT := preload("res://scripts/table/table_card_lift.gd")
const LIVING_ILLUSTRATION := preload("res://scripts/table/living_illustration.gd")
const NAVIGATION := preload("res://scripts/table/table_navigation_v5.gd")
const FIRST_DEAL_LINE := "Одну карту проживёшь. Другую я сброшу. ПКМ — подробности."
const FIRST_HELD_LINE := "Эту карту я верну через две раздачи. Выбирай другую."
const SECOND_DEAL_LINE := "Снова за столом. После двенадцатой карты ждёт Надзиратель."

const LEFT_CARD_POSITION := TABLE_OFFER_SKIN.LEFT_CARD_POSITION
const RIGHT_CARD_POSITION := TABLE_OFFER_SKIN.RIGHT_CARD_POSITION
const SINGLE_CARD_POSITION := TABLE_OFFER_SKIN.SINGLE_CARD_POSITION
const DEAL_SOURCE_POSITION := Vector2(94.0, 408.0)
const DISCARD_TARGET_POSITION := Vector2(956.0, 408.0)
const LEFT_CARD_ROTATION := TABLE_OFFER_SKIN.LEFT_CARD_ROTATION
const RIGHT_CARD_ROTATION := TABLE_OFFER_SKIN.RIGHT_CARD_ROTATION

@onready var wizard_line: Label = $WizardLine
@onready var stats_label: Label = $Stats
@onready var wizard_backdrop: TextureRect = $WizardBackdrop
@onready var cards_root: Control = $Cards
@onready var offer_a_button: Button = $Cards/BonePatrolCard
@onready var offer_b_button: Button = $Cards/GraveyardCard
@onready var hold_a_button: Button = $Cards/HoldAButton
@onready var hold_b_button: Button = $Cards/HoldBButton
@onready var hidden_card_a: Button = $Cards/GallowsVolleyCard
@onready var hidden_card_b: Button = $Cards/WhisperingWellCard
@onready var squad_button: Button = $SquadButton
@onready var table_spread_visual: Control = $TableSpreadVisual
@onready var table_audio: Node = $TableAudio
@onready var deck_count_label: Label = $DeckCount
@onready var discard_count_label: Label = $DiscardCount
@onready var spread_progress_label: Label = $SpreadProgress
@onready var fate_spread_button: Button = $FateSpreadButton
@onready var wager_root: Control = $WagerOverlay/Root
@onready var wager_panel: Panel = $WagerOverlay/Root/WagerPanel
@onready var wager_risk_panel: Panel = $WagerOverlay/Root/WagerPanel/RiskPanel
@onready var wager_reward_panel: Panel = $WagerOverlay/Root/WagerPanel/RewardPanel
@onready var wager_accept_button: Button = $WagerOverlay/Root/WagerPanel/AcceptButton
@onready var wager_refuse_button: Button = $WagerOverlay/Root/WagerPanel/RefuseButton

var offer_buttons: Array[Button] = []
var squad_status: Control
var fate_spread_overlay: Control
var pending_fate_milestone := 0
var default_wizard_line := ""
var _return_feedback := ""
var selection_locked := false
var _choice_save_error := ""
var deal_in_progress := false
var dealt_offer_signature := ""
var card_rest_positions: Dictionary = {}
var card_rest_rotations: Dictionary = {}
var card_motion_tweens: Dictionary = {}
var wizard_reaction_tween: Tween
var card_lore_inspect: Control
var archive_button: Button
var _table_modal: Control
var _ledger_relic_pulse: Tween
var _ledger_relic_labels: Array[Label] = []

func _ready() -> void:
	if RunState.is_run_complete():
		SCENE_ROUTER.change_to(self, "res://scenes/run_end/run_end.tscn")
		return

	SoundDirector.set_location("castle")
	offer_buttons = [offer_a_button, offer_b_button]
	_apply_ui_kit()
	hold_a_button.pressed.connect(_on_hold_button_pressed.bind(0))
	hold_b_button.pressed.connect(_on_hold_button_pressed.bind(1))
	hold_a_button.tooltip_text = "Один раз за акт I: отложить эту карту и выбрать другую. Она вернётся через две раздачи; если срок придётся на обязательный бой — сразу после него."
	hold_b_button.tooltip_text = hold_a_button.tooltip_text
	for hold: Button in [hold_a_button, hold_b_button]:
		hold.focus_entered.connect(_preview_hold.bind(hold))
		hold.mouse_entered.connect(_preview_hold.bind(hold))
		hold.focus_exited.connect(_on_hold_preview_ended.bind(hold))
		hold.mouse_exited.connect(_on_hold_preview_ended.bind(hold))
	for button in offer_buttons:
		button.pressed.connect(_on_offer_button_pressed.bind(button))
		button.mouse_entered.connect(_on_offer_button_mouse_entered.bind(button))
		button.mouse_exited.connect(_on_offer_button_mouse_exited.bind(button))
		button.gui_input.connect(_on_offer_button_gui_input.bind(button))
		button.button_down.connect(_on_offer_button_down.bind(button))
		button.button_up.connect(_on_offer_button_up.bind(button))
		button.focus_entered.connect(_on_offer_button_focus_entered.bind(button))
		button.focus_exited.connect(_on_offer_button_focus_exited.bind(button))
		button.connect("inspect_requested", _on_offer_inspect_requested.bind(button))

	hidden_card_a.visible = false
	hidden_card_b.visible = false
	wager_root.visible = false
	wizard_backdrop.material = null
	squad_button.pressed.connect(_toggle_squad_status)
	NAVIGATION.apply(squad_button, "squad")
	squad_button.tooltip_text = "Отряд: здоровье, навыки и реликвии героев · Tab"
	archive_button = Button.new()
	archive_button.name = "ArchiveGrimoire"
	add_child(archive_button)
	NAVIGATION.apply(archive_button, "archive")
	archive_button.tooltip_text = "Архив: реликвии, противники, испытания и записи партий · A"
	archive_button.pressed.connect(_open_archive)
	fate_spread_button.tooltip_text = "Расклад судьбы: выбранные и отвергнутые карты, путь к XIII · R"
	fate_spread_button.pressed.connect(_toggle_fate_spread)
	wager_accept_button.pressed.connect(_accept_wizard_wager)
	wager_refuse_button.pressed.connect(_refuse_wizard_wager)

	_configure_card_pivots()
	CHAPEL_READER.attach(self, self, offer_buttons, get_node("CardInspectHint"))
	add_child(preload("res://scripts/memory/memory_table.gd").new())
	if not RunState.camp_stop.is_empty():
		selection_locked = true
		cards_root.hide()
		fate_spread_button.hide()
		var stop := preload("res://scripts/table/camp_stop_panel.gd").new()
		stop.name = "CampStop"
		add_child(stop)
		stop.finished.connect(_resume_after_camp_stop)
	else:
		_refresh_table()
	_show_ledger_relic_mark()
	preload("res://scripts/table/table_presentation.gd").new().install(self, false)

func _show_ledger_relic_mark() -> void:
	var root := get_tree().root
	if not root.has_meta(HUD.LEDGER_RELIC_MARK):
		return
	root.remove_meta(HUD.LEDGER_RELIC_MARK)
	var panel := $HudPanel
	for prefix in ["MetricName", "MetricValue"]:
		var label := panel.get_node_or_null("%s%d" % [prefix, HUD.TABLE_RELIC_METRIC]) as Label
		if label != null:
			_ledger_relic_labels.append(label)
	if _ledger_relic_labels.is_empty():
		return
	_ledger_relic_pulse = create_tween().set_parallel(true)
	for label in _ledger_relic_labels:
		label.self_modulate = Color(1.28, 1.15, 0.76)
		_ledger_relic_pulse.tween_property(label, "self_modulate", Color.WHITE, 0.72).set_delay(1.35)
	_ledger_relic_pulse.finished.connect(_clear_ledger_relic_mark)

func _clear_ledger_relic_mark() -> void:
	if _ledger_relic_pulse != null and _ledger_relic_pulse.is_running():
		_ledger_relic_pulse.kill()
	_ledger_relic_pulse = null
	for label in _ledger_relic_labels:
		label.self_modulate = Color.WHITE
	_ledger_relic_labels.clear()

func _resume_after_camp_stop(message: String) -> void:
	cards_root.show()
	fate_spread_button.show()
	_refresh_table()
	_set_wizard_line(message)

func _apply_ui_kit() -> void:
	MISDEAL_UI_KIT.apply_panel($HudPanel, MISDEAL_UI_KIT.BRONZE, false)
	MISDEAL_UI_KIT.apply_panel($WizardLinePanel, MISDEAL_UI_KIT.BRONZE, false)
	MISDEAL_UI_KIT.apply_subtitle(wizard_line, MISDEAL_UI_KIT.BRONZE)
	# Screen Pass: improve existing small HUD copy without changing its
	# authored size, the physical card layout or the Wizard's panel.
	MISDEAL_UI_KIT.apply_screen_copy(stats_label, MISDEAL_UI_KIT.TEXT_ON_DARK)
	MISDEAL_UI_KIT.apply_screen_copy(deck_count_label, MISDEAL_UI_KIT.TEXT_SECONDARY)
	MISDEAL_UI_KIT.apply_screen_copy(discard_count_label, MISDEAL_UI_KIT.TEXT_SECONDARY)
	MISDEAL_UI_KIT.apply_action_button(squad_button, MISDEAL_UI_KIT.STEEL, false)
	MISDEAL_UI_KIT.apply_action_button(fate_spread_button, MISDEAL_UI_KIT.BRONZE, false)
	MISDEAL_UI_KIT.apply_action_button(hold_a_button, MISDEAL_UI_KIT.AGED_BRONZE, false)
	MISDEAL_UI_KIT.apply_action_button(hold_b_button, MISDEAL_UI_KIT.AGED_BRONZE, false)
	TABLE_OFFER_SKIN.style_hold_button(hold_a_button)
	TABLE_OFFER_SKIN.style_hold_button(hold_b_button)

	for button in offer_buttons:
		TABLE_OFFER_SKIN.prepare(button)
		var lift := CARD_LIFT.new()
		lift.name = "TableCardLift"
		button.add_child(lift)
		lift.setup(button, UNIFIED, button.get_node("DS3CardFrame"), [], "table", true)
		button.set_meta("table_card_lift", lift)

	MISDEAL_UI_KIT.apply_panel(wager_panel, MISDEAL_UI_KIT.BRONZE, true)
	MISDEAL_UI_KIT.apply_panel(wager_risk_panel, MISDEAL_UI_KIT.EMBER, false)
	MISDEAL_UI_KIT.apply_panel(wager_reward_panel, MISDEAL_UI_KIT.GOLD, false)
	MISDEAL_UI_KIT.apply_action_button(wager_accept_button, MISDEAL_UI_KIT.EMBER, true)
	MISDEAL_UI_KIT.apply_action_button(wager_refuse_button, MISDEAL_UI_KIT.STEEL, false)
	MISDEAL_DS2_ROLLOUT.table(self)
	# D289: opt-in visual pass AFTER DS2; gameplay and 2-offer card layout untouched.
	TABLE_DS3_PASS.apply(self)
	# Keep Hold permanently clear of the 24px projected face. Place it on
	# either side of the Fate Spread bar, never move it under the pointer.
	hold_a_button.position = Vector2(388, 247)
	hold_b_button.position = Vector2(776, 247)
	if OS.get_environment("MISDEAL_CARDS51") != "0":
		# Keep the inside gutters fixed. Give both short captions room at the cut corners.
		hold_a_button.size.x = 106
		hold_b_button.size.x = 106
		hold_a_button.position.x = 504 - hold_a_button.size.x
	CARD_DS3_SKIN.apply_table_backs(self)


func _input(event: InputEvent) -> void:
	if not can_open_table_modal():
		return

	if event is InputEventKey and event.pressed and not event.echo:
		var focused := get_viewport().gui_get_focus_owner()
		if event.keycode in [KEY_LEFT, KEY_RIGHT] and (focused == null or focused in offer_buttons):
			var target := offer_buttons[0 if event.keycode == KEY_LEFT else 1]
			if target.is_visible_in_tree() and not target.disabled:
				target.grab_focus()
				get_viewport().set_input_as_handled()
		elif (event.physical_keycode == KEY_I or event.keycode == KEY_I) and focused in offer_buttons:
			get_viewport().set_input_as_handled()
			_on_offer_inspect_requested(focused as Button)
		elif event.keycode == KEY_R:
			get_viewport().set_input_as_handled()
			_toggle_fate_spread()
		elif event.keycode == KEY_TAB:
			get_viewport().set_input_as_handled()
			_toggle_squad_status()
		elif event.keycode == KEY_A:
			get_viewport().set_input_as_handled()
			_open_archive()


func has_table_modal() -> bool:
	return is_instance_valid(_table_modal)


func can_open_table_modal() -> bool:
	return not (has_table_modal() or selection_locked or deal_in_progress or wager_root.visible
		or not RunState.camp_stop.is_empty() or get_tree().paused or SceneTransition._busy
		or RunState.has_pending_wizard_wager() or RunState.has_pending_wizard_meddling())


func mount_table_modal(modal: Control, focus_return: Control) -> void:
	# The overlay opts in to input while all underlying controls retain their state.
	for button in offer_buttons:
		_restore_card_pose_immediate(button)
	_table_modal = modal
	var previous_focus := get_viewport().gui_get_focus_owner()
	if previous_focus == null:
		previous_focus = focus_return
	focus_behavior_recursive = FOCUS_BEHAVIOR_DISABLED
	mouse_behavior_recursive = MOUSE_BEHAVIOR_DISABLED
	modal.focus_behavior_recursive = FOCUS_BEHAVIOR_ENABLED
	modal.mouse_behavior_recursive = MOUSE_BEHAVIOR_ENABLED
	modal.tree_exited.connect(_on_table_modal_closed.bind(previous_focus))
	add_child(modal)


func close_table_modal() -> bool:
	if not has_table_modal():
		return false
	if _table_modal.has_method("close"):
		_table_modal.close()
	elif _table_modal == squad_status:
		_table_modal.call("_close")
	else:
		_table_modal.queue_free()
	return true


func _on_table_modal_closed(previous_focus: Control) -> void:
	_table_modal = null
	focus_behavior_recursive = FOCUS_BEHAVIOR_INHERITED
	mouse_behavior_recursive = MOUSE_BEHAVIOR_INHERITED
	_restore_after_modal.call_deferred(previous_focus)


func _restore_after_modal(previous_focus: Control) -> void:
	if not is_inside_tree() or has_table_modal():
		return
	if is_instance_valid(previous_focus) and previous_focus.is_visible_in_tree():
		previous_focus.grab_focus()
	_maybe_show_fate_milestone()


func _open_archive() -> void:
	if not can_open_table_modal():
		return
	var scene := load("res://scenes/archive/wizard_archive.tscn") as PackedScene
	var archive := scene.instantiate() as Control
	archive.opens_over_table = true
	archive.z_index = 4095
	mount_table_modal(archive, archive_button)

func _toggle_fate_spread() -> void:
	if is_instance_valid(fate_spread_overlay):
		if fate_spread_overlay.has_method("close"):
			fate_spread_overlay.call("close")
		return

	if not can_open_table_modal():
		return

	var circle := get_node_or_null("DealerHall/FateCircle")
	fate_spread_overlay = circle.reader() if circle != null else FATE_SPREAD_SCENE.instantiate() as Control
	if fate_spread_overlay == null:
		return

	# Hiding the cards releases GUI focus immediately.
	var return_to := get_viewport().gui_get_focus_owner()
	if return_to == null:
		return_to = fate_spread_button
	# The physical reader fades the live controls with the camera.
	if circle == null:
		cards_root.visible = false
		fate_spread_button.visible = false
		spread_progress_label.visible = false

	fate_spread_overlay.z_index = 4095
	fate_spread_overlay.tree_exited.connect(_on_fate_spread_closed)
	mount_table_modal(fate_spread_overlay, return_to)

	if circle != null:
		pending_fate_milestone = 0
	elif pending_fate_milestone > 0 and fate_spread_overlay.has_method("play_milestone"):
		var milestone := pending_fate_milestone
		pending_fate_milestone = 0
		fate_spread_overlay.call_deferred("play_milestone", milestone)


func _on_fate_spread_closed() -> void:
	fate_spread_overlay = null
	cards_root.visible = true
	fate_spread_button.visible = true
	spread_progress_label.visible = false


func _maybe_show_fate_milestone() -> void:
	if not can_open_table_modal():
		return

	var milestone: int = RunState.get_fate_milestone_due()
	if milestone <= 0:
		return

	RunState.mark_fate_milestone_shown(milestone)
	pending_fate_milestone = milestone
	_play_table_audio("milestone")
	_toggle_fate_spread()


func _toggle_squad_status() -> void:
	if is_instance_valid(squad_status):
		squad_status.call("_close")
		return
	if not can_open_table_modal():
		return

	squad_status = SQUAD_STATUS_SCENE.instantiate() as Control
	squad_status.z_index = 100
	squad_status.tree_exited.connect(_on_squad_status_closed)
	cards_root.visible = false
	mount_table_modal(squad_status, squad_button)

func _on_squad_status_closed() -> void:
	cards_root.visible = true
	squad_status = null

func _refresh_table(show_memory: bool = true) -> void:
	selection_locked = false
	HUD.refresh_table_stats(self)

	if RunState.is_boss_due():
		default_wizard_line = "Двенадцать карт позади. Осталась та, которую я берег."
	elif RunState.has_active_card():
		default_wizard_line = "Ты уже выбрал карту. Она всё ещё ждёт, пока ты закончишь начатое."
	elif RunState.wizard_debt_active:
		default_wizard_line = "Я помню твой долг. Следующий бой тоже будет помнить."
	elif RunState.cards_resolved == 0:
		default_wizard_line = _held_line(RunState.get_card(RunState.held_card_id)) if RunState.has_held_card() else FIRST_DEAL_LINE
		if not RunState.has_held_card():
			var greeting := RunState.remembered_opening()
			if not greeting.is_empty(): default_wizard_line = greeting
	elif RunState.cards_resolved == 1 and not RunState.wizard_debt_active and not RunState.has_held_card():
		default_wizard_line = SECOND_DEAL_LINE
	elif RunState.cards_resolved < 4:
		default_wizard_line = "Начнём вежливо. Выбери, чем именно испортить себе вечер."
	elif RunState.cards_resolved < 8:
		default_wizard_line = "Теперь ставки становятся интереснее. Выбирай."
	else:
		default_wizard_line = "До надзирателя недалеко. Ошибки становятся дороже."

	# Context follows recent choices without suppressing debt, boss or memories.
	if not RunState.wizard_debt_active and not RunState.has_active_card() and not RunState.is_boss_due():
		var context_line := RunState.get_wizard_deal_line()
		if not context_line.is_empty():
			default_wizard_line = context_line

	var _ordinary_return_line := default_wizard_line
	# Keep the last actual reward for this table visit, even during previews.
	if RunState.has_meta("build_feedback"):
		_return_feedback = String(RunState.get_meta("build_feedback"))
		RunState.remove_meta("build_feedback")
		squad_button.tooltip_text = "Отряд: здоровье, навыки и реликвии героев · Tab"
		if not _return_feedback.is_empty():
			squad_button.tooltip_text += "\nПоследняя награда: " + _return_feedback
	_set_wizard_line(default_wizard_line)

	var offers := RunState.get_offer_cards()
	for index in range(offer_buttons.size()):
		var button := offer_buttons[index]
		if index >= offers.size():
			LIVING_ILLUSTRATION.clear_offer(self, button)
			button.visible = false
			continue

		CARD_DS3_SKIN.show_deal_back(button, false)
		button.visible = true
		_card_lift(button).reset()
		_setup_offer_button(button, offers[index])

	_layout_offer_cards(offers.size())
	_refresh_hold_buttons(offers)
	_update_spread_ui()
	if not fate_spread_button.has_node("JourneyThread"):
		THREAD.new().present(self, RunState, 1, RunState.resolved_card_ids)
	_animate_deal_if_needed(offers)
	RunState.ux_sample("table")

	if RunState.has_pending_wizard_meddling():
		selection_locked = true
		_disable_offer_buttons()
		_set_wizard_line("Подожди. Я ещё не закончил сдавать.")
		call_deferred("_play_pending_wizard_meddling")
	elif RunState.has_pending_wizard_wager():
		selection_locked = true
		_disable_offer_buttons()
		_set_wizard_line("Прежде чем выбирать... сыграем поинтереснее?")
		call_deferred("_show_wizard_wager")
	elif show_memory and not RunState.is_boss_due():
		var memory_event: String = RunState.wizard_memory_pending_event
		var returned_id := RunState.wizard_memory_pending_detail
		# Cache only the presentation cue before the table consumes the line.
		set_meta("dealer_memory",memory_event)
		var memory_line := RunState.consume_wizard_memory_line()
		if memory_event == "held_card_return" and not RunState.wizard_mark_card_id.is_empty() \
				and RunState.current_offer_ids.has(returned_id) and RunState.current_offer_ids.has(RunState.wizard_mark_card_id):
			var returned := RunState.get_card(returned_id)
			if returned != null:
				if RunState.is_wizard_marked_card(returned_id):
					memory_line = "«%s» я вернул со своей печатью." % returned.title
				else:
					memory_line = "«%s» вернул. Печать на соседней карте." % returned.title
		if not memory_line.is_empty():
			default_wizard_line = memory_line
			_set_wizard_line(default_wizard_line)
			call_deferred("_play_wizard_memory_tell", memory_event)
		elif not RunState.wizard_debt_active and not [3, 7, 11].has(RunState.cards_resolved):
			# Castle evidence waits behind live Wizard interventions and the
			# existing Fate/rejected-card milestone commentary.
			var castle_line: String = RunState.consume_castle_memory_line()
			if not castle_line.is_empty():
				default_wizard_line = castle_line
				_set_wizard_line(default_wizard_line)
	# Explicit Wizard actions, debt, marks, held cards, boss and narrative
	# memory retain their established precedence. Ordinary return feedback is
	# the default line so pointer previews and readers can restore it.
	if not _return_feedback.is_empty() and not selection_locked and not RunState.has_active_card() \
			and not RunState.is_boss_due() and not RunState.wizard_debt_active and not RunState.wizard_mark_danger_active \
			and not RunState.has_held_card() and RunState.cards_resolved not in [3, 7, 11] \
			and default_wizard_line == _ordinary_return_line:
		default_wizard_line = _return_feedback
		_set_wizard_line(default_wizard_line)

func _play_wizard_memory_tell(event_id: String) -> void:
	if event_id.is_empty() or not is_inside_tree():
		return

	if event_id == "deliberate_loner" or event_id == "companion_lost":
		var card_tween := cards_root.create_tween()
		card_tween.tween_property(cards_root, "modulate", Color(0.54, 0.42, 0.46, 0.72), 0.16)
		card_tween.tween_interval(0.18)
		card_tween.tween_property(cards_root, "modulate", Color.WHITE, 0.34)

		var line_tween := wizard_line.create_tween()
		line_tween.tween_property(wizard_line, "modulate", Color(1.0, 0.42, 0.30, 1.0), 0.14)
		line_tween.tween_interval(0.16)
		line_tween.tween_property(wizard_line, "modulate", Color.WHITE, 0.30)
	elif event_id == "rescue_scar":
		var line_tween := wizard_line.create_tween()
		line_tween.tween_property(wizard_line, "modulate", Color(1.0, 0.58, 0.38, 1.0), 0.14)
		line_tween.tween_interval(0.12)
		line_tween.tween_property(wizard_line, "modulate", Color.WHITE, 0.26)


func _setup_offer_button(button: Button, card: RunCardData) -> void:
	var art := button.get_node("Art") as TextureRect
	var title_label := button.get_node("Title") as Label
	var type_label := button.get_node("Type") as Label
	var description_label := button.get_node("Description") as Label
	var hint_label := button.get_node("Hint") as Label
	var mark_label := button.get_node("Mark") as Label

	button.set_meta("card_id", card.card_id)
	title_label.text = card.title
	# Full combat subtype remains available in the RMB lore reader.
	type_label.text = card.type_label if button.has_node("DS3CardFrame") else _get_card_type_line(card)
	# DS3's small ink well allows two lines only. The authoritative
	# unabridged text stays in RunCardData and the real RMB reader.
	var preview := TABLE_OFFER_SKIN.authored_printed_preview(card) if button.has_node("PrintedAperture") else card.card_preview
	var face_copy := preview if not preview.strip_edges().is_empty() else card.card_text
	description_label.text = TABLE_OFFER_SKIN.short_description(
		face_copy, 56 if button.has_node("DS3CardFrame") else 100
	)
	hint_label.text = _get_hint_text(card)
	if button.has_node("DS3CardFrame"):
		if not button.has_node("PrintedOfferRule"):
			CARD_DS3_SKIN.fit_table_copy(title_label, 18, 15, 2)
		CARD_DS3_SKIN.fit_table_copy(description_label, 16 if button.has_node("PrintedAperture") else 15, 13, 3)
	# Full lore is opened deliberately with RMB; no automatic popup may hide cards.
	button.tooltip_text = ""
	button.disabled = false
	if button.has_meta("unified_refresh"):
		button.get_meta("unified_refresh").call()
	button.modulate = Color.WHITE

	mark_label.visible = RunState.is_wizard_marked_card(card.card_id)

	if RunState.is_card_held(card.card_id):
		hint_label.text = "УДЕРЖАНО"


	art.texture = CARD_ART_CATALOG.get_run_card_texture(card.card_id)
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.material = null
	if art.texture == null and not card.art_path.is_empty():
		var texture := load(card.art_path) as Texture2D
		if texture != null:
			art.texture = texture

	_apply_card_style(button, card)
	LIVING_ILLUSTRATION.bind_offer(self, button, art, card.card_id)
	CARD_DS3_SKIN.update_printed_footer(button)
	CARD_DS3_SKIN.update_table_type(button, card.type_label)
	CARD_DS3_SKIN.update_table_roman(button, 13 if card.card_id == RunState.BOSS_CARD_ID else RunState.cards_resolved + 1)
	CHAPEL.apply(button, _risk(card) if hint_label.text.begins_with("РИСК ") else 0)

func _refresh_hold_buttons(offers: Array[RunCardData]) -> void:
	var hold_buttons: Array[Button] = [hold_a_button, hold_b_button]
	var show_hold: bool = offers.size() == 2 and not RunState.fate_hold_used and not RunState.has_active_card() and RunState.cards_resolved <= 9

	for index in range(hold_buttons.size()):
		var hold_button: Button = hold_buttons[index]
		hold_button.visible = show_hold and index < offers.size()
		hold_button.disabled = not hold_button.visible
		var offer := offer_buttons[index]
		offer.focus_neighbor_top = offer.get_path_to(hold_button) if hold_button.visible else NodePath("")
		hold_button.focus_neighbor_bottom = hold_button.get_path_to(offer)
		hold_button.text = "Удержать"

	if RunState.has_held_card():
		for index in range(offers.size()):
			if RunState.is_card_held(offers[index].card_id):
				hold_buttons[index].visible = true
				hold_buttons[index].disabled = true
				hold_buttons[index].text = "Удержано"
				for other_index in range(hold_buttons.size()):
					if other_index != index:
						hold_buttons[other_index].visible = false
				break

func _held_line(card: RunCardData) -> String:
	if card != null and card.resolution_type != "combat":
		return "Верну через две раздачи. Обязательный бой придётся переждать."
	return FIRST_HELD_LINE


func _hold_warning(hold: Button) -> String:
	if not hold.visible or hold.disabled:
		return ""
	var card := _get_button_card(offer_a_button if hold == hold_a_button else offer_b_button)
	if card == null or not RunState.is_wizard_marked_card(card.card_id):
		return ""
	if RunState.defiance_refusal_count == 1 and not RunState.defiance_order_ready:
		return "Сниму печать. Второй отказ даст «Неповиновение»."
	return "Удержишь карту — сниму печать. Золота за неё не дам."


func _preview_hold(hold: Button) -> void:
	if not can_open_table_modal() or not _choice_save_error.is_empty():
		return
	var warning := _hold_warning(hold)
	if not warning.is_empty():
		_set_wizard_line(warning)


func _on_hold_preview_ended(hold: Button) -> void:
	if can_open_table_modal() and not hold.is_hovered() and not _hold_warning(hold).is_empty():
		_restore_wizard_line()


func _on_hold_button_pressed(offer_index: int) -> void:
	if not can_open_table_modal():
		return

	var offers := RunState.get_offer_cards()
	if offer_index < 0 or offer_index >= offers.size():
		return

	var card := offers[offer_index]
	var card_button := offer_buttons[offer_index]
	var hold_button := hold_a_button if offer_index == 0 else hold_b_button
	var from_hold := hold_button.has_focus()
	var marked := RunState.is_wizard_marked_card(card.card_id)
	var had_defiance := RunState.defiance_order_ready

	selection_locked = true
	_disable_offer_buttons()
	hold_a_button.disabled = true
	hold_b_button.disabled = true
	await _animate_card_hold_stamp(card_button, hold_button)

	if not RunState.hold_offer_card(card.card_id):
		selection_locked = false
		_restore_card_pose_immediate(card_button)
		_enable_offer_buttons()
		_refresh_hold_buttons(offers)
		if from_hold:
			card_button.grab_focus()
		return

	if marked:
		default_wizard_line = "Печать снята. Карту я придержу. Выбирай другую."
		if not had_defiance and RunState.defiance_order_ready:
			default_wizard_line = "Печать снята. Приказ «Неповиновение» готов."
	else:
		default_wizard_line = _held_line(card)
	_set_wizard_line(default_wizard_line)
	if table_spread_visual != null and table_spread_visual.has_method("pulse_ritual"):
		table_spread_visual.call("pulse_ritual", "hold")
	_setup_offer_button(card_button, card)
	_refresh_hold_buttons(offers)
	await _animate_card_return_from_hold(card_button)

	selection_locked = false
	_enable_offer_buttons()
	_refresh_hold_buttons(offers)
	if from_hold:
		offer_buttons[1 - offer_index].grab_focus()


func _animate_card_hold_stamp(card_button: Button, hold_button: Button) -> void:
	_kill_card_motion(card_button)
	card_button.pivot_offset = card_button.size * 0.5
	hold_button.pivot_offset = hold_button.size * 0.5

	var target_position := hold_button.position + hold_button.size * 0.5 - card_button.size * 0.5
	var tween := card_button.create_tween()
	card_motion_tweens[card_button.name] = tween
	tween.set_parallel(true)
	tween.tween_property(card_button, "position", target_position, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(card_button, "rotation", 0.0, 0.18)
	tween.tween_property(card_button, "scale", Vector2(0.18, 0.18), 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(card_button, "modulate", Color(0.82, 0.72, 0.62, 0.86), 0.18)
	await tween.finished

	var stamp := hold_button.create_tween()
	stamp.tween_property(hold_button, "scale", Vector2(1.08, 0.92), 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	stamp.tween_property(hold_button, "scale", Vector2.ONE, 0.11).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await stamp.finished


func _animate_card_return_from_hold(card_button: Button) -> void:
	var rest_position: Vector2 = card_rest_positions.get(card_button.name, card_button.position)
	var rest_rotation := float(card_rest_rotations.get(card_button.name, 0.0))
	var tween := card_button.create_tween()
	card_motion_tweens[card_button.name] = tween
	tween.set_parallel(true)
	var size_factor := 1.0
	if card_button.has_meta("fate_seated"):
		rest_position += TABLE_OFFER_SKIN.HALL_SHIFT
		size_factor = TABLE_OFFER_SKIN.HALL_SCALE
	tween.tween_property(card_button, "position", rest_position, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(card_button, "rotation", rest_rotation, 0.18)
	tween.tween_property(card_button, "scale", Vector2.ONE*size_factor, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(card_button, "modulate", Color.WHITE, 0.16)
	await tween.finished

func _get_button_card(button: Button) -> RunCardData:
	var card_id := String(button.get_meta("card_id", ""))
	if card_id.is_empty():
		return null
	return RunState.get_card(card_id)


func _on_offer_button_pressed(button: Button) -> void:
	if not can_open_table_modal():
		return
	var card := _get_button_card(button)
	if card == null:
		return
	if RunState.is_card_held(card.card_id):
		_set_wizard_line("«Нет-нет. Эту карту ты попросил придержать. Выбирай другую.»")
		return
	_choose_card(card)

func _on_offer_button_mouse_entered(button: Button) -> void:
	if not can_open_table_modal():
		return

	var card := _get_button_card(button)
	if card != null:
		_animate_card_hover(button, true)
		_preview_card(card)

func _on_offer_button_mouse_exited(button: Button) -> void:
	if has_table_modal():
		return
	if not selection_locked and not deal_in_progress:
		_animate_card_hover(button, button.has_focus())
	_restore_wizard_line()

func _on_offer_inspect_requested(button: Button) -> void:
	if not can_open_table_modal():
		return
	var card := _get_button_card(button)
	if card == null:
		return
	var art: Texture2D = (button.get_node("Art") as TextureRect).texture
	var annotation := ""
	if RunState.is_wizard_marked_card(card.card_id):
		annotation = _mark_terms()
	if RunState.is_card_held(card.card_id):
		annotation += "\nУДЕРЖАНО: вернётся через две раздачи."
		if card.resolution_type != "combat":
			annotation += " Обязательный бой отложит возврат на одну раздачу."
	button.grab_focus()
	card_lore_inspect = CARD_LORE_INSPECT_SCENE.instantiate() as Control
	mount_table_modal(card_lore_inspect, button)
	if card.resolution_type == "combat":
		annotation += "\nОценка риска %d из 3 · %s" % [_risk(card), _prize(card)]
	card_lore_inspect.call("present", card.title, _get_card_type_line(card), card.card_text, art, annotation, button.get_meta("frame_grade", 0))
	card_lore_inspect.tree_exited.connect(_on_card_lore_closed)


func _on_card_lore_closed() -> void:
	card_lore_inspect = null
	_restore_wizard_line()


func _configure_card_pivots() -> void:
	for button in offer_buttons:
		button.pivot_offset = button.size * 0.5

func _layout_offer_cards(offer_count: int) -> void:
	for index in range(offer_buttons.size()):
		var button := offer_buttons[index]
		if not button.visible:
			continue

		var rest_position := SINGLE_CARD_POSITION
		var rest_rotation := 0.0
		if offer_count > 1:
			if index == 0:
				rest_position = LEFT_CARD_POSITION
				rest_rotation = LEFT_CARD_ROTATION
			else:
				rest_position = RIGHT_CARD_POSITION
				rest_rotation = RIGHT_CARD_ROTATION

		rest_position = TABLE_OFFER_SKIN.offer_origin(rest_position, button.size.x)
		card_rest_positions[button.name] = rest_position
		card_rest_rotations[button.name] = rest_rotation
		if not deal_in_progress:
			button.position = rest_position
			button.rotation = rest_rotation
			button.scale = Vector2.ONE
			TABLE_OFFER_SKIN.seat(button)
			button.modulate = Color.WHITE
			button.z_index = 2

func _update_spread_ui() -> void:
	var deck_count := RunState.remaining_card_ids.size()
	if not RunState.has_active_card():
		deck_count = maxi(0, deck_count - RunState.current_offer_ids.size())

	var discard_count := RunState.rejected_card_ids.size()
	deck_count_label.text = "%02d" % deck_count
	discard_count_label.text = "%02d" % discard_count
	var remaining_to_boss: int = maxi(0, RunState.ACT_CARD_TARGET - RunState.cards_resolved)
	if RunState.is_boss_due():
		spread_progress_label.text = "XIII • ПРИГОВОР"
	else:
		spread_progress_label.text = "ДО XIII • %02d" % remaining_to_boss
	spread_progress_label.visible = false

	if table_spread_visual != null and table_spread_visual.has_method("refresh"):
		table_spread_visual.call("refresh")


func _animate_deal_if_needed(offers: Array[RunCardData]) -> void:
	var signature := ""
	for card in offers:
		signature += "%s|" % card.card_id

	if signature == dealt_offer_signature:
		return

	dealt_offer_signature = signature
	if RunState.has_active_card():
		deal_in_progress = false
		for button in offer_buttons:
			if button.visible:
				_restore_card_pose_immediate(button)
		return

	deal_in_progress = true
	_disable_offer_buttons()
	if table_spread_visual != null and table_spread_visual.has_method("pulse_deal"):
		table_spread_visual.call("pulse_deal")
	call_deferred("_play_deal_sounds", offers.size())

	var deal_mode := "neutral"
	if RunState.wizard_wagers_accepted > RunState.wizard_wagers_declined:
		deal_mode = "pleased"
	elif RunState.wizard_wagers_declined > RunState.wizard_wagers_accepted:
		deal_mode = "irritated"

	var visible_index := 0
	for button in offer_buttons:
		if not button.visible:
			continue

		var rest_position: Vector2 = card_rest_positions.get(button.name, button.position)
		var rest_rotation := float(card_rest_rotations.get(button.name, 0.0))
		var delay := float(visible_index) * (0.16 if deal_mode == "pleased" else (0.09 if deal_mode == "irritated" else 0.13))
		visible_index += 1

		var duration := 0.34
		var start_rotation := -0.15 + float(visible_index) * 0.018
		var start_scale := Vector2(0.08, 0.68)
		var start_modulate := Color(0.54, 0.38, 0.36, 0.22)
		if deal_mode == "pleased":
			duration = 0.40
			start_rotation = -0.08 + float(visible_index) * 0.012
			start_scale = Vector2(0.12, 0.72)
			start_modulate = Color(0.70, 0.52, 0.46, 0.30)
		elif deal_mode == "irritated":
			duration = 0.25
			start_rotation = (-0.24 if visible_index % 2 == 1 else 0.24)
			start_scale = Vector2(0.06, 0.88)
			start_modulate = Color(0.62, 0.22, 0.18, 0.34)

		_kill_card_motion(button)
		CARD_DS3_SKIN.show_deal_back(button, true)
		if button.has_node("PrintedOfferRule"):
			# The first card clears the second while crossing the table.
			button.z_index = 9 - visible_index
			button.modulate = Color.WHITE
			var flight := button.create_tween()
			card_motion_tweens[button.name] = flight
			var step := TABLE_OFFER_SKIN._printed_deal_step.bind(button, rest_position, start_rotation, rest_rotation)
			step.call(0.0)
			flight.tween_method(step, 0.0, 1.0, duration + 0.09).set_delay(delay)
			continue
		button.position = DEAL_SOURCE_POSITION
		button.rotation = start_rotation
		button.scale = start_scale
		# Solid paper stays opaque throughout the R3 deal. Preserve motion and timing.
		if CARD_DS3_SKIN.uses_r3_back():
			start_modulate = Color.WHITE
		button.modulate = start_modulate
		button.z_index = 6

		var tween := button.create_tween()
		card_motion_tweens[button.name] = tween
		tween.set_parallel(true)
		tween.tween_property(button, "position", rest_position, duration).set_delay(delay).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(button, "rotation", rest_rotation, duration).set_delay(delay).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(button, "scale", Vector2.ONE, duration - 0.04).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(button, "modulate", Color.WHITE, duration - 0.08).set_delay(delay)
		if CARD_DS3_SKIN.uses_r3_back():
			tween.tween_callback(CARD_DS3_SKIN.show_deal_back.bind(button, false)).set_delay(delay + duration * 0.72)

	var total_delay := 0.56 if deal_mode == "pleased" else (0.38 if deal_mode == "irritated" else 0.50)
	total_delay += maxf(0.0, float(visible_index - 1) * (0.16 if deal_mode == "pleased" else (0.09 if deal_mode == "irritated" else 0.13)))
	call_deferred("_finish_deal_animation", total_delay)

func _play_deal_sounds(card_count: int) -> void:
	for index in range(card_count):
		if not is_inside_tree():
			return
		if index > 0:
			await get_tree().create_timer(0.13).timeout
			if not is_inside_tree():
				return
		_play_table_audio("deal")

func _finish_deal_animation(duration: float) -> void:
	if not is_inside_tree():
		return
	await get_tree().create_timer(duration).timeout
	if not is_inside_tree():
		return
	deal_in_progress = false
	for button in offer_buttons:
		if button.visible:
			_restore_card_pose_immediate(button)
	if not selection_locked:
		_enable_offer_buttons()
		call_deferred("_maybe_show_fate_milestone")

func _on_offer_button_gui_input(event: InputEvent, button: Button) -> void:
	if event is InputEventMouseMotion and button.is_hovered() and not button.is_pressed() and can_open_table_modal():
		if _card_lift(button).mode != 1:
			_animate_card_hover(button, true)
		else:
			_animate_offer_lean(button, CARD_LIFT.pointer(button))


func _on_offer_button_down(button: Button) -> void:
	if button.disabled or not can_open_table_modal() or not card_rest_positions.has(button.name):
		return
	_card_lift(button).pose(-1)


func _on_offer_button_up(button: Button) -> void:
	if can_open_table_modal():
		_animate_card_hover(button, button.is_hovered() or button.has_focus())


func _on_offer_button_focus_entered(button: Button) -> void:
	if can_open_table_modal():
		_animate_card_hover(button, true)
		var card := _get_button_card(button)
		if card != null and RunState.is_wizard_marked_card(card.card_id):
			_preview_card(card)


func _on_offer_button_focus_exited(button: Button) -> void:
	if can_open_table_modal():
		_animate_card_hover(button, button.is_hovered())
		if not button.is_hovered() and RunState.is_wizard_marked_card(String(button.get_meta("card_id", ""))):
			_restore_wizard_line()


func _card_lift(button: Button) -> Node:
	return button.get_node("TableCardLift")


func _animate_offer_lean(button: Button, point: Vector2) -> void:
	_card_lift(button).lean(point)


func _animate_card_hover(button: Button, raised: bool) -> void:
	if not card_rest_positions.has(button.name) or not can_open_table_modal() or button.disabled:
		return
	if raised and button.is_pressed():
		_on_offer_button_down(button)
		return
	var point := CARD_LIFT.pointer(button) if raised and button.is_hovered() else Vector2.ZERO
	var lift := _card_lift(button)
	var target := 1 if raised else 0
	if lift.mode != target:
		_play_table_audio("lift" if raised else "lay")
	lift.pose(target, point)


func _restore_card_pose_immediate(button: Button) -> void:
	_kill_card_motion(button)
	if card_rest_positions.has(button.name):
		button.position = card_rest_positions[button.name]
		button.rotation = float(card_rest_rotations.get(button.name, 0.0))
	button.scale = Vector2.ONE
	TABLE_OFFER_SKIN.seat(button)
	button.modulate = Color.WHITE
	button.z_index = 2


func _kill_card_motion(button: Button) -> void:
	CARD_DS3_SKIN.show_deal_back(button, false)
	_card_lift(button).reset()
	var tween_value = card_motion_tweens.get(button.name)
	if tween_value is Tween:
		var tween := tween_value as Tween
		if tween.is_valid():
			tween.kill()
	card_motion_tweens.erase(button.name)


func _pulse_wizard_reaction(kind: String = "attention") -> void:
	if wizard_backdrop == null:
		return

	if wizard_reaction_tween != null and wizard_reaction_tween.is_valid():
		wizard_reaction_tween.kill()

	var tint := Color(1.0, 0.92, 0.88, 1.0)
	var attack_time := 0.08
	var settle_time := 0.26
	match kind:
		"meddle":
			tint = Color(1.0, 0.70, 0.62, 1.0)
			attack_time = 0.06
			settle_time = 0.34
		"pleased":
			tint = Color(1.0, 0.86, 0.72, 1.0)
		"cold":
			tint = Color(0.82, 0.90, 1.0, 1.0)
			settle_time = 0.30
		"offer":
			tint = Color(1.0, 0.84, 0.78, 1.0)

	if table_spread_visual != null and table_spread_visual.has_method("pulse_ritual"):
		table_spread_visual.call("pulse_ritual", kind)

	wizard_reaction_tween = wizard_backdrop.create_tween()
	wizard_reaction_tween.tween_property(wizard_backdrop, "modulate", tint, attack_time)
	wizard_reaction_tween.tween_interval(0.04)
	wizard_reaction_tween.tween_property(wizard_backdrop, "modulate", Color.WHITE, settle_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _play_table_audio(event_name: String) -> void:
	if table_audio != null and table_audio.has_method("play_event"):
		table_audio.call("play_event", event_name)

func _get_card_type_line(card: RunCardData) -> String:
	if card.card_id == "cursed_kennels":
		return "БОЙ • РЫВОК"
	if OS.is_debug_build():
		var session := get_tree().root.get_node_or_null("QAHubSession")
		if is_instance_valid(session) and session.kennels_trial_card(card.card_id) == card:
			return "БОЙ • РЫВОК"
	if card.card_id == "cursed_armory" or card.resource_path == "res://resources/cards/qa_combat_diversity/armory_trial.tres":
		return "БОЙ • ЗАМАХ 110°"
	match card.card_id:
		"bone_patrol":
			return "БОЙ • ФРОНТ"
		"graveyard_ambush":
			return "БОЙ • ДАЛЬНИЙ"
		"gallows_volley":
			return "БОЙ • 2 ЛУЧНИКА"
		"grave_bell":
			return "БОЙ • ЛЕЧЕНИЕ"
		"bone_crush":
			return "БОЙ • ТРИ ПАРЫ"
		"crypt_guard":
			return "ЭЛИТА • AOE"
		"ossuary_gate":
			return "БОЙ • ЛЕЧЕНИЕ"
		"death_wager":
			return "СТАВКА • AOE + ДАЛЬНИЙ"
		"bone_swarm":
			return "БОЙ • ДВЕ ТРОЙКИ"
		"grave_crossfire":
			return "БОЙ • ПЕРЕКРЁСТНЫЙ ОГОНЬ"
		"iron_wall":
			return "БОЙ • 2 СТРАЖА"
		"last_bell":
			return "БОЙ • 2 ЗВОНАРЯ"
		"firing_square":
			return "БОЙ • 4 ЛУЧНИКА"
		"bone_ritual":
			return "БОЙ • СМЕШАННЫЙ"
		"bone_warden":
			return "БОСС • AOE • ФАЗЫ"
		_:
			return card.type_label

# Ordinal estimate, never a win probability. No reward generation or RNG.
func _risk(card: RunCardData) -> int:
	if card.card_id in [RunState.BOSS_CARD_ID, "crypt_guard", "death_wager"]:
		return 3
	var level := clampi(card.tier + 1, 1, 3)
	var hp := 0.0
	var maximum := 0.0
	for role in RunState.party_roles:
		hp += RunState.get_hero_current_hp(role)
		maximum += RunState.get_hero_max_hp(role)
	if hp < maximum * 0.6:
		level += 1
	if RunState.is_wizard_marked_card(card.card_id):
		level += 1
	return mini(level, 3)


func _prize(card: RunCardData) -> String:
	match card.card_id:
		RunState.BOSS_CARD_ID:
			return "ФИНАЛ"
		"death_wager":
			return "ВЫБОР"
		"crypt_guard":
			return "ЗОЛОТО" if RunState.get_available_artifact_ids().is_empty() else "РЕЛИКВИЯ"
	return "РАЗВИТИЕ" if RunState.major_upgrade_due(card) else "ЗОЛОТО"


func _get_hint_text(card: RunCardData) -> String:
	if RunState.has_active_card():
		return "ПОВТОРИТЬ"
	if card.card_id == RunState.BOSS_CARD_ID:
		return "ПРИНЯТЬ ВЫЗОВ"
	if card.resolution_type == "combat":
		return "РИСК %d/3 · %s" % [_risk(card), _prize(card)]
	return "ВЫБРАТЬ"


func _apply_card_style(button: Button, card: RunCardData) -> void:
	if button.has_node("DS3CardFrame"):
		CARD_DS3_SKIN._empty_button(button)
		CARD_DS3_SKIN.grade(button.get_node("Art") as TextureRect)
		return
	var combat_like := card.type_label == "БОЙ" or card.type_label == "ЭЛИТА" or card.type_label == "БОСС"
	var event_like := not combat_like

	MISDEAL_UI_KIT.apply_parchment_offer_card_frame(
		button,
		card.card_id == RunState.BOSS_CARD_ID,
		RunState.is_wizard_marked_card(card.card_id),
		RunState.is_card_held(card.card_id)
	)

	var type_label := button.get_node("Type") as Label
	var title_label := button.get_node("Title") as Label
	type_label.add_theme_color_override(
		"font_color",
		Color("#5b4531") if event_like else Color("#743e2c")
	)
	title_label.add_theme_color_override(
		"font_color",
		Color("#332119") if event_like else Color("#362018")
	)

	if card.card_id == RunState.BOSS_CARD_ID:
		type_label.add_theme_color_override("font_color", Color(0.58, 0.14, 0.10, 1.0))
		title_label.add_theme_color_override("font_color", Color(0.35, 0.09, 0.07, 1.0))
	elif RunState.is_wizard_marked_card(card.card_id):
		type_label.add_theme_color_override("font_color", Color(0.53, 0.24, 0.10, 1.0))
		title_label.add_theme_color_override("font_color", Color(0.36, 0.14, 0.06, 1.0))

func _preview_card(card: RunCardData) -> void:
	if selection_locked:
		return
	var line := _mark_terms() if RunState.is_wizard_marked_card(card.card_id) else card.wizard_line
	_set_wizard_line(_choice_save_error if not _choice_save_error.is_empty() else line)


func _mark_terms() -> String:
	return "ПЕЧАТЬ: +%d золота. В следующем бою урон врагов +%d%%." % [
		RunState.get_wizard_mark_gold_reward(), roundi(RunState.WIZARD_MARK_ENEMY_DAMAGE_BONUS * 100.0)
	]

func _set_wizard_line(message: String) -> void:
	wizard_line.text = message
	HUD.fit_wizard_line(wizard_line)
	if not _return_feedback.is_empty() and message == _return_feedback:
		wizard_line.tooltip_text = _return_feedback
		wizard_line.mouse_filter = Control.MOUSE_FILTER_PASS


func _restore_wizard_line() -> void:
	if selection_locked or not is_inside_tree():
		return
	var focused := get_viewport().gui_get_focus_owner()
	if focused in [hold_a_button, hold_b_button] and can_open_table_modal() and _choice_save_error.is_empty():
		var warning := _hold_warning(focused)
		if not warning.is_empty():
			_set_wizard_line(warning)
			return
	if focused is Button and focused in offer_buttons and can_open_table_modal():
		var card := _get_button_card(focused)
		if card != null and RunState.is_wizard_marked_card(card.card_id):
			_preview_card(card)
			return
	_set_wizard_line(_choice_save_error if not _choice_save_error.is_empty() else default_wizard_line)

func _show_wizard_wager() -> void:
	if deal_in_progress:
		await get_tree().create_timer(0.70).timeout

	if not RunState.has_pending_wizard_wager():
		selection_locked = false
		_enable_offer_buttons()
		return

	# The wager takes focus before the usual return line can play. Show the
	# promise on the offer itself, leaving the decision and its memory intact.
	var returned_title := ""
	if RunState.wizard_memory_pending_event == "held_card_return" and RunState.current_offer_ids.has(RunState.wizard_memory_pending_detail):
		var returned := RunState.get_card(RunState.wizard_memory_pending_detail)
		if returned != null:
			returned_title = returned.title
	TABLE_DS3_PASS.WAGER_VISUAL.set_quote(wager_panel, returned_title, RunState.remembered_wager())
	wager_root.visible = true
	fate_spread_button.hide()
	# The visible offer captures keyboard focus; no underlying card can be selected.
	focus_behavior_recursive = FOCUS_BEHAVIOR_DISABLED
	wager_root.focus_behavior_recursive = FOCUS_BEHAVIOR_ENABLED
	wager_refuse_button.grab_focus()
	_pulse_wizard_reaction("offer")
	wager_panel.pivot_offset = wager_panel.size * 0.5
	wager_panel.scale = Vector2(0.95, 0.95)
	wager_panel.modulate = Color(1.0, 0.80, 0.72, 0.0)
	wager_risk_panel.modulate.a = 0.0
	wager_reward_panel.modulate.a = 0.0

	var tween := wager_panel.create_tween()
	tween.set_parallel(true)
	tween.tween_property(wager_panel, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(wager_panel, "modulate", Color.WHITE, 0.16)

	var detail_tween := wager_panel.create_tween()
	detail_tween.set_parallel(true)
	detail_tween.tween_property(wager_risk_panel, "modulate:a", 1.0, 0.14).set_delay(0.07)
	detail_tween.tween_property(wager_reward_panel, "modulate:a", 1.0, 0.14).set_delay(0.11)

func _accept_wizard_wager() -> void:
	if not RunState.accept_pending_wizard_wager():
		return

	_close_wizard_wager()
	_refresh_table(false)
	default_wizard_line = "Вот и договорились. Следующий бой станет больнее, добыча — вдвое слаще. И я дам тебе ещё один приказ: «ЖЕРТВА»."
	_set_wizard_line(default_wizard_line)
	_pulse_wizard_reaction("pleased")

func _close_wizard_wager() -> void:
	wager_root.visible = false
	fate_spread_button.show()
	wager_root.focus_behavior_recursive = FOCUS_BEHAVIOR_INHERITED
	focus_behavior_recursive = FOCUS_BEHAVIOR_INHERITED
	selection_locked = false


func _refuse_wizard_wager() -> void:
	if not RunState.decline_pending_wizard_wager():
		return

	_close_wizard_wager()
	_refresh_table(false)
	default_wizard_line = "Какая осторожность. Почти разочаровывает."
	_set_wizard_line(default_wizard_line)
	_pulse_wizard_reaction("cold")


func _play_pending_wizard_meddling() -> void:
	if not RunState.has_pending_wizard_meddling():
		selection_locked = false
		_enable_offer_buttons()
		return

	await get_tree().create_timer(0.46).timeout
	if not RunState.has_pending_wizard_meddling():
		selection_locked = false
		_enable_offer_buttons()
		return

	var offer_index := RunState.get_pending_wizard_meddling_index()
	if offer_index < 0 or offer_index >= offer_buttons.size():
		selection_locked = false
		_enable_offer_buttons()
		return

	var button := offer_buttons[offer_index]
	_restore_card_pose_immediate(button)
	button.pivot_offset = button.size * 0.5

	var rest_position := button.position
	var rest_scale := button.scale
	var rest_rotation := float(card_rest_rotations.get(button.name, button.rotation))
	var tell_rotation := rest_rotation + (-0.035 if offer_index == 0 else 0.035)
	var tell_tween := button.create_tween()
	tell_tween.set_parallel(true)
	tell_tween.tween_property(button, "position", rest_position + Vector2(0.0, -5.0), 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tell_tween.tween_property(button, "rotation", tell_rotation, 0.10)
	tell_tween.tween_property(button, "scale", rest_scale*1.015, 0.10)
	await tell_tween.finished

	var settle_tween := button.create_tween()
	settle_tween.set_parallel(true)
	settle_tween.tween_property(button, "position", rest_position, 0.10)
	settle_tween.tween_property(button, "rotation", rest_rotation, 0.10)
	settle_tween.tween_property(button, "scale", rest_scale, 0.10)
	await settle_tween.finished
	await get_tree().create_timer(0.08).timeout

	_set_wizard_line("Нет. Эту карту я передумал отдавать.")
	_pulse_wizard_reaction("meddle")
	_play_table_audio("meddle")

	var close_tween := button.create_tween()
	close_tween.set_parallel(true)
	close_tween.tween_property(button, "scale", rest_scale*Vector2(0.06, 1.0), 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	close_tween.tween_property(button, "modulate", Color(0.52, 0.16, 0.14, 1.0), 0.16)
	await close_tween.finished

	var result := RunState.apply_pending_wizard_meddling()
	if result.is_empty():
		button.scale = rest_scale
		button.modulate = Color.WHITE
		selection_locked = false
		_enable_offer_buttons()
		_restore_wizard_line()
		return

	var old_card := RunState.get_card(String(result.get("old_card_id", "")))
	var new_card := RunState.get_card(String(result.get("new_card_id", "")))
	if new_card == null:
		button.scale = rest_scale
		button.modulate = Color.WHITE
		selection_locked = false
		_enable_offer_buttons()
		_refresh_table()
		return

	_setup_offer_button(button, new_card)
	var hint_label := button.get_node("Hint") as Label
	hint_label.text = "ПОДМЕНЕНО"
	CHAPEL.swap_notice(button, true)

	button.scale = rest_scale*Vector2(0.06, 1.0)
	button.modulate = Color(1.0, 0.50, 0.34, 1.0)
	var open_tween := button.create_tween()
	open_tween.set_parallel(true)
	open_tween.tween_property(button, "scale", rest_scale, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	open_tween.tween_property(button, "modulate", Color.WHITE, 0.20)
	await open_tween.finished

	hint_label.text = _get_hint_text(new_card)
	CHAPEL.swap_notice(button, false)
	# A protected card can return on the same deal as the adjacent swap.
	# Resolve both in this line so the return cannot leak into Continue or the next deal.
	var kept := RunState.get_card(RunState.current_offer_ids[1 - offer_index])
	if kept != null and RunState.wizard_memory_pending_event == "held_card_return" \
			and RunState.wizard_memory_pending_detail == kept.card_id:
		RunState.consume_wizard_memory_line()
		default_wizard_line = "«%s» я вернул, как обещал. А вторую карту подменил." % kept.title
	else:
		var old_title := old_card.title if old_card != null else "та карта"
		default_wizard_line = "«%s»? Нет. Сегодня ты получишь «%s». Так интереснее." % [old_title, new_card.title]
	_set_wizard_line(default_wizard_line)
	selection_locked = false
	_enable_offer_buttons()


func _choose_card(card: RunCardData) -> void:
	if not can_open_table_modal():
		return

	# A fresh choice is destructive (offer, deck, mark, history). Do not
	# accept it unless the existing pre-choice checkpoint can be written.
	# An already-active card uses the legacy continuation path; a TABLE
	# checkpoint cannot represent an unfinished active card.
	var save := RUN_SAVE.instance()
	if not RunState.has_active_card() and not save.write_slot(RunState):
		_choice_save_error = "Сохранение не удалось. Карта не выбрана. Повторите попытку."
		_set_wizard_line(_choice_save_error)
		wizard_line.tooltip_text = save.error_message if not save.error_message.is_empty() else _choice_save_error
		return
	if not _choice_save_error.is_empty():
		_choice_save_error = ""
		wizard_line.tooltip_text = ""
		_set_wizard_line(default_wizard_line)
	var was_marked: bool = RunState.is_wizard_marked_card(card.card_id)
	var prior := THREAD.snapshot(RunState, 1, RunState.cards_resolved + 1, card.card_id)
	if not RunState.choose_card(card.card_id):
		return
	RunState.ux_sample("card",card.card_id)

	_clear_ledger_relic_mark()
	selection_locked = true
	_disable_offer_buttons()
	hold_a_button.visible = false
	hold_b_button.visible = false
	if was_marked:
		_set_wizard_line("«Печать принята. +%d золота. А следующий бой получит свои +15%% боли.»" % RunState.get_wizard_mark_gold_reward())
		_pulse_wizard_reaction("meddle")
	else:
		_set_wizard_line(card.wizard_line)
	for offer in offer_buttons:
		if offer.visible and offer.get_meta("card_id", "") == card.card_id:
			THREAD.enter(RunState, offer, prior)
			break
	if not was_marked: _pulse_wizard_reaction("attention")
	await _animate_card_choice(card.card_id)

	match card.resolution_type:
		"combat":
			SCENE_ROUTER.change_to(self, "res://scenes/battle/battle.tscn")
		"event", "prototype":
			if not preload("res://scripts/event/table_ritual.gd").present(self, card.card_id, card.target_path):
				SCENE_ROUTER.change_to(self, card.target_path)
		_:
			push_warning("Unknown run card resolution type: %s" % card.resolution_type)
			selection_locked = false
			_refresh_table()

func _animate_card_choice(chosen_card_id: String) -> void:
	_play_table_audio("select")
	if table_spread_visual != null and table_spread_visual.has_method("pulse_ritual"):
		table_spread_visual.call("pulse_ritual", "choice")
	var has_rejected := false

	for button in offer_buttons:
		if not button.visible:
			continue

		_kill_card_motion(button)
		var button_card_id := String(button.get_meta("card_id", ""))
		var tween := button.create_tween()
		card_motion_tweens[button.name] = tween
		tween.set_parallel(true)

		if button_card_id == chosen_card_id:
			button.z_index = 30
			if button.has_node("PrintedOfferRule"):
				TABLE_OFFER_SKIN.animate_choice(button, tween, true)
				# Carry the same printed card into the existing fade without adding a wait.
				tween.chain().tween_property(button, "scale", Vector2.ONE * 1.32, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				continue
			tween.tween_property(button, "position", SINGLE_CARD_POSITION + Vector2((TABLE_OFFER_SKIN.CARD_SIZE.x - button.size.x) * 0.5, 24.0), 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tween.tween_property(button, "rotation", 0.0, 0.26)
			tween.tween_property(button, "scale", Vector2(1.08, 1.08), 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tween.tween_property(button, "modulate", Color(1.08, 0.98, 0.90, 1.0), 0.22)
		else:
			has_rejected = true
			button.z_index = 8
			if button.has_node("PrintedOfferRule"):
				TABLE_OFFER_SKIN.animate_choice(button, tween, false)
				continue
			tween.tween_property(button, "position", DISCARD_TARGET_POSITION, 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tween.tween_property(button, "rotation", 0.13, 0.30)
			tween.tween_property(button, "scale", Vector2(0.42, 0.42), 0.30)
			tween.tween_property(button, "modulate", Color(0.48, 0.34, 0.32, 0.15), 0.28)

	if has_rejected:
		await get_tree().create_timer(0.22).timeout
		_update_spread_ui()
		_play_table_audio("discard")
		if table_spread_visual != null and table_spread_visual.has_method("pulse_discard"):
			table_spread_visual.call("pulse_discard")
		var discard_pulse := discard_count_label.create_tween()
		discard_count_label.pivot_offset = discard_count_label.size * 0.5
		discard_pulse.tween_property(discard_count_label, "scale", Vector2(1.16, 1.16), 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		discard_pulse.tween_property(discard_count_label, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await get_tree().create_timer(0.12).timeout
	else:
		await get_tree().create_timer(0.32).timeout
		_update_spread_ui()


func _disable_offer_buttons() -> void:
	for button in offer_buttons:
		_card_lift(button).reset()
		button.disabled = true
		if button.has_meta("unified_refresh"):
			button.get_meta("unified_refresh").call()
	hold_a_button.disabled = true
	hold_b_button.disabled = true


func _enable_offer_buttons() -> void:
	if deal_in_progress or selection_locked:
		return

	for button in offer_buttons:
		if button.visible:
			button.disabled = false
			if button.has_meta("unified_refresh"):
				button.get_meta("unified_refresh").call()

	var offers := RunState.get_offer_cards()
	_refresh_hold_buttons(offers)
	call_deferred("_maybe_show_fate_milestone")

