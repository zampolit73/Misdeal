extends "res://scripts/dev/combat_diversity_kennels_pair_audit.gd"
## Exact 1.7 plates with the same actual 3.7 original role art and B mechanic.
## Reuse the natural battle, ordered damage, contact, caption and native capture
## machinery rather than inventing another simulation or forcing warning frames.
const ARENA_ROUTES := {
	"pair_arena_a_b":"diversity50:kennels_arena_a",
	"pair_arena_b_b":"diversity50:kennels_arena_b",
	"pair_arena_c_b":"diversity50:kennels_arena_c",
}
const ARENA_TEXTURES := "res://assets/pixel/battle/arenas/qa_combat_diversity_kennels/"

func _check(ok: bool, description: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error("DIVERSITY50: "+description)

func _open(candidate: String, formation: int, party: Array) -> Control:
	# All keys end in _b: inherited audit checks original sequential lunge B.
	var b := await super._open(candidate,formation,party)
	if not is_instance_valid(b): return null
	var label: String=candidate.split("_")[2]
	_check(b.arena_review and b.preview_label==label.to_upper() and b.battle_backdrop.texture.resource_path==ARENA_TEXTURES+label+".webp","exact background and review label")
	_check(b.battle_backdrop.living_profile_id.is_empty() and b.kennels_tactics.enabled and not b.kennels_tactics.individual_rest and b.pair_art_ready,"original 3.7 art and exact B mechanic, no inherited crypt effect")
	return b

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		native_dir=args[0]
		if DisplayServer.get_name()=="headless":
			push_error("Native capture requires display")
			quit(1)
			return
		DirAccess.make_dir_recursive_absolute(native_dir)
	state=root.get_node("RunState")
	save=load("res://scripts/core/run_save_service.gd")
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if not is_instance_valid(hub):
		quit(1)
		return
	session=hub.session
	for row: Dictionary in hub.get_entries():
		for key in ARENA_ROUTES:
			if row.id==ARENA_ROUTES[key]: entries[key]=row
	_check(entries.size()==ARENA_ROUTES.size(),"three original-art arena routes")
	if entries.size()!=ARENA_ROUTES.size():
		quit(1)
		return
	var parties: Array=[["knight"],["ranger"],["mage"],["knight","ranger","mage"]]
	if not native_dir.is_empty(): parties=[["knight"],["knight","ranger","mage"]]
	var pairs := 0
	var matched := 0
	var natural_cases := 0
	for party: Array in parties:
		for formation in [0,1]:
			var baseline := await _natural("pair_arena_b_b",formation,party,"packed")
			natural_cases+=1
			for candidate in ["pair_arena_a_b","pair_arena_c_b"]:
				var other := await _natural(candidate,formation,party,"packed")
				natural_cases+=1
				pairs+=1
				var same := not baseline.is_empty() and baseline==other
				matched+=int(same)
				_check(same,"exact mechanics, paths, HP, positions, ordered damage and outcome: "+candidate+" "+str(party)+" "+str(formation))
				if not same:
					for key in baseline:
						if baseline[key]!=other.get(key): print("DIVERSITY50_DIFF "+key+" "+str(baseline[key]).left(600)+" != "+str(other.get(key)).left(600))
	_check(contact_hits>0 and contact_good==contact_hits and lunge_hits>0 and handler_hits>0 and hound_hits>0,"real contact for original hounds and keeper")
	_check(caption_samples>0 and caption_rects>0 and caption_body_intersections==0 and caption_active_enemy_names==0 and caption_joined_names>0 and caption_owner_errors==0,"readout layout and target identity preserved")
	_check(command_violations==0,"handler command obeys actual state")
	var result := {"checks":checks,"failures":failures,"cases":natural_cases,"pairs":pairs,"exact_pairs":matched,"contact_hits":contact_hits,"correct_contact":contact_good,"lunge_hits":lunge_hits,"hound_hits":hound_hits,"handler_hits":handler_hits,"caption_rects":caption_rects,"caption_body_intersections":caption_body_intersections,"caption_joined_names":caption_joined_names,"caption_owner_errors":caption_owner_errors,"native_frames":native_frames.size()}
	if not native_dir.is_empty():
		var manifest := FileAccess.open(native_dir.path_join("manifest.json"),FileAccess.WRITE)
		manifest.store_string(JSON.stringify({"result":result,"frames":native_frames},"\t"))
	print("DIVERSITY50_RESULT "+JSON.stringify(result))
	quit(0 if failures==0 else 1)
