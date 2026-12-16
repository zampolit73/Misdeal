extends SceneTree
## QA branch only. Compare simulation ticks, not screenshots.
## Use --fixed-fps 60 and an isolated XDG_DATA_HOME.

const ROOT := "res://docs/qa/arena_scale_pass/v14/"

func _initialize() -> void:
	call_deferred("go")

func go() -> void:
	# Enter the same process-frame phase before instancing the first scene and all following scenes.
	await process_frame
	var state = root.get_node("RunState")
	var catalog = load("res://scripts/core/act2_southern_road_run.gd")
	var total = 0
	var pairs = 0
	var checks = 0
	for key: String in ["white_dust", "snare_on_trail", "signal_horn"]:
		var variant := 0
		var id := "act2_" + key
		var img := Image.new()
		var err := img.load_webp_from_buffer(FileAccess.get_file_as_bytes(ROOT + key + ".webp"))
		assert(err == OK and img.get_size() == Vector2i(1280,720))
		var alt := ImageTexture.create_from_image(img)
		for party in [["knight", "ranger", "mage"], ["ranger", "mage", "knight"], ["mage", "knight", "ranger"], ["knight","ranger"], ["knight","mage"], ["ranger","mage"]]:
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
				b.set_script(load("res://scripts/dev/act2_deck_battle.gd" if version == 0 else "res://scripts/dev/act2_readability_v14.gd"))
				for row in catalog.CATALOG.data:
					if row.id == id: b.road_card = row
				b.road_facts = {}
				b.isolated_encounter_review = true
				root.add_child(b)
				for f in 12:await process_frame
				assert(b.enemy_formation_variant == variant)
				assert(b.battle_backdrop.texture.resource_path.ends_with("/" + key + ".webp"))
				b.battle_backdrop.texture = alt
				var trace = []
				var consumed_at := -1
				b.combat_plan_controller.start_planned_battle()
				for f in 4800:
					await process_frame
					var tick = [b.combat_elapsed, b.battle_wave_index, b.combat_live, b.wave_intermission, b.battle_finished, b.trap_armed, b.trap_consumed, b.snare_left, b.trap_hits, b.objective_recovered, b.encounter.second_wave_unit_paths.size()]
					for node in get_nodes_in_group("combat_float_readouts"):
						if node.get_parent().get_parent() != b.units_layer: continue
						tick.append([node.text, node.global_position, node.get_parent().modulate.a, node.size])
					if b.trap_consumed and consumed_at < 0: consumed_at = f
					for u in b.units:
						if is_instance_valid(u):
							tick.append([u.team, u.visual_role, u.position, u.hp, u.alive, u.enraged])
					trace.append(var_to_bytes(tick))
					if b.battle_finished: break
					if b.wave_intermission: b.combat_plan_controller.start_planned_battle()
				assert(b.battle_finished)
				if version == 0: prev = trace
				else:
					assert(prev.size() == trace.size())
					for i in trace.size():
						if prev[i] != trace[i]:
							print(i, " diff ", bytes_to_var(prev[i]), " / ", bytes_to_var(trace[i]))
							quit(1)
							return
					pairs += 1
					checks += trace.size()
					print("MATCH ", key, " ", party, " ", trace.size(), " ticks wave ", b.battle_wave_index, " trap ", consumed_at, " intercepted ", b.objective_recovered, " next ", b.encounter.second_wave_unit_paths.size())
				total += 1
				b.queue_free()
				await process_frame
				await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(180)
	print("TRACE OK ", total, " battles ", pairs, " pairs ", checks, " ticks")
	quit()
