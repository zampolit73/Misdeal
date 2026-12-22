extends SceneTree
## Production Catalog -> Router -> Transition; the navigation probe replaces Table rendering.
const CATALOG := preload("res://scripts/travel/travel_catalog.gd")
const RELIC := preload("res://scripts/travel/cinematic_v5/relic_v5.gd")
const PARTIES := [["knight"],["mage","ranger"],["knight","ranger","mage"]]
class NavigationProbe extends Node:
	var _busy := false
	var paths: Array[String] = []
	func change_to(path: String) -> void:
		paths.append(path)
var checks := 0
var failures := 0
var cases := 0

func _initialize() -> void:
	preload("res://scripts/travel/travel_chrome.gd").full_capture = true
	_run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func _context(id: String, party: Array, action: String, jack: bool) -> Dictionary:
	var presentation := {"jack_companion":jack}
	var outcome := action
	if id=="debtor_bones" and action.begins_with("gamble"):
		outcome = "gamble"
		presentation["roll_success"] = action=="gamble_success"
	return CATALOG.context_for(id,outcome,party,"wizard test",false,presentation)

func _cue_count(view: Node, cue: String) -> int:
	var sample: AudioStream = root.get_node("SoundDirector").act1_sample(cue)
	var count := 0
	for child in view.get_children():
		if child is AudioStreamPlayer and child.stream == sample:
			count += 1
	return count

func _route(router: Script, probe: Node, id: String, party: Array, action: String, jack: bool) -> void:
	var ctx := _context(id,party,action,jack)
	_check(not ctx.is_empty() and ctx.get("visual_action","")==action,"catalog resolves committed action")
	var owner := Node.new()
	root.add_child(owner)
	var before: int = probe.paths.size()
	router.after_resolution(owner,ctx)
	router.after_resolution(owner,ctx)
	var view := root.get_node_or_null("TravelTransition")
	_check(view!=null and view.available and is_instance_valid(view.relic_v5),"production selects relic V5 "+id+"/"+action)
	if view==null or not view.available or not is_instance_valid(view.relic_v5):
		if view!=null: view.finish()
		await process_frame
		owner.free()
		return
	cases += 1
	view.set_process(false)
	var film: Node2D = view.relic_v5
	_check(not is_instance_valid(view.forge_v5) and not is_instance_valid(view.merchant_v5) and not is_instance_valid(view.road_v5) and not is_instance_valid(view.camp_v5),"renderers mutually exclusive")
	_check(view.context==ctx and film.roles==party and film.action==action and film.scene_id==id,"actual context unchanged")
	_check(is_instance_valid(film.jack)==(jack and "ranger" in party),"actual companion only")
	_check(film.plate.texture.get_size()==Vector2(1280,720) and is_instance_valid(film.transactions),"approved continuous art")
	_check(is_equal_approx(view.duration(),RELIC.DURATION),"approved movie clock")
	_check(view.composition.get_node_or_null("RelicV5Picture")!=null and view.skip_button.get_parent()==view.composition,"movie below travel UI")
	_check(view.caption.text==ctx.narration_text and view.wizard.text==ctx.wizard_line,"real narration retained")
	var initial_dice := _cue_count(view,"dice")
	view._process(2.46)
	_check(_cue_count(view,"dice")==initial_dice+int(action.begins_with("gamble")),"dice cue at approach")
	view._process(0.75)
	_check(not film.prop_changed and film.visible_roles.size()==party.size(),"pre-handoff party")
	var cues := ["coins","metal","cloth-hit","bones","dice"]
	var counts := {}
	for cue in cues: counts[cue] = _cue_count(view,cue)
	paused = true
	view._process(0.5)
	_check(is_equal_approx(view.elapsed,3.21),"pause holds clock")
	paused = false
	view._process(0.02)
	_check(film.visible_roles.size()==party.size() and film.prop_changed==(action!="leave"),"actual outcome state")
	var expected := "coins" if action in ["gold","safe","gamble_success"] else ("bones" if action=="break" and id=="debtor_bones" else ("metal" if action in ["break","melt","wear","refuse"] else ("cloth-hit" if action in ["blood","gamble_failure"] else "")))
	for cue in cues:
		_check(_cue_count(view,cue)==int(counts[cue])+int(cue==expected),"committed handoff cue")
	view._process(0.02)
	for cue in cues:
		_check(_cue_count(view,cue)==int(counts[cue])+int(cue==expected),"cue once")
	var calls := [0]
	view.finished.connect(func(): calls[0]+=1)
	if action=="leave":
		view._process(RELIC.DURATION)
	else:
		var key := InputEventKey.new()
		key.pressed = true
		key.keycode = KEY_ESCAPE if cases%2==0 else KEY_SPACE
		view._input(key)
	view.finish()
	_check(calls[0]==1 and probe.paths.size()==before+1,"one finish and one navigation")
	_check(probe.paths.back()=="res://scenes/table/table.tscn","returns to Table")
	await process_frame
	_check(root.get_node_or_null("TravelTransition")==null,"overlay cleaned")
	owner.free()

func _fallback(router: Script, probe: Node, ctx: Dictionary) -> void:
	var owner := Node.new()
	root.add_child(owner)
	var before: int = probe.paths.size()
	router.after_resolution(owner,ctx)
	var view := root.get_node_or_null("TravelTransition")
	_check(view!=null and view.available and not is_instance_valid(view.relic_v5) and is_equal_approx(view.duration(),4.0),"missing or unaccepted scene stays V4")
	if view!=null:
		_check(view.composition.get_node_or_null("RelicV5Picture")==null and view.panorama!=null,"only legacy picture remains")
		view.finish()
	await process_frame
	_check(probe.paths.size()==before+1,"fallback navigates once")
	owner.free()

func _run() -> void:
	var router := load("res://scripts/core/scene_router.gd") as Script
	var original := root.get_node_or_null("SceneTransition")
	if original!=null: original.name="OriginalTransitionQA"
	var probe := NavigationProbe.new()
	probe.name="SceneTransition"
	root.add_child(probe)
	if "--fallback-only" in OS.get_cmdline_user_args():
		# In a disposable checkout only: run with the relic profile missing.
		for id in RELIC.RELIC_IDS:
			await _fallback(router,probe,_context(id,["knight"],RELIC.relic_actions(id,["knight"])[0],false))
	else:
		for id in RELIC.RELIC_IDS:
			for party in PARTIES:
				for action in RELIC.relic_actions(id,party):
					await _route(router,probe,id,party,action,"ranger" in party)
			await _route(router,probe,id,["ranger"],RELIC.relic_actions(id,["ranger"])[0],false)
			var legacy := (load("res://scenes/travel/travel_transition.tscn") as PackedScene).instantiate()
			legacy.context=_context(id,["knight"],RELIC.relic_actions(id,["knight"])[0],false)
			root.add_child(legacy)
			_check(legacy.available and not is_instance_valid(legacy.relic_v5) and is_equal_approx(legacy.duration(),4.0),"direct F6 remains V4")
			legacy.free()
	probe.free()
	if original!=null: original.name="SceneTransition"
	_finish_after_audio.call_deferred()


func _finish_after_audio() -> void:
	# QA-only: the last overlay and its voices are already disposed.
	# Let pending audio-server cleanup run on real wall time, even under
	# --fixed-fps. Print the terminal result only after the bounded drain.
	var started := Time.get_ticks_msec()
	while Time.get_ticks_msec() - started < 250:
		await process_frame
		OS.delay_msec(1)
	print("TRAVEL_RELIC_V5_LIVE_SMOKE: %d contexts · %d checks · %d failures"%[cases,checks,failures])
	quit(0 if failures==0 else 1)
