extends "res://scripts/dev/battery_campaign_rear_depth_run.gd"
## Real natural VI/VII battle, ordinary reward actions and full campaign.
## The early arm returns to Main from the winning battle before Reward mounts.
var early := OS.get_environment("MISDEAL_REWARD_EARLY")=="1"
var early_left := false
var early_clicked := false
var mounted := false

func _capture_reward(kind: String, phase: String, options: Array = []) -> bool:
	var data: Dictionary=save.read_slot(state)
	var live: Dictionary=state.act1_random.receipt()
	var expected: Dictionary=save.snapshot(state)
	var diffs: Array=[]
	if not data.is_empty():
		for key in expected.state:
			if expected.state[key]!=data.state.get(key): diffs.append(key)
	var rng_diff: Array=[]
	if data.has("qa_act1_rng"):
		for key in live.states:
			if live.states[key]!=data.qa_act1_rng.states[key]: rng_diff.append(key)
	if data.is_empty() or data.scene!="res://scenes/reward/reward.tscn" or data.phase!=phase or not diffs.is_empty() or rng_diff.any(func(key): return key!="cosmetic"):
		_fail("noncanonical actual "+kind+" reward checkpoint "+str({"phase":data.get("phase"),"expected":phase,"fields":diffs,"rng_diff":rng_diff}))
		return false
	# Cosmetic draws intentionally depend on mounted animation timing.
	# Retain the exact on-disk cosmetic state as evidence, never conflate
	# it with the three exact gameplay streams.
	print("NATURAL_REWARD_CHECKPOINT "+JSON.stringify({"kind":kind,"phase":phase,"options":options,"receipt":_checkpoint_receipt(),"disk_cosmetic":str(data.qa_act1_rng.states.cosmetic),"live_cosmetic":str(live.states.cosmetic)}))
	return true

func _log(kind: String, fields: Dictionary = {}) -> void:
	super._log(kind,fields)
	if kind=="battle_result" and _should_replace() and fields.get("won",false):
		_capture_reward("victory",save.initial_reward_phase(state))

func _click(button: Variant, kind: String, data: Dictionary = {}) -> bool:
	if early and not early_left and kind=="battle_continue" and _should_replace():
		early_left=true
		root.get_node("SceneTransition").change_to("res://scenes/main/main.tscn")
		print("NATURAL_REWARD_EARLY leave")
		return true
	return super._click(button,kind,data)

func _control_scene_action(scene: Node, path: String) -> bool:
	if early_left and not early_clicked and path=="main":
		if _click(scene.get_node_or_null("ContinueButton"),"early_reward_continue"):
			early_clicked=true
			print("NATURAL_REWARD_EARLY continue")
		return true
	if path=="reward" and _should_replace() and not mounted:
		if not _capture_reward("mounted",scene.reward_mode,scene.option_ids):
			return true
		mounted=true
	return super._control_scene_action(scene,path)

func _finish(status: String) -> void:
	if not mounted or (early and not early_clicked):
		_fail("missing natural reward proof")
		return
	# Headless fixed-fps advances gameplay faster than the real audio mixer.
	# Let final one-shots complete, then emit the same terminal summary.
	var deadline:=Time.get_ticks_msec()+1000
	while Time.get_ticks_msec()<deadline:
		await process_frame
		OS.delay_msec(5)
		RenderingServer.frame_post_draw.emit()
	await super._finish(status)
