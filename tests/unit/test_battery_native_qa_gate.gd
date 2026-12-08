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

func test_pending_native_reward_button_cannot_be_replaced_by_next_option() -> void:
	var driver: GDScript=load(DRIVER)
	var first:=Button.new()
	var second:=Button.new()
	add_child_autofree(first)
	add_child_autofree(second)
	assert_true(driver.pointer_owner_available(first,second),"available first option retains physical pointer ownership")
	assert_false(driver.pointer_owner_available(first,first),"owner can finish its own wait")
	first.disabled=true
	assert_false(driver.pointer_owner_available(first,second),"disabled owner cannot starve next choice")
	first.disabled=false
	first.hide()
	assert_false(driver.pointer_owner_available(first,second),"hidden owner cannot starve next choice")
	assert_false(driver.pointer_owner_available(null,second),"freed owner cannot starve next choice")


func test_direct_loader_is_only_disposable_headless_battery_script() -> void:
	var args := PackedStringArray(["--script", "res://scripts/dev/battery_campaign_support_focus_run.gd"])
	assert_true(GATE._qa_battery_direct_load_allowed(true, PROFILE, "headless", args, "1", true))
	assert_false(GATE._qa_battery_direct_load_allowed(false, PROFILE, "headless", args, "1", true))
	assert_false(GATE._qa_battery_direct_load_allowed(true, PROFILE, "X11", args, "1", true))
	assert_false(GATE._qa_battery_direct_load_allowed(true, PROFILE, "headless", args, "0", true))
	assert_false(GATE._qa_battery_direct_load_allowed(true, PROFILE, "headless", args, "1", false))
	assert_false(GATE._qa_battery_direct_load_allowed(true, "/tmp/misdeal-control-x/../../home/player", "headless", args, "1", true))
	assert_false(GATE._qa_battery_direct_load_allowed(true, PROFILE, "headless", PackedStringArray(), "1", true))
	assert_false(GATE._qa_battery_direct_load_allowed(true, PROFILE, "headless", PackedStringArray(["--script", "res://scripts/dev/other.gd"]), "1", true))


func test_script_warm_mode_requires_exact_disposable_driver() -> void:
	var staged := PackedStringArray(["--script", "res://scripts/dev/battery_registered_smoke.gd"])
	var native := PackedStringArray(["--script", DRIVER])
	var staged_profile := "/tmp/misdeal-battery610-gate/godot/app_userdata/Misdeal"
	assert_true(GATE._qa_scene_script_warm_allowed(true, staged_profile, "headless", staged, "1"))
	assert_true(GATE._qa_scene_script_warm_allowed(true, PROFILE, "X11", native, "1"))
	assert_false(GATE._qa_scene_script_warm_allowed(false, staged_profile, "headless", staged, "1"), "release")
	assert_false(GATE._qa_scene_script_warm_allowed(true, staged_profile, "headless", staged, "0"), "default off")
	assert_false(GATE._qa_scene_script_warm_allowed(true, PROFILE, "headless", native, "1"), "wrong renderer")
	assert_false(GATE._qa_scene_script_warm_allowed(true, staged_profile, "X11", staged, "1"), "wrong renderer")
	assert_false(GATE._qa_scene_script_warm_allowed(true, PROFILE, "headless", staged, "1"), "wrong profile namespace")
	assert_false(GATE._qa_scene_script_warm_allowed(true, "/home/player", "X11", native, "1"), "player profile")
	assert_false(GATE._qa_scene_script_warm_allowed(true, "/tmp/misdeal-control-x/../../home/player", "X11", native, "1"), "path traversal")
	assert_false(GATE._qa_scene_script_warm_allowed(true, staged_profile, "headless", PackedStringArray(), "1"), "F5/F6")
	assert_false(GATE._qa_scene_script_warm_allowed(true, staged_profile, "headless", PackedStringArray(["--script", "res://scripts/dev/other.gd"]), "1"), "unrelated driver")
	assert_false(GATE._qa_scene_script_warm_allowed(true, staged_profile, "headless", PackedStringArray(["--script"]), "1"), "missing driver")
	assert_false(GATE._qa_scene_script_warm_allowed(true, PROFILE, "X11", PackedStringArray(["--script", DRIVER, "--script", "res://other.gd"]), "1"), "ambiguous driver")
	assert_false(GATE._qa_scene_script_warm_allowed(true, PROFILE, "X11", PackedStringArray(["--script", DRIVER, "-s", "res://other.gd"]), "1"), "alternate script flag")

func test_script_warm_traverses_canonical_inheritance() -> void:
	var scripts := GATE._warm_scene_scripts("res://scenes/battle/last_battery/battle.tscn")
	var paths: Array[String] = []
	for script: Resource in scripts:
		paths.append(script.resource_path)
	assert_true(paths.has("res://scripts/dev/combat_diversity_battery_pressure_battle.gd"))
	assert_true(paths.has("res://scripts/dev/combat_diversity_battery_original_battle.gd"))
	assert_true(paths.has("res://scripts/dev/combat_diversity_battery_mechanic_battle.gd"))
	assert_true(paths.has("res://scripts/dev/combat_diversity_battery_art_battle.gd"))
	assert_eq(paths.size(), 9, "all unique external script dependencies in current inheritance")
	var unique := {}
	for path: String in paths: unique[path] = true
	assert_eq(paths.size(), unique.size(), "no duplicates")


func test_boot_warm_uses_the_same_driver_isolation() -> void:
	var staged := PackedStringArray(["--script", "res://scripts/dev/battery_registered_smoke.gd"])
	var native := PackedStringArray(["--script", DRIVER])
	var staged_profile := "/tmp/misdeal-battery610-gate/godot/app_userdata/Misdeal"
	assert_true(GATE._qa_scene_script_warm_allowed(true, staged_profile, "headless", staged, "boot"))
	assert_true(GATE._qa_scene_script_warm_allowed(true, PROFILE, "X11", native, "boot"))
	assert_true(GATE._qa_scene_script_warm_allowed(true, staged_profile, "X11", staged, "boot"), "canonical actual X11 route")
	assert_false(GATE._qa_scene_script_warm_allowed(true, staged_profile, "X11", staged, "1"), "old warm mode unchanged")
	assert_false(GATE._qa_scene_script_warm_allowed(true, PROFILE, "X11", staged, "boot"), "wrong canonical namespace")
	assert_false(GATE._qa_scene_script_warm_allowed(true, "/home/player", "X11", staged, "boot"), "player profile")
	assert_false(GATE._qa_scene_script_warm_allowed(false, staged_profile, "headless", staged, "boot"), "release")
	assert_false(GATE._qa_scene_script_warm_allowed(true, staged_profile, "headless", PackedStringArray(), "boot"), "ordinary F5/F6")
	assert_false(GATE._qa_scene_script_warm_allowed(true, "/home/player", "X11", native, "boot"), "player profile")
	assert_false(GATE._qa_scene_script_warm_allowed(true, PROFILE, "X11", PackedStringArray(["--script", "res://other.gd"]), "boot"), "unrelated driver")
	assert_eq(GATE.BOOT_STAGED_SCENES.size(), 4, "narrow staged scope")
	assert_true(GATE.BOOT_NATIVE_ADDITIONAL_SCENES.has("res://scenes/main/main.tscn"), "native Main Continue must be prepared")
	assert_gt(GATE._warm_scene_scripts("res://scenes/main/main.tscn").size(), 0, "actual Main script dependencies")
	var seen := {}
	for path: String in GATE.BOOT_STAGED_SCENES + GATE.BOOT_NATIVE_ADDITIONAL_SCENES:
		assert_true(ResourceLoader.exists(path, "PackedScene"), "boot resource exists: " + path)
		assert_false(seen.has(path), "unique boot path")
		seen[path] = true

func test_natural_candidate_warm_only_exact_headless_single_scene() -> void:
	var args := PackedStringArray(["--script", "res://scripts/dev/battery_natural_campaign_run.gd"])
	assert_true(GATE._qa_scene_script_warm_allowed(true, PROFILE, "headless", args, "1"))
	assert_false(GATE._qa_scene_script_warm_allowed(true, PROFILE, "headless", args, "boot"))
	assert_false(GATE._qa_scene_script_warm_allowed(true, PROFILE, "X11", args, "1"))
	assert_false(GATE._qa_scene_script_warm_allowed(true, PROFILE, "headless", args, ""))
	assert_false(GATE._qa_scene_script_warm_allowed(false, PROFILE, "headless", args, "1"))
	assert_false(GATE._qa_scene_script_warm_allowed(true, "/home/player", "headless", args, "1"))

func test_natural_profile_isolated_both_modes_and_renderers() -> void:
	var args := PackedStringArray(["--script","res://scripts/dev/battery_natural_profile_run.gd"])
	var profile := "/tmp/misdeal-control-battery-profile-gate/godot/app_userdata/Misdeal"
	for renderer in ["X11","headless"]:
		for arm in ["1","boot"]:
			assert_true(GATE._qa_scene_script_warm_allowed(true,profile,renderer,args,arm))
			assert_false(GATE._qa_scene_script_warm_allowed(false,profile,renderer,args,arm))
			assert_false(GATE._qa_scene_script_warm_allowed(true,PROFILE,renderer,args,arm))
			assert_false(GATE._qa_scene_script_warm_allowed(true,profile,renderer,PackedStringArray(),arm))
	assert_false(GATE._qa_scene_script_warm_allowed(true,profile,"X11",args,""))
	assert_true(GATE._qa_natural_profile_allowed(true,profile,"X11",args), "legacy comparison")
	assert_false(GATE._qa_natural_profile_allowed(false,profile,"X11",args))
	assert_false(GATE._qa_natural_profile_allowed(true,PROFILE,"X11",args))
	assert_false(GATE._qa_natural_profile_allowed(true,profile,"X11",PackedStringArray()))
	assert_false(GATE._qa_natural_profile_allowed(true,profile,"X11",PackedStringArray(["--script",DRIVER])))
