extends SceneTree
const PREVIEW := preload("res://scenes/dev/act2_travel_batch2.tscn")
var checks := 0
var failures := 0
func _initialize() -> void:
	call_deferred("_run")
func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("TRAVEL II STORYBOARD: "+label)
func _run() -> void:
	var view: Control = PREVIEW.instantiate()
	root.add_child(view)
	await process_frame
	_check(view.safe,"isolated F6")
	if not view.safe:
		quit(1)
		return
	for s in view.DATA.data.size():
		view.scene_index = s
		var card: Dictionary = view._card(view.profile().id)
		_check(card.options.size()==view.profile().branches.size(),"every catalog branch represented")
		for b in view.profile().branches.size():
			view.branch_index=b
			for p in view.PARTIES.size():
				view.party_index=p
				if not view.replay():
					_check(false,"replay")
					continue
				var choice: Dictionary = view.branch()
				var id: String = view.profile().id
				_check(view.state.get_event_outcome(id)==choice.id,"actual resolved outcome")
				_check(view.state.gold==40+int(choice.gold),"actual cost")
				_check(view.state.party_roles==view.PARTIES[p],"exact roster")
				_check(view.model.history.size()==(2 if choice.id=="restore_iron" else 1),"one resolution plus prerequisite if needed")
				for flag in choice.flags:
					_check(view.model.facts.has(flag),"actual fact "+str(flag))
				var hp: Dictionary = view.state.hero_current_hp.duplicate()
				var gold: int = view.state.gold
				var facts: Dictionary = view.model.facts.duplicate()
				for t in [0.0,2.7,5.4,8.1,0.0]:
					view.seek(t)
				_check(view.state.hero_current_hp==hp and view.state.gold==gold and view.model.facts==facts,"camera seek is read-only")
	view.free()
	print("TRAVEL II STORYBOARD: %d/%d checks; %d failures" % [checks-failures,checks,failures])
	quit(0 if failures==0 else 1)
