extends SceneTree
# Real resolved Act II event, natural 60Hz shared player, no seek loop.
var state: Node
var host: Control
var failures: Array[String] = []
func _initialize() -> void:
	call_deferred("_run")
func _check(ok: bool, label: String) -> void:
	if not ok:
		failures.append(label)
		push_error("QC02_ACTION_FAIL: " + label)
func _snapshot() -> Array:
	return [state.gold,state.hero_current_hp.duplicate(true),host.route.facts.duplicate(true),host.route.history.duplicate(true),host.route.debt]
func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=3 or args[1] not in ["A","B"] or args[2] not in ["restore","boat","pass"]:
		quit(1)
		return
	var out := args[0]
	var enabled := args[1]=="B"
	var outcome := args[2]
	var id := "act2_silent_millstone" if outcome=="restore" else "act2_fisher_smokehouse"
	root.size = Vector2i(1280,720)
	state = root.get_node("RunState")
	var save: GDScript = load("res://scripts/core/run_save_service.gd")
	var memory: GDScript = load("res://scripts/memory/memory_profile.gd")
	var archive: GDScript = load("res://scripts/core/wizard_archive.gd")
	save.shared=save.new()
	memory.shared=memory.new()
	archive.shared=archive.new()
	host=(load("res://scenes/dev/act2_southern_road_deck.tscn") as PackedScene).instantiate() as Control
	root.add_child(host)
	current_scene=host
	await process_frame
	host._show_start()
	_check(host.start_review(3,713),"real host")
	state.gold=100
	for data: Dictionary in host.RUN.CATALOG.data:
		if data.id==id:
			host.route.offered.assign([data])
			break
	_check(host.choose_card(id),"real card")
	_check(host.choose_event(outcome) and host.phase=="travel","real outcome")
	if not failures.is_empty():
		quit(1)
		return
	var movie: Control=host.screen.get_child(0)
	_check(movie.stage.event_id==id and movie.stage.action==outcome,"authored stage")
	var after := _snapshot()
	movie.travel_action_audio=enabled
	if enabled:
		movie._prepare_action_audio()
	var cues: Array = []
	var count := [0]
	movie.finished.connect(func(): count[0]+=1)
	var samples: Array = []
	for i in range(650):
		await process_frame
		if not is_instance_valid(movie) or movie.completed:
			break
		cues=movie.action_cues.duplicate(true)
		if i%60==0:
			samples.append({"elapsed":movie.elapsed,"party":str(movie.stage.party_feet),"caption":movie.text.text,"steps":movie.step_cues})
	await process_frame
	await process_frame
	_check(count[0]==1 and host.phase=="offer","single natural return")
	_check(_snapshot()==after,"no duplicate state change")
	_check(cues.size()==(2 if enabled and outcome!="pass" else 0),"exact positive or negative action coverage")
	_check(save.shared.path.is_empty() and memory.shared.path.is_empty() and archive.shared.path.is_empty(),"isolated profiles")
	var f := FileAccess.open(out.path_join("report.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"variant":args[1],"outcome":outcome,"cues":cues,"samples":samples,"failures":failures,"finished":count[0]}))
	f.close()
	print("QC02_ACTION_PASS" if failures.is_empty() else "QC02_ACTION_FAIL")
	quit(0 if failures.is_empty() else 1)
