extends SceneTree
# Native QA movie recorder: Godot --write-movie records actual bus output
# and native framebuffer on one 30Hz clock. No synthesized soundtrack.
var out: String
var route_ids: Array[String] = ["card:last_bell", "road_battle:act2_two_uniforms", "card:bone_warden", "road_battle:act2_gart_xiii"]
var log_file: FileAccess
var route := ""
var frame_i := -1

func _initialize() -> void:
	call_deferred("_run")

func _wait_hub() -> Node:
	for i in range(600):
		await process_frame
		if current_scene != null and current_scene.scene_file_path.ends_with("qa_hub.tscn") and not current_scene.get_entries().is_empty():
			return current_scene
	return null

func _log(row: Dictionary) -> void:
	row["route"] = route
	row["frame"] = frame_i
	row["movie_frame"] = Engine.get_process_frames()
	log_file.store_line(JSON.stringify(row))

func _cue(event: String, role: String, family: String, disposition: String, voice: int, displaced: int) -> void:
	_log({"type":"cue","event":event,"role":role,"family":family,"disposition":disposition,"voice":voice,"displaced_priority":displaced})

func _unit_cue(u: BattleUnit, event: String) -> void:
	_log({"type":"actor_cue","event":event,"role":u.visual_role,"anim":u.frame_state,"attacking":u.attack_animating,"p":[u.position.x,u.position.y]})

func _start_real(b: Control) -> void:
	var plan: Node = b.combat_plan_controller
	if is_instance_valid(plan) and plan.editable():
		plan.start_planned_battle()
	else:
		b.fight_button.pressed.emit()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or not args[0].is_absolute_path():
		push_error("Use -- <absolute output directory> [route IDs]")
		quit(7)
		return
	out=args[0]
	if args.size()>1:
		route_ids.assign(args.slice(1))
	DirAccess.make_dir_recursive_absolute(out)
	log_file=FileAccess.open(out.path_join("audio_telemetry.jsonl"),FileAccess.WRITE)
	root.size=Vector2i(1280,720)
	change_scene_to_file("res://scenes/dev/qa_hub.tscn")
	var hub: Node = await _wait_hub()
	if hub == null:
		quit(1)
		return
	var session := root.get_node("QAHubSession")
	session.hidden_panel=true
	for id in route_ids:
		route=id
		frame_i=-1
		var entry: Dictionary = {}
		for row in hub.get_entries():
			if row.id==id:
				entry=row
				break
		if entry.is_empty():
			push_error("missing route "+id)
			quit(2)
			return
		seed(713)
		if not session.launch_entry(entry,{"roles":["knight","ranger","mage"],"gold":200,"seed":713,"upgrades":true}):
			quit(3)
			return
		await process_frame
		await process_frame
		await process_frame
		var b: Control = current_scene.battle if id.begins_with("road_battle:") else current_scene
		if not is_instance_valid(b):
			quit(4)
			return
		var fx: Node = b.get_node_or_null("UnitsLayer/CombatReadabilityPreview")
		if fx!=null and fx.has_method("set_preview"): fx.set_preview(false)
		b.combat_audio.diagnostic_cue.connect(_cue)
		_log({"type":"route_start","scene":b.scene_file_path})
		var phase_seen:=false
		var phase_frame:=-1
		var phase_injected:=false
		var began:=false
		for i in range(600 if "gart" in id else 360):
			frame_i=i
			if not is_instance_valid(b) or b.battle_finished: break
			for u: BattleUnit in b.units:
				if not u.diagnostic_audio_requested.is_connected(_unit_cue):
					u.diagnostic_audio_requested.connect(_unit_cue)
			if not began and b.warden_intro==null:
				_start_real(b)
				began=true
			if b.wave_intermission:
				_start_real(b)
			if i>220 and not phase_seen:
				for u: BattleUnit in b.units:
					if u.alive and u.visual_role in ["bone_warden","gart"] and not u.enraged and u.hp>0.0:
						if u.hp/u.max_hp>u.enrage_threshold:
							u.take_damage(maxf(0.0,(u.hp - u.max_hp*(u.enrage_threshold-0.01))/maxf(0.001,u.damage_taken_multiplier)))
							phase_injected=true
			await process_frame
			if not is_instance_valid(b): break
			for u: BattleUnit in b.units:
				if u.enraged and u.visual_role in ["bone_warden","gart"] and not phase_seen:
					phase_seen=true
					phase_frame=i
				_log({"type":"actor","role":u.visual_role,"team":u.team,"p":[u.position.x,u.position.y],"hp":u.hp,"alive":u.alive,"enraged":u.enraged})
			if phase_frame>=0 and i>phase_frame+90: break
		_log({"type":"route_end","phase_injected":phase_injected})
		print("AUDIO_ROUTE ",id," frame=",frame_i," injected=",phase_injected)
		session.return_to_hub()
		hub=await _wait_hub()
		if hub==null:
			quit(6)
			return
	log_file.close()
	print("AUDIO_CAPTURE_DONE")
	quit()
