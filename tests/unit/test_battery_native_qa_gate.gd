extends GutTest
const GATE := preload("res://scripts/core/scene_transition.gd")
const PROFILE := "/tmp/misdeal-control-gate/godot/app_userdata/Misdeal"
const DRIVER := "res://scripts/dev/battery_campaign_guarded_native_run.gd"

func test_native_requires_all_isolation_conditions() -> void:
	var args := PackedStringArray(["--windowed","--script",DRIVER])
	assert_true(GATE._qa_battery_environment_allowed(true,PROFILE,"X11",args,"1"))
	assert_false(GATE._qa_battery_environment_allowed(false,PROFILE,"X11",args,"1"),"release")
	assert_false(GATE._qa_battery_environment_allowed(true,"/home/player", "X11",args,"1"),"player profile")
	assert_false(GATE._qa_battery_environment_allowed(true,PROFILE,"X11",args,""),"no explicit opt-in")
	assert_false(GATE._qa_battery_environment_allowed(true,PROFILE,"X11",PackedStringArray(),"1"),"F5")
	assert_false(GATE._qa_battery_environment_allowed(true,PROFILE,"X11",PackedStringArray([DRIVER]),"1"),"bare path isn't script")
	assert_false(GATE._qa_battery_environment_allowed(true,PROFILE,"X11",PackedStringArray(["--script"]),"1"),"missing script")
	assert_false(GATE._qa_battery_environment_allowed(true,PROFILE,"X11",PackedStringArray(["--script","res://scripts/dev/battery_campaign_guard_smoke.gd"]),"1"),"unrelated script")
	assert_false(GATE._qa_battery_environment_allowed(true,PROFILE,"Windows",args,"1"),"not CI X11")
	assert_false(GATE._qa_battery_environment_allowed(true,PROFILE,"X11",args,"0"))
	assert_false(GATE._qa_battery_environment_allowed(true,"/tmp/misdeal-control-gate/../../home/player","X11",args,"1"),"traversal")
	assert_false(GATE._qa_battery_environment_allowed(true,PROFILE,"X11",PackedStringArray(["--script",DRIVER,"--script","res://other.gd"]),"1"),"ambiguous script")
	assert_false(GATE._qa_battery_environment_allowed(true,PROFILE,"X11",PackedStringArray(["--script",DRIVER,"-s","res://other.gd"]),"1"),"alternate script flag")

func test_headless_contract_unchanged() -> void:
	assert_true(GATE._qa_battery_environment_allowed(true,PROFILE,"headless",PackedStringArray(),""))
	assert_false(GATE._qa_battery_environment_allowed(true,"/home/player","headless",PackedStringArray(),"1"))
	assert_false(GATE._qa_battery_environment_allowed(false,PROFILE,"headless",PackedStringArray(),"1"))
