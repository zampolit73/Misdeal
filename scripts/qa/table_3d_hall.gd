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
	_seat_pad(seat,road)
	seat.block(Vector3(0,3.27,-3.89),Vector3(2.86,0.15,0.26),0,1.23)
	seat.rod(Vector3(-1.43,3.31,-3.76),Vector3(1.43,3.31,-3.76),0.048,0,1.66)
	for side: float in [-1.0,1.0]:
		var post := Vector3(side*1.43,0.05,-3.81)
		seat.shaft(post,0.123,0.148,3.228,0,1.28,12)
		seat.shaft(Vector3(post.x,3.044,post.z),0.148,0.15,0.032,2,0.96,16)
		_turn_cap(seat,post,road)
		_rail_return(seat,post.x,road)
		if not road:
			_castle_inlay(seat,post.x)
	if not road:
		_castle_hide(seat)
	seat.brush.index()
	seat.seal(STALL_FINISH)
	seat.finish.set_shader_parameter("gilded",not road)
	return seat

# Each turning starts at the joint with the top rail. Sections are
# (height, radius, material of the band below, brightness).
func _turn_cap(seat: SeatMesh, post: Vector3, road: bool) -> void:
	var sections := PackedVector4Array([
		Vector4(3.278,0.148,0,1.0), Vector4(3.298,0.15,2,0.85),
		Vector4(3.34,0.15,2,1.04), Vector4(3.353,0.123,2,1.18)])
	if road:
		# A broad turned mushroom protects the exposed end grain.
		sections.append_array(PackedVector4Array([
			Vector4(3.368,0.096,0,0.77), Vector4(3.396,0.096,0,1.32),
			Vector4(3.42,0.131,0,1.08), Vector4(3.438,0.143,0,1.42),
			Vector4(3.471,0.143,0,1.57), Vector4(3.499,0.121,0,1.47),
			Vector4(3.518,0.073,0,1.28), Vector4(3.527,0,0,1.19)]))
	else:
		# A hollow neck, a narrow gilt fillet and a fluted oak crown.
		sections.append_array(PackedVector4Array([
			Vector4(3.363,0.089,0,0.74), Vector4(3.383,0.077,0,1.38),
			Vector4(3.393,0.101,2,1.09), Vector4(3.403,0.101,2,1.04),
			Vector4(3.425,0.129,0,1.28), Vector4(3.459,0.132,0,1.45),
			Vector4(3.491,0.104,0,1.52), Vector4(3.516,0.049,0,1.45),
			Vector4(3.527,0,0,1.26)]))
	const SIDES := 24
	var axis := Vector3(post.x,0,post.z)
	var previous := PackedVector3Array()
	for section in sections:
		var ring := PackedVector3Array()
		for i in SIDES:
			var flute := 0.018 if not road and i%2==1 and section.x>3.41 and section.x<3.51 else 0.0
			var arm := Vector3.BACK.rotated(Vector3.UP,TAU*i/SIDES)
			ring.append(axis+Vector3.UP*section.x+arm*(section.y-flute))
		if not previous.is_empty():
			for i in SIDES:
				var j := (i+1)%SIDES
				seat.face(previous[i],previous[j],ring[j],ring[i],int(section.z),section.w)
		previous = ring

# A rolled return on each upright supports the front of the rail. Its
# proudest edge retains the 1.1 depth, including on the simpler field seat.
func _rail_return(seat: SeatMesh, x: float, road: bool) -> void:
	var profile := PackedVector2Array([
		Vector2(3.056,-3.665), Vector2(3.109,-3.64), Vector2(3.16,-3.625),
		Vector2(3.20,-3.595), Vector2(3.222,-3.57148), Vector2(3.251,-3.57148),
		Vector2(3.273,-3.587), Vector2(3.282,-3.62), Vector2(3.292,-3.682)])
	var width := 0.085 if road else 0.106
	var ridge := PackedVector3Array()
	for p in profile:
		var strip := PackedVector3Array()
		for u: float in [-1.0,-0.86,-0.66,0.66,0.86,1.0]:
			var bevel := 0.032 if absf(u)>0.9 else (0.008 if absf(u)>0.8 else 0.0)
			strip.append(Vector3(x+u*width,p.x,p.y-bevel))
		if not ridge.is_empty():
			for i in 5:
				var rim := i==1 or i==3
				var kind := 2 if rim else 0
				seat.face(ridge[i],ridge[i+1],strip[i+1],strip[i],kind,0.91 if rim and road else 1.23)
			for edge in [0,5]:
				var a := ridge[edge]
				var b := strip[edge]
				seat.face(a,b,Vector3(b.x,b.y,-3.763),Vector3(a.x,a.y,-3.763),0,0.83)
		ridge=strip

func _castle_inlay(seat: SeatMesh, x: float) -> void:
	for edge: float in [-1.0,1.0]:
		# Stop the fillet below the ferrule. The visible strips behind
		# the elbows are recessed burgundy leather with a thin gilt edge.
		var seam := Vector3(x+edge*0.078,1.12,-3.693)
		seat.rod(seam,seam+Vector3.UP*1.944,0.014,2,0.86)
	seat.block(Vector3(x,2.084,-3.674),Vector3(0.139,1.932,0.046),1,1.35)
	for y: float in [1.45,2.08,2.71]:
		_seat_stud(seat,Vector3(x,y,-3.654),0.033)

func _seat_stud(seat: SeatMesh, at: Vector3, radius: float, kind := 2) -> void:
	var previous := at+Vector3.RIGHT*radius
	var crown := at+Vector3.BACK*radius*0.74
	for i in range(1,9):
		var next := at+Vector3.RIGHT.rotated(Vector3.BACK,TAU*i/8.0)*radius
		seat.face(previous,next,crown,crown,kind,1.16)
		previous=next

# The same diamond pitch is used for the pressed hide and its fasteners.
func _castle_hide(seat: SeatMesh) -> void:
	for row in range(-5,6):
		for column in range(-3,4):
			if (column+row)%2 != 0:
				continue
			var base := Vector3(column*0.312,2.12+row*0.188,-3.707)
			_seat_stud(seat,base,0.033,6)
	for side: float in [-1.0,1.0]:
		var corner := Vector3(side*1.24,0.98,-3.736)
		seat.rod(corner,corner+Vector3.UP*2.226,0.039,0,1.43)
		seat.rod(corner+Vector3.BACK*0.039,corner+Vector3(0,2.226,0.039),0.012,2,1.11)
		# Swept double bead under the top rail, pinned to the two posts.
		var last := Vector3(0,3.079,-3.696)
		for i in range(1,19):
			var u := i/18.0
			var p := Vector3(side*1.37*u,_rail_edge(u),-3.696)
			seat.rod(last,p,0.043,0,1.24)
			var lip := Vector3(0,0.014,0.044)
			seat.rod(last+lip,p+lip,0.014,2,1.22)
			last=p

# A shallow timber rebate closes the back. The face has its own continuous
# grid, with enough travel to compress without crossing the timber.
func _seat_pad(seat: SeatMesh, road: bool) -> void:
	seat.block(Vector3(0,2.15,-3.795),Vector3(2.48,2.06,0.074),0,0.74)
	const COLS := 48
	const ROWS := 36
	var origin := Vector3(-1.24,1.12,-3.723)
	var step_x := Vector3.RIGHT*(2.48/COLS)
	var step_y := Vector3.UP*(2.06/ROWS)
	for j in ROWS:
		for i in COLS:
			var p := origin+i*step_x+j*step_y
			seat.face(p,p+step_x,p+step_x+step_y,p+step_y,5)
	# Close the reveal along all four sides, including the top beneath
	# the swept bead. The edge of the cover is pinned in the vertex shader.
	for line in [[origin,step_x*COLS],[origin+step_x*COLS,step_y*ROWS],
			[origin+step_y*ROWS+step_x*COLS,-step_x*COLS],[origin+step_y*ROWS,-step_y*ROWS]]:
		var a: Vector3 = line[0]
		var b: Vector3 = a+line[1]
		seat.face(a,b,b+Vector3.FORWARD*0.05,a+Vector3.FORWARD*0.05,1)
	for side: float in [-1.0,1.0]:
		# The traveller's fastening straps share the grain of the saddle.
		if road:
			var edge := Vector3(side*1.145,2.15,-3.682)
			seat.block(edge,Vector3(0.145,2.075,0.045),1,1.07)
			for y: float in [1.27,2.91,3.106]:
				_seat_stud(seat,Vector3(edge.x,y,-3.663),0.039)
			for y: float in [2.94,3.061]:
				seat.block(Vector3(edge.x,y,-3.641),Vector3(0.194,0.024,0.025),2,1.03)
			for s: float in [-1.0,1.0]:
				seat.block(Vector3(edge.x+0.089*s,3.0,-3.641),Vector3(0.022,0.109,0.024),2,1.05)
			seat.rod(Vector3(side*1.263,1.12,-3.722),Vector3(side*1.263,3.203,-3.722),0.032,0,1.46)
		else:
			_carve_rail(seat,side)

# Keep the inlay on a continuous oak face between the moulding and the
# upholstered edge. Both follow the same sweep, including at the centre.
func _rail_edge(u: float) -> float:
	return 3.079+0.189*smoothstep(0.0,1.0,u)+0.022*sin(u*TAU)

func _sprig_y(x: float) -> float:
	return 3.163+0.138*x-0.021*x*x

func _carve_rail(seat: SeatMesh, side: float) -> void:
	var foot := Vector3(0,_rail_edge(0.0),-3.673)
	var top := Vector3(0,3.326,-3.673)
	var stem := Vector3(0,_sprig_y(0.0),-3.667)
	for i in range(1,19):
		var u := i/18.0
		var low := Vector3(side*1.37*u,_rail_edge(u),foot.z)
		var high := Vector3(low.x,top.y,top.z)
		seat.face(foot,low,high,top,0,0.96)
		seat.face(top,high,high+Vector3.FORWARD*0.10,top+Vector3.FORWARD*0.10,0,1.26)
		var x := 1.29*u
		var next := Vector3(side*x,_sprig_y(x),stem.z)
		var crest := Vector3(0,0.008,-0.004)
		seat.face(stem-crest,next-crest,next+crest,stem+crest,2,0.85)
		foot=low
		top=high
		stem=next
	# Low-relief leaves share the stem. Only their ridges catch the light.
	for leaf: Vector3 in [Vector3(0.02,0.31,0.086),Vector3(0.14,0.51,-0.031),
			Vector3(0.31,0.63,0.057),Vector3(0.51,0.89,-0.024),
			Vector3(0.70,1.02,0.034),Vector3(0.93,1.22,-0.014)]:
		var root := Vector3(side*leaf.x,_sprig_y(leaf.x),-3.668)
		var a := root
		var b := root
		var c := root
		for i in range(1,10):
			var t := i/9.0
			var x := lerpf(leaf.x,leaf.y,t)
			var y := _sprig_y(x)+leaf.z*sin(2.05*t)
			var swell := 0.0 if i==9 else sin(PI*t)
			var span := (0.011+0.18*absf(leaf.z))*swell
			var low := Vector3(side*x,y-span,-3.674)
			var ridge := Vector3(side*x,y,-3.674+0.015*swell)
			var high := Vector3(side*x,y+span,-3.674)
			if i==9:
				seat.face(a,low,b,b,2,0.63)
				seat.face(b,high,c,c,2,1.13)
			else:
				seat.face(a,low,ridge,b,2,0.63)
				seat.face(b,ridge,high,c,2,1.13)
			a=low
			b=ridge
			c=high

# UV2.x codes: oak 0, strap 1, trim 2, pad 5, moving stud 6.
# Single opaque pass. Preserve the existing window / canopy light inputs.
const STALL_FINISH := """
shader_type spatial;
render_mode cull_disabled, unshaded;
uniform bool gilded = false;
uniform vec3 incident = vec3(1.0);
uniform vec4 back_load = vec4(0.0);
uniform float hearth_wave = 1.0;
varying vec3 local_p;
varying float dent;
float pressure(vec2 p){
	vec2 d=(p-back_load.xy)*vec2(0.98,1.32);
	float rim=smoothstep(0.0,0.19,min(1.24-abs(p.x),1.03-abs(p.y-2.15)));
	return rim*back_load.z*exp(-1.65*dot(d,d));
}
vec2 diamonds(vec2 p){
	vec2 grid=(p-vec2(0.0,2.12))/vec2(0.624,0.376);
	return fract(vec2(grid.x+grid.y,grid.x-grid.y)+0.5)-0.5;
}
float loft(vec2 p){
	if(!gilded){
		vec2 q=abs(fract(p*vec2(2.0,1.36)+vec2(0.5,0.08))-0.5);
		return 0.36+0.57*smoothstep(0.0,0.38,q.x)+0.07*sin(p.y*12.0);
	}
	vec2 q=abs(diamonds(p));
	return sqrt(max(0.0,sin(q.x*3.141593)*sin(q.y*3.141593)));
}
void vertex(){
	local_p=VERTEX;
	dent=0.0;
	if(UV2.x>4.5){
		vec2 p=VERTEX.xy;
		dent=pressure(p);
		float edge=smoothstep(0.0,0.115,min(1.24-abs(p.x),1.03-abs(p.y-2.15)));
		// Buttons and skin travel together. The bolted rim stays fixed.
		if(UV2.x<5.5){VERTEX.z+=edge*0.039*loft(p)*(1.0-0.58*dent);}
		VERTEX.z-=0.029*dent;
	}
}
float hash21(vec2 v){
	vec3 q=fract(v.xyx*vec3(0.1031,0.1030,0.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float grain(vec2 p){
	vec2 a=floor(p),t=fract(p);
	t=t*t*(3.0-2.0*t);
	return mix(mix(hash21(a),hash21(a+vec2(1,0)),t.x),mix(hash21(a+vec2(0,1)),hash21(a+vec2(1)),t.x),t.y);
}
void fragment(){
	vec2 p=local_p.xy;
	float x=abs(p.x);
	float id=UV2.x;
	float metal=max(step(1.5,id)*(1.0-step(2.5,id)),step(5.5,id));
	bool pad=id>4.5 && id<5.5;
	bool leather=pad || (id>0.5 && id<1.5);
	vec3 view=normalize(mat3(INV_VIEW_MATRIX)*VIEW);
	vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	if(dot(n,view)<0.0){n=-n;}
	float pitch=max(length(dFdx(p)),length(dFdy(p)));
	float close_up=1.0-smoothstep(0.005,0.026,pitch);
	float skin=grain(p*118.0+local_p.z*23.0)-0.5;
	float mottle=grain(p*13.8);
	float fade=grain(p*vec2(3.7,4.6));
	float worn=clamp(0.47*fade+0.36*mottle+0.17*skin,0.0,1.0);
	float micro=skin*close_up;
	float polish=0.08;
	float occlusion=1.0;
	vec3 base;
	if(leather){
		vec2 q=diamonds(p);
		float seam=min(abs(q.x),abs(q.y));
		float gather=length(q);
		float fold=loft(p);
		float welt=abs(x-1.145);
		float stitch=0.0;
		float thread=0.0;
		if(!pad){
			// Saddler's double row on the field straps.
			float track=gilded ? abs(x-1.43)-0.047 : welt-0.049;
			float dash=smoothstep(0.21,0.44,abs(fract(p.y*23.0+0.21*sign(p.x))-0.5));
			thread=(1.0-smoothstep(0.002,0.006+pitch,abs(track)))*dash*close_up;
			occlusion=0.78+0.22*smoothstep(0.0,0.025,abs(track));
		}else if(gilded){
			stitch=1.0-smoothstep(0.007,0.047+pitch*1.3,seam);
			float pinch=1.0-smoothstep(0.076,0.245,gather);
			float crimp=sin(22.0*atan(q.y,q.x+0.0001)+gather*15.0);
			occlusion=(1.0-0.39*stitch)*(1.0-0.63*pinch+0.17*crimp*pinch*close_up);
			// Analytic cross slopes soften the lighting between grid samples.
			vec2 slope=vec2(loft(p+vec2(0.006,0))-loft(p-vec2(0.006,0)),
				loft(p+vec2(0,0.006))-loft(p-vec2(0,0.006)));
			n=normalize(n-vec3(slope*3.55*(1.0-0.58*dent),0.0));
		}else{
			float dart=abs(fract(p.x*2.0+0.5)-0.5);
			occlusion=0.72+0.28*smoothstep(0.008,0.065,dart);
			n.x-=0.29*sin(p.x*12.5664);
		}
		n=normalize(n+vec3(micro*0.18,(mottle-0.5)*0.085,0));
		base=gilded ? vec3(0.425,0.085,0.092) : vec3(0.332,0.168,0.100);
		base*=0.58+0.41*fold+0.26*worn+0.21*micro;
		base+=vec3(0.30,0.191,0.077)*thread;
		if(!gilded){base+=vec3(0.115,0.087,0.054)*smoothstep(0.45,0.82,worn);}
		polish=0.115+0.13*fold;
	}else if(metal>0.5){
		float scratch=grain(vec2(p.x*21.0,p.y*224.0+4.2*sin(4.8*p.x)));
		float exposed=smoothstep(0.37,0.86,0.54*UV2.y+0.23*n.y+0.26*worn+0.22*micro);
		vec3 tarnish=gilded ? vec3(0.218,0.111,0.044) : vec3(0.139,0.125,0.099);
		vec3 edge=gilded ? vec3(0.829,0.545,0.222) : vec3(0.543,0.338,0.159);
		base=mix(tarnish,edge,exposed)*(0.81+0.34*mottle+0.14*close_up*(scratch-0.5));
		base=mix(base,vec3(0.106,0.177,0.145),0.64*(1.0-exposed)*smoothstep(0.47,0.72,mottle));
		if(p.y>3.27 && x>1.27){
			float edge_y=abs(p.y-3.319);
			float cut=1.0-smoothstep(0.001,0.004+pitch,abs(edge_y-0.014));
			base*=1.0-0.58*cut*close_up;
		}
		polish=0.31+0.60*exposed;
	}else{
		// Follow the rail horizontally and the post vertically. Pores
		// break up at arm's length, broader growth rings survive at F5.
		vec2 wood=(p.y>3.12 && x<1.30) ? p.yx : p;
		float ring=wood.x*108.0+local_p.z*44.0+6.0*grain(wood*vec2(5.2,2.42));
		float curl=sin(ring+0.52*sin(ring*1.9));
		float pore=grain(wood*vec2(174.0,12.0));
		float cut=close_up*(pore-0.5);
		float band=1.0-smoothstep(0.003,0.012,abs(p.y-3.267));
		// End grain curves around the turned shoulder, with burnishing
		// above the collar and a dark reveal along the horizontal joint.
		float post=smoothstep(1.274,1.32,x);
		float turned=post*smoothstep(3.34,3.39,p.y);
		float radius=length(vec2(x-1.43,local_p.z+3.81));
		float rings=sin(radius*284.0+4.8*grain(p*18.0));
		float grain_top=turned*smoothstep(0.38,0.87,n.y);
		curl=mix(curl,rings,grain_top);
		float cove=1.0-smoothstep(0.0,0.028,abs(p.y-3.358));
		occlusion=1.0-0.43*post*cove;
		base=gilded ? vec3(0.282,0.121,0.057) : vec3(0.306,0.157,0.076);
		base*=0.79+0.29*worn+0.36*cut+0.16*curl*close_up;
		base+=vec3(0.108,0.067,0.027)*smoothstep(0.44,0.78,worn);
		if(x<1.27){base*=1.0-0.48*band;}
		base+=turned*vec3(0.061,0.038,0.018)*(0.5+worn);
		if(gilded && turned>0.0){
			float arc=atan(x-1.43,local_p.z+3.8101);
			float channels=0.5+0.5*cos(12.0*arc);
			base*=1.0-0.47*turned*(1.0-channels)*close_up;
		}
		if(!gilded){base+=vec3(0.14,0.11,0.086)*worn*max(0.0,n.y);}
		polish=0.12+0.11*mottle;
	}
	vec3 wax=normalize(vec3(-0.82,0.34,0.64));
	vec3 sky=normalize(vec3(0.72,0.62,0.44));
	vec3 ray=reflect(-view,n);
	float rim=pow(1.0-clamp(dot(n,view),0.0,1.0),3.0);
	float shine=12.0+metal*21.0;
	vec3 glint=vec3(0.94,0.60,0.31)*hearth_wave*pow(max(0.0,dot(ray,wax)),shine)
		+vec3(0.53,0.67,0.88)*pow(max(0.0,dot(ray,sky)),shine);
	float warm=max(0.0,dot(n,wax));
	float cool=max(0.0,dot(n,sky));
	vec3 light=vec3(0.49)+vec3(0.48,0.345,0.26)*warm*hearth_wave+vec3(0.22,0.32,0.51)*cool;
	vec3 lit=base*light+polish*(glint+vec3(0.17*rim)+vec3(0.08,0.055,0.035)*warm);
	// Robe occlusion follows the previous fully solved chest pose.
	vec2 d=(p-back_load.xy)*vec2(0.83,0.91);
	float shadow=1.0-smoothstep(0.56,1.39,length(d));
	float contact=1.0-back_load.w*(0.67*shadow+0.20*dent);
	float shade=mix(0.65,1.0,smoothstep(1.0,3.26,p.y));
	lit*=occlusion*contact*shade*incident*clamp(UV2.y,0.56,1.29);
	lit=min(lit,vec3(0.91,0.81,0.74));
	ALBEDO=OUTPUT_IS_SRGB ? lit : pow(max(lit,vec3(0.0)),vec3(2.2));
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
