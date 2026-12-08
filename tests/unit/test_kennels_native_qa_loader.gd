extends GutTest
const LOADER := preload("res://scripts/dev/qa_kennels_scene_loader.gd")
const PROFILE := "/tmp/misdeal-control-test/godot/app_userdata/Misdeal"
var args := PackedStringArray(["--script", "res://scripts/dev/kennels_live_campaign_run.gd"])

func test_only_exact_disposable_debug_driver():
	assert_true(LOADER.allowed(true, PROFILE, "headless", args, "1"))
	assert_true(LOADER.allowed(true, PROFILE, "X11", args, "1"))
	assert_false(LOADER.allowed(false, PROFILE, "X11", args, "1"))
	assert_false(LOADER.allowed(true, PROFILE, "Windows", args, "1"))
	assert_false(LOADER.allowed(true, PROFILE, "X11", args, ""))
	assert_false(LOADER.allowed(true, PROFILE, "X11", args, "boot"))
	assert_false(LOADER.allowed(true, "/home/player", "X11", args, "1"))
	assert_false(LOADER.allowed(true, "/tmp/misdeal-control-x/../../home/player", "X11", args, "1"))
	assert_false(LOADER.allowed(true, PROFILE, "X11", PackedStringArray(), "1"))
	assert_false(LOADER.allowed(true, PROFILE, "X11", PackedStringArray(["--script"]), "1"))
	assert_false(LOADER.allowed(true, PROFILE, "X11", PackedStringArray(["--script","res://scripts/dev/other.gd"]), "1"))
	assert_false(LOADER.allowed(true, PROFILE, "X11", PackedStringArray(["--script",args[1],"--script","res://scripts/dev/other.gd"]), "1"))
	assert_false(LOADER.allowed(true, PROFILE, "X11", PackedStringArray(["--script",args[1],"-s","res://scripts/dev/other.gd"]), "1"))

func test_canonical_scene_scripts_retained():
	var retained := LOADER.prepare("res://scenes/battle/cursed_kennels/battle.tscn")
	var paths := {}
	for script: Resource in retained:
		assert_false(paths.has(script.resource_path),"unique script")
		paths[script.resource_path] = true
	assert_gt(paths.size(), 1)
	assert_true(paths.has("res://scripts/dev/combat_diversity_kennels_pair_battle.gd"))
