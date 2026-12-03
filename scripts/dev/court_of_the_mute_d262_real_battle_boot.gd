extends Control

# D262 HEADLESS ONLY: builds real Battle (not a false preview with old art)
# with the new original Court roster for solo/duo/trio and both deployments.
# This is a real Court startup/targeting contract; #39 has a separate release gate.
const BATTLE: PackedScene = preload("res://scenes/battle/battle.tscn")
const CARD_ID := "court_of_the_mute"
const ENCOUNTER := "res://resources/encounters/court_of_the_mute.tres"
const EXPECTED := ["mute_magistrate", "ash_scrivener", "bone_bailiff", "bone_bailiff"]
const COURT_FLOOR := preload("res://scripts/battle/court_of_the_mute_floor.gd")
const ART_LIBRARY := preload("res://scripts/battle/unit_animation_library.gd")
const OTHER_ARENA_EXPECTED := Rect2(Vector2(90, 284), Vector2(1080, 158))

func _ready() -> void:
	call_deferred("_run_boot")

func _run_boot() -> void:
	if not RunState.ACT1_CARD_IDS.has(CARD_ID):
		_abort("Court is missing from the live Act I deck")
		return
	var result_cases := 0
	for party_size in [1, 2, 3]:
		for formation in [0, 1]:
			RunState.reset_run()
			if not RunState.choose_protagonist("knight"):
				_abort("could not set hero")
				return
			for index in range(1, party_size):
				var role: String = RunState.HERO_ROLES[index]
				RunState.party_roles.append(role)
				RunState.hero_fates[role] = RunState.FATE_JOINED
			RunState.active_card_id = CARD_ID
			RunState.select_encounter(ENCOUNTER)
			RunState.combat_formation_by_card[CARD_ID] = formation
			var battle := BATTLE.instantiate() as Control
			battle.use_polished_enemy_art = false
			if battle == null:
				_abort("real Battle PackedScene missing")
				return
			add_child(battle)
			await get_tree().process_frame
			var selected: EncounterData = battle.get("encounter") as EncounterData
			var court: CourtVerdictController = battle.get("court_verdict_controller") as CourtVerdictController
			if selected == null or selected.encounter_id != CARD_ID or court == null:
				_abort("real Battle did not attach encounter-local verdict for %d-%d" % [party_size, formation])
				return
			if int(battle.get("enemy_formation_variant")) != formation:
				_abort("real Battle ignores authored formation")
				return
			if battle.get("black_lantern_light_controller") != null:
				_abort("foreign #38 lantern controller leaked into Court")
				return
			var enemy_roles: Array[String] = []
			var hero_count := 0
			var all: Array = battle.get("units")
			for entry in all:
				var actor := entry as BattleUnit
				if actor == null:
					_abort("not genuine BattleUnit")
					return
				if actor.team == 0:
					hero_count += 1
				else:
					enemy_roles.append(actor.visual_role)
					if actor.sprite_frames == null or actor.sprite_frames != ART_LIBRARY.get_frames(actor.visual_role):
						_abort("D267 Court enemy is not showing user-approved rich atlas: " + actor.visual_role)
						return
					for animation in ["idle", "walk", "attack", "hit", "death"]:
						if not actor.sprite_frames.has_animation(animation):
							_abort("D267 missing original Court animation: " + actor.visual_role + "/" + animation)
							return
			enemy_roles.sort()
			var expected := EXPECTED.duplicate()
			expected.sort()
			if enemy_roles != expected or hero_count != party_size or court.bailiffs.size() != 2:
				_abort("invalid roster size %d-%d, roles %s" % [party_size, formation, enemy_roles])
				return
			# D264 floor remains locked. Current Combat Planning chooses a compact
			# field mode for this low floor; measure its actual panel rather than the
			# retired fixed y=574 controls. No unit/team position can change.
			var expected_bounds: Rect2 = COURT_FLOOR.COMBAT_BOUNDS
			var actual_screen_bounds := Rect2(
				expected_bounds.position + COURT_FLOOR.UNITS_LAYER_OFFSET,
				expected_bounds.size
			)
			if actual_screen_bounds != COURT_FLOOR.SCREEN_COMBAT_BOUNDS:
				_abort("Court floor screen/local coordinate conversion mismatch")
				return
			if actual_screen_bounds.position.y < COURT_FLOOR.FLOOR_TOP_SCREEN_Y or actual_screen_bounds.end.y > COURT_FLOOR.FLOOR_BOTTOM_SCREEN_Y:
				_abort("Court combat rectangle overlaps decorative stairs")
				return
			var driver: Node = battle.combat_plan_controller
			if not is_instance_valid(driver) or not is_instance_valid(driver.ui):
				_abort("Court needs current Combat Planning")
				return
			var ui: CanvasLayer = driver.ui
			if not ui.field.is_visible_in_tree() or ui.overview.is_visible_in_tree() or not ui.preparation.is_visible_in_tree():
				_abort("Court must initially expose compact deployment field")
				return
			var frame_top: float = ui.preparation.get_global_rect().position.y - 5.0
			var initial_positions: Array[Vector2] = []
			for entry in all:
				var actor := entry as BattleUnit
				if actor == null or actor.combat_bounds != expected_bounds:
					_abort("Court unit not constrained to the lower stone floor")
					return
				if not expected_bounds.has_point(actor.position):
					_abort("Court unit spawned outside lower floor")
					return
				if not actor.global_position.is_equal_approx(actor.position + COURT_FLOOR.UNITS_LAYER_OFFSET):
					_abort("Court local spawn and actual screen transform differ")
					return
				# Same ring/name safety envelope as the live planner, with the actual panel.
				if actor.global_position.y + 56.0 > frame_top:
					_abort("Court unit or marker starts under compact preparation panel: %s" % actor.visual_role)
					return
				initial_positions.append(actor.position)
				if actor.team == 0:
					if actor.placement_bounds != COURT_FLOOR.PLACEMENT_BOUNDS:
						_abort("Court hero drag region does not match authored stone floor")
						return
					if not COURT_FLOOR.PLACEMENT_BOUNDS.has_point(actor.position):
						_abort("Court hero spawned outside stone-floor drag lane")
						return
			if not ui.open_plan_button.is_visible_in_tree() or ui.open_plan_button.disabled:
				_abort("Court field cannot open the plan")
				return
			ui.open_plan_button.pressed.emit()
			if not ui.overview.is_visible_in_tree() or ui.field.is_visible_in_tree() or ui.tiles.size() != party_size or not ui.start_button.is_visible_in_tree() or ui.start_button.disabled or not ui.field_button.is_visible_in_tree():
				_abort("Court current full plan or return field controls unavailable")
				return
			ui.field_button.pressed.emit()
			if not ui.field.is_visible_in_tree() or ui.overview.is_visible_in_tree():
				_abort("Court cannot clear the field again")
				return
			for index in all.size():
				var actor := all[index] as BattleUnit
				if actor.position != initial_positions[index] or actor.global_position.y + 56.0 > ui.preparation.get_global_rect().position.y - 5.0:
					_abort("Planning toggle changes actor placement or covers field")
					return
			print("D262_COURT_DEPLOYMENT_CASE: party=%d formation=%d compact_top=%.1f positions=%s" % [party_size, formation, frame_top + 5.0, initial_positions])
			if court.running or court.phase != "idle":
				_abort("verdict started during placement, before Fight")
				return
			if not court.scrivener.alive:
				_abort("expected original scrivener alive before Fight")
				return
			court.start_verdict()
			court.set_process(false)
			court.advance_battle(1.01)
			if court.phase != "warning":
				_abort("verdict warning absent in native Battle")
				return
			court.advance_battle(1.41)
			if court.phase != "active" or court.bailiffs[0].target != court.marked_hero or court.bailiffs[1].target != court.marked_hero:
				_abort("bailiffs ignored real Battle hero mark")
				return
			court.stop_verdict()
			if court.bailiffs[0].target != null or court.bailiffs[1].target != null:
				_abort("mark did not clear in real Battle")
				return
			battle.queue_free()
			await get_tree().process_frame
			result_cases += 1
	print("D262_COURT_REAL_BATTLE_PASS: 6 genuine Battle startup cases (solo/duo/trio x 2 formations); 4 actors, current compact/plan controls, warned + focused verdict only in Court")
	get_tree().quit(0)

func _abort(message: String) -> void:
	push_error("D262_COURT_REAL_BATTLE_FAIL: " + message)
	get_tree().quit(1)
