extends "res://scripts/qa/table_3d_prototype.gd"
## Isolated F6 table. Background paintings are sampled from the approved
## table master. Only the distant city is planar, behind walkable-depth bays.
var bronze: Material
var wick_shader: Shader
# The fixed campaign camera looks past the dealer's desk candelabra.
# Keep the free-orbit hall at its original spacing.
var bay_offset := 0.0

func _build_room() -> void:
	if approved_art == null:
		super._build_room()
		return
	bronze = _surface(Color("8d5634"), 0.64, 0.49, 1)
	stone = _surface(Color("39313b"), 0.08, 0.88, 5)
	_box(self, Vector3(20, 0.24, 22), Vector3(0, -0.12, 0), stone)
	_box(self, Vector3(4.45 + 2.0*bay_offset, 9, 0.7), Vector3(0, 4.5, -6.4), masonry)
	for side: float in [-1.0, 1.0]:
		_box(self, Vector3(3.6-bay_offset, 9, 0.7), Vector3((7.61+0.5*bay_offset)*side,4.5,-6.4), masonry)
		_box(self, Vector3(0.5, 9, 16), Vector3(7.8*side,4.5,-1), masonry)
		_bay(side)
		_standard(side)
		_pier(Vector3((5.92+bay_offset)*side,0,-2.45),0.41)
		_pier(Vector3(6.48*side,0,0.48),0.52)
		_floor_candelabrum(Vector3(side*4.45, 0, -1.05))
		_add_bay_light(Vector3(side*4.68,2.66,-1.48),Color("ff792e"),0.77,3.32)
		_add_bay_light(Vector3(side*(4.23+bay_offset),3.5,-6.55),Color("789bdb"),1.5,4.2)
		# Candle shelves on the two piers nearest the throne.
		_box(self,Vector3(1.1,0.14,0.75),Vector3(side*2.02,2.78,-5.54),bronze)
		_box(self,Vector3(0.74,0.3,0.6),Vector3(side*2.02,2.59,-5.72),stone)
		for i: int in range(3):
			_candle(Vector3(side*(1.69+i*0.33),2.85,-5.48),[0.43,0.72,0.32][i],false)
		_add_bay_light(Vector3(side*2.0,3.62,-5.2),Color("ff882f"),0.52,2.1)
	print("TABLE_3D_HALL_PASS")

func _pier(p: Vector3, r: float) -> void:
	_cylinder(self,r*0.86,r,7.0,p+Vector3.UP*3.5,stone,16)
	for h: float in [0.28,1.22,3.96,4.16,6.45]:
		_cylinder(self,r*1.13,r*1.16,0.124,p+Vector3.UP*h,stone,16)
		_cylinder(self,r*1.17,r*1.17,0.026,p+Vector3.UP*(h+0.064),bronze,16)
	for i: int in range(5):
		var a := i*PI/4.0
		_cylinder(self,r*0.13,r*0.16,3.6,p+Vector3(cos(a)*r,2.12,sin(a)*r),stone,8)

func _bay(side: float) -> void:
	var x := side*(4.0+bay_offset)
	# The crop ends before the banner and starts beyond the HUD's right edge.
	var rect := Rect2i(958, 0, 115, 245) if side > 0 else Rect2i(958, 22, 102, 221)
	var city := approved_art.get_region(rect)
	if side < 0:
		city.flip_x()
	city.generate_mipmaps()
	var paint := _mat(Color.WHITE)
	paint.albedo_texture = ImageTexture.create_from_image(city)
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = Color("a7b4d3") if side > 0 else Color("8294ae")
	var plane := QuadMesh.new()
	plane.size = Vector2(5.18,5.92)
	var skyline := _mesh(self,plane,Vector3(side*4.84,3.66,-9.65),paint)
	if bay_offset > 0.0:
		# Register the spire behind the opening, leaving room for parallax.
		skyline.position = Vector3(x*1.19,4.09,-9.65)
		plane.size = Vector2(4.34,5.16)
		paint.albedo_color = Color("c6cee0")
	skyline.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for edge: float in [-1.0,1.0]:
		_box(self,Vector3(0.45,8.0,3.45),Vector3(x+edge*2.03,4,-7.78),masonry)
		_pier(Vector3(x+edge*1.70,0,-5.93),0.235)
		_pier(Vector3(x+edge*1.73,0,-7.52),0.16)
		# Converging ribs rise from the springing line.
		for depth: float in [-5.93,-7.52]:
			var last := Vector3(x+edge*1.70,3.98,depth)
			for i: int in range(1,13):
				var t := float(i)/12.0
				var pt := Vector3(x+edge*1.70*(1.0-t*t),3.98+2.28*t,depth)
				_beam(self,last,pt,0.24,stone)
				last = pt
	_box(self,Vector3(3.8,1.1,3.45),Vector3(x,0.55,-7.68),stone)
	for i: int in range(9):
		var pt := Vector3(x+(i-4)*0.399,1.61,-6.4)
		_cylinder(self,0.055,0.09,1.02,pt,bronze,8)
		_sphere(self,pt+Vector3.UP*0.51,Vector3(0.154,0.154,0.154),bronze)
	_box(self,Vector3(3.56,0.1,0.14),Vector3(x,2.0,-6.4),bronze)

func _standard(side: float) -> void:
	# Folded cloth, with the emblem above a cut hem. No HUD inside this crop.
	var cloth_map := approved_art.get_region(Rect2i(1109,66,85,94))
	cloth_map.generate_mipmaps()
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D standard_map : source_color, filter_linear_mipmap;
void fragment(){
	vec3 ink = texture(standard_map,UV).rgb;
	float fold = 0.74+0.21*sin(UV.x*29.0)+0.08*sin(UV.x*49.0);
	ALBEDO=ink*fold*vec3(0.85,0.53,0.47);
}
"""
	var weave := ShaderMaterial.new()
	weave.shader = shader
	weave.set_shader_parameter("standard_map",ImageTexture.create_from_image(cloth_map))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in range(33):
		var u := i/32.0
		var fold := 0.043*sin(29*u)+0.019*cos(49*u)
		for j: int in range(3):
			var v := float(j) * 0.5
			var hem := 0.51*absf(2*u-1)+0.077*sin(98*u)
			st.set_uv(Vector2(u,clampf(v*1.48-0.41,0.01,0.99)))
			st.add_vertex(Vector3(side*(4.38+u*1.32),5.25-v*3.35+hem*v*v,-3.45+fold))
			if i>0 and j>0:
				var k := i*3+j
				for index: int in [k-4,k-3,k,k-4,k,k-1]:
					st.add_index(index)
	st.generate_normals()
	_mesh(self,st.commit(),Vector3.ZERO,weave)
	_beam(self,Vector3(side*4.21,5.25,-3.45),Vector3(side*6.05,5.25,-3.45),0.09,bronze)

func _build_throne() -> void:
	# Dark oak high back. Keep the silhouette free of bright finials.
	_box(self,Vector3(2.60,3.5,0.35),Vector3(0,2.35,-3.87),wood)
	_sphere(self,Vector3(0,3.18,-3.63),Vector3(2.13,2.1,0.30),leather)
	for side: float in [-1.0,1.0]:
		_cylinder(self,0.105,0.15,3.49,Vector3(side*1.27,2.33,-3.73),wood,12)
		_cylinder(self,0.148,0.15,0.054,Vector3(side*1.27,4.04,-3.73),bronze,12)

func _candle(pos: Vector3, height: float, with_light: bool) -> void:
	super._candle(pos,height,with_light)
	var flame := flames.back() as MeshInstance3D
	if wick_shader == null:
		wick_shader = Shader.new()
		wick_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled;
varying float h;
void vertex(){
	h=VERTEX.y+0.5;
	VERTEX.xz*=1.27-h;
	VERTEX.x+=0.13*h*h;
}
void fragment(){
	ALBEDO=mix(vec3(1.0,0.84,0.43),vec3(1.0,0.185,0.021),smoothstep(0.20,0.92,h));
}
"""
	var fire := ShaderMaterial.new()
	fire.shader = wick_shader
	flame.material_override = fire
	var halo := _make_candle_halo(flame.position)
	if flames.size() == 1:
		# Compatibility blend_add sums RGB. Bake the entire falloff into
		# the color so every border texel contributes exactly zero.
		halo_shader.code = """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
void vertex(){
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
	vec2 p=(UV-vec2(0.5))*2.0;
	float d=dot(p,p);
	float fade=(0.46*exp(-16.0*d)+0.10*exp(-4.0*d))*(1.0-smoothstep(0.48,0.98,d));
	ALBEDO=vec3(1.0,0.29,0.045)*fade;
	ALPHA=1.0;
}
"""
	(halo.mesh as QuadMesh).size = Vector2(1.08,1.08)

func _build_table() -> void:
	# Retain the raised inlays. Vary only the leather under them.
	var previous := leather
	leather = _surface(Color("331919"),0.03,0.71,3)
	super._build_table()
	leather = previous

# The preview reads the canonical two event resources. It never consumes
# a run offer or writes to the campaign save slot.
var offers: Array[RunCardData] = [
	preload("res://resources/cards/lost_purse.tres"),
	preload("res://resources/cards/rattling_bridge.tres")
]

func _build_overlay() -> void:
	super._build_overlay()
	inspect_copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspect_copy.add_theme_font_size_override("font_size", 20)
	inspect_copy.position = Vector2(24,124)
	inspect_copy.size = Vector2(372,132)

func _inspect_card(index: int) -> void:
	super._inspect_card(index)
	if inspected >= 0:
		inspect_copy.text = offers[inspected].card_text

func _update_status() -> void:
	if selected < 0:
		voice_label.text = "ВОЛШЕБНИК   |   Выбери одну карту — другую сброшу."
		status.text = "ЛКМ / 1–2 — выбор  ·  ПКМ — читать / тянуть камеру"
	else:
		voice_label.text = "ВОЛШЕБНИК   |   " + offers[selected].wizard_line
		status.text = "ПКМ — прочитать карту  ·  R — раздать заново"
