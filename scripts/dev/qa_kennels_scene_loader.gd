extends RefCounted
## Disposable 5.11b QA only. No scene swaps, save writes, gameplay or RNG.
const DRIVER := "res://scripts/dev/kennels_live_campaign_run.gd"
const ENV := "MISDEAL_QA_KENNELS_WARM_SCENE_SCRIPTS"

static func allowed(debug: bool, data_dir: String, display: String, args: PackedStringArray, opt_in: String) -> bool:
	if not debug or display not in ["headless", "X11"] or opt_in != "1" or not data_dir.simplify_path().begins_with("/tmp/misdeal-control-"):
		return false
	var index := args.find("--script")
	return index >= 0 and index == args.rfind("--script") and not args.has("-s") and index+1 < args.size() and args[index+1] == DRIVER

static func enabled() -> bool:
	return allowed(OS.is_debug_build(), OS.get_user_data_dir(), DisplayServer.get_name(), OS.get_cmdline_args(), OS.get_environment(ENV))

# Compile external scripts on the main thread; retain resources until the
# single background scene request completes. Same lifetime experiment as 6.11.
static func prepare(scene_path: String) -> Array[Resource]:
	var retained: Array[Resource] = []
	var pending: Array[String] = [scene_path]
	var visited := {}
	while not pending.is_empty():
		var path: String = pending.pop_back()
		if visited.has(path): continue
		visited[path] = true
		for dependency: String in ResourceLoader.get_dependencies(path):
			var dep := dependency.get_slice("::", dependency.get_slice_count("::")-1)
			if not dep.begins_with("res://") or visited.has(dep): continue
			if dep.get_extension() == "gd":
				visited[dep] = true
				var script := ResourceLoader.load(dep, "Script")
				if script == null:
					push_error("KENNELS_SCRIPT_WARM_FAIL: "+dep)
				else:
					retained.append(script)
			elif dep.get_extension() in ["tscn", "tres", "scn", "res"]:
				pending.append(dep)
	return retained
