extends "res://scripts/qa/table_3d_hall.gd"
## The real Table owns every card, modal, button, sound and state change.
## Only the scenery is supplied here. No input or secondary offer loop.
func _build_cards() -> void:
	pass

func _build_overlay() -> void:
	pass

func _unhandled_input(_event: InputEvent) -> void:
	pass

func _pick_card(_screen: Vector2) -> int:
	return -1

# Supersample the 3D layer only. UI and card hit targets stay in canvas pixels.
var menu_view := false
var player_view := false
var previous_scale := 1.0
const MemoryGlass := preload("res://scripts/qa/table_3d_memory.gd")
var memory_glass: MemoryGlass
const Room := preload("res://scripts/qa/table_3d_scriptorium.gd")
const Vigil := preload("res://scripts/qa/table_3d_vigil.gd")
var hall: Room
var watch: Vigil
var roadside := false
var night_clock := 0.0
var preview_phase := -1
var _window_key := OmniLight3D.new()
var _cuff_rims: Array[OmniLight3D] = []
const ALARM_ENERGY := [0.0,0.0,0.37,1.24,2.64]
var _alarm: OmniLight3D
const SEAT := 0.86
const Metalwork := preload("res://scripts/table/fate_table_metalwork.gd")
const Joinery := preload("res://scripts/qa/table_3d_joinery.gd")
var fittings_3d := Joinery.new()
var _deck_value: Label
var _discard_value: Label
var _hide_material: ShaderMaterial

func _init(on_road := false) -> void:
	roadside = on_road
	if roadside:
		morning_sun = Vector3(0.79,0.36,-0.68).normalized()
	else:
		hall = Room.new()
		watch = Vigil.new()
		_alarm = OmniLight3D.new()

func _exit_tree() -> void:
	get_viewport().scaling_3d_scale = previous_scale

func _ready() -> void:
	previous_scale = get_viewport().scaling_3d_scale
	if not player_view and DisplayServer.get_name() != "headless":
		get_viewport().scaling_3d_scale = maxf(previous_scale,1.5)
	preview_art = "both"
	preview_body = true
	preview_head = true
	preview_fabric = true
	var memory := get_parent().get_node_or_null("MemoryTable/MemoryWindow") as Button
	if memory != null:
		memory_glass = MemoryGlass.new()
	super._ready()
	if memory_glass != null:
		memory_glass.mount(get_parent(),hall.hits)
		add_child(memory_glass)
	if memory_glass != null or roadside:
		# Set the seated eye line before the first input event.
		camera.position.y -= SEAT
		camera.look_at(Vector3(0,2.31-SEAT,-0.55))
	if memory_glass != null:
		memory_glass.follow(camera,0.0)
	_update_castle()
	set_process_unhandled_input(false)
	if body_study != null:
		_seat_keeper()
		_bind_seat_cloth()
		wizard.scale.x *= 1.065
		# Keep the left hand farther back, as in D416. Preserve the contact plane.
		for i: int in range(2):
			var rig := body_study.rig
			var elbow: int = body_study.elbows[i]
			var wrist: int = body_study.wrists[i]
			rig.set_bone_pose_position(elbow,rig.get_bone_rest(elbow).origin+Vector3(0,-0.074,-0.10 if i == 0 else 0.025))
			rig.set_bone_pose_position(wrist,rig.get_bone_rest(wrist).origin+Vector3(0,-0.169,-0.14 if i == 0 else 0.035))
		body_study.rig.force_update_all_bone_transforms()
		_update_contact()
		body_study.rig.set_bone_pose_scale(body_study.head, Vector3(0.96,1.035,1.11))
	if roadside:
		# Open sky to the left, warm reflection from the wheat on the right.
		_add_bay_light(Vector3(-1.58,3.88,-1.18),Color("d6e3f6"),0.70,3.5)
		_add_bay_light(Vector3(1.28,3.25,-1.04),Color("ffdfb6"),1.02,3.3)
		_window_key.light_color = Color("ffce89")
		_window_key.light_energy = 2.65
	else:
		_add_bay_light(Vector3(-1.42,3.32,-1.19),Color("ffdbad"),1.00,3.5)
	_window_key.position = Vector3(1.75,3.85,-3.54)
	_window_key.omni_range = 3.1
	add_child(_window_key)
	if not roadside:
		_add_bay_light(Vector3(0.54,3.93,-1.09),Color("9ac6f4"),0.43,2.60)
	if body_study != null:
		_hand_lighting()
	add_child(reflection)
	reflection.light_color = Color("ffaf5c")
	reflection.omni_range = 3.4
	reflection.light_energy = 0.0
	if menu_view or roadside:
		return
	var table := get_parent()
	var index := 0
	for button: Button in table.offer_buttons:
		button.mouse_entered.connect(_look.bind(index))
		button.focus_entered.connect(_look.bind(index))
		button.mouse_exited.connect(_look.bind(-1))
		button.focus_exited.connect(_look.bind(-1))
		button.pressed.connect(_react.bind(button,index))
		index += 1

var dealer_keys: Array[OmniLight3D] = []

func _hand_lighting() -> void:
	const HAND_LAYER := 1 << 13
	for part in body_study.rig.get_children():
		if part is MeshInstance3D and (String(part.name).begins_with("Hand") or String(part.name).begins_with("Signets")):
			part.layers |= HAND_LAYER
	for side: float in [-1.0,1.0]:
		var bounce := OmniLight3D.new()
		bounce.light_cull_mask = HAND_LAYER
		bounce.light_color = Color("ffd5a7") if side < 0.0 else Color("b7d1fc")
		bounce.position = Vector3(side*3.74,2.14,-1.41)
		bounce.omni_range = 2.36
		bounce.light_energy = 1.72
		add_child(bounce)
		if roadside:
			bounce.light_color = Color("e3e6eb") if side < 0.0 else Color("ffe0b4")
			bounce.light_energy = 1.45
		dealer_keys.append(bounce)
		# Soft rim along the sleeve behind each wrist, outside card layers.
		var graze := OmniLight3D.new()
		graze.light_cull_mask = HAND_LAYER | (1 << 12)
		graze.position = Vector3(3.13*side,2.77,-2.14)
		graze.light_color = Color("ffaf61") if side < 0.0 else Color("94beed")
		graze.light_energy = 1.18
		if roadside:
			graze.light_color = Color("cad8eb") if side < 0.0 else Color("ffce89")
		graze.omni_range = 2.45
		add_child(graze)
		_cuff_rims.append(graze)

func _look(index: int) -> void:
	if selected == -1:
		inspected = index

func _react(button: Button, index: int) -> void:
	# Table's signal was connected first. A rejected or unsaved choice
	# must not trigger a dismissal.
	if RunState.active_card_id == button.get_meta("card_id","") and get_parent().selection_locked:
		selected = index
		gesture_age = 0.0


func _build_room() -> void:
	bronze = _surface(Color("8d5634"),0.64,0.49,1)
	if roadside:
		# Only the negative canvas layer belongs behind the dealer.
		var env := get_world_3d().environment
		env.background_mode = Environment.BG_CANVAS
		env.background_canvas_max_layer = -1
		env.ambient_light_color = Color("f4e8db")
		env.ambient_light_energy = 0.34
		return
	watch.build()
	hall.build(watch.chimneys)
	add_child(hall)
	add_child(watch)
	var banner := _standard_texture()
	if banner != null:
		hall.finish.set_shader_parameter("standard_map",banner)
		watch.finish.set_shader_parameter("standard_map",banner)
	_alarm.position = Vector3(0,3.56,-3.72)
	_alarm.light_color = Color("ff5423")
	_alarm.omni_range = 6.2
	_alarm.light_energy = 0.0
	add_child(_alarm)
	print("TABLE_3D_HALL_PASS")

var _chair_finish: ShaderMaterial
var _seat: MeshInstance3D
var _seat_creak := preload("res://scripts/qa/keeper_creak.gd").new()
var _seat_rest := Vector3.ZERO
var _seat_speed := Vector3.ZERO
var _seat_ready := false
var _seat_cloth: Array[ShaderMaterial] = []

const CHAIR_SETBACK := 0.64

# The waist sits against the pad while the shoulders lean over the deal.
# Blend out below the clasps. All garment layers use the same displacement
# after their bones have been bound, without moving either hand target.
static func _seated_fold(p: Vector3) -> Vector3:
	var lap := 1.0-smoothstep(0.12,1.11,p.y)
	p.z -= lap*(CHAIR_SETBACK+0.40*(p.z+0.79))
	return p


func _seat_keeper() -> void:
	# The Keeper's double chain hangs from the clasps under gravity.
	# Only the other cuts use long cloth trim that extends below the rim.
	var layers := ["Mantle","Mantlet","Cowl","ShoulderWrap"]
	if body_study.mantle_cut != "B":
		layers.append("KeeperRegalia")
	for key: String in layers:
		var part := body_study.rig.get_node_or_null(key) as MeshInstance3D
		if part != null:
			part.mesh = Joinery.fit_surface(part.mesh,_seated_fold)


func _build_throne() -> void:
	var seat := _seat_mesh(roadside)
	_chair_finish = seat.finish
	_seat = seat
	seat.position.z = -CHAIR_SETBACK
	add_child(seat)

func _bind_seat_cloth() -> void:
	var cloth := body_study.rig.get_node_or_null("Mantle") as MeshInstance3D
	if cloth == null:
		return
	for i in cloth.mesh.get_surface_count():
		var layer := cloth.get_surface_override_material(i) as ShaderMaterial
		if layer != null:
			_seat_cloth.append(layer)

# Follow the last complete pose before pose() restores the ritual bones.
# The backrest has a sprung joint at its foot. Nothing feeds back into IK.
func _seat_step(dt: float) -> void:
	if body_study == null or _seat == null or dt<=0.0 or not is_visible_in_tree():
		return
	var rig := body_study.rig
	var spine := body_study.chest
	var shift := rig.get_bone_pose_position(spine)-rig.get_bone_rest(spine).origin
	var up := rig.get_bone_pose(spine).basis.y
	var forward := shift.z+0.62*up.z
	var side := clampf((shift.x+0.58*up.x)*4.65,-1.0,1.0)
	var pressure := 1.0-smoothstep(-0.28,0.156,forward)
	var target := Vector3(side,clampf(forward*2.7,-1.0,0.78),pressure)
	if not _seat_ready or dt>0.25:
		_seat_rest = target
		_seat_speed = Vector3.ZERO
		_seat_ready = true
	else:
		var steps := maxi(1,ceili(dt*120.0-0.00001))
		var h := dt/steps
		for i in steps:
			_seat_speed += ((target-_seat_rest)*172.0-_seat_speed*20.0)*h
			_seat_rest += _seat_speed*h
	var depth := clampf(_seat_rest.z,0.0,1.0)
	var point := Vector4(0.38*_seat_rest.x,2.23+shift.y,depth,1.0)
	_chair_finish.set_shader_parameter("back_load",point)
	_chair_finish.set_shader_parameter("hearth_wave",0.97+0.072*sin(clock*5.7)+0.043*cos(clock*3.43))
	var pivot := Vector3(0,0.05,-3.81)
	var tilt := Basis(Vector3.BACK,-0.009*_seat_rest.x)*Basis(Vector3.RIGHT,0.014*_seat_rest.y)
	_seat.transform = Transform3D(tilt,pivot-tilt*pivot+Vector3.FORWARD*CHAIR_SETBACK)
	# Plane in world space, near the highest point of the compressed pad.
	var normal := _seat.global_basis.z.normalized()
	var stop := _seat.to_global(Vector3(point.x,point.y,-3.668-depth*0.038))
	var support := Vector4(normal.x,normal.y,normal.z,normal.dot(stop))
	for layer in _seat_cloth:
		layer.set_shader_parameter("seat_plane",support)
	if not menu_view:
		var effort := maxf(absf(_seat_rest.y),absf(_seat_rest.x))
		_seat_creak.advance(_seat,effort,dt,roadside)


func _update_castle() -> void:
	if roadside:
		fittings_3d.light(0.0,1.0)
		return
	var phase := 0 if menu_view else Vigil.phase_for(RunState.cards_resolved,RunState.is_boss_due())
	if preview_phase >= 0:
		phase = preview_phase
	var hover := memory_glass.emphasis if memory_glass != null else Vector3.ZERO
	# One cloud transit drives sky, metal and the cold key. The late
	# fire keeps its own pulse. No additional lights or shadow maps.
	var transit := Vigil.cloud_transit(night_clock,phase)
	var found := memory_glass.glass_color() if memory_glass != null else Color.TRANSPARENT
	hall.light(night_clock,phase,hover,found,preview_phase>=0)
	hall.finish.set_shader_parameter("overcast",transit)
	watch.finish.set_shader_parameter("overcast",transit)
	# Restore directly from the existing run. Only a fresh journey receipt
	# triggers the mist, never opening the reader or loading a checkpoint.
	var resolved := 0 if menu_view else RunState.cards_resolved
	var district: float
	if preview_phase >= 0:
		district = float(Vigil.district_for(phase*3,phase==4))
	else:
		var returning := false
		if resolved in [4,9]:
			var receipt := get_node_or_null("../FateSpreadButton/JourneyThread")
			returning = receipt != null and receipt.returning and receipt.count==resolved
		district = watch.city_at(resolved,not menu_view and RunState.is_boss_due(),night_clock,returning)
	watch.finish.set_shader_parameter("district_id",district)
	hall.finish.set_shader_parameter("city_light",district)
	watch.advance(night_clock,phase,RunState.has_castle_fact(RunState.CASTLE_FACT_MARCH),
		RunState.has_castle_fact(RunState.CASTLE_FACT_SILENCED))
	if _hide_material != null:
		_hide_material.set_shader_parameter("red_sky",smoothstep(1.35,4.0,phase))
		_hide_material.set_shader_parameter("breath",0.94+0.062*sin(night_clock*5.83)+0.052*cos(night_clock*9.37))
	# The chapel side loses its blue rim first. Retain the warm reading
	# key on the eyes, and use the existing lights to avoid extra passes.
	var heat := smoothstep(1.35,4.0,phase)
	_chair_finish.set_shader_parameter("incident",Vector3(1.0+0.11*heat,1.0-0.07*heat,1.0-0.15*heat)*(1.0-0.1*transit))
	var pulse := 0.94+0.09*sin(night_clock*4.26)+0.04*cos(night_clock*7.11)
	if body_study != null:
		body_study.hearth = Vector3(pulse,1.0-0.17*heat-0.32*transit,heat)
		body_study.vigil = smoothstep(0.0,4.0,phase) if not menu_view else 0.0
	fittings_3d.light(heat,pulse)
	_alarm.light_energy = ALARM_ENERGY[phase]*pulse
	_window_key.light_color = Color("83b6ff").lerp(Color("ff7035"),heat)
	_window_key.light_energy = lerpf(2.82,3.68*pulse,heat)*(1.0-0.38*transit)
	for i: int in range(_cuff_rims.size()):
		var west := i == 0
		var cold := Color("ffb774") if west else Color("8ec3ff")
		_cuff_rims[i].light_color = cold.lerp(Color("ff6830"),heat)
		_cuff_rims[i].light_energy = lerpf(1.4,2.48*pulse,heat)*(1.0 if west else 1.0-0.32*transit)
		dealer_keys[i].light_color = (Color("ffd5a7") if west else Color("bddbff")).lerp(Color("ff9861"),heat*0.83)

var reflection := OmniLight3D.new()
var lean := 0.0
var wrist_speed := 0.0
var _old_wrist := Vector3.ZERO
var _wake := Vector4.ZERO

func table_wake(state: Vector4) -> void:
	_wake = state
	if body_study!=null and body_study.hands.stone!=null:
		body_study.hands.stone.set_shader_parameter("seal",Vector2(state.y,state.w))
	# Existing hand lights also carry the red pulse on the road.
	for i in _cuff_rims.size():
		var base := Color("cad8eb") if i==0 else Color("ffce89")
		if not roadside:
			base = _cuff_rims[i].light_color
		_cuff_rims[i].light_color = base.lerp(Color("ff3117"),0.77*state.y)
		if roadside:
			_cuff_rims[i].light_energy = 1.18+1.62*state.y
		else:
			_cuff_rims[i].light_energy += 1.62*state.y


var _line: Label
var _danger_index := -2
var _warning := false
var _intro := true
var _refusals := 0
const DealerProfile := preload("res://scripts/memory/memory_profile.gd")
# Presentation only. An interrupted game does not replay a trophy gesture.
static var _seen_run := ""
static var _seen_position := -1
static var _acknowledged_road := ""
var _outcome := ""
static var _seen_relics: Array[String] = []

func _greeting(table: Node) -> float:
	_outcome = ""
	var uid: String = DealerProfile.instance().run_uid
	var same_run := not uid.is_empty() and uid == _seen_run
	var gained := false
	var exceptional := false
	if same_run and RunState.cards_resolved==_seen_position+1:
		for relic: String in RunState.artifact_ids:
			if not _seen_relics.has(relic):
				gained = true
				# There is no rarity enum in ArtifactData. Special rewards
				# outside the common pool get the stronger reaction.
				var item := RunState.get_artifact(relic)
				if item != null and not item.general_pool:
					exceptional = true
	_seen_relics.assign(RunState.artifact_ids)
	_seen_position = RunState.cards_resolved
	_seen_run = uid
	# Only react to outcomes already revealed to the player.
	var cue := str(table.get_meta("dealer_memory",""))
	if cue=="companion_lost":
		return 1.0
	if gained:
		_outcome = "shock" if exceptional else "anxiety"
		return -0.94
	if cue in ["wizard_mark_decline","wager_decline"]:
		return -0.58
	# These events are from the line already displayed on returning to
	# the table. Do not inspect either prospective card's outcome.
	match cue:
		"companion_recruited", "debt_cleared", "solo_endurance":
			_outcome = "respect"
		"defiance_ready", "rescue_scar":
			_outcome = "disappointment"
		"wizard_mark_accept", "wager_accept", "last_deal_accept":
			_outcome = "satisfaction"
		"run_defeat", "last_deal_refuse":
			_outcome = "smirk"
	if not _outcome.is_empty():
		return 0.0
	if not same_run and RunState.cards_resolved==0:
		# Use the same completed record as the spoken line, including the road.
		var recent := RunState.previous_deals()
		if not recent.is_empty():
			var last := recent[0]
			var won: bool = last.road.get("won") == true if last.road.get("finished") == true else last.record.won
			_outcome = "respect" if won else "smirk"
			return -0.32 if won else 0.68
	if RunState.last_battle_won and not RunState.resolved_card_ids.is_empty():
		var previous := RunState.get_card(RunState.resolved_card_ids.back())
		if previous != null and previous.resolution_type == "combat":
			return -1.0
	return 0.0


func _perform(delta: float) -> void:
	if body_study == null or menu_view:
		return
	if roadside:
		# The first table after the warden is the earliest opportunity to
		# acknowledge a revealed victory. Never inspect upcoming road events.
		if _intro:
			_intro = false
			var uid: String = DealerProfile.instance().run_uid
			if RunState.boss_defeated and not uid.is_empty() and uid != _acknowledged_road:
				_acknowledged_road = uid
				body_study.react_to("respect")
				body_study._hand_cue = -1.0
		body_study.act(delta,inspected>=0 or selected>=0 or hovered>=0,false)
		return
	var table := get_parent()
	if _intro:
		_intro = false
		_line = table.get_node_or_null("WizardLine") as Label
		_refusals = RunState.wizard_wagers_declined
		var greeting := _greeting(table)
		body_study.respond(greeting)
		if not _outcome.is_empty():
			# Preserve the signed narrative response and its priority.
			body_study.react_to(_outcome)
			body_study._accent = greeting
		# A simultaneous reward may own the facial expression. Keep the
		# hands on the revealed combat result even in that case.
		if RunState.last_battle_won and not RunState.resolved_card_ids.is_empty():
			var resolved := RunState.get_card(RunState.resolved_card_ids.back())
			if resolved!=null and resolved.resolution_type=="combat" and _outcome!="smirk":
				body_study._hand_cue = -1.0
	if RunState.wizard_wagers_declined>_refusals:
		_refusals = RunState.wizard_wagers_declined
		body_study.respond(-0.58)
	if is_instance_valid(_line) and _line.is_visible_in_tree():
		body_study.say(_line.text)
	if _danger_index != inspected:
		_warning = false
		_danger_index = inspected
		if inspected>=0 and inspected<RunState.current_offer_ids.size():
			var offer := RunState.get_card(RunState.current_offer_ids[inspected])
			_warning = offer != null and offer.resolution_type == "combat"
	var reading := memory_glass.emphasis if memory_glass != null else Vector3.ZERO
	var busy := inspected>=0 or selected>=0 or hovered>=0
	body_study.act(delta,busy or reading.length_squared()>0.01,_warning and selected<0)
	if not busy and reading.length_squared()>0.0001:
		# Books lie to the left and the glass to the right. Follow visible
		# controls only, yielding to the normal pick gesture immediately.
		var shelf := maxf(reading.x,reading.y)
		var look := reading.z-shelf
		body_study.window_glance = lerpf(body_study.window_glance,signf(look)*0.91,absf(look))


func _process(delta: float) -> void:
	_seat_step(delta)
	_perform(delta)
	if body_study!=null and not menu_view:
		var circle = get_node_or_null("FateCircle")
		if circle!=null and circle.count>0 and not circle.waiting and selected<0:
			body_study.hands.deal(circle.age+delta,circle.count==12)
		else:
			body_study.hands.deal(5.0,false)
	super._process(delta)
	if body_study != null and not menu_view:
		var rig := body_study.rig
		var hand := rig.get_bone_global_pose(body_study.wrists[1]).origin
		if _old_wrist!=Vector3.ZERO:
			var speed := hand.distance_to(_old_wrist)/maxf(delta,0.001)
			wrist_speed = lerpf(wrist_speed,minf(speed*1.45,1.0),1.0-exp(-delta*7.0))
		_old_wrist = hand
	night_clock += delta
	_sync_counts()
	var focus := selected if selected >= 0 else inspected
	var target := 0.0 if focus < 0 else (-1.0 if focus == 0 else 1.0)
	lean = lerpf(lean,target,1.0-exp(-5.2*delta))
	# Reproject the shelf and chapel controls after the final camera pose.
	camera.position.x += lean*0.24
	camera.position.y -= SEAT
	camera.look_at(Vector3(0,2.31-SEAT,-0.55))
	if memory_glass != null:
		memory_glass.follow(camera,delta)
	_update_castle()
	reflection.position = Vector3(lean*1.57,2.05,0.52)
	reflection.light_energy = absf(lean)*0.66
	if roadside:
		return
	for i: int in range(dealer_keys.size()):
		var phase := clock*5.7 + i*2.82
		dealer_keys[i].light_energy = 1.72+0.105*sin(phase)+0.059*sin(phase*2.43)
		dealer_keys[i].position.y = 2.14+0.027*sin(phase*1.41)

func _book(pos: Vector3, _angle: float) -> void:
	# Live hands rest on the leather itself. Keep the orbit study's book supports separate.
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
uniform vec3 palm;
uniform vec3 cast_offset;
uniform vec3 thumb;
uniform vec3 tip0;
uniform vec3 tip1;
uniform vec3 tip2;
uniform vec3 tip3;
uniform float flame = 1.0;
uniform vec2 second_cast;
uniform vec4 roots01;
uniform vec4 roots23;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
float contact(vec3 tip){
	vec2 p=(world.xz-tip.xy)/(vec2(0.114,0.171)*(1.0+0.49*(1.0-tip.z)));
	float d=dot(p,p);
	float core=(1.0-smoothstep(0.018,0.38,d))*tip.z;
	float outer=(1.0-smoothstep(0.04,1.38,d))*tip.z;
	return 0.36*core+0.53*outer;
}
// Tapered penumbra between each animated knuckle and its pad.
float cast_digit(vec2 base,vec3 tip,vec2 shift){
	vec2 axis=tip.xy-base;
	float lift=cast_offset.z;
	vec2 rel=world.xz-base-shift*(0.46+lift*0.38);
	float u=clamp(dot(rel,axis)/max(dot(axis,axis),0.00001),0.0,1.0);
	float width=mix(0.119,0.069,u)+0.15*lift+0.042*(1.0-tip.z);
	float gap=length(rel-u*axis);
	return (1.0-smoothstep(width*0.27,width*1.48,gap))*mix(0.52,0.13,lift/0.61)*(0.64+0.36*tip.z);
}
void fragment(){
	vec2 v=(world.xz-palm.xy)/vec2(0.56,0.61);
	ALBEDO=vec3(0.009,0.004,0.004);
	float fingers=max(contact(thumb),max(max(contact(tip0),contact(tip1)),max(contact(tip2),contact(tip3))));
	float shadow=(1.0-smoothstep(0.04,1.0,dot(v,v)))*0.71*palm.z;
	// The elevated hand loses its contact shadow but still blocks
	// the light from the nearest lantern. Spread the penumbra with lift.
	vec2 displaced=(world.xz-palm.xy-cast_offset.xy)/(vec2(0.58,0.65)+cast_offset.z*0.18);
	float penumbra=(1.0-smoothstep(0.02,1.0,dot(displaced,displaced)))*(0.36-0.21*cast_offset.z);
	vec2 shift=cast_offset.xy;
	float digit_shade=max(max(cast_digit(roots01.xy,tip0,shift),cast_digit(roots01.zw,tip1,shift)),
		max(cast_digit(roots23.xy,tip2,shift),cast_digit(roots23.zw,tip3,shift)));
	float warm=max(max(cast_digit(roots01.xy,tip0,second_cast),cast_digit(roots01.zw,tip1,second_cast)),
		max(cast_digit(roots23.xy,tip2,second_cast),cast_digit(roots23.zw,tip3,second_cast)));
	warm=max(warm,cast_digit(palm.xy,thumb,second_cast));
	penumbra+=warm*(palm.x>0.0?0.58:0.16);
	penumbra=max(penumbra,digit_shade);
	float density=shadow+(1.0-shadow)*fingers*0.91;
	ALPHA=clamp(density+(1.0-density)*penumbra*flame,0.0,0.94);
}
"""
	var shadow := ShaderMaterial.new()
	shadow.shader = shader
	var plane := PlaneMesh.new()
	plane.size = Vector2(1.9,1.65)
	var patch := _mesh(self,plane,Vector3(pos.x,1.103,pos.z),shadow)
	patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	book_surfaces.append([shadow])

func _update_contact() -> void:
	if body_study == null:
		return
	var rig := body_study.rig
	var fire: float = 0.76+0.24*body_study.hearth.x
	if roadside:
		var wick = _hide_material.get_shader_parameter("wick_light") if _hide_material!=null else null
		fire = 0.83+0.21*clampf(wick if wick!=null else 1.0,0.0,2.0)
	for i: int in range(book_surfaces.size()):
		var wrist := rig.get_bone_global_pose(body_study.wrists[i])
		# Measure lift on the wrist centerline. A lateral offset must not turn
		# wrist roll into a false contact at the peak of the sweep.
		var center := rig.to_global(wrist*Vector3(0,-0.105,0.365))
		var palm_x := center.x + (-0.102 if i == 0 else 0.102)
		var amount := 1.0-smoothstep(1.17,1.39,center.y)
		for material: ShaderMaterial in book_surfaces[i]:
			material.set_shader_parameter("flame",fire)
			material.set_shader_parameter("palm",Vector3(palm_x,center.z,amount))
			var lift := clampf(center.y-1.10,0.0,0.61)
			var lamp_x := Room.EAST_LAMP_X if center.x>0.0 and not roadside else Room.WEST_LAMP_X
			var lantern := Vector2(signf(center.x)*lamp_x,-5.82)
			var offset := (Vector2(center.x,center.z)-lantern).normalized()*(0.094+0.61*lift)
			var secondary := Vector2(center.x-3.59,center.z+0.41).normalized()
			var throw_length := (0.086+0.67*lift)*(1.0+0.061*sin(9.7*night_clock))*(1.0-0.8*_wake.w)
			if roadside:
				# Sharper moving finger shadows at the three wicks, soft window
				# shadow from behind the other wrist. Keep the contact pads still.
				var flow: float = body_study.road_air.x
				offset += Vector2(-flow*0.065,0.08+0.07*lift)
				secondary = Vector2(center.x-3.59-flow*0.09,center.z+0.41).normalized()
				throw_length *= 1.95 if i==1 else 1.21
			material.set_shader_parameter("second_cast",secondary*throw_length)
			material.set_shader_parameter("cast_offset",Vector3(offset.x,offset.y,lift))
			var fingers = body_study.hands
			var bearing := Vector4.ZERO
			var thumb := rig.to_global(rig.get_bone_global_pose(fingers.thumbs[i])*fingers.thumb_pads[i])
			material.set_shader_parameter("thumb",Vector3(thumb.x,thumb.z,1.0-smoothstep(1.105,1.22,thumb.y)))
			var first := Vector3.ZERO
			for index: int in range(4):
				var digit := rig.get_bone_global_pose(body_study.digits[4*i+index])
				var knuckle := rig.to_global(digit.origin)
				if index%2 == 0:
					first = knuckle
				else:
					material.set_shader_parameter("roots01" if index==1 else "roots23",Vector4(first.x,first.z,knuckle.x,knuckle.z))
				var idx := 4*i+index
				var tip := rig.to_global(rig.get_bone_global_pose(fingers.tips[idx])*fingers.pads[idx])
				bearing[index] = 1.0-smoothstep(1.096,1.133,tip.y)
				var darkness := (1.0-smoothstep(1.105,1.22,tip.y))*(0.74+0.26*bearing[index])
				material.set_shader_parameter("tip"+str(index),Vector3(tip.x,tip.z,darkness))
			fingers.palms[i].set_shader_parameter("bearing",bearing)

func _build_props() -> void:
	# Bounced light from the two flanking lanterns.
	for side: float in [-1.0,1.0]:
		if not roadside or side < 0.0:
			_add_bay_light(Vector3(side*2.7,2.9,-2.35),Color("ff9955"),0.16 if roadside else 0.54,3.1)

	# Keep the two dealer contact materials in wrist order. The live scene
	# owns its piles directly so no discovery by coordinates is required.
	for side: float in [-1.0,1.0]:
		_book(Vector3(side*2.65,1.09,-1.15),0.0)
		var back := fittings_3d.pile(self,side)
		var leaf := Metalwork.make(Metalwork.STOCK)
		leaf.rotation.x = PI/2.0
		back.add_child(leaf)
	if roadside:
		return
	if menu_view:
		fittings_3d.display(18, 5)
		return
	_deck_value = get_parent().get_node("DeckCount") as Label
	_discard_value = get_parent().get_node("DiscardCount") as Label
	_sync_counts()

func _sync_counts() -> void:
	if menu_view or roadside:
		return
	set_piles(_deck_value.text.to_int(),_discard_value.text.to_int())

func set_piles(remaining: int, rejected: int) -> void:
	var previous := fittings_3d.shown
	fittings_3d.display(remaining,rejected)
	if previous!=fittings_3d.shown and _hide_material!=null:
		_hide_material.set_shader_parameter("pile_height",fittings_3d.heights)

func set_road_light(tint: Vector4, breeze: float) -> void:
	if _chair_finish != null:
		var daylight := Vector3(tint.x,tint.y,tint.z)*tint.w
		_chair_finish.set_shader_parameter("incident",Vector3.ONE.lerp(daylight,0.59))
	if _hide_material != null:
		_hide_material.set_shader_parameter("canopy_light",tint)
		_hide_material.set_shader_parameter("valance",breeze)


func bind_road_contacts(center: Vector2, size_factor: float, angle: float) -> void:
	if _hide_material != null:
		_hide_material.set_shader_parameter("books",Vector4(center.x,center.y,size_factor,angle))

func _build_table() -> void:
	# The live table has its own turned rim. Retain the approved painted disk,
	# physical contact height and legacy drape silhouette.
	if not _mount_art_tabletop():
		super._build_table()
		return
	var oak := fittings_3d.edge_material(false)
	var core := _cylinder(self,4.082,4.082,0.354,Vector3(0,0.899,0),oak,144)
	Joinery.fit_rear(core)
	fittings_3d.rim(self)
	var first := get_child_count()
	_drape()
	for i: int in range(first,get_child_count()):
		var cloth := get_child(i) as MeshInstance3D
		Joinery.fit_rear(cloth)
		cloth.scale *= Vector3(1.067,1.0,1.067)
	for x: float in [-2.725,2.725]:
		for z: float in [-1.744,1.744]:
			_cylinder(self,0.272,0.36,0.8,Vector3(x,0.4,z),oak,16)
	var top := get_node_or_null("ApprovedArtTabletop") as MeshInstance3D
	if top != null:
		Joinery.fit_rear(top)
		top.scale = Vector3(1.09,1.0,1.09)
		var mat := top.material_override as StandardMaterial3D
		var leather_finish := ShaderMaterial.new()
		leather_finish.shader = Shader.new()
		leather_finish.shader.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
""" + Joinery.WOOD + """
uniform sampler2D artwork : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D velvet : source_color, filter_linear_mipmap, repeat_disable;
// Enabled only while the table has a physical spread. Center, beat, impact.
uniform vec4 ritual;
uniform bool desk_book;
uniform float wick_light = 1.0;
uniform vec4 tray;
uniform float corner;
uniform vec2 turn;
uniform vec2 pile_height;
uniform vec4 books;
uniform float red_sky;
uniform vec4 canopy_light;
uniform float valance;
uniform float breath = 1.0;
varying vec3 position_ws;
void vertex(){position_ws=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
float hash21(vec2 v){
	vec3 q=fract(v.xyx*vec3(0.1031,0.1030,0.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float grain(vec2 v){
	vec2 q=floor(v);
	vec2 f=fract(v);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash21(q),hash21(q+vec2(1,0)),f.x),
		mix(hash21(q+vec2(0,1)),hash21(q+vec2(1)),f.x),f.y);
}
float groove(float d,float width,float aa){
	return 1.0-smoothstep(width-aa,width+aa,abs(d));
}
float page_gap(vec2 delta,vec2 turn_axis,vec2 size){
	vec2 nearest=abs(vec2(dot(delta,turn_axis),dot(delta,vec2(-turn_axis.y,turn_axis.x))))-size;
	return length(max(nearest,vec2(0.0)))+min(0.0,max(nearest.x,nearest.y))-0.039;
}
float tray_distance(vec2 p){
	// Mirror the two actual tray yaw angles in table space.
	vec2 d=vec2(abs(p.x),p.y)-tray.xy;
	vec2 local=vec2(dot(d,turn),dot(d,vec2(-turn.y,turn.x)));
	vec2 q=abs(local)-tray.zw+corner;
	return length(max(q,vec2(0.0)))+min(max(q.x,q.y),0.0)-corner;
}
void fragment(){
	vec2 p=position_ws.xz;
	// Follow the cut edge with the binding and inlay. Keep the painted
	// centre, contact shadows and the playing field in world space.
	float radial=length(UV-vec2(0.5))*8.175;
	float radius=radial*1.078;
	float aa=max(0.004,fwidth(radius)*0.59);
	float pores=grain(p*vec2(69.0,108.0));
	float wear=grain(p*vec2(18.0,29.0));
	float stain=grain(p*3.6);
	float pixel_length=max(fwidth(p.x),fwidth(p.y));
	pores=mix(pores,0.5,smoothstep(0.008,0.025,pixel_length));
	float cloud=grain(p*1.53+vec2(0.56*wear,0.44*stain));
	float pebble=grain(p*vec2(42.0,49.0)+1.74*wear+0.64*stain);
	float split=1.0-smoothstep(0.019,0.093,abs(pebble-0.48));
	float tooth=1.0-smoothstep(0.006,0.021,pixel_length);
	// Broad dye variation and finer raised grain live at different scales.
	vec2 sweep=vec2(0.83*p.x+0.51*p.y,0.83*p.y-0.51*p.x);
	float fold=grain(sweep*vec2(3.7,15.0)+1.72*cloud+0.36*wear);
	float pores_edge=smoothstep(0.39,0.74,fold)*tooth;
	float patina=0.66+0.13*pores+0.18*wear+0.135*stain+0.24*cloud+0.093*fold;
	patina*=1.0-0.18*split*tooth;
	// Keep the D416 crescents, lettering and scuffs. End the painting
	// inside the binding to exclude the old deck holders at its edges.
	vec3 print_color=texture(artwork,vec2(0.5)+p/8.175).rgb;
	float lip=smoothstep(3.91,4.13,radius);
	// Keep the original red seal. Suppress the baked, low-resolution mottling
	// between its strokes. The leather finish is continuous in world space.
	float seal=smoothstep(0.17,0.48,print_color.r-0.65*print_color.g);
	vec3 leather=mix(vec3(0.096,0.032,0.024),vec3(0.199,0.078,0.043),0.61*cloud+0.39*stain);
	vec3 hide=mix(mix(leather,print_color*vec3(0.99,0.96,0.98),0.24+0.76*seal),vec3(0.147,0.055,0.030),lip);
	float cut=groove(radius-3.89,0.021,aa)+groove(radius-4.14,0.019,aa);
	hide*=1.0-0.68*cut;
	// Curved scuffs from pulling a card out of the tray. Keep the
	// central sigil untouched and filter the cuts over the pixel footprint.
	vec2 stroke=vec2(abs(p.x)-2.42,p.y+0.34*sign(p.x));
	float scuff_radius=length(stroke*vec2(0.72,1.0));
	float rub=smoothstep(0.75,1.16,abs(p.x))*(1.0-smoothstep(2.53,3.20,abs(p.x)));
	float scratch=groove(scuff_radius-1.16,0.012,aa)+0.52*groove(scuff_radius-1.21,0.007,aa);
	float rubbed_hide=rub*smoothstep(0.34,0.73,cloud+0.24*pores)*(1.0-seal);
	hide+=vec3(0.092,0.049,0.024)*rubbed_hide*(scratch+0.31*wear);
	float pressure=smoothstep(0.48,0.92,wear)*smoothstep(0.31,0.72,stain);
	hide=hide*patina+vec3(0.029,0.017,0.016)+vec3(0.088,0.056,0.033)*pressure;
	// A saddle stitch between two narrow foil rules. Fade under the
	// nearest tray corners so the stitch does not cut across the cards.
	float angle=atan(p.y,p.x+0.00001);
	float arc=angle*36.0;
	float step_mark=sin(arc*3.0);
	float stitch=groove(radius-4.296,0.017,aa);
	float puncture=1.0-smoothstep(0.09,0.36+aa*11.0,abs(step_mark));
	hide*=1.0-stitch*(0.29+0.59*puncture);
	float line=groove(radius-4.221,0.009,aa)+0.66*groove(radius-4.363,0.013,aa);
	float diamond=groove(abs(radius-4.294)+0.11*abs(sin(arc))-0.042,0.008,aa);
	float foil=clamp(line+0.61*diamond,0.0,1.0)*(0.46+0.38*wear+0.16*pores);
	// Compass graduations in a recessed border. Four large points
	// alternate with smaller cuts. Fade ticks before they alias.
	float tick=abs(sin(angle*96.0));
	float broad=pow(abs(cos(angle*12.0)),12.0);
	float notch=groove(radius-4.064,0.028+0.035*broad,aa);
	float minute=1.0-smoothstep(0.09,0.19+aa*14.0,tick);
	float rule=groove(radius-3.969,0.008,aa)+groove(radius-4.155,0.007,aa);
	float scale=clamp(minute*notch+rule*0.58,0.0,1.0);
	float wheel=groove(radius-4.059,0.109,aa);
	hide*=1.0-0.29*wheel;
	float leaf_loss=smoothstep(0.12,0.75,0.61*wear+0.39*pores);
	foil=clamp(foil+scale*(0.51+0.37*leaf_loss),0.0,1.0);
	vec3 inlay=mix(vec3(0.412,0.163,0.054),vec3(0.76,0.459,0.169),leaf_loss);
	vec3 eye=normalize(CAMERA_POSITION_WORLD-position_ws);
	vec3 halfway=normalize(normalize(vec3(sign(p.x)*2.80,3.39,-2.57)-position_ws)+eye);
	float gleam=pow(max(0.0,halfway.y),41.0);
	vec2 light_delta=vec2(abs(p.x)-2.84,p.y+1.92)*vec2(1.35,0.78);
	float pool=exp(-dot(light_delta,light_delta));
	float shine=(0.066*gleam+0.23*pool+0.12*pool*pool)*(0.42+0.32*wear+0.26*pores);
	float seat=tray_distance(p);
	// Offset the occluder away from the nearest window. The empty well
	// only casts the thin base shadow. A tall stack has a softer edge.
	float lift=p.x<0.0?pile_height.x:pile_height.y;
	vec2 direction=vec2(-sign(p.x)*0.44,1.0);
	float cast_gap=tray_distance(p-direction*lift*0.84);
	float penumbra=0.022+0.63*lift;
	float cast_mask=1.0-smoothstep(-0.044,penumbra,cast_gap);
	float occlusion=0.32+0.46*smoothstep(-0.014,0.052,seat)+0.22*smoothstep(0.0,0.19,seat);
	occlusion*=1.0-(0.34+0.13*red_sky)*cast_mask;
	if(books.z>0.0){
		vec2 gap=vec2(abs(p.x),p.y)-books.xy;
		vec2 along=vec2(sin(books.w),cos(books.w));
		vec2 book=vec2(dot(gap,vec2(along.y,-along.x)),dot(gap,along));
		vec2 edge=abs(book)-vec2(0.385,0.505)*books.z;
		float dist=max(edge.x,edge.y);
		occlusion*=0.24+0.47*smoothstep(-0.025,0.06,dist)+0.29*smoothstep(0.0,0.19,dist);
	}
	// Broad pools from the lancets and a narrower broken reflection from
	// the candles on the return. Only the burnished ridges pick up the sky.
	vec2 streak=vec2(abs(p.x)-3.36+p.y*0.35,p.y+0.90);
	vec2 taper=vec2(abs(p.x)-3.25-p.y*0.04,p.y-0.23);
	float rake=exp(-streak.x*streak.x*3.57-streak.y*streak.y*0.42);
	float wax=exp(-taper.x*taper.x*4.79-taper.y*taper.y*0.35);
	vec3 sky=mix(vec3(0.074,0.105,0.162),vec3(0.31,0.056,0.019),red_sky);
	float sky_glint=0.41*exp(-0.97*pow(abs(abs(p.x)-2.34+0.23*(p.y+1.24)),2.0)-1.46*pow(abs(p.y+1.69),2.0));
	vec3 reflected=(sky*(1.34*rake+sky_glint)+vec3(0.155,0.067,0.023)*wax*breath)*(0.28+0.44*pores+0.41*wear+0.39*foil);
	float height=0.16*wear+0.063*pores+0.12*stain-0.08*line-0.057*seal;
	height+=0.112*(pebble-split)*tooth-0.078*scale-0.057*wheel;
	height-=0.13*scratch*rubbed_hide;
	height+=0.082*fold-0.103*stitch-0.071*puncture*stitch-0.085*cut;
	float nap=clamp((dFdx(height)*sign(p.x)-dFdy(height))*1.33,-0.16,0.19);
	hide*=1.0+nap+0.058*pores_edge;
	// A broken, burnished halo outside the stamped ring.
	float press=groove(radius-3.817,0.048,aa)*smoothstep(0.18,0.81,fold);
	hide+=vec3(0.068,0.032,0.013)*press;
	float grazing=clamp(0.63+0.32*cloud+0.18*stain,0.0,1.0);
	hide*=vec3(1.04,0.949,0.923)*grazing;
	hide+=vec3(0.092,0.039,0.013)*seal*patina;
	reflected*=0.64+0.27*pebble+0.22*pores_edge+0.27*rubbed_hide;
	reflected+=vec3(0.048,0.004,0.002)*seal*breath*(0.44+red_sky);
	float fresnel=pow(1.0-clamp(eye.y,0.0,1.0),2.0);
	reflected+=sky*fresnel*(0.07+0.22*pressure+0.24*pores_edge);
	NORMAL=normalize(NORMAL+vec3(-dFdx(height),dFdy(height),0.0)*0.49);
	ALBEDO=mix(hide*0.58,inlay*0.61,foil)*occlusion;
	EMISSION=(mix(hide*0.78,inlay*0.73,foil)+vec3(1.0,0.55,0.23)*shine*breath+reflected)*occlusion;
	float cloth_ridge=0.0;
	if(ritual.x>0.0){
		// Keep the compass below XIII while the same cards open out on the felt.
		// The rolled edge, palm contacts, pile and book occlusion stay in place.
		vec2 q=p-vec2(0.0,ritual.y*(1.0-smoothstep(1.1,3.65,length(p))));
		float r=length(q);
		float beat=ritual.z;
		float shock=ritual.w;
		vec2 st=q*mix(0.159,0.127,smoothstep(1.32,3.58,r));
		vec3 dye=texture(velvet,vec2(0.50,0.476)+st).rgb;
		float ink=smoothstep(0.043,0.42,dye.r-dye.g);
		float halo=1.0-smoothstep(0.36,1.56,r);
		float theta=atan(q.y,q.x+0.0001);
		float wave=groove(r-0.97-0.39*beat,0.017,aa);
		float cut_angle=abs(sin(theta*18.0+2.9*grain(q*9.0)+0.49*grain(q*51.0)));
		float split_light=1.0-smoothstep(0.024,0.145+aa*3.0,cut_angle);
		float fracture=split_light*smoothstep(0.34,0.62,r)*(1.0-smoothstep(0.66,1.02+0.27*stain+beat*0.22,r));
		float flare=halo*(0.024+0.89*beat+shock*0.52)+fracture*(0.051+beat*1.92);
		flare+=ink*(0.052+beat+wave*(0.14+beat))*(1.0-smoothstep(1.44,1.83,r));
		vec3 fire=vec3(0.94,0.042,0.004)*flare+vec3(0.57,0.21,0.036)*shock*fracture;
		// The pile is brushed along the table, with grazing window light on
		// raised fibres. Keep the outer braid fixed as the seal moves.
		float gathers=sin(angle*23.0+1.8*cloud+0.7*stain+radius*3.0);
		float pleat=0.5+0.34*gathers+0.16*cos(angle*46.0+fold*1.7+radius*4.1);
		float brushed=smoothstep(0.22,0.82,fold*0.72+cloud*0.43);
		float fade=smoothstep(1.25,2.36,radius);
		vec3 nap_color=dye*(0.94+0.30*wear+0.16*pores)+vec3(0.012,0.009,0.008);
		nap_color*=1.0+fade*(0.26*pleat+0.27*brushed+0.28*nap-0.28);
		nap_color+=vec3(0.022,0.018,0.026)*fade*brushed*(0.47+tooth*pores+fresnel);
		// Nap bends flat at the real wells and at the dealer's palms.
		// Coarse tufts survive the long view. Fine filaments fade below a pixel.
		vec2 palm_delta=(vec2(abs(p.x),p.y)-vec2(2.25,-1.68))/vec2(0.64,0.73);
		float flattened=max(1.0-smoothstep(-0.055,0.12,seat),
			1.0-smoothstep(0.17,1.04,dot(palm_delta,palm_delta)));
		float bias=fold*0.47+0.26*stain+0.16*wear+0.11*pebble;
		vec2 brush=normalize(vec2(0.24+0.63*cloud-0.77*flattened,0.96-0.31*stain));
		float sheen=0.5+0.5*dot(brush,eye.xz);
		float tufts=grain(vec2(p.x*24.0+p.y*6.0,p.y*43.0+2.6*cloud));
		float fibre=grain(vec2(119.0*p.x-31.0*p.y,45.0*p.y)+3.4*bias);
		float fuzz=mix(tufts,fibre,0.78*tooth);
		float gloss=(0.37+0.88*sheen*sheen)*(0.42+0.72*bias+0.22*fuzz);
		nap_color*=0.87+0.16*gloss+0.22*(fuzz-0.5)*(1.0-flattened);
		nap_color+=vec3(0.030,0.018,0.038)*gloss*fade*(0.44+0.92*fresnel)*(1.0-0.73*flattened);
		nap_color=mix(nap_color,nap_color*vec3(0.69,0.63,0.73),flattened);
		// Moonlight from the left lancet stops at the edge of the road canopy.
		float shaft=exp(-pow(abs(p.x+2.83+0.22*p.y),2.0)*3.51);
		float moon=shaft*(1.0-smoothstep(-1.3,1.62,p.y))*(desk_book?1.0:0.18);
		nap_color+=vec3(0.046,0.083,0.148)*moon*gloss*(0.64+0.58*fuzz)*(1.0-0.53*red_sky);
		// Old goblet ring, irregular scorch marks and a scattering of dried wax.
		vec2 cup=p-vec2(-2.902,0.53);
		float ring_dist=length(cup)-0.228+0.008*tufts;
		float stain_arc=groove(ring_dist,0.015,aa)*smoothstep(0.14,0.72,wear+cup.x*0.97);
		nap_color*=1.0-0.57*stain_arc-0.16*(1.0-smoothstep(-0.05,0.0,ring_dist));
		nap_color+=vec3(0.122,0.057,0.021)*groove(ring_dist-0.019,0.006,aa)*stain_arc;
		if(p.x>2.37){
			float ash=min(length(p-vec2(2.93,-0.74)),length(p-vec2(3.07,-0.81))+0.024)+0.024*fuzz;
			nap_color*=0.21+0.79*smoothstep(0.023,0.094,ash);
			nap_color+=vec3(0.093,0.036,0.013)*groove(ash-0.064,0.012,aa)*tufts;
			vec2 spill=p-vec2(3.12,-0.114);
			float wax_dist=min(length(spill)-0.045,length(spill+vec2(0.049,-0.023))-0.028);
			wax_dist=min(wax_dist,length(spill+vec2(0.144,0.029))-0.024);
			wax_dist=min(wax_dist,length(spill+vec2(0.094,-0.074))-0.012);
			float drop=(1.0-smoothstep(-aa,aa,wax_dist))*omens.z;
			float lip=groove(wax_dist+0.014,0.007,aa);
			nap_color*=1.0-0.47*omens.z*(1.0-smoothstep(0.0,0.027,wax_dist));
			nap_color=mix(nap_color,vec3(0.31,0.031,0.013)*(0.56+0.37*fuzz+0.43*lip*wick_light),drop);
		}
		float selvedge=smoothstep(3.14,3.43,radius)*(1.0-smoothstep(3.8,3.92,radius));
		float thread_glint=0.3+0.55*wear+0.21*pores;
		nap_color=mix(nap_color,vec3(0.215,0.023,0.034)*thread_glint*(0.52+pleat+0.41*brushed),selvedge*0.73);
		// Alternate the over/under crossing and shade the two twisted cords
		// with an occlusion trough, raised shoulder and narrow glancing crest.
		float twist=angle*72.0;
		float rise=0.062*cos(twist);
		float row=radius-3.567;
		float first=row-rise;
		float other=row+rise;
		float thread=smoothstep(-0.21,0.21,sin(twist));
		float d0=mix(other,first,thread);
		float d1=mix(first,other,thread);
		float top=1.0-smoothstep(0.012,0.019+aa,d0>0.0?d0:-d0);
		float bottom=1.0-smoothstep(0.011,0.018+aa,abs(d1));
		float relief=clamp(1.0-abs(d0)*51.0,0.0,1.0);
		float strand=0.5+0.5*cos(720.0*angle+52.0*row+2.1*pores);
		float welt=groove(radius-3.732,0.014,aa)+groove(radius-3.417,0.009,aa);
		float gap=min(abs(first),abs(other));
		float trench=1.0-smoothstep(0.008,0.049+aa,gap);
		nap_color*=1.0-0.49*trench;
		float crossing=0.36+0.64*smoothstep(0.005,0.043,abs(d0));
		float braid=top*(0.51+0.72*relief)+(1.0-top)*bottom*crossing*0.86;
		float gold=clamp(welt+braid,0.0,1.36)*(0.56+0.44*leaf_loss)*thread_glint;
		gold*=0.78+0.35*mix(0.5,strand,tooth)+0.24*sheen;
		nap_color+=vec3(0.67,0.358,0.122)*gold*(0.68+0.32*pleat);
		nap_color+=vec3(0.55,0.41,0.21)*gold*gleam;
		nap_color+=vec3(0.54,0.019,0.004)*omens.y*(0.41+0.91*braid)*fade*selvedge;
		cloth_ridge=0.38*braid+0.17*welt+0.17*(fuzz-0.5)*(1.0-flattened)*fade;
		// Tight contact under the bronze foot and two sheets. The actual
		// campaign folios have their own occlusion on the road.
		vec2 wick_d=p-vec2(3.59,-0.41);
		float metal_gap=length(wick_d)-0.35;
		occlusion*=0.31+0.69*smoothstep(-0.014,0.112,metal_gap);
		nap_color+=vec3(0.112,0.046,0.018)*wick_light*exp(-1.68*dot(wick_d,wick_d))*(0.55+0.45*wear);
		if(desk_book){
			float left=page_gap(p-vec2(-3.183,1.347),vec2(0.97134,0.23770),vec2(0.42,0.562));
			float right=page_gap(p-vec2(3.142,1.201),vec2(0.9820,-0.18886),vec2(0.429,0.474));
			occlusion*=0.29+0.49*smoothstep(-0.032,0.070,left)+0.22*smoothstep(0.012,0.26,left);
			occlusion*=0.34+0.66*smoothstep(-0.037,0.076,right);
		}
		float cloth=1.0-smoothstep(3.83,3.99,radius);
		ALBEDO=mix(ALBEDO,nap_color*occlusion*0.41,cloth);
		EMISSION=mix(EMISSION,(nap_color*(0.82-halo*0.27)+fire+reflected*0.38)*occlusion,cloth);
	}
	// The velvet ends at a bound welt. A broad walnut ring remains under
	// the brass rule and the original minute marks on both table layouts.
	float visible_wood=smoothstep(3.49,3.55,radial)*(1.0-smoothstep(3.843,3.866,radial));
	vec4 wood=vec4(0.0);
	float engraving=0.0;
	float inlaid=0.0;
	float cut_normal=0.0;
	if(radial>3.45){
		float azimuth=atan(p.y,p.x+0.00001);
		wood=oak(position_ws,azimuth,pixel_length);
		// Gothic tracery. A chisel shadow and an opposing bright slope
		// straddle each cut, with worn gold left only on the centre fleuron.
		float x=abs(fract(azimuth*5.09295818)-0.5)*2.0;
		float v=radial-3.688;
		float bow=sin(PI*x);
		float stem=0.087*bow*(0.62+0.38*x);
		float scroll=abs(abs(v)-stem);
		float spur=abs(abs(v)-0.052*max(0.0,sin(PI*(x-0.30)/0.7)));
		spur+=0.24*max(0.0,0.30-x);
		float thorn=abs(0.165*x+abs(v)-0.056);
		float trace=min(min(scroll,spur),thorn);
		float lines=min(abs(radial-3.564),abs(radial-3.806));
		float d=min(lines,trace);
		float tool=1.0-smoothstep(0.003,0.009+aa*0.59,d);
		float shoulder=1.0-smoothstep(0.003,0.014+aa*0.55,abs(d-0.014));
		float shade=1.0-smoothstep(0.075,0.125,abs(v));
		float burnish=0.38+0.48*wear+0.14*pores;
		engraving=clamp(0.83*tool+0.19*shade,0.0,1.0);
		cut_normal=0.18*shoulder-0.46*tool+0.24*wood.a;
		wood.rgb*=1.0-0.72*engraving;
		wood.rgb+=vec3(0.106,0.053,0.023)*shoulder*burnish;
		float stud=1.0-smoothstep(0.012,0.022+aa,x*0.306+abs(v));
		float gilt=groove(thorn,0.006,aa)+0.81*groove(lines,0.004,aa);
		inlaid=clamp(stud+gilt*burnish+0.76*scale,0.0,1.0);
		float seam=groove(radial-3.524,0.014,aa)+groove(radial-3.854,0.013,aa);
		wood.rgb*=1.0-0.65*seam;
		wood.rgb=scars(wood.rgb,position_ws,azimuth,pixel_length,wear);
		wood.rgb+=vec3(0.429,0.008,0.001)*tool*omens.x*(0.26+1.34*omens.y);
		vec3 panel=mix(wood.rgb*0.89,inlay*0.93,inlaid);
		vec3 varnish=panel*(0.81+0.19*stain+0.30*gleam);
		varnish+=reflected*(0.53+0.19*wear)+vec3(0.15,0.084,0.044)*gleam*burnish;
		ALBEDO=mix(ALBEDO,panel*0.63*occlusion,visible_wood);
		EMISSION=mix(EMISSION,varnish*occlusion,visible_wood);
	}
	vec2 slope=clamp(vec2(-dFdx(cut_normal),dFdy(cut_normal)),vec2(-0.28),vec2(0.28));
	NORMAL=normalize(NORMAL+vec3(slope,0.0)*visible_wood*0.65);
	float polish=mix(0.15,0.41+0.37*inlaid+0.26*wood.a,visible_wood);
	NORMAL=normalize(NORMAL+vec3(-dFdx(cloth_ridge),dFdy(cloth_ridge),0.0)*0.73);
	vec3 light_pool=amber_pool(position_ws,vec3(0,1,0),eye,polish);
	EMISSION*=1.0-0.58*omens.w*exp(-dot(p-vec2(3.59,-0.41),p-vec2(3.59,-0.41)));
	EMISSION+=light_pool*(0.63+0.55*polish)*(0.58+0.41*wear+0.31*pores)*(1.0-0.68*engraving)*occlusion;
	if(canopy_light.a>0.0){
		// Project scallops across the leather in world space so camera
		// lean cannot drag the penumbra along with the eye.
		float edge=p.x-0.52*p.y+0.136*sin(5.1*p.y+valance)+0.135*valance;
		float shade=smoothstep(1.72,2.19,edge);
		vec3 canopy=mix(vec3(0.88),vec3(1.075,1.028,0.956),shade)*canopy_light.rgb*canopy_light.a;
		ALBEDO*=canopy;
		EMISSION*=canopy;
		// Raking sunlight and candle return stop outside the card well.
		float mantle=abs(p.x)-0.32*p.y;
		float beam=exp(-5.3*pow(abs(mantle-3.07+0.21*valance),2.0));
		float bars=0.49+0.51*smoothstep(0.04,0.12,abs(mantle-3.05+0.23*valance));
		vec3 warm=vec3(0.27,0.078,0.014)*wick_light*exp(-1.3*dot(p-vec2(3.13,-0.55),p-vec2(3.13,-0.55)));
		EMISSION+=(warm+beam*bars*canopy_light.rgb*vec3(0.087,0.051,0.029))*(0.47+0.37*wear+0.55*foil)*occlusion;
	}
	ROUGHNESS=mix(0.83-0.13*wear-0.08*cloud-0.12*pressure-0.16*press,0.42,foil);
	ROUGHNESS=mix(ROUGHNESS,0.58-0.19*wood.a+0.18*engraving-0.20*inlaid,visible_wood);
	METALLIC=mix(foil*0.40,0.53*inlaid,visible_wood);
	SPECULAR=0.039+0.035*wear;
}
"""
		var patch := mat.albedo_texture.get_image()
		patch.generate_mipmaps()
		leather_finish.set_shader_parameter("artwork",ImageTexture.create_from_image(patch))
		var half_size := Joinery.TRAY*(0.5*Joinery.TRAY_SCALE)
		leather_finish.set_shader_parameter("corner",Joinery.TRAY_RADIUS*Joinery.TRAY_SCALE)
		leather_finish.set_shader_parameter("tray",Vector4(Joinery.PILE_X,Joinery.PILE_Z,half_size.x,half_size.y))
		leather_finish.set_shader_parameter("turn",Vector2.from_angle(Joinery.PILE_YAW))
		top.material_override=leather_finish
		_hide_material=leather_finish
		_hide_material.set_shader_parameter("pile_height",fittings_3d.heights)
