extends SceneTree
# Native isolated QA only. Run at --fixed-fps 30 with an absolute output path;
# captures every second rendered frame at 15 fps. A labelled forced threshold
# is used only if a boss hasn't naturally reached phase two by the QA checkpoint.
# Optional jack_case exercises a recruited pet and explicitly labelled QA hit/death.
var out: String
var route_ids: Array[String] = ["card:last_bell", "road_battle:act2_two_uniforms", "card:bone_warden", "road_battle:act2_gart_xiii"]
var total_frames := 0
var log_file: FileAccess
var readout_log: FileAccess
var physical_log: FileAccess
func _initialize() -> void:
	call_deferred("_run")
func _wait_hub() -> Node:
	for i in range(600):
		await process_frame
		if current_scene != null and current_scene.scene_file_path.ends_with("qa_hub.tscn") and not current_scene.get_entries().is_empty():
			return current_scene
	return null
func _start_real(b: Control) -> void:
	var plan: Node=b.combat_plan_controller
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
	if OS.get_cmdline_user_args().size()>1:
		route_ids.assign(OS.get_cmdline_user_args().slice(1))
	DirAccess.make_dir_recursive_absolute(out)
	log_file=FileAccess.open(out.path_join("telemetry.jsonl"),FileAccess.WRITE)
	readout_log=FileAccess.open(out.path_join("readout_telemetry.jsonl"),FileAccess.WRITE)
	physical_log=FileAccess.open(out.path_join("physicality.jsonl"),FileAccess.WRITE)
	root.size=Vector2i(1280,720)
	change_scene_to_file("res://scenes/dev/qa_hub.tscn")
	var hub: Node = await _wait_hub()
	if hub == null:
		push_error("NO HUB")
		quit(1)
		return
	var session := root.get_node("QAHubSession")
	session.hidden_panel=true
	for route in route_ids:
		var jack_case := route == "jack_case"
		var id := "card:last_bell" if jack_case else route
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
		var options := {"roles":["knight","ranger","mage"],"gold":200,"seed":713,"upgrades":true}
		if jack_case:
			if not session.prepare(entry, options):
				quit(3)
				return
			root.get_node("RunState").set_event_outcome("jack","recruited")
			change_scene_to_file(entry.scene)
		elif not session.launch_entry(entry, options):
			push_error("launch error "+id)
			quit(3)
			return
		await process_frame
		await process_frame
		await process_frame
		var b: Control = current_scene.battle if id.begins_with("road_battle:") else current_scene
		if not is_instance_valid(b):
			push_error("no battle")
			quit(4)
			return
		# QA comparative melee and Market pilots must not be used to approve the live renderer.
		var fx: Node = b.get_node_or_null("UnitsLayer/CombatReadabilityPreview")
		if fx!=null and fx.has_method("set_preview"): fx.set_preview(false)
		var folder:=out.path_join(route.replace(":","_"))
		var pet_hit := -1
		var pet_killed := false
		var hero_killed := false
		DirAccess.make_dir_recursive_absolute(folder)
		var previous: Dictionary={}
		var walked:=0
		var reversed:=0
		var phase_seen:=false
		var phase_frame:=-1
		var phase_injected:=false
		var began:=false
		var frame_i:=0
		for i in range(600 if "gart" in id else 360):
			if not is_instance_valid(b) or b.battle_finished: break
			if not began and b.warden_intro==null:
				_start_real(b)
				began=true
			if b.wave_intermission:
				_start_real(b)
			# Capture natural phase transitions when reached; otherwise a labelled
			# direct QA threshold exercise through the authentic take_damage path.
			if jack_case:
				for u: BattleUnit in b.units:
					if u.visual_role == "jack" and u.alive:
						if pet_hit < 0 and u.frame_state == "attack":
							u.take_damage(4.0, "knight", u.global_position + Vector2(30,60))
							pet_hit = i
							print("QA pet hit frame=",i)
						elif pet_hit >= 0 and not pet_killed and i >= pet_hit+21:
							u.take_damage(10000.0)
							pet_killed = true
							print("QA pet death frame=",i)
					elif u.visual_role == "knight" and u.alive and i >= 170 and not hero_killed:
						u.take_damage(10000.0)
						hero_killed = true
						print("QA hero death frame=",i)
			if i>220 and not phase_seen:
				for u: BattleUnit in b.units:
					if u.alive and u.visual_role in ["bone_warden","gart"] and not u.enraged and u.hp>0.0:
						if u.hp/u.max_hp>u.enrage_threshold:
							u.take_damage(maxf(0.0,(u.hp - u.max_hp*(u.enrage_threshold-0.01))/maxf(0.001,u.damage_taken_multiplier)))
							phase_injected=true
			await process_frame
			if not is_instance_valid(b): break
			for u: BattleUnit in b.units:
				if not u.alive: continue
				var key:=u.get_instance_id()
				var d: Vector2=u.position-previous.get(key,u.position)
				previous[key]=u.position
				var source_left: bool=not u.uses_polished_enemy_art and u.SOURCE_FACES_LEFT_ROLES.has(u.visual_role)
				var facing_left: bool=u.art_sprite.flip_h!=source_left
				var actual_walk := false
				if u.sprite_frames != null and u.frame_state=="walk":
					for f in range(u.sprite_frames.get_frame_count("walk")):
						if u.art_sprite.texture==u.sprite_frames.get_frame_texture("walk",f):
							actual_walk=true
				if u.combat_started and actual_walk and absf(d.x)>0.65 and absf(d.x)>absf(d.y)*0.55:
					walked+=1
					if facing_left!=(d.x<0.0): reversed+=1
				if u.enraged and u.visual_role in ["bone_warden","gart"] and not phase_seen:
					phase_seen=true
					phase_frame=i
				log_file.store_line(JSON.stringify({"route":route,"frame":i,"role":u.visual_role,"team":u.team,"p":[u.position.x,u.position.y],"hp":u.hp,"anim":u.frame_state,"actual_walk":actual_walk,"flip":facing_left,"moving":u.visual_moving,"dx":d.x,"dy":d.y,"enraged":u.enraged}))
			var reads: Array[Rect2] = []
			var floats: Array[Rect2] = []
			for a: BattleUnit in b.units:
				if a.alive and a.health_bar.is_visible_in_tree():
					reads.append(Rect2(a.health_bar.global_position - Vector2(14,2), a.health_bar.size + Vector2(14,4)))
				if a.alive and a.name_label.is_visible_in_tree():
					reads.append(a.name_label.get_global_rect())
			for n in b.get_node("UnitsLayer").get_children():
				var lab := n as Label
				if n is Node2D and n.has_node("FloatLabel"):
					lab = n.get_node("FloatLabel") as Label
				if lab != null and lab.visible and lab.modulate.a > 0.20 and n.modulate.a > 0.20 and (lab.z_index in [2000,2100,2101]):
					var f: Font = lab.get_theme_font("font")
					var sz := lab.get_theme_font_size("font_size")
					var ex := f.get_string_size(lab.text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz)
					var mid := lab.global_position + lab.size * 0.5
					floats.append(Rect2(mid - ex * 0.5, ex))
			var captions_hit := 0
			var pairs_hit := 0
			for j in range(floats.size()):
				for r in reads:
					if floats[j].intersects(r): captions_hit += 1
				for k in range(j):
					if floats[j].intersects(floats[k]): pairs_hit += 1
			readout_log.store_line(JSON.stringify({"route":route,"frame":i,"floats":floats.size(),"caption_hits":captions_hit,"float_hits":pairs_hit}))
			if i%2==0:
				await RenderingServer.frame_post_draw
				for u: BattleUnit in b.units:
					if u.sprite_frames == null:
						continue
					var cel := -1
					if u.sprite_frames.has_animation(u.frame_state):
						for index in range(u.sprite_frames.get_frame_count(u.frame_state)):
							if u.art_sprite.texture == u.sprite_frames.get_frame_texture(u.frame_state,index):
								cel=index
					var sole := u.art_sprite.to_global(Vector2(0,u.get_animation_sole_y()-48.0))
					physical_log.store_line(JSON.stringify({"route":route,"frame":i,"role":u.visual_role,"team":u.team,"p":[u.position.x,u.position.y],"hp":u.hp,"anim":u.frame_state,"cel":cel,"alive":u.alive,"sole_error":sole.y-u.global_position.y-u.FLOOR_CONTACT_Y,"root_scale":u.scale.x,"sprite_ratio":[u.art_sprite.scale.x/u.base_sprite_scale.x,u.art_sprite.scale.y/u.base_sprite_scale.y],"alpha":u.modulate.a,"frame_time":u.frame_time,"enraged":u.enraged,"attacking":u.attack_animating}))
				var image:=root.get_texture().get_image()
				if image==null or image.get_size()!=Vector2i(1280,720):
					push_error("No native image"); quit(5); return
				image.save_jpg(folder.path_join("%04d.jpg"%frame_i),0.84)
				frame_i+=1
				total_frames+=1
			if phase_frame>=0 and i>phase_frame+90: break
		if jack_case and (pet_hit < 0 or not pet_killed or not hero_killed):
			push_error("Jack physicality fixture incomplete: attack/hit/death checkpoints missing")
			quit(8)
			return
		print("MOTION ",route," captured=",frame_i," walk_samples=",walked," reversed=",reversed," phase=",phase_seen," injected=",phase_injected," phase_frame=",phase_frame)
		session.return_to_hub()
		hub=await _wait_hub()
		if hub==null: quit(6); return
	log_file.close()
	readout_log.close()
	physical_log.close()
	print("MOTION_CAPTURE_DONE ",total_frames)
	quit()
