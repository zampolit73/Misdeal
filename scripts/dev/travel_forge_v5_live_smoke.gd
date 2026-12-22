extends SceneTree
## Production routing contract; the navigation probe avoids renderer-only
## scene swap waits in headless. Uses the real Catalog, Router and Transition.
# Load the catalog locally: a persistent QA script preload retained all
# three catalog scripts at exit in the full Forge fixture (14.3 A/B).
const FORGE := preload("res://scripts/travel/cinematic_v5/forge_v5.gd")
const RELIC := preload("res://scripts/travel/cinematic_v5/relic_v5.gd")
const PARTIES := [["knight"],["ranger"],["mage"],["knight","ranger"],["knight","mage"],["ranger","mage"],["knight","ranger","mage"]]
class NavigationProbe extends Node:
	var _busy := false
	var paths: Array[String] = []
	func change_to(path: String) -> void:
		paths.append(path)
var checks := 0
var failures := 0

func _initialize() -> void:
	preload("res://scripts/travel/travel_chrome.gd").full_capture = true
	_run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func _context(party: Array, action: String, jack := false) -> Dictionary:
	return load("res://scripts/travel/travel_catalog.gd").context_for("curse_forge","",party,"test",false,{"visual_action":action,"jack_companion":jack})

func _run() -> void:
	var router := load("res://scripts/core/scene_router.gd") as Script
	var original := root.get_node_or_null("SceneTransition")
	if original != null: original.name = "OriginalTransitionQA"
	var probe := NavigationProbe.new()
	probe.name = "SceneTransition"
	root.add_child(probe)
	var fallback_only := "--fallback-only" in OS.get_cmdline_user_args()
	var cases := 0
	if not fallback_only:
		for group in PARTIES:
			for action in FORGE.allowed_actions(group):
				var ctx := _context(group,action,"ranger" in group)
				var owner := Node.new()
				root.add_child(owner)
				var before := probe.paths.size()
				router.after_resolution(owner,ctx)
				router.after_resolution(owner,ctx)
				var view := root.get_node_or_null("TravelTransition")
				_check(view != null and view.available and is_instance_valid(view.forge_v5),"production selects V5")
				if view == null or not view.available or not is_instance_valid(view.forge_v5):
					if view != null: view.finish()
					await process_frame
					owner.free()
					continue
				cases += 1
				view.set_process(false)
				_check(view.context == ctx,"context unchanged")
				_check(is_equal_approx(view.duration(),FORGE.DURATION),"approved 6.6 second clock")
				_check(view.forge_v5.roles == group and view.forge_v5.action == action,"real committed roles/action")
				_check(is_instance_valid(view.forge_v5.jack) == ("ranger" in group),"real companion")
				_check(view.composition.get_node_or_null("ForgeV5Picture") != null and view.skip_button.get_parent() == view.composition,"movie below existing UI")
				_check(view.caption.text == ctx.narration_text and view.wizard.text == ctx.wizard_line,"existing narration")
				view._process(3.21)
				_check(view.forge_v5.visible_prop_count()==3,"rack before handoff")
				paused = true
				view._process(0.5)
				_check(is_equal_approx(view.elapsed,3.21),"pause holds movie clock")
				paused = false
				view._process(0.02)
				_check(view.forge_v5.visible_prop_count()==(3 if action=="leave" else 2),"committed outcome only")
				var calls := [0]
				view.finished.connect(func(): calls[0]+=1)
				if action == "leave":
					view._process(FORGE.DURATION)
				else:
					var key := InputEventKey.new()
					key.pressed = true
					key.keycode = KEY_ESCAPE
					view._input(key)
				view.finish()
				_check(calls[0]==1 and probe.paths.size()==before+1,"one finish and one navigation")
				_check(probe.paths.back()=="res://scenes/table/table.tscn","returns to table")
				await process_frame
				owner.free()
		# Debtor Bones was subsequently approved for production Relic V5.
		# Guard renderer isolation AND the explicit direct legacy QA path.
		var owner := Node.new()
		root.add_child(owner)
		var debtor: Dictionary = load("res://scripts/travel/travel_catalog.gd").context_for("debtor_bones","safe",["knight"],"",false,{"visual_action":"safe"})
		var before := probe.paths.size()
		router.after_resolution(owner,debtor)
		router.after_resolution(owner,debtor)
		var other := root.get_node_or_null("TravelTransition")
		_check(other != null and other.available and is_instance_valid(other.relic_v5),"approved Debtor Bones selects Relic V5")
		if other != null:
			_check(not is_instance_valid(other.forge_v5) and not is_instance_valid(other.merchant_v5),"forge/merchant not selected for relic event")
			_check(is_equal_approx(other.duration(),RELIC.DURATION) and other.context == debtor,"approved relic clock and committed context")
			if is_instance_valid(other.relic_v5):
				_check(other.relic_v5.scene_id == "debtor_bones" and other.relic_v5.action == "safe" and other.relic_v5.roles == ["knight"],"actual safe relic presentation")
			var calls := [0]
			other.finished.connect(func(): calls[0]+=1)
			other.finish()
			other.finish()
			_check(calls[0]==1 and probe.paths.size()==before+1 and probe.paths.back()=="res://scenes/table/table.tscn","relic route finishes and returns once")
		await process_frame
		_check(root.get_node_or_null("TravelTransition")==null,"relic overlay cleaned")
		owner.free()
		var scene := load("res://scenes/travel/travel_transition.tscn") as PackedScene
		for legacy_context in [_context(["knight"],"dead_mans_shield"),debtor]:
			var legacy := scene.instantiate()
			legacy.context = legacy_context
			root.add_child(legacy)
			_check(legacy.available and is_instance_valid(legacy.panorama) and not is_instance_valid(legacy.forge_v5) and not is_instance_valid(legacy.relic_v5) and is_equal_approx(legacy.duration(),4.0),"direct QA stays on four-second V4: " + legacy_context.resolved_card_id)
			legacy.free()
	else:
		# Run with the HD atlas temporarily absent ONLY in a disposable fixture.
		var owner := Node.new()
		root.add_child(owner)
		router.after_resolution(owner,_context(["knight"],"dead_mans_shield"))
		var old := root.get_node_or_null("TravelTransition")
		_check(old != null and old.available and not is_instance_valid(old.forge_v5) and not is_instance_valid(old.merchant_v5) and is_equal_approx(old.duration(),4.0),"missing V5 asset falls back to V4")
		if old != null: old.finish()
		await process_frame
		_check(probe.paths.size()==1,"fallback returns to table once")
		owner.free()
	probe.free()
	if original != null: original.name = "SceneTransition"
	_finish_after_audio.call_deferred(cases, fallback_only)


func _finish_after_audio(cases: int, fallback_only: bool) -> void:
	# QA-only: the last overlay and its voices are already disposed.
	# Let pending audio-server cleanup run on real wall time, even under
	# --fixed-fps. Print the terminal result only after the bounded drain.
	var started := Time.get_ticks_msec()
	while Time.get_ticks_msec() - started < 250:
		await process_frame
		OS.delay_msec(1)
	print("TRAVEL_FORGE_V5_LIVE_SMOKE: %d V5 contexts · %d checks · %d failures (fallback-only=%s)" % [cases,checks,failures,fallback_only])
	quit(0 if failures == 0 else 1)
