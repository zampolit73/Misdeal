extends Node
## Production adapter: uses the real Battle and the approved V4 planning UI.
## The QA fixture remains independent and disables this adapter explicitly.
const HYBRID := preload("res://scripts/battle/planning/battle_hybrid.gd")
const PLAN := preload("res://scripts/battle/planning/hero_battle_plan.gd")
const EXECUTOR := preload("res://scripts/battle/planning/battle_plan_executor.gd")
const VIEW := preload("res://scripts/battle/planning/battle_plan_ui.gd")
const REPORT := preload("res://scripts/battle/planning/battle_report_visual.gd")
const PRESETS := preload("res://scripts/battle/planning/battle_plan_presets.gd")
const DS3_BATTLE := preload("res://scripts/battle/battle_ds3_pass.gd")

var battle: Control
var ui: CanvasLayer
var hybrid: HYBRID
var plans: Dictionary = {}
var executors: Dictionary = {}
var histories: Dictionary = {}
var first_wave_enemies: Array[BattleUnit] = []
var selected_target_role := ""
var selected_target_slot := 0
var picking_target := false
var planned := true
var using_classic := false
var return_button: Button
var review_button: Button
var review_dialog: CanvasLayer
var completed := false
var report_won := false
var report_health: Dictionary = {}
var enemy_tip: Label

func is_production_mode() -> bool:
	return true

func configure(owner_battle: Control) -> void:
	battle = owner_battle
	for hero in battle.units:
		if hero.team == 0 and hero.visual_role != "jack" and hero.alive:
			var plan := PLAN.new()
			var drafts: Dictionary = RunState.get_meta("battle_plan_drafts", {})
			if drafts.has(hero.visual_role):
				plan.orders.assign(drafts[hero.visual_role].duplicate(true))
				plan.orders = plan.copy_orders()
			elif drafts.get("_party", "") in ["assault", "defense", "hunt", "staged"]:
				# New companions follow the last shared order in this session.
				# Explicit individual drafts always win. Reload clears both.
				PRESETS.apply({hero.visual_role:plan}, drafts._party)
			plans[hero.visual_role] = plan
		elif hero.team == 1:
			first_wave_enemies.append(hero)
	ui = VIEW.new()
	battle.add_child(ui)
	ui.build(self)
	_refresh_heroes()
	ui.show_field()
	_hide_classic()
	battle.combat_beginning.connect(_on_combat_beginning)
	return_button = ui.button(ui, "Боевой план", Vector2(990, 542), Vector2(260, 31), show_planning)
	return_button.visible = false
	return_button.tooltip_text = "Вернуться к индивидуальным приказам, не меняя расстановку."
	review_button = Button.new()
	review_button.text = "РАЗБОР БОЯ"
	review_button.position = Vector2(390, 634)
	review_button.size = Vector2(250, 48)
	DS3_BATTLE.style_secondary(review_button, Color("#a66636"))
	battle.get_node("ResultOverlay").add_child(review_button)
	review_button.pressed.connect(_show_review)
	review_button.visible = false
	hybrid = HYBRID.new()
	ui.add_child(hybrid)
	hybrid.bind(self)
	set_process(true)

func role_name(role: String) -> String:
	return {"knight":"Рыцарь","ranger":"Следопыт","mage":"Маг"}.get(role,role)

func enemy_label(enemy: BattleUnit) -> String:
	if not is_instance_valid(enemy):
		return "—"
	# QA role skins keep their gameplay identity but expose their authored
	# names in target selection, rather than the old humanoid stand-in.
	if enemy.qa_contact_frames != null:
		return enemy.name_label.text
	var index := first_wave_enemies.find(enemy)
	return "%s · %d" % [enemy.display_name, index + 1] if index >= 0 else enemy.display_name

func _refresh_heroes() -> void:
	var living: Array[String] = []
	for hero in battle.units:
		if hero.team == 0 and hero.alive and hero.visual_role != "jack":
			living.append(hero.visual_role)
	ui.set_heroes(living)
	if not using_classic:
		ui.preserve_deployment_view()

func editable() -> bool:
	return planned and not using_classic and not battle.battle_finished and (not battle.combat_started or battle.wave_intermission)

func resize_plan(role: String, count: int) -> void:
	if not editable() or not plans.has(role):
		return
	var source: Array = plans[role].orders.duplicate(true)
	plans[role].resize_orders(count)
	for index in range(mini(count, source.size())):
		if source[index].has("spawn_slot"):
			plans[role].orders[index].spawn_slot = source[index].spawn_slot

func clear_assignment(order: Dictionary) -> void:
	order.target = null
	order.erase("spawn_slot")

func _persist_drafts() -> void:
	var drafts: Dictionary = RunState.get_meta("battle_plan_drafts", {})
	for role in plans:
		var clean: Array[Dictionary] = plans[role].copy_orders()
		for order in clean:
			order.target = null
		drafts[role] = clean
	if is_instance_valid(ui):
		var shared: String = ui._common_plan()
		if not shared.is_empty(): drafts._party = shared
	RunState.set_meta("battle_plan_drafts", drafts)

func _hide_classic() -> void:
	for name in ["BottomHudPanel", "FightHudPanel", "OrderLabel", "OrderDescription",
			"AssaultOrderButton", "HuntOrderButton", "FormationOrderButton",
			"SacrificeOrderButton", "DefianceOrderButton", "TargetPreviewButton",
			"FightButton", "PlacementHint"]:
		var node := battle.get_node_or_null(name) as CanvasItem
		if node != null:
			node.visible = false
	if battle.target_preview != null:
		battle.target_preview.set_active(false)
	DS3_BATTLE.position_plan_objective(battle)

func _restore_classic() -> void:
	battle.bottom_hud_panel.visible = true
	battle.fight_hud_panel.visible = true
	battle.order_label.visible = true
	battle.order_description_label.visible = true
	battle.fight_button.visible = true
	battle.fight_button.disabled = false
	battle.placement_hint.visible = true
	battle.assault_order_button.visible = true
	battle.hunt_order_button.visible = true
	battle.formation_order_button.visible = true
	battle._configure_tactical_order_buttons()
	for button in [battle.assault_order_button, battle.hunt_order_button, battle.formation_order_button]:
		button.disabled = false
	battle._select_tactical_order(battle.tactical_order, false)
	battle.target_preview_button.visible = not battle.wave_intermission
	battle._sync_target_preview_button()
	DS3_BATTLE.layout_tactics(battle)
	DS3_BATTLE.position_side_objective(battle, false)
	battle.fight_button.text = "ВОЛНА II" if battle.wave_intermission else "БОЙ"

func return_to_hub() -> void:
	# The pilot's QA-Hub action becomes an explicit safe classic-mode choice.
	if not editable():
		return
	cancel_target()
	_persist_drafts()
	using_classic = true
	ui.hide_preparation()
	ui.hud.hide()
	_restore_classic()
	return_button.visible = true

func show_planning() -> void:
	if battle.battle_finished or (battle.combat_started and not battle.wave_intermission):
		return
	using_classic = false
	planned = true
	return_button.visible = false
	_hide_classic()
	ui.show_overview()
	ui.preserve_deployment_view()

func show_setup() -> void:
	# In campaign, the QA "Settings" action becomes a visible safe reset.
	if not editable():
		return
	PRESETS.apply(plans, "assault")
	for plan in plans.values():
		for order in plan.orders:
			clear_assignment(order)
	ui.fallback_message = "План сброшен: один Натиск каждому герою."
	ui.show_overview()
	_persist_drafts()

func start_planned_battle() -> void:
	if not editable():
		return
	if ui.limit != null and ui.limit.is_visible_in_tree():
		ui.limit.apply()
	cancel_target()
	# Previous wave may have used an exclusive classic order; clear its global
	# effects before the per-hero executors start (especially Sacrifice HP drain).
	battle._select_tactical_order("assault", false)
	_persist_drafts()
	for hero in battle.units:
		if hero.team != 0 or hero.visual_role == "jack" or not hero.alive:
			continue
		if executors.has(hero.visual_role):
			executors[hero.visual_role].disconnect_unit()
		var runner := EXECUTOR.new(hero, plans[hero.visual_role], battle.battle_wave_index + (1 if battle.wave_intermission else 0))
		executors[hero.visual_role] = runner
		hero.plan_executor = runner
	RunState.ux_sample("start_plan",ui._common_plan())
	ui.hide_preparation()
	ui.reset_live_orders()
	battle._on_fight_pressed()

func _on_combat_beginning() -> void:
	if is_instance_valid(enemy_tip):
		enemy_tip.hide()
	# BattleUnit starts its own executor after the intro; do not advance clocks here.
	return_button.visible = false
	if using_classic:
		ui.hud.hide()

func arm_target() -> void:
	if not editable() or not ui.detail.visible or battle.wave_intermission:
		return
	if ui.limit.is_visible_in_tree():
		ui.limit.apply()
	picking_target = true
	selected_target_role = ui.current_role()
	selected_target_slot = ui.slot
	ui.set_picking(true)

func cancel_target() -> void:
	if not picking_target:
		return
	picking_target = false
	ui.set_picking(false)

func _pick_enemy(point: Vector2) -> BattleUnit:
	for enemy in ui.pick_markers:
		if is_instance_valid(enemy) and enemy.alive and ui.pick_markers[enemy].get_global_rect().has_point(point):
			return enemy
	var local := battle.get_viewport().get_canvas_transform().affine_inverse() * point
	# QA joined labels are the same identity as the unit marker, not
	# another target. Hit their actual displaced rectangles before the
	# legacy near-body fallback; the production picking contract is intact.
	for enemy in battle.units:
		if enemy.team != 1 or not enemy.alive or not battle._join_enemy_caption(enemy):
			continue
		if enemy.name_label.is_visible_in_tree() and enemy.health_bar.is_visible_in_tree():
			var bar: Rect2 = enemy.health_bar.get_global_rect()
			var hp_identity := Rect2(bar.position - Vector2(15.0, 0.0), bar.size + Vector2(15.0, 0.0))
			if enemy.name_label.get_global_rect().has_point(local) or hp_identity.has_point(local):
				return enemy
	var nearest: BattleUnit
	var distance := 60.0
	for enemy in battle.units:
		if enemy.team != 1 or not enemy.alive:
			continue
		var offset: Vector2 = local - enemy.global_position
		var gap: float = offset.distance_to(Vector2(0, -35))
		if Rect2(-42, -93, 84, 111).has_point(offset) and (nearest == null or gap < distance):
			nearest = enemy
			distance = gap
	return nearest

func _inspect_enemy(point: Vector2) -> void:
	if is_instance_valid(enemy_tip):
		enemy_tip.hide()
	if not editable() or picking_target or not (ui.field.visible or ui.overview.visible):
		return
	var enemy := _pick_enemy(point)
	if enemy == null:
		return
	if enemy_tip == null:
		enemy_tip = Label.new()
		enemy_tip.name = "EnemyReadout"
		enemy_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		enemy_tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		enemy_tip.add_theme_font_size_override("font_size", 17)
		enemy_tip.add_theme_color_override("font_color", Color("f4d5a3"))
		var plate := StyleBoxFlat.new()
		plate.bg_color = Color("170f0af5")
		plate.border_color = Color("91683c")
		plate.set_border_width_all(1)
		plate.set_content_margin_all(9)
		enemy_tip.add_theme_stylebox_override("normal", plate)
		ui.add_child(enemy_tip)
	var kind := "Дальний бой" if enemy.attack_range > 110.0 else "Ближний бой"
	if enemy.support_heal_amount > 0:
		kind = "Лекарь"
	elif enemy.splash_radius > 0:
		kind = "Удар по площади"
	if enemy.is_boss:
		kind = "Босс · " + kind
	enemy_tip.text = "%s · %s\nHP %d/%d   ·   Урон %s" % [enemy.display_name, kind,
		ceili(enemy.hp), ceili(enemy.max_hp), String.num(enemy.damage, 1)]
	enemy_tip.reset_size()
	var bounds := get_viewport().get_visible_rect().size
	# Prefer the gap between formations. Check both flanks and vertical
	# alternatives against living bodies before placing the passive readout.
	var gap := 72.0
	var left := Vector2(point.x - enemy_tip.size.x - gap, point.y - 48)
	var right := Vector2(point.x + gap, point.y - 48)
	var above := Vector2(point.x - enemy_tip.size.x * 0.5, point.y - enemy_tip.size.y - 105)
	var below := Vector2(above.x, point.y + 98)
	var best := INF
	for candidate: Vector2 in [left, right, above, below]:
		var pos := candidate.clamp(Vector2(8, 8), bounds - enemy_tip.size - Vector2(8, 85))
		var area := Rect2(pos, enemy_tip.size)
		var score := 100000.0 if area.has_point(point) else 0.0
		for unit in battle.units:
			if unit.alive:
				var feet: Vector2 = unit.get_global_transform_with_canvas().origin
				score += area.intersection(Rect2(feet - Vector2(52, 125), Vector2(104, 151))).get_area()
		if score < best:
			best = score
			enemy_tip.position = pos
		if best == 0.0:
			break
	enemy_tip.show()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and is_instance_valid(ui) and is_instance_valid(ui.field):
		_inspect_enemy(event.position)
	elif is_instance_valid(enemy_tip) and (event is InputEventMouseButton or event is InputEventKey):
		enemy_tip.hide()
	if not picking_target:
		return
	if event.is_action_pressed("ui_cancel") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT):
		cancel_target()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		ui.update_hover(_pick_enemy(event.position))
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var enemy := _pick_enemy(event.position)
		if enemy != null:
			var order: Dictionary = plans[selected_target_role].orders[selected_target_slot]
			order.target = weakref(enemy)
			order.spawn_slot = first_wave_enemies.find(enemy)
			cancel_target()
			get_viewport().set_input_as_handled()

func on_wave_intermission() -> void:
	if completed:
		return
	for role in executors:
		var executor: RefCounted = executors[role]
		histories[role] = executor.journal.duplicate(true)
		# Wave II may use classic orders instead. Never leave the old
		# per-hero planner policy attached after detaching its signals.
		var hero: BattleUnit = executor.unit()
		if is_instance_valid(hero) and hero.plan_executor == executor:
			hero.plan_executor = null
		executor.disconnect_unit()
	executors.clear()
	ui.reset_live_orders()
	for plan in plans.values():
		for order in plan.orders:
			clear_assignment(order)
	first_wave_enemies.clear()
	_persist_drafts()
	# Even the classic route may switch back to individual orders in wave II.
	# Drop fallen heroes and any undo snapshot pointing at wave I targets.
	_refresh_heroes()
	if not using_classic:
		_hide_classic()
		ui.show_field()
	else:
		return_button.visible = true

func on_battle_finished(won: bool) -> void:
	if completed:
		return
	completed = true
	hybrid.finish()
	# Finalize each real journal once when combat ends, never on review.
	for executor in executors.values():
		executor.finish(won)
	cancel_target()
	ui.hide_preparation()
	ui.hud.hide()
	return_button.visible = false
	if not using_classic:
		report_won = won
		# Act I has already applied recovery here. Preview and Act II
		# encounters must never show HP taken from another campaign.
		if won and not battle.isolated_encounter_review and not battle.campaign_result_callback.is_valid():
			for role in plans:
				if RunState.is_role_in_party(role):
					report_health[role] = {
						"hp": RunState.get_hero_current_hp(role),
						"cap": RunState.get_hero_max_hp(role),
					}
		review_button.visible = true

func _show_review() -> void:
	if not completed or using_classic or is_instance_valid(review_dialog):
		return
	var logs: Dictionary = {}
	for role in plans:
		var log: Array = histories.get(role, []).duplicate(true)
		if executors.has(role):
			log.append_array(executors[role].journal.duplicate(true))
		logs[role] = log
	review_dialog = REPORT.new()
	review_dialog.name = "CombatReportVisualV1"
	review_dialog.closed.connect(_on_review_closed)
	battle.add_child(review_dialog)
	review_dialog.present(battle.encounter.title, logs, report_won, report_health)

func _on_review_closed() -> void:
	review_dialog = null
	if is_instance_valid(review_button):
		review_button.grab_focus()

func _process(delta: float) -> void:
	if completed or not is_instance_valid(battle):
		return
	if using_classic and battle.combat_started and not battle.wave_intermission:
		return_button.visible = false
	if not using_classic:
		ui.update_live(delta)
	hybrid.present(delta)

func _exit_tree() -> void:
	for runner in executors.values():
		runner.disconnect_unit()
