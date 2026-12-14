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

func _ready() -> void:
	preview_art = "both"
	preview_body = true
	preview_head = true
	preview_fabric = true
	super._ready()
	set_process_unhandled_input(false)
	if body_study != null:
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
	_add_bay_light(Vector3(-1.33,3.19,-0.94),Color("ffcd99"),0.69,3.5)
	_add_bay_light(Vector3(1.75,3.85,-3.54),Color("869edf"),1.85,3.1)
	_add_bay_light(Vector3(0.42,3.83,-0.92),Color("ffe0ba"),0.38,2.45)
	if body_study != null:
		_hand_lighting()
	add_child(reflection)
	reflection.light_color = Color("ffaf5c")
	reflection.omni_range = 3.4
	reflection.light_energy = 0.0
	var table := get_parent()
	var index := 0
	for button: Button in table.offer_buttons:
		button.mouse_entered.connect(_look.bind(index))
		button.focus_entered.connect(_look.bind(index))
		button.mouse_exited.connect(_look.bind(-1))
		button.focus_exited.connect(_look.bind(-1))
		button.pressed.connect(_react.bind(button,index))
		index += 1

func _hand_lighting() -> void:
	const HAND_LAYER := 1 << 13
	for part in body_study.rig.get_children():
		if part is MeshInstance3D and (String(part.name).begins_with("Hand") or String(part.name).begins_with("Signets")):
			part.layers |= HAND_LAYER
	for side: float in [-1.0,1.0]:
		var bounce := OmniLight3D.new()
		bounce.light_cull_mask = HAND_LAYER
		bounce.light_color = Color("ffc096")
		bounce.position = Vector3(side*3.67,1.96,-0.58)
		bounce.omni_range = 2.14
		bounce.light_energy = 1.44
		add_child(bounce)

func _look(index: int) -> void:
	if selected == -1:
		inspected = index

func _react(button: Button, index: int) -> void:
	# Table's signal was connected first. A rejected or unsaved choice
	# must not trigger a dismissal.
	if RunState.active_card_id == button.get_meta("card_id","") and get_parent().selection_locked:
		selected = index
		gesture_age = 0.0


# Only the fixed camera has the two navigation illustrations.
func _floor_candelabrum(p: Vector3) -> void:
	# A raised plinth behind the desk keeps the flames clear of its rim.
	var base := Vector3(signf(p.x)*6.52,0,-2.04)
	_cylinder(self,0.45,0.51,0.94,base+Vector3.UP*0.47,stone,8)
	_cylinder(self,0.49,0.49,0.08,base+Vector3.UP*0.90,bronze,8)
	super._floor_candelabrum(base+Vector3.UP*0.94)

const SEAT := 0.86

func _build_room() -> void:
	var first := get_child_count()
	_build_gallery()
	# Keep the lecterns registered to their fixed UI while lowering the eye line.
	for i: int in range(first,get_child_count()):
		var item := get_child(i) as Node3D
		if item != null:
			item.position.y -= SEAT

func _build_gallery() -> void:
	super._build_room()
	if bronze == null:
		return
	var oak := _surface(Color("512619"), 0.04, 0.62, 2)
	var recess := _mat(Color("1d1010"))
	for side: float in [-1.0, 1.0]:
		var stand := Node3D.new()
		stand.name = "SquadLectern" if side < 0 else "ArchiveLectern"
		add_child(stand)
		stand.position = Vector3(side*4.62, 0, -1.03)
		stand.rotation.y = -side*0.22
		_cylinder(stand,0.55,0.69,0.18,Vector3.UP*0.09,oak,8)
		_cylinder(stand,0.43,0.56,0.31,Vector3.UP*0.33,bronze,8)
		_cylinder(stand,0.30,0.38,1.52,Vector3.UP*1.21,oak,8)
		for y: float in [0.49,0.62,1.76,1.9]:
			_cylinder(stand,0.41,0.41,0.065,Vector3.UP*y,bronze,8)
		_cylinder(stand,0.73,0.33,0.49,Vector3.UP*2.105,oak,8)
		for edge: float in [-1.0,1.0]:
			_beam(stand,Vector3(0,1.43,0.18),Vector3(edge*0.83,2.21,0.49),0.105,oak)
		var desk := Node3D.new()
		stand.add_child(desk)
		desk.position.y = 2.49
		desk.rotation.x = 0.23
		_box(desk,Vector3(2.04,0.19,1.62),Vector3(0,-0.095,0),oak)
		_box(desk,Vector3(2.08,0.045,1.66),Vector3(0,-0.15,0),bronze)
		_box(desk,Vector3(1.91,0.012,1.51),Vector3.ZERO,recess)
		_box(desk,Vector3(2.06,0.104,0.085),Vector3(0,0.029,0.79),oak)
		_box(desk,Vector3(2.07,0.019,0.093),Vector3(0,0.083,0.79),gold)
		for x: float in [-0.93,-0.77,0.77,0.93]:
			_sphere(desk,Vector3(x,-0.067,0.815),Vector3.ONE*0.052,gold)

func _bay(side: float) -> void:
	super._bay(side)
	# Narrow lancets leave the distant city visible past the balustrade.
	var origin := Vector3(side*4.0,0,-6.84)
	for i: int in [-1,0,1]:
		var foot := origin + Vector3(i*0.79,1.1,0)
		_cylinder(self,0.048,0.067,2.66,foot+Vector3.UP*1.33,stone,8)
		_cylinder(self,0.096,0.064,0.13,foot+Vector3.UP*2.62,bronze,8)
		for direction: float in [-1.0,1.0]:
			var last := foot+Vector3.UP*2.66
			for j: int in range(1,7):
				var t := j/6.0
				var point := foot+Vector3(direction*0.395*t*t,2.66+0.96*t,0)
				_beam(self,last,point,0.078,stone)
				last = point

var reflection := OmniLight3D.new()
var lean := 0.0

func _process(delta: float) -> void:
	super._process(delta)
	var focus := selected if selected >= 0 else inspected
	var target := 0.0 if focus < 0 else (-1.0 if focus == 0 else 1.0)
	lean = lerpf(lean,target,1.0-exp(-5.2*delta))
	# Pivot at the lecterns so the painted navigation stays seated.
	camera.position.x += lean*0.24
	camera.position.y -= SEAT
	camera.look_at(Vector3(0,2.31-SEAT,-0.55))
	reflection.position = Vector3(lean*1.57,2.05,0.52)
	reflection.light_energy = absf(lean)*0.84

func _candle(pos: Vector3, height: float, with_light: bool) -> void:
	if is_equal_approx(pos.y,1.09) and absf(pos.x)>3.0:
		return
	super._candle(pos,height,with_light)

func _book(pos: Vector3, _angle: float) -> void:
	# Live hands rest on the hide itself. Keep the orbit study's book supports separate.
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
uniform vec3 palm;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
	vec2 v=(world.xz-palm.xy)/vec2(0.56,0.61);
	ALBEDO=vec3(0.004,0.001,0.002);
	ALPHA=(1.0-smoothstep(0.04,1.0,dot(v,v)))*0.80*palm.z;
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
	for i: int in range(book_surfaces.size()):
		var wrist := rig.get_bone_global_pose(body_study.wrists[i])
		var center := rig.to_global(wrist*Vector3(0,-0.105,0.365))
		var amount := 1.0-smoothstep(1.17,1.39,center.y)
		for material: ShaderMaterial in book_surfaces[i]:
			material.set_shader_parameter("palm",Vector3(center.x,center.z,amount))

func _build_props() -> void:
	# Tall stands at the back of the table frame the silhouette and clear the wrists.
	for side: float in [-1.0,1.0]:
		var foot := Vector3(2.80*side,1.085,-2.57)
		_cylinder(self,0.12,0.28,0.25,foot+Vector3.UP*0.125,bronze,12)
		_cylinder(self,0.081,0.093,1.65,foot+Vector3.UP*1.065,bronze,12)
		for h: float in [0.35,1.52,1.72]:
			_cylinder(self,0.14,0.124,0.068,foot+Vector3.UP*h,gold,12)
		for i: int in [-1,0,1]:
			var end := foot+Vector3(i*0.34,1.88-abs(i)*0.13,0)
			_beam(self,foot+Vector3.UP*1.52,end,0.088,bronze)
			_candle(end,0.39 if i == 0 else 0.27,false)
		_add_bay_light(foot+Vector3(-side*0.41,1.92,0.3),Color("ff9955"),0.78,2.8)

	var first := get_child_count()
	super._build_props()
	for i: int in range(first,get_child_count()):
		var prop := get_child(i) as Node3D
		if prop != null and is_equal_approx(prop.position.z,1.3) and is_equal_approx(absf(prop.position.x),2.63):
			prop.position = Vector3(signf(prop.position.x)*2.40,1.11,2.20)

func _quad(parent: Node3D, texture: Texture2D, size: Vector2, pos: Vector3) -> void:
	super._quad(parent,texture,size,pos)
	if texture != BACK_ART:
		return
	var face := parent.get_child(-1) as MeshInstance3D
	var stamp := Shader.new()
	stamp.code = """
shader_type spatial;
uniform sampler2D print_map : source_color, filter_linear_mipmap;
float grain(vec2 p) {
	vec3 q=fract(vec3(p.xyx)*vec3(0.1031,0.1030,0.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float stroke(float d,float width) {
	float aa=max(fwidth(d)*0.65,0.001);
	return 1.0-smoothstep(width-aa,width+aa,abs(d));
}
void fragment(){
	vec2 p=(UV-0.5)*vec2(1.03,1.57);
	vec3 ink=texture(print_map,UV).rgb;
	float printMask=smoothstep(0.12,0.51,ink.r);
	float radius=length(p);
	float angle=atan(p.y,p.x+0.00001);
	float band=stroke(radius-0.304,0.004)+stroke(radius-0.345,0.005);
	float rays=stroke(radius-0.324,0.010)*smoothstep(0.25,0.85,cos(angle*32.0));
	vec2 corner=abs(p)-vec2(0.426,0.694);
	float clasp=stroke(length(corner)-0.12,0.009)*step(max(corner.x,corner.y),0.0);
	float gild=clamp(printMask+0.68*band+0.54*rays+clasp,0.0,1.0);
	float pores=grain(floor(UV*vec2(74.,114.)));
	float stain=sin(p.x*21.+cos(p.y*15.))*sin(p.y*32.-p.x*13.);
	vec3 hide=vec3(0.094,0.043,0.028)*(0.64+0.52*pores+0.12*stain);
	vec3 foil=vec3(0.84,0.47,0.18)*(0.69+0.31*pores);
	ALBEDO=mix(hide,foil,gild);
	ROUGHNESS=mix(0.88,0.49,gild);
	METALLIC=gild*0.42;
	SPECULAR=0.045;
	EMISSION=foil*gild*0.22;
}
"""
	var finish := ShaderMaterial.new()
	finish.shader = stamp
	finish.set_shader_parameter("print_map",texture)
	face.material_override = finish
	for inset: float in [0.042,0.081]:
		var foil := gold if inset < 0.05 else bronze
		for side: float in [-1.0,1.0]:
			_box(parent,Vector3(0.009,size.y-2*inset,0.004),Vector3(side*(size.x/2-inset),0,0.004),foil)
			_box(parent,Vector3(size.x-2*inset,0.009,0.004),Vector3(0,side*(size.y/2-inset),0.004),foil)

func _build_table() -> void:
	var first := get_child_count()
	super._build_table()
	for i: int in range(first,get_child_count()):
		var item := get_child(i) as Node3D
		if item != null:
			var enlarge := Vector3(1.175,1.0,1.175)
			item.position *= enlarge
			item.scale *= enlarge
	var top := get_node_or_null("ApprovedArtTabletop") as MeshInstance3D
	if top != null:
		var mat := top.material_override as StandardMaterial3D
		mat.metallic_specular = 0.012
		mat.albedo_color = Color("ca897b")
		mat.emission_energy_multiplier = 0.13
