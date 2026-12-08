extends "res://scripts/dev/travel_frame_bounds_probe.gd"
## Fresh actual camp/rescue/road/relic configuration, including ordered
## post-resolution party and companion. Reference runs on prior revision.
const PROBES := {
	"camp_knight": ["camp","ash_rest","recruit",["knight","ranger"],false],
	"camp_mage": ["camp","ash_rest","recruit",["mage","ranger"],false],
	"camp_solo": ["camp","borrowed_boots","passed",["mage"],false],
	"rescue_duo": ["rescue","black_altar","rescue_blood",["knight","mage"],false],
	"jack_yes": ["rescue","jack","recruited",["ranger"],false],
	"jack_no": ["rescue","jack","passed",["ranger"],true],
	"road_duo": ["road","rattling_bridge","careful",["knight","mage"],false],
	"relic_solo": ["relic","wizard_tithe","gold",["ranger"],false],
}
func _asset_row(tex: Texture2D, vis: Script) -> Array:
	var image: Image = vis.logical_image(tex)
	return [_digest(tex), image.get_data().hex_encode().sha256_text(), str(image.get_used_rect()), str(tex.get_size())]

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=2 or not PROBES.has(args[0]) or args[1] not in ["reference","candidate"]:
		push_error("expected party case and reference/candidate")
		quit(1)
		return
	var case: Array=PROBES[args[0]]
	var family: String=case[0]
	var script: Script=load("res://scripts/travel/cinematic_v5/"+family+"_v5.gd")
	var vis: Script=load("res://scripts/travel/travel_actor_visuals.gd")
	var rear: Script=load("res://scripts/travel/campfire_walk.gd")
	var stage: Node2D=script.new()
	root.add_child(stage)
	var failures: Array=[]
	if not rear.frames.is_empty(): failures.append("rear cache not cold")
	var start:=Time.get_ticks_usec()
	var ok: bool=stage.configure_scene(case[1],case[3],case[2],case[4])
	var config_us:=Time.get_ticks_usec()-start
	if not ok or not stage.available:
		push_error("failed configure "+str(case))
		quit(1)
		return
	var party: Array=case[3].duplicate()
	party.sort()
	var companion: bool=(case[2]=="recruited" if case[1]=="jack" else bool(case[4]) and "ranger" in party)
	var needed: Array=party.duplicate()
	if companion: needed.append("jack")
	needed.sort()
	var observed_rear: Array=rear.frames.keys()
	observed_rear.sort()
	var has_living:=family in ["camp","rescue"]
	var observed_living: Array=stage.living_poses.keys() if has_living else []
	observed_living.sort()
	var all_living:=["jack","knight","mage","ranger"]
	var all_rear:=["knight","mage","ranger"]
	if observed_rear!=(party if args[1]=="candidate" else all_rear): failures.append("rear allocation scope")
	if has_living and observed_living!=(needed if args[1]=="candidate" else all_living): failures.append("living allocation scope")
	if bool(is_instance_valid(stage.jack))!=companion: failures.append("committed dog")
	var assets: Dictionary={}
	for role in party:
		assets[role]=[]
		var frames: SpriteFrames=rear.frames[role]
		for i in frames.get_frame_count("walk"): assets[role].append(_asset_row(frames.get_frame_texture("walk",i),vis))
	if has_living:
		for role in needed:
			assets["living_"+role]=[]
			for tex in stage.living_poses[role]: assets["living_"+role].append(_asset_row(tex,vis))
	var states: Array=[]
	for t in [0.0,0.8,1.8,2.8,3.22,3.78,4.2,5.2,6.6,0.0]:
		stage.seek(t)
		states.append(_snap(stage))
	if states[0]!=states[-1]: failures.append("reseek")
	# Reconfigure one same instance with all three roles + a companion, then
	# return to the original party. Previously built immutable rows must survive.
	var expanded: bool=stage.configure_scene(case[1],["knight","ranger","mage"],case[2],true)
	# Some actions (e.g. a special protagonist fate) are naturally invalid;
	# each probe's chosen action is checked against the authored allowlist.
	if not expanded or not stage.available: failures.append("expanded configuration")
	else:
		var expanded_rear: Array=rear.frames.keys()
		expanded_rear.sort()
		if expanded_rear!=all_rear: failures.append("expanded rear")
		if has_living:
			var expanded_roles: Array=stage.living_poses.keys()
			expanded_roles.sort()
			var expected_expanded: Array=all_living if case[1]!="jack" or case[2]=="recruited" or args[1]=="reference" else all_rear
			if expanded_roles!=expected_expanded: failures.append("expanded living")
	if not stage.configure_scene(case[1],case[3],case[2],case[4]): failures.append("original reconfigure")
	else:
		stage.seek(0.0)
		if _snap(stage)!=states[0]: failures.append("reconfigured initial state")
	stage.free()
	await process_frame
	print("PARTY623 ",JSON.stringify({"case":args[0],"arm":args[1],"renderer":DisplayServer.get_name(),"config_us":config_us,
		"party":party,"companion":companion,"living_rows":observed_living,"rear_rows":observed_rear,"assets":assets,"states":states,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
