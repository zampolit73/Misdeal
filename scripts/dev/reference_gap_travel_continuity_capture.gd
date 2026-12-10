extends SceneTree
# Actual shared player with authored film and real resolved outcome, isolated state.
var checks := 0
var failures: Array[String] = []
var observations: Array[Dictionary] = []
var out := ""
var state: Node
var host: Control

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures.append(label)
		push_error("Q07_NARRATIVE_FAIL: " + label)

func _snapshot() -> Array:
	return [state.gold,state.hero_current_hp.duplicate(true),host.route.facts.duplicate(true),host.route.history.duplicate(true),host.route.debt]

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		quit(1)
		return
	out = args[0]
	root.size = Vector2i(1280,720)
	state = root.get_node("RunState")
	var save: GDScript = load("res://scripts/core/run_save_service.gd")
	var memory: GDScript = load("res://scripts/memory/memory_profile.gd")
	var archive: GDScript = load("res://scripts/core/wizard_archive.gd")
	save.shared = save.new()
	memory.shared = memory.new()
	archive.shared = archive.new()
	host = (load("res://scenes/dev/act2_southern_road_deck.tscn") as PackedScene).instantiate() as Control
	root.add_child(host)
	current_scene = host
	await process_frame
	for case in [["act2_silent_millstone","restore"],["act2_fisher_smokehouse","boat"]]:
		host._show_start()
		_check(host.start_review(3,713),"isolated real host")
		state.gold = 100
		for data: Dictionary in host.RUN.CATALOG.data:
			if data.id == case[0]:
				host.route.offered.assign([data])
				break
		_check(host.choose_card(case[0]),"actual card")
		_check(host.choose_event(case[1]) and host.phase == "travel","actual resolved film")
		var movie: Control = host.screen.get_child(0)
		_check(movie.stage.event_id == case[0] and movie.stage.action == case[1],"actual stage")
		var after := _snapshot()
		movie.set_process(false)
		movie.travel_continuity = true
		movie._prepare_continuity()
		movie._update_continuity(0.0)
		_check(movie.stage.modulate.r < 0.01 and is_instance_valid(movie._footstep) and movie._footstep.stream != null,"fade and registered audio")
		for i in range(576):
			movie.elapsed = minf(float(i+1)/60.0,9.6)
			movie.stage.seek(movie.elapsed)
			movie._update_continuity(1.0/60.0)
			movie._update_copy()
			if i == 119 or i == 479:
				await process_frame
				await RenderingServer.frame_post_draw
				var name: String = str(case[1])+"_%d" % i
				var img := root.get_texture().get_image()
				_check(img.save_png(out.path_join(name+".png")) == OK,name)
				observations.append({"frame":name,"steps":movie.step_cues,"text":movie.text.text})
		_check(movie.stage.modulate.r < 0.01,"end fade")
		_check(movie.step_cues > 0,"actual visible walk contact cues")
		_check(_snapshot()==after,"unchanged event during travel")
		var count := [0]
		movie.finished.connect(func(): count[0]+=1)
		movie._finish()
		movie._finish()
		_check(count[0]==1 and not movie._footstep.playing,"single completion and sound cleanup")
		await process_frame
		await process_frame
		_check(host.phase=="offer" and _snapshot()==after,"return to next cards unchanged")
	_check(save.shared.path.is_empty() and memory.shared.path.is_empty() and archive.shared.path.is_empty(),"isolated profiles")
	var f := FileAccess.open(out.path_join("observations.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"checks":checks,"failures":failures,"observations":observations}))
	f.close()
	print("Q07_NARRATIVE_CAPTURE_PASS" if failures.is_empty() else "Q07_NARRATIVE_FAIL")
	quit(0 if failures.is_empty() else 1)
