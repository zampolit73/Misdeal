extends "res://scripts/dev/battery_campaign_reserve_support_run.gd"
## Native evidence of the same QA preparation on the real campaign screen.
## The policy computes legal placements/orders; the UI roundtrip and target
## start/Continue/reward are actual viewport input, not pressed.emit().
var capture_dir := OS.get_environment("MISDEAL_BATTERY_CAPTURE_DIR")
var mounted := -1
var capture_names := {}
var presses := 0
var native_checks := 0
var had_target := false
var warning_seen := false
var resolve_seen := false
var prepared_frame := -1
var result_frame := -1
var input_stage := 0
var input_frame := -1
var input_role := ""
var input_plans: Dictionary = {}
var drag_actor: BattleUnit
var drag_origin := Vector2.ZERO
var drag_alt := Vector2.ZERO
var drag_origin_view := Vector2.ZERO
var drag_alt_view := Vector2.ZERO
var pointer_button_id := -1
var pointer_frame := -1

func _require(ok: bool, reason: String) -> bool:
	native_checks += 1
	if not ok:
		_fail("native input/preview: "+reason)
	return ok

func _capture(name: String, fields: Dictionary = {}) -> bool:
	if capture_names.has(name):
		return true
	capture_names[name] = true
	if DisplayServer.get_name() != "headless":
		if not _require(not capture_dir.is_empty(),"missing native capture directory"):
			return false
		var img := root.get_texture().get_image()
		if not _require(img!=null and img.get_width()==1280 and img.get_height()==720 and img.save_png(capture_dir+"/"+name+".png")==OK,"missing 1280x720 "+name):
			return false
	print("BATTERY_NATIVE "+JSON.stringify({"kind":"capture","name":name,"renderer":DisplayServer.get_name(),"fields":fields}))
	return true

func _viewport_click(button: Control) -> bool:
	var point := button.get_global_transform_with_canvas() * (button.size*0.5)
	var motion := InputEventMouseMotion.new()
	motion.position=point
	root.push_input(motion,true)
	var event := InputEventMouseButton.new()
	event.position=point
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=true
	root.push_input(event,true)
	event=event.duplicate()
	event.pressed=false
	root.push_input(event,true)
	return true

func _count_press() -> void:
	presses+=1

func _actual_button(button: Button) -> bool:
	var before:=presses
	button.pressed.connect(_count_press,CONNECT_ONE_SHOT)
	_viewport_click(button)
	if not _require(presses==before+1,"actual button signal "+str(button.name)):
		if is_instance_valid(button) and button.pressed.is_connected(_count_press):
			button.pressed.disconnect(_count_press)
		return false
	return true

func _prepare(b: Node) -> bool:
	if not super._prepare(b):
		return false
	had_target=true
	mounted=b.get_instance_id()
	prepared_frame=total_frames
	var c: Node=b.combat_plan_controller
	c.ui.show_overview()
	input_role=c.ui.hero_roles[0]
	input_stage=0
	input_frame=total_frames
	input_plans={}
	for r in c.plans:
		input_plans[r]=c.plans[r].copy_orders()
	return true

func _prepare_input(b: Node) -> bool:
	var c: Node=b.combat_plan_controller
	# The UI gets actual rendered/process frames between pointer actions;
	# a SpinBox may publish its text after changing editor values.
	if total_frames-input_frame<3:
		return false
	if input_stage==0:
		if not _actual_button(c.ui.tiles[input_role][0]) or not _require(c.ui.detail.visible and c.ui.current_role()==input_role and c.ui.slot==0,"order detail not open"):
			return false
		input_stage=1
		input_frame=total_frames
		return false
	if input_stage==1:
		if not _actual_button(c.ui.back_button) or not _require(c.ui.overview.visible,"order overview not open"):
			return false
		for r in c.plans:
			if not _require(c.plans[r].copy_orders()==input_plans[r],"order navigation changed plan "+r+" expected "+JSON.stringify(input_plans[r])+" actual "+JSON.stringify(c.plans[r].copy_orders())):
				return false
		input_stage=2
		input_frame=total_frames
		return false
	if input_stage>=3:
		return _drag_step()
	var role_id:=input_role
	for r in c.ui.hero_roles:
		for i in c.plans[r].orders.size():
			var label: Label=c.ui.tile_headings[r][i]
			var ending: Label=c.ui.tile_endings[r][i]
			var box: Rect2=c.ui.preparation.get_global_rect()
			if not _require(c.ui.tiles[r][i].is_visible_in_tree() and not label.text.is_empty() and not ending.text.is_empty() and box.has_point(label.get_global_rect().get_center()),"plan tile not readable/on panel"):
				return false
			for l: Label in [label,ending]:
				var font:=l.get_theme_font("font")
				if not _require(font.get_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,l.get_theme_font_size("font_size")).x<=l.size.x+1.0,"plan text overflow "+l.text):
					return false
	# Drag the guard/first human one legal step and back through native picking.
	# This exercises real preparation input without altering the paired start.
	var a: BattleUnit
	for actor: BattleUnit in b.units:
		if actor.team==0 and actor.visual_role==role_id:
			a=actor
			break
	var origin:=a.position
	var alt:=Vector2.INF
	for delta: Vector2 in [Vector2(-12,0),Vector2(12,0),Vector2(0,-12),Vector2(0,12)]:
		var point:=a._clamp_to_placement_regions(origin+delta)
		var legal:=not point.is_equal_approx(origin)
		for other: BattleUnit in b.units:
			if other!=a and other.team==0 and other.alive and point.distance_to(other.position)<a.body_radius+other.body_radius+10.0:
				legal=false
		if legal:
			alt=point
			break
	if not _require(alt.is_finite(),"no drag roundtrip available"):
		return false
	drag_actor=a
	drag_origin=origin
	drag_alt=alt
	drag_origin_view=a.get_global_transform_with_canvas()*Vector2.ZERO
	drag_alt_view=a.get_parent().get_global_transform_with_canvas()*alt
	# Headless proves viewport button routing only; native proof MUST also
	# exercise the actual window pointer, which headless cannot warp.
	if DisplayServer.get_name()=="headless":
		return _complete_input(false)
	root.warp_mouse(drag_origin_view)
	input_stage=3
	input_frame=total_frames
	return false

func _complete_input(drag_performed: bool) -> bool:
	if not _require(drag_actor.position.is_equal_approx(drag_origin) and not drag_actor._overlaps_friendly_unit(),"drag roundtrip changed candidate"):
		return false
	print("BATTERY_NATIVE "+JSON.stringify({"kind":"preparation_input","role":input_role,"checks":native_checks,"presses":presses,"origin":[drag_origin.x,drag_origin.y],"alt":[drag_alt.x,drag_alt.y],"drag":drag_performed}))
	return true

func _mouse_button(point: Vector2, pressed: bool) -> void:
	var event:=InputEventMouseButton.new()
	event.position=point
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=pressed
	root.push_input(event,true)

func _drag_step() -> bool:
	# Warp the actual window pointer, wait process/render ticks, then send
	# the viewport event. Unit._input reads the real viewport mouse position.
	var from_point:=drag_origin_view if input_stage==3 else drag_alt_view
	var to:=drag_alt_view if input_stage==3 else drag_origin_view
	if input_stage in [3,5]:
		if not _require(root.get_mouse_position().distance_to(from_point)<=1.0,"native pointer did not reach unit"):
			return false
		_mouse_button(from_point,true)
		if not _require(drag_actor.dragging,"hero was not picked"):
			return false
		root.warp_mouse(to)
		input_stage+=1
		input_frame=total_frames
		return false
	var dest_view:=drag_alt_view if input_stage==4 else drag_origin_view
	var dest:=drag_alt if input_stage==4 else drag_origin
	if not _require(root.get_mouse_position().distance_to(dest_view)<=1.0,"native pointer did not reach destination"):
		return false
	var motion:=InputEventMouseMotion.new()
	motion.position=dest_view
	motion.button_mask=MOUSE_BUTTON_MASK_LEFT
	root.push_input(motion,true)
	_mouse_button(dest_view,false)
	if not _require(not drag_actor.dragging and drag_actor.position.is_equal_approx(dest),"native drag did not reach legal point"):
		return false
	if input_stage==6:
		return _complete_input(true)
	input_stage=5
	input_frame=total_frames
	return false

func _control_scene_action(scene: Node, path: String) -> bool:
	if path=="battle" and scene.get_instance_id()==mounted:
		if not scene.combat_started and input_stage<7:
			if _prepare_input(scene):
				input_stage=7
				prepared_frame=total_frames
			return true
		if not scene.combat_started and total_frames<=prepared_frame+2:
			return true
		if not scene.combat_started and not capture_names.has("01_preparation"):
			_capture("01_preparation",{"formation":scene.enemy_formation_variant,"actors":_actors(scene)})
			return true
		var h: Node2D=scene.diversity_hazard
		if scene.combat_live and not scene.battle_finished:
			if h.phase==h.WARN and h.remaining<h.WARNING_SECONDS-0.08 and not warning_seen:
				warning_seen=true
				if not _require(h.cue_visible() and h.muzzle().y==h.exit_point().y,"warning geometry"):
					return true
				_capture("02_warning",{"lock":[h.locked_point.x,h.locked_point.y],"phase":h.phase,"actors":_actors(scene)})
			if h.phase==h.RECOVER and h.remaining<h.IMPACT_SECONDS-0.018 and not resolve_seen:
				resolve_seen=true
				if not _require(h.cue_visible() and h.visual_discharges==h.resolves,"discharge not authoritative"):
					return true
				_capture("03_discharge",{"lock":[h.locked_point.x,h.locked_point.y],"phase":h.phase,"contacts":h.hits})
		if scene.battle_finished and not capture_names.has("04_result"):
			if result_frame<0:
				result_frame=total_frames
			if total_frames<=result_frame+2:
				return true
			_capture("04_result",{"won":state.last_battle_won})
	if had_target and path=="reward" and state.active_card_id==target_card and resume_verified and not capture_names.has("05_reward"):
		_capture("05_reward",{"slot":state.cards_resolved,"card":state.active_card_id})
		return true
	if had_target and path=="table" and state.cards_resolved==target_slot and not capture_names.has("06_table_after"):
		_capture("06_table_after",{"slot":state.cards_resolved})
	var handled:=super._control_scene_action(scene,path)
	# The inherited observer may prepare or complete Continue in this frame.
	# Do not let the next control action run before we capture the real UI.
	if path=="battle" and scene.get_instance_id()==mounted and not scene.combat_started and not capture_names.has("01_preparation"):
		return true
	if had_target and path=="reward" and state.active_card_id==target_card and resume_verified and not capture_names.has("05_reward"):
		return true
	return handled

static func pointer_owner_available(pending: Button, candidate: Button) -> bool:
	return is_instance_valid(pending) and pending!=candidate and pending.is_visible_in_tree() and not pending.disabled

func _pointer_owner_blocks(button: Button) -> bool:
	if pointer_button_id<0 or pointer_button_id==button.get_instance_id():
		return false
	var pending := instance_from_id(pointer_button_id) as Button
	if pointer_owner_available(pending,button):
		return true
	pointer_button_id=-1
	return false

func _click(button: Variant, kind: String, data: Dictionary = {}) -> bool:
	var use_input: bool=kind=="table_resume_click" or kind=="resume_click" or (had_target and state.active_card_id==target_card and state.cards_resolved+1==target_slot and kind in ["battle_start","battle_continue","reward","reward_receipt","result"])
	if not use_input:
		return super._click(button,kind,data)
	if not is_instance_valid(button) or not button is Button or not button.is_visible_in_tree() or button.disabled or total_frames-action_frame<20:
		return false
	# BattleUnit._input picks using the real window pointer before GUI
	# dispatch. A synthetic event at the start button alone leaves that
	# pointer on the hero after the successful drag roundtrip.
	if DisplayServer.get_name()!="headless":
		var point: Vector2=button.get_global_transform_with_canvas()*(button.size*0.5)
		# The parent reward loop tries each eligible choice in one frame.
		# Once a button owns the pointer, another choice must not restart
		# the three-frame wait. Only discard an unavailable/dead owner.
		if _pointer_owner_blocks(button):
			return false
		if pointer_button_id!=button.get_instance_id():
			pointer_button_id=button.get_instance_id()
			pointer_frame=total_frames
			root.warp_mouse(point)
			return false
		if total_frames-pointer_frame<3:
			return false
		if root.get_mouse_position().distance_to(point)>1.0:
			if total_frames-pointer_frame>20:
				_fail("native button pointer did not reach "+str(button.name))
			return false
		print("BATTERY_NATIVE_POINTER "+JSON.stringify({"action":kind,"point":[point.x,point.y],"actual":[root.get_mouse_position().x,root.get_mouse_position().y]}))
		pointer_button_id=-1
	action_frame=total_frames
	var d:=data.duplicate()
	d["button"]=button.name
	d["text"]=button.text
	_log(kind,d)
	if not _actual_button(button):
		return false
	print("BATTERY_NATIVE "+JSON.stringify({"kind":"button","action":kind,"presses":presses}))
	return true

func _finish(status: String) -> void:
	if not _require(had_target and warning_seen and resolve_seen and capture_names.size()==6,"missing actual target/visual stages"):
		return
	print("BATTERY_NATIVE "+JSON.stringify({"kind":"summary","checks":native_checks,"presses":presses,"captures":capture_names.keys(),"renderer":DisplayServer.get_name()}))
	await super._finish(status)
