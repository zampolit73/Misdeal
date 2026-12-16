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
	for key in ["snare_on_trail", "pine_marks", "sack_under_canvas", "sealed_granary"]:
		var id = "act2_" + key
		var native = key in ["sack_under_canvas", "sealed_granary"]
		var alt: Texture2D
		if native:
			alt = load("res://assets/pixel/battle/arenas/act2_southern_road/" + key + ".webp")
		else:
			var img = Image.new()
			var d = img.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://docs/qa/arena_scale_pass/v8/" + key + ".webp"))
			assert(d == OK)
			alt = ImageTexture.create_from_image(img)
		for party in [["knight", "ranger", "mage"], ["ranger", "mage", "knight"], ["mage", "knight", "ranger"]]:
			var prev = []
			for version in [0, 1]:
				state.reset_run()
				seed(283)
				state.choose_protagonist(party[0])
				state.recruit_companion(party[1], "Scale QA")
				state.recruit_companion(party[2], "Scale QA")
				state.active_card_id = id
				state.select_encounter("")
				state.combat_formation_by_card[id] = 0
				var b = load("res://scenes/battle/battle.tscn").instantiate()
				b.set_script(load("res://scripts/dev/act2_deck_battle.gd"))
				for row in catalog.CATALOG.data:
					if row.id == id: b.road_card = row
				b.road_facts = {}
				b.isolated_encounter_review = true
				root.add_child(b)
				for f in 12:await process_frame
				if (version == 0 and native) or (version == 1 and not native):
					b.battle_backdrop.texture = alt

				if (version == 1 and native) or (version == 0 and not native):
					var suffix := "_v7.webp" if native else ".webp"
					assert(b.battle_backdrop.texture.resource_path.ends_with("/" + key + suffix))
				var trace = []
				b.combat_plan_controller.start_planned_battle()
				for f in 4800:
					await process_frame
					var tick = [b.combat_elapsed, b.battle_wave_index, b.combat_live, b.wave_intermission, b.battle_finished, b.trap_armed, b.trap_consumed, b.snare_left]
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
					print("MATCH ", key, " ", party[0], " ", trace.size(), " ticks")
				total += 1
				b.queue_free()
				await process_frame
				await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(180)
	print("TRACE OK ", total, " battles ", pairs, " pairs ", checks, " ticks")
	quit()
