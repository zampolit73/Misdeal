extends SceneTree
## Native A-only baseline; no forced attacks, deaths, scale changes or new rules.
## Fixed 60 Hz Movie Maker records every rendered frame, at normal game speed.
var out := ""
var state: Node
var battle: Control
var save: GDScript
var ledger: FileAccess
var tick := 0
var event_count := 0
var damage_events := 0
var received_events := 0
var attack_events := 0
var previous: Dictionary = {}
var ink_cache: Dictionary = {}
var live_samples := 0
var body_overlap_frames := 0
var hp_overlap_frames := 0
var max_body_pairs := 0
var max_hp_pairs := 0
var stage := "setup"
var audio_cues := 0
var audio_variant := "A"
var actor_cues := 0

func _cue(event: String, role: String, family: String, disposition: String, voice: int, displaced: int) -> void:
	audio_cues += 1
	_log({"type":"cue","cue_index":audio_cues,"event":event,"role":role,"family":family,"disposition":disposition,"voice":voice,"displaced_priority":displaced})

func _actor_cue(a: BattleUnit, event: String) -> void:
	actor_cues += 1
	_log({"type":"actor_cue","actor_cue_index":actor_cues,"actor":_id(a),"role":a.visual_role,"event":event,"pose":_pose(a)})

func _initialize() -> void:
	call_deferred("_run")

func _fail(message: String) -> void:
	push_error("Q03_MOTION_FAIL: " + message)
	quit(1)

func _log(row: Dictionary) -> void:
	row.merge({"tick":tick,"engine_frame":Engine.get_process_frames(),"stage":stage,"seconds":battle.combat_elapsed})
	if ledger != null:
		ledger.store_line(JSON.stringify(row))

func _xy(v: Vector2) -> Array:
	return [v.x,v.y]

func _rect(r: Rect2) -> Array:
	return [r.position.x,r.position.y,r.size.x,r.size.y]

func _pose(a: BattleUnit) -> String:
	var tex := a.art_sprite.texture
	if a.qa_command_texture != null and tex == a.qa_command_texture:
		return "command:0"
	if a.sprite_frames == null:
		return "static"
	var clips: Array[StringName] = [StringName(a.frame_state)]
	if a.qa_attack_variant != "attack":
		clips.append(StringName(a.qa_attack_variant))
	for clip in a.sprite_frames.get_animation_names():
		if not clips.has(clip):
			clips.append(clip)
	for clip in clips:
		if not a.sprite_frames.has_animation(clip):
			continue
		for i in range(a.sprite_frames.get_frame_count(clip)):
			if tex == a.sprite_frames.get_frame_texture(clip,i):
				return "%s:%d" % [clip,i]
	return "unknown"

func _id(a: BattleUnit) -> int:
	return battle.units.find(a)

func _attack(a: BattleUnit,v: BattleUnit) -> void:
	event_count += 1
	attack_events += 1
	_log({"type":"attack","seq":event_count,"actor":_id(a),"victim":_id(v),"pose":_pose(a),"actor_p":_xy(a.position),"victim_p":_xy(v.position)})

func _damage(a: BattleUnit,v: BattleUnit,loss: float) -> void:
	event_count += 1
	damage_events += 1
	_log({"type":"diagnostic_damage","seq":event_count,"actor":_id(a),"victim":_id(v),"loss":loss,"pose":_pose(a),"victim_hp":v.hp})

func _received(v: BattleUnit,loss: float) -> void:
	event_count += 1
	received_events += 1
	_log({"type":"received","seq":event_count,"victim":_id(v),"loss":loss,"hp":v.hp})

func _heal(a: BattleUnit,v: BattleUnit,amount: float) -> void:
	event_count += 1
	_log({"type":"heal","seq":event_count,"actor":_id(a),"recipient":_id(v),"amount":amount,"hp":v.hp})

func _death(a: BattleUnit) -> void:
	event_count += 1
	_log({"type":"death","seq":event_count,"actor":_id(a),"hp":a.hp})

func _sweep_resolving() -> void:
	var h: Node = battle.armory_hazard
	var members: Array[int] = []
	for a: BattleUnit in battle.units:
		if a.team == 0 and a.alive and a.combat_started and h.contains(a.position):
			members.append(_id(a))
	event_count += 1
	_log({"type":"sweep_resolve","seq":event_count,"source":_id(h.source),"members":members,"origin":_xy(h.locked_origin),"direction":_xy(h.locked_direction),"pose":_pose(h.source)})

func _sweep_damage(v: BattleUnit,amount: float) -> void:
	event_count += 1
	_log({"type":"sweep_damage","seq":event_count,"victim":_id(v),"amount":amount,"hp":v.hp})

func _ink(s: Sprite2D) -> Rect2:
	if s.texture == null:
		return Rect2()
	var id := s.texture.get_instance_id()
	if not ink_cache.has(id):
		var img := s.texture.get_image()
		if img == null or img.is_empty(): return Rect2()
		ink_cache[id] = {"used":img.get_used_rect(),"size":img.get_size()}
	var cached: Dictionary = ink_cache[id]
	var used: Rect2i = cached.used
	var size: Vector2i = cached.size
	var local := s.get_rect()
	var ratio := local.size / Vector2(size)
	var x := size.x-used.end.x if s.flip_h else used.position.x
	var y := size.y-used.end.y if s.flip_v else used.position.y
	var r := Rect2(local.position+Vector2(x,y)*ratio,Vector2(used.size)*ratio)
	return s.get_global_transform_with_canvas()*r

func _hazard() -> Dictionary:
	if battle.encounter.encounter_id == "cursed_armory":
		var h: Node = battle.armory_hazard
		return {"kind":"sweep","phase":h.phase,"running":h.running,"held":h.held,"warnings":h.warnings,"resolves":h.resolves,"hits":h.hits,"cancellations":h.cancellations,"origin":_xy(h.locked_origin),"direction":_xy(h.locked_direction)}
	if battle.encounter.encounter_id == "cursed_kennels":
		var h: Node = battle.kennels_tactics
		return {"kind":"lunge","phase":h.phase,"running":h.running,"warnings":h.warnings,"launches":h.launches,"contacts":h.contacts,"misses":h.misses,"cancellations":h.cancellations,"intercepts":h.intercepts,"origin":_xy(h.origin),"endpoint":_xy(h.endpoint),"source":_id(h.source) if is_instance_valid(h.source) else -1}
	return {}

func _sample() -> void:
	var actors: Array = []
	var bodies: Array[Rect2] = []
	var bars: Array[Rect2] = []
	var ids: Array[int] = []
	var bar_ids: Array[int] = []
	for a: BattleUnit in battle.units:
		var id := _id(a)
		var step: Vector2 = a.position-previous.get(id,a.position)
		previous[id] = a.position
		var art := a.art_sprite
		var ink := _ink(art)
		var bar := a.health_bar.get_global_rect()
		var facing_left: bool = art.flip_h != (not a.uses_polished_enemy_art and a.SOURCE_FACES_LEFT_ROLES.has(a.visual_role))
		actors.append({"id":id,"role":a.visual_role,"team":a.team,"resource":a.unit_data.resource_path,"p":_xy(a.position),"step":_xy(step),"hp":a.hp,"max_hp":a.max_hp,"alive":a.alive,"target":_id(a.target) if is_instance_valid(a.target) else -1,"pose":_pose(a),"state":a.frame_state,"facing_left":facing_left,"moving":a.visual_moving,"attacking":a.attack_animating,"native_ai":a.combat_started,"ink":_rect(ink),"bar":_rect(bar),"bar_anchor":_xy(a.health_bar_anchor),"bar_visible":a.health_bar.is_visible_in_tree(),"art_visible":art.is_visible_in_tree(),"alpha":a.modulate.a*art.modulate.a})
		if a.alive and art.is_visible_in_tree() and ink.has_area():
			bodies.append(ink)
			ids.append(id)
		if a.alive and a.health_bar.is_visible_in_tree():
			bars.append(bar)
			bar_ids.append(id)
	var pairs: Array = []
	var hp_pairs: Array = []
	for i in range(bodies.size()):
		for j in range(i+1,bodies.size()):
			if bodies[i].intersects(bodies[j]):
				pairs.append([ids[i],ids[j]])
		for j in range(bars.size()):
			if bodies[i].intersects(bars[j]):
				hp_pairs.append([ids[i],bar_ids[j]])
	if stage == "combat":
		live_samples += 1
		body_overlap_frames += int(not pairs.is_empty())
		hp_overlap_frames += int(not hp_pairs.is_empty())
		max_body_pairs = maxi(max_body_pairs,pairs.size())
		max_hp_pairs = maxi(max_hp_pairs,hp_pairs.size())
	_log({"type":"frame","actors":actors,"body_aabb_pairs":pairs,"hp_body_aabb_pairs":hp_pairs,"hazard":_hazard(),"time_scale":Engine.time_scale})

func _frame() -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	tick += 1

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=4 or DisplayServer.get_name()=="headless" or not args[0].is_absolute_path() or args[1] != "cursed_armory" or args[2] != "packed" or args[3] not in ["A","B"]:
		_fail("usage: native -- <absolute output> <arena> <packed|spread>")
		return
	out=args[0]
	audio_variant=args[3]
	var id := args[1]
	var policy := args[2]
	DirAccess.make_dir_recursive_absolute(out)
	root.size=Vector2i(1280,720)
	Engine.time_scale=1.0
	state=root.get_node("RunState")
	save=load("res://scripts/core/run_save_service.gd")
	save.shared=save.new()
	var memory: GDScript=load("res://scripts/memory/memory_profile.gd")
	memory.shared=memory.new()
	var archive: GDScript=load("res://scripts/core/wizard_archive.gd")
	archive.shared=archive.new()
	seed(731210)
	state.reset_run()
	state.choose_protagonist("knight")
	state.recruit_companion("ranger","Q03 motion QA")
	state.recruit_companion("mage","Q03 motion QA")
	state.combat_formation_by_card[id]=0
	if id=="act2_mill_channel":
		var card: Dictionary={}
		for row in load("res://resources/act2/southern_road_deck.json").data:
			if row.id==id: card=row
		if card.is_empty():
			_fail("missing canonical road card")
			return
		battle=load("res://scenes/battle/battle.tscn").instantiate()
		battle.set_script(load("res://scripts/dev/act2_deck_battle.gd"))
		battle.road_card=card
		battle.road_facts={}
		battle.isolated_encounter_review=true
	else:
		state.active_card_id=id
		state.cards_resolved=2
		state.select_encounter("res://resources/encounters/%s.tres"%id)
		battle=load("res://scenes/battle/%s/battle.tscn"%id).instantiate()
	root.add_child(battle)
	current_scene=battle
	for i in range(40):
		await _frame()
	if not is_instance_valid(battle) or current_scene!=battle or battle.encounter.encounter_id!=id or battle.enemy_formation_variant!=0 or battle.units.size()!=3+battle.encounter.enemy_unit_paths.size():
		_fail("canonical route, formation or roster mismatch")
		return
	if not battle.combat_audio.enable_qa_recording_clock(60):
		_fail("Q04 audio fixed clock rejected")
		return
	battle.combat_audio.set_meta("qa_q04_armor_audio", audio_variant == "B")
	var plan: Node=battle.combat_plan_controller
	if not is_instance_valid(plan) or not plan.editable():
		_fail("real combat planner unavailable")
		return
	load("res://scripts/battle/planning/battle_plan_presets.gd").apply(plan.plans,"assault")
	var positions: Array[Vector2] = []
	positions.assign([Vector2(505,365),Vector2(455,330),Vector2(455,405)] if policy=="packed" else [Vector2(505,365),Vector2(245,330),Vector2(180,405)])
	var placed: Array=[]
	var j:=0
	for a: BattleUnit in battle.units:
		if a.team==0:
			if not a.placement_enabled:
				_fail("placement disabled")
				return
			a.position=a._clamp_to_placement_regions(positions[j])
			placed.append({"role":a.visual_role,"requested":_xy(positions[j]),"actual":_xy(a.position)})
			j+=1
		a.diagnostic_attack.connect(_attack)
		a.diagnostic_damage.connect(_damage)
		a.damage_received.connect(_received)
		a.diagnostic_heal.connect(_heal)
		a.died.connect(_death)
	if id=="cursed_armory":
		battle.armory_hazard.sweep_resolving.connect(_sweep_resolving)
		battle.armory_hazard.sweep_damage.connect(_sweep_damage)
	ledger=FileAccess.open(out.path_join("events.jsonl"),FileAccess.WRITE)
	if ledger==null:
		_fail("cannot create ledger")
		return
	battle.combat_audio.diagnostic_cue.connect(_cue)
	for a: BattleUnit in battle.units:
		a.diagnostic_audio_requested.connect(_actor_cue)
	stage="prep"
	_log({"type":"setup","arena":id,"policy":policy,"formation":0,"seed":731210,"party":state.party_roles,"placed":placed,"plate":battle.battle_backdrop.texture.resource_path,"floor":_rect(battle._get_combat_bounds()),"fps":60,"audio_clock_fps":battle.combat_audio.get_qa_recording_clock_fps(),"audio_variant":audio_variant,"visual_variant":"A"})
	for i in range(60):
		await _frame()
		_sample()
	stage="intro"
	plan.start_planned_battle()
	if not battle.combat_started:
		_fail("actual combat did not start")
		return
	for i in range(6000):
		await _frame()
		stage="result" if battle.battle_finished else ("combat" if battle.combat_live else "intro")
		_sample()
		if battle.battle_finished:
			break
	if not battle.battle_finished or live_samples==0 or attack_events==0 or received_events==0:
		_fail("incomplete natural fight")
		return
	stage="result"
	for i in range(60):
		await _frame()
		_sample()
	var summary: Dictionary={"arena":id,"policy":policy,"formation":0,"variant":"A","ticks":tick,"live_samples":live_samples,"seconds":battle.combat_elapsed,"won":state.last_battle_won,"events":event_count,"attacks":attack_events,"diagnostic_damage":damage_events,"received":received_events,"body_aabb_frames":body_overlap_frames,"hp_body_aabb_frames":hp_overlap_frames,"max_body_pairs":max_body_pairs,"max_hp_body_pairs":max_hp_pairs,"audio_cues":audio_cues,"actor_cues":actor_cues,"hazard":_hazard(),"placement":placed}
	_log({"type":"summary","data":summary})
	ledger.close()
	var result:=FileAccess.open(out.path_join("summary.json"),FileAccess.WRITE)
	if result==null or not save.shared.path.is_empty():
		_fail("summary or isolated slot")
		return
	result.store_string(JSON.stringify(summary,"\t"))
	result.close()
	print("Q03_MOTION_PASS "+JSON.stringify(summary))
	quit(0)
