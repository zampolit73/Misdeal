extends "res://scripts/dev/battery_natural_campaign_run.gd"
## Bounded wall-clock experiment. Never activated by F5 or a player profile.
## No replay claim: compare independently observed routes with the same inputs.
var samples: Array[int] = []
var draw_samples: Array[int] = []
var last_process := 0
var last_draw := 0
var ready_us := 0
var max_static := 0
var sampling := true
var pointer_id := -1
var pointer_frame := -1
var pointer_started := -1
var native_presses := 0
var scenes := {}
var previous_scene := ""

func _natural_renderer_allowed() -> bool:
	return DisplayServer.get_name() in ["headless","X11"]

func _run() -> void:
	if not _ok(OS.get_user_data_dir().simplify_path().begins_with("/tmp/misdeal-control-battery-profile-") and OS.get_environment("MISDEAL_QA_WARM_SCENE_SCRIPTS") in ["","1","boot"],"exact disposable profile and arm"):return
	process_frame.connect(_sample_process)
	if DisplayServer.get_name()=="X11":
		RenderingServer.frame_post_draw.connect(_sample_draw)
	await super._run()

func _sample_process() -> void:
	if not sampling:return
	var now := Time.get_ticks_usec()
	max_static=maxi(max_static,OS.get_static_memory_usage())
	if last_process>0:
		var elapsed := now-last_process
		samples.append(elapsed)
		var path := previous_scene if not previous_scene.is_empty() else "(startup)"
		var row: Dictionary=scenes.get(path,{"frames":0,"max_us":0,"over_50ms":0})
		row.frames+=1
		row.max_us=maxi(row.max_us,elapsed)
		if elapsed>50000:row.over_50ms+=1
		scenes[path]=row
	last_process=now
	previous_scene=current_scene.scene_file_path if is_instance_valid(current_scene) else ""

func _sample_draw() -> void:
	if not sampling:return
	var now := Time.get_ticks_usec()
	if last_draw>0:draw_samples.append(now-last_draw)
	last_draw=now

func _distribution(values: Array[int]) -> Dictionary:
	if values.is_empty():return {"frames":0}
	values.sort()
	var over_50 := 0
	var over_100 := 0
	for value: int in values:
		if value>50000:over_50+=1
		if value>100000:over_100+=1
	return {"frames":values.size(),"p50_us":values[int((values.size()-1)*0.50)],"p95_us":values[int((values.size()-1)*0.95)],"p99_us":values[int((values.size()-1)*0.99)],"max_us":values[-1],"over_50ms":over_50,"over_100ms":over_100}

func _log(kind: String, fields: Dictionary = {}) -> void:
	if kind=="new_game" and ready_us==0:
		ready_us=Time.get_ticks_usec()
	super._log(kind,fields)

func _count_native_press() -> void:
	native_presses+=1

func _click(button: Variant, kind: String, data: Dictionary = {}) -> bool:
	var actual_input: bool=DisplayServer.get_name()=="X11" and (kind=="natural_continue" or (kind=="deal" and CARD in data.get("offered",[])) or (is_instance_valid(state) and state.active_card_id==CARD and kind in ["battle_start","battle_continue","reward","reward_receipt","last_deal_accept","defeat_end"]))
	if not actual_input:return super._click(button,kind,data)
	# The real input must wait until the opaque transition veil releases it.
	if root.get_node("SceneTransition")._busy:return false
	if not is_instance_valid(button) or not button is Button or not button.is_visible_in_tree() or button.disabled or total_frames-action_frame<20:return false
	var id: int=button.get_instance_id()
	if pointer_id>=0 and pointer_id!=id:
		var pending := instance_from_id(pointer_id) as Button
		if is_instance_valid(pending) and pending.is_visible_in_tree() and not pending.disabled:return false
		pointer_id=-1
	var point: Vector2=button.get_global_transform_with_canvas()*(button.size*0.5)
	if pointer_id!=id:
		pointer_id=id
		pointer_started=total_frames
		pointer_frame=total_frames
		root.warp_mouse(point)
		return false
	if total_frames-pointer_frame<3:return false
	var actual := root.get_mouse_position()
	if actual.distance_to(point)>1.0:
		if not _ok(total_frames-pointer_started<=90,"native pointer did not settle: "+kind):return false
		pointer_frame=total_frames
		root.warp_mouse(point)
		return false
	pointer_id=-1
	action_frame=total_frames
	var d:=data.duplicate()
	d["button"]=button.name
	d["text"]=button.text
	_log(kind,d)
	var before:=native_presses
	button.pressed.connect(_count_native_press,CONNECT_ONE_SHOT)
	var motion:=InputEventMouseMotion.new()
	motion.position=point
	root.push_input(motion,true)
	for pressed: bool in [true,false]:
		var event:=InputEventMouseButton.new()
		event.position=point
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=pressed
		root.push_input(event,true)
	if not _ok(native_presses==before+1,"actual native button signal "+kind):
		if is_instance_valid(button) and button.pressed.is_connected(_count_native_press):
			button.pressed.disconnect(_count_native_press)
		return false
	print("BATTERY_PROFILE_PRESS ",JSON.stringify({"action":kind,"button":d.button,"index":native_presses,"point":[point.x,point.y],"actual":[actual.x,actual.y]}))
	return true

func _end(status: String) -> void:
	if completed:return
	sampling=false
	print("BATTERY_PROFILE ",JSON.stringify({"role":role,"seed":run_seed,"mode":mode,"arm":OS.get_environment("MISDEAL_QA_WARM_SCENE_SCRIPTS"),"renderer":DisplayServer.get_name(),"first_main_action_us":ready_us,"terminal_us":Time.get_ticks_usec(),"process_intervals":_distribution(samples),"draw_intervals":_distribution(draw_samples),"peak_sampled_static_bytes":max_static,"outgoing_scene_intervals":scenes,"native_presses":native_presses}))
	super._end(status)
