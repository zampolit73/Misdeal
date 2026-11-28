extends SceneTree
## Actual Catalog -> SceneRouter -> production Travel transition. Table is a navigation probe.
const CATALOG := preload("res://scripts/travel/travel_catalog.gd")
const RESCUE := preload("res://scripts/travel/cinematic_v5/rescue_v5.gd")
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
	_run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func _context(id: String, party: Array, action: String, jack: bool) -> Dictionary:
	return CATALOG.context_for(id,action,party,"wizard test",false,{"batch_03_action":action,"jack_companion":jack})

func _cue_count(view: Node, cue: String) -> int:
	var sample: AudioStream = root.get_node("SoundDirector").act1_sample(cue)
	var count := 0
	for child in view.get_children():
		if child is AudioStreamPlayer and child.stream == sample: count += 1
	return count

func _route(router: Script, probe: Node, id: String, party: Array, action: String, jack: bool) -> void:
	var ctx := _context(id,party,action,jack)
	_check(not ctx.is_empty() and ctx.get("visual_action","")==action,"committed Batch03 context")
	var owner := Node.new()
	root.add_child(owner)
	var before: int = probe.paths.size()
	router.after_resolution(owner,ctx)
	router.after_resolution(owner,ctx)
	var view := root.get_node_or_null("TravelTransition")
	_check(view!=null and view.available and is_instance_valid(view.rescue_v5),"production selects rescue V5 "+id+"/"+action)
	if view==null or not view.available or not is_instance_valid(view.rescue_v5):
		if view!=null: view.finish()
		await process_frame
		owner.free()
		return
	cases += 1
	view.set_process(false)
	var film: Node2D = view.rescue_v5
	_check(not is_instance_valid(view.forge_v5) and not is_instance_valid(view.merchant_v5) and not is_instance_valid(view.road_v5) and not is_instance_valid(view.camp_v5) and not is_instance_valid(view.relic_v5) and not is_instance_valid(view.ritual_v5) and not is_instance_valid(view.final_v5),"renderers mutually exclusive")
	_check(view.context==ctx and film.roles==party and film.action==action and film.scene_id==id,"actual context unchanged")
	_check(is_instance_valid(film.jack)==(action=="recruited" if id=="jack" else (jack and "ranger" in party)),"actual companion only")
	_check(is_equal_approx(view.duration(),RESCUE.DURATION),"approved movie clock")
	_check(view.composition.get_node_or_null("RescueV5Picture")!=null and view.skip_button.get_parent()==view.composition,"movie below travel UI")
	_check(view.caption.text==ctx.narration_text and view.wizard.text==ctx.wizard_line,"real narration retained")
	view._process(3.21)
	_check(film.visible_roles.size()==party.size()-int(not film.joining.is_empty()) and not film.prop_changed,"pre-handoff party")
	if id=="black_altar" and (action.begins_with("rescue_") or action=="abandon_loot"):
		_check(film.waiting_layer.texture==film.altar_recovery[0],"approved canonical reclining Mage in production")
	var metal := _cue_count(view,"metal")
	var coins := _cue_count(view,"coins")
	paused = true
	view._process(0.5)
	_check(is_equal_approx(view.elapsed,3.21),"pause holds clock")
	paused = false
	view._process(0.02)
	_check(film.visible_roles.size()==party.size(),"actual post-handoff party")
	var expected_metal := id=="chained_prisoner" and action in ["recruit","mentor","chains_relic","chains_empty","loot_recruitment","loot"]
	var expected_coins := (id=="black_altar" and action=="rescue_gold") or (id=="jack" and action=="token")
	_check(_cue_count(view,"metal")==metal+int(expected_metal) and _cue_count(view,"coins")==coins+int(expected_coins),"exact approved handoff cue")
	view._process(0.02)
	_check(_cue_count(view,"metal")==metal+int(expected_metal) and _cue_count(view,"coins")==coins+int(expected_coins),"cue once")
	if id=="black_altar" and action.begins_with("rescue_"):
		_check(film.actors.mage.texture==film.altar_recovery[1] and not film.waiting_layer.visible,"one same Mage during recovery")
	elif id=="black_altar" and action=="abandon_loot":
		_check(film.waiting_layer.visible and film.waiting_layer.texture==film.altar_recovery[0] and not film.actors.has("mage"),"abandoned Mage retains approved face without joining")
		_check(film.state_layer.texture.get_size()==Vector2(RESCUE.ALTAR_LOOT_REGION.size),"only the original loot pouch remains")
	elif id=="black_altar":
		_check(not is_instance_valid(film.waiting_layer),"no second Mage on the altar during ordinary rituals")
	elif id=="chained_prisoner" and action in RESCUE.GATE_OPEN_ACTIONS:
		_check(film.iron_gate.visible,"approved animated gate")
	elif id=="jack" and action=="recruited":
		_check(film.jack.visible and film.dog_clip=="rise","approved adult dog recovery")
	var calls := [0]
	view.finished.connect(func(): calls[0]+=1)
	if action in ["leave","passed"]:
		view._process(RESCUE.DURATION)
	else:
		var key := InputEventKey.new()
		key.pressed = true
		key.keycode = KEY_ESCAPE if cases%2==0 else KEY_SPACE
		view._input(key)
	view.finish()
	_check(calls[0]==1 and probe.paths.size()==before+1 and probe.paths.back()=="res://scenes/table/table.tscn","single Table navigation")
	await process_frame
	_check(root.get_node_or_null("TravelTransition")==null,"overlay cleaned")
	owner.free()

func _fallback(router: Script, probe: Node, ctx: Dictionary) -> void:
	var owner := Node.new()
	root.add_child(owner)
	var before: int = probe.paths.size()
	router.after_resolution(owner,ctx)
	var view := root.get_node_or_null("TravelTransition")
	_check(view!=null and view.available and not is_instance_valid(view.rescue_v5) and is_equal_approx(view.duration(),4.0),"missing rescue assets fall back to V4")
	if view!=null:
		_check(view.composition.get_node_or_null("RescueV5Picture")==null and view.panorama!=null,"only legacy picture remains")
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
	if "--missing-altar-atlas" in OS.get_cmdline_user_args():
		for action in ["rescue_blood","rescue_gold"]:
			await _fallback(router,probe,_context("black_altar",["knight","mage"],action,false))
		await _fallback(router,probe,_context("black_altar",["knight"],"abandon_loot",false))
	elif "--fallback-only" in OS.get_cmdline_user_args():
		for id in RESCUE.IDS:
			var party := ["ranger"] if id=="jack" else ["knight"]
			await _fallback(router,probe,_context(id,party,RESCUE.scene_actions(id,party)[0],false))
	else:
		for id in RESCUE.IDS:
			for party in PARTIES:
				for action in RESCUE.scene_actions(id,party):
					await _route(router,probe,id,party,action,"ranger" in party)
		for id in ["black_altar","chained_prisoner"]:
			await _route(router,probe,id,["ranger"],"leave",false)
		var legacy := (load("res://scenes/travel/travel_transition.tscn") as PackedScene).instantiate()
		legacy.context=_context("black_altar",["knight","mage"],"rescue_gold",false)
		root.add_child(legacy)
		_check(legacy.available and not is_instance_valid(legacy.rescue_v5) and is_equal_approx(legacy.duration(),4.0),"direct F6 remains V4")
		legacy.free()
	probe.free()
	if original!=null: original.name="SceneTransition"
	print("TRAVEL_RESCUE_V5_LIVE_SMOKE: %d contexts · %d checks · %d failures"%[cases,checks,failures])
	quit(0 if failures==0 else 1)
