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
var previous_scale := 1.0
const MemoryGlass := preload("res://scripts/qa/table_3d_memory.gd")
var memory_glass: MemoryGlass

func _exit_tree() -> void:
	get_viewport().scaling_3d_scale = previous_scale

func _ready() -> void:
	previous_scale = get_viewport().scaling_3d_scale
	if DisplayServer.get_name() != "headless":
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
		memory_glass.mount(memory)
		add_child(memory_glass)
		# Set the seated eye line before the first input event.
		camera.position.y -= SEAT
		camera.look_at(Vector3(0,2.31-SEAT,-0.55))
		memory_glass.follow(camera,0.0)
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
	_add_bay_light(Vector3(-1.42,3.32,-1.19),Color("ffdbad"),1.00,3.5)
	_add_bay_light(Vector3(1.75,3.85,-3.54),Color("7da6ed"),2.28,3.1)
	_add_bay_light(Vector3(0.54,3.93,-1.09),Color("9ac6f4"),0.43,2.60)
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
		dealer_keys.append(bounce)
		# Soft rim along the sleeve behind each wrist, outside card layers.
		var graze := OmniLight3D.new()
		graze.light_cull_mask = HAND_LAYER | (1 << 12)
		graze.position = Vector3(3.13*side,2.77,-2.14)
		graze.light_color = Color("ffaf61") if side < 0.0 else Color("94beed")
		graze.light_energy = 1.18
		graze.omni_range = 2.45
		add_child(graze)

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
	# Continue the block courses across the walls, with rounded mortar
	# joints and spill from the two bays. Keep their value below the face.
	bay_offset = 1.52
	masonry = _weathered_blocks()
	super._build_room()
	if bronze == null:
		return
	_dress_gallery()

const Joinery := preload("res://scripts/qa/table_3d_joinery.gd")
var fittings_3d := Joinery.new()

var banner_silk: ShaderMaterial

func _standard(side: float) -> void:
	if side > 0.0 and memory_glass != null:
		return
	# Only the weave and seal come from D416. Cut the points in the mesh.
	if banner_silk == null:
		var seal := approved_art.get_region(Rect2i(1109,66,85,94))
		seal.generate_mipmaps()
		banner_silk = ShaderMaterial.new()
		banner_silk.shader = Shader.new()
		banner_silk.shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D imprint : source_color, filter_linear_mipmap, repeat_disable;
uniform float draft;
void vertex(){
	float free_end=UV.y*UV.y;
	float phase=draft+VERTEX.x*0.88-UV.y*3.1;
	VERTEX.z+=free_end*(0.115*sin(phase)+0.04*sin(phase*1.89+UV.x*9.0));
	VERTEX.x+=free_end*0.041*sin(phase*0.74);
}
void fragment(){
	float u=UV.x;
	float v=UV.y;
	float folds=0.77+0.17*sin(u*30.0+0.54*v)+0.10*cos(u*52.0-0.67*v);
	// Keep the seal above the cut points. The lower threads fray into shadow.
	float center=abs(2.0*u-1.0);
	vec2 uv=vec2(u,clamp((v-0.324-0.106*v*v*center)*2.38,0.014,0.985));
	vec3 dye=texture(imprint,uv).rgb;
	float selvedge=1.0-smoothstep(0.005,0.016,abs(min(u,1.0-u)-0.047));
	float warm=smoothstep(0.39,0.81,v)*(1.0-smoothstep(0.77,1.05,v));
	float stitch=0.65+0.35*cos(339.0*v+8.0*u);
	float border=selvedge*stitch*(0.45+0.55*warm);
	float nap=0.91+0.09*cos(413.0*u+sin(74.0*v));
	ALBEDO=((dye*vec3(1.08,0.86,0.72)+vec3(0.078,0.014,0.018))*nap
		+vec3(0.49,0.217,0.062)*border)*folds*(0.68+0.45*warm);
}
"""
		banner_silk.set_shader_parameter("imprint",ImageTexture.create_from_image(seal))
	var fabric := SurfaceTool.new()
	fabric.begin(Mesh.PRIMITIVE_TRIANGLES)
	const ROWS := 12
	for i: int in range(65):
		var u := i/64.0
		var tip := 1.18*absf(u*2.0-1.0)+0.27*absf(sin(7.0*PI*u))+0.16*absf(sin(63.2*u))
		for j: int in range(ROWS+1):
			var v := float(j)/ROWS
			var fold := 0.082*sin(30.0*u+0.54*v)+0.023*cos(52.0*u-0.67*v)
			fabric.set_uv(Vector2(u,v))
			fabric.add_vertex(Vector3(side*(5.23+1.84*u),6.72-4.28*v+tip*v*v*v*v,-3.46+fold))
			if i>0 and j>0:
				var k := i*(ROWS+1)+j
				for index: int in [k-ROWS-2,k-ROWS-1,k,k-ROWS-2,k,k-1]:
					fabric.add_index(index)
	fabric.generate_normals()
	var flag := _mesh(self,fabric.commit(),Vector3.ZERO,banner_silk)
	flag.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flag.extra_cull_margin=0.21
	_beam(self,Vector3(side*5.08,6.72,-3.46),Vector3(side*7.31,6.72,-3.46),0.09,bronze)

func _dress_gallery() -> void:
	# Hammered bronze bands catch candlelight without extra light sources.
	var fittings := ShaderMaterial.new()
	fittings.shader=Shader.new()
	fittings.shader.code="""
shader_type spatial;
varying vec3 wall;
void vertex(){ wall=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){
	float rim=1.0-abs(dot(VIEW,NORMAL));
	float high=0.5+0.5*NORMAL.y;
	float glint=pow(high,6.0);
	float fall=exp(-0.48*abs(wall.y-2.64));
	ALBEDO=vec3(0.30,0.152,0.055);
	METALLIC=0.71;
	ROUGHNESS=0.43;
	EMISSION=vec3(0.69,0.32,0.104)*(0.055+0.60*glint+0.32*rim*rim)*fall;
}
"""
	var links := MultiMesh.new()
	links.transform_format=MultiMesh.TRANSFORM_3D
	var link := TorusMesh.new()
	link.inner_radius=0.051
	link.outer_radius=0.083
	link.rings=16
	link.ring_segments=6
	links.mesh=link
	links.instance_count=56
	var chain := MultiMeshInstance3D.new()
	chain.multimesh=links
	chain.material_override=fittings
	chain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(chain)
	for side: float in [-1.0,1.0]:
		# Reveal and impost at the inner edge of each window.
		var pier := Vector3(side*3.37,0,-5.61)
		_cylinder(self,0.35,0.40,6.6,pier+Vector3.UP*3.3,masonry,16)
		for level: float in [2.22,2.39,3.98,4.22]:
			_cylinder(self,0.435,0.448,0.095,pier+Vector3.UP*level,fittings,16)
		for i: int in range(28):
			var angle := 0.22 if i%2 == 0 else 1.31
			var basis := Basis(Vector3.UP,side*angle)*Basis(Vector3.RIGHT,PI*0.5)
			var point := Vector3(side*(7.14+0.09*sin(i*0.14)),6.58-i*0.144,-3.04)
			links.set_instance_transform(i+(28 if side>0 else 0),Transform3D(basis.scaled(Vector3(1,1.57,1)),point))
		# Broad bands on the outer column remain visible behind the candles.
		var outside := Vector3(side*(5.92+bay_offset),0,-2.45)
		for h: float in [2.15,2.27,3.61,3.79,4.26]:
			_cylinder(self,0.506,0.497,0.081,outside+Vector3.UP*h,fittings,16)
		var shaft := Vector3(2.80*side,0,-2.57)
		# These parts are lowered with the room. Align with the later desk props.
		for h: float in [2.13,2.28,2.50,2.67]:
			_cylinder(self,0.116,0.132,0.041,shaft+Vector3.UP*(h+SEAT),fittings,12)
		for i: int in [-1,0,1]:
			var socket := shaft+Vector3(i*0.34,2.965-abs(i)*0.13+SEAT,0)
			_cylinder(self,0.166,0.081,0.11,socket-Vector3.UP*0.055,fittings,12)
			_ring(self,0.249,0.022,socket+Vector3.UP*0.012,fittings)


func _weathered_blocks() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform float glass_spill;
varying vec3 world;
varying vec3 axis;
float random_at(vec2 p){
	vec3 a=fract(vec3(p.xyx)*vec3(0.1031,0.1023,0.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float weather(vec2 p){
	vec2 i=floor(p);
	vec2 f=smoothstep(vec2(0),vec2(1),fract(p));
	return mix(mix(random_at(i),random_at(i+vec2(1,0)),f.x),
		mix(random_at(i+vec2(0,1)),random_at(i+vec2(1)),f.x),f.y);
}
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	axis=MODEL_NORMAL_MATRIX*NORMAL;
}
void fragment(){
	vec2 p=vec2(abs(axis.x)>0.5?world.z:world.x,world.y);
	// Mineral veins run down from worn joints in the ashlar.
	float run=weather(p*vec2(13.0,1.6));
	float chip=weather(p*27.0);
	float stain=weather(p*3.4);
	float dust=weather(p*73.0);
	vec2 tile=p/vec2(1.02,0.475)+0.014*vec2(stain,chip);
	tile.x+=0.48*mod(floor(tile.y),2.0)+0.17*random_at(vec2(floor(tile.y),1));
	vec2 edge=min(fract(tile),1.0-fract(tile))*vec2(1.02,0.475);
	float loss=0.028*smoothstep(0.62,0.91,chip)*smoothstep(0.46,0.77,stain);
	float d=min(edge.x,edge.y)+0.012*(chip-0.5)-loss;
	float bevel=smoothstep(0.002,0.034,d);
	float lip=smoothstep(0.006,0.032,d)*(1.0-smoothstep(0.032,0.058,d));
	float runoff=smoothstep(0.52,0.86,run)*exp(-3.6*(1.0-fract(tile.y)));
	float height=0.46*bevel+0.28*stain+0.12*chip+0.048*dust;
	vec2 slope=vec2(dFdx(height),-dFdy(height));
	NORMAL=normalize(NORMAL-vec3(slope,0.0)*1.24);
	float block=0.81+0.29*random_at(floor(tile));
	float patina=block*(0.39+0.61*bevel)*(0.47+0.49*stain+0.18*chip+0.09*dust);
	patina*=1.0-0.32*runoff;
	float spill=exp(-0.88*pow(abs(abs(world.x)-1.39),2.0)-0.25*pow(abs(world.y-3.85),2.0));
	float fire=exp(-1.28*pow(abs(abs(world.x)-2.08),2.0)-1.62*pow(abs(world.y-2.67),2.0));
	// Pools of reflected light under the two shelves and side sconces.
	vec2 wall=vec2(abs(world.x),world.y);
	vec2 key=(wall-vec2(3.36,2.44))*vec2(1.33,1.03);
	vec2 outer=(wall-vec2(7.37,2.78))*vec2(1.54,0.91);
	float pool=exp(-dot(key,key))+0.86*exp(-dot(outer,outer));
	float high=smoothstep(0.8,3.8,world.y);
	float moon=smoothstep(3.5,4.6,wall.x)*(1.0-smoothstep(6.55,7.44,wall.x));
	float chisel=0.38+0.62*abs(axis.x);
	vec3 reflected=vec3(0.074,0.137,0.223)*moon*(0.42+0.46*high)*chisel;
	vec3 wear=mix(vec3(0.097,0.127,0.167),vec3(0.317,0.142,0.049),min(1.0,pool+fire));
	ALBEDO=vec3(0.104,0.106,0.142)*patina;
	EMISSION=(vec3(0.034,0.063,0.105)*spill+vec3(0.096,0.040,0.011)*fire
		+vec3(0.253,0.107,0.044)*pool+vec3(0.034,0.048,0.078)*high+reflected)*patina
		+wear*lip*(0.32+0.53*chip)*stain;
	// Backlight the stone cuts without lifting the black level of the opening.
	float rail=step(3.72,wall.x)*step(wall.x,7.32)*step(-6.51,world.z)*step(world.z,-5.995)
		*step(0.21,world.y)*step(world.y,1.44);
	float reveal=1.0-abs(axis.z);
	float washed=0.65+0.19*stain+0.29*chip;
	EMISSION+=rail*washed*(vec3(0.064,0.090,0.136)+vec3(0.116,0.173,0.246)*reveal
		+vec3(0.207,0.075,0.021)*max(0.0,axis.y));
	// Broken pools of amber and wine on the east return behind the glass.
	if (world.x > 7.2 && world.z < -3.0) {
		vec2 light_uv=(world.zy-vec2(-5.58,3.78))*vec2(0.81,1.04);
		float glow=exp(-dot(light_uv,light_uv));
		float tint=smoothstep(-0.52,0.60,light_uv.y+0.31*stain);
		vec3 dye=mix(vec3(0.28,0.083,0.018),vec3(0.142,0.034,0.102),tint);
		EMISSION+=glass_spill*dye*glow*(patina+0.19*lip);
	}
	SPECULAR=0.12;
	ROUGHNESS=0.91-0.15*chip;
}
"""
	return mat

func _build_throne() -> void:
	super._build_throne()
	# Antique turned finials behind the cowl, recessed into the side posts.
	# The QA throne override supplies its own cap geometry.
	if not OS.get_environment("MISDEAL_TABLE3D_THRONE").is_empty():
		return
	var trim := _surface(Color("825132"),0.56,0.47,1)
	for side: float in [-1.0,1.0]:
		var post := Vector3(side*1.27,4.105,-3.73)
		for y: float in [-0.39,-0.33,-0.075,0.0,0.063]:
			_cylinder(self,0.151,0.155,0.037,post+Vector3.UP*y,trim,16)
		_cylinder(self,0.095,0.168,0.15,post+Vector3.UP*0.135,wood,16)
		_sphere(self,post+Vector3.UP*0.229,Vector3(0.195,0.265,0.195),trim)
		_cylinder(self,0.006,0.065,0.21,post+Vector3.UP*0.394,trim,12)

const Rooftops := preload("res://scripts/qa/table_3d_rooftops.gd")
var city_views: Array[Rooftops] = []

func _skyline(side: float, city: Image) -> void:
	var view := Rooftops.new()
	view.build(side, city)
	add_child(view)
	city_views.append(view)

# Five pierced quatrefoils share a stone slab. The recessed edge and the
# inner reveal catch different light at the two camera lean extremes.
var parapet_mesh: ArrayMesh

func _carve_parapet() -> ArrayMesh:
	var slab := SurfaceTool.new()
	slab.begin(Mesh.PRIMITIVE_TRIANGLES)
	const STEPS := 48
	for cell: int in range(-2,3):
		var center := Vector3(cell*0.69,0,0)
		for i: int in range(STEPS+1):
			var a := TAU*i/STEPS
			var ray := Vector3(cos(a),sin(a),0)
			var radius := 0.211+0.052*cos(4.0*a)
			var outer := 0.345/maxf(absf(ray.x),absf(ray.y))
			for point: Vector3 in [ray*outer,ray*(radius+0.034),ray*radius+Vector3.FORWARD*0.035,ray*radius+Vector3.FORWARD*0.25]:
				slab.add_vertex(center+point)
			if i == 0:
				continue
			for band: int in range(3):
				var k := (cell+2)*(STEPS+1)*4+i*4+band
				for index: int in [k-4,k-3,k,k,k-3,k+1]:
					slab.add_index(index)
	slab.generate_normals()
	return slab.commit()

func _balustrade(x: float) -> void:
	if parapet_mesh == null:
		parapet_mesh = _carve_parapet()
	_box(self,Vector3(3.8,1.1,3.45),Vector3(x,0.55,-7.68),masonry)
	_mesh(self,parapet_mesh,Vector3(x,1.55,-6.17),masonry)
	for h: float in [1.15,1.95]:
		_box(self,Vector3(3.61,0.122,0.33),Vector3(x,h,-6.27),masonry)
		_box(self,Vector3(3.65,0.042,0.37),Vector3(x,h+0.063,-6.27),bronze)
	for i: int in [-1,1]:
		var post := Vector3(x+i*1.04,2.04,-6.30)
		_cylinder(self,0.084,0.152,0.139,post+Vector3.UP*0.064,masonry,8)
		_cylinder(self,0.122,0.085,0.074,post+Vector3.UP*0.173,bronze,8)

func _bay(side: float) -> void:
	super._bay(side)
	# Narrow lancets leave the distant city visible past the balustrade.
	var origin := Vector3(side*(4.0+bay_offset),0,-6.84)
	for i: int in [-1,0,1]:
		var foot := origin + Vector3(i*0.79,1.1,0)
		_cylinder(self,0.043,0.058,2.66,foot+Vector3.UP*1.33,masonry,8)
		_cylinder(self,0.096,0.064,0.13,foot+Vector3.UP*2.62,bronze,8)
		for direction: float in [-1.0,1.0]:
			var last := foot+Vector3.UP*2.66
			for j: int in range(1,7):
				var t := j/6.0
				var point := foot+Vector3(direction*0.395*t*t,2.66+0.96*t,0)
				_beam(self,last,point,0.069,masonry)
				last = point

var reflection := OmniLight3D.new()
var lean := 0.0

func _process(delta: float) -> void:
	super._process(delta)
	for view: Rooftops in city_views:
		view.set_drift(clock)
	if banner_silk != null:
		banner_silk.set_shader_parameter("draft",clock*1.27)
	var focus := selected if selected >= 0 else inspected
	var target := 0.0 if focus < 0 else (-1.0 if focus == 0 else 1.0)
	lean = lerpf(lean,target,1.0-exp(-5.2*delta))
	# Pivot at the lecterns so the painted navigation stays seated.
	camera.position.x += lean*0.24
	camera.position.y -= SEAT
	camera.look_at(Vector3(0,2.31-SEAT,-0.55))
	if memory_glass != null:
		memory_glass.follow(camera,delta)
		(masonry as ShaderMaterial).set_shader_parameter("glass_spill",memory_glass.spill_strength())
	reflection.position = Vector3(lean*1.57,2.05,0.52)
	reflection.light_energy = absf(lean)*0.66
	for i: int in range(dealer_keys.size()):
		var phase := clock*5.7 + i*2.82
		dealer_keys[i].light_energy = 1.72+0.105*sin(phase)+0.059*sin(phase*2.43)
		dealer_keys[i].position.y = 2.14+0.027*sin(phase*1.41)

var taper_shader: Shader
var cups: StandardMaterial3D

func _candle(pos: Vector3, height: float, with_light: bool) -> void:
	if is_equal_approx(pos.y,1.09) and absf(pos.x)>3.0:
		return
	var first := get_child_count()
	super._candle(pos,height,with_light)
	if taper_shader == null:
		cups = _mat(Color("39211a"),0.78,0.30)
		taper_shader = Shader.new()
		taper_shader.code = """
shader_type spatial;
uniform float length_y;
varying float level;
varying float ridge;
void vertex(){
	bool drip=length(MODEL_MATRIX[0].xyz)<0.5;
	level=drip ? 0.65+VERTEX.y*0.47 : 0.5+VERTEX.y/length_y;
	float theta=atan(VERTEX.z,VERTEX.x+0.00001);
	ridge=sin(7.0*theta+0.7*level)+0.42*cos(12.0*theta-level);
	if(!drip){
		VERTEX.xz*=0.93+0.038*ridge;
		VERTEX.y+=level*0.009*ridge;
	}
}
void fragment(){
	float fill=smoothstep(0.16,1.03,level);
	float lip=smoothstep(0.79,1.0,level);
	float runnel=smoothstep(0.16,1.17,ridge)*(0.28+0.72*fill);
	float edge=1.0-abs(dot(NORMAL,VIEW));
	vec3 color=mix(vec3(0.101,0.017,0.013),vec3(0.41,0.110,0.046),fill);
	ALBEDO=color*(0.82+0.18*ridge);
	EMISSION=vec3(0.28,0.055,0.018)*(0.22+0.78*fill+0.42*runnel)
		+vec3(0.48,0.21,0.052)*fill*fill*fill*(0.52+0.38*edge)+vec3(0.38,0.26,0.094)*lip;
	ROUGHNESS=0.58;
	SPECULAR=0.10;
}
"""
	var melt := ShaderMaterial.new()
	melt.shader=taper_shader
	melt.set_shader_parameter("length_y",height)
	for index: int in range(first,get_child_count()):
		var obj := get_child(index) as MeshInstance3D
		if obj == null:
			continue
		if obj.material_override == wax:
			obj.material_override=melt
		elif obj.material_override == gold:
			obj.material_override=cups
	_ring(self,0.186,0.019,pos+Vector3.UP*0.086,bronze)
	if wick_shader != null and flames.size() == 1:
		halo_shader.code = """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
void vertex(){
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
	vec2 p=(UV-vec2(0.5))*vec2(2.3,1.94);
	float d=dot(p,p);
	float fade=(0.44*exp(-19.0*d)+0.115*exp(-4.6*d))*(1.0-smoothstep(0.54,0.98,d));
	ALBEDO=vec3(1.0,0.335,0.061)*fade;
	ALPHA=1.0;
}
"""
		wick_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled;
varying float height;
void vertex(){
	height=VERTEX.y+0.5;
	VERTEX.xz*=1.04-height*0.97;
	VERTEX.x+=0.098*height*height;
}
void fragment(){
	float core=smoothstep(0.0,0.83,abs(dot(NORMAL,VIEW)))*(1.0-smoothstep(0.24,0.88,height));
	ALBEDO=mix(vec3(1.0,0.32,0.033),vec3(1.0,0.994,0.78),core);
}
"""

func _book(pos: Vector3, _angle: float) -> void:
	# Live hands rest on the leather itself. Keep the orbit study's book supports separate.
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
uniform vec3 palm;
uniform vec3 thumb;
uniform vec3 tip0;
uniform vec3 tip1;
uniform vec3 tip2;
uniform vec3 tip3;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
float contact(vec3 tip){
	vec2 p=(world.xz-tip.xy)/vec2(0.125,0.197);
	return (1.0-smoothstep(0.06,1.0,dot(p,p)))*tip.z;
}
void fragment(){
	vec2 v=(world.xz-palm.xy)/vec2(0.56,0.61);
	ALBEDO=vec3(0.004,0.001,0.002);
	float fingers=max(contact(thumb),max(max(contact(tip0),contact(tip1)),max(contact(tip2),contact(tip3))));
	float shadow=(1.0-smoothstep(0.04,1.0,dot(v,v)))*0.71*palm.z;
	ALPHA=shadow+(1.0-shadow)*fingers*0.91;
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
		# Measure lift on the wrist centerline. A lateral offset must not turn
		# wrist roll into a false contact at the peak of the sweep.
		var center := rig.to_global(wrist*Vector3(0,-0.105,0.365))
		var palm_x := center.x + (-0.102 if i == 0 else 0.102)
		var amount := 1.0-smoothstep(1.17,1.39,center.y)
		for material: ShaderMaterial in book_surfaces[i]:
			material.set_shader_parameter("palm",Vector3(palm_x,center.z,amount))
			var thumb := rig.to_global(wrist*Vector3(-0.29 if i == 1 else 0.29,-0.137,0.454))
			material.set_shader_parameter("thumb",Vector3(thumb.x,thumb.z,1.0-smoothstep(1.105,1.22,thumb.y)))
			for index: int in range(4):
				var digit := rig.get_bone_global_pose(body_study.digits[4*i+index])
				var side := -1.0 if i == 0 else 1.0
				var reach: float = [0.419,0.454,0.409,0.328][index]
				# Mirror the rest spread and hand_form scale in dealer_anatomy.py.
				var bend: float = [-0.014,-0.002,0.010,0.032][index]
				var asymmetry: float = [0.003,0.002,0.003,0.006][index]
				var lateral := side*((index-1.5)*0.0287+1.148*(bend+side*asymmetry))
				var tip := rig.to_global(digit*Vector3(lateral,-0.141,reach*1.025))
				var darkness := 1.0-smoothstep(1.105,1.22,tip.y)
				material.set_shader_parameter("tip"+str(index),Vector3(tip.x,tip.z,darkness))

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

	# Keep the two dealer contact materials in wrist order. The live scene
	# owns its piles directly so no discovery by coordinates is required.
	for side: float in [-1.0,1.0]:
		_book(Vector3(side*2.65,1.09,-1.15),0.0)
		fittings_3d.lectern(self,side)
		var pile := fittings_3d.pile(self,side)
		var back := Node3D.new()
		pile.add_child(back)
		back.position.y = Joinery.BACK_Y
		back.rotation.x = -PI/2.0
		back.scale = Vector3.ONE*Joinery.PILE_SCALE
		_quad(back,BACK_ART,Vector2(1.03,1.57),Vector3.ZERO)

func _quad(parent: Node3D, texture: Texture2D, size: Vector2, pos: Vector3) -> void:
	super._quad(parent,texture,size,pos)
	if texture != BACK_ART:
		return
	var face := parent.get_child(-1) as MeshInstance3D
	var stamp := Shader.new()
	stamp.code = """
shader_type spatial;
uniform sampler2D print_map : source_color, filter_linear_mipmap, repeat_disable;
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
	vec2 cut=abs(p)-vec2(0.476,0.746);
	if (length(max(cut,vec2(0.0)))>0.039) discard;
	float printMask=smoothstep(0.145,0.57,ink.r);
	float radius=length(p);
	float angle=atan(p.y,p.x+0.00001);
	float band=stroke(radius-0.304,0.004)+stroke(radius-0.345,0.005);
	float rays=stroke(radius-0.324,0.010)*smoothstep(0.25,0.85,cos(angle*32.0));
	vec2 corner=abs(p)-vec2(0.426,0.694);
	float clasp=stroke(length(corner)-0.12,0.009)*step(max(corner.x,corner.y),0.0);
	float gild=clamp(printMask+0.68*band+0.54*rays+clasp,0.0,1.0);
	float pores=grain(floor(UV*vec2(74.,114.)));
	float stain=sin(p.x*21.+cos(p.y*15.))*sin(p.y*32.-p.x*13.);
	float fray=smoothstep(0.43,0.52,max(abs(p.x),abs(p.y)-0.27));
	vec3 leather_finish=vec3(0.147,0.093,0.068)*(0.67+0.46*pores+0.15*stain);
	leather_finish+=vec3(0.16,0.084,0.026)*pores*fray;
	vec3 foil=vec3(0.84,0.47,0.18)*(0.69+0.31*pores);
	ALBEDO=mix(leather_finish,foil,gild);
	ROUGHNESS=mix(0.88,0.49,gild);
	METALLIC=gild*0.42;
	SPECULAR=0.045;
	EMISSION=leather_finish*0.76+foil*gild*(0.23+0.14*pores);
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
	var brass_trim := fittings_3d.edge_material(true)
	var dark_oak := fittings_3d.edge_material(false)
	for i: int in range(first,get_child_count()):
		var item := get_child(i) as Node3D
		if item != null:
			var enlarge := Vector3(1.175,1.0,1.175)
			item.position *= enlarge
			item.scale *= enlarge
			if item is MeshInstance3D and item.material_override == gold:
				item.material_override = brass_trim
			elif item is MeshInstance3D and item.material_override == wood:
				item.material_override = dark_oak
	var top := get_node_or_null("ApprovedArtTabletop") as MeshInstance3D
	if top != null:
		var mat := top.material_override as StandardMaterial3D
		var leather_finish := ShaderMaterial.new()
		leather_finish.shader = Shader.new()
		leather_finish.shader.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D artwork : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 tray;
uniform vec2 turn;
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
float tray_distance(vec2 p){
	// Mirror the two actual tray yaw angles in table space.
	vec2 d=vec2(abs(p.x),p.y)-tray.xy;
	vec2 local=vec2(dot(d,turn),dot(d,vec2(-turn.y,turn.x)));
	vec2 q=abs(local)-tray.zw+0.066;
	return length(max(q,vec2(0.0)))+min(max(q.x,q.y),0.0)-0.066;
}
void fragment(){
	vec2 p=position_ws.xz;
	float radius=length(p);
	float aa=max(0.004,fwidth(radius)*0.59);
	float pores=grain(p*vec2(69.0,108.0));
	float wear=grain(p*vec2(18.0,29.0));
	float stain=grain(p*3.6);
	float pixel_length=max(fwidth(p.x),fwidth(p.y));
	pores=mix(pores,0.5,smoothstep(0.008,0.025,pixel_length));
	float patina=0.68+0.19*pores+0.22*wear+0.24*stain;
	// Keep the D416 crescents, lettering and scuffs. End the painting
	// inside the binding to exclude the old deck holders at its edges.
	vec3 print_color=texture(artwork,UV).rgb;
	float lip=smoothstep(3.91,4.13,radius);
	vec3 hide=mix(print_color*vec3(0.95,0.98,1.04),vec3(0.153,0.052,0.038),lip);
	float pressure=smoothstep(0.48,0.92,wear)*smoothstep(0.31,0.72,stain);
	hide=hide*patina+vec3(0.050,0.038,0.033)+vec3(0.098,0.054,0.024)*pressure;
	// A saddle stitch between two narrow foil rules. Fade under the
	// nearest tray corners so the stitch does not cut across the cards.
	float angle=atan(p.y,p.x+0.00001);
	float arc=angle*36.0;
	float step_mark=sin(arc*6.0+0.47);
	float stitch=groove(radius-4.296+0.011*cos(arc*6.0),0.009,aa)*smoothstep(-0.41,0.3,step_mark);
	float line=groove(radius-4.221,0.009,aa)+0.66*groove(radius-4.363,0.013,aa);
	float diamond=groove(abs(radius-4.294)+0.11*abs(sin(arc))-0.042,0.008,aa);
	float foil=clamp(0.6*stitch+line+0.6*diamond,0.0,1.0)*(0.46+0.38*wear+0.16*pores);
	vec3 inlay=vec3(0.57,0.324,0.129);
	vec3 eye=normalize(CAMERA_POSITION_WORLD-position_ws);
	vec3 halfway=normalize(normalize(vec3(sign(p.x)*2.80,3.39,-2.57)-position_ws)+eye);
	float gleam=pow(max(0.0,halfway.y),41.0);
	vec2 light_delta=vec2(abs(p.x)-2.84,p.y+1.92)*vec2(1.35,0.78);
	float pool=exp(-dot(light_delta,light_delta));
	float shine=(0.066*gleam+0.23*pool+0.12*pool*pool)*(0.42+0.32*wear+0.26*pores);
	float seat=tray_distance(p);
	float occlusion=0.36+0.41*smoothstep(-0.02,0.066,seat)+0.23*smoothstep(0.0,0.24,seat);
	float height=0.22*wear+0.11*pores+0.12*stain-0.13*line;
	NORMAL=normalize(NORMAL+vec3(-dFdx(height),dFdy(height),0.0)*0.49);
	ALBEDO=mix(hide*0.58,inlay*0.61,foil)*occlusion;
	EMISSION=(mix(hide*0.78,inlay*0.73,foil)+vec3(1.0,0.55,0.23)*shine)*occlusion;
	ROUGHNESS=mix(0.80-0.18*wear,0.46,foil);
	METALLIC=foil*0.40;
	SPECULAR=0.039+0.035*wear;
}
"""
		var patch := mat.albedo_texture.get_image()
		patch.generate_mipmaps()
		leather_finish.set_shader_parameter("artwork",ImageTexture.create_from_image(patch))
		leather_finish.set_shader_parameter("tray",Vector4(Joinery.PILE_X,Joinery.PILE_Z,Joinery.TRAY.x*0.5,Joinery.TRAY.y*0.5))
		leather_finish.set_shader_parameter("turn",Vector2.from_angle(Joinery.PILE_YAW))
		top.material_override=leather_finish
