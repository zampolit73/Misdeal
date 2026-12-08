extends SceneTree
## Exercise the process-local gate without modifying RunState or any save.
var checks := 0
var failures := 0
var active := false

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("BATTERY_CAMPAIGN_GUARD_FAIL: "+label)

func _run() -> void:
	var gate := root.get_node("SceneTransition")
	var isolated := OS.get_user_data_dir().begins_with("/tmp/misdeal-control-")
	var allowed := isolated and DisplayServer.get_name()=="headless"
	_check(gate.qa_battery_trial_factor()==0,"default disabled")
	_check(not gate.set_qa_battery_trial_resolver(func(): return true,115),"invalid factor rejected")
	_check(not gate.set_qa_battery_trial_resolver(func(): return true,0),"invalid factor rejected")
	_check(gate.qa_battery_trial_factor()==0,"invalid setter cannot activate")
	for factor in [170,135]:
		active=false
		_check(gate.set_qa_battery_trial_resolver(func(): return active,factor)==allowed,"profile/driver gate")
		_check(gate.qa_battery_trial_factor()==0,"inactive callback")
		active=true
		_check(gate.qa_battery_trial_factor()==(factor if allowed else 0),"only isolated profile can activate")
		active=false
		_check(gate.qa_battery_trial_factor()==0,"callback no longer matches")
	_check(gate.set_qa_battery_trial_resolver(Callable(),135)==allowed,"clear callback")
	_check(gate.qa_battery_trial_factor()==0,"clear resets factor")
	print("BATTERY_CAMPAIGN_GUARD_RESULT "+JSON.stringify({"checks":checks,"failures":failures,"isolated":isolated,"allowed":allowed,"renderer":DisplayServer.get_name()}))
	quit(0 if failures==0 else 1)
