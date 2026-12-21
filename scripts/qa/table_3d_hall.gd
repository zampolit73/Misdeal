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

# The centre rail dips behind the neck. The pair of carved wings frame
# the moving hood without changing camera limits or adding a light.
func _build_throne() -> void:
	var seat := SeatMesh.new()
	seat.name = "DealersStall"
	seat.begin()
	seat.block(Vector3(0,2.15,-3.91),Vector3(3.42,3.12,0.32),0)
	seat.block(Vector3(0,2.49,-3.70),Vector3(2.02,2.38,0.15),1)
	for side: float in [-1.0,1.0]:
		_seat_wing(seat,side)
		_seat_return(seat,side)
	seat.brush.index()
	seat.seal(STALL_FINISH)
	add_child(seat)

# Outboard lancets sit below the old finials and leave the hood clear.
# Batch with the original stall so the extra carving costs no draw call.
func _seat_return(seat: SeatMesh, side: float) -> void:
	var foot := Vector3(side*1.974,3.035,-3.842)
	seat.block(foot,Vector3(0.386,1.34,0.153),0,1.1)
	seat.block(foot+Vector3.BACK*0.086,Vector3(0.309,1.27,0.034),1,1.38)
	seat.shaft(foot+Vector3(0.173*side,-0.68,0.062),0.056,0.039,1.38,0,1.42,8)
	var crest := foot+Vector3(-0.091*side,0.991,0.104)
	for edge: float in [-1.0,1.0]:
		var last := foot+Vector3(edge*0.154,-0.46,0.124)
		for step_index: int in range(9):
			var t := step_index/8.0
			var tip := foot+Vector3(edge*0.154*(1.0-t*t)-0.091*side*t*t,0.48+0.511*t,0.124)
			seat.rod(last,tip,0.036,0,1.52)
			seat.rod(last+Vector3.BACK*0.035,tip+Vector3.BACK*0.035,0.011,2,1.22)
			last=tip
	seat.rod(crest,Vector3(side*1.72,4.16,-3.76),0.052,0,1.32)
	seat.hoop(foot+Vector3(0,0.469,0.131),0.097,0.016,2,1.26)
	for i: int in range(4):
		var pin := foot+Vector3(0,0.253-i*0.159,0.129)
		seat.rod(pin,pin+Vector3.BACK*0.023,0.024,2,1.14)

func _seat_wing(seat: SeatMesh, side: float) -> void:
	# Raised tracery, recessed panel and ogee crest. Use real profile
	# depth so the inset remains legible from either inspection angle.
	var post := Vector3(side*1.70,0,-3.78)
	seat.shaft(post+Vector3.UP*0.60,0.126,0.115,3.57,0,0.93,10)
	for row: Vector4 in [Vector4(4.12,0.12,0.16,0.055),Vector4(4.175,0.16,0.16,0.046),
			Vector4(4.221,0.155,0.079,0.09),Vector4(4.311,0.079,0.128,0.11),
			Vector4(4.421,0.128,0.045,0.106),Vector4(4.527,0.045,0.006,0.049)]:
		seat.shaft(post+Vector3.UP*row.x,row.y,row.z,row.w,0,1.14,8)
	for y: float in [3.08,3.14,4.11,4.202,4.305]:
		var radius := 0.163 if y==4.202 else (0.095 if y>4.25 else 0.128)
		seat.shaft(post+Vector3.UP*y,radius,radius,0.025,2,0.85)
	# Canted reeds on the stiles end in hand-cut leaves below the cap.
	# Their raised midribs are bronze only on the outward-facing tips.
	for k in range(-2,3):
		var radial := Vector3.BACK.rotated(Vector3.UP,k*0.61)
		var toe := post+Vector3.UP*3.15+radial*0.118
		seat.rod(toe,toe+Vector3.UP*0.77,0.018,0,1.47)
		seat.rod(toe+radial*0.017,toe+Vector3.UP*0.707+radial*0.017,0.005,2,0.67)
		_seat_leaf(seat,post+Vector3.UP*3.86,radial,0.25,0.119)
	for k in range(8):
		_seat_leaf(seat,post+Vector3.UP*4.307,Vector3.BACK.rotated(Vector3.UP,k*TAU/8.0),0.231,0.086)
	seat.shaft(post+Vector3.UP*4.531,0.052,0.012,0.058,2,1.09,8)
	for x: float in [1.023,1.118,1.555]:
		seat.block(Vector3(side*x,3.20,-3.698),Vector3(0.052,1.26 if x<1.20 else 1.66,0.088),0,1.52)
	var last := Vector3(side*0.76,3.74,-3.75)
	for k in range(1,21):
		var t := float(k)/20.0
		var end := Vector3(side*(0.76+0.94*t),3.74+0.39*t*t*(3.0-2.0*t)+0.044*sin(TAU*t),-3.75)
		seat.face(Vector3(last.x,3.71,last.z),Vector3(end.x,3.71,end.z),end,last,0)
		seat.rod(last,end,0.068,0,1.42)
		var lip := Vector3(0,-0.026,0.064)
		seat.rod(last+lip,end+lip,0.012,2,0.89)
		last = end
	var base := Vector3(side*1.335,3.60,-3.728)
	seat.block(base-Vector3.UP*0.23,Vector3(0.408,0.83,0.048),3)
	for s: float in [-1.0,1.0]:
		var a := base+Vector3(s*0.186,-0.65,0.044)
		for k in range(13):
			var t := k/12.0
			var b := base+Vector3(s*0.186*(1.0-t*t),0.316*t,0.044)
			seat.rod(a,b,0.029,0,1.64)
			seat.rod(a+Vector3.BACK*0.029,b+Vector3.BACK*0.029,0.008,2,0.78)
			a = b
		var tip := base+Vector3(0,0.209,0.043)
		var flank := base+Vector3(s*0.112,-0.016,0.043)
		seat.rod(tip,flank,0.016,2,0.83)
		seat.rod(flank,base+Vector3(0,-0.274,0.043),0.016,2,0.80)
	seat.hoop(base+Vector3(0,-0.016,0.044),0.068,0.013,2,1.05)
	for k in range(9):
		seat.shaft(Vector3(side*0.963,3.56-k*0.127,-3.621),0.023,0.021,0.035,2,0.66,6)

func _seat_leaf(seat: SeatMesh, at: Vector3, radial: Vector3, height: float, foot: float) -> void:
	var across := radial.cross(Vector3.UP)
	for side: float in [-1.0,1.0]:
		var root := at+radial*foot
		var outer := root
		for row: Vector3 in [Vector3(0.27,0.79,0.033),Vector3(0.58,1.0,0.065),
				Vector3(0.79,0.47,0.070),Vector3(1.0,0.0,0.017)]:
			var mid := at+Vector3.UP*(height*row.x)+radial*(foot+row.z)
			var tip := mid+across*(side*0.052*row.y)-radial*0.027*row.y
			seat.face(root,mid,tip,outer,0,1.26+side*0.26)
			if side>0.0:
				seat.rod(root,mid,0.007,2,0.89)
			root=mid
			outer=tip

# UV2 selects oak, pressed leather, aged bronze or the blind lancet.
# Match the warm cabinet and the colder chapel, preserving a dark centre.
const STALL_FINISH := """
shader_type spatial;
render_mode cull_disabled, unshaded;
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
	float timber=0.83+0.12*sin(bands)+0.076*cos(2.4*bands)+0.078*pore;
	vec3 dye=vec3(0.225,0.125,0.082)*timber;
	if(UV2.x>0.5){dye=vec3(0.221,0.057,0.054)*(0.91+0.09*sin(43.0*oak_p.y));}
	if(UV2.x>1.5){dye=vec3(0.59,0.375,0.162)*(0.86+0.14*cos(a));}
	if(UV2.x>2.5){dye=vec3(0.104,0.055,0.049);}
	if(UV2.x>0.5 && UV2.x<1.5 && x>1.79){
		vec2 quilt=fract(vec2(oak_p.y+oak_p.x,oak_p.y-oak_p.x)*3.13);
		float welt=min(min(quilt.x,quilt.y),min(1.0-quilt.x,1.0-quilt.y));
		dye*=0.63+0.68*smoothstep(0.01,0.21,welt);
	}
	float bevel=0.42+0.40*max(0.0,n.y)+0.32*n.z;
	float warm=max(0.0,dot(n,normalize(vec3(-0.89,0.36,0.32))));
	float cool=max(0.0,dot(n,normalize(vec3(0.78,0.54,0.33))));
	vec3 lit=dye*bevel+vec3(0.205,0.09,0.030)*pow(warm,4.0)+vec3(0.102,0.155,0.235)*pow(cool,4.0);
	float relief=1.0-smoothstep(0.006,0.043,abs(oak_p.y-4.115));
	float metal=step(1.5,UV2.x)*(1.0-step(2.5,UV2.x));
	vec3 view=normalize(mat3(INV_VIEW_MATRIX)*VIEW);
	vec3 ray=reflect(-view,n);
	float wax=pow(max(0.0,dot(ray,normalize(vec3(-0.81,0.34,0.62)))),11.0);
	float sky=pow(max(0.0,dot(ray,normalize(vec3(0.72,0.66,0.37)))),9.0);
	lit*=1.0-0.38*relief*(1.0-metal);
	lit+=(vec3(0.41,0.184,0.067)*wax+vec3(0.157,0.23,0.32)*sky)*(0.23+0.74*metal);
	lit*=UV2.y*(0.44+0.56*smoothstep(0.78,1.68,x))*(0.56+0.44*smoothstep(3.02,4.28,oak_p.y));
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
