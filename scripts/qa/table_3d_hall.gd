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

# The carved wing wraps a recessed, padded hide. The narrow rail and its
# inlay follow the same line so there is no light leaking through the crest.
func _seat_return(seat: SeatMesh, side: float) -> void:
	var previous := Vector3.ZERO
	var seam := Vector3.ZERO
	for i in range(17):
		var t := i/16.0
		var edge := Vector3(side*(1.69+0.555*t),4.124-0.66*t+0.073*sin(TAU*t),-3.754)
		var border := edge+Vector3(0,-0.09,0.072)
		var bottom := 1.93
		var low := Vector3(border.x,bottom,border.z)
		if i>0:
			var inner := Vector3(previous.x,bottom,previous.z)
			var outer := Vector3(edge.x,bottom,edge.z)
			seat.face(inner,outer,edge,previous,0,0.83)
			seat.face(previous,edge,edge+Vector3.FORWARD*0.16,previous+Vector3.FORWARD*0.16,0,1.17)
			seat.rod(previous,edge,0.072,0,1.24)
			seat.rod(previous+Vector3.BACK*0.069,edge+Vector3.BACK*0.069,0.016,2,1.14)
			seat.rod(seam,border,0.029,0,1.63)
			# Recess the edges under the moulding. Keep the leather grain
			# continuous across strips, including below the dealer's elbows.
			seat.face(Vector3(seam.x,bottom,seam.z),low,border,seam,1,1.42)
		previous = edge
		seam = border
	var stile := Vector3(2.229*side,1.91,-3.701)
	seat.shaft(stile,0.071,0.061,1.574,0,1.36,8)
	for y: float in [3.24,3.42]:
		seat.shaft(Vector3(stile.x,y,stile.z),0.071,0.069,0.042,2,1.15,8)
	# A descending carved leaf under each scroll.
	for s: float in [-1.0,1.0]:
		var start := Vector3(side*2.018,3.675,-3.668)
		var rib := start
		for j in range(1,11):
			var u := float(j)/10.0
			var tip := start+Vector3(s*0.116*sin(PI*u),-0.421*u+0.043*sin(TAU*u),0.009*sin(PI*u))
			seat.rod(rib,tip,0.024,0,1.72)
			rib = tip
	_seat_seal(seat,Vector3(side*2.018,3.465,-3.646),0.069,0.14)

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

func _seat_wing(seat: SeatMesh, side: float) -> void:
	var post := Vector3(side*1.70,0,-3.78)
	seat.shaft(post+Vector3.UP*0.60,0.136,0.143,3.57,0,0.98,10)
	for row: Vector4 in [Vector4(4.045,0.144,0.183,0.075),Vector4(4.12,0.183,0.183,0.048),
			Vector4(4.168,0.183,0.101,0.073),Vector4(4.241,0.101,0.164,0.108),
			Vector4(4.349,0.164,0.078,0.12),Vector4(4.469,0.078,0.008,0.119)]:
		seat.shaft(post+Vector3.UP*row.x,row.y,row.z,row.w,0,1.33,8)
	for row: Vector3 in [Vector3(3.09,0.159,0.048),Vector3(3.174,0.156,0.025),
			Vector3(4.022,0.158,0.036),Vector3(4.123,0.191,0.039),Vector3(4.225,0.121,0.04)]:
		seat.shaft(post+Vector3.UP*row.x,row.y,row.y,row.z,2,1.08,10)
	# Broad, fluted stiles with a dark recess between the reeds.
	for k in range(-1,2):
		var radial := Vector3.BACK.rotated(Vector3.UP,k*0.69)
		var toe := post+Vector3.UP*3.184+radial*0.126
		seat.rod(toe,toe+Vector3.UP*0.707,0.035,0,1.62)
		_seat_leaf(seat,post+Vector3.UP*3.76,radial,0.264,0.131)
	for k in [-2,-1,1,2]:
		_seat_leaf(seat,post+Vector3.UP*4.244,Vector3.BACK.rotated(Vector3.UP,k*0.82),0.215,0.134)
	_seat_seal(seat,post+Vector3(0,4.36,0.168),0.138,0.222)
	for x: float in [1.023,1.118,1.555]:
		seat.block(Vector3(side*x,3.20,-3.698),Vector3(0.052,1.26 if x<1.20 else 1.66,0.088),0,1.52)
	var last := Vector3(side*0.76,3.74,-3.75)
	for k in range(1,15):
		var t := float(k)/14.0
		var end := Vector3(side*(0.76+0.94*t),3.74+0.39*t*t*(3.0-2.0*t)+0.044*sin(TAU*t),-3.75)
		seat.face(Vector3(last.x,3.71,last.z),Vector3(end.x,3.71,end.z),end,last,0)
		seat.rod(last,end,0.076,0,1.42)
		var lip := Vector3(0,-0.026,0.072)
		seat.rod(last+lip,end+lip,0.016,2,1.11)
		last = end
	var base := Vector3(side*1.335,3.60,-3.728)
	seat.block(base-Vector3.UP*0.23,Vector3(0.408,0.83,0.048),3)
	for s: float in [-1.0,1.0]:
		var a := base+Vector3(s*0.186,-0.65,0.044)
		for k in range(10):
			var t := k/9.0
			var b := base+Vector3(s*0.186*(1.0-t*t),0.316*t,0.044)
			seat.rod(a,b,0.038,0,1.64)
			seat.rod(a+Vector3.BACK*0.037,b+Vector3.BACK*0.037,0.012,2,0.93)
			a = b
		_seat_leaf(seat,base+Vector3(0,-0.18,0.015),Vector3.BACK.rotated(Vector3.UP,s*0.83),0.251,0.083)
	_seat_seal(seat,base+Vector3(0,0.045,0.128),0.082,0.159)

func _seat_leaf(seat: SeatMesh, at: Vector3, radial: Vector3, height: float, foot: float) -> void:
	var across := radial.cross(Vector3.UP)
	for side: float in [-1.0,1.0]:
		var root := at+radial*foot
		var outer := root
		for row: Vector3 in [Vector3(0.27,0.79,0.033),Vector3(0.58,1.0,0.065),
				Vector3(0.79,0.47,0.070),Vector3(1.0,0.0,0.017)]:
			var mid := at+Vector3.UP*(height*row.x)+radial*(foot+row.z)
			var tip := mid+across*(side*0.063*row.y)-radial*0.027*row.y
			seat.face(root,mid,tip,outer,0,1.26+side*0.26)
			if side>0.0:
				seat.rod(root,mid,0.011,2,1.09)
			root=mid
			outer=tip

# UV2 selects oak, pressed leather, aged bronze, blind lancet or garnet.
# Match the warm cabinet and the colder chapel, preserving a dark centre.
const STALL_FINISH := """
shader_type spatial;
render_mode cull_disabled, unshaded;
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
	vec2 panel=vec2(x-2.016,oak_p.y-3.18)*vec2(2.7,2.01);
	vec2 q=abs(fract(vec2(panel.x+panel.y,panel.x-panel.y)+0.5)-0.5);
	float tuft=smoothstep(0.00,0.23,min(q.x,q.y));
	float seam=1.0-smoothstep(0.035,0.115,length(q));
	float wear=0.5+0.5*sin(bands*0.51+sin(oak_p.y*25.0));
	if(UV2.x>0.5 && UV2.x<1.5){
		float lip=smoothstep(1.832,1.918,x)*(1.0-smoothstep(2.09,2.19,x));
		dye=vec3(0.313,0.064,0.068)*(0.66+0.55*tuft-0.29*seam)*(0.61+0.39*lip);
		dye+=vec3(0.055,0.022,0.018)*wear*tuft;
	}
	if(UV2.x>1.5){dye=mix(vec3(0.46,0.254,0.11),vec3(0.66,0.453,0.236),wear);}
	if(UV2.x>2.5){dye=vec3(0.087,0.044,0.046);}
	if(UV2.x>3.5){dye=vec3(0.69,0.084,0.057)*(0.83+0.37*n.x-0.21*n.y);}
	float bevel=0.42+0.40*max(0.0,n.y)+0.32*n.z;
	float warm=max(0.0,dot(n,normalize(vec3(-0.89,0.36,0.32))));
	float cool=max(0.0,dot(n,normalize(vec3(0.78,0.54,0.33))));
	vec3 lit=dye*bevel+vec3(0.252,0.124,0.046)*pow(warm,4.0)+vec3(0.121,0.169,0.255)*pow(cool,4.0);
	float relief=1.0-smoothstep(0.006,0.043,abs(oak_p.y-4.115));
	float metal=step(1.5,UV2.x)*(1.0-step(2.5,UV2.x));
	vec3 view=normalize(mat3(INV_VIEW_MATRIX)*VIEW);
	vec3 ray=reflect(-view,n);
	float wax=pow(max(0.0,dot(ray,normalize(vec3(-0.81,0.34,0.62)))),11.0);
	float sky=pow(max(0.0,dot(ray,normalize(vec3(0.72,0.66,0.37)))),9.0);
	lit*=1.0-0.38*relief*(1.0-metal);
	lit+=(vec3(0.41,0.184,0.067)*wax+vec3(0.157,0.23,0.32)*sky)*(0.19+0.73*metal+0.52*step(3.5,UV2.x));
	// Shade behind the robe. Reserve highlights for the exposed edges.
	float openness=smoothstep(0.82,1.74,x);
	float height=smoothstep(2.78,4.08,oak_p.y);
	lit*=incident*UV2.y*(0.42+0.58*openness)*(0.43+0.57*height);
	lit*=1.0-0.22*(1.0-metal)*(1.0-smoothstep(0.145,0.235,abs(x-1.7)));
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
