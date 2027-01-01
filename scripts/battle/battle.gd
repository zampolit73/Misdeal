extends Control

const RUN_SAVE := preload("res://scripts/core/run_save_service.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
signal combat_beginning
signal isolated_review_finished

const SCENE_ROUTER := preload("res://scripts/core/scene_router.gd")

const UNIT_SCENE := preload("res://scenes/battle/unit.tscn")
# Rollout by encounter, so shared sprites keep their own effects elsewhere.
const COMBAT_VFX_ARENAS := [
	"iron_wall", "bone_patrol", "graveyard_ambush", "grave_crossfire",
	"gallows_volley", "firing_square",
]
const DEFAULT_ENCOUNTER: EncounterData = preload("res://resources/encounters/graveyard_ambush.tres")
const CAMPAIGN_PLANNING := preload("res://scripts/battle/planning/battle_plan_campaign.gd")
const WARDEN_INTRO := preload("res://scripts/battle/warden_intro.gd")
const MISDEAL_UI_KIT := preload("res://scripts/ui/misdeal_ui_kit.gd")
const MISDEAL_DS2_ROLLOUT := preload("res://scripts/ui/misdeal_ds2_rollout.gd")
const BATTLE_DS3_PASS := preload("res://scripts/battle/battle_ds3_pass.gd")
const HUD := preload("res://scripts/ui/hud_visual_v2.gd")
const RESULT_VISUAL := preload("res://scripts/battle/battle_result_visual.gd")
const INTRO_MENU := preload("res://scripts/ui/system_dialog.gd")
const INTRO_TYPE := preload("res://scripts/class_select/class_select_card_skin.gd")
const TARGET_PREVIEW_SCRIPT := preload("res://scripts/battle/target_preview.gd")
const DEPLOYMENT_FLOOR_SCRIPT := preload("res://scripts/battle/deployment_floor_markers.gd")
const SHEPHERD_WHISTLE_SCRIPT := preload("res://scripts/battle/bone_shepherd_whistle.gd")
const SHEPHERD_WHISTLE_DATA: BoneShepherdWhistleData = preload("res://resources/encounters/bone_shepherd_whistle.tres")
# D151: encounter-local necromantic ritual, never active in other fights.
const LAST_RITE_SCRIPT := preload("res://scripts/battle/last_rite.gd")
const LAST_RITE_DATA: LastRiteData = preload("res://resources/encounters/last_rite.tres")
# D152: local chemical hazards, only for defiled_laboratory.
const LABORATORY_HAZARDS_SCRIPT := preload("res://scripts/battle/laboratory_hazards.gd")
# D153: original skeletal threads exist only in Threadbare Theatre.
const THREAD_TETHER_SCRIPT := preload("res://scripts/battle/thread_tether.gd")
# D188: telegraphed waves only for original Black Crossing.
const BLACK_CROSSING_SURGE_SCRIPT := preload("res://scripts/battle/black_crossing_surge.gd")
# D253: original card #38 lanternlight, only if encounter is selected.
const BLACK_LANTERN_LIGHT_SCRIPT := preload("res://scripts/battle/black_lantern_light.gd")
# D262: new Court of the Mute scoped marked-target controller. Card #39 remains QA only.
const COURT_VERDICT_SCRIPT := preload("res://scripts/battle/court_verdict.gd")
const BLACK_CROSSING_FLOOR := preload("res://scripts/battle/black_crossing_floor.gd")
# D264: Court is staged with a completely separate lower-stone-floor geometry.
const COURT_FLOOR := preload("res://scripts/battle/court_of_the_mute_floor.gd")

# Local to UnitsLayer (screen offset 20,96). Keep unit feet on the
# actual stone floor, below the architectural horizon and above the HUD.
const COMBAT_BOUNDS := Rect2(Vector2(90, 284), Vector2(1080, 158))
const GALLOWS_VOLLEY_COMBAT_BOUNDS := Rect2(Vector2(90, 279), Vector2(1080, 163))
const BONE_CRUSH_COMBAT_BOUNDS := Rect2(Vector2(105, 294), Vector2(1030, 148))
const PLAYER_PLACEMENT_BOUNDS := Rect2(Vector2(140, 304), Vector2(395, 124))

const TACTICAL_ORDER_ASSAULT := "assault"
const TACTICAL_ORDER_HUNT := "hunt"
const TACTICAL_ORDER_FORMATION := "formation"
const TACTICAL_ORDER_SACRIFICE := "sacrifice"
const TACTICAL_ORDER_DEFIANCE := "defiance"
const SACRIFICE_DAMAGE_MULTIPLIER := 1.40
const SACRIFICE_ATTACK_SPEED_MULTIPLIER := 1.20
const SACRIFICE_HP_DRAIN_PER_SECOND := 0.02
const DEFIANCE_DAMAGE_MULTIPLIER := 0.85
const DEFIANCE_INCOMING_DAMAGE_MULTIPLIER := 0.80
const SOLO_FORMATION_INCOMING_DAMAGE_MULTIPLIER := 0.90
const SIDE_OBJECTIVE_GOLD := 15
const BONE_CRUSH_TIME_LIMIT := 16.0
# D384: read-only positional briefing updates only during optional wave breaks.
const WAVE_BRIEFING_REFRESH_SECONDS := 0.12

@onready var title_label: Label = $Title
@onready var deal_label: Label = $DealLabel
@onready var run_condition_label: Label = $RunConditionLabel
@onready var enemy_label: Label = $EnemyLabel
@onready var battle_backdrop: TextureRect = $BattleBackdrop
@onready var arena_visual: Control = $Arena
@onready var combat_audio: Node = $CombatAudio
var _arena_ambience: AudioStreamPlayer
@onready var top_hud_panel: Panel = $TopHudPanel
@onready var run_hud_panel: Panel = $RunHudPanel
@onready var bottom_hud_panel: Panel = $BottomHudPanel
@onready var fight_hud_panel: Panel = $FightHudPanel
@onready var wizard_commentary_panel: Panel = $WizardCommentaryPanel
@onready var wizard_commentary_label: Label = $WizardCommentary
@onready var intro_scrim: ColorRect = $BattleIntroOverlay/IntroScrim
@onready var intro_plate: Panel = $BattleIntroOverlay/IntroPlate
@onready var intro_title: Label = $BattleIntroOverlay/IntroTitle
@onready var intro_encounter: Label = $BattleIntroOverlay/IntroEncounter
@onready var units_layer: Node2D = $UnitsLayer
@onready var status_label: Label = $Status
@onready var fight_button: Button = $FightButton
@onready var restart_button: Button = $RestartButton
@onready var continue_button: Button = $ResultOverlay/ContinueButton
@onready var result_scrim: ColorRect = $ResultOverlay/ResultScrim
@onready var result_backdrop: Panel = $ResultOverlay/ResultBackdrop
@onready var result_label: Label = $ResultOverlay/Result
@onready var result_subtitle: Label = $ResultOverlay/ResultSubtitle
@onready var last_deal_price_label: Label = $ResultOverlay/LastDealPrice
@onready var last_deal_accept_button: Button = $ResultOverlay/LastDealAccept
@onready var last_deal_refuse_button: Button = $ResultOverlay/LastDealRefuse
@onready var placement_hint: Label = $PlacementHint
@onready var side_objective_panel: Panel = $SideObjectivePanel
@onready var side_objective_label: Label = $SideObjectivePanel/ObjectiveLabel
@onready var deployment_zone_a: Panel = $DeploymentZoneA
@onready var deployment_zone_b: Panel = $DeploymentZoneB
@onready var order_label: Label = $OrderLabel
@onready var assault_order_button: Button = $AssaultOrderButton
@onready var hunt_order_button: Button = $HuntOrderButton
@onready var formation_order_button: Button = $FormationOrderButton
@onready var sacrifice_order_button: Button = $SacrificeOrderButton
@onready var defiance_order_button: Button = $DefianceOrderButton
@onready var order_description_label: Label = $OrderDescription
@onready var target_preview_button: Button = $TargetPreviewButton

var encounter: EncounterData
var enemy_formation_variant := 0
var units: Array[BattleUnit] = []
var combat_started := false
var combat_live := false
const TEMPO := preload("res://scripts/battle/battle_tempo.gd")
var tempo: TEMPO
var battle_finished := false
var _result_save_pending := false
var _result_navigation_started := false
var _loot_settled := false
# D382 — only resources with a complete second-wave plan enter intermission.
var battle_wave_index := 1
## QA can compare the original art with the same battle setup.
var use_polished_enemy_art := true
var wave_intermission := false
var wave_briefing_elapsed := 0.0
var wave_preview_hover_order := ""

var boss_reinforcements_spawned := false
var tactical_order := TACTICAL_ORDER_ASSAULT
var wizard_critical_line_shown := false
var sacrifice_order_unlocked := false
var defiance_order_unlocked := false
var side_objective_id := ""
var side_objective_failed := false
var first_enemy_death_seen := false
var combat_elapsed := 0.0
var first_fall := ""
var first_fall_time := 0.0
var shepherd_whistle_controller: BoneShepherdWhistleController
var last_rite_controller: LastRiteController
var laboratory_hazards_controller: LaboratoryHazardController
var thread_tether_controller: ThreadTetherController
var black_crossing_surge_controller: BlackCrossingSurgeController
var black_lantern_light_controller: BlackLanternLightController
var court_verdict_controller: CourtVerdictController
var target_preview: BattleTargetPreview
var deployment_floor_markers: Node2D
@export var combat_planning_disabled := false
# Dev scene only. Ordinary battles retain their exact reward/Last Deal routes.
@export var isolated_encounter_review := false
var isolated_review_action_label := "К ОБЗОРУ"
var campaign_result_callback: Callable
var campaign_accept_callback: Callable
var combat_plan_controller: Node
var warden_intro: WARDEN_INTRO
const READABILITY := preload("res://scripts/battle/combat_readability_preview.gd")
var combat_readability_preview := false
var _readability_fx: READABILITY
var _ritual_stage: Node2D
const SWARM_STAGE := preload("res://scripts/battle/swarm_stage.gd")
var _swarm: SWARM_STAGE
var _timed_groups := false

func _ready() -> void:
	if not RunState.has_chosen_protagonist():
		SCENE_ROUTER.change_to(self, "res://scenes/class_select/class_select.tscn")
		return

	# The dev-only navigation layer must never intercept battle controls.
	# Mark actual battles even when nested in the Act II road or another QA scene.
	if get_tree().root.get_node_or_null("QAHubSession") != null:
		add_to_group("qa_toolbar_blocker")
	tempo = TEMPO.new()
	add_child(tempo)
	tempo.bind(self)
	_apply_ui_kit()
	fight_button.pressed.connect(_on_fight_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	last_deal_accept_button.pressed.connect(_on_last_deal_accept_pressed)
	last_deal_refuse_button.pressed.connect(_on_last_deal_refuse_pressed)
	assault_order_button.pressed.connect(_on_assault_order_pressed)
	hunt_order_button.pressed.connect(_on_hunt_order_pressed)
	formation_order_button.pressed.connect(_on_formation_order_pressed)
	sacrifice_order_button.pressed.connect(_on_sacrifice_order_pressed)
	defiance_order_button.pressed.connect(_on_defiance_order_pressed)
	target_preview_button.toggled.connect(_on_target_preview_toggled)
	# D301: all five real tactics already have an always-visible description
	# strip. Native Godot tooltips used to float over this strip and duplicate
	# the same text (confirmed on D300 user screenshot). Preview in-place.
	for entry in [
		[assault_order_button, TACTICAL_ORDER_ASSAULT],
		[hunt_order_button, TACTICAL_ORDER_HUNT],
		[formation_order_button, TACTICAL_ORDER_FORMATION],
		[sacrifice_order_button, TACTICAL_ORDER_SACRIFICE],
		[defiance_order_button, TACTICAL_ORDER_DEFIANCE]
	]:
		var tactic_button := entry[0] as Button
		var order_id: String = entry[1]
		tactic_button.tooltip_text = ""
		tactic_button.mouse_entered.connect(_on_tactic_preview_entered.bind(order_id))
		tactic_button.mouse_exited.connect(_on_tactic_preview_exited)
	sacrifice_order_unlocked = RunState.has_sacrifice_order_for_next_battle()
	defiance_order_unlocked = RunState.has_defiance_order_for_next_battle()
	_configure_tactical_order_buttons()
	# D295 user-approved minimal Gothic DS3: reflow all real unlocked order buttons.
	BATTLE_DS3_PASS.layout_tactics(self)
	restart_button.disabled = true
	continue_button.visible = false
	continue_button.disabled = true
	encounter = _load_selected_encounter()
	_setup_readability_preview()
	SoundDirector.set_location(SoundDirector.location_for_arena(encounter.arena_id))
	enemy_formation_variant = RunState.get_combat_formation_variant(
		_registered_encounter_id(), encounter.get_formation_count()
	)
	if battle_backdrop.has_method("set_arena_id"):
		battle_backdrop.call("set_arena_id", encounter.arena_id, encounter.encounter_id)
	if arena_visual.has_method("set_arena_id"):
		arena_visual.call("set_arena_id", encounter.arena_id, encounter.encounter_id)
	if arena_visual.has_method("set_boss_mode"):
		arena_visual.call("set_boss_mode", _is_boss_encounter())
	title_label.text = encounter.title.to_upper()
	HUD.fit_battle_title(title_label)
	deal_label.text = ("АКТ II · ЮЖНАЯ ДОРОГА" if campaign_result_callback.is_valid() else "АКТ II · ПРОБНЫЙ БОЙ") if isolated_encounter_review else RunState.get_progress_text()
	HUD.fit_battle_progress(deal_label)
	if encounter.encounter_id in ["bone_swarm", "bone_crush"]:
		_timed_groups = true
		_set_enemy_label("ВОЛНА 1 / 2" if encounter.encounter_id == "bone_swarm" else "ВОЛНА 1 / 3")
	elif encounter.arena_id == "act2_golden_harvest":
		_set_enemy_label("ВОЛНА I / II · ДЕЗЕРТИРЫ" if encounter.has_second_wave() else "ДЕЗЕРТИРЫ")
	elif _is_boss_encounter():
		_set_enemy_label("БОСС • ФАЗА I")
		title_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.42, 1.0))
	elif _is_death_wager_encounter():
		_set_enemy_label("СТАВКА")
	elif _is_elite_encounter():
		_set_enemy_label("ЭЛИТА")
	else:
		_set_enemy_label("ВОЛНА I / II" if encounter.has_second_wave() else "НЕЖИТЬ")
	result_scrim.visible = false
	result_backdrop.visible = false
	last_deal_price_label.visible = false
	last_deal_accept_button.visible = false
	last_deal_refuse_button.visible = false
	restart_button.visible = false
	wizard_commentary_panel.visible = false
	wizard_commentary_label.visible = false
	intro_scrim.visible = false
	intro_plate.visible = false
	intro_title.visible = false
	intro_encounter.visible = false
	_configure_side_objective()
	_spawn_encounter()
	if encounter.encounter_id == "bone_ritual":
		var qa_session := get_node_or_null("/root/QAHubSession")
		# Keep the regular QA card as the original control for visual comparisons.
		var qa_entry: Dictionary = qa_session.get("last_entry") if qa_session != null else {}
		var pilot: String = qa_entry.get("id", "")
		var knight_poses := qa_session == null or pilot == "combat25:bone_ritual" or pilot == "combat25:bone_ritual"
		var ranged_poses := knight_poses or pilot == "combat24:bone_ritual"
		var impacts := ranged_poses or pilot == "combat23:bone_ritual"
		if impacts or pilot == "combat22:bone_ritual":
			_ritual_stage = preload("res://scripts/battle/bone_ritual_stage.gd").new()
			_ritual_stage.mount(self, impacts, ranged_poses, knight_poses)
	elif encounter.encounter_id in ["ossuary_gate", "black_lantern_road", "death_wager"] and not has_node("/root/QAHubSession"):
		# Preserve the original F6 cards as controls. The stage changes draw positions only.
		_ritual_stage = preload("res://scripts/battle/bone_ritual_stage.gd").new()
		_ritual_stage.mount(self, true, true, true)
	if _is_boss_encounter():
		if RunState.last_deal_pending:
			# Continue directly to a saved defeat's choice.
			battle_backdrop.reveal_empty_warden_throne()
		else:
			warden_intro = WARDEN_INTRO.new()
			add_child(warden_intro)
			warden_intro.play(battle_backdrop)
			await warden_intro.finished
			warden_intro = null
	_setup_target_preview()
	_begin_preparation_phase()
	if not combat_planning_disabled:
		combat_plan_controller = CAMPAIGN_PLANNING.new()
		add_child(combat_plan_controller)
		combat_plan_controller.configure(self)
	if RunState.last_deal_pending:
		_finish_battle(false)

func _setup_target_preview() -> void:
	target_preview = TARGET_PREVIEW_SCRIPT.new() as BattleTargetPreview
	if target_preview == null:
		return
	units_layer.add_child(target_preview)
	_sync_target_preview_button()
	target_preview.set_active(RunState.battle_target_preview_enabled)


func _on_target_preview_toggled(enabled: bool) -> void:
	RunState.battle_target_preview_enabled = enabled
	_sync_target_preview_button()
	if target_preview != null and (not combat_started or wave_intermission) and not battle_finished:
		target_preview.set_active(enabled)


func _sync_target_preview_button() -> void:
	if target_preview_button == null:
		return
	target_preview_button.set_pressed_no_signal(RunState.battle_target_preview_enabled)
	target_preview_button.text = "ЦЕЛИ: ВКЛ" if RunState.battle_target_preview_enabled else "ЦЕЛИ: ВЫКЛ"
	target_preview_button.tooltip_text = (
		"Скрыть линии первых целей."
		if RunState.battle_target_preview_enabled
		else "Показать первые цели героев и врагов при текущей расстановке."
	)


func _apply_ui_kit() -> void:
	# Battle uses lighter modular chrome so the authored arena remains dominant.
	MISDEAL_UI_KIT.apply_battle_panel(top_hud_panel, MISDEAL_UI_KIT.BRONZE, 0.56)
	MISDEAL_UI_KIT.apply_battle_panel(run_hud_panel, MISDEAL_UI_KIT.GOLD, 0.60)
	MISDEAL_UI_KIT.apply_battle_panel(bottom_hud_panel, MISDEAL_UI_KIT.BRONZE, 0.74)
	MISDEAL_UI_KIT.apply_battle_panel(fight_hud_panel, MISDEAL_UI_KIT.EMBER, 0.78)
	MISDEAL_UI_KIT.apply_battle_panel(side_objective_panel, MISDEAL_UI_KIT.GOLD, 0.72)
	MISDEAL_UI_KIT.apply_battle_panel(wizard_commentary_panel, MISDEAL_UI_KIT.BRONZE, 0.68)
	MISDEAL_UI_KIT.apply_panel(result_backdrop, MISDEAL_UI_KIT.BRONZE, true)
	MISDEAL_UI_KIT.apply_title(title_label, MISDEAL_UI_KIT.GOLD)
	MISDEAL_UI_KIT.apply_subtitle(wizard_commentary_label, MISDEAL_UI_KIT.BRONZE)
	# DS Screen Pass keeps the modular islands and their existing geometry.
	# Only text contrast changes; tactical labels remain in their full forms.
	MISDEAL_UI_KIT.apply_screen_copy(order_description_label, MISDEAL_UI_KIT.TEXT_SECONDARY)
	MISDEAL_UI_KIT.apply_screen_copy(placement_hint, MISDEAL_UI_KIT.STEEL, true)
	MISDEAL_UI_KIT.apply_screen_copy(deal_label, MISDEAL_UI_KIT.TEXT_ON_DARK)
	MISDEAL_UI_KIT.apply_screen_copy(run_condition_label, MISDEAL_UI_KIT.TEXT_SECONDARY)
	MISDEAL_UI_KIT.apply_screen_copy(side_objective_label, MISDEAL_UI_KIT.TEXT_SECONDARY)

	for button in [assault_order_button, hunt_order_button, formation_order_button]:
		MISDEAL_UI_KIT.apply_battle_button(button, MISDEAL_UI_KIT.BRONZE)
	MISDEAL_UI_KIT.apply_battle_button(sacrifice_order_button, MISDEAL_UI_KIT.EMBER)
	MISDEAL_UI_KIT.apply_battle_button(defiance_order_button, MISDEAL_UI_KIT.STEEL)
	MISDEAL_UI_KIT.apply_battle_button(target_preview_button, MISDEAL_UI_KIT.STEEL)
	MISDEAL_UI_KIT.apply_battle_button(fight_button, MISDEAL_UI_KIT.EMBER, true)
	MISDEAL_UI_KIT.apply_battle_button(restart_button, MISDEAL_UI_KIT.STEEL)
	MISDEAL_UI_KIT.apply_battle_button(continue_button, MISDEAL_UI_KIT.GOLD, true)
	MISDEAL_UI_KIT.apply_action_button(last_deal_accept_button, MISDEAL_UI_KIT.EMBER, true)
	MISDEAL_UI_KIT.apply_action_button(last_deal_refuse_button, MISDEAL_UI_KIT.STEEL, false)
	MISDEAL_DS2_ROLLOUT.battle(self)
	# D291: opt-in smaller DS3 visual chrome, following the legacy DS2 pass.
	BATTLE_DS3_PASS.apply(self)


func _is_boss_encounter() -> bool:
	return encounter != null and encounter.encounter_id == "bone_warden"

func _is_elite_encounter() -> bool:
	return encounter != null and encounter.encounter_id == "crypt_guard"

func _is_death_wager_encounter() -> bool:
	return encounter != null and encounter.encounter_id == "death_wager"

# QA slot replacement keeps the original campaign identity for persistence.
func _registered_encounter_id() -> String:
	return encounter.encounter_id

func _load_selected_encounter() -> EncounterData:
	if not RunState.selected_encounter_path.is_empty():
		var loaded := load(RunState.selected_encounter_path)
		if loaded is EncounterData:
			return loaded as EncounterData

	push_warning("Could not load selected encounter, using Graveyard Ambush.")
	return DEFAULT_ENCOUNTER

var guard_fx: Node2D
var bones_fx: Node2D


func _spawn_encounter() -> void:
	var party_positions := _get_party_spawn_positions()
	for index in range(RunState.party_roles.size()):
		var role := RunState.party_roles[index]
		var hero_data := RunState.get_hero_unit_data(role)
		if hero_data == null:
			push_warning("Could not load party UnitData for role: %s" % role)
			continue

		var position_index: int = mini(index, party_positions.size() - 1)
		var spawn_position: Vector2 = party_positions[position_index]
		_spawn_unit(hero_data, 0, spawn_position)

	if RunState.has_jack_companion():
		for unit in units:
			if unit.visual_role == "ranger":
				_spawn_unit(preload("res://resources/units/jack.tres"), 0, unit.position + Vector2(85,35))
				break
		_separate_jack_from_heroes()

	var enemy_spawn_positions: PackedVector2Array = encounter.get_enemy_positions_for_formation(enemy_formation_variant)
	var enemy_count: int = mini(encounter.enemy_unit_paths.size(), enemy_spawn_positions.size())

	for index in range(enemy_count):
		var enemy_data := load(encounter.enemy_unit_paths[index]) as UnitData
		if enemy_data == null:
			push_warning("Could not load enemy UnitData: %s" % encounter.enemy_unit_paths[index])
			continue

		var enemy_name := enemy_data.unit_name
		if index < encounter.enemy_names.size() and not encounter.enemy_names[index].is_empty():
			enemy_name = encounter.enemy_names[index]

		_spawn_unit(enemy_data, 1, enemy_spawn_positions[index], enemy_name)

	_bind_wave_vfx()

	_setup_bellkeepers()
	_setup_bone_shepherd_whistle()
	_setup_funeral_procession_rite()
	_setup_defiled_laboratory_hazards()
	_setup_threadbare_theatre_tethers()
	_setup_black_crossing_surge()
	_setup_black_lantern_light()
	_setup_court_verdict()


# The first formation projects both enemy bells onto the same column.
# Present them in separate lanes during planning. Never move combat bodies.
var _bell_lanes: Dictionary = {}


func _setup_bellkeepers() -> void:
	if encounter.encounter_id != "last_bell":
		return
	for actor: BattleUnit in units:
		if actor.team != 1 or actor.visual_role != "grave_bellkeeper":
			continue
		actor.diagnostic_heal.connect(battle_backdrop.on_last_bell_heal)
		if enemy_formation_variant == 0:
			_bell_lanes[actor] = -71.0 if _bell_lanes.is_empty() else 71.0
	_project_bellkeepers()


func _project_bellkeepers() -> void:
	if _bell_lanes.is_empty():
		return
	for actor: BattleUnit in _bell_lanes:
		if not is_instance_valid(actor):
			continue
		var pose := actor.transform
		pose.origin += _bell_lane(actor)
		RenderingServer.canvas_item_set_transform(actor.get_canvas_item(), pose)
	if combat_elapsed >= 1.4:
		_bell_lanes.clear()


func _bell_lane(actor: BattleUnit) -> Vector2:
	var settle := 1.0 - smoothstep(0.0,1.4,combat_elapsed)
	return Vector2(float(_bell_lanes.get(actor,0.0)) * settle, 0.0)


func _setup_court_verdict() -> void:
	if encounter.encounter_id != "court_of_the_mute":
		return
	var scribe: BattleUnit = null
	var bailiffs: Array[BattleUnit] = []
	var heroes: Array[BattleUnit] = []
	var magistrate_count := 0
	for actor in units:
		if actor.team == 0:
			heroes.append(actor)
			continue
		match actor.visual_role:
			"mute_magistrate":
				magistrate_count += 1
			"ash_scrivener":
				scribe = actor
			"bone_bailiff":
				bailiffs.append(actor)
			_:
				push_error("D262 Court: unexpected enemy role " + actor.visual_role)
				return
	if magistrate_count != 1 or not is_instance_valid(scribe) or bailiffs.size() != 2 or heroes.is_empty():
		push_error("D262 Court: requires one Magistrate, one Scrivener, two Bailiffs and heroes.")
		return
	court_verdict_controller = COURT_VERDICT_SCRIPT.new() as CourtVerdictController
	units_layer.add_child(court_verdict_controller)
	court_verdict_controller.configure(scribe, bailiffs, heroes)
	battle_backdrop.bind_court(court_verdict_controller)


func _setup_black_lantern_light() -> void:
	# Card #38 is not in the live Act 1 card pool. All other encounters skip.
	if encounter.encounter_id != "black_lantern_road":
		return
	var expected_roles: Array[String] = [
		"extinguished_guide", "lantern_bearer", "road_sentinel",
		"oil_acolyte", "lantern_archer"
	]
	var actual_roles: Array[String] = []
	for unit in units:
		if unit.team == 1:
			actual_roles.append(unit.visual_role)
	expected_roles.sort()
	actual_roles.sort()
	if actual_roles != expected_roles:
		push_error("Black Lantern Road: original five-role roster required for light.")
		return
	black_lantern_light_controller = BLACK_LANTERN_LIGHT_SCRIPT.new() as BlackLanternLightController
	units_layer.add_child(black_lantern_light_controller)
	black_lantern_light_controller.configure(units)


func _setup_black_crossing_surge() -> void:
	if encounter.encounter_id != "black_crossing":
		return
	var ferrymen := 0
	var drowned := 0
	for unit in units:
		if unit.team != 1:
			continue
		if unit.visual_role == "drowned_ferryman":
			ferrymen += 1
		elif unit.visual_role == "drowned_hand":
			drowned += 1
	if ferrymen != 1 or drowned != 2:
		push_error("Black Crossing needs exactly one new Ferryman and two Drowned.")
		return
	black_crossing_surge_controller = BLACK_CROSSING_SURGE_SCRIPT.new() as BlackCrossingSurgeController
	units_layer.add_child(black_crossing_surge_controller)
	black_crossing_surge_controller.configure(units)


func _setup_threadbare_theatre_tethers() -> void:
	if encounter.encounter_id != "threadbare_theatre":
		return
	var master: BattleUnit
	var puppets: Array[BattleUnit] = []
	for unit in units:
		if unit.team != 1:
			continue
		if unit.visual_role == "threadbare_puppeteer":
			master = unit
		elif unit.visual_role == "bone_marionette":
			puppets.append(unit)
	if master == null or puppets.size() != 2:
		push_error("Threadbare Theatre requires the original 1 skeletal puppeteer + 2 bone marionettes.")
		return
	thread_tether_controller = THREAD_TETHER_SCRIPT.new() as ThreadTetherController
	units_layer.add_child(thread_tether_controller)
	thread_tether_controller.configure(master, puppets)
	thread_tether_controller.bind_stage(battle_backdrop.theatre_loft, enemy_formation_variant)


func _setup_funeral_procession_rite() -> void:
	if encounter.encounter_id != "funeral_procession":
		return
	var priest: BattleUnit
	var bearers: Array[BattleUnit] = []
	for unit in units:
		if unit.team != 1:
			continue
		if unit.visual_role == "funeral_priest":
			priest = unit
		elif unit.visual_role == "pallbearer":
			bearers.append(unit)
	if priest == null or bearers.size() != 2:
		push_error("Funeral Procession requires one original priest and two pallbearers.")
		return
	last_rite_controller = LAST_RITE_SCRIPT.new() as LastRiteController
	units_layer.add_child(last_rite_controller)
	last_rite_controller.configure(priest, bearers, LAST_RITE_DATA)
	battle_backdrop.bind_procession(last_rite_controller)


func _setup_defiled_laboratory_hazards() -> void:
	if encounter.encounter_id != "defiled_laboratory":
		return
	var alchemist: BattleUnit
	var homunculi: Array[BattleUnit] = []
	for unit in units:
		if unit.team != 1:
			continue
		if unit.visual_role == "plague_alchemist":
			alchemist = unit
		elif unit.visual_role == "unstable_homunculus":
			homunculi.append(unit)
	if alchemist == null or homunculi.size() != 2:
		push_error("Defiled Laboratory expects original alchemist + two homunculi.")
		return
	laboratory_hazards_controller = LABORATORY_HAZARDS_SCRIPT.new() as LaboratoryHazardController
	units_layer.add_child(laboratory_hazards_controller)
	laboratory_hazards_controller.configure(alchemist, homunculi, units)
	battle_backdrop.bind_laboratory(laboratory_hazards_controller)


func _setup_bone_shepherd_whistle() -> void:
	if encounter.encounter_id != "bone_shepherd":
		return
	var shepherd: BattleUnit
	var lambs: Array[BattleUnit] = []
	for unit in units:
		if unit.team != 1:
			continue
		if unit.visual_role == "bone_shepherd":
			shepherd = unit
		elif unit.visual_role == "ossuary_lamb":
			lambs.append(unit)
	if shepherd == null or lambs.size() != 2:
		push_error("Bone Shepherd encounter must contain 1 unique leader + 2 unique lambs.")
		return
	shepherd_whistle_controller = SHEPHERD_WHISTLE_SCRIPT.new() as BoneShepherdWhistleController
	units_layer.add_child(shepherd_whistle_controller)
	shepherd_whistle_controller.configure(shepherd, lambs, SHEPHERD_WHISTLE_DATA)
	battle_backdrop.bind_shepherd(shepherd_whistle_controller)


func _get_party_spawn_positions() -> Array[Vector2]:
	# Positions are in the original encounter coordinate space and are
	# reprojected onto the walkable floor in _spawn_unit. Wider staggering
	# prevents the enlarged pixel-art silhouettes from merging at 1280x720.
	match encounter.encounter_id:
		"threadbare_theatre":
			# Keep the first actor in front of open stage, not on the painted ladder.
			match RunState.get_party_size():
				1:
					return [Vector2(300, 245)]
				2:
					return [Vector2(255, 240), Vector2(435, 340)]
				_:
					return [Vector2(255, 240), Vector2(335, 280), Vector2(490, 370)]
		"gallows_volley", "grave_crossfire", "firing_square":
			match RunState.get_party_size():
				1:
					return [Vector2(290, 305)]
				2:
					return [Vector2(205, 245), Vector2(425, 365)]
				_:
					return [Vector2(185, 225), Vector2(330, 305), Vector2(480, 385)]
		"bone_crush", "bone_swarm":
			match RunState.get_party_size():
				1:
					return [Vector2(275, 220)]
				2:
					return [Vector2(205, 165), Vector2(435, 335)]
				_:
					return [Vector2(210, 165), Vector2(340, 335), Vector2(500, 365)]
		"ossuary_gate", "last_bell", "bone_ritual":
			match RunState.get_party_size():
				1:
					return [Vector2(220, 245)]
				2:
					return [Vector2(205, 190), Vector2(445, 325)]
				_:
					return [Vector2(190, 175), Vector2(285, 365), Vector2(445, 260)]
		"bone_warden":
			match RunState.get_party_size():
				1:
					return [Vector2(300, 245)]
				2:
					# A knight-led duo must not put the ranged hero ahead
					# merely because the protagonist occupies party slot 0.
					# Source depths project onto the existing floor.
					if "knight" in RunState.party_roles:
						var positions: Array[Vector2] = []
						for role in RunState.party_roles:
							positions.append(Vector2(520, 280) if role == "knight" else Vector2(375, 142))
						return positions
					return [Vector2(205, 190), Vector2(445, 350)]
				_:
					var formation: Array[Vector2] = [Vector2(190, 175), Vector2(340, 265), Vector2(500, 350)]
					# Cover rescue scars without swapping the two ranged lanes
					# or changing the party order used by the rest of the run.
					if not RunState.rescue_scar_roles.is_empty() and "knight" in RunState.party_roles:
						var front: Vector2 = formation.pop_back()
						formation.insert(RunState.party_roles.find("knight"), front)
					return formation
		_:
			match RunState.get_party_size():
				1:
					return [Vector2(300, 245)]
				2:
					return [Vector2(200, 205), Vector2(435, 340)]
				_:
					return [Vector2(185, 195), Vector2(335, 280), Vector2(490, 370)]


func _get_placement_regions() -> Array[Rect2]:
	match encounter.encounter_id:
		"court_of_the_mute":
			return [COURT_FLOOR.PLACEMENT_BOUNDS]
		"black_crossing":
			return [BLACK_CROSSING_FLOOR.PLACEMENT_BOUNDS]
		"gallows_volley", "grave_crossfire", "firing_square":
			return [Rect2(Vector2(145, 305), Vector2(385, 122))]
		"bone_crush", "bone_swarm":
			return [
				Rect2(Vector2(145, 303), Vector2(400, 62)),
				Rect2(Vector2(145, 371), Vector2(400, 62))
			]
		"ossuary_gate", "last_bell", "bone_ritual":
			return [
				Rect2(Vector2(150, 306), Vector2(163, 123)),
				Rect2(Vector2(355, 306), Vector2(163, 123))
			]
		"bone_warden":
			return [Rect2(Vector2(155, 304), Vector2(405, 124))]
		_:
			return [PLAYER_PLACEMENT_BOUNDS]


func _configure_deployment_zones(regions: Array[Rect2]) -> void:
	# The old panels suggested larger areas than the actual floor. The new
	# overlay consumes exactly the same regions as BattleUnit dragging.
	deployment_zone_a.visible = false
	deployment_zone_b.visible = false
	if deployment_floor_markers == null:
		deployment_floor_markers = DEPLOYMENT_FLOOR_SCRIPT.new() as Node2D
		units_layer.add_child(deployment_floor_markers)
		units_layer.move_child(deployment_floor_markers, 0)
	deployment_floor_markers.call("set_regions", regions)


func _get_placement_hint_text() -> String:
	match encounter.encounter_id:
		"black_crossing":
			return "РАССТАНОВКА: ТОЛЬКО ЦЕЛЫЙ НАСТИЛ — СЛЕДИТЕ ЗА ПРИБОЕМ"
		"gallows_volley", "grave_crossfire", "firing_square":
			return "РАССТАНОВКА: ГЛУБОКАЯ ЛИНИЯ — разнесите героев по вертикали"
		"bone_crush", "bone_swarm":
			return "РАССТАНОВКА: ДВЕ ПОЛОСЫ — решите, как разделить отряд"
		"ossuary_gate", "last_bell", "bone_ritual":
			return "РАССТАНОВКА: ДВА КАРМАНА — центр закрыт"
		"bone_warden":
			return "РАССТАНОВКА: ТЕСНЫЙ КРУГ — не подарите боссу удобный AOE"
		_:
			return "ПЕРЕТАСКИВАЙТЕ ГЕРОЕВ ДЛЯ РАССТАНОВКИ"

func _spawn_unit(
	data: UnitData,
	team: int,
	spawn_position: Vector2,
	name_override: String = ""
) -> void:
	var unit := UNIT_SCENE.instantiate() as BattleUnit
	unit.use_polished_enemy_art = use_polished_enemy_art
	unit.configure(data, team, _project_spawn_on_floor(spawn_position, team), name_override)
	unit.set_arena_presentation(encounter.arena_id)

	if team == 0 and unit.visual_role != "jack":
		var stats := RunState.get_effective_hero_stats(unit.visual_role)
		unit.max_hp = stats.hp
		unit.damage = stats.damage
		unit.attack_interval = stats.attack_interval
		unit.attack_range = stats.attack_range
		unit.minimum_range = stats.minimum_range
		unit.splash_radius = stats.splash_radius
		unit.splash_damage_multiplier = stats.splash_damage
		unit.move_speed = stats.move_speed
		unit.relic_effects = RunState.get_relic_effects(unit.visual_role)
		unit.can_receive_relic_cover = RunState.has_artifact("shieldbond")
		if unit.visual_role == RunState.protagonist_role:
			unit.starting_style = RunState.starting_style
	elif team == 1:
		if _timed_groups:
			SWARM_STAGE.tune_enemy(unit, encounter.encounter_id)
		unit.max_hp *= RunState.get_enemy_hp_multiplier()
		unit.damage *= RunState.get_enemy_damage_multiplier()
		unit.support_heal_amount *= RunState.get_enemy_hp_multiplier()

	if team == 0:
		# Fixed pet stats, ordinary orders: no hero compensation/upgrades/relics.
		unit.set_meta("order_base_damage", unit.damage)
		unit.set_meta("order_base_attack_interval", unit.attack_interval)
		unit.set_tactical_order(tactical_order)

	unit.set_combat_bounds(_get_combat_bounds())
	unit.died.connect(_on_unit_died)
	if team == 1 and encounter.encounter_id == "grave_bell" and unit.visual_role == "grave_bellkeeper":
		unit.diagnostic_heal.connect(battle_backdrop.on_grave_bell_heal)
	if team == 1 and encounter.encounter_id == "ossuary_gate" and unit.visual_role == "grave_bellkeeper":
		unit.diagnostic_heal.connect(battle_backdrop.on_ossuary_heal)
	if team == 1 and encounter.encounter_id == "firing_square" and unit.visual_role == "bone_archer":
		unit.diagnostic_attack.connect(battle_backdrop.on_square_release)
	if team == 1 and encounter.encounter_id == "graveyard_ambush" and unit.visual_role == "bone_archer":
		unit.diagnostic_attack.connect(battle_backdrop.on_ambush_shot)
	if team == 1 and encounter.encounter_id == "gallows_volley" and unit.visual_role == "bone_archer":
		unit.diagnostic_attack.connect(battle_backdrop.on_gallows_shot)
	if team == 1 and encounter.encounter_id == "crypt_guard" and unit.visual_role == "crypt_guard":
		unit.diagnostic_attack.connect(battle_backdrop.on_guard_impact)
	unit.health_critical.connect(_on_unit_health_critical)
	unit.placement_rejected.connect(_on_placement_rejected)
	if unit.is_boss:
		unit.boss_enraged.connect(_on_boss_enraged)
	if team == 0 and unit.visual_role == "knight" and encounter.encounter_id in COMBAT_VFX_ARENAS:
		unit.knight_contact = BattleUnit.KNIGHT_CONTACT.new()
		units_layer.add_child(unit.knight_contact)
	units_layer.add_child(unit)
	# _ready selects the atlas. Keep the original effects for fallback artwork.
	if team == 0 and unit.visual_role == "ranger" and encounter.encounter_id in COMBAT_VFX_ARENAS \
			and BattleUnit.ANIMATION_LIBRARY.is_live_c3_hero_frames(unit.visual_role, unit.sprite_frames):
		unit.ranger_fx = BattleUnit.RANGER_ARROW.new()
		units_layer.add_child(unit.ranger_fx)
	elif team == 0 and unit.visual_role == "mage" and encounter.encounter_id in COMBAT_VFX_ARENAS \
			and BattleUnit.ANIMATION_LIBRARY.is_live_c3_hero_frames(unit.visual_role, unit.sprite_frames):
		unit.mage_fx = BattleUnit.MAGE_SPELL.new()
		units_layer.add_child(unit.mage_fx)
	units.append(unit)
	if team == 0 and unit.visual_role != "jack":
		unit.hp = RunState.get_hero_current_hp(unit.visual_role)
		unit.health_bar.value = unit.hp

	if combat_started and combat_live:
		tempo.register_actor(unit)
		unit.start_combat()
		if team == 1 and (RunState.has_active_card() or campaign_result_callback.is_valid()):
			var arrival: Array[String] = [ARCHIVE.enemy_resource_id(data)]
			ARCHIVE.instance().record_enemies(arrival, preload("res://scripts/memory/memory_profile.gd").instance().run_uid)


func _bind_wave_vfx() -> void:
	if encounter.encounter_id not in COMBAT_VFX_ARENAS:
		return
	# A mixed wave needs both listeners. Defeated units stay in the battle roster.
	var live: Array[BattleUnit] = []
	var has_guard := false
	var has_bones := false
	for actor: BattleUnit in units:
		if not actor.alive:
			continue
		live.append(actor)
		if actor.team == 1:
			match actor.visual_role:
				"crypt_guard": has_guard = true
				"skeleton", "bone_archer": has_bones = true
	if has_guard:
		var guard := preload("res://scripts/battle/crypt_guard_vfx.gd").new()
		units_layer.add_child(guard)
		guard.bind(live)
		guard_fx = guard
	if has_bones:
		var bones := preload("res://scripts/battle/iron_wall_bones_vfx.gd").new()
		units_layer.add_child(bones)
		bones.bind(live)
		bones_fx = bones


func _archive_enemy_roster() -> void:
	if not (RunState.has_active_card() or campaign_result_callback.is_valid()):
		return
	var ids: Array[String] = []
	for unit in units:
		if unit.team == 1 and unit.alive:
			ids.append(ARCHIVE.enemy_resource_id(unit.unit_data))
	ARCHIVE.instance().record_enemies(ids, preload("res://scripts/memory/memory_profile.gd").instance().run_uid)

func _project_spawn_on_floor(source_position: Vector2, team: int = -1) -> Vector2:
	# Encounter Resources authored for the older high/back-wall planes keep
	# their order and horizontal strategy. Only remap depth into walkable stone.
	var bounds := _get_combat_bounds()
	var depth := clampf((source_position.y - 130.0) / 275.0, 0.0, 1.0)
	if encounter != null and encounter.encounter_id == "court_of_the_mute":
		# The center HUD constrains the player start. The four enemy slots
		# are on the right, so they can occupy two depths on the same terrace.
		return COURT_FLOOR.project_spawn(source_position, team)
	return Vector2(
		source_position.x,
		lerpf(bounds.position.y + 32.0, bounds.end.y - 32.0, depth)
	)


# Round a live countdown up so a still available objective never reads zero.
func _objective_seconds(left: float) -> String:
	var tenths := maxi(1, ceili(left * 10.0 - 0.00001)) if left > 0.0 else 0
	return ("%.1f" % (tenths / 10.0)).replace(".", ",")


# Small floor-level cues use existing timers and actual linked actors.
# No extra status text, hit feedback or simulation state.
func _support_ellipse(rx: float, ry: float, fraction: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	if fraction <= 0.0:
		return points
	var steps := maxi(2, ceili(48.0 * fraction))
	for i in range(steps + 1):
		var angle := -PI / 2.0 + TAU * fraction * float(i) / float(steps)
		points.append(Vector2(cos(angle) * rx, sin(angle) * ry))
	return points


func _get_combat_bounds() -> Rect2:
	if encounter != null:
		match encounter.encounter_id:
			"court_of_the_mute":
				# Only lower floor; the throne, bench and steps are scenery.
				return COURT_FLOOR.COMBAT_BOUNDS
			"black_crossing":
				# Intact central deck only: prevents standing on the snapped
				# foreground beams even when AI pursues a target or waves push.
				return BLACK_CROSSING_FLOOR.COMBAT_BOUNDS
			"gallows_volley", "grave_crossfire", "firing_square":
				return GALLOWS_VOLLEY_COMBAT_BOUNDS
			"bone_crush", "bone_swarm":
				return BONE_CRUSH_COMBAT_BOUNDS
	return COMBAT_BOUNDS


func _configure_side_objective() -> void:
	side_objective_id = ""
	side_objective_failed = false
	first_enemy_death_seen = false
	combat_elapsed = 0.0
	side_objective_panel.visible = false

	match encounter.encounter_id:
		"grave_bell":
			side_objective_id = "bell_first"
			side_objective_label.text = "УСЛОВИЕ ВОЛШЕБНИКА\nЗвонарь должен пасть первым • +%d золота" % SIDE_OBJECTIVE_GOLD
		"gallows_volley":
			side_objective_id = "no_critical"
			side_objective_label.text = "УСЛОВИЕ ВОЛШЕБНИКА\nНикто не ниже 25%% HP • +%d золота" % SIDE_OBJECTIVE_GOLD
		"bone_crush":
			side_objective_id = "fast_crush"
			side_objective_label.text = "УСЛОВИЕ ВОЛШЕБНИКА\nПобедить за %.0f сек • +%d золота" % [BONE_CRUSH_TIME_LIMIT, SIDE_OBJECTIVE_GOLD]

	side_objective_panel.visible = not side_objective_id.is_empty()
	BATTLE_DS3_PASS.sync_side_objective(self)

func _fail_side_objective(message: String) -> void:
	if side_objective_failed:
		return
	side_objective_failed = true
	side_objective_label.text = message
	side_objective_label.add_theme_color_override("font_color", Color(0.82, 0.38, 0.30, 1.0))
	BATTLE_DS3_PASS.sync_side_objective(self)

func _claim_side_objective_reward() -> String:
	if side_objective_id.is_empty() or side_objective_failed:
		return ""

	if side_objective_id == "bell_first" and not first_enemy_death_seen:
		return ""
	if side_objective_id == "fast_crush" and combat_elapsed > BONE_CRUSH_TIME_LIMIT:
		return ""

	RunState.gold += SIDE_OBJECTIVE_GOLD
	return "УСЛОВИЕ ВОЛШЕБНИКА выполнено: +%d золота." % SIDE_OBJECTIVE_GOLD


func _set_status(message: String) -> void:
	status_label.text = message
	HUD.fit_battle_status(status_label)


func _begin_preparation_phase() -> void:
	if encounter.has_second_wave():
		_set_status(encounter.wave_one_status)
	elif _is_boss_encounter():
		_set_status("НАДЗИРАТЕЛЬ — удары по площади. На 50% HP: ярость и подкрепление.")
		var verdict := RunState.get_act1_reckoning_label()
		if not verdict.is_empty():
			_set_status(status_label.text + " ПРИГОВОР: %s." % verdict)
	elif _is_death_wager_encounter():
		_set_status("СТАВКА НА СМЕРТЬ — 5 врагов. Страж держит центр; лучники — главная угроза.")
	elif _is_elite_encounter():
		_set_status("ЭЛИТА — страж бьёт по площади. Разведите героев и не стойте плотной группой.")
	elif encounter.encounter_id == "grave_bell":
		_set_status("МОГИЛЬНЫЙ ЗВОН — звонарь лечит нежить. «ОХОТА» помогает быстрее добраться до поддержки.")
	elif encounter.encounter_id == "funeral_procession":
		_set_status("ПОГРЕБАЛЬНАЯ ПРОЦЕССИЯ — жрец готовит «Последний обряд». Пока он жив, павший гробоносец может подняться ещё раз. Прервите ритуал!")
	elif encounter.encounter_id == "bone_crush":
		_set_status("Три пары. Подкрепления выйдут через 3 и 6 секунд.")
	elif encounter.encounter_id == "ossuary_gate":
		_set_status("ВРАТА ОССУАРИЯ — ДВА КАРМАНА РАССТАНОВКИ. Страж впереди, звонарь лечит.")
	elif encounter.encounter_id == "gallows_volley":
		_set_status("ЗАЛП С ВИСЕЛИЦЫ — ГЛУБОКАЯ ЛИНИЯ. Разведите героев по высоте против двух лучников.")
	elif encounter.encounter_id == "bone_swarm":
		_set_status("Две тройки. Вторая выйдет через 3 секунды.")
	elif encounter.encounter_id == "grave_crossfire":
		_set_status("МОГИЛЬНЫЙ ПЕРЕКРЁСТОК — два лучника держат разные углы. Не собирайте отряд в одну точку.")
	elif encounter.encounter_id == "iron_wall":
		_set_status("ЖЕЛЕЗНАЯ СТЕНА — часовые держат узкий проход. Приказ «ОХОТА» помогает добраться до стрелков.")
	elif encounter.encounter_id == "last_bell":
		_set_status("ПОСЛЕДНИЙ ЗВОН — звонари лечат друг друга. Сначала налётчики, затем звонари.")
	elif encounter.encounter_id == "firing_square":
		_set_status("РАССТРЕЛЬНАЯ ПЛОЩАДЬ — часовой прикрывает дальних стрелков. Разведите героев по полу.")
	elif encounter.encounter_id == "bone_ritual":
		_set_status("КОСТЯНОЙ РИТУАЛ — часовой, лечение и быстрый натиск одновременно. Выберите главную угрозу до старта.")
	else:
		_set_status("ПОДГОТОВКА — расставьте героев, выберите приказ и запускайте бой.")

	_set_status(HUD.strip_duplicate_prefix(status_label.text, encounter.title))
	var placement_regions: Array[Rect2] = _get_placement_regions()
	_configure_deployment_zones(placement_regions)
	run_condition_label.text = _build_battle_condition_text()
	# D297: compact presentation only. Complete authentic modifiers stay in tooltip.
	BATTLE_DS3_PASS.present_run_conditions(self)
	run_condition_label.visible = not run_condition_label.text.is_empty()
	HUD.refresh_battle_context(self)
	var authored_hint: String = encounter.get_formation_hint(enemy_formation_variant)
	placement_hint.text = authored_hint if not authored_hint.is_empty() else _get_placement_hint_text()
	placement_hint.visible = true
	side_objective_panel.visible = not side_objective_id.is_empty()
	BATTLE_DS3_PASS.position_side_objective(self, false)
	# D298: avoid the live side objective and keep hero feet unobscured.
	BATTLE_DS3_PASS.position_placement_hint(self)

	for unit in units:
		if unit.team == 0:
			unit.enable_placement_regions(placement_regions)

	_select_tactical_order(tactical_order, false)
	target_preview_button.visible = true
	_sync_target_preview_button()
	if target_preview != null:
		target_preview.set_active(RunState.battle_target_preview_enabled)

func _on_assault_order_pressed() -> void:
	_select_tactical_order(TACTICAL_ORDER_ASSAULT)

func _on_hunt_order_pressed() -> void:
	_select_tactical_order(TACTICAL_ORDER_HUNT)

func _on_formation_order_pressed() -> void:
	_select_tactical_order(TACTICAL_ORDER_FORMATION)

func _on_sacrifice_order_pressed() -> void:
	if not sacrifice_order_unlocked:
		return
	_select_tactical_order(TACTICAL_ORDER_SACRIFICE)



func _on_defiance_order_pressed() -> void:
	if not defiance_order_unlocked:
		return
	_select_tactical_order(TACTICAL_ORDER_DEFIANCE)

func _select_tactical_order(order_id: String, announce: bool = true) -> void:
	if (combat_started and not wave_intermission) or battle_finished:
		return
	if order_id == TACTICAL_ORDER_SACRIFICE and not sacrifice_order_unlocked:
		return
	if order_id == TACTICAL_ORDER_DEFIANCE and not defiance_order_unlocked:
		return

	tactical_order = order_id
	assault_order_button.button_pressed = tactical_order == TACTICAL_ORDER_ASSAULT
	hunt_order_button.button_pressed = tactical_order == TACTICAL_ORDER_HUNT
	formation_order_button.button_pressed = tactical_order == TACTICAL_ORDER_FORMATION
	sacrifice_order_button.button_pressed = tactical_order == TACTICAL_ORDER_SACRIFICE
	defiance_order_button.button_pressed = tactical_order == TACTICAL_ORDER_DEFIANCE
	# Shared visual selection, without modifying the existing toggle/AI logic.
	for choice in [
		[assault_order_button, TACTICAL_ORDER_ASSAULT, MISDEAL_UI_KIT.BRONZE],
		[hunt_order_button, TACTICAL_ORDER_HUNT, MISDEAL_UI_KIT.BRONZE],
		[formation_order_button, TACTICAL_ORDER_FORMATION, MISDEAL_UI_KIT.BRONZE],
		[sacrifice_order_button, TACTICAL_ORDER_SACRIFICE, MISDEAL_UI_KIT.EMBER],
		[defiance_order_button, TACTICAL_ORDER_DEFIANCE, MISDEAL_UI_KIT.STEEL]
	]:
		var choice_button := choice[0] as Button
		var choice_order: String = choice[1]
		var choice_accent: Color = choice[2]
		MISDEAL_UI_KIT.apply_battle_order_choice(choice_button, tactical_order == choice_order, choice_accent)
		# Reapply DS3 selected/hover visuals after each real tactic change.
		BATTLE_DS3_PASS.style_tactic(choice_button, tactical_order == choice_order, BATTLE_DS3_PASS._accent_for(choice_button.name))
	wave_preview_hover_order = ""
	_refresh_wave_briefing()
	_apply_tactical_order_stats()

	for unit in units:
		if unit.team == 0:
			unit.set_tactical_order(tactical_order)

	if announce:
		if tactical_order == TACTICAL_ORDER_SACRIFICE:
			order_description_label.modulate = Color(1.0, 0.50, 0.32, 1.0)
		elif tactical_order == TACTICAL_ORDER_DEFIANCE:
			order_description_label.modulate = Color(0.48, 0.78, 1.0, 1.0)
		else:
			order_description_label.modulate = Color(1.0, 0.88, 0.66, 1.0)
		_play_battle_audio("order")

# D301: hovering an UNSELECTED tactic previews only its description.
# Nothing about combat order, stats, unlocks or the selected button changes.
# The same text strip owns the preview, so no native tooltip overlaps the HUD.
func _on_tactic_preview_entered(order_id: String) -> void:
	if (combat_started and not wave_intermission) or battle_finished or order_id == tactical_order:
		return
	wave_preview_hover_order = order_id if wave_intermission else ""
	order_description_label.text = "ПРОСМОТР: " + _get_tactical_order_description(order_id)
	if wave_intermission:
		_refresh_wave_briefing()


func _on_tactic_preview_exited() -> void:
	if (combat_started and not wave_intermission) or battle_finished:
		return
	wave_preview_hover_order = ""
	_refresh_wave_briefing()


func _get_tactical_order_description(order_id: String) -> String:
	match order_id:
		TACTICAL_ORDER_HUNT:
			return "ОХОТА — сначала поддержка и дальние враги."
		TACTICAL_ORDER_FORMATION:
			if RunState.get_party_size() == 1:
				return "СТРОЙ — в одиночку -10% входящего урона."
			return "СТРОЙ — фокус угрозы рядом с самым уязвимым союзником."
		TACTICAL_ORDER_SACRIFICE:
			return "ЖЕРТВА — +40% урона, +20% скорость атак, -2% макс. HP/сек."
		TACTICAL_ORDER_DEFIANCE:
			return "НЕПОВИНОВЕНИЕ — -20% входящего урона, но -15% собственного."
		_:
			return "НАТИСК — ближайшая цель, +15% скорость движения."

# D384: Concise, read-only projection of the *real enemy AI's* opening
# nearest-target choice. Enemy _find_nearest_enemy() evaluates squared
# distance; Battle's _project_spawn_on_floor() maps the same authored wave
# positions as the real second-wave spawn. Moving a hero therefore changes
# this text without creating targeting rays or changing combat outcomes.
func _nearest_hero_to_second_wave_spawn(spawn_index: int) -> BattleUnit:
	if encounter == null or not encounter.has_second_wave():
		return null
	if spawn_index < 0 or spawn_index >= encounter.second_wave_positions.size():
		return null
	var spawn_point := _project_spawn_on_floor(encounter.second_wave_positions[spawn_index], 1)
	var nearest: BattleUnit = null
	var nearest_distance := INF
	for candidate in units:
		if candidate.team != 0 or not candidate.alive:
			continue
		var distance := spawn_point.distance_squared_to(candidate.position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = candidate
	return nearest


func _get_wave_target_readout() -> String:
	if not wave_intermission or encounter == null or not encounter.has_second_wave():
		return ""
	var first := _nearest_hero_to_second_wave_spawn(0)
	var second := _nearest_hero_to_second_wave_spawn(1)
	if first == null or second == null:
		return ""
	match encounter.encounter_id:
		"firing_square":
			return "ПЕРВЫЕ ЦЕЛИ: слева — %s · справа — %s" % [first.display_name, second.display_name]
		"iron_wall":
			return "ПЕРВЫЕ ЦЕЛИ: стрелок — %s · пехотинец — %s" % [first.display_name, second.display_name]
		_:
			return "ПЕРВЫЕ ЦЕЛИ: I — %s · II — %s" % [first.display_name, second.display_name]


func _refresh_wave_briefing() -> void:
	if order_description_label == null:
		return
	# Keep this existing DS3 plate to one row; a second row spills across
	# the painted bottom border. Show actionable targeting, not both rows.
	var description := _get_tactical_order_description(tactical_order)
	if wave_intermission:
		if not wave_preview_hover_order.is_empty():
			description = "ПРОСМОТР: " + _get_tactical_order_description(wave_preview_hover_order)
		else:
			var prediction := _get_wave_target_readout()
			if not prediction.is_empty():
				description = prediction
	if order_description_label.text != description:
		order_description_label.text = description

func _configure_tactical_order_buttons() -> void:
	sacrifice_order_button.visible = sacrifice_order_unlocked
	defiance_order_button.visible = defiance_order_unlocked

	var buttons: Array[Button] = [
		assault_order_button,
		hunt_order_button,
		formation_order_button
	]
	if sacrifice_order_unlocked:
		buttons.append(sacrifice_order_button)
	if defiance_order_unlocked:
		buttons.append(defiance_order_button)

	# Fill the tactical island with what is actually available. Three orders no
	# longer sit in a dead five-slot grid; four/five-order states redistribute
	# the same width while preserving full labels.
	var start_x := 40.0
	var end_x := 628.0
	var gap := 8.0
	var button_width := (end_x - start_x - gap * float(buttons.size() - 1)) / float(buttons.size())
	for index in range(buttons.size()):
		var button: Button = buttons[index]
		button.position = Vector2(start_x + float(index) * (button_width + gap), 610.0)
		button.size = Vector2(button_width, 38.0)
		if buttons.size() >= 5 and button == defiance_order_button:
			button.add_theme_font_size_override("font_size", 9)
		elif buttons.size() >= 5:
			button.add_theme_font_size_override("font_size", 10)
		elif buttons.size() == 4:
			button.add_theme_font_size_override("font_size", 11)
		else:
			button.add_theme_font_size_override("font_size", 12)


func _apply_tactical_order_stats() -> void:
	for unit in units:
		if unit.team != 0:
			continue
		var base_damage: float = float(unit.get_meta("order_base_damage", unit.damage))
		var base_interval: float = float(unit.get_meta("order_base_attack_interval", unit.attack_interval))
		unit.damage = base_damage
		unit.attack_interval = base_interval
		unit.damage_taken_multiplier = 1.0
		# Without allies, FORMATION and ASSAULT pick the same nearest foe.
		# This defensive tradeoff keeps the solo choice meaningful without
		# modifying the baseline solo/duo/trio pressure multipliers.
		if tactical_order == TACTICAL_ORDER_FORMATION and RunState.get_party_size() == 1:
			unit.damage_taken_multiplier = SOLO_FORMATION_INCOMING_DAMAGE_MULTIPLIER
		if tactical_order == TACTICAL_ORDER_SACRIFICE:
			unit.damage = maxf(1.0, base_damage * SACRIFICE_DAMAGE_MULTIPLIER)
			unit.attack_interval = maxf(0.2, base_interval / SACRIFICE_ATTACK_SPEED_MULTIPLIER)
		elif tactical_order == TACTICAL_ORDER_DEFIANCE:
			unit.damage = maxf(1.0, base_damage * DEFIANCE_DAMAGE_MULTIPLIER)
			unit.damage_taken_multiplier = DEFIANCE_INCOMING_DAMAGE_MULTIPLIER

func _build_battle_condition_text() -> String:
	var lines: Array[String] = []
	match RunState.get_party_size():
		1:
			lines.append("СОЛО • HP ×2.2 • УРОН ×1.9 • АТАКИ ×1.25")
			lines.append("ДАВЛЕНИЕ ВРАГОВ • HP -18% • УРОН -20%")
		2:
			lines.append("ДУО • " + RunState.get_party_group_bonus_text())
			lines.append("ДАВЛЕНИЕ ВРАГОВ • HP -8% • УРОН -10%")
		_:
			lines.append("ОТРЯД 3/3 • " + RunState.get_party_group_bonus_text())
			lines.append("ДАВЛЕНИЕ ВРАГОВ • 100% (БАЗОВОЕ)")

	if RunState.wizard_debt_active:
		lines.append("ДОЛГ • ВРАГИ +25%")
	if RunState.wizard_mark_danger_active:
		lines.append("ПЕЧАТЬ • ВРАГИ +15%")
	if RunState.get_oath_enemy_bonus() > 0.0:
		lines.append("ЧЁРНАЯ КОЛОДА • УРОН ВРАГОВ +10%")
	if sacrifice_order_unlocked:
		lines.append("ЖЕРТВА ДОСТУПНА")
	if defiance_order_unlocked:
		lines.append("НЕПОВИНОВЕНИЕ ДОСТУПНО")
	if RunState.last_deal_used and not sacrifice_order_unlocked and not defiance_order_unlocked:
		lines.append("ПОСЛЕДНЯЯ СДЕЛКА • ИСПОЛЬЗОВАНА")

	return "\n".join(lines)


func _lock_tactical_orders() -> void:
	assault_order_button.disabled = true
	hunt_order_button.disabled = true
	formation_order_button.disabled = true
	sacrifice_order_button.disabled = true
	defiance_order_button.disabled = true
	order_description_label.text = "ПРИКАЗ ЗАКРЕПЛЁН: %s" % _get_tactical_order_description(tactical_order)

func _get_boss_phase_two_reinforcements() -> Array[Dictionary]:
	match RunState.get_act1_reckoning_profile():
		"witnessless":
			return [
				{"path": "res://resources/units/bone_thrall.tres", "name": "Безымянный раб", "position": Vector2(1070, 125)},
				{"path": "res://resources/units/bone_thrall.tres", "name": "Безымянный раб", "position": Vector2(1040, 385)}
			]
		"scarred":
			return [
				{"path": "res://resources/units/grave_bellkeeper.tres", "name": "Могильный исповедник", "position": Vector2(1050, 245), "max_hp": 120.0}
			]
		"riskbound":
			return [
				{"path": "res://resources/units/bone_archer.tres", "name": "Сборщик ставки", "position": Vector2(1070, 125)},
				{"path": "res://resources/units/bone_archer.tres", "name": "Сборщик ставки", "position": Vector2(1040, 385)}
			]
		_:
			var default_plan: Array[Dictionary] = []
			var count := mini(encounter.reinforcement_unit_paths.size(), encounter.reinforcement_positions.size())
			for index in range(count):
				var unit_name := ""
				if index < encounter.reinforcement_names.size():
					unit_name = encounter.reinforcement_names[index]
				default_plan.append({
					"path": encounter.reinforcement_unit_paths[index],
					"name": unit_name,
					"position": encounter.reinforcement_positions[index]
				})
			return default_plan

func _get_boss_phase_two_wizard_line() -> String:
	match RunState.get_act1_reckoning_profile():
		"witnessless":
			return "Без свидетелей пришёл — без свидетелей и останешься. Надзиратель, выпусти рабов."
		"scarred":
			return "Столько шрамов. Посмотрим, сумеет ли колокол удержать моего надзирателя на ногах."
		"riskbound":
			return "Любишь ставки? Тогда вот тебе две стрелы, которые тоже любят проценты."
		_:
			return "Вот теперь надзиратель вспомнил, зачем я его держу."


func _on_boss_enraged(_unit: BattleUnit) -> void:
	if not _is_boss_encounter() or boss_reinforcements_spawned:
		return

	boss_reinforcements_spawned = true
	_set_enemy_label("БОСС • ФАЗА II")
	var verdict := RunState.get_act1_reckoning_label()
	_set_status("ФАЗА II — надзиратель зовёт подкрепление!")
	if not verdict.is_empty():
		_set_status(status_label.text + " ПРИГОВОР: %s." % verdict)
	_show_wizard_line(_get_boss_phase_two_wizard_line(), true)
	if arena_visual.has_method("set_boss_phase_two"):
		arena_visual.call("set_boss_phase_two", true)
	battle_backdrop.call("set_living_phase_two", true)

	_show_boss_phase_flash()

	var plan: Array[Dictionary] = _get_boss_phase_two_reinforcements()
	for entry in plan:
		var reinforcement_data := _boss_reinforcement_data(entry)
		if reinforcement_data == null:
			continue
		var reinforcement_name: String = String(entry.get("name", reinforcement_data.unit_name))
		if reinforcement_name.is_empty():
			reinforcement_name = reinforcement_data.unit_name
		var reinforcement_position: Vector2 = entry.get("position", Vector2(1040, 245))
		_spawn_unit(reinforcement_data, 1, reinforcement_position, reinforcement_name)

func _boss_reinforcement_data(entry: Dictionary) -> UnitData:
	var data := load(String(entry.path)) as UnitData
	if data != null and entry.has("max_hp"):
		# The summoned confessor is exposed. Keep regular bellkeepers intact.
		var source_id := ARCHIVE.enemy_resource_id(data)
		data = data.duplicate() as UnitData
		data.set_meta("archive_enemy_id", source_id)
		data.max_hp = entry.max_hp
	return data

func _show_boss_phase_flash() -> void:
	# A persistent phase readout belongs in the existing upper HUD. Do not
	# float a second giant announcement over the actual boss and reinforcements.
	enemy_label.modulate = Color(1.0, 0.60, 0.36, 1.0)
	var tween := enemy_label.create_tween()
	tween.tween_property(enemy_label, "modulate", Color.WHITE, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _on_placement_rejected(unit: BattleUnit) -> void:
	_set_status("%s нельзя поставить поверх другого героя." % unit.display_name)




func _on_fight_pressed() -> void:
	if wave_intermission:
		_start_second_wave()
		return
	if warden_intro != null or combat_started or battle_finished:
		return

	combat_started = true
	combat_live = false
	combat_elapsed = 0.0
	if target_preview != null:
		target_preview.set_active(false)
	fight_button.disabled = true
	placement_hint.visible = false
	_lock_tactical_orders()
	_hide_preparation_hud()
	# D306: keep the optional bonus rule fully readable once prep art hides.
	BATTLE_DS3_PASS.position_side_objective(self, true)
	side_objective_panel.visible = not side_objective_id.is_empty()

	if sacrifice_order_unlocked:
		RunState.consume_sacrifice_order_for_battle()
		sacrifice_order_unlocked = false
	if defiance_order_unlocked:
		RunState.consume_defiance_order_for_battle()
		defiance_order_unlocked = false
	if tactical_order == TACTICAL_ORDER_SACRIFICE:
		RunState.record_wizard_memory("sacrifice_order")
	elif tactical_order == TACTICAL_ORDER_DEFIANCE:
		RunState.record_wizard_memory("defiance_order")

	await _play_combat_intro()
	if battle_finished:
		return

	if tactical_order == TACTICAL_ORDER_SACRIFICE:
		_set_status("ЖЕРТВА — сила растёт, жизнь уходит каждую секунду.")
		_show_wizard_line("Вот так. Сгорите быстрее, чем они успеют вас убить.", true)
	elif tactical_order == TACTICAL_ORDER_DEFIANCE:
		_set_status("НЕПОВИНОВЕНИЕ — вы держите удар, но отвечаете слабее.")
		_show_wizard_line("Сопротивляйся. Мне даже любопытно, сколько это продлится.", true)
	else:
		_set_status("Ставка сделана. Назад пути нет.")
		_show_wizard_line(_get_combat_start_wizard_line())
	_arena_ambience = SoundDirector.start_arena_ambience(self, encounter.arena_id)
	_play_battle_audio("boss_entrance" if _is_boss_encounter() else "start")

	combat_beginning.emit()
	for unit in units:
		if unit.alive:
			unit.start_combat()
	combat_live = true
	battle_backdrop.call("cue_living_reaction", &"start")
	_archive_enemy_roster()
	if shepherd_whistle_controller != null:
		shepherd_whistle_controller.start_whistle()
	if last_rite_controller != null:
		last_rite_controller.start_rite()
	if laboratory_hazards_controller != null:
		laboratory_hazards_controller.start_hazards()
	if thread_tether_controller != null:
		thread_tether_controller.start_threads()
	if black_crossing_surge_controller != null:
		black_crossing_surge_controller.start_surge()
	if black_lantern_light_controller != null:
		black_lantern_light_controller.start_light()
	if court_verdict_controller != null:
		court_verdict_controller.start_verdict()
	tempo.start_wave()

func _hide_preparation_hud() -> void:
	bottom_hud_panel.visible = false
	fight_hud_panel.visible = false
	run_condition_label.visible = false
	HUD.refresh_battle_context(self)
	placement_hint.visible = false
	deployment_zone_a.visible = false
	deployment_zone_b.visible = false
	if deployment_floor_markers != null:
		deployment_floor_markers.call("hide_markers")
	order_label.visible = false
	assault_order_button.visible = false
	hunt_order_button.visible = false
	formation_order_button.visible = false
	sacrifice_order_button.visible = false
	defiance_order_button.visible = false
	order_description_label.visible = false
	target_preview_button.visible = false
	fight_button.visible = false
	restart_button.visible = false

func _style_combat_intro() -> void:
	# A short, non-interactive title plate from the approved result/menu family.
	# The title timing and combat_start signal remain owned by Battle.
	var plate := INTRO_MENU.plate_style(INTRO_MENU.SECONDARY)
	plate.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	plate.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	intro_plate.add_theme_stylebox_override("panel", plate)
	var font := INTRO_TYPE.heading_font()
	for label: Label in [intro_title, intro_encounter]:
		var point := 36 if label == intro_title else 21
		while point > 14 and font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x > label.size.x - 12:
			point -= 1
		label.add_theme_font_override("font", font)
		label.add_theme_font_size_override("font_size", point)
		label.add_theme_color_override("font_color", Color("e8cb95") if label == intro_title else Color("e5dbc4"))
		label.add_theme_color_override("font_shadow_color", Color("100c0b"))
		label.add_theme_constant_override("shadow_offset_x", 0)
		label.add_theme_constant_override("shadow_offset_y", 1)


func _play_combat_intro(caption: String = "СХВАТКА") -> void:
	intro_scrim.visible = true
	intro_plate.visible = true
	intro_title.visible = true
	intro_encounter.visible = true
	intro_title.text = caption
	intro_encounter.text = encounter.title
	_style_combat_intro()
	intro_scrim.modulate.a = 0.0
	intro_plate.modulate.a = 0.0
	intro_title.modulate.a = 0.0
	intro_encounter.modulate.a = 0.0
	intro_title.scale = Vector2(0.92, 0.92)
	intro_title.pivot_offset = intro_title.size * 0.5

	var appear := create_tween()
	appear.set_parallel(true)
	appear.tween_property(intro_scrim, "modulate:a", 1.0, 0.16)
	appear.tween_property(intro_plate, "modulate:a", 1.0, 0.16)
	appear.tween_property(intro_title, "modulate:a", 1.0, 0.16)
	appear.tween_property(intro_encounter, "modulate:a", 1.0, 0.22)
	appear.tween_property(intro_title, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# Blend deployment labels into combat plates under the intro, before anyone moves.
	var captions := {}
	if _timed_groups:
		for u: BattleUnit in units:
			for item: CanvasItem in [u.health_bar, u.name_label, u.get_node("HealthLeader")]:
				captions[item] = item.modulate.a
				appear.tween_property(item, "modulate:a", 0.0, 0.16)
	await appear.finished
	if _timed_groups:
		_swarm = SWARM_STAGE.new()
		_ritual_stage = _swarm
		_swarm.mount(self, true, true, true)

	await get_tree().create_timer(0.36).timeout

	var disappear := create_tween()
	disappear.set_parallel(true)
	for item in captions:
		disappear.tween_property(item, "modulate:a", captions[item], 0.20)
	disappear.tween_property(intro_scrim, "modulate:a", 0.0, 0.20)
	disappear.tween_property(intro_plate, "modulate:a", 0.0, 0.20)
	disappear.tween_property(intro_title, "modulate:a", 0.0, 0.20)
	disappear.tween_property(intro_encounter, "modulate:a", 0.0, 0.18)
	await disappear.finished

	intro_scrim.visible = false
	intro_plate.visible = false
	intro_title.visible = false
	intro_encounter.visible = false

func _get_combat_start_wizard_line() -> String:
	if encounter.encounter_id == "act2_two_uniforms":
		return encounter.wizard_line
	match encounter.encounter_id:
		"graveyard_ambush":
			return "Кладбище любит тех, кто приходит неподготовленным."
		"gallows_volley":
			return "Бегите к лучникам. Они это обожают."
		"grave_bell":
			return "Послушаем, по кому сегодня звонит колокол."
		"bone_crush":
			return "Толпа костей. Почти нечестно. Почти."
		"crypt_guard":
			return "Стражу велено не пропускать живых. Удобное правило."
		"ossuary_gate":
			return "За этими вратами я уже почти слышу ваши кости."
		"death_wager":
			return "Вы сами выбрали ставку. Не разочаруйте меня слишком быстро."
		"bone_swarm":
			return "Насчитал троих? Считай дальше."
		"grave_crossfire":
			return "Слева стрела. Справа стрела. В центре плохое решение."
		"iron_wall":
			return "Не обязательно ломать стену. Но вы обычно именно так и делаете."
		"last_bell":
			return "Если один звон раздражает, два должны понравиться."
		"firing_square":
			return "Шаг вперёд. Ещё шаг. Они как раз пристреляются."
		"bone_ritual":
			return "Вот это уже похоже на командную работу. Учись."
		"bone_warden":
			return "Надзиратель редко оставляет мне что-нибудь после себя."
		"threadbare_theatre":
			return "Пока Кукловод жив, его актёры держатся крепче. Оборви нити."
		_:
			return "Ну же. Покажите мне, зачем я вас вернул."

func _set_enemy_label(value: String) -> void:
	enemy_label.text = value
	HUD.fit_battle_enemy(enemy_label)


func _show_wizard_line(message: String, urgent: bool = false) -> void:
	if message.is_empty():
		return

	wizard_commentary_panel.visible = true
	wizard_commentary_label.visible = true
	wizard_commentary_label.text = message
	HUD.fit_battle_commentary(wizard_commentary_label)
	wizard_commentary_label.modulate = Color(1.0, 0.80, 0.65, 1.0) if urgent else Color.WHITE
	wizard_commentary_panel.modulate.a = 0.0
	wizard_commentary_label.modulate.a = 0.0

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(wizard_commentary_panel, "modulate:a", 1.0, 0.16)
	tween.tween_property(wizard_commentary_label, "modulate:a", 1.0, 0.16)


func _on_unit_health_critical(unit: BattleUnit) -> void:
	if battle_finished or unit.team != 0 or unit.visual_role == "jack":
		return

	if side_objective_id == "no_critical" and not side_objective_failed:
		_fail_side_objective("УСЛОВИЕ ПРОВАЛЕНО • герой опустился ниже 25% HP")

	if wizard_critical_line_shown:
		return

	wizard_critical_line_shown = true
	_show_wizard_line("%s уже слышит, как стол считает последнюю карту." % unit.display_name, true)


# Layout the small readouts separately from y-sorted unit silhouettes.
# Keep original positions whenever there is room, otherwise find the nearest
# free lane and draw a short leader back to the unit's authored HP anchor.
# No combat actor positions or targeting state are modified.
func _caption_bounds() -> Rect2:
	return Rect2(8.0, 145.0, 1264.0, 411.0)

func _readout_rect(anchor: Vector2, extent: Vector2, occupied: Array[Rect2], prefer_up: bool) -> Rect2:
	var area := _caption_bounds()
	anchor.x = clampf(anchor.x, area.position.x, area.end.x - extent.x)
	anchor.y = clampf(anchor.y, area.position.y, area.end.y - extent.y)
	var original := Rect2(anchor, extent)
	var best := original
	var best_distance := INF
	var lane_height := extent.y + 5.0
	for lane in range(14):
		for direction in [-1.0 if prefer_up else 1.0, 1.0 if prefer_up else -1.0]:
			for dx in [0.0, -25.0, 25.0, -50.0, 50.0, -75.0, 75.0]:
				var candidate := Rect2(anchor + Vector2(dx, direction * lane * lane_height), extent)
				if not area.encloses(candidate):
					continue
				var distance := candidate.position.distance_squared_to(anchor)
				if distance >= best_distance:
					continue
				var clear := true
				for previous in occupied:
					if candidate.grow(2.0).intersects(previous):
						clear = false
						break
				if clear:
					best = candidate
					best_distance = distance
		if best_distance == 0.0 or (lane + 1) * lane_height > sqrt(best_distance):
			break
	return best


# Optional QA-only silhouette reservation; production keeps its original
# caption-only lanes. Coordinates are presentation data, never body physics.
func _caption_obstacles() -> Array[Rect2]:
	return []


# Reserve the two skulls through draw, release and recovery. Use stable
# canvas bounds so changes of animation frame cannot make captions chatter.
func _gallows_heads() -> Array[Rect2]:
	var heads: Array[Rect2] = []
	for unit in units:
		if is_instance_valid(unit) and unit.alive and unit.team == 1 and unit.visual_role == "bone_archer":
			heads.append(Rect2(unit.global_position + Vector2(-21, -62), Vector2(37, 34)))
	return heads


# Isolated presentation candidates may keep an enemy name and its HP
# identity as one collision-resolved readout. Production keeps its lanes.
func _join_enemy_caption(_unit: BattleUnit) -> bool:
	return false


func _name_readout_extent(label: Label) -> Vector2:
	var font: Font = label.get_theme_font("font")
	var font_size: int = label.get_theme_font_size("font_size")
	return Vector2(ceilf(font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x) + 8.0,
		maxf(22.0, ceilf(font.get_height(font_size)) + 4.0))


func _joined_enemy_readout(unit: BattleUnit, occupied: Array[Rect2]) -> Rect2:
	# Both child rectangles use one offset, so a moved name cannot appear
	# to identify the next enemy. Preserve the existing badge and HP leader.
	var bar_size := unit.health_bar.size
	var label := unit.name_label
	var name_size := _name_readout_extent(label)
	var bar_local := Rect2(Vector2(-bar_size.x * 0.5 - 15.0, -5.0), bar_size + Vector2(15.0, 10.0))
	var name_local := Rect2(Vector2(-name_size.x * 0.5, -name_size.y - 2.0), name_size)
	var block := bar_local.merge(name_local)
	var origin := unit.global_position + _caption_shift(unit) + unit.health_bar_anchor + Vector2(bar_size.x * 0.5, 0.0)
	var chosen := _readout_rect(origin + block.position, block.size, occupied, true)
	var adjusted_origin := chosen.position - block.position - _caption_shift(unit)
	unit.place_health_readout(adjusted_origin - Vector2(bar_size.x * 0.5, 0.0))
	label.size = name_size
	label.global_position = adjusted_origin + name_local.position
	return chosen


# Canvas-only movement needs the same collision lanes as the rendered art.
func _caption_shift(_unit: BattleUnit) -> Vector2:
	return _bell_lane(_unit) if _bell_lanes.has(_unit) else Vector2.ZERO

func _layout_unit_captions() -> void:
	_project_bellkeepers()
	if is_instance_valid(_ritual_stage) and _ritual_stage.layout():
		return
	if thread_tether_controller != null:
		thread_tether_controller.project_cast(combat_elapsed)
	var visible_units: Array[BattleUnit] = []
	for unit in units:
		if is_instance_valid(unit) and unit.alive:
			visible_units.append(unit)
	visible_units.sort_custom(func(a: BattleUnit, b: BattleUnit) -> bool:
		if not is_equal_approx(a.global_position.y, b.global_position.y):
			return a.global_position.y < b.global_position.y
		if not is_equal_approx(a.global_position.x, b.global_position.x):
			return a.global_position.x < b.global_position.x
		return a.get_instance_id() < b.get_instance_id())
	var occupied: Array[Rect2] = _caption_obstacles()
	var gallows_heads: Array[Rect2]
	if encounter != null and encounter.encounter_id == "gallows_volley":
		gallows_heads = _gallows_heads()
		occupied.append_array(gallows_heads)
	for unit in visible_units:
		if not unit.health_bar.is_visible_in_tree():
			continue
		if _join_enemy_caption(unit) and unit.name_label.is_visible_in_tree():
			occupied.append(_joined_enemy_readout(unit, occupied))
			continue
		# Include the team badge in collision detection, not just the bar.
		var desired := unit.global_position + _caption_shift(unit) + unit.health_bar_anchor - Vector2(15.0, 5.0)
		var extent := unit.health_bar.size + Vector2(15.0, 10.0)
		var leader_offset := Vector2.ZERO
		if gallows_heads.size() > 1 and unit.visual_role == "bone_archer":
			# Route the front archer's badge to the outside of the pair.
			# Lead to its own shoulder, never back through the other face.
			for head in gallows_heads:
				if head.intersects(Rect2(desired, extent).grow(5.0)):
					desired.x = maxf(desired.x + 68.0, head.end.x + 8.0)
					desired.y += 20.0
					leader_offset = Vector2(21, 48)
					break
		var chosen := _readout_rect(desired, extent, occupied, true)
		unit.place_health_readout(chosen.position + Vector2(15.0, 5.0) - _caption_shift(unit), leader_offset)
		occupied.append(chosen)
	for unit in visible_units:
		var label := unit.name_label
		if not label.is_visible_in_tree():
			continue
		if _join_enemy_caption(unit) and unit.health_bar.is_visible_in_tree():
			continue
		var extent := _name_readout_extent(label)
		var anchor := unit.global_position + _caption_shift(unit) + Vector2(-extent.x * 0.5, unit.name_label_anchor_y)
		var chosen := _readout_rect(anchor, extent, occupied, false)
		label.size = extent
		label.global_position = chosen.position - _caption_shift(unit)
		occupied.append(chosen)
	# Last Rite is an encounter-local persistent threat cue. Use the same
	# collision lanes as existing HP/name captions, before transient numbers.
	if is_instance_valid(last_rite_controller):
		var request := last_rite_controller.warning_readout_request()
		if request.has_area():
			var warning := _readout_rect(request.position, request.size, occupied, true)
			last_rite_controller.place_warning_readout(warning)
			occupied.append(warning)
	_layout_float_readouts(occupied)
	if combat_live and not battle_finished and (jack_occlusion_enabled or jack_occlusion_probe):
		_jack_occlusion.update(units, units_layer, jack_occlusion_enabled)
	else:
		_jack_occlusion.clear()


func _layout_float_readouts(occupied: Array[Rect2]) -> void:
	# Persistent HP/name captions have priority. Each transient keeps its
	# previous lane while it remains clear, rather than hopping each frame.
	var area := Rect2(8.0, 145.0, 1264.0, 411.0)
	for node in get_tree().get_nodes_in_group("combat_float_readouts"):
		var label := node as Label
		if label == null or label.get_parent().get_parent() != units_layer:
			continue
		var anchor := label.get_parent() as Node2D
		if anchor.modulate.a <= 0.12:
			continue
		var ideal := anchor.global_position + Vector2(-label.size.x * 0.5, -label.size.y)
		if is_instance_valid(_ritual_stage):
			ideal += Vector2(anchor.get_meta("ritual_shift", Vector2.ZERO))
		var chosen := Rect2(ideal + label.get_meta("lane_offset", Vector2.ZERO), label.size)
		if not _float_lane_clear(chosen, area, occupied):
			chosen = _readout_rect(ideal, label.size, occupied, true)
		label.global_position = chosen.position
		label.set_meta("lane_offset", chosen.position - ideal)
		occupied.append(chosen)


func _float_lane_clear(candidate: Rect2, area: Rect2, occupied: Array[Rect2]) -> bool:
	if not area.encloses(candidate):
		return false
	for previous in occupied:
		if candidate.grow(2.0).intersects(previous):
			return false
	return true


func _process(delta: float) -> void:
	# Late layout includes damage events spawned by UnitsLayer this frame.
	_layout_unit_captions.call_deferred()
	if wave_intermission and not battle_finished:
		wave_briefing_elapsed += delta
		if wave_briefing_elapsed >= WAVE_BRIEFING_REFRESH_SECONDS:
			wave_briefing_elapsed = 0.0
			_refresh_wave_briefing()
	if not combat_started or not combat_live or battle_finished:
		return

	combat_elapsed += delta
	if _swarm != null:
		_swarm.advance_groups(combat_elapsed)
	if side_objective_id == "fast_crush" and not side_objective_failed:
		if combat_elapsed > BONE_CRUSH_TIME_LIMIT:
			_fail_side_objective("УСЛОВИЕ ПРОВАЛЕНО • время вышло")
		else:
			side_objective_label.text = "УСЛОВИЕ ВОЛШЕБНИКА\nПобедить за %.1f сек • +%d золота" % [
				maxf(0.0, BONE_CRUSH_TIME_LIMIT - combat_elapsed),
				SIDE_OBJECTIVE_GOLD
			]
			BATTLE_DS3_PASS.sync_side_objective(self)

	if tactical_order != TACTICAL_ORDER_SACRIFICE:
		return

	for unit in units:
		if battle_finished:
			return
		if unit.team == 0 and unit.alive:
			unit.take_attrition_damage(unit.max_hp * SACRIFICE_HP_DRAIN_PER_SECOND * delta)


func _on_unit_died(dead_unit: BattleUnit) -> void:
	if battle_finished:
		return

	if dead_unit.team == 0 and dead_unit.visual_role != "jack" and first_fall.is_empty():
		first_fall = dead_unit.visual_role
		first_fall_time = combat_elapsed

	if dead_unit.team == 1 and side_objective_id == "bell_first" and not first_enemy_death_seen:
		first_enemy_death_seen = true
		if dead_unit.visual_role == "grave_bellkeeper":
			side_objective_label.text = "УСЛОВИЕ ВЫПОЛНЕНО\nЗвонарь пал первым • награда после победы"
			BATTLE_DS3_PASS.sync_side_objective(self)
		else:
			_fail_side_objective("УСЛОВИЕ ПРОВАЛЕНО • первым пал не звонарь")
	elif dead_unit.team == 0 and dead_unit.visual_role != "jack" and side_objective_id == "no_critical" and not side_objective_failed:
		_fail_side_objective("УСЛОВИЕ ПРОВАЛЕНО • герой погиб")

	var heroes_alive := 0
	var enemies_alive := 0

	for unit in units:
		if not unit.alive:
			continue
		if unit.team == 0:
			if unit.visual_role != "jack":
				heroes_alive += 1
		else:
			enemies_alive += 1

	if RunState.has_jack_companion() and heroes_alive == 0:
		# An animal cannot keep a defeated hero party in combat or win alone.
		_finish_battle(false)
	elif enemies_alive == 0:
		if _swarm != null and _swarm.has_reserves():
			if heroes_alive == 0:
				_finish_battle(false)
			return
		if encounter.has_second_wave() and battle_wave_index == 1:
			# A simultaneous last-stand kill is NOT a wave-clear victory.
			if heroes_alive > 0:
				_begin_wave_intermission()
			else:
				_finish_battle(false)
		else:
			_finish_battle(true)
	elif heroes_alive == 0:
		_finish_battle(false)
	elif dead_unit.team == 0 and dead_unit.visual_role != "jack":
		_show_wizard_line("Один уже понял правила. Остальные — следом.", true)

# When a combat chase ends, several survivors may be outside the narrow
# original deployment strip. Clamping every hero independently can stack
# their sprites on top of each other and make the next drag difficult.
# Solve ONLY conflicts on the actual legal floor; never move an already
# separated hero. No health/order/AI change, no visible formation grid.
func _separate_wave_survivors() -> void:
	var placed: Array[BattleUnit] = []
	var regions := _get_placement_regions()
	for hero in units:
		if hero.team != 0 or not hero.alive:
			continue
		var collides := false
		for previous in placed:
			var clearance := maxf(112.0, hero.body_radius + previous.body_radius + 10.0)
			if hero.position.distance_to(previous.position) < clearance:
				collides = true
				break
		if collides:
			var closest := hero.position
			var best_sq := INF
			for region in regions:
				var x := region.position.x + hero.body_radius
				while x <= region.end.x - hero.body_radius + 0.1:
					var y := region.position.y + hero.body_radius
					while y <= region.end.y - hero.body_radius + 0.1:
						var candidate := Vector2(x, y)
						var is_free := true
						for previous in placed:
							var clearance := maxf(112.0, hero.body_radius + previous.body_radius + 10.0)
							if candidate.distance_to(previous.position) < clearance:
								is_free = false
								break
						var travel_sq := hero.position.distance_squared_to(candidate)
						if is_free and travel_sq < best_sq:
							best_sq = travel_sq
							closest = candidate
						y += 16.0
					x += 16.0
			if best_sq < INF:
				hero.position = closest
				hero.z_index = int(hero.position.y)
				hero.queue_redraw()
		placed.append(hero)


# D418: place only the smaller extra animal, preserving hero deployment.
func _separate_jack_from_heroes() -> void:
	var pet: BattleUnit
	var heroes: Array[BattleUnit] = []
	for unit in units:
		if unit.team != 0 or not unit.alive: continue
		if unit.visual_role == "jack": pet = unit
		else: heroes.append(unit)
	if pet == null: return
	var nearest := pet.position
	var best := INF
	for region in _get_placement_regions():
		for x in range(int(region.position.x+pet.body_radius),int(region.end.x-pet.body_radius)+1,8):
			for y in range(int(region.position.y+pet.body_radius),int(region.end.y-pet.body_radius)+1,8):
				var candidate := Vector2(x,y)
				var clear := true
				for hero in heroes:
					var gap := candidate-hero.position
					if absf(gap.x) < 95.0 and absf(gap.y) < 60.0:
						clear = false
						break
				var distance := candidate.distance_squared_to(pet.position)
				if clear and distance < best:
					best = distance
					nearest = candidate
	pet.position = nearest
	pet.z_index = int(nearest.y)
	pet.queue_redraw()

# D382: first wave does not issue a result, reward or another Last Deal.
func _setup_readability_preview() -> void:
	var session := get_node_or_null("/root/QAHubSession")
	if session != null and encounter.encounter_id == "last_bell":
		var entry: Dictionary = session.get("last_entry")
		combat_readability_preview = entry.get("combat_readability", false)
	# All real battles get the approved ranged feedback; the QA node name
	# also enables the existing melee pilots and the V comparison.
	_readability_fx = READABILITY.new()
	_readability_fx.name = READABILITY.QA_NODE if combat_readability_preview else READABILITY.LIVE_NODE
	_readability_fx.z_index = 95
	units_layer.add_child(_readability_fx)


func _unhandled_key_input(event: InputEvent) -> void:
	if combat_readability_preview and is_instance_valid(_readability_fx) and not battle_finished and event is InputEventKey \
			and event.pressed and not event.echo and event.keycode == KEY_V:
		_readability_fx.set_preview(not _readability_fx.enabled)
		get_viewport().set_input_as_handled()


func _begin_wave_intermission() -> void:
	if wave_intermission or battle_finished or not encounter.has_second_wave():
		return
	if battle_wave_index != 1:
		return

	wave_intermission = true
	if is_instance_valid(_readability_fx):
		_readability_fx.clear_all()
	wave_briefing_elapsed = 0.0
	wave_preview_hover_order = ""
	combat_live = false
	tempo.stop_wave()
	for unit in units:
		if not unit.alive:
			continue
		unit.combat_started = false
		unit.target = null
		if unit.team == 0:
			unit.enable_placement_regions(_get_placement_regions())
			var bell := unit.relic_effects.get("wave_heal") as ArtifactData
			if bell != null:
				unit.heal(unit.max_hp * bell.effect_value)
	_separate_wave_survivors()
	_separate_jack_from_heroes()

	_set_enemy_label("ВОЛНА I / II — ОТБИТА")
	_set_status(encounter.wave_intermission_status)
	placement_hint.text = encounter.second_wave_hint
	placement_hint.visible = true
	side_objective_panel.visible = not side_objective_id.is_empty()
	BATTLE_DS3_PASS.position_placement_hint(self)
	bottom_hud_panel.visible = true
	fight_hud_panel.visible = true
	order_label.visible = true
	order_label.text = "ПЕРЕСТРОЕНИЕ — ВОЛНА II"
	order_description_label.visible = true
	assault_order_button.visible = true
	hunt_order_button.visible = true
	formation_order_button.visible = true
	for button in [assault_order_button, hunt_order_button, formation_order_button]:
		button.disabled = false
	# Rare one-use orders remain spent: they are NOT granted a second time.
	# If the player used one in wave I it persists until voluntarily changed.
	sacrifice_order_button.visible = false
	defiance_order_button.visible = false
	BATTLE_DS3_PASS.layout_tactics(self)
	target_preview_button.visible = false
	if target_preview != null:
		target_preview.set_active(false)
	fight_button.text = "ВОЛНА II"
	fight_button.disabled = false
	fight_button.visible = true
	_refresh_wave_briefing()
	_show_wizard_line(encounter.wave_intermission_wizard_line)
	if combat_plan_controller != null:
		combat_plan_controller.on_wave_intermission()


func _start_second_wave() -> void:
	if not wave_intermission or battle_finished or battle_wave_index != 1:
		return
	wave_intermission = false
	wave_preview_hover_order = ""
	battle_wave_index = 2
	if is_instance_valid(guard_fx):
		guard_fx.queue_free()
		guard_fx = null
	if is_instance_valid(bones_fx):
		bones_fx.queue_free()
		bones_fx = null
	combat_live = false
	fight_button.disabled = true
	_hide_preparation_hud()
	side_objective_panel.visible = not side_objective_id.is_empty()
	BATTLE_DS3_PASS.position_side_objective(self, true)
	# Enemy formation appears in plain sight while the short wave intro plays.
	for index in range(encounter.second_wave_unit_paths.size()):
		var enemy_data := load(encounter.second_wave_unit_paths[index]) as UnitData
		if enemy_data == null:
			push_error("Missing authored second-wave UnitData: " + encounter.second_wave_unit_paths[index])
			continue
		var enemy_name := enemy_data.unit_name
		if index < encounter.second_wave_names.size() and not encounter.second_wave_names[index].is_empty():
			enemy_name = encounter.second_wave_names[index]
		_spawn_unit(enemy_data, 1, encounter.second_wave_positions[index], enemy_name)

	_bind_wave_vfx()

	_set_enemy_label("ВОЛНА II / II")
	_set_status(encounter.wave_two_status)
	battle_backdrop.call("start_living_wave_two")
	await _play_combat_intro("ВОЛНА II")
	if battle_finished:
		return
	combat_beginning.emit()
	for unit in units:
		if unit.alive:
			unit.start_combat()
	combat_live = true
	tempo.start_wave()
	battle_backdrop.call("cue_living_reaction", &"wave")
	_archive_enemy_roster()
	_show_wizard_line(encounter.wave_two_wizard_line, true)


func _loss_readout(retry: bool) -> String:
	# On Continue the roster is fresh. Never report it as survivors of a lost attempt.
	if first_fall.is_empty():
		return "Перед повтором можно сменить приказы и позиции." if retry else "«Я уже продал тебе одну смерть. Второй не будет.»"
	var standing := 0
	var healer := false
	var shooter := false
	for enemy in units:
		if not is_instance_valid(enemy) or enemy.team != 1 or not enemy.alive: continue
		standing += 1
		healer = healer or enemy.is_support_role()
		shooter = shooter or enemy.minimum_range > 0 or enemy.attack_range >= 100
	var name_ru: String = {"knight":"Рыцарь", "ranger":"Следопыт", "mage":"Маг"}.get(first_fall,"Герой")
	var fact := "%s пал на %.1f с" % [name_ru,first_fall_time]
	if not retry: return fact + " · Врагов в строю: %d" % standing
	if healer: return fact + " · Поддержка уцелела. Цель для «Охоты»."
	if shooter: return fact + " · Дальний враг уцелел. Попробуйте «Охоту»."
	if first_fall == "mage": return fact + " · Отведите Мага дальше от врага."
	return fact + " · Врагов: %d. Попробуйте «Манёвр»." % standing

func _show_last_deal_offer() -> void:
	result_label.text = "ПОСЛЕДНЯЯ СДЕЛКА"
	result_subtitle.text = _loss_readout(true)
	last_deal_price_label.text = RunState.get_last_deal_price_text()
	last_deal_price_label.visible = true
	last_deal_accept_button.visible = true
	last_deal_accept_button.disabled = false
	if campaign_accept_callback.is_valid():
		last_deal_refuse_button.text = "ПРИНЯТЬ ПОРАЖЕНИЕ"
	last_deal_refuse_button.visible = true
	last_deal_refuse_button.disabled = false
	restart_button.visible = false
	continue_button.visible = false
	_set_status("Один раз за забег Волшебник может продать тебе право повторить этот бой.")

func _show_final_defeat() -> void:
	result_label.text = "ПОРАЖЕНИЕ"
	result_subtitle.text = _loss_readout(false)
	last_deal_price_label.text = "ПОСЛЕДНЯЯ СДЕЛКА УЖЕ ИСПОЛЬЗОВАНА"
	last_deal_price_label.visible = true
	last_deal_accept_button.visible = false
	last_deal_refuse_button.text = "ЗАВЕРШИТЬ ЗАБЕГ"
	last_deal_refuse_button.position = Vector2(512.0, 404.0)
	last_deal_refuse_button.size = Vector2(256.0, 52.0)
	last_deal_refuse_button.visible = true
	last_deal_refuse_button.disabled = false
	restart_button.visible = false
	continue_button.visible = false
	_set_status("Эта версия партии закончилась.")

func _restore_last_deal_focus() -> void:
	# A repeated confirmation after a save error must never pay for the deal.
	if is_instance_valid(combat_plan_controller):
		var review: Button = combat_plan_controller.review_button
		if is_instance_valid(review) and review.is_visible_in_tree() and not review.disabled:
			review.grab_focus()
			return
	for choice in [last_deal_accept_button, last_deal_refuse_button]:
		if choice.has_focus():
			choice.release_focus()


func _on_last_deal_accept_pressed() -> void:
	if campaign_result_callback.is_valid() and (last_deal_accept_button.disabled or not last_deal_accept_button.visible):
		return
	if _result_save_pending or _result_navigation_started:
		return
	last_deal_accept_button.disabled = true
	last_deal_refuse_button.disabled = true
	if campaign_accept_callback.is_valid():
		campaign_accept_callback.call()
		return
	if not RunState.accept_last_deal():
		last_deal_accept_button.disabled = false
		last_deal_refuse_button.disabled = false
		_set_status(RUN_SAVE.instance().error_message)
		RESULT_VISUAL.show_save_error($ResultOverlay, status_label.text)
		_restore_last_deal_focus()
		return
	_result_navigation_started = true
	SCENE_ROUTER.reload_current(self)

func _on_last_deal_refuse_pressed() -> void:
	if campaign_result_callback.is_valid() and (last_deal_refuse_button.disabled or not last_deal_refuse_button.visible):
		return
	if _result_save_pending or _result_navigation_started:
		return
	if isolated_encounter_review:
		# The campaign handles refusal on the next frame. Lock both choices until then.
		last_deal_accept_button.disabled = true
		last_deal_refuse_button.disabled = true
		isolated_review_finished.emit()
		return
	last_deal_accept_button.disabled = true
	last_deal_refuse_button.disabled = true
	var reason := "Вы приняли поражение в бою «%s»." % encounter.title
	var saved := RunState.refuse_last_deal(reason) if RunState.last_deal_pending else RunState.end_run_in_defeat(reason)
	if not saved:
		_retry_result_checkpoint(RUN_SAVE.TABLE, _open_run_end)
		return
	_open_run_end()


func _open_run_end() -> void:
	if _result_navigation_started:
		return
	_result_navigation_started = true
	SCENE_ROUTER.change_to(self, "res://scenes/run_end/run_end.tscn")


# ResultOverlay is a separate CanvasLayer (20). Keep the retry above the
# result controls, but below the existing pause menu (100).
func _retry_result_checkpoint(scene_path: String, after_save: Callable = Callable()) -> void:
	if _result_save_pending:
		return
	_result_save_pending = true
	var actions: Array[Button] = []
	for button in [continue_button, last_deal_accept_button, last_deal_refuse_button]:
		if button.visible and not button.disabled:
			actions.append(button)
		button.disabled = true
	var dialog := INTRO_MENU.new()
	dialog.name = "SaveRetryDialog"
	$ResultOverlay.add_child(dialog)
	dialog.save_retried.connect(func():
		_result_save_pending = false
		if after_save.is_valid():
			after_save.call()
		else:
			for button in actions:
				button.disabled = false
			if actions.has(last_deal_accept_button):
				_restore_last_deal_focus()
			elif not actions.is_empty():
				actions[0].grab_focus())
	dialog.present_save_retry(func() -> bool: return RUN_SAVE.instance().write_slot(RunState, scene_path))


func _finish_battle(player_won: bool) -> void:
	if battle_finished:
		return
	SoundDirector.stop_arena_ambience(_arena_ambience)
	_arena_ambience = null
	if shepherd_whistle_controller != null:
		shepherd_whistle_controller.stop_whistle()
	if last_rite_controller != null:
		last_rite_controller.stop_rite()
	if laboratory_hazards_controller != null:
		laboratory_hazards_controller.stop_hazards()
	if thread_tether_controller != null:
		thread_tether_controller.stop_threads()
	if black_crossing_surge_controller != null:
		black_crossing_surge_controller.stop_surge()
	if black_lantern_light_controller != null:
		# D206 restores each enemy attack interval on either result.
		black_lantern_light_controller.stop_light()
	if court_verdict_controller != null:
		court_verdict_controller.stop_verdict()
	battle_finished = true
	RunState.ux_sample("result", "win" if player_won else "loss")
	battle_backdrop.call("finish_living_arena", player_won)
	if is_instance_valid(_readability_fx):
		_readability_fx.clear_all()
	combat_live = false
	tempo.stop_wave()
	if target_preview != null:
		target_preview.set_active(false)
	RunState.last_battle_won = player_won

	for unit in units:
		unit.combat_started = false
		unit.disable_placement()

	placement_hint.visible = false
	deployment_zone_a.visible = false
	deployment_zone_b.visible = false
	order_label.visible = false
	assault_order_button.visible = false
	hunt_order_button.visible = false
	formation_order_button.visible = false
	sacrifice_order_button.visible = false
	defiance_order_button.visible = false
	side_objective_panel.visible = false
	order_description_label.visible = false
	bottom_hud_panel.visible = false
	fight_hud_panel.visible = false
	wizard_commentary_panel.visible = false
	wizard_commentary_label.visible = false
	restart_button.visible = false
	continue_button.visible = false
	last_deal_price_label.visible = false
	last_deal_accept_button.visible = false
	last_deal_refuse_button.visible = false

	var failed_checkpoint := ""
	var journey := {}
	var gold_before := RunState.gold
	if isolated_encounter_review:
		result_label.text = "ПОБЕДА" if player_won else "ПОРАЖЕНИЕ"
		result_subtitle.text = "Дорога свободна. Но на мундирах — разные знаки." if player_won else "Дезертиры удержали дорогу."
		_set_status("Пробный бой · прогресс не сохранён")
		_play_battle_audio("victory" if player_won else "defeat")
		if player_won:
			continue_button.text = isolated_review_action_label
			continue_button.visible = true
			continue_button.disabled = false
		else:
			last_deal_price_label.text = "ПРОБНЫЙ БОЙ · БЕЗ ПОСЛЕДНЕЙ СДЕЛКИ"
			last_deal_price_label.visible = true
			last_deal_refuse_button.text = isolated_review_action_label
			last_deal_refuse_button.visible = true
			last_deal_refuse_button.disabled = false
	elif player_won:
		var entering := {}
		for unit in units:
			if unit.team == 0 and unit.visual_role != "jack":
				entering[unit.visual_role] = ceili(RunState.get_hero_current_hp(unit.visual_role))
				RunState.record_battle_health(unit.visual_role, unit.hp if unit.alive else 0.0)
		RunState.heal_party_after_victory()
		var side_objective_reward_text := _claim_side_objective_reward()
		var payout := RunState.get_relic_effects(RunState.protagonist_role).get("wizard_purse") as ArtifactData
		if payout != null and (RunState.wizard_mark_danger_active or not side_objective_reward_text.is_empty()):
			RunState.gold += int(payout.effect_value)
			side_objective_reward_text += "\n%s · +%d золота" % [payout.title, int(payout.effect_value)]
		var active := RunState.get_active_card()
		var destination := RUN_SAVE.REWARD
		if active != null and active.resolution_type == "combat":
			var upgrade := RunState.is_major_upgrade_due_for_active_card()
			var special := active.card_id in ["death_wager", "crypt_guard"]
			journey = {"before":entering, "id":active.card_id, "slot":RunState.cards_resolved + 1,
				"bonus":side_objective_reward_text, "upgrade":upgrade,
				"pending":0 if special else 25 * RunState.get_reward_multiplier()}
			# Commit an unconditional reward together with the resolved card.
			# Save retry only writes this state, never repeats the reward.
			if not upgrade and not special:
				RunState.apply_reward("blood_coin")
				RunState.complete_active_card()
				_loot_settled = true
				destination = RUN_SAVE.TABLE
			journey["earned"] = RunState.gold - gold_before
		if active != null and not RUN_SAVE.instance().write_slot(RunState, destination):
			failed_checkpoint = destination
		_play_battle_audio("victory")
		result_label.text = "ПОБЕДА"
		if _is_boss_encounter():
			result_subtitle.text = "Волшебник впервые перестаёт улыбаться."
		elif _is_death_wager_encounter():
			result_subtitle.text = "Похоже, волшебник только что проиграл собственную ставку."
		elif _is_elite_encounter():
			result_subtitle.text = "Склеп открыт. Внутри осталось кое-что ценное."
		elif encounter.encounter_id == "grave_bell":
			result_subtitle.text = "Колокол наконец замолчал."
		elif encounter.encounter_id == "funeral_procession":
			result_subtitle.text = "Жрец пал. На этот раз похороны окончательные."
		elif encounter.encounter_id == "threadbare_theatre":
			result_subtitle.text = "Нити оборваны. Костяной спектакль окончен."
		elif encounter.encounter_id == "black_crossing":
			result_subtitle.text = "Шторм отступил. Перевозчик не дождался платы."
		elif encounter.encounter_id == "ossuary_gate":
			result_subtitle.text = "Последние врата перед надзирателем открыты."
		else:
			result_subtitle.text = "Волшебник выглядит слегка раздражённым."
		if not side_objective_reward_text.is_empty():
			result_subtitle.text += "\n%s" % side_objective_reward_text
		_set_status("Карта пережита. Пока что.")
		continue_button.text = "ЗАБРАТЬ НАГРАДУ"
		continue_button.visible = true
		continue_button.disabled = false
	else:
		if not RunState.last_deal_pending:
			RunState.record_wizard_memory("battle_defeat", _registered_encounter_id())
			_play_battle_audio("defeat")
			if RunState.begin_last_deal() and RunState.has_active_card():
				if not RUN_SAVE.instance().write_slot(RunState, RUN_SAVE.BATTLE):
					failed_checkpoint = RUN_SAVE.BATTLE
		if RunState.last_deal_pending:
			_show_last_deal_offer()
		else:
			if RunState.has_active_card():
				if not RunState.end_run_in_defeat("Вы проиграли бой «%s»." % encounter.title):
					failed_checkpoint = RUN_SAVE.TABLE
			_show_final_defeat()

	result_scrim.visible = true
	result_backdrop.visible = true
	result_label.visible = true
	result_subtitle.visible = true
	fight_button.visible = false
	fight_button.text = "БОЙ ОКОНЧЕН"
	var review: Button = null
	if combat_plan_controller != null:
		combat_plan_controller.on_battle_finished(player_won)
		review = combat_plan_controller.review_button
	if campaign_result_callback.is_valid():
		campaign_result_callback.call(player_won)
	if not journey.is_empty():
		preload("res://scripts/battle/victory_journey.gd").present(self, review, journey)
	else:
		RESULT_VISUAL.present($ResultOverlay, player_won, encounter.title, status_label.text, review)
	if not failed_checkpoint.is_empty():
		_retry_result_checkpoint(failed_checkpoint)

func _play_battle_audio(event_name: String) -> void:
	if combat_audio != null and combat_audio.has_method("play_event"):
		combat_audio.call("play_event", event_name)


func _on_restart_pressed() -> void:
	# Free combat retries are intentionally disabled. Kept only as a legacy signal target.
	if battle_finished and not RunState.last_battle_won:
		return
	SCENE_ROUTER.reload_current(self)


func _on_continue_pressed() -> void:
	if campaign_result_callback.is_valid() and (continue_button.disabled or not continue_button.visible):
		return
	if _result_save_pending or _result_navigation_started:
		return
	continue_button.disabled = true
	if isolated_encounter_review:
		isolated_review_finished.emit()
		return

	if RunState.last_battle_won:
		_result_navigation_started = true
		if _loot_settled:
			SCENE_ROUTER.change_to(self, "res://scenes/run_end/run_end.tscn" if RunState.is_run_complete() else RUN_SAVE.TABLE)
		else:
			SCENE_ROUTER.change_to(self, RUN_SAVE.REWARD)
		return

	if not RunState.end_run_in_defeat("Вы проиграли бой «%s»." % encounter.title):
		_retry_result_checkpoint(RUN_SAVE.TABLE, _open_run_end)
		return
	_open_run_end()

# Scoped presentation-only cue; verified native Last Bell A/B.
var jack_occlusion_enabled := true
var jack_occlusion_probe := false
var _jack_occlusion := preload("res://scripts/battle/jack_occlusion_contour.gd").new()
