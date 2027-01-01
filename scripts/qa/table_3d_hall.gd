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

func _skyline(side: float, city: Image) -> void:
	var paint := _mat(Color.WHITE)
	paint.albedo_texture = ImageTexture.create_from_image(city)
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = Color("a7b4d3") if side > 0 else Color("8294ae")
	var plane := QuadMesh.new()
	plane.size = Vector2(5.18,5.92)
	var skyline := _mesh(self,plane,Vector3(side*4.84,3.66,-9.65),paint)
	skyline.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _balustrade(x: float) -> void:
	_box(self,Vector3(3.8,1.1,3.45),Vector3(x,0.55,-7.68),stone)
	for i: int in range(9):
		var pt := Vector3(x+(i-4)*0.399,1.61,-6.4)
		_cylinder(self,0.055,0.09,1.02,pt,bronze,8)
		_sphere(self,pt+Vector3.UP*0.51,Vector3(0.154,0.154,0.154),bronze)
	_box(self,Vector3(3.56,0.1,0.14),Vector3(x,2.0,-6.4),bronze)

func _bay(side: float) -> void:
	var x := side*(4.0+bay_offset)
	# The crop ends before the banner and starts beyond the HUD's right edge.
	var rect := Rect2i(958, 0, 115, 245) if side > 0 else Rect2i(958, 22, 102, 221)
	var city := approved_art.get_region(rect)
	if side < 0:
		city.flip_x()
	city.generate_mipmaps()
	_skyline(side, city)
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
	_balustrade(x)

# The right standard in D416 has no logo over its upper point. The crop
# starts below the Squad button and includes the full lower point.
const STANDARD_RECT := Rect2i(1106,65,88,108)
var _standard_map: ImageTexture

func _standard_texture() -> ImageTexture:
	if _standard_map == null and approved_art != null:
		var cloth_map := approved_art.get_region(STANDARD_RECT)
		cloth_map.generate_mipmaps()
		_standard_map = ImageTexture.create_from_image(cloth_map)
	return _standard_map

func _standard(side: float) -> void:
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
	weave.set_shader_parameter("standard_map",_standard_texture())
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

const SeatMesh := preload("res://scripts/qa/table_3d_stonework.gd")

# Both acts use the same frame, post positions, cap height and depth.
# The hall has a gilded face and leatherwork within the travelling silhouette.
func _build_throne() -> void:
	add_child(_seat_mesh(false))

func _seat_mesh(road: bool) -> SeatMesh:
	var seat := SeatMesh.new()
	seat.name = "RoadChair" if road else "DealersStall"
	seat.begin()
	seat.block(Vector3(0,2.0,-3.92),Vector3(2.86,2.52,0.20),0)
	seat.block(Vector3(0,2.15,-3.78),Vector3(2.48,2.06,0.10),1)
	seat.block(Vector3(0,3.27,-3.89),Vector3(2.86,0.15,0.26),0,1.23)
	seat.rod(Vector3(-1.43,3.31,-3.76),Vector3(1.43,3.31,-3.76),0.048,0,1.66)
	for side: float in [-1.0,1.0]:
		var post := Vector3(side*1.43,0.05,-3.81)
		seat.shaft(post,0.123,0.148,3.31,0,1.28,8)
		for y: float in [3.06,3.28]:
			seat.shaft(Vector3(post.x,y,post.z),0.149,0.15,0.042,2,1.25,8)
		seat.shaft(Vector3(post.x,3.36,post.z),0.148,0.111,0.081,0,1.52,8)
		seat.shaft(Vector3(post.x,3.441,post.z),0.111,0.005,0.086,2,0.96,8)
		if road:
			_seat_seal(seat,Vector3(post.x,3.269,-3.652),0.122,0.21)
		else:
			_castle_inlay(seat,side)
	if not road:
		_castle_hide(seat)
	seat.brush.index()
	seat.seal(STALL_FINISH)

	if not road:
		seat.finish.set_shader_parameter("gilded",true)
	return seat

# The crest is visible for only a few pixels above the collar. Seat the
# stone high and outboard, inside the same rim and tip as the travel cap.
func _castle_inlay(seat: SeatMesh, side: float) -> void:
	var x := side*1.43
	_seat_seal(seat,Vector3(x+side*0.027,3.339,-3.652),0.122,0.179)
	# Paired gilded leaves wrap the neck of the ferrule.
	for edge: float in [-1.0,1.0]:
		var foot := Vector3(x,3.055,-3.661)
		var ridge := foot
		var lip := foot
		for row: Vector3 in [Vector3(0.051,0.055,0.026),Vector3(0.097,0.131,0.037),
				Vector3(0.122,0.181,0.023),Vector3(0.119,0.243,0.0)]:
			var tip := foot+Vector3(edge*row.x,row.y,0.041)
			var outer := tip+Vector3(edge*row.z,0.016,-0.035)
			seat.face(ridge,tip,outer,lip,2,1.14)
			seat.face(ridge,tip,tip+Vector3.FORWARD*0.108,ridge+Vector3.FORWARD*0.108,0,1.15)
			ridge=tip
			lip=outer
		# Stop the fillet below the ferrule. The visible strips behind
		# the elbows are recessed burgundy leather with a thin gilt edge.
		var seam := Vector3(x+edge*0.078,1.12,-3.693)
		seat.rod(seam,seam+Vector3.UP*1.944,0.014,2,0.86)
	seat.block(Vector3(x,2.084,-3.674),Vector3(0.139,1.932,0.046),1,1.35)
	for y: float in [1.45,2.08,2.71]:
		_seat_stud(seat,Vector3(x,y,-3.654),0.033)

func _seat_stud(seat: SeatMesh, at: Vector3, radius: float) -> void:
	var previous := at+Vector3.RIGHT*radius
	var crown := at+Vector3.BACK*radius*0.74
	for i in range(1,9):
		var next := at+Vector3.RIGHT.rotated(Vector3.BACK,TAU*i/8.0)*radius
		seat.face(previous,next,crown,crown,2,1.16)
		previous=next

# The same diamond pitch is used for the pressed hide and its fasteners.
func _castle_hide(seat: SeatMesh) -> void:
	for row in range(-5,6):
		for column in range(-3,4):
			if (column+row)%2 != 0:
				continue
			var base := Vector3(column*0.312,2.12+row*0.188,-3.734)
			_seat_stud(seat,base,0.027)
	for side: float in [-1.0,1.0]:
		var corner := Vector3(side*1.24,0.98,-3.736)
		seat.rod(corner,corner+Vector3.UP*2.226,0.039,0,1.43)
		seat.rod(corner+Vector3.BACK*0.039,corner+Vector3(0,2.226,0.039),0.012,2,1.11)
		# Swept double bead under the top rail, pinned to the two posts.
		var last := Vector3(0,3.079,-3.696)
		for i in range(1,19):
			var u := i/18.0
			var p := Vector3(side*1.37*u,3.079+0.189*smoothstep(0.0,1.0,u)+0.022*sin(u*TAU),-3.696)
			seat.rod(last,p,0.043,0,1.24)
			var lip := Vector3(0,0.014,0.044)
			seat.rod(last+lip,p+lip,0.014,2,1.22)
			last=p

# Stepped lozenge in a tarnished bezel. Different facet angles catch
# the two windows without an emissive material or a separate light.
func _seat_seal(seat: SeatMesh, center: Vector3, w: float, h: float) -> void:
	var points := [Vector3.UP*h,Vector3.RIGHT*w,Vector3.DOWN*h,Vector3.LEFT*w]
	var peak := center+Vector3.BACK*w*0.66
	for i in 4:
		var a: Vector3 = points[i]
		var b: Vector3 = points[(i+1)%4]
		var rim := center+Vector3.BACK*w*0.25
		var stone := center+Vector3.BACK*w*0.17
		seat.face(center+a+Vector3.FORWARD*0.15,center+b+Vector3.FORWARD*0.15,center+b,center+a,0,0.66)
		seat.face(center+a,center+b,rim+b*0.80,rim+a*0.80,2,1.26)
		seat.face(rim+a*0.80,rim+b*0.80,stone+b*0.58,stone+a*0.58,2,0.69)
		seat.face(stone+a*0.58,stone+b*0.58,peak,peak,4,1.18 if i==3 else 0.92)

# UV2 selects oak, pressed leather, bronze (2) and garnet (4).
# Match the warm cabinet and the colder chapel, preserving a dark centre.
const STALL_FINISH := """
shader_type spatial;
render_mode cull_disabled, unshaded;
uniform bool gilded = false;
uniform vec3 incident = vec3(1.0);
varying vec3 oak_p;
void vertex(){oak_p=VERTEX;}
void fragment(){
	vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	if(n.z<0.0){n=-n;}
	float x=abs(oak_p.x);
	float a=oak_p.x*46.0+3.1*sin(oak_p.y*2.3+oak_p.x*8.0)+24.0*oak_p.z;
	// Quarter-sawn oak with shorter pores on the exposed end grain.
	float bands=a+0.41*sin(4.9*oak_p.y+7.7*x)+0.23*sin(3.7*a);
	float pore=sin(5.1*bands+sin(oak_p.y*41.0))*(1.0-smoothstep(0.29,0.82,fwidth(bands)));
	float timber=0.86+0.14*sin(bands)+0.067*cos(2.4*bands)+0.092*pore;
	vec3 dye=vec3(0.245,0.127,0.082)*timber;
	// Soft diamond tufting. The creases deepen where four folds meet.
	vec2 panel = gilded ? vec2(x/0.624,(oak_p.y-2.12)/0.376) : vec2(x-2.016,oak_p.y-3.18)*vec2(2.7,2.01);
	vec2 q=abs(fract(vec2(panel.x+panel.y,panel.x-panel.y)+0.5)-0.5);
	float tuft=smoothstep(0.00,0.23,min(q.x,q.y));
	float seam=1.0-smoothstep(0.035,0.115,length(q));
	float wear=0.5+0.5*sin(bands*0.51+sin(oak_p.y*25.0));
	if(UV2.x>0.5 && UV2.x<1.5){
		float lip=gilded ? 1.0-smoothstep(1.12,1.35,x) : 0.0;
		dye=vec3(0.313,0.064,0.068)*(0.66+0.55*tuft-0.29*seam)*(0.61+0.39*lip);
		dye+=vec3(0.055,0.022,0.018)*wear*tuft;
	}
	if(UV2.x>1.5){dye=mix(vec3(0.46,0.254,0.11),vec3(0.66,0.453,0.236),wear);}
	if(UV2.x>3.5){dye=vec3(0.69,0.084,0.057)*(0.83+0.37*n.x-0.21*n.y);}
	float bevel=0.42+0.40*max(0.0,n.y)+0.32*n.z;
	float warm=max(0.0,dot(n,normalize(vec3(-0.89,0.36,0.32))));
	float cool=max(0.0,dot(n,normalize(vec3(0.78,0.54,0.33))));
	vec3 lit=dye*bevel+vec3(0.252,0.124,0.046)*pow(warm,4.0)+vec3(0.121,0.169,0.255)*pow(cool,4.0);
	float gem=step(3.5,UV2.x);
	float metal=step(1.5,UV2.x)*(1.0-step(2.5,UV2.x));
	vec3 view=normalize(mat3(INV_VIEW_MATRIX)*VIEW);
	vec3 ray=reflect(-view,n);
	float wax=pow(max(0.0,dot(ray,normalize(vec3(-0.81,0.34,0.62)))),11.0);
	float sky=pow(max(0.0,dot(ray,normalize(vec3(0.72,0.66,0.37)))),9.0);
	if(gilded){
		// Warm leaf gold at the worn edges, dark bronze in the recess.
		lit+=metal*vec3(0.223,0.145,0.048)*(0.48+0.52*wear);
		lit+=gem*vec3(0.24,0.041,0.054)*(0.8-0.63*n.y);
	}
	lit+=(vec3(0.41,0.184,0.067)*wax+vec3(0.157,0.23,0.32)*sky)*(0.19+0.73*metal+0.52*gem);
	// Shade behind the robe. Reserve highlights for the exposed edges.
	float openness=smoothstep(0.82,1.74,x);
	float height=smoothstep(2.78,4.08,oak_p.y);
	lit*=incident*UV2.y*(0.42+0.58*openness)*(0.43+0.57*height);
	lit*=1.0-0.22*(1.0-metal)*(1.0-smoothstep(0.145,0.235,abs(x-1.7)));
	if(gilded){
		float crest=smoothstep(2.94,3.31,oak_p.y);
		float panel_light=1.0-smoothstep(0.84,1.32,x);
		lit*=1.0+1.18*panel_light;
		lit*=1.0+0.36*(1.0-crest)+crest*(0.45+0.57*metal+0.62*gem);
	}
	lit=min(lit,vec3(0.88,0.75,0.60));
	ALBEDO=OUTPUT_IS_SRGB ? lit : pow(lit,vec3(2.2));
}
"""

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
