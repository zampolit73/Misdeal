extends "res://scripts/dev/court_redirect132_native.gd"
## Replay exact 13.2 positive/negative legal fixtures with original or previously
## isolated 12.7 seal. Native 60Hz and real mixer remain inherited.
func _prepare(b: Control, front: String, tactic: String, front_y: float) -> bool:
	var mode:=OS.get_environment("MISDEAL_QA_SEAL134")
	if mode not in ["baseline","candidate"] or not super._prepare(b,front,tactic,front_y):
		return false
	b.court_verdict_controller.set_meta("qa_court_seal127_mode",mode)
	return true

func _rect_values(rect: Rect2) -> Array[float]:
	return [rect.position.x,rect.position.y,rect.size.x,rect.size.y]

func _draw_sample(b: Control) -> bool:
	if not super._draw_sample(b):
		return false
	var court: CourtVerdictController=b.court_verdict_controller
	var readouts: Array[Dictionary]=[]
	for u: BattleUnit in b.units:
		if not is_instance_valid(u):
			continue
		if u.alive:
			if u.health_bar.is_visible_in_tree():
				var hp:=u.health_bar.get_global_rect()
				var occupied:=Rect2(hp.position-Vector2(15.0,5.0),hp.size+Vector2(15.0,10.0))
				readouts.append({"kind":"hp","id":u.get_instance_id(),"rect":_rect_values(occupied),"bar":_rect_values(hp)})
			if u.name_label.is_visible_in_tree():
				readouts.append({"kind":"name","id":u.get_instance_id(),"rect":_rect_values(u.name_label.get_global_rect())})
		if not is_instance_valid(u.art_sprite):
			continue
		var displayed_anim: String=""
		var displayed_cel: int=-1
		if u.sprite_frames!=null and u.sprite_frames.has_animation(u.frame_state):
			for i in range(u.sprite_frames.get_frame_count(u.frame_state)):
				if u.art_sprite.texture==u.sprite_frames.get_frame_texture(u.frame_state,i):
					displayed_anim=u.frame_state
					displayed_cel=i
					break
		if displayed_cel<0 and u.sprite_frames!=null:
			for anim: StringName in u.sprite_frames.get_animation_names():
				for i in range(u.sprite_frames.get_frame_count(anim)):
					if u.art_sprite.texture==u.sprite_frames.get_frame_texture(anim,i):
						displayed_anim=String(anim)
						displayed_cel=i
						break
				if displayed_cel>=0: break
		var pose:=_actor(u)
		pose.merge({"type":"pose134","anim":u.frame_state,"displayed_anim":displayed_anim,
			"displayed_cel":displayed_cel,"state_elapsed":u.frame_time,"flip_h":u.art_sprite.flip_h,
			"moving":u.visual_moving,"attacking":u.attack_animating,"alpha":u.modulate.a,
			"visible":u.art_sprite.is_visible_in_tree(),"art_scale":[u.art_sprite.scale.x,u.art_sprite.scale.y],
			"root_scale":[u.scale.x,u.scale.y],"rotation":u.art_sprite.rotation})
		_log(pose)
	for node in get_nodes_in_group("combat_float_readouts"):
		var label:=node as Label
		if label==null or not label.is_visible_in_tree() or label.get_parent().get_parent()!=b.units_layer:
			continue
		var anchor:=label.get_parent() as Node2D
		if anchor.modulate.a<=0.12:
			continue
		readouts.append({"kind":"float","rect":_rect_values(label.get_global_rect())})
	_log({"type":"court_seal_proof","drawn":court.qa127_drawn.duplicate(),"readouts":readouts})
	return true
