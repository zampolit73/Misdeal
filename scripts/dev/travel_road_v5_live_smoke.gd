extends SceneTree
## Production Catalog -> Router -> Transition; the navigation probe replaces Table rendering.
const CATALOG := preload("res://scripts/travel/travel_catalog.gd")
const ROAD := preload("res://scripts/travel/cinematic_v5/road_v5.gd")
const PARTIES := [["knight"],["ranger"],["mage"],["knight","ranger"],["knight","mage"],["ranger","mage"],["knight","ranger","mage"]]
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
	if id=="rattling_bridge":
		presentation.visual_action = "rush" if action.begins_with("rush_") else action
		presentation.roll_success = action=="rush_success"
		presentation.recruitment = action in ["recruit","loot_recruitment","abandon"]
	elif id=="whispering_well":
		presentation.batch_03_action = action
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
	_check(view!=null and view.available and is_instance_valid(view.road_v5),"production selects road V5 "+id+"/"+action)
	if view==null or not view.available or not is_instance_valid(view.road_v5):
		if view!=null: view.finish()
		await process_frame
		owner.free()
		return
	cases += 1
	view.set_process(false)
	var film: Node2D = view.road_v5
	_check(not is_instance_valid(view.forge_v5) and not is_instance_valid(view.merchant_v5),"renderers mutually exclusive")
	_check(view.context==ctx and film.roles==party and film.action==action and film.scene_id==id,"actual context unchanged")
	_check(is_instance_valid(film.jack)==(jack and "ranger" in party),"actual companion only")
	_check(is_equal_approx(view.duration(),ROAD.DURATION),"approved movie clock")
	_check(view.composition.get_node_or_null("RoadV5Picture")!=null and view.skip_button.get_parent()==view.composition,"movie below travel UI")
	_check(view.caption.text==ctx.narration_text and view.wizard.text==ctx.wizard_line,"real narration retained")
	_check(view.wizard.get_theme_font("font") == preload("res://scripts/ui/misdeal_typography.gd").face(false, true), "spoken face")
	_check(view.caption.get_rect().end.y <= view.wizard.position.y and view.wizard.get_rect().end.y <= 720, "subtitles clear")
	_check(view.wizard.mouse_filter == Control.MOUSE_FILTER_IGNORE and view.caption.mouse_filter == Control.MOUSE_FILTER_IGNORE, "non-interactive subtitles")
	var canonical_rescue := id=="whispering_well" and action.begins_with("rescue_")
	var canonical_loss := id=="whispering_well" and action=="leave_lost"
	_check(film.well_recovery_preview==canonical_rescue and film.well_loss_preview==canonical_loss,"canonical Mage only in three accepted Well branches")
	if id=="rattling_bridge":
		view._process(0.70)
		_check(_cue_count(view,"wood-step")==1 and _cue_count(view,"stone-step")==0,"wood contact on bridge")
		view._process(2.51)
	else:
		view._process(3.21)
	if canonical_rescue or canonical_loss:
		_check(film.waiting_layer.visible and film.waiting_layer.texture==film.well_mage_poses[0],"same approved Mage before committed outcome")
	_check(film.visible_roles.size()==party.size()-int(not film.joining.is_empty()),"pre-handoff party")
	_check(not film.prop_changed,"no premature outcome")
	var creak := _cue_count(view,"creak")
	var coins := _cue_count(view,"coins")
	var step := _cue_count(view,"stone-step")
	paused = true
	view._process(0.5)
	_check(is_equal_approx(view.elapsed,3.21),"pause holds clock")
	paused = false
	view._process(0.02)
	if canonical_rescue:
		_check(film.actors.mage.visible and film.actors.mage.texture==film.well_mage_poses[1] and not film.waiting_layer.visible,"same Mage climbs, no duplicate")
	elif canonical_loss:
		_check(film.waiting_layer.visible and film.well_rim.visible and not film.actors.has("mage") and not is_instance_valid(film.sink_layer),"canonical Mage sinks, never joins party")
	_check(film.visible_roles.size()==party.size(),"actual post-handoff party")
	_check(film.prop_changed==(action not in ["careful","abandon","leave","untouched"]),"actual outcome state")
	var expect_creak := id=="rattling_bridge" and action in ["rush_failure","recruit"]
	var expect_coins := action in ["rush_success","scavenge","loot_recruitment","rescue_gold","pay_refund","pay_upgrade","pay_relic","safe","greedy","all_in"]
	_check(_cue_count(view,"creak")==creak+int(expect_creak) and _cue_count(view,"coins")==coins+int(expect_coins),"committed handoff cue")
	view._process(0.02)
	_check(_cue_count(view,"creak")==creak+int(expect_creak) and _cue_count(view,"coins")==coins+int(expect_coins),"cue once")
	if id=="lost_purse":
		_check(film.shot=="detail" and _cue_count(view,"stone-step")==step,"detail shot suppresses footsteps")
		view._process(1.0)
		_check(film.shot=="departure","departure camera")
	var calls := [0]
	view.finished.connect(func(): calls[0]+=1)
	if action in ["leave","careful","untouched"]:
		view._process(ROAD.DURATION)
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

func _fallback(router: Script, probe: Node, id: String, action: String, party: Array = ["knight"]) -> void:
	var owner := Node.new()
	root.add_child(owner)
	var before: int = probe.paths.size()
	router.after_resolution(owner,_context(id,party,action,false))
	var view := root.get_node_or_null("TravelTransition")
	_check(view!=null and view.available and not is_instance_valid(view.road_v5) and is_equal_approx(view.duration(),4.0),"missing V5 profile or Mage atlas falls back to V4")
	if view!=null:
		_check(view.composition.get_node_or_null("RoadV5Picture")==null and view.panorama!=null,"only legacy picture remains")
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
	var fallback_only := "--fallback-only" in OS.get_cmdline_user_args()
	var basic := ["careful","leave","untouched"]
	if "--missing-well-atlas" in OS.get_cmdline_user_args():
		for action in ["rescue_blood","rescue_gold"]:
			await _fallback(router,probe,"whispering_well",action,["knight","mage"])
		await _fallback(router,probe,"whispering_well","leave_lost")
	elif fallback_only:
		# Temporarily remove road_batch.json only in a disposable fixture.
		for i in ROAD.IDS.size():
			await _fallback(router,probe,ROAD.IDS[i],basic[i])
	else:
		for i in ROAD.IDS.size():
			var id: String = ROAD.IDS[i]
			for party in PARTIES:
				for action in ROAD.scene_actions(id,party):
					await _route(router,probe,id,party,action,"ranger" in party)
			await _route(router,probe,id,["ranger"],basic[i],false)
			var legacy := (load("res://scenes/travel/travel_transition.tscn") as PackedScene).instantiate()
			legacy.context=_context(id,["knight"],basic[i],false)
			root.add_child(legacy)
			_check(legacy.available and not is_instance_valid(legacy.road_v5) and is_equal_approx(legacy.duration(),4.0),"direct F6 remains V4")
			legacy.free()
	probe.free()
	if original!=null: original.name="SceneTransition"
	# Let the dummy audio mixer release the final cue before headless exit.
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(200)
	await process_frame
	print("TRAVEL_ROAD_V5_LIVE_SMOKE: %d contexts · %d checks · %d failures (fallback-only=%s)"%[cases,checks,failures,fallback_only])
	quit(0 if failures==0 else 1)
