extends MeshInstance3D
## The same MemoryWindow drives both views. Only its painted layers move
## into the gallery. Caption, focus, progress pulse and input stay on Table.
const UNIT := 0.00855
const PLATE := Vector3(0,-213,7)
const CENTRE := 169.0
const PAGE := Vector2(322,260)
var _tool := SurfaceTool.new()
var _finish := ShaderMaterial.new()
var _button: Button
var _light: TextureRect
var _caption: Label
var _button_rect: Rect2
var _label_rect: Rect2
var _hidden: Array[CanvasItem] = []
var _alpha: Dictionary[TextureRect,float] = {}
var _focus := 0.0

func mount(button: Button) -> void:
	name = "MemoryReliquary"
	_button = button
	_light = button.get_node("GlassLight")
	_caption = button.get_node("Caption")
	_button_rect = button.get_rect()
	_label_rect = _caption.get_rect()
	# The two narrow reflections belong to the painted hall.
	for layer in button.get_parent().get_children():
		if layer != button and layer is Control and layer.clip_contents and layer.visible:
			layer.hide()
			_hidden.append(layer)
	# Focus art has its own visibility listener. Keep it active for F4.
	for layer in button.get_children():
		if layer is TextureRect:
			_alpha[layer as TextureRect] = layer.self_modulate.a
			layer.self_modulate.a = 0.0
	_button.size = Vector2(178,200)
	_caption.size = Vector2(132,22)
	_caption.position = Vector2(23,155)
	_finish.shader = Shader.new()
	_finish.shader.code = GLASS_SHADER
	_finish.set_shader_parameter("paint",button.get_child(0).texture)
	_finish.set_shader_parameter("lit",_light.texture)
	material_override = _finish
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Set into the east bay with the crest tilted back over the book.
	position = Vector3(5.755,4.714,-3.45)
	rotation.x = -atan(2.54/8.40)
	scale = Vector3.ONE*UNIT
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_arch()
	_plate()
	for side: float in [-1,1]:
		_chain(side)
	mesh = _tool.commit()
	_tool.clear()

func spill_strength() -> float:
	return 0.52+_focus*0.32+_light.modulate.a*0.38

func _exit_tree() -> void:
	if not is_instance_valid(_button):
		return
	_button.position = _button_rect.position
	_button.size = _button_rect.size
	_caption.position = _label_rect.position
	_caption.size = _label_rect.size
	for layer in _hidden:
		layer.show()
	for layer: TextureRect in _alpha:
		layer.self_modulate.a = _alpha[layer]

func follow(cam: Camera3D, delta: float) -> void:
	var centre := cam.unproject_position(to_global(PLATE))
	var viewport_size := cam.get_viewport().get_visible_rect().size
	var local := centre * _button.get_parent_control().size / viewport_size
	_button.position = (local-Vector2(89,166)).round()
	var active := not _button.disabled and (_button.is_hovered() or _button.has_focus())
	_focus = move_toward(_focus,1.0 if active else 0.0,delta*6.5)
	_finish.set_shader_parameter("focus",_focus)
	_finish.set_shader_parameter("progress",_light.modulate)

# Construction coordinates are source pixels from the navigation art.
# Cut out only the pointed lights, without the old wall and cropped sill.
func _face(a: Vector3,b: Vector3,c: Vector3,d: Vector3,finish: int,tone := 1.0) -> void:
	_tool.set_uv2(Vector2(finish,tone))
	for v: Vector3 in ([a,b,c] if c == d or a == d else [a,b,c,a,c,d]):
		_tool.set_uv(Vector2(v.x+CENTRE,v.y)/PAGE)
		_tool.add_vertex(Vector3(v.x,-v.y,v.z))

func _arch() -> void:
	var shape := [Vector2(0,7),Vector2(20,18),Vector2(41,33),Vector2(59,50),Vector2(74,70),
		Vector2(85,91),Vector2(93,115),Vector2(96,139),Vector2(96,194)]
	# Beaded bronze, recessed patina, bright arris and thick dark return.
	var profile := [Vector3(-1,0,0.26),Vector3(2,4,1.32),Vector3(4,4,0.55),Vector3(5,2,0.18),
		Vector3(10,2,0.33),Vector3(13,7,1.06),Vector3(16,7,0.64),Vector3(19,3,0.35),Vector3(19,-9,0.16)]
	for i: int in range(1,shape.size()):
		var p: Vector2 = shape[i-1]
		var q: Vector2 = shape[i]
		_face(Vector3(-p.x,p.y,0),Vector3(-q.x,q.y,0),Vector3(q.x,q.y,0),Vector3(p.x,p.y,0),0)
		for side: float in [-1,1]:
			for j: int in range(1,profile.size()):
				var inner: Vector3 = profile[j-1]
				var outer: Vector3 = profile[j]
				_face(_rib(side,p,inner),_rib(side,q,inner),_rib(side,q,outer),_rib(side,p,outer),1,outer.z)
	for side: float in [-1,1]:
		_stud(side*108,137,10,16)
		_stud(side*70,42,8,10)
	_stud(0,-6,9,17)

func _rib(side: float,p: Vector2,bead: Vector3) -> Vector3:
	var t := clampf((p.y-7.0)/132.0,0,1)
	return Vector3(side*(p.x+bead.x*sqrt(t)),p.y-bead.x*(1.0-t),bead.y)

func _plate() -> void:
	# Reuse the engraved cartouche but stop short of the painted drapery.
	for side: float in [-1,1]:
		var rim := [Vector2(0,188),Vector2(85,188),Vector2(102,191),Vector2(120,213),
			Vector2(102,236),Vector2(84,240),Vector2(0,240)]
		for i: int in range(1,rim.size()):
			var a := Vector3(side*rim[i-1].x,rim[i-1].y,7)
			var b := Vector3(side*rim[i].x,rim[i].y,7)
			_face(a,b,Vector3(0,213,7),Vector3(0,213,7),2)
			_face(a,b,b-Vector3.BACK*15,a-Vector3.BACK*15,1,0.31)
		_stud(side*110,213,7,9)
	_stud(0,241,10,16)

func _stud(x: float,y: float,w: float,h: float) -> void:
	var centre := Vector3(x,y,9)
	var rays := [Vector3(0,-h,0),Vector3(w,0,0),Vector3(0,h,0),Vector3(-w,0,0)]
	for i: int in range(4):
		var a: Vector3 = rays[i]
		var b: Vector3 = rays[(i+1)%4]
		var inner := centre+Vector3.BACK*3
		var tip := inner+Vector3.BACK*4
		_face(centre+a,centre+b,inner+b*0.63,inner+a*0.63,1,[1.32,0.44,0.72,1.13][i])
		_face(inner+a*0.63,inner+b*0.63,tip,tip,3,[0.91,0.44,0.66,1.24][i])

func _chain(side: float) -> void:
	for i: int in range(11):
		var anchor := Vector3(side*(70.0+i*2.5),39.0-i*10.5,0)
		var tilt := 0.32 if i%2 == 0 else 1.04
		var across := Vector3(cos(tilt),side*0.24*cos(tilt),sin(tilt))*4.8
		var along := Vector3(-side*0.24,1,0)*8.2
		for j: int in range(12):
			var angle := TAU*j/12
			var a := across*cos(angle)+along*sin(angle)
			var b := across*cos(angle+TAU/12)+along*sin(angle+TAU/12)
			_face(anchor+a,anchor+b,anchor+b*0.58,anchor+a*0.58,1,0.46+0.43*cos(angle+0.78))

const GLASS_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D paint : source_color, filter_linear, repeat_disable;
uniform sampler2D lit : source_color, filter_linear, repeat_disable;
uniform vec4 progress;
uniform float focus;
void fragment(){
	vec3 col = texture(paint,UV).rgb;
	if(UV2.x < 0.5){
		vec4 bright = texture(lit,UV);
		float amount = clamp(0.09+0.73*progress.a+0.25*focus,0.0,1.0);
		col = mix(col,bright.rgb*progress.rgb,amount*bright.a);
		col *= vec3(0.88,0.95,1.05)+focus*0.12;
	}else if(UV2.x < 1.5){
		// Darken the return toward the city. The outer tapers pick up
		// the lip on the opposite side and a few facets on the arch.
		float wear = 0.77+0.10*sin(442.0*UV.y+sin(174.0*UV.x))+0.17*col.r;
		float glint = pow(max(0.0,cos(27.0*UV.y+3.1*UV.x)),10.0);
		wear *= 0.80+0.29*UV.x+0.32*glint;
		float warm = smoothstep(0.17,0.90,UV.y);
		vec3 metal = mix(vec3(0.53,0.34,0.20),vec3(0.86,0.47,0.18),warm);
		col = metal*UV2.y*wear*(1.0+focus*0.38)+vec3(0.022,0.017,0.023);
	}else if(UV2.x < 2.5){
		col *= vec3(0.72,0.81,0.91)+focus*0.24;
	}else{
		col = vec3(0.67,0.082,0.045)*UV2.y*(0.78+focus*0.5);
	}
	ALBEDO = col;
}
"""
