extends SceneTree
# Actual production controls, controlled RunState, native framebuffer evidence.
const OFFER_CHECK := preload("res://scripts/dev/d274_table_offer_smoke.gd")
const ROOT := "res://scenes/"
const COMPLETED: Array[String] = ["moon_seal", "whispering_well", "bone_patrol", "bone_tax", "ash_rest", "grave_crossfire", "gravedigger_shop", "crypt_guard", "lost_purse", "echo_crypt", "black_altar", "curse_forge"]
const UPGRADES: Array[String] = ["knight_iron_oath", "knight_executioner", "knight_cleaver", "ranger_arrowstorm", "ranger_longshot", "ranger_beast_trail", "mage_glass_heart", "mage_overload", "mage_wildfire"]
var destination := ""
var revision := ""
var manifest: Array[Dictionary] = []
var cards20_failures: Array[String] = []
var scene: Control
var state: Node

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2 or args.size() > 3 or not args[0].is_absolute_path():
		quit(1)
		return
	destination = args[0]
	revision = args[1]
	DirAccess.make_dir_recursive_absolute(destination)
	var viewport_size := Vector2i(960, 540) if revision.ends_with("-960") else Vector2i(1280, 720)
	root.size = viewport_size
	state = root.get_node("RunState")
	if args.size() == 3 and args[2] in ["motion60", "right61", "road61", "road_left61"]:
		await _record_motion(args[2])
		return
	var planned := 0
	var kinds := ["main", "intro_open", "intro_end", "class_idle", "class_knight", "class_ranger", "class_mage", "table_two", "table_hover", "table_one", "table_held", "camp_rest_iv", "camp_rest_xii", "dossier_knight", "dossier_ranger", "dossier_mage", "dossier_lost", "fate_0", "fate_4", "fate_8", "fate_12", "fate_final", "reward_major_upgrade", "reward_bonus_upgrade", "reward_normal_loot", "reward_death_wager", "reward_elite_artifact", "reward_details", "upgrade_knight", "upgrade_ranger", "upgrade_mage", "event_moon_seal", "event_resolved", "event_blood_ledger", "event_chained_prisoner", "event_bone_tax", "event_unsent_letters", "event_last_signal", "event_banner_seamstress", "event_curse_forge", "shop_poor", "shop_rich", "shop_bought", "well_poor", "well_rich", "well_selected", "well_alternative", "end_victory", "end_defeat", "end_full", "battle_solo", "battle_duo", "battle_trio", "battle_orders4", "battle_orders5", "battle_wave"]
	# Extra physical states are opt-in to keep the full matrix contract at 61.
	if args.size() == 3:
		kinds.append_array(["table_hover_tilt", "table_press", "table_return", "class_knight_lift",
			"event_blood_ledger_lift", "event_blood_ledger_poor", "event_lost_purse", "event_black_altar", "event_lost_purse_lift", "reward_major_upgrade_lift", "reward_elite_artifact_lift",
			"reward_death_wager_lift", "camp_rest_iv_lift", "camp_rest_iv_training_lift", "fate_4_lift", "fate_4_slot_lift", "reader_lift", "act2_offer_lift", "act2_offer_scope", "act2_long_titles", "act2_boss_printed", "act2_event_lift", "archive_reliquary_full", "archive_reliquary_page2", "archive_reliquary_locked", "camp_merchant_relics", "cards11_armory", "cards11_ledger", "cards11_wager", "cards11_boss", "table_r3_deal", "cards11_types_shop", "cards11_types_rest", "cards11_types_artifact", "cards11_types_special", "cards11_types_elite", "battle_readouts"])
	for kind in kinds:
		if args.size() == 3 and kind not in args[2].split(","):
			continue
		planned += 1 + (3 if kind == "battle_readouts" else 4 if kind == "battle_trio" else (1 if kind == "end_full" or kind.begins_with("cards11_") or kind in ["table_r3_deal", "act2_offer_scope", "act2_long_titles", "act2_boss_printed"] else 0))
		await _fixture(kind)
	if manifest.size() != planned:
		push_error("Visual matrix incomplete: " + str(manifest.size()))
		quit(1)
		return
	await _sheets()
	var output := FileAccess.open(destination.path_join("manifest.json"), FileAccess.WRITE)
	output.store_string(JSON.stringify({"revision":revision, "viewport":[viewport_size.x,viewport_size.y], "frames":manifest}, "  "))
	output.close()
	if not cards20_failures.is_empty():
		push_error("CARDS20_FAIL: " + str(cards20_failures.size()) + " layout failures; full frame manifest retained")
		quit(1)
		return
	print("VISUAL_MATRIX_PASS: ", manifest.size(), " real frames at ", revision)
	quit()

func _fixture(kind: String) -> void:
	var capture_name := kind
	var preview_lift := kind.ends_with("_lift")
	if preview_lift:
		kind = kind.trim_suffix("_lift").trim_suffix("_training").trim_suffix("_slot")
	seed(418)
	state.call("reset_run")
	state.call("choose_protagonist", "knight")
	if kind.begins_with("reward_") or kind.begins_with("upgrade_") or kind.begins_with("dossier_") or kind == "end_full" or kind in ["battle_trio", "battle_readouts"] or kind.begins_with("battle_orders") or kind == "battle_wave":
		state.call("recruit_companion", "ranger", "native visual QA")
		if kind != "dossier_lost": state.call("recruit_companion", "mage", "native visual QA")
	if kind == "battle_duo":
		state.call("recruit_companion", "ranger", "native visual QA")
	var path := "table/table.tscn"
	if kind in ["archive_reliquary_full", "archive_reliquary_page2", "archive_reliquary_locked"]:
		path = "archive/wizard_archive.tscn"
		var archive = load("res://scripts/core/wizard_archive.gd")
		var profile = archive.new()
		if kind == "archive_reliquary_locked":
			profile.relics["dead_mans_shield"] = true
		else:
			for id: String in state.ARTIFACT_PATHS:
				profile.relics[id] = true
		archive.shared = profile
	elif kind == "camp_merchant_relics":
		state.call("recruit_companion", "ranger", "native visual QA")
		state.call("recruit_companion", "mage", "native visual QA")
		state.set("cards_resolved", 8)
		state.set("resolved_card_ids", COMPLETED.slice(0, 8))
		state.set("gold", 100)
		var stops := preload("res://scripts/core/run_camp_stops.gd")
		var stock: Dictionary = stops.open(state, 8)
		stock.stock = ["relic/usurer_key", "relic/ash_chalice", "relic/oath_banner", "upgrade/ranger", "heal"]
		state.set("camp_stop", stock)
	elif kind == "reader": path = "table/card_lore_inspect.tscn"
	elif kind.begins_with("act2_"): path = "dev/act2_southern_road_deck.tscn"
	elif kind == "main": path = "main/main.tscn"
	elif kind.begins_with("intro_"): path = "intro/intro.tscn"
	elif kind.begins_with("class_"): path = "class_select/class_select.tscn"
	elif kind.begins_with("dossier_"):
		path = "table/squad_status.tscn"
		state.call("add_hero_upgrade", "knight_executioner")
		state.call("add_artifact", "dead_mans_shield")
		if kind == "dossier_lost": state.call("lose_companion", "mage", "native visual QA")
	elif kind.begins_with("camp_rest_"):
		var slot := 4 if kind == "camp_rest_iv" else 12
		if slot == 12:
			state.call("recruit_companion", "mage", "native visual QA")
			state.call("change_hero_hp", "knight", -state.call("get_hero_current_hp", "knight") + 1.0)
		else:
			state.call("change_hero_hp", "knight", -70.0)
		state.set("cards_resolved", slot)
		state.set("resolved_card_ids", COMPLETED.slice(0, slot))
		var stops := preload("res://scripts/core/run_camp_stops.gd")
		state.set("camp_stop", stops.open(state, slot))
	elif kind.begins_with("fate_"):
		path = "table/fate_spread_overlay.tscn"
		var count := 12 if kind == "fate_final" else int(kind.trim_prefix("fate_"))
		var history: Array[String] = COMPLETED.slice(0,count)
		var rejects: Array[String] = []
		if count > 0: rejects.assign(["graveyard_ambush", "gallows_volley", "last_camp", "rattling_bridge"])
		state.set("cards_resolved", count)
		state.set("resolved_card_ids", history)
		state.set("rejected_card_ids", rejects)
		if count == 4:
			state.set("held_card_id", "grave_bell")
			state.set("held_card_return_at", 6)
		if kind == "fate_final": state.set("boss_defeated", true)
	elif kind.begins_with("reward_") or kind.begins_with("upgrade_"):
		path = "reward/reward.tscn"
		state.set("active_card_id", "death_wager" if kind == "reward_death_wager" else ("crypt_guard" if kind == "reward_elite_artifact" else "bone_patrol"))
		if kind not in ["reward_major_upgrade", "reward_details"] and not kind.begins_with("upgrade_"):
			var claimed: Array[int] = [0,1,2]
			state.set("claimed_upgrade_tiers", claimed)
	elif kind.begins_with("event_") or kind.begins_with("shop_"):
		path = "event/act_choice.tscn"
		state.set("active_card_id", "gravedigger_shop" if kind.begins_with("shop_") else ("moon_seal" if kind == "event_resolved" else ("blood_ledger" if kind == "event_blood_ledger_poor" else kind.trim_prefix("event_"))))
		state.set("gold", 0 if kind in ["shop_poor", "event_blood_ledger_poor"] else 100)
		if kind == "event_bone_tax":
			state.call("choose_protagonist", "mage")
			state.call("recruit_companion", "knight", "native visual QA")
			state.call("add_rescue_scar", "knight")
			state.call("record_castle_fact", state.CASTLE_FACT_RATIONS, "false_weights")
		elif kind == "event_unsent_letters":
			state.set("defiance_order_ready", true)
		elif kind == "event_last_signal":
			state.call("activate_wizard_debt")
	elif kind.begins_with("well_"):
		path = "event/whispering_well.tscn"
		state.set("active_card_id", "whispering_well")
		state.set("gold", 0 if kind == "well_poor" else 100)
		if kind == "well_alternative":
			state.call("recruit_companion", "mage", "native visual QA")
	elif kind.begins_with("end_"):
		path = "run_end/run_end.tscn"
		state.set("run_failed", kind == "end_defeat")
		state.set("cards_resolved", 12)
		state.set("run_end_reason", "Отряд пал в бою.")
		if kind == "end_full":
			for upgrade in UPGRADES: state.call("add_hero_upgrade", upgrade)
			for artifact in ["dead_mans_shield", "cracked_focus", "broken_crown", "blind_quiver"]: state.call("add_artifact", artifact)
	elif kind.begins_with("battle_"):
		path = "battle/battle.tscn"
		var encounter := "firing_square" if kind == "battle_wave" else ("grave_bell" if kind == "battle_duo" else "bone_patrol")
		state.set("active_card_id", encounter)
		state.call("select_encounter", "res://resources/encounters/%s.tres" % encounter)
		state.set("sacrifice_order_ready", kind == "battle_orders4" or kind == "battle_orders5")
		state.set("defiance_order_ready", kind == "battle_orders5")
	var card_review_ids := {"cards11_armory": "cursed_armory", "cards11_ledger": "blood_ledger", "cards11_wager": "death_wager", "cards11_boss": "bone_warden", "cards11_types_shop": "gravedigger_shop", "cards11_types_rest": "ash_rest", "cards11_types_artifact": "curse_forge", "cards11_types_special": "wizard_tithe", "cards11_types_elite": "crypt_guard"}
	if card_review_ids.has(kind):
		# Isolated presentation fixture, not a natural deal or progression test.
		var review_offers: Array[String] = [String(card_review_ids[kind]), "lost_purse"]
		if kind == "cards11_boss":
			state.set("cards_resolved", 12)
			state.set("resolved_card_ids", COMPLETED.duplicate())
			# The controlled boss case starts after the automatic XII recap.
			state.set("fate_spread_last_milestone_shown", 12)
			review_offers.assign(["bone_warden"])
		state.set("current_offer_ids", review_offers)
	if kind.begins_with("table_"):
		var offers: Array[String] = ["lost_purse", "whispering_well"]
		state.set("current_offer_ids", offers)
		if kind == "table_one": state.call("choose_card", "lost_purse")
	scene = (load(ROOT + path) as PackedScene).instantiate() as Control
	if scene.get_script() == null:
		push_error("Matrix production script failed to load: " + path)
		quit(1)
		return
	root.add_child(scene)
	current_scene = scene
	if path == "table/table.tscn":
		var stacks := scene.get_node_or_null("WizardBackdrop/R3StackFaces") as Control
		var expected_back := preload("res://scripts/ui/tarot_card_stock.gd").back_texture()
		if stacks == null or not stacks.is_visible_in_tree() or stacks.mouse_filter != Control.MOUSE_FILTER_IGNORE or stacks.get("shared_back") != expected_back:
			cards20_failures.append("R3 stack surface identity/input")
			push_error("CARDS20_FAIL: R3 stack surface identity/input")
		else:
			print("CARDS26_STACK_PASS: both painted tops use shared R3 stock")
	if kind == "table_r3_deal":
		var left := scene.get_node("Cards/BonePatrolCard") as Button
		var right := scene.get_node("Cards/GraveyardCard") as Button
		var a := left.get_node_or_null("R3DealBack") as TextureRect
		var b := right.get_node_or_null("R3DealBack") as TextureRect
		if a == null or b == null or a.texture != b.texture or not a.visible or not b.visible or left.get_node("Art").visible or right.get_node("Art").visible or left.get_node("Title").visible or right.get_node("Title").visible or not left.disabled or not right.disabled:
			cards20_failures.append("R3 closed state identity/privacy")
			push_error("CARDS20_FAIL: R3 closed state identity/privacy")
		else:
			print("CARDS23_CLOSED_PASS: shared R3; face nodes hidden; input disabled")
		await create_timer(0.12).timeout
		if left.modulate.a < 0.999 or right.modulate.a < 0.999:
			cards20_failures.append("R3 translucent paper")
			push_error("CARDS20_FAIL: R3 translucent paper")
		else:
			print("CARDS25_OPAQUE_PASS: both cards alpha 1 during deal")
		await _save("table_r3_closed", path)
	await create_timer(0.8).timeout
	if kind == "table_r3_deal":
		for subject: Button in [scene.get_node("Cards/BonePatrolCard"), scene.get_node("Cards/GraveyardCard")]:
			var back := subject.get_node_or_null("R3DealBack") as TextureRect
			if back == null or back.visible or not subject.get_node("Art").visible or not subject.get_node("Title").visible or subject.disabled:
				cards20_failures.append("R3 reveal failed " + str(subject.name))
				push_error("CARDS20_FAIL: R3 reveal")
		if cards20_failures.is_empty():
			print("CARDS23_REVEAL_PASS: original art/copy restored and input enabled")
	if kind in ["archive_reliquary_full", "archive_reliquary_page2", "archive_reliquary_locked"]:
		var reliquary: Control = scene._reliquary
		if kind == "archive_reliquary_page2":
			reliquary._show_page(1)
			reliquary._buttons[reliquary._ids.find("ash_chalice") - reliquary._page_size].pressed.emit()
		elif kind == "archive_reliquary_locked":
			reliquary._buttons[reliquary._ids.find("ash_grimoire")].pressed.emit()
			assert(reliquary._title.text == "Неизвестная реликвия")
			assert(reliquary._status.text == "НИША ЗАКРЫТА")
		else:
			reliquary._buttons[reliquary._ids.find("ash_grimoire")].pressed.emit()
	elif kind == "reader":
		scene.call("present", "МОГИЛЬНЫЙ ЗВОН", "БОЙ", "Звонарь исцеляет нежить. Проверка полного описания карты.",
			preload("res://scripts/ui/card_art_catalog.gd").get_run_card_texture("grave_bell"))
	elif kind.begins_with("act2_"):
		scene.route.setup(4201)
		if kind == "act2_event":
			scene.route.active = scene.RUN.CATALOG.data[0]
			scene._show_card()
		else:
			if kind == "act2_long_titles":
				for id in ["act2_gart_last_offer", "act2_sealed_granary"]:
					for entry: Dictionary in scene.RUN.CATALOG.data:
						if entry.id == id:
							scene.route.offered.append(entry)
			if kind == "act2_boss_printed":
				# Controlled fixture; natural progression is covered by route smoke.
				for slot in range(12):
					var deal: Array = scene.route.deal()
					scene.route.choose(deal[0].id)
					scene.route._complete("visual fixture")
			scene._show_offers()
			if OS.get_environment("MISDEAL_CARDS51") != "0":
				await create_timer(0.72).timeout
	elif kind == "intro_end":
		scene.call("_show_frame", 5)
	elif kind.begins_with("class_") and kind != "class_idle":
		scene.call("_select_role", kind.trim_prefix("class_"))
	elif kind.begins_with("dossier_"):
		scene.call("_select_role", "mage" if kind == "dossier_lost" else kind.trim_prefix("dossier_"), false)
	elif kind in ["table_hover", "table_hover_tilt", "table_press", "table_return"]:
		var card: Button = scene.get_node("Cards/GraveyardCard" if kind == "table_hover_tilt" else "Cards/BonePatrolCard")
		card.mouse_entered.emit()
		scene._animate_offer_lean(card, Vector2(0.85, 0.65) if kind == "table_hover_tilt" else Vector2(-0.45, -0.35))
		if kind == "table_return":
			await create_timer(0.3).timeout
			card.release_focus()
			card.mouse_exited.emit()
			await create_timer(0.35).timeout
			var lift := card.get_node("TableCardLift")
			if lift.mode != 0 or lift.cast_shadow.visible or not lift.stock.visible:
				push_error("Offer failed to settle after hover")
				quit(1)
				return
		if kind == "table_press":
			await create_timer(0.24).timeout
			card.button_down.emit()
	elif kind == "table_held": scene.get_node("Cards/HoldAButton").pressed.emit()
	elif kind == "event_resolved": scene.get_node("Panel/Choices/ChoiceA").pressed.emit()
	elif kind == "reward_details":
		var input := InputEventMouseButton.new()
		input.pressed = true
		input.button_index = MOUSE_BUTTON_RIGHT
		scene.get_node("HeroDevelopment/Option0").grab_focus()
		scene.get_node("HeroDevelopment/Option0").gui_input.emit(input)
	elif kind == "shop_bought": scene.get_node("Panel/Choices/ChoiceA").pressed.emit()
	elif kind == "well_selected":
		var coin := scene.get_node("Choices/PayCoin") as Button
		_key(&"ui_right")
		await process_frame
		assert(root.gui_get_focus_owner() == coin)
		_key(&"ui_accept")
		_key(&"ui_accept")
		assert(state.gold == 75 and state.is_role_in_party("mage"))
	elif kind == "camp_rest_xii":
		var selector: OptionButton = scene.get_node("CampStop/CampRest")._trainee
		if selector != null and selector.item_count > 1:
			selector.select(1)
			selector.item_selected.emit(1)
	elif kind == "reward_bonus_upgrade": scene.call("_setup_bonus_upgrade_reward")
	elif kind.begins_with("upgrade_"):
		var role := kind.trim_prefix("upgrade_")
		var ids: Array[String] = []
		for id in UPGRADES:
			if id.begins_with(role): ids.append(id)
		scene.call("_setup_upgrade_buttons", ids)
	await create_timer(0.35).timeout
	if kind in ["table_hover_tilt", "table_press"] and true:
		var subject := scene.get_node("Cards/GraveyardCard" if kind == "table_hover_tilt" else "Cards/BonePatrolCard") as Button
		var controller := subject.get_node("TableCardLift")
		if int(controller.get("mode")) != (1 if kind == "table_hover_tilt" else -1):
			cards20_failures.append("tarot material did not preserve " + kind)
			push_error("CARDS20_FAIL: tarot material lift/press")
	if preview_lift and kind == "reward_major_upgrade":
		# Keep the existing capture name for the lit, focused pane.
		var glass_panel := scene.get_node("HeroDevelopment") as Control
		var glass_option := glass_panel.get_node("Option1") as Button
		glass_option.grab_focus()
		await create_timer(0.30).timeout
		assert(glass_panel.get("_active") == 1 and glass_option.has_focus())
	elif preview_lift:
		var found: Array[Node] = []
		_find_lifts(scene, found)
		var candidates: Array[Node] = []
		for lift in found:
			lift.reset()
			if lift.frame.is_visible_in_tree() and lift._skin.is_open_face(lift.frame) and not (lift.button is BaseButton and lift.button.disabled):
				candidates.append(lift)
		if candidates.is_empty():
			push_error("No open physical card in fixture " + capture_name)
			scene.queue_free()
			await process_frame
			return
		var chosen: Node = candidates[0]
		if (kind == "class_knight" or capture_name == "camp_rest_iv_training_lift") and candidates.size() > 1:
			chosen = candidates[1]
		elif capture_name == "fate_4_slot_lift":
			chosen = scene.slot_panels[0].get_node("PhysicalCardLift")
		chosen.pose(1, Vector2(0.65, 0.35))
		await create_timer(0.3).timeout
	if card_review_ids.has(kind):
		var offer := scene.get_node("Cards/BonePatrolCard") as Button
		var expected_id := String(card_review_ids[kind])
		for attempt in range(40):
			if scene.call("can_open_table_modal"):
				break
			await create_timer(0.1).timeout
		var data := state.call("get_card", expected_id) as RunCardData
		var art := offer.get_node("Art") as TextureRect
		var description := offer.get_node("Description") as Label
		if data == null or String(offer.get_meta("card_id", "")) != expected_id or not offer.is_visible_in_tree() or art.texture == null or description.text.is_empty() or not scene.call("can_open_table_modal"):
			push_error("CARDS11_FAIL: wrong/unready offer " + expected_id)
			quit(1)
			return
		var authored := preload("res://scripts/table/table_offer_skin.gd").authored_printed_preview(data)
		if not authored.is_empty() and (authored.length() > 56 or description.text != authored):
			push_error("CARDS11_FAIL: authored preview not shown intact " + expected_id)
			quit(1)
			return
		var shape := "B"
		var expected_width: float = {"A": 225.0, "B": 211.0, "C": 254.0}.get(shape, 272.0)
		if OS.get_environment("MISDEAL_CARDS51") != "0":
			expected_width = 185.0
		var before_failures := cards20_failures.size()
		for card_button: Button in [offer, scene.get_node("Cards/GraveyardCard")]:
			# Some legal offers are single-card states. Do not inspect hidden
			# stale controls from an absent second offer.
			if not card_button.is_visible_in_tree():
				continue
			var copy := card_button.get_node("Description") as Label
			var heading := card_button.get_node("Title") as Label
			var image := card_button.get_node("Art") as TextureRect
			var hint := card_button.get_node("Hint") as Label
			var point := copy.get_theme_font_size("font_size")
			# Measure the shaped Label including its actual interline spacing.
			var copy_height := maxi(0, copy.get_line_count() - 1) * copy.get_theme_constant("line_spacing")
			for line_index in range(copy.get_line_count()):
				copy_height += copy.get_line_height(line_index)
			var issues: Array[String] = []
			if OS.get_environment("MISDEAL_CARDS51") != "0":
				var issue := _north_chapel_issue(scene, card_button)
				if not issue.is_empty():
					issues.append(issue)
			else:
				var type_mark := card_button.get_node_or_null("TarotTypeMark") as TextureRect
				var category := card_button.get_node("Type") as Label
				var actual := state.call("get_card", String(card_button.get_meta("card_id"))) as RunCardData
				var symbols := preload("res://scripts/ui/tarot_type_marks.gd")
				if type_mark == null or actual == null or category.text != actual.type_label or type_mark.texture == null or type_mark.texture != symbols.for_type(actual.type_label) or not type_mark.visible or category.get_rect().intersects(type_mark.get_rect()):
					issues.append("type engraving")
				else:
					print("CARDS24_TYPE_PASS: ", actual.type_label, " ", actual.card_id)
					if true:
						var rank_stock := preload("res://scripts/ui/tarot_printed_face.gd")
						var rank_frame := card_button.get_node("DS3CardFrame") as TextureRect
						var rank_face := rank_stock.rank_face(actual.type_label, OS.get_environment("MISDEAL_CARDS51") == "0")
						var rank_base := rank_stock.rank_face("", OS.get_environment("MISDEAL_CARDS51") == "0")
						var rare := actual.type_label in ["ЭЛИТА", "БОСС"]
						if rank_frame.texture != rank_face or rank_frame.get_meta("open_face") != rank_face or (rank_face != rank_base) != rare:
							issues.append("rank ink identity")
						else:
							print("CARDS25_RANK_PASS: ", actual.type_label, " ", actual.card_id)
			if true:
				var frame := card_button.get_node("DS3CardFrame") as TextureRect
				var ply := frame.get_node("PaperCut/EndGrain") as TextureRect
				if frame.texture.get_size() != Vector2(422,676) or ply.texture.get_size() != frame.texture.get_size() or frame.texture.get_image().get_pixel(0,0).a >= 0.01:
					issues.append("tarot material")
			if card_button.size.distance_to(Vector2(expected_width, 338)) > 0.5:
				issues.append("card size")
			if OS.get_environment("MISDEAL_CARDS51") == "0":
				if copy_height > copy.size.y + 1.0 or copy.get_visible_line_count() < copy.get_line_count():
					issues.append("copy fit")
				if heading.get_visible_line_count() < heading.get_line_count() or heading.get_line_count() > 2:
					issues.append("title fit")
				if heading.get_rect().intersects(copy.get_rect()) or copy.get_rect().intersects(hint.get_rect()):
					issues.append("overlap")
				var print_skin := preload("res://scripts/ui/tarot_printed_face.gd")
				var aperture := card_button.get_node_or_null("PrintedAperture") as TextureRect
				var seal := card_button.get_node_or_null("PrintedFooterSeal") as TextureRect
				if image.stretch_mode != TextureRect.STRETCH_KEEP_ASPECT_COVERED or not image.get_rect().is_equal_approx(Rect2(10, 29, expected_width - 20, 181)) or aperture == null or aperture.texture != print_skin.aperture() or not aperture.get_rect().is_equal_approx(image.get_rect()) or aperture.texture.get_size() != Vector2(382, 362) or aperture.mouse_filter != Control.MOUSE_FILTER_IGNORE:
					issues.append("printed arch")
				if seal == null or seal.visible != (hint.text == "ВЫБРАТЬ") or hint.visible == seal.visible:
					issues.append("printed footer")
				var parchment := (card_button.get_node("DS3CardFrame") as TextureRect).texture.get_image().get_pixel(210, 540)
				if parchment.r < 0.52 or copy.get_theme_color("font_color").r > 0.30 or copy.get_theme_font("font") != print_skin.body_font():
					issues.append("paper ink contrast")
				var printed_font := copy.get_theme_font("font")
				var style_ok := printed_font is FontFile and printed_font.resource_path.ends_with("LiberationSerif-BoldItalic.ttf")
				for letter in "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯабвгдеёжзийклмнопрстуфхцчшщъыьэюя0123456789":
					style_ok = style_ok and printed_font.has_char(letter.unicode_at(0))
				if not style_ok or point < 13 or point > 16:
					issues.append("printed body typography")
			if issues.is_empty():
				print("CARDS30_PRINT_PASS: ", card_button.get_meta("card_id"))
			print("CARDS20_MEASURE ", JSON.stringify({"shape":shape, "id":card_button.get_meta("card_id",""), "size":str(card_button.size), "title":heading.text, "title_rect":str(heading.get_rect()), "title_point":heading.get_theme_font_size("font_size"), "title_uppercase":heading.uppercase, "title_lines":heading.get_line_count(), "title_visible":heading.get_visible_line_count(), "copy_rect":str(copy.get_rect()), "copy_lines":copy.get_line_count(), "copy_visible":copy.get_visible_line_count(), "copy_height":copy_height, "copy_point":point, "hint_rect":str(hint.get_rect()), "issues":issues}))
			if not issues.is_empty():
				var failure := shape + " " + str(card_button.get_meta("card_id","")) + ": " + ", ".join(issues)
				cards20_failures.append(failure)
				push_error("CARDS20_FAIL: " + failure)
		if cards20_failures.size() == before_failures:
			print("CARDS20_SHAPE_PASS ", shape, " width=", expected_width)
		await _save(capture_name, path)
		offer.emit_signal("inspect_requested")
		await create_timer(0.4).timeout
		var reader := scene.get("card_lore_inspect") as Control
		if not is_instance_valid(reader):
			push_error("CARDS11_FAIL: actual inspector did not open " + expected_id)
			quit(1)
			return
		var full := reader.get_node("Frame/FullDescription") as RichTextLabel
		var inspect_art := reader.get_node("Frame/LoreArt") as TextureRect
		if full.text != data.card_text or inspect_art.texture != art.texture:
			push_error("CARDS11_FAIL: reader content/art mismatch " + expected_id)
			quit(1)
			return
		print("CARDS11_READER_PASS ", expected_id, " preview=", description.text, " full=", full.text)
		await _save(capture_name + "_reader", path)
	else:
		if kind == "table_two":
			if OS.get_environment("MISDEAL_CARDS51") != "0":
				var left := scene.get_node("Cards/BonePatrolCard") as Button
				var right := scene.get_node("Cards/GraveyardCard") as Button
				var hold_left := scene.get_node("Cards/HoldAButton") as Button
				var hold_right := scene.get_node("Cards/HoldBButton") as Button
				var fate_rect: Rect2 = scene.get_node("FateSpreadButton").get_global_rect()
				if absf(right.position.x - left.position.x - left.size.x - 41.0) > 1.0 or hold_left.get_global_rect().intersects(fate_rect) or hold_right.get_global_rect().intersects(fate_rect) or left.get_node("PrintedWear").texture == right.get_node("PrintedWear").texture:
					push_error("Cards 5.5 pair gap, hold overlap or repeated wear")
					quit(1)
					return
			for card_button: Button in [scene.get_node("Cards/BonePatrolCard"), scene.get_node("Cards/GraveyardCard")]:
				var data := state.call("get_card", String(card_button.get_meta("card_id", ""))) as RunCardData
				var copy := card_button.get_node("Description") as Label
				var authored := preload("res://scripts/table/table_offer_skin.gd").authored_printed_preview(data) if data != null else ""
				var issue := _north_chapel_issue(scene, card_button) if OS.get_environment("MISDEAL_CARDS51") != "0" else ""
				if authored.is_empty() or copy.text != authored or (copy.visible and copy.get_visible_line_count() < copy.get_line_count()) or not issue.is_empty():
					push_error("CARDS11_FAIL: first deal preview or face " + issue)
					quit(1)
					return
			print("CARDS34_FIRST_DEAL_PREVIEW_PASS")
		if kind in ["act2_offer_scope", "act2_long_titles", "act2_boss_printed"]:
			var offers: Array = scene.route.deal()
			var first: Button
			var printed := preload("res://scripts/ui/tarot_printed_face.gd")
			if offers.size() != (1 if kind == "act2_boss_printed" else 2):
				push_error("CARDS20_FAIL: Act II offer coverage")
				quit(1)
				return
			for data: Dictionary in offers:
				var node := scene.screen.get_node("Offer_" + String(data.id)) as Button
				if first == null:
					first = node
				var copy := node.get_node("Description") as Label
				var title := node.get_node("Title") as Label
				var hint := node.get_node("Hint") as Label
				var category := node.get_node("Type") as Label
				var seal := node.get_node("PrintedFooterSeal") as TextureRect
				var mark := node.get_node("TarotTypeMark") as TextureRect
				var boss: bool = String(data.id) == String(scene.RUN.BOSS_ID)
				if OS.get_environment("MISDEAL_CARDS51") != "0":
					var issue := OFFER_CHECK.chapel_issue(node, data.title, 0)
					if node.disabled or copy.text != scene.PRINTED_PREVIEWS.for_card(data) or not issue.is_empty():
						var failure := "Act II Chapel " + String(data.id) + " " + issue
						cards20_failures.append(failure)
						push_error("CARDS20_FAIL: " + failure)
				elif not node.has_node("PrintedAperture") or not node.size.is_equal_approx(Vector2(185 if OS.get_environment("MISDEAL_CARDS51") != "0" else 211,338)) or node.disabled or node.get_node("DS3CardFrame").texture != printed.rank_face(category.text, OS.get_environment("MISDEAL_CARDS51") == "0") or not mark.visible or mark.texture == null or seal.visible == boss or hint.visible != boss or copy.text != scene.PRINTED_PREVIEWS.for_card(data) or copy.get_visible_line_count() != copy.get_line_count() or title.get_visible_line_count() != title.get_line_count() or title.get_rect().intersects(copy.get_rect()) or copy.get_rect().intersects(hint.get_rect()):
					cards20_failures.append("Act II printed card " + String(data.id))
					push_error("CARDS20_FAIL: Act II printed card " + String(data.id))
			await _save(capture_name, path)
			if not scene._inspect_card(first, offers[0], first.get_node("Type").text):
				push_error("CARDS11_FAIL: Act II reader open")
				quit(1)
				return
			await create_timer(0.4).timeout
			var reader: Control = scene.screen.get_node("JourneyCardReader")
			var physical := reader.find_child("DS3InspectCardTitle", true, false) as Label
			if physical == null or physical.uppercase or physical.text != offers[0].title or physical.get_line_count() != physical.get_visible_line_count():
				push_error("Act II reader heading clipped or mutated")
				quit(1)
				return
			var full_text: String = scene._card_description(offers[0])
			if offers[0].has("fight") and offers[0].id != scene.RUN.BOSS_ID:
				full_text += "\nПосле победы у всех от %d%% HP." % roundi(state.VICTORY_HP_FLOOR * 100)
			if reader.lore_body.text != full_text or reader.lore_art.texture != first.get_node("Art").texture:
				push_error("CARDS11_FAIL: Act II reader data")
				quit(1)
				return
			print("CARDS35_ACT2_PRINT_PASS: ", kind, " ", offers.size(), " offers and full reader")
			await _save(capture_name + "_reader", path)
		else:
			await _save(capture_name, path)
	if kind == "end_full":
		scene.get_node("SummaryScroll").scroll_vertical = 100000
		await process_frame
		await _save("end_full_scrolled", path)
	if kind == "battle_readouts":
		# Real production combat, controlled presentation samples, no fabricated labels.
		scene.get_node("FightButton").pressed.emit()
		await create_timer(1.1).timeout
		if not scene.get("combat_live"):
			cards20_failures.append("combat readout: battle did not start")
			return
		var hero: BattleUnit
		var foe: BattleUnit
		for actor: BattleUnit in scene.get("units"):
			actor.set_process(false)
			actor.set_physics_process(false)
			if actor.alive and actor.team == 0 and actor.visual_role == "knight":
				hero = actor
			if actor.alive and actor.team == 1 and foe == null:
				foe = actor
		if hero == null or foe == null:
			cards20_failures.append("combat readout: missing actors")
			return
		await create_timer(0.6).timeout
		var before := hero.hp
		hero.take_damage(8.0, "", Vector2.ZERO, null, true)
		foe.take_damage(8.0, "", Vector2.ZERO, null, true)
		await process_frame
		_check_numeric_readouts("damage", 14)
		await _save("battle_readout_damage", path)
		await create_timer(0.6).timeout
		hero.heal(5.0)
		await process_frame
		_check_numeric_readouts("heal", 14)
		await _save("battle_readout_heal", path)
		await create_timer(0.6).timeout
		hero.take_damage(35.0, "", Vector2.ZERO, null, true)
		await process_frame
		_check_numeric_readouts("strong", 17)
		await _save("battle_readout_strong", path)
		print("TYPOGRAPHY23_HP ", JSON.stringify({"before":before,"after":hero.hp,"foe":foe.hp}))
	if kind == "battle_trio":
		scene.get_node("FightButton").pressed.emit()
		await create_timer(1.0).timeout
		await _save("battle_live", path)
		var units: Array = scene.get("units")
		for actor in units:
			if actor.team == 0 and actor.visual_role == "mage" and actor.alive:
				actor.take_damage(1.0)
				await create_timer(0.03).timeout
				await _save("battle_hit", path)
				actor.take_damage(actor.max_hp + 10000.0)
				await create_timer(0.3).timeout
				await _save("battle_death", path)
				break
		for actor in units:
			if actor.team == 1 and actor.alive: actor.take_damage(actor.max_hp + 10000.0)
		await create_timer(0.9).timeout
		await _save("battle_result", path)
	scene.queue_free()
	await process_frame
	await process_frame

func _north_chapel_issue(table: Control, card: Button) -> String:
	var data := state.call("get_card", String(card.get_meta("card_id"))) as RunCardData
	var mark := card.get_node("TarotTypeMark") as TextureRect
	var symbols := preload("res://scripts/ui/tarot_type_marks.gd")
	if data == null or card.get_node("Type").text != data.type_label or mark.texture != symbols.for_type(data.type_label):
		return "Chapel type"
	var hint := String(table.call("_get_hint_text", data))
	if card.get_node("Hint").text != hint:
		return "Chapel payoff"
	var grade := int(table.call("_risk", data)) if hint.begins_with("РИСК ") else 0
	return OFFER_CHECK.chapel_issue(card, data.title, grade)

func _check_numeric_readouts(stage: String, original_point: int) -> void:
	var found := 0
	for node in get_nodes_in_group("combat_float_readouts"):
		var label := node as Label
		if label == null or not scene.is_ancestor_of(label) or not (label.text.begins_with("-") or label.text.begins_with("+")):
			continue
		found += 1
		var face := label.get_theme_font("font")
		var point := label.get_theme_font_size("font_size")
		var expected := 22 if original_point >= 17 else 18
		var fits := face.get_string_size(label.text, HORIZONTAL_ALIGNMENT_CENTER, -1, point).x <= label.size.x
		print("TYPOGRAPHY23_FLOAT ", JSON.stringify({"stage":stage,"text":label.text,"point":point,"face":face.resource_path,"size":str(label.size),"position":str(label.global_position),"color":str(label.get_theme_color("font_color")),"fits":fits}))
		if point != expected or not fits or not face.resource_path.ends_with("LiberationSerif-Bold.ttf"):
			cards20_failures.append("combat numeric typography: " + stage)
	if found < (2 if stage == "damage" else 1):
		cards20_failures.append("combat numeric readout missing: " + stage)


func _find_lifts(node: Node, found: Array[Node]) -> void:
	if node.name == "PhysicalCardLift":
		found.append(node)
	for child in node.get_children():
		_find_lifts(child, found)

func _key(action: StringName) -> void:
	var input := InputEventAction.new()
	input.action = action
	input.pressed = true
	root.push_input(input)
	input = input.duplicate()
	input.pressed = false
	root.push_input(input)

func _save(label: String, path: String) -> void:
	await RenderingServer.frame_post_draw
	var screenshot := root.get_texture().get_image()
	if screenshot.save_png(destination.path_join(label + ".png")) != OK:
		push_error("Matrix frame save failed: " + label)
		quit(1)
	var text: Array[Dictionary] = []
	_collect(scene,text)
	manifest.append({"name":label,"scene":path,"party":state.get("party_roles").duplicate(),"active_card":state.get("active_card_id"),"gold":state.get("gold"),"controls":text})
	print("MATRIX_FRAME: ",label)

func _collect(node: Node, labels: Array[Dictionary]) -> void:
	if node is Control and node.is_visible_in_tree() and (node is Label or node is Button):
		labels.append({"path":str(scene.get_path_to(node)),"text":node.text,"rect":[node.global_position.x,node.global_position.y,node.size.x,node.size.y],"font":node.get_theme_font_size("font_size"),"disabled":node.disabled if node is Button else false})
	for child in node.get_children(): _collect(child,labels)

func _sheets() -> void:
	for first in range(0,manifest.size(),12):
		var sheet := Image.create(1280,648,false,Image.FORMAT_RGB8)
		sheet.fill(Color("151015"))
		for i in range(first,mini(first+12,manifest.size())):
			var picture := Image.load_from_file(destination.path_join(manifest[i].name + ".png"))
			picture.resize(320,180,Image.INTERPOLATE_LANCZOS)
			picture.convert(Image.FORMAT_RGB8)
			var local_index := i-first
			sheet.blit_rect(picture,Rect2i(0,0,320,180),Vector2i((local_index%4)*320,(local_index/4)*216))
		sheet.save_png(destination.path_join("sheet_%02d.png" % (first/12)))

# Controlled presentation playback. Skip save writes and the transition to the
# next scene so the final pose can be inspected. Run with --fixed-fps 60.
func _record_motion(kind: String) -> void:
	state.call("reset_run")
	state.call("choose_protagonist", "knight")
	var ids: Array[String] = ["lost_purse", "whispering_well"]
	state.set("current_offer_ids", ids)
	var road := kind.begins_with("road")
	var second := kind in ["right61", "road61"]
	var path := "dev/act2_southern_road_deck" if road else "table/table"
	scene = load(ROOT + path + ".tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	var left: Button
	var right: Button
	if road:
		scene.route.setup(4201)
		scene._show_offers()
		var pair: Array = scene.route.deal()
		left = scene.screen.get_node("Offer_" + str(pair[0].id))
		right = scene.screen.get_node("Offer_" + str(pair[1].id))
	else:
		left = scene.get_node("Cards/BonePatrolCard")
		right = scene.get_node("Cards/GraveyardCard")
	var chosen := right if second else left
	var rejected := left if second else right
	var selected_id := String(chosen.get_meta("card_id"))
	var pilot := OS.get_environment("MISDEAL_CARDS51") != "0"
	var narrow := [false, false]
	for i in 132:
		if i == 62:
			chosen.grab_focus()
			chosen.mouse_entered.emit()
			if not road:
				scene._animate_offer_lean(chosen, Vector2(0.42 if second else -0.42, 0.35))
		if i == 87:
			chosen.button_down.emit()
		if i == 94:
			if chosen.disabled:
				quit(1)
				return
			if road:
				chosen.pressed.emit()
				rejected.pressed.emit()
				if scene.phase != "choosing" or scene.route.active.id != selected_id:
					push_error("Road choice did not lock")
					quit(1)
					return
			else:
				if not state.call("choose_card", selected_id):
					quit(1)
					return
				scene.selection_locked = true
				scene._disable_offer_buttons()
				scene.hold_a_button.hide()
				scene.hold_b_button.hide()
				scene._animate_card_choice(selected_id)
		if i == 113 and pilot:
			if not rejected.get_node("R3DealBack").visible or chosen.get_node("R3DealBack").visible or chosen.z_index <= rejected.z_index or absf(chosen.position.x + chosen.size.x * 0.5 - 640.0) > 1.0:
				push_error("Invalid final pose")
				quit(1)
				return
		await process_frame
		if i < 45:
			for k in 2:
				var card: Button = [left, right][k]
				if card.scale.x < 0.20 and card.scale.y > 0.85:
					narrow[k] = true
				if card.get_node("R3DealBack").visible == card.get_node("Art").visible:
					push_error("Face/back visibility mismatch")
					quit(1)
					return
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			if root.get_texture().get_image().save_jpg(destination.path_join("f%03d.jpg" % i), 0.97) != OK:
				quit(1)
				return
	if pilot and (false in narrow or (road and (scene.phase != "card" or scene.route.active.id != selected_id))):
		push_error("Invalid flip or choice pose " + str(narrow))
		quit(1)
		return
	scene.queue_free()
	scene = null
	await process_frame
	await process_frame
	# Fixed FPS may outrun the audio mixer. Let queued stop commands drain.
	OS.delay_msec(160)
	await process_frame
	print("MOTION60_PASS ", narrow)
	quit()
