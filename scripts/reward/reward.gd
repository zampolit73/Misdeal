extends Control

const RELIC_FEEDBACK := preload("res://scripts/reward/relic_reward_feedback.gd")
const RELIC_RECEIPT := preload("res://scripts/reward/relic_receipt.gd")
const BUILD_FEEDBACK := preload("res://scripts/ui/run_build_feedback.gd")

const BACKDROP_READOUTS := preload("res://scripts/ui/table_backdrop_readouts.gd")
const DETAIL_SCENE := preload("res://scenes/table/card_lore_inspect.tscn")
var _details: Control
var reward_input_locked := false
var reward_completed := false

const UI_MOTION := preload("res://scripts/ui/ui_motion.gd")

const SCENE_ROUTER := preload("res://scripts/core/scene_router.gd")
const RUN_SAVE := preload("res://scripts/core/run_save_service.gd")
const SYSTEM_DIALOG := preload("res://scripts/ui/system_dialog.gd")

const APPROVED_CHOICE_ART := preload("res://scripts/ui/approved_choice_art.gd")
const CARD_ART_CATALOG := preload("res://scripts/ui/card_art_catalog.gd")
const CARD_DS3_SKIN := preload("res://scripts/ui/card_ds3_skin.gd")
const ARTIFACT_ART_CATALOG := preload("res://scripts/ui/artifact_art_catalog.gd")
const MISDEAL_UI_KIT := preload("res://scripts/ui/misdeal_ui_kit.gd")
const LOOT_UI := preload("res://scripts/ui/wizard_reliquary.gd")
const LOOT_LAYOUT := preload("res://assets/pixel/ui/reward_loot_v1/layout_1280x720.json")
const LOOT_PLATE := preload("res://assets/pixel/ui/reward_loot_v1/runtime/loot_plate.webp")
const LOOT_HOVER := preload("res://assets/pixel/ui/reward_loot_v1/runtime/claim_hover.webp")
const LOOT_PRESSED := preload("res://assets/pixel/ui/reward_loot_v1/runtime/claim_pressed.webp")
const LOOT_DISABLED := preload("res://assets/pixel/ui/reward_loot_v1/runtime/claim_disabled.webp")
const LOOT_BONE := Color("e5ccac")
const ELITE_TROPHY := preload("res://scripts/reward/elite_trophy.gd")
const DEATH_WAGER_VIEW := preload("res://scripts/reward/death_wager_view.gd")
const GLASS_DEVELOPMENT := preload("res://scripts/reward/smoked_glass.gd")
const HERO_DEVELOPMENT := preload("res://scripts/reward/hero_development.gd")
var _relic_receipt: RELIC_RECEIPT
var _elite_trophy: ELITE_TROPHY
var _development: HERO_DEVELOPMENT
var _death_wager: DEATH_WAGER_VIEW
var _wager_hidden_layers: Array[CanvasItem] = []
const ROLE_FALLBACK_ART := {
	"knight": preload("res://assets/art/units/knight.webp"),
	"ranger": preload("res://assets/art/units/ranger.webp"),
	"mage": preload("res://assets/art/units/mage.webp"),
}

# D380: concise card-face copy only. The exact authored modifier from
# _get_upgrade_quick_effect() remains unchanged in the reader and gameplay.
# A physical DS3 parchment strip is only tall enough for TWO compact lines.
const UPGRADE_EFFECT_CARD_COPY := {
	"knight_iron_oath": "+65 HP\n+15% ИНТЕРВАЛ",
	"knight_executioner": "+45% УРОН\n−30 HP",
	"knight_cleaver": "45% УРОНА ПО ОБЛАСТИ\n+12% ИНТЕРВАЛ",
	"ranger_longshot": "+30% УРОН · +ДАЛЬНОСТЬ\n+18% ИНТЕРВАЛ АТАК",
	"ranger_arrowstorm": "−38% ИНТЕРВАЛ АТАК\n−22% УРОН СТРЕЛЫ",
	"ranger_beast_trail": "+35% ДВИЖ. · −10% ИНТЕРВАЛ АТАК\n−15 HP",
	"mage_glass_heart": "+65% УРОН\n−35 HP",
	"mage_overload": "−35% ИНТЕРВАЛ АТАК · −12% УРОН\n−15% ДВИЖ.",
	"mage_wildfire": "+75 К РАДИУСУ · СИЛЬНЕЕ ВЗРЫВ\n−10% ОСН. УРОН",
}

@onready var title_label: Label = $Title
@onready var summary_label: Label = $Summary
@onready var hint_label: Label = $Hint
@onready var run_stats_label: Label = $RunStats
@onready var progress_marks_label: Label = $ProgressMarks
@onready var hover_summary_label: Label = $HoverSummary
@onready var header_panel: Panel = $HeaderPanel
@onready var rewards_root: HBoxContainer = $Rewards
@onready var blood_coin_button: Button = $Rewards/BloodCoin
@onready var iron_ward_button: Button = $Rewards/IronWard
@onready var tempered_steel_button: Button = $Rewards/TemperedSteel

var reward_buttons: Array[Button] = []
var option_ids: Array[String] = ["", "", ""]
var reward_mode := ""
var _entry_build: Dictionary
var _reward_effect := ""
var upgrade_portraits: Array[TextureRect] = []
var upgrade_role_labels: Array[Label] = []
var upgrade_title_labels: Array[Label] = []
var upgrade_description_labels: Array[Label] = []
var upgrade_quick_labels: Array[Label] = []
var upgrade_choose_bars: Array[Panel] = []

func _ready() -> void:
	_entry_build = BUILD_FEEDBACK.capture(RunState)
	reward_buttons = [blood_coin_button, iron_ward_button, tempered_steel_button]
	upgrade_portraits = [$Rewards/BloodCoin/Portrait, $Rewards/IronWard/Portrait, $Rewards/TemperedSteel/Portrait]
	upgrade_role_labels = [$Rewards/BloodCoin/Role, $Rewards/IronWard/Role, $Rewards/TemperedSteel/Role]
	upgrade_title_labels = [$Rewards/BloodCoin/UpgradeTitle, $Rewards/IronWard/UpgradeTitle, $Rewards/TemperedSteel/UpgradeTitle]
	upgrade_description_labels = [$Rewards/BloodCoin/UpgradeDescription, $Rewards/IronWard/UpgradeDescription, $Rewards/TemperedSteel/UpgradeDescription]
	upgrade_quick_labels = [$Rewards/BloodCoin/QuickEffect, $Rewards/IronWard/QuickEffect, $Rewards/TemperedSteel/QuickEffect]
	upgrade_choose_bars = [$Rewards/BloodCoin/ChooseBar, $Rewards/IronWard/ChooseBar, $Rewards/TemperedSteel/ChooseBar]
	_apply_ui_kit()
	for index in range(reward_buttons.size()):
		reward_buttons[index].pressed.connect(_on_reward_button_pressed.bind(index))
		reward_buttons[index].gui_input.connect(_on_reward_detail_input.bind(index))
		reward_buttons[index].mouse_entered.connect(_on_reward_hover.bind(reward_buttons[index], true))
		reward_buttons[index].mouse_exited.connect(_on_reward_hover.bind(reward_buttons[index], false))

	_refresh_run_stats()
	_setup_initial_reward()
	if reward_mode not in ["normal_loot", "elite_artifact", "death_wager"]:
		BACKDROP_READOUTS.apply(self,"НАГРАДА")
	call_deferred("_animate_reward_screen_in")

func _apply_ui_kit() -> void:
	# The F6-approved Fate Spread material layout is now used by Reward.
	# Keep the scene's existing Buttons, child data labels and click signals:
	# only their presentation changes; reward handlers remain untouched.
	$Logo.visible = false
	$Visual.visible = false
	$HudPanel.visible = false
	$WizardBackdrop.modulate = Color.WHITE
	$BackdropShade.color = Color(0.030, 0.013, 0.014, 0.53)
	MISDEAL_UI_KIT.apply_v2_material_plate(header_panel, true)
	header_panel.position = Vector2(167.0, 16.0)
	header_panel.size = Vector2(946.0, 109.0)

	title_label.position = Vector2(211.0, 32.0)
	title_label.size = Vector2(858.0, 40.0)
	title_label.add_theme_font_size_override("font_size", 28)
	MISDEAL_UI_KIT.apply_screen_copy(title_label, MISDEAL_UI_KIT.PARCHMENT_WARM, true)

	summary_label.position = Vector2(211.0, 76.0)
	summary_label.size = Vector2(858.0, 32.0)
	summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	summary_label.add_theme_font_size_override("font_size", 15)
	MISDEAL_UI_KIT.apply_screen_copy(summary_label, MISDEAL_UI_KIT.TEXT, false)

	run_stats_label.position = Vector2(189.0, 128.0)
	run_stats_label.size = Vector2(902.0, 18.0)
	run_stats_label.add_theme_font_size_override("font_size", 11)
	MISDEAL_UI_KIT.apply_screen_copy(run_stats_label, MISDEAL_UI_KIT.AGED_BRONZE)

	rewards_root.position = Vector2(174.0, 150.0)
	rewards_root.size = Vector2(932.0, 456.0)
	rewards_root.add_theme_constant_override("separation", 26)

	# This plate uses the unchanged Hint label; dynamic reward-mode advice
	# remains available at the bottom, independent of the cards.
	var footer := Panel.new()
	footer.name = "DS2RewardFooter"
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer.position = Vector2(174.0, 620.0)
	footer.size = Vector2(932.0, 75.0)
	add_child(footer)
	MISDEAL_UI_KIT.apply_v2_material_plate(footer, false)
	move_child(footer, hint_label.get_index())

	hint_label.position = Vector2(198.0, 635.0)
	hint_label.size = Vector2(882.0, 45.0)
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint_label.add_theme_font_size_override("font_size", 14)
	MISDEAL_UI_KIT.apply_screen_copy(hint_label, MISDEAL_UI_KIT.PARCHMENT_WARM)
	hover_summary_label.visible = false

	# The approved table background includes old tiny words that peek through
	# the gaps directly beneath the Reward actions. Mask only this 22px strip;
	# do not cover the actual table painting or add a second card frame.
	var action_backing := ColorRect.new()
	action_backing.name = "RewardActionBacking"
	action_backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	action_backing.color = Color(0.045, 0.022, 0.026, 0.97)
	action_backing.position = Vector2(174.0, 601.0)
	action_backing.size = Vector2(932.0, 22.0)
	add_child(action_backing)
	move_child(action_backing, rewards_root.get_index())

	for index in range(reward_buttons.size()):
		_build_v2_card_chrome(index)


func _build_v2_card_chrome(index: int) -> void:
	var button := reward_buttons[index]
	if CARD_DS3_SKIN.apply_reward(button, upgrade_portraits[index], upgrade_role_labels[index], upgrade_title_labels[index], upgrade_quick_labels[index], upgrade_description_labels[index]):
		_style_reward_choose_bar(index)
		CARD_DS3_SKIN.UNIFIED.bind_physical_feedback(button)
		return
	button.custom_minimum_size = Vector2(292.0, 456.0)
	button.focus_mode = Control.FOCUS_ALL
	MISDEAL_UI_KIT.apply_v2_reward_card(button, false)
	# Parent Button remains the sole input target; sub-controls ignore mouse.
	var art_frame := Panel.new()
	art_frame.name = "DS2ArtFrame"
	art_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art_frame.position = Vector2(14.0, 42.0)
	art_frame.size = Vector2(264.0, 183.0)
	button.add_child(art_frame)
	button.move_child(art_frame, 0)
	MISDEAL_UI_KIT.apply_v2_material_plate(art_frame, false)

	var parchment := Panel.new()
	parchment.name = "DS2Parchment"
	parchment.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parchment.clip_contents = true
	parchment.position = Vector2(14.0, 234.0)
	parchment.size = Vector2(264.0, 161.0)
	button.add_child(parchment)
	button.move_child(parchment, 1)
	MISDEAL_UI_KIT.apply_v2_parchment_plate(parchment)

	var rule := ColorRect.new()
	rule.name = "DS2Rule"
	rule.color = Color(0.40, 0.23, 0.13, 0.74)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule.position = Vector2(38.0, 281.0)
	rule.size = Vector2(216.0, 1.0)
	button.add_child(rule)
	button.move_child(rule, 2)

	var portrait := upgrade_portraits[index]
	portrait.position = Vector2(20.0, 48.0)
	portrait.size = Vector2(252.0, 171.0)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var role := upgrade_role_labels[index]
	role.position = Vector2(20.0, 10.0)
	role.size = Vector2(252.0, 25.0)
	role.add_theme_font_size_override("font_size", 13)
	role.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	role.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	role.clip_text = true

	var heading := upgrade_title_labels[index]
	heading.position = Vector2(25.0, 243.0)
	heading.size = Vector2(242.0, 34.0)
	heading.add_theme_font_size_override("font_size", 16)
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.clip_text = true

	var effect := upgrade_quick_labels[index]
	effect.position = Vector2(26.0, 287.0)
	effect.size = Vector2(240.0, 34.0)
	effect.add_theme_font_size_override("font_size", 12)
	effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	effect.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	effect.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	effect.clip_text = true

	var description := upgrade_description_labels[index]
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.clip_text = true
	description.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.add_theme_font_size_override("font_size", 13)
	description.position = Vector2(29.0, 323.0)
	description.size = Vector2(234.0, 63.0)

	# A real CTA sits below the ornate face, within the original Button.
	_style_reward_choose_bar(index)


func _style_reward_choose_bar(index: int) -> void:
	# D379: the original ChooseBar was permanently hidden under DS3.
	# Reuse the existing full-card Button and pressed signal.
	var choice := upgrade_choose_bars[index]
	choice.position = Vector2(28.0, 405.0)
	choice.size = Vector2(236.0, 38.0)
	choice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var plate := StyleBoxTexture.new()
	plate.texture = CARD_DS3_SKIN.UNIFIED.button_texture("idle")
	choice.add_theme_stylebox_override("panel", plate)
	var caption := choice.get_node("ChooseText") as Label
	CARD_DS3_SKIN.UNIFIED.style_label(caption, Rect2(Vector2.ZERO, choice.size), 16, CARD_DS3_SKIN.UNIFIED.INK, true)
	choice.get_parent().move_child(choice, -1)


func _style_v2_reward_copy(index: int, effect_text: String = "", card_effect: String = "") -> void:
	var role := upgrade_role_labels[index]
	var heading := upgrade_title_labels[index]
	var effect := upgrade_quick_labels[index]
	var description := upgrade_description_labels[index]

	role.add_theme_color_override("font_color", MISDEAL_UI_KIT.PARCHMENT_WARM)
	# Keep the original mechanic text in the reader. Card-face shorthand
	# never creates three clipped lines across the pale painted strip.
	effect.text = (card_effect if not card_effect.is_empty() else effect_text.replace("  •  ", " · ")) if not effect_text.is_empty() else "ОПИСАНИЕ"
	effect.visible = true
	if not hint_label.text.contains("ПКМ / F"):
		hint_label.text += "\nПКМ / F — полное описание награды."
	effect.add_theme_font_size_override("font_size", 11 if effect.text.contains("\n") else 12)
	var length := description.text.length()
	var font_size := 12
	if length > 125:
		font_size = 10
	elif length > 85:
		font_size = 11
	description.add_theme_font_size_override("font_size", font_size)
	reward_buttons[index].accessibility_description = "%s\n\n%s\n%s" % [
		heading.text, effect_text, description.text
	]
	CARD_DS3_SKIN.style_reward_copy(reward_buttons[index], role, heading, effect, description)
	call_deferred("_fit_v2_reward_copy", index)


func _fit_v2_reward_copy(index: int) -> void:
	if index < 0 or index >= reward_buttons.size():
		return
	var effect := upgrade_quick_labels[index]
	var description := upgrade_description_labels[index]
	if not description.visible:
		return
	# Native Label wrapping is known only after the actual card width settles.
	# Both areas have fixed safe bounds inside the approved painted DS3 frame.
	for point_size in range(effect.get_theme_font_size("font_size"), 8, -1):
		effect.add_theme_font_size_override("font_size", point_size)
		if effect.get_line_count() <= 2 and effect.get_line_count() * effect.get_theme_font("font").get_height(point_size) <= effect.size.y:
			break
	for point_size in range(description.get_theme_font_size("font_size"), 9, -1):
		description.add_theme_font_size_override("font_size", point_size)
		if description.get_line_count() <= 4 and description.get_line_count() * (point_size + 3) <= description.size.y:
			break


func _setup_initial_reward() -> void:
	var save := preload("res://scripts/core/run_save_service.gd").instance()
	var preview := ""
	if save.loading:
		save.loading = false
		preview = save.resume_elite_preview
		save.resume_elite_preview = ""
		if save.resume_phase == "bonus_upgrade":
			_setup_bonus_upgrade_reward()
			return
	_refresh_run_stats()
	if RunState.is_major_upgrade_due_for_active_card():
		_setup_major_upgrade_reward()
	else:
		_setup_card_reward()
		if reward_mode == "elite_artifact" and not preview.is_empty():
			var index := option_ids.find(preview)
			if index >= 0:
				_elite_trophy.restore_preview(index)

func elite_preview_id() -> String:
	if not is_instance_valid(_elite_trophy):
		return ""
	var index := _elite_trophy.selected_index()
	return option_ids[index] if index >= 0 and index < option_ids.size() else ""

func _setup_major_upgrade_reward() -> void:
	reward_mode = "major_upgrade"
	_reset_buttons()

	var active_card := RunState.get_active_card()
	var tier_number := 1
	if active_card != null:
		tier_number = active_card.tier + 1

	title_label.text = "РАЗВИТИЕ ОТРЯДА"
	match RunState.get_party_size():
		1:
			summary_label.text = "Вы пока один. Выберите, какой версией себя станете дальше."
			hint_label.text = "Этап %d/3. Все доступные пути принадлежат вашему герою." % tier_number
		2:
			summary_label.text = "Двое пережили этот этап. Выберите, чью судьбу переписать сильнее."
			hint_label.text = "Этап %d/3. Награда предлагает только тех, кто уже в отряде." % tier_number
		_:
			summary_label.text = "Первая победа этого этапа меняет одного героя. Выберите направление билда."
			hint_label.text = "Этап %d/3. Можно снова усиливать того же героя и собирать специализацию." % tier_number

	progress_marks_label.visible = false
	var offers := RunState.get_major_upgrade_offer_ids()
	_setup_upgrade_buttons(offers)

func _setup_bonus_upgrade_reward() -> void:
	_remove_death_wager()
	reward_mode = "bonus_upgrade"
	_reset_buttons()
	progress_marks_label.visible = false
	title_label.text = "ЕЩЁ ОДНА СТАВКА"
	summary_label.text = "Вместо золота вы выторговали ещё одно изменение отряда."
	hint_label.text = "Это дополнительное улучшение не заменяет развитие этапа."

	var offers := RunState.get_bonus_upgrade_offer_ids()
	if offers.is_empty():
		_present_development()
		RunState.gold += 60
		await _finish_reward("Больше менять нечего. Волшебник бросает вам 60 золота.")
		return

	_setup_upgrade_buttons(offers)

func _setup_upgrade_buttons(offers: Array[String]) -> void:
	for index in range(reward_buttons.size()):
		var button := reward_buttons[index]
		if index >= offers.size():
			button.visible = false
			continue

		var upgrade_id := offers[index]
		var upgrade := RunState.get_hero_upgrade(upgrade_id)
		if upgrade == null:
			button.visible = false
			continue

		option_ids[index] = upgrade_id
		_set_upgrade_card(index, upgrade_id, upgrade)
		button.add_theme_color_override("font_color", _get_role_color(upgrade.target_role))
		button.add_theme_color_override("font_hover_color", _get_role_color(upgrade.target_role).lightened(0.16))
	if reward_mode in ["major_upgrade", "bonus_upgrade"]:
		_present_development()


func _present_development() -> void:
	_remove_development()
	var offers: Array[Dictionary] = []
	for index in option_ids.size():
		var id := option_ids[index]
		if id.is_empty():
			continue
		offers.append({
			"index": index,
			"title": upgrade_title_labels[index].text,
			"role": upgrade_role_labels[index].text,
			"art": upgrade_portraits[index].texture,
			"effect": _development_effect(id),
			"upgrade_id": id,
			"role_id": RunState.get_hero_upgrade(id).target_role,
			"projection": _development_stat_projection(id),
			"tooltip": reward_buttons[index].accessibility_description,
		})
	var stage := "ДОП.  " + RunState.get_extra_upgrade_progress_text()
	if reward_mode == "major_upgrade":
		var card := RunState.get_active_card()
		var tier := card.tier if card != null else 0
		stage = "ЭТАП %s / III" % ["I", "II", "III"][tier]
	rewards_root.hide()
	_development = GLASS_DEVELOPMENT.new() if reward_mode == "major_upgrade" else HERO_DEVELOPMENT.new()
	add_child(_development)
	_development.chosen.connect(_on_reward_button_pressed)
	_development.inspect_input.connect(_on_reward_detail_input)
	var hint := hint_label.text.replace("\nПКМ / F — полное описание награды.", " · ПКМ / F — подробности")
	_development.build(offers, title_label.text, stage, hint, true)
	_development.update_text(summary_label.text, run_stats_label.text)


func _remove_development() -> void:
	if is_instance_valid(_development):
		remove_child(_development)
		_development.queue_free()
		_development = null
		rewards_root.show()

func _setup_card_reward() -> void:
	_remove_development()
	progress_marks_label.visible = false
	hover_summary_label.visible = false
	var active_card := RunState.get_active_card()
	if active_card != null and active_card.card_id == "death_wager":
		_setup_death_wager_reward()
	elif active_card != null and active_card.card_id == "crypt_guard":
		_setup_elite_reward()
	else:
		_setup_normal_loot()

func _setup_normal_loot() -> void:
	reward_mode = "normal_loot"
	_reset_buttons()

	var multiplier := RunState.get_reward_multiplier()
	var amount := 25 * multiplier

	title_label.text = "ДОБЫЧА"
	summary_label.text = "Развитие приходит редко. Золото — чаще."
	hint_label.text = "Золото тратится на событиях и в лавках."
	if multiplier > 1:
		title_label.text = "ДВОЙНАЯ ДОБЫЧА"
		summary_label.text = "Волшебник удваивает добычу. Заберите её, чтобы погасить долг."

	option_ids[0] = "blood_coin"
	var loot_art_key := "gold_windfall" if multiplier > 1 else "blood_coin"
	_set_reward_card(
		0,
		loot_art_key,
		"ДОБЫЧА",
		"ЗАБРАТЬ ТРОФЕИ",
		"+%d золота\nБез вечных +HP и +урона. Только ресурс для следующих решений." % amount
	)
	iron_ward_button.visible = false
	tempered_steel_button.visible = false
	_present_normal_loot(amount)


func _present_normal_loot(amount: int) -> void:
	var layout: Dictionary = LOOT_LAYOUT.data
	var plate := LOOT_UI.picture(self, LOOT_PLATE, Rect2(0, 0, 1280, 720))
	plate.name = "LootPlate"
	move_child(plate, run_stats_label.get_index())
	for node_name in ["HeaderPanel", "DS2RewardFooter", "RewardActionBacking", "BackdropReadouts"]:
		var legacy := get_node_or_null(node_name) as CanvasItem
		if legacy != null:
			legacy.hide()

	hint_label.text = "Золото тратится на событиях и в лавках. · ПКМ / F — подробности"
	for entry in [[title_label, layout.title], [summary_label, layout.summary], [hint_label, layout.hint], [run_stats_label, layout.stats]]:
		var label: Label = entry[0]
		var region: Dictionary = entry[1]
		var bounds := LOOT_UI.rect(region.rect)
		label.position = bounds.position
		label.size = bounds.size
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_color_override("font_color", LOOT_BONE)
		label.add_theme_font_size_override("font_size", int(region.font_size))
	_fit_loot_summary()
	title_label.add_theme_font_override("font", LOOT_UI.CARD_SKIN.heading_font())

	var loot_amount_label := LOOT_UI.caption(self, LOOT_UI.rect(layout.amount.rect), "+%d золота" % amount,
		int(layout.amount.font_size), LOOT_BONE)
	loot_amount_label.name = "LootAmount"
	loot_amount_label.modulate.a = 0.0
	create_tween().tween_property(loot_amount_label, "modulate:a", 1.0, 0.25)
	LOOT_UI.caption(self, LOOT_UI.rect(layout.effect.rect), upgrade_description_labels[0].text,
		int(layout.effect.font_size), LOOT_BONE)

	var claim := LOOT_UI.rect(layout.claim.rect)
	rewards_root.position = claim.position
	for item in blood_coin_button.get_children():
		if item is CanvasItem:
			item.hide()
	blood_coin_button.custom_minimum_size = claim.size
	blood_coin_button.text = upgrade_title_labels[0].text
	blood_coin_button.add_theme_font_size_override("font_size", int(layout.claim.font_size))
	for color in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		blood_coin_button.add_theme_color_override(color, LOOT_BONE)
	blood_coin_button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = Color("a9815999")
	focus.set_border_width_all(1)
	focus.set_expand_margin_all(-12)
	blood_coin_button.add_theme_stylebox_override("focus", focus)
	var states := {"hover": LOOT_HOVER, "pressed": LOOT_PRESSED, "hover_pressed": LOOT_PRESSED, "disabled": LOOT_DISABLED}
	for state in states:
		var style := StyleBoxTexture.new()
		style.texture = states[state]
		blood_coin_button.add_theme_stylebox_override(state, style)
	rewards_root.set_deferred("size", claim.size)
	blood_coin_button.grab_focus()


func _fit_loot_summary() -> void:
	var font := summary_label.get_theme_font("font")
	var point := int(LOOT_LAYOUT.data.summary.font_size)
	while point > 15 and font.get_string_size(summary_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x > summary_label.size.x:
		point -= 1
	summary_label.add_theme_font_size_override("font_size", point)

func _setup_death_wager_reward() -> void:
	reward_mode = "death_wager"
	_reset_buttons()

	title_label.text = "ВЫИГРЫШ СТАВКИ"
	summary_label.text = "Вы пережили ставку. Теперь выбирайте, чем именно она окупится."
	hint_label.text = "Специальная награда не погашает ДОЛГ ВОЛШЕБНИКУ."
	if RunState.wizard_debt_active:
		summary_label.text += " Долг остаётся до следующей обычной добычи."

	option_ids[0] = "gold"
	var offers: Array[Dictionary] = [{
		"kicker": "ВЫИГРЫШ", "title": "ЗОЛОТОЙ КУШ",
		"description": "+60 золота\nСамый безопасный способ забрать выигрыш.",
	}]

	var artifacts := RunState.get_available_artifact_ids()
	if RunState.pending_wager_artifact_id.is_empty():
		artifacts.shuffle()
		if not artifacts.is_empty(): RunState.pending_wager_artifact_id = artifacts[0]
	elif artifacts.has(RunState.pending_wager_artifact_id):
		artifacts.erase(RunState.pending_wager_artifact_id)
		artifacts.push_front(RunState.pending_wager_artifact_id)
	if artifacts.is_empty():
		option_ids[1] = "fallback_gold"
		offers.append({
			"kicker": "СТАВКА", "title": "ПУСТОЙ ТАЙНИК",
			"description": "+50 золота\nВсе известные реликвии уже у вас.",
		})
	else:
		var artifact_id := artifacts[0]
		var artifact := RunState.get_artifact(artifact_id)
		option_ids[1] = "artifact:%s" % artifact_id
		offers.append({"kicker": "РЕЛИКВИЯ СТАВКИ", "title": artifact.title, "description": artifact.description})

	if RunState.can_claim_extra_hero_upgrade():
		option_ids[2] = "bonus_upgrade"
		offers.append({
			"kicker": "СТАВКА", "title": "УДВОИТЬ СТАВКУ",
			"description": "Получить ещё один выбор развития героя.\nДоп. развитие: %s" % RunState.get_extra_upgrade_progress_text(),
		})
	else:
		option_ids[2] = "extra_cap_gold"
		offers.append({
			"kicker": "ПРЕДЕЛ ДОСТИГНУТ", "title": "ЗАБРАТЬ ЗОЛОТО",
			"description": "Доп. развитие %s\n+45 золота вместо усиления" % RunState.get_extra_upgrade_progress_text(),
		})
	_present_death_wager(offers)


func _present_death_wager(offers: Array[Dictionary]) -> void:
	for child in get_children():
		if child is CanvasItem and child != $Background and child.visible:
			_wager_hidden_layers.append(child)
			child.hide()
	_death_wager = DEATH_WAGER_VIEW.new()
	add_child(_death_wager)
	_death_wager.chosen.connect(_on_reward_button_pressed)
	_death_wager.inspect_input.connect(_on_reward_detail_input)
	var art := _death_wager.build(option_ids, offers, title_label.text, summary_label.text, hint_label.text, true)
	for index in offers.size():
		var offer := offers[index]
		upgrade_title_labels[index].text = offer.title
		upgrade_role_labels[index].text = offer.kicker
		reward_buttons[index].accessibility_description = _death_wager._buttons[index].accessibility_description
		upgrade_portraits[index].texture = art[index]


func _remove_death_wager() -> void:
	if not is_instance_valid(_death_wager):
		return
	remove_child(_death_wager)
	_death_wager.queue_free()
	_death_wager = null
	for layer in _wager_hidden_layers:
		layer.show()
	_wager_hidden_layers.clear()


func _setup_elite_reward() -> void:
	reward_mode = "elite_artifact"
	_reset_buttons()

	title_label.text = "ТРОФЕЙ СТРАЖА"
	summary_label.text = "Склеп открыт. Волшебник нехотя позволяет забрать одну реликвию."
	hint_label.text = "Реликвии дополняют билд героя, но не заменяют его развитие."
	if RunState.wizard_debt_active:
		summary_label.text += " Долг остаётся до следующей обычной добычи."

	var available := RunState.get_available_artifact_ids()
	if available.is_empty():
		summary_label.text = "Все известные реликвии уже у вас. Волшебник позволяет забрать золото."
		if RunState.wizard_debt_active:
			summary_label.text += " Долг остаётся до следующей обычной добычи."
		option_ids[0] = "elite_gold"
		_set_reward_card(0, "empty_cache", "ТРОФЕЙ СТРАЖА", "ОПУСТЕВШИЙ ТАЙНИК", "+50 золота\nВсе известные артефакты уже у вас.")
		iron_ward_button.visible = false
		tempered_steel_button.visible = false
		_present_elite_trophy(upgrade_portraits[0].texture)
		return

	for index in range(reward_buttons.size()):
		var button := reward_buttons[index]
		if index >= available.size():
			button.visible = false
			continue

		var artifact_id: String = available[index]
		var artifact := RunState.get_artifact(artifact_id)
		if artifact == null:
			button.visible = false
			continue

		option_ids[index] = artifact_id
		_set_reward_card(index, artifact_id, "ЭЛИТНАЯ РЕЛИКВИЯ", artifact.title, artifact.description)
		upgrade_portraits[index].texture = ARTIFACT_ART_CATALOG.get_reliquary_texture(artifact_id)
	_present_elite_trophy()


func _present_elite_trophy(empty_cache_art: Texture2D = null) -> void:
	var ids: Array[String] = []
	for id in option_ids:
		if not id.is_empty():
			ids.append(id)
	for child in get_children():
		if child is CanvasItem and child != $Background:
			child.hide()
	_elite_trophy = ELITE_TROPHY.new()
	add_child(_elite_trophy)
	_elite_trophy.confirmed.connect(_on_reward_button_pressed)
	_elite_trophy.inspect_input.connect(_on_reward_detail_input)
	_elite_trophy.build(ids, title_label.text, summary_label.text, empty_cache_art, true)
	for index in ids.size():
		reward_buttons[index].accessibility_description = _elite_trophy._cards[index].accessibility_description

func _on_reward_button_pressed(index: int) -> void:
	if reward_input_locked or reward_completed: return
	if is_instance_valid(_details):
		return
	if index < 0 or index >= reward_buttons.size():
		return
	if not reward_buttons[index].visible or option_ids[index].is_empty():
		return

	reward_input_locked = true
	_disable_reward_buttons()
	if reward_mode == "elite_artifact":
		_elite_trophy.set_locked(true)
		await get_tree().create_timer(0.14).timeout
	elif is_instance_valid(_death_wager):
		_death_wager.set_locked(true, index)
		await get_tree().create_timer(0.14).timeout
	elif is_instance_valid(_development):
		_development.set_locked(true, index)
		await get_tree().create_timer(0.14).timeout
	elif reward_mode != "normal_loot":
		await _animate_reward_commit(index)
	var option_id := option_ids[index]

	match reward_mode:
		"major_upgrade":
			if not RunState.claim_major_upgrade(option_id):
				_enable_reward_buttons()
				return

			SoundDirector.play_feedback("paper", 0.88)
			var upgrade := RunState.get_hero_upgrade(option_id)
			_reward_effect = upgrade.title + " · " + upgrade.description
			summary_label.text = "Выбрано: %s." % upgrade.title
			_refresh_run_stats()
			_development.update_text(summary_label.text, run_stats_label.text)
			await get_tree().create_timer(0.22).timeout
			var card := RunState.get_active_card()
			if card != null and card.resolution_type == "combat" and card.card_id not in ["death_wager", "crypt_guard"]:
				var gold_before := RunState.gold
				RunState.apply_reward("blood_coin")
				await _finish_reward("%s   ·   +%d золота" % [upgrade.title, RunState.gold - gold_before])
			else:
				_setup_card_reward()

		"bonus_upgrade":
			if not RunState.claim_bonus_upgrade(option_id):
				_enable_reward_buttons()
				return

			var upgrade := RunState.get_hero_upgrade(option_id)
			_reward_effect = upgrade.title + " · " + upgrade.description
			await _finish_reward("Ставка изменила героя: %s." % upgrade.title)

		"normal_loot":
			var gold_before := RunState.gold
			RunState.apply_reward("blood_coin")
			await _finish_reward("Трофеи забраны · Золото %d → %d." % [gold_before, RunState.gold])

		"death_wager":
			await _resolve_death_wager_option(option_id)

		"elite_artifact":
			await _resolve_elite_option(option_id)

func _resolve_death_wager_option(option_id: String) -> void:
	match option_id:
		"gold":
			RunState.gold += 60
			RunState.record_wizard_memory("greed", "death_wager")
			await _finish_reward("Ставка оплачена золотом. Волшебник явно жалеет, что предложил её.")
		"fallback_gold":
			RunState.gold += 50
			await _finish_reward("Реликвий не осталось. Вы забираете ещё 50 золота.")
		"bonus_upgrade":
			await get_tree().create_timer(0.18).timeout
			_setup_bonus_upgrade_reward()
		"extra_cap_gold":
			RunState.gold += 45
			await _finish_reward("Новых поблажек не будет. Волшебник бросает 45 золота вместо ещё одного изменения.")
		_:
			if not option_id.begins_with("artifact:"):
				_enable_reward_buttons()
				return

			var artifact_id := option_id.substr("artifact:".length())
			var before := RELIC_FEEDBACK.capture(RunState)
			if not RunState.add_artifact(artifact_id):
				_enable_reward_buttons()
				return

			var artifact := RunState.get_artifact(artifact_id)
			_reward_effect = artifact.title + " · " + artifact.description
			await _finish_reward("Ставка оплачена реликвией: %s." % artifact.title, true,
				RELIC_FEEDBACK.acquired(RunState, artifact_id, before))

func _resolve_elite_option(option_id: String) -> void:
	if option_id == "elite_gold":
		RunState.gold += 50
		await _finish_reward("Реликвий больше нет. Зато в тайнике нашлось 50 золота.")
		return

	var before := RELIC_FEEDBACK.capture(RunState)
	if not RunState.add_artifact(option_id):
		_enable_reward_buttons()
		return

	var artifact := RunState.get_artifact(option_id)
	_reward_effect = artifact.title + " · " + artifact.description
	await _finish_reward("Трофей ваш: %s." % artifact.title, true,
		RELIC_FEEDBACK.acquired(RunState, option_id, before))

func _set_progress_marks(tier_number: int) -> void:
	var marks: Array[String] = []
	for index in range(3):
		marks.append("◆" if index < tier_number else "◇")
	progress_marks_label.text = "   ".join(marks)
	progress_marks_label.visible = true

func _set_upgrade_card(index: int, upgrade_id: String, upgrade: HeroUpgradeData) -> void:
	var button := reward_buttons[index]
	button.text = ""
	_set_upgrade_nodes_visible(index, true)
	var approved_art: Texture2D = CARD_ART_CATALOG.get_upgrade_texture(upgrade_id)
	if approved_art == null:
		approved_art = APPROVED_CHOICE_ART.get_upgrade_texture(upgrade_id)
	if approved_art == null:
		approved_art = ROLE_FALLBACK_ART.get(upgrade.target_role) as Texture2D
	upgrade_portraits[index].texture = approved_art
	upgrade_portraits[index].texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# D332: live DS3's recessed painted scene must NEVER return to COVERED
	# when the selected loot/upgrade swaps its texture at runtime.
	upgrade_portraits[index].stretch_mode = (
		TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if reward_buttons[index].has_node("DS3CardFrame")
		else TextureRect.STRETCH_KEEP_ASPECT_COVERED
	)
	upgrade_portraits[index].visible = approved_art != null
	_apply_upgrade_text_layout(index, approved_art != null)
	upgrade_role_labels[index].text = _get_role_label(upgrade.target_role)
	upgrade_role_labels[index].add_theme_color_override("font_color", _get_role_color(upgrade.target_role))
	upgrade_title_labels[index].text = upgrade.title
	upgrade_title_labels[index].add_theme_color_override("font_color", _get_role_color(upgrade.target_role).lightened(0.12))
	upgrade_description_labels[index].text = upgrade.description
	_style_v2_reward_copy(index, _get_upgrade_quick_effect(upgrade_id), UPGRADE_EFFECT_CARD_COPY.get(upgrade_id, ""))
	var projection := _development_stat_projection(upgrade_id)
	if not projection.is_empty():
		# The reader uses the same combat formula as the actual claim.
		button.accessibility_description = "%s\n\n%s\n%s" % [projection, _get_upgrade_quick_effect(upgrade_id), upgrade.description]

func _set_reward_card(index: int, art_key: String, kicker: String, title: String, description: String) -> void:
	var button := reward_buttons[index]
	button.text = ""
	_set_upgrade_nodes_visible(index, true)

	var texture := ARTIFACT_ART_CATALOG.get_texture(art_key)
	if texture == null:
		texture = CARD_ART_CATALOG.get_reward_texture(art_key)
	if texture == null and RunState.ARTIFACT_PATHS.has(art_key):
		texture = CARD_ART_CATALOG.get_reward_texture("elite_relic")
	upgrade_portraits[index].texture = texture
	upgrade_portraits[index].texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# D332: live DS3's recessed painted scene must NEVER return to COVERED
	# when the selected loot/upgrade swaps its texture at runtime.
	upgrade_portraits[index].stretch_mode = (
		TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if reward_buttons[index].has_node("DS3CardFrame")
		else TextureRect.STRETCH_KEEP_ASPECT_COVERED
	)
	upgrade_portraits[index].visible = texture != null

	var accent := Color(0.96, 0.72, 0.42, 1.0)
	upgrade_role_labels[index].text = kicker
	upgrade_role_labels[index].add_theme_color_override("font_color", accent.darkened(0.08))
	upgrade_title_labels[index].text = title
	upgrade_title_labels[index].add_theme_color_override("font_color", accent)
	var detail := description
	var effect := ""
	var separator := description.find("\n")
	if separator >= 0:
		effect = description.substr(0, separator).strip_edges()
		detail = description.substr(separator + 1).strip_edges()
	upgrade_description_labels[index].text = detail
	_style_v2_reward_copy(index, effect)

func _set_upgrade_nodes_visible(index: int, visible: bool) -> void:
	upgrade_portraits[index].visible = visible
	upgrade_role_labels[index].visible = visible
	upgrade_title_labels[index].visible = visible
	upgrade_description_labels[index].visible = visible
	upgrade_quick_labels[index].visible = false
	upgrade_choose_bars[index].visible = visible

# Show the actual resulting health ceiling, including multipliers and existing scars.
# No mutation of the build or change to authored upgrade effects.
func _development_stat_projection(upgrade_id: String) -> String:
	var upgrade := RunState.get_hero_upgrade(upgrade_id)
	if upgrade == null or RunState.has_hero_upgrade(upgrade_id) or not RunState.is_role_in_party(upgrade.target_role):
		return ""
	var before := RunState.get_effective_hero_stats(upgrade.target_role)
	var after := RunState.get_effective_hero_stats(upgrade.target_role, 0.0, null, upgrade)
	var lines := PackedStringArray()
	var stats := {"hp": "Макс. HP", "damage": "Урон", "attack_rate": "Атак/с",
		"attack_range": "Дальность", "minimum_range": "Мин. дистанция",
		"move_speed": "Скорость", "splash_radius": "Радиус", "splash_damage": "Доля сплэша"}
	for key in stats:
		if not is_equal_approx(float(before[key]), float(after[key])):
			var point := 1 if key == "hp" else 2
			lines.append("%s: %s → %s" % [stats[key], String.num(float(before[key]), point), String.num(float(after[key]), point)])
	return "\n".join(lines)

func _development_hp_projection(upgrade_id: String) -> String:
	var upgrade := RunState.get_hero_upgrade(upgrade_id)
	if upgrade == null or is_zero_approx(upgrade.hp_bonus) or RunState.has_hero_upgrade(upgrade_id):
		return ""
	var projection: Dictionary = RunState.preview_max_hp_changes(0.0, upgrade_id).get(upgrade.target_role, {})
	if projection.is_empty():
		return ""
	return "Макс. HP: %s → %s" % [String.num(float(projection.before), 1), String.num(float(projection.after), 1)]

func _development_effect(upgrade_id: String) -> String:
	var effect := _get_upgrade_quick_effect(upgrade_id)
	var projection := _development_hp_projection(upgrade_id)
	if projection.is_empty():
		return effect
	var upgrade := RunState.get_hero_upgrade(upgrade_id)
	var lines := effect.split("  •  ", false)
	for i in lines.size():
		if lines[i].ends_with(" HP"):
			var before := RunState.get_hero_max_hp(upgrade.target_role)
			var after := float(RunState.preview_max_hp_changes(0.0, upgrade_id)[upgrade.target_role].after)
			var sign_text := "−" if after < before else "+" if after > before else ""
			lines[i] = sign_text + projection
			return "  •  ".join(lines)
	return effect

func _get_upgrade_quick_effect(upgrade_id: String) -> String:
	match upgrade_id:
		"knight_iron_oath":
			return "+65 HP  •  +15% ИНТЕРВАЛ АТАК"
		"knight_executioner":
			return "+45% УРОН  •  −30 HP"
		"knight_cleaver":
			return "45% УРОНА ПО ОБЛАСТИ  •  +12% ИНТЕРВАЛ АТАК"
		"ranger_longshot":
			return "+30% УРОН  •  +ДАЛЬНОСТЬ  •  +18% ИНТЕРВАЛ АТАК"
		"ranger_arrowstorm":
			return "−38% ИНТЕРВАЛ АТАК  •  −22% УРОН СТРЕЛЫ"
		"ranger_beast_trail":
			return "+35% ДВИЖЕНИЕ  •  −10% ИНТЕРВАЛ АТАК  •  −15 HP"
		"mage_glass_heart":
			return "+65% УРОН  •  −35 HP"
		"mage_overload":
			return "−35% ИНТЕРВАЛ АТАК  •  −12% УРОН  •  −15% ДВИЖЕНИЕ"
		"mage_wildfire":
			return "+75 К РАДИУСУ  •  ВЗРЫВ БЬЁТ СИЛЬНЕЕ  •  −10% ОСНОВНОЙ УРОН"
		_:
			return "ПЕРЕПИСЫВАЕТ БИЛД ГЕРОЯ"

func _apply_upgrade_text_layout(index: int, has_approved_art: bool) -> void:
	# Keep identical card geometry for normal loot, upgrades and wagers.
	upgrade_role_labels[index].position.y = 10.0
	upgrade_title_labels[index].position.y = 243.0
	upgrade_description_labels[index].position.y = 323.0

func _get_role_label(role: String) -> String:
	match role:
		"knight":
			return "РЫЦАРЬ"
		"ranger":
			return "СЛЕДОПЫТ"
		"mage":
			return "МАГ"
		_:
			return "ГЕРОЙ"

func _get_role_color(role: String) -> Color:
	match role:
		"knight":
			return Color(0.72, 0.84, 0.98, 1.0)
		"ranger":
			return Color(0.66, 0.90, 0.58, 1.0)
		"mage":
			return Color(0.86, 0.66, 1.0, 1.0)
		_:
			return Color(0.94, 0.82, 0.62, 1.0)

func _refresh_run_stats() -> void:
	run_stats_label.text = "%s   |   ЗОЛОТО %d   |   ОТРЯД %d/3   |   РАЗВИТИЕ %d   |   РЕЛИКВИИ %d" % [
		RunState.get_progress_text(),
		RunState.gold,
		RunState.get_party_size(),
		RunState.hero_upgrade_ids.size(),
		RunState.artifact_ids.size()
	]

func _animate_reward_screen_in() -> void:
	if reward_mode in ["normal_loot", "elite_artifact", "death_wager"] or is_instance_valid(_development):
		return
	header_panel.pivot_offset = header_panel.size * 0.5
	header_panel.scale = Vector2(0.985, 0.985)
	header_panel.modulate.a = 0.0

	var header_tween := header_panel.create_tween()
	header_tween.set_parallel(true)
	header_tween.tween_property(header_panel, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	header_tween.tween_property(header_panel, "modulate:a", 1.0, 0.16)

	var visible_index := 0
	for button in reward_buttons:
		if not button.visible:
			continue
		button.pivot_offset = button.size * 0.5
		button.scale = Vector2(0.975, 0.975)
		button.modulate.a = 0.0

		var card_tween := UI_MOTION.replace_tween(button, &"d417_reward_hover")
		card_tween.set_parallel(true)
		var delay := 0.06 + float(visible_index) * 0.06
		card_tween.tween_property(button, "scale", Vector2.ONE, 0.20).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		card_tween.tween_property(button, "modulate:a", 1.0, 0.16).set_delay(delay)
		visible_index += 1


func _animate_reward_commit(selected_index: int) -> void:
	if selected_index < 0 or selected_index >= reward_buttons.size():
		return

	var selected := reward_buttons[selected_index]
	if not selected.visible:
		return

	for index in range(reward_buttons.size()):
		var button := reward_buttons[index]
		if not button.visible:
			continue
		CARD_DS3_SKIN.UNIFIED.reset_card_lift(button)
		button.pivot_offset = button.size * 0.5
		UI_MOTION.stop(button, &"d417_reward_hover")
		var tween := button.create_tween()
		tween.set_parallel(true)
		if index == selected_index:
			button.z_index = 20
			tween.tween_property(button, "scale", Vector2(1.045, 1.045), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tween.tween_property(button, "modulate", Color(1.10, 1.00, 0.88, 1.0), 0.13)
			var portrait := upgrade_portraits[index]
			if portrait != null and portrait.visible:
				var portrait_tween := portrait.create_tween()
				portrait_tween.tween_property(portrait, "modulate", Color(1.16, 1.06, 0.90, 1.0), 0.08)
				portrait_tween.tween_property(portrait, "modulate", Color.WHITE, 0.16)
		else:
			button.z_index = 0
			tween.tween_property(button, "scale", Vector2(0.985, 0.985), 0.14)
			tween.tween_property(button, "modulate", Color(0.42, 0.40, 0.44, 0.58), 0.14)

	var choose_bar := upgrade_choose_bars[selected_index]
	if choose_bar != null and choose_bar.visible:
		choose_bar.pivot_offset = choose_bar.size * 0.5
		var bar_tween := choose_bar.create_tween()
		bar_tween.tween_property(choose_bar, "scale", Vector2(1.04, 0.94), 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		bar_tween.tween_property(choose_bar, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	await get_tree().create_timer(0.18).timeout


func _on_reward_hover(button: Button, hovered: bool) -> void:
	if reward_mode == "normal_loot" or button.disabled or not button.visible or button.has_node("PhysicalCardLift"):
		return

	button.pivot_offset = button.size * 0.5
	button.modulate.a = 1.0
	var tween := UI_MOTION.replace_tween(button, &"d417_reward_hover")
	tween.tween_property(button, "scale", Vector2(1.018, 1.018) if hovered else Vector2.ONE, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	hover_summary_label.visible = false

func _reset_buttons() -> void:
	reward_input_locked = false
	option_ids = ["", "", ""]
	hover_summary_label.visible = false
	for index in range(reward_buttons.size()):
		var button := reward_buttons[index]
		CARD_DS3_SKIN.UNIFIED.reset_card_lift(button)
		UI_MOTION.stop(button, &"d417_reward_hover")
		button.visible = true
		button.disabled = false
		button.scale = Vector2.ONE
		button.modulate = Color.WHITE
		button.z_index = 0
		button.remove_meta("quick_effect")
		button.remove_theme_color_override("font_color")
		button.remove_theme_color_override("font_hover_color")
		button.tooltip_text = ""
		button.accessibility_description = ""
		MISDEAL_UI_KIT.apply_v2_reward_card(button, false)
		_set_upgrade_nodes_visible(index, false)

func _enable_reward_buttons() -> void:
	reward_input_locked = false
	if is_instance_valid(_death_wager):
		_death_wager.set_locked(false)
	if is_instance_valid(_development):
		_development.set_locked(false)
	if is_instance_valid(_elite_trophy):
		_elite_trophy.set_locked(false)
	for button in reward_buttons:
		if button.visible:
			button.disabled = false

func _disable_reward_buttons() -> void:
	for button in reward_buttons:
		CARD_DS3_SKIN.UNIFIED.reset_card_lift(button)
		button.disabled = true

func _finish_reward(message: String, relic: bool = false, receipt: Dictionary = {}) -> void:
	if reward_completed: return
	reward_completed = true
	SoundDirector.play_feedback("metal" if relic else "coins", 1.18)
	var resolved_id: String = RunState.active_card_id
	var resolved_card: RunCardData = RunState.get_active_card()
	var battle_reward := RunState.last_battle_won and resolved_card != null and resolved_card.resolution_type == "combat"
	_refresh_run_stats()
	RunState.complete_active_card()
	var saved: bool = RUN_SAVE.instance().write_slot(RunState)
	summary_label.text = message
	if relic and not receipt.is_empty():
		RunState.set_meta("build_feedback", "%s · %s" % [receipt.title, receipt.short])
		summary_label.tooltip_text = RELIC_FEEDBACK.tooltip(receipt)
	elif not _reward_effect.is_empty():
		var after := BUILD_FEEDBACK.capture(RunState)
		var delta := BUILD_FEEDBACK.changes(_entry_build, after, 1)
		var feedback := _reward_effect if delta.is_empty() else "%s · %s" % [_reward_effect.get_slice(" · ", 0), delta]
		RunState.set_meta("build_feedback", feedback)
		summary_label.tooltip_text = _reward_effect + "\n" + BUILD_FEEDBACK.changes(_entry_build, after)
		if reward_mode != "normal_loot":
			summary_label.text = feedback
	if reward_mode == "normal_loot":
		_fit_loot_summary()
	elif reward_mode == "elite_artifact":
		_elite_trophy.show_message(message)
	elif is_instance_valid(_death_wager):
		_death_wager.show_message(message)
	elif is_instance_valid(_development):
		_development.update_text(message, run_stats_label.text)
	if not saved:
		# The reward and card completion have already happened. Never call
		# _finish_reward or the choice handler again to recover a failed save.
		var dialog := SYSTEM_DIALOG.new()
		dialog.name = "SaveRetryDialog"
		add_child(dialog)
		dialog.present_save_retry(func() -> bool: return RUN_SAVE.instance().write_slot(RunState))
		await dialog.save_retried
		saved = true
	if relic and not receipt.is_empty():
		_relic_receipt = RELIC_RECEIPT.new()
		add_child(_relic_receipt)
		_relic_receipt.build(receipt, RunState.artifact_ids.size(), saved)
		await _relic_receipt.continued
	else:
		await get_tree().create_timer(0.42 if reward_mode == "normal_loot" else 0.22).timeout

	if RunState.is_run_complete():
		SCENE_ROUTER.change_to(self, "res://scenes/run_end/run_end.tscn")
	else:
		if battle_reward:
			SCENE_ROUTER.change_to(self, RUN_SAVE.TABLE)
		else:
			SCENE_ROUTER.after_resolution(self, preload("res://scripts/travel/travel_catalog.gd").context_for(resolved_id, "victory", RunState.party_roles, "", false))

# Read-only access to full original copy. Choice callbacks remain separate.
func _on_reward_detail_input(event: InputEvent, index: int) -> void:
	var inspect: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT
	inspect = inspect or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F)
	if not inspect or index < 0 or index >= reward_buttons.size() or reward_buttons[index].disabled or not reward_buttons[index].visible:
		return
	accept_event()
	if is_instance_valid(_details):
		return
	for button in reward_buttons:
		CARD_DS3_SKIN.UNIFIED.reset_card_lift(button)
	_details = DETAIL_SCENE.instantiate() as Control
	_details.z_index = 300
	add_child(_details)
	_details.call("present", upgrade_title_labels[index].text, upgrade_role_labels[index].text, reward_buttons[index].accessibility_description, upgrade_portraits[index].texture)
	_details.closed.connect(_on_reward_details_closed)

func _on_reward_details_closed() -> void:
	_details = null
