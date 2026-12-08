extends SceneTree
## Independent cold checkpoint restore and rejection of malformed/mixed saves.
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, reason: String) -> bool:
	checks+=1
	if not ok:
		push_error("ACT1_REPLAY_SMOKE_FAIL: "+reason)
		quit(1)
	return ok

func _run() -> void:
	var state: Node=root.get_node("RunState")
	var save: RefCounted=load("res://scripts/core/run_save_service.gd").instance()
	if OS.get_user_data_dir().begins_with("/tmp/misdeal-ordinary-"):
		if _check(not state.enable_qa_act1_random(29016) and not state.act1_random.enabled() and not save.snapshot(state).has("qa_act1_rng"),"ordinary activation refused"):
			print("ACT1_REPLAY_SMOKE_PASS ",checks)
			quit(0)
		return
	if not _check(OS.get_user_data_dir().begins_with("/tmp/misdeal-control-"),"isolation"):
		return
	save.path="user://random_replay_test.json"
	if not _check(not state.act1_random.enabled() and not save.snapshot(state).has("qa_act1_rng"),"ordinary state/schema unchanged"):
		return
	if not _check(state.enable_qa_act1_random(29016),"explicit activation"):
		return
	state.reset_run()
	if not _check(state.choose_protagonist("knight"),"real protagonist"):
		return
	state.get_offer_cards()
	if not _check(save.write_slot(state),"atomic checkpoint"):
		return
	var saved: Dictionary=save.read_slot(state)
	if not _check(not saved.is_empty() and saved.qa_act1_rng==state.act1_random.receipt(),"exact 64-bit disk state"):
		return
	var expected: Array=[]
	for domain in ["campaign","reward","combat"]:
		expected.append(state.act1_random.integer(domain,"test_next",0,1000000))
	# Deliberately perturb visual and global RNG, plus every gameplay stream.
	for i in 73:
		state.act1_random.interval("cosmetic","test_idle",0.0,1.0)
		randi()
	for domain in ["campaign","reward","combat"]:
		state.act1_random.integer(domain,"test_perturb",0,1000000)
	if not _check(save.apply_slot(state,saved),"actual Continue restore"):
		return
	if not _check(save.snapshot(state).state==saved.state and state.act1_random.receipt()==saved.qa_act1_rng,"full state restored"):
		return
	for i in expected.size():
		if not _check(state.act1_random.integer(["campaign","reward","combat"][i],"test_next",0,1000000)==expected[i],"next draw exact"):
			return
	var cold: RefCounted=load("res://scripts/core/act1_random_streams.gd").new()
	cold.restore(saved.qa_act1_rng)
	for i in expected.size():
		if not _check(cold.integer(["campaign","reward","combat"][i],"test_next",0,1000000)==expected[i],"cold stream restart"):
			return
	for key in ["campaign","reward","combat"]:
		var corrupt:=saved.duplicate(true)
		corrupt.qa_act1_rng.states[key]="rounded or invalid"
		if not _check(not save.validate(corrupt,state),"malformed stream rejected"):
			return
	var missing:=saved.duplicate(true)
	missing.erase("qa_act1_rng")
	if not _check(not save.validate(missing,state),"missing RNG rejected"):
		return
	state.act1_random.streams.clear()
	if not _check(not save.validate(saved,state) and save.validate(missing,state),"live/QA save isolation"):
		return
	seed(123456)
	var global_expected:=randi()
	seed(123456)
	state.act1_random.integer("campaign","legacy",0,1)
	# Explicitly prove legacy wrapper uses the unchanged global RNG call.
	var after:=randi()
	seed(123456)
	randi_range(0,1)
	if not _check(after==randi(),"legacy global draw sequence"):
		return
	seed(123456)
	if not _check(global_expected==randi(),"legacy seed baseline"):
		return
	print("ACT1_REPLAY_SMOKE_PASS ",checks)
	quit(0)
