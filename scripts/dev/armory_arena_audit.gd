extends "res://scripts/dev/armorer_contact_audit.gd"
## All three exact authored backgrounds, one unchanged 4.4 fight.
const PLATES := "res://assets/pixel/battle/arenas/qa_combat_diversity_armory/"
var arena := "base"
var formation_id := 0
var policy_id := ""
var images_written: Dictionary = {}
var snapshots: Array[Dictionary] = []

func _directional_route() -> String:
	return "diversity44:armory_contact_b" if arena=="base" else "diversity45:armory_arena_"+arena

func _open(candidate: String,formation: int,party: Array) -> Control:
	var b := await super._open(candidate,formation,party)
	if not is_instance_valid(b):
		return b
	_check(b.encounter.arena_id=="iron_wall" and b._get_combat_bounds()==Rect2(90,284,1080,158),"mechanical ground and audio ID unchanged")
	_check(b.armory_hazard.enabled and not b.armory_hazard.narrow_sweep,"same selected 110 degree mechanic")
	if arena!="base":
		var plate: Texture2D = b.battle_backdrop.texture
		_check(plate.resource_path==PLATES+arena+".webp" and plate.get_size()==Vector2(1280,720),"exact original arena plate")
		_check(b.battle_backdrop.living_profile_id.is_empty() and b.battle_backdrop.living_material==null and b.battle_backdrop.material==null,"no inherited Iron Wall mask")
	return b

func _capture_preparation(b: Control,stem: String) -> void:
	# Source cel and exact transform of every actual actor; diagnostic
	# composite only, not a native framebuffer.
	var rows: Array[Dictionary] = []
	for i in range(b.units.size()):
		var u: BattleUnit = b.units[i]
		var sprite: Sprite2D = u.art_sprite
		var img := sprite.texture.get_image()
		var filename := stem+"_"+str(i)+".png"
		_check(img!=null and img.save_png(output.path_join(filename))==OK,"actual actor texture exported")
		var rect := sprite.get_rect()
		var origin := sprite.to_global(rect.position)
		var end := sprite.to_global(rect.end)
		rows.append({"file":filename,"role":u.visual_role,"team":u.team,"origin":[origin.x,origin.y],
			"size":[end.x-origin.x,end.y-origin.y],"flip_h":sprite.flip_h,"flip_v":sprite.flip_v,
			"foot":[u.global_position.x,u.global_position.y],"sole_y":u.get_animation_sole_y(),"cell_height":u.get_animation_cell_height()})
		_check(u.global_position.y>=380.0 and u.global_position.y<=538.0,"actual feet in stable walkable band")
	snapshots.append({"arena":arena,"formation":formation_id,"policy":policy_id,"actors":rows})

func _sample(b: Control,stage: String) -> void:
	super._sample(b,stage)
	var stem := arena+"_"+str(formation_id)+"_"+policy_id
	if stage=="prep" and not drawn and policy_id=="packed":
		_capture_preparation(b,stem)
	if drawn:
		var phase := stage
		if stage=="combat":
			if b.armory_hazard.phase==b.armory_hazard.WARN:
				phase="warning"
			elif b.armory_hazard.phase==b.armory_hazard.RECOVER:
				phase="recovery"
			else:
				phase="combat"
		if phase in ["prep","warning","recovery","combat","result"] and not images_written.has(phase):
			var frame := root.get_texture().get_image()
			_check(frame!=null and frame.get_size()==Vector2i(1280,720) and frame.save_png(output.path_join(stem+"_"+phase+".png"))==OK,"actual viewport frame")
			images_written[phase]=true

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 and args.size()!=3:
		push_error("Usage: output [a|b|c 0|1]")
		quit(1)
		return
	output=args[0]
	drawn=DisplayServer.get_name()!="headless"
	DirAccess.make_dir_recursive_absolute(output)
	var base = JSON.parse_string(FileAccess.get_file_as_string(NATIVE_BASELINE if drawn else BASELINE))
	for row: Dictionary in base.cases:
		baseline[_key(row.candidate,row.formation,row.party,row.policy)]=row
	state=root.get_node("RunState")
	save=load("res://scripts/core/run_save_service.gd")
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if not is_instance_valid(hub):
		quit(1)
		return
	session=hub.session
	for row: Dictionary in hub.get_entries():
		for key in ROUTES:
			if row.id==ROUTES[key]:
				entries[key]=row
	_check(entries.size()==6,"baseline F6 routes retained")
	var specs: Array = []
	if args.size()==3:
		if not args[1] in ["a","b","c"] or not args[2] in ["0","1"]:
			quit(1)
			return
		specs.append([args[1],int(args[2]),PARTIES_BY_NAME.trio,"packed"])
	elif drawn:
		quit(1)
		return
	else:
		for f in [0,1]:
			for plate in ["base","a","b","c"]:
				specs.append([plate,f,PARTIES_BY_NAME.trio,"packed"])
				specs.append([plate,f,PARTIES_BY_NAME.jack,"spread_assault"])
	var results: Array = []
	for spec: Array in specs:
		arena=spec[0]
		formation_id=spec[1]
		policy_id=spec[3]
		images_written.clear()
		var row := await _fight("original_b",formation_id,spec[2],policy_id)
		_check(not row.is_empty(),"real fight result")
		if row.is_empty():
			quit(1)
			return
		row["arena"]=arena
		results.append(row)
		var src := output.path_join(row.case+".jsonl")
		var dest := output.path_join(arena+"_"+row.case+".jsonl")
		_check(DirAccess.rename_absolute(src,dest)==OK,"unique exact frame ledger")
		if drawn:
			_check(images_written.has("prep") and images_written.has("combat") and images_written.has("result"),"required native viewport states")
		await _back()
	_check(exact_cases==specs.size(),"all exact paired cases")
	_check(caption_body_intersections==0 and caption_owner_errors==0 and caption_samples>0,"readout obstacles and ownership")
	var report := {"checks":checks,"failures":failures,"display":DisplayServer.get_name(),"fixed_fps":60,
		"cases":results,"exact_cases":exact_cases,"caption_rects":caption_rects,"caption_body_intersections":caption_body_intersections,
		"caption_owner_errors":caption_owner_errors,"ordinary_contacts":contact_counts,"sweep_damage_contacts":sweep_damage_contacts}
	var file := FileAccess.open(output.path_join("arena.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(report))
	file.close()
	file=FileAccess.open(output.path_join("preparation.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(snapshots))
	file.close()
	print("DIVERSITY45_RESULT "+JSON.stringify({"checks":checks,"failures":failures,"cases":results.size(),"exact":exact_cases}))
	quit(0 if failures==0 else 1)
