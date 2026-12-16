extends SceneTree
## QA branch only. Compare simulation ticks, not screenshots.
## Use --fixed-fps 60 and an isolated XDG_DATA_HOME.

func _initialize() -> void:
	call_deferred("go")

func go() -> void:
	var state = root.get_node("RunState")
	var catalog = load("res://scripts/core/act2_southern_road_run.gd")
	var total = 0
	var pairs = 0
	var checks = 0
	for key: String in ["three_stone_knocks", "signal_horn"]:
		var variant := 0
		var id := "act2_" + key
		var img := Image.new()
		var d := img.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://docs/qa/arena_scale_pass/v10/" + key + ".webp"))
		assert(d == OK)
		var alt := ImageTexture.create_from_image(img)
		for party in [["knight", "ranger", "mage"], ["ranger", "mage", "knight"], ["mage", "knight", "ranger"], ["knight","ranger"], ["knight","mage"], ["ranger","mage"], ["knight"], ["ranger"], ["mage"]]:
			var prev = []
			for version in [0, 1]:
				state.reset_run()
				seed(283)
				state.choose_protagonist(party[0])
				if party.size() > 1: state.recruit_companion(party[1], "Scale QA")
				if party.size() > 2: state.recruit_companion(party[2], "Scale QA")
				state.active_card_id = id
				state.select_encounter("")
				state.combat_formation_by_card[id] = variant
				var b = load("res://scenes/battle/battle.tscn").instantiate()
				b.set_script(load("res://scripts/dev/act2_deck_battle.gd"))
				for row in catalog.CATALOG.data:
					if row.id == id: b.road_card = row
				b.road_facts = {}
				b.isolated_encounter_review = true
				root.add_child(b)
				for f in 12:await process_frame
				assert(b.enemy_formation_variant == variant)
				assert(b.battle_backdrop.texture.resource_path.ends_with("/" + key + ".webp"))
				if version == 1:
					b.battle_backdrop.texture = alt
				var trace = []
				b.combat_plan_controller.start_planned_battle()
				for f in 4800:
					await process_frame
					var tick = [b.combat_elapsed, b.battle_wave_index, b.combat_live, b.wave_intermission, b.battle_finished, b.objective_recovered, b.encounter.second_wave_unit_paths.size()]
					for u in b.units:
						if is_instance_valid(u): tick.append([u.team, u.visual_role, u.position, u.hp, u.alive])
					trace.append(var_to_bytes(tick))
					if b.battle_finished: break
					if b.wave_intermission: b.combat_plan_controller.start_planned_battle()
				assert(b.battle_finished)
				if version == 0: prev = trace
				else:
					assert(prev.size() == trace.size())
					for i in trace.size():
						assert(prev[i] == trace[i])
					pairs += 1
					checks += trace.size()
					print("MATCH ", key, " ", party, " ", trace.size(), " ticks, wave ", b.battle_wave_index, " count ", b.encounter.second_wave_unit_paths.size(), " intercepted ", b.objective_recovered)
				total += 1
				b.queue_free()
				await process_frame
				await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(180)
	print("TRACE OK ", total, " battles ", pairs, " pairs ", checks, " ticks")
	quit()
