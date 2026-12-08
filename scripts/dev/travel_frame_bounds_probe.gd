extends SceneTree
## Isolated CPU seek comparison of real film scripts; not a render FPS test.
## The direct arm overrides only the cached geometry helper with its original
## uncached operation. Snapshot actor/camera state and exact image bytes.
var arm := "cached"
const CASES := [
	["forge","curse_forge","allowed_actions"],
	["merchant","candle_seller","scene_actions"],
	["road","lost_purse","scene_actions"],
	["road","whispering_well","scene_actions"],
	["camp","ash_rest","camp_actions"],
	["relic","wizard_tithe","relic_actions"],
	["ritual","echo_crypt","ritual_actions"],
	["final","unsent_letters","final_actions"],
	["rescue","black_altar","scene_actions"],
]
const PARTY := ["knight","ranger","mage"]
func _initialize() -> void:
	_run.call_deferred()
func _digest(texture: Texture2D) -> String:
	var image := texture.get_image()
	if image == null: return "null"
	var hash := HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(image.get_data())
	return hash.finish().hex_encode()
func _xy(value: Vector2) -> Array[float]:
	return [value.x, value.y]

func _snap(stage: Node2D) -> Dictionary:
	var rows := {}
	var actors: Dictionary=stage.actors.duplicate()
	if is_instance_valid(stage.jack): actors["jack"]=stage.jack
	for role in actors:
		var node: Sprite2D=actors[role]
		var color := node.modulate
		rows[role] = [_xy(node.position),_xy(node.scale),node.flip_h,node.visible,[color.r,color.g,color.b,color.a],node.z_index,_xy(node.texture.get_size()),_digest(node.texture)]
	var feet := {}
	for role in stage.party_feet:
		feet[role]=_xy(stage.party_feet[role])
	var transform: Transform2D=stage.world.transform
	return {"world":[_xy(transform.x),_xy(transform.y),_xy(transform.origin)],"feet":feet,"actors":rows}
func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 or args[0] not in ["cached", "direct"] or DisplayServer.get_name() not in ["headless","X11"]:
		push_error("Expected one cached/direct arm on headless or X11")
		quit(1)
		return
	arm = args[0]
	for case in CASES:
		var path: String = "res://scripts/travel/cinematic_v5/"+case[0]+"_v5.gd"
		var script: Script = load(path)
		if arm=="direct":
			var reference := GDScript.new()
			reference.source_code = 'extends "%s"\nfunc _logical_frame_bounds(texture: Texture2D) -> Rect2i:\n\treturn VIS.logical_image(texture).get_used_rect()\n' % path
			if reference.reload()!=OK:
				push_error("Direct reference compile "+path)
				quit(1)
				return
			script=reference
		var stage: Node2D=script.new()
		root.add_child(stage)
		var actions: Array=script.call(case[2], PARTY) if case[0]=="forge" else script.call(case[2],case[1],PARTY)
		if actions.is_empty():
			push_error("empty probe action "+str(case))
			quit(1)
			return
		var action: String=actions[0]
		var start:=Time.get_ticks_usec()
		var ok: bool=stage.configure(PARTY,action,true) if case[0]=="forge" else stage.configure_scene(case[1],PARTY,action,true)
		var config:=Time.get_ticks_usec()-start
		if not ok or not stage.available:
			push_error("probe configuration "+str(case)+" "+action)
			quit(1)
			return
		var times: Array[int]=[]
		for rep in 3:
			start=Time.get_ticks_usec()
			for i in 397:stage.seek(i/60.0)
			times.append(Time.get_ticks_usec()-start)
		var snapshots: Array=[]
		for t in [0.0,0.8,1.8,2.8,3.22,4.2,5.2,6.6,0.0]:
			stage.seek(t)
			snapshots.append(_snap(stage))
		print("FILM621 ",JSON.stringify({"arm":arm,"renderer":DisplayServer.get_name(),"family":case[0],"id":case[1],"action":action,"config_us":config,"seek_397_us":times,"state":snapshots}))
		stage.free()
		await process_frame
	quit()
