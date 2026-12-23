extends RefCounted
## Desk still life. All coordinates relative to the velvet. The opaque
## fittings share one indexed surface. Only the three flames need to move.
enum { BRONZE, HIDE, LEAF, WAX, CHAR, TOME, CHART, COIN, LACQUER }
const TRAY := Vector3(3.59,0,-0.41)
const TOME_FRAME := Transform3D(Basis(Vector3.UP,-0.24),Vector3(-3.20,0,1.329))
const MAP_FRAME := Transform3D(Basis(Vector3.UP,0.19),Vector3(3.137,0,1.196))
const ATLAS := preload("res://assets/pixel/table/fate_seal/relics.webp")
# Two fixed layouts, never keyed by a run or by the cards. Retain only
# read-only mesh data and wick anchors, never a node, light or instance parameter.
static var _shapes := {}
static var _finish_shader: Shader
static var _lit_quad: QuadMesh
var pos := PackedVector3Array()
var normals := PackedVector3Array()
var tex := PackedVector2Array()
var channels := PackedVector2Array()
var indices := PackedInt32Array()
var wicks: Array[Vector3] = []

func _point(p: Vector3, normal: Vector3, kind: int, tone: float, uv := Vector2.ZERO) -> void:
	pos.append(p)
	normals.append(normal)
	tex.append(uv)
	channels.append(Vector2(kind,tone))

func _join(step: int) -> void:
	var d := pos.size()-1
	indices.append_array(PackedInt32Array([d-step-1,d-step,d,d,d-1,d-step-1]))

# Radius, distance along spindle, finish multiplier. Duplicate the seam
# so the milling and stamping coordinates never interpolate across a turn.
func _turn(frame: Transform3D, section: Array, kind: int, sides := 32, seed := 0.0) -> void:
	for row in section.size():
		var v: Vector3 = section[row]
		var delta: Vector3 = section[mini(row+1,section.size()-1)]-section[maxi(0,row-1)]
		for i in sides+1:
			var a := TAU*i/sides
			var ray := Vector3(cos(a),0,sin(a))
			var n := (delta.y*ray-delta.x*Vector3.UP).normalized()
			var r := v.x
			if kind == COIN:
				r *= 1.0+0.017*sin(a*3.0+seed)+0.013*sin(a*7.0)
			var local := ray*r+Vector3.UP*v.y
			var uv := Vector2(local.x,local.z).rotated(seed)/0.118
			_point(frame*local,frame.basis*n,kind,v.z,uv)
			if i>0 and row>0:
				_join(sides+1)

func _coin(p: Vector3, seed: float) -> void:
	_turn(Transform3D(Basis.IDENTITY,p),[
		Vector3(0.101,0,0.32),Vector3(0.115,0.006,0.65),Vector3(0.116,0.019,0.92),
		Vector3(0.111,0.027,1.4),Vector3(0.102,0.028,1.06),Vector3(0.096,0.021,0.66),
		Vector3(0.080,0.022,0.84),Vector3(0,0.022,0.91)],COIN,40,seed)

# Rounded, bevelled binding boards and signatures with slightly uneven edges.
func _board(at: Vector3, half: Vector2, h: float, b: float, kind: int, value: float) -> void:
	for row in 4:
		var bevel := b if row==0 or row==3 else 0.0
		var y: float = [0.0,b,h-b,h][row]
		for i in 21:
			var corner := floori(i/5.0)
			var angle := PI*0.5*(corner+(i%5)*0.25)
			var side := Vector2.from_angle(angle)
			var center := Vector2.from_angle(PI*0.5*(corner+0.5)).sign()*(half-Vector2.ONE*0.042)
			var xz := center+side*(0.042-bevel)
			var n := Vector3(side.x,signf(row-1.5)*(0.78 if bevel>0 else 0.06),side.y).normalized()
			var shade: float = [0.48,0.84,1.0,1.17][row]
			_point(TOME_FRAME*(at+Vector3(xz.x,y,xz.y)),TOME_FRAME.basis*n,kind,value*shade)
			if row>0 and i>0:
				_join(21)
	var start := pos.size()-21
	for i in range(1,19):
		indices.append_array(PackedInt32Array([start,start+i,start+i+1]))

func _binding() -> void:
	_board(Vector3.ZERO,Vector2(0.446,0.60),0.034,0.009,HIDE,1.0)
	for i in 9:
		_board(Vector3(0,0.034+0.015*i,0),Vector2(0.415+0.004*sin(i*5.0),0.568+0.005*sin(i*4.0)),0.015,0.002,LEAF,0.96+0.11*cos(i*3.9))
	_board(Vector3(0,0.169,0),Vector2(0.446,0.60),0.036,0.009,HIDE,1.0)
	var axis := Basis(Vector3.RIGHT,PI*0.5)
	var back := TOME_FRAME*Transform3D(axis,Vector3(-0.366,0.103,0))
	_turn(back,[Vector3(0,-0.592,0.46),Vector3(0.083,-0.592,0.84),Vector3(0.099,-0.58,1.2),
		Vector3(0.099,0.58,0.91),Vector3(0.083,0.592,1.25),Vector3(0,0.592,0.71)],HIDE)
	for z: float in [-0.526,-0.319,0.0,0.319,0.526]:
		var band := back.translated_local(Vector3.UP*z)
		_turn(band,[Vector3(0.095,-0.017,0.56),Vector3(0.106,-0.012,0.9),
			Vector3(0.109,0.003,1.2),Vector3(0.104,0.016,0.9),Vector3(0.094,0.019,0.4)],BRONZE,24)
	_leaf(true)
	# Peened studs anchor the painted corner pieces.
	for x: float in [-0.384,0.382]:
		for z: float in [-0.532,0.532]:
			_turn(TOME_FRAME.translated_local(Vector3(x,0.208,z)),[
				Vector3(0.031,0,0.53),Vector3(0.029,0.009,1.25),Vector3(0.017,0.014,0.68),
				Vector3(0.012,0.022,1.45),Vector3(0,0.024,1.1)],BRONZE,12)

func _height(uv: Vector2, binding: bool) -> float:
	if binding:
		var boss := (uv-Vector2(0.716,0.61))*Vector2(0.96,1.27)
		var stamp := 1.0-smoothstep(0.122,0.157,boss.length())
		var bevel := 1.0-smoothstep(0.0,0.017,absf(boss.length()-0.118))
		return 0.210+0.038*stamp+0.016*bevel+0.006*sin(PI*uv.y)
	var edge := pow(absf(uv.x*2.0-1.0),6.0)
	return 0.018+0.009*sin(uv.y*5.0+uv.x*3.0)*sin(uv.x*6.0)+edge*(0.047+0.034*cos(uv.y*7.0))+0.038*pow(uv.y,9.0)

func _leaf(binding: bool) -> void:
	var frame := TOME_FRAME if binding else MAP_FRAME
	var region := Rect2(94,640,445,588) if binding else Rect2(652,636,531,586)
	var size := Vector2(0.961,1.27) if binding else Vector2(1.052,1.161)
	var step := 1.0/36.0
	for y in 37:
		for x in 37:
			var uv := Vector2(x,y)*step
			var p := (uv-Vector2(0.5,0.5))*size
			var h := _height(uv,binding)
			var dx := h-_height(uv+Vector2(step,0),binding)
			var dz := h-_height(uv+Vector2(0,step),binding)
			var n := Vector3(dx/size.x,step,dz/size.y).normalized()
			_point(frame*Vector3(p.x,h,p.y),frame.basis*n,TOME if binding else CHART,1.0,
				(region.position+region.size*uv)/Vector2(ATLAS.get_size()))
			if x>0 and y>0:
				_join(37)

func _scribe() -> void:
	_leaf(false)
	# Lift the original diagonal pen off the chart, with matching nib and ferrules.
	var nib := Vector3(-0.246,0.042,0.471)
	var end := Vector3(0.461,0.079,-0.438)
	var shaft := (end-nib).normalized()
	var frame := MAP_FRAME*Transform3D(Basis(Quaternion(Vector3.UP,shaft)),nib)
	_turn(frame,[Vector3(0.001,0,1.5),Vector3(0.038,0.093,1.25),Vector3(0.024,0.148,0.68),
		Vector3(0.039,0.165,1.24),Vector3(0.034,0.204,0.69)],BRONZE,18)
	_turn(frame,[Vector3(0.032,0.189,0.67),Vector3(0.046,0.25,1.08),Vector3(0.052,0.55,1.1),
		Vector3(0.043,0.76,0.98),Vector3(0.027,1.07,1.1),Vector3(0.002,1.14,0.72)],LACQUER,20)
	for z: float in [0.21,0.253,0.67,0.706,0.912,1.021]:
		var r := 0.052 if z<0.8 else 0.037
		_turn(frame.translated_local(Vector3.UP*z),[Vector3(r*0.67,-0.019,0.42),Vector3(r,-0.009,0.93),
			Vector3(r,0.008,1.3),Vector3(r*0.69,0.017,0.54)],BRONZE,16)

# Build each taper as one continuous skin from the foot through a melted
# scalloped lip to the dark wick. Runs follow gravity rather than the view.
func _wax_point(a: float, row: int, h: float, r: float, seed: float) -> Vector3:
	var dent := sin(3*a+seed)+0.52*sin(7*a-seed)+0.29*cos(13*a)
	var drip := pow(maxf(0.0,cos(7*a+seed+0.7*sin(3*a))),4.0)
	var fall := h*drip*(0.31+0.22*sin(4*a+seed))
	var brim := h+0.013*dent
	var y: float = [0.0,0.014,0.08,brim-0.073-fall,brim-0.051-fall,
		brim-0.032-fall*0.8,brim-0.016,brim,brim+0.002,h-0.031,h-0.034][row]
	var rad: float = [1.12,1.04,0.99,0.989,1.015+drip*0.123,1.045+drip*0.05,
		1.044,0.99,0.76,0.48,0.0][row]
	rad *= r*(1.0+0.025*dent)
	return Vector3(cos(a)*rad+0.023*y*sin(seed),y,sin(a)*rad)

func _taper(base: Vector3, h: float, r: float, seed: float) -> void:
	const STRIPS := 80
	for row in 11:
		var tone: float = [0.38,0.54,0.71,0.70,1.14,1.08,1.06,1.28,1.04,0.87,0.60][row]
		for i in STRIPS+1:
			var a := TAU*i/STRIPS
			var p := _wax_point(a,row,h,r,seed)
			var around := _wax_point(a+0.026,row,h,r,seed)-_wax_point(a-0.026,row,h,r,seed)
			var along := _wax_point(a,mini(10,row+1),h,r,seed)-_wax_point(a,maxi(0,row-1),h,r,seed)
			var n := along.cross(around).normalized() if row<10 else Vector3.UP
			_point(base+p,n,WAX,tone,Vector2(a,h-p.y))
			if i>0 and row>0:
				_join(STRIPS+1)
	var at := base+_wax_point(0,10,h,r,seed)
	_turn(Transform3D(Basis(Vector3.BACK,0.22*sin(seed)),at),[
		Vector3(0.013,0,0.3),Vector3(0.011,0.064,0.94),Vector3(0,0.078,1.0)],CHAR,9)
	wicks.append(at+Vector3.UP*0.055)

func _candles() -> void:
	_turn(Transform3D(Basis.IDENTITY,TRAY),[
		Vector3(0.31,0.001,0.31),Vector3(0.342,0.008,0.76),Vector3(0.349,0.018,1.18),
		Vector3(0.329,0.034,0.59),Vector3(0.354,0.046,0.72),Vector3(0.385,0.074,0.81),
		Vector3(0.387,0.085,1.3),Vector3(0.379,0.093,1.42),Vector3(0.362,0.091,0.94),
		Vector3(0.353,0.073,0.44),Vector3(0.327,0.059,0.64),Vector3(0,0.059,0.51)],BRONZE,64)
	for i in 28:
		var a := i*TAU/28.0
		var loc := TRAY+Vector3(0.368*cos(a),0.057,0.368*sin(a))
		_turn(Transform3D(Basis(Vector3.UP.cross(Vector3(cos(a),0,sin(a))),PI*0.66),loc),[
			Vector3(0.019,0,0.56),Vector3(0.014,0.012,1.15),Vector3(0,0.016,1.48)],BRONZE,8)
	_taper(TRAY+Vector3(-0.13,0.060,-0.104),0.725,0.144,0.82)
	_taper(TRAY+Vector3(0.172,0.060,-0.047),0.472,0.136,2.40)
	_taper(TRAY+Vector3(-0.045,0.060,0.183),0.282,0.127,4.19)

func _forge(road: bool) -> ArrayMesh:
	_candles()
	if not road:
		_binding()
		_scribe()
		_coin(Vector3(-3.47,0.001,0.21),0.34)
		_coin(Vector3(-3.26,0.001,-0.07),0.72)
		_coin(Vector3(-3.18,0.001,0.165),1.04)
		_coin(Vector3(-3.26,0.029,0.081),1.32)
		_coin(Vector3(-3.561,0.001,-0.118),-0.25)
		_coin(Vector3(3.43,0.001,0.226),2.2)
		_coin(Vector3(3.18,0.001,0.338),1.6)
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = pos
	data[Mesh.ARRAY_NORMAL] = normals
	data[Mesh.ARRAY_TEX_UV] = tex
	data[Mesh.ARRAY_TEX_UV2] = channels
	data[Mesh.ARRAY_INDEX] = indices
	var geometry := ArrayMesh.new()
	geometry.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	return geometry

func build(host: Node3D, road: bool, level: float) -> MeshInstance3D:
	if not _shapes.has(road):
		var shape := _forge(road)
		_shapes[road] = [shape,wicks.duplicate()]
	else:
		wicks.assign(_shapes[road][1])
	var assembly := MeshInstance3D.new()
	assembly.name = "DeskFittings"
	assembly.mesh = _shapes[road][0]
	assembly.position.y = level
	assembly.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	if _finish_shader == null:
		_finish_shader = Shader.new()
		_finish_shader.code = FINISH
	mat.shader = _finish_shader
	mat.set_shader_parameter("plates",ATLAS)
	assembly.material_override = mat
	host.add_child(assembly)
	return assembly

static func fire_quad() -> QuadMesh:
	if _lit_quad == null:
		_lit_quad = QuadMesh.new()
		_lit_quad.size = Vector2(0.59,0.59)
		var fire := ShaderMaterial.new()
		fire.shader = Shader.new()
		fire.shader.code = FIRE
		_lit_quad.material = fire
	return _lit_quad

const FINISH := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D plates : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float flicker = 1.0;
uniform float seconds;
uniform vec4 omens;
varying float taper;
uniform vec3 firelight = vec3(1.0);
varying vec3 p;
varying vec3 axis;
varying vec2 part;
void vertex(){
	taper=0.0;
	if(UV2.x==3.0 || UV2.x==4.0){
		// Match the three original taper axes, including the bent wick.
		vec2 v=VERTEX.xz-vec2(3.59,-0.41);
		float a=distance(v,vec2(-0.13,-0.104));
		float b=distance(v,vec2(0.172,-0.047));
		float c=distance(v,vec2(-0.045,0.183));
		taper=c<min(a,b)?2.0:(b<a?1.0:0.0);
		float loss=taper<0.5?0.29:(taper<1.5?0.176:0.107);
		float h=taper<0.5?0.725:(taper<1.5?0.472:0.282);
		float fall=UV2.x==4.0?1.0:clamp((VERTEX.y-0.060)/(h-0.066),0.0,1.0);
		VERTEX.y-=loss*omens.z*fall;
	}
	p=VERTEX;
	axis=NORMAL;
	part=UV2;
}
float hsh(vec2 v){
	vec3 a=fract(v.xyx*vec3(0.1031,0.1030,0.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float patina(vec2 v){
	vec2 i=floor(v);
	vec2 w=smoothstep(vec2(0.0),vec2(1.0),fract(v));
	return mix(mix(hsh(i),hsh(i+vec2(1,0)),w.x),mix(hsh(i+vec2(0,1)),hsh(i+vec2(1)),w.x),w.y);
}
void fragment(){
	vec3 n=normalize(axis);
	vec2 plane=p.xz+vec2(0.36,1.0)*p.y;
	float grain=patina(plane*103.0);
	float stain=patina(plane*26.0+grain*0.37);
	float mottled=0.67+grain*0.25+stain*0.39;
	vec3 view_dir=normalize(CAMERA_POSITION_WORLD-(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz);
	vec3 flame=vec3(3.46,0.88-0.29*omens.z,-0.51)-p;
	float near_light=1.0/(1.0+dot(flame,flame)*2.6);
	vec3 key=normalize(mix(vec3(-0.53,0.82,0.45),normalize(flame),0.5*near_light));
	float side=clamp(dot(n,key),0.0,1.0);
	float edge=pow(1.0-clamp(abs(dot(n,view_dir)),0.0,1.0),3.0);
	float rim=pow(max(dot(n,normalize(view_dir+key)),0.0),23.0);
	float relief=part.y*(0.36+0.54*side+0.16*max(n.y,0.0));
	vec3 color;
	float metal=0.0;
	float rough=0.7;
	vec3 lit=vec3(0.0);
	int k=int(part.x+0.5);
	if(k==0||k==7){
		float verdigris=1.0-smoothstep(0.14,0.37,stain+0.11*grain);
		vec3 brass=mix(vec3(0.275,0.122,0.047),vec3(0.83,0.49,0.19),0.77*stain+0.17*grain);
		if(k==7){
			float r=length(UV);
			float aa=clamp(fwidth(r),0.009,0.23);
			float a=atan(UV.y,UV.x+0.0001);
			float dots=1.0-smoothstep(0.04,0.07+aa,abs(r-0.766)+0.18*abs(sin(12.0*a)));
			float stamp=abs(r-0.37-0.17*cos(6.0*a)-0.086*cos(3.0*a));
			float raised=1.0-smoothstep(0.024,0.067+aa,stamp);
			float cut=1.0-smoothstep(0.012,0.051+aa,abs(stamp-0.12));
			float face=0.22*dots+0.59*raised+0.46*(1.0-smoothstep(0.05,0.16+aa,r))-0.37*cut;
			brass*=vec3(1.14,1.05,0.93)*(0.91+face*1.29);
			lit=vec3(0.42,0.23,0.09)*max(face,0.0);
		}
		color=mix(brass,vec3(0.119,0.15,0.113),verdigris*0.59)*relief*mottled;
		color*=1.0-omens.z*(0.14+0.32*verdigris+0.14*(1.0-stain));
		// A separate pin of reflected fire from each wick on the bronze.
		if(near_light>0.04){
			vec3 rays[3]={flame,vec3(3.77,0.64-0.176*omens.z,-0.46)-p,vec3(3.54,0.45-0.107*omens.z,-0.227)-p};
			for(int i=0;i<3;i++){
				float glint=pow(max(0.0,dot(n,normalize(view_dir+normalize(rays[i])))),29.0);
				lit+=vec3(1.0,0.52,0.13)*firelight[i]*glint*mottled/(1.0+dot(rays[i],rays[i])*2.4);
			}
			if(k==0){
				vec2 base=p.xz-vec2(3.59,-0.41);
				float gap=min(length(base-vec2(-0.13,-0.104))-0.145,length(base-vec2(0.172,-0.047))-0.136);
				gap=min(gap,length(base-vec2(-0.045,0.183))-0.127);
				float foot=0.22+0.78*smoothstep(0.0,0.082,gap);
				color*=foot;
				lit*=foot;
			}
		}
		lit+=vec3(0.55,0.322,0.124)*(0.72*rim+edge*0.46)*(0.5+0.5*grain);
		metal=0.74;
		rough=0.29+0.21*(1.0-stain);
	}else if(k==3){
		float hot=1.0-smoothstep(0.0,0.17,UV.y);
		float stria=patina(vec2(UV.x*9.0,p.y*4.7));
		float gleam=pow(max(0.0,dot(n,normalize(vec3(-0.34,0.25,1.0)))),14.0);
		color=mix(vec3(0.196,0.022,0.031),vec3(0.62,0.062,0.039),0.72*stria+0.16*grain)*relief;
		float wick=taper<0.5?firelight.x:(taper<1.5?firelight.y:firelight.z);
		float bleed=exp(-max(UV.y,0.0)*7.3)*(0.45+0.55*relief);
		lit=vec3(0.83,0.235,0.044)*hot*hot*(0.42+0.41*stain)*wick;
		lit+=vec3(0.49,0.093,0.015)*bleed*wick;
		lit+=vec3(0.26,0.123,0.077)*(gleam+0.42*edge+0.45*rim)*mottled;
		// Viscous runnels form a rounded head and leave a tapering track.
		float phase=fract(seconds*0.098+0.34*taper+0.19);
		float h=mix(0.045,0.34-0.068*taper,phase*phase);
		float path=UV.x-1.46-0.14*taper-0.056*sin(21.0*UV.y);
		float dx=abs(sin(2.0*path))*0.071;
		float bead=length(vec2(dx,(UV.y-h)*0.73));
		float wet=1.0-smoothstep(0.009,0.021,bead);
		wet=max(wet,(1.0-smoothstep(0.003,0.011,dx))*(1.0-smoothstep(h-0.018,h,UV.y))*0.67);
		wet*=smoothstep(0.0,0.07,phase)*(1.0-smoothstep(0.83,1.0,phase));
		color*=1.0+0.49*wet;
		lit+=vec3(0.84,0.40,0.085)*wet*wick*(0.12+0.69*(1.0-smoothstep(0.002,0.009,abs(dx-0.008))));
		lit+=vec3(0.57,0.085,0.014)*wick*bleed*pow(1.0-abs(dot(n,view_dir)),1.8);
		rough=0.42-0.26*wet;
	}else if(k==4){
		color=vec3(0.021,0.011,0.016);
	}else if(k==5||k==6){
		vec4 plate=texture(plates,UV);
		if(k==6){
			// Reconstruct paper beneath the lifted pen from adjacent paper
			// on this same sheet. Otherwise oblique views show a second nib.
			vec2 tip=vec2(793.0,1175.0);
			vec2 path=vec2(371.0,-470.0);
			vec2 across=normalize(vec2(-path.y,path.x));
			vec2 at=UV*1254.0-tip;
			float t=dot(at,path)/dot(path,path);
			float gap=dot(at,across);
			float wide=mix(19.0,38.0,smoothstep(0.0,0.24,t))*(1.0-0.47*smoothstep(0.63,1.0,t));
			float mask=(1.0-smoothstep(wide*0.68,wide,abs(gap)))*smoothstep(-0.017,0.001,t)*(1.0-smoothstep(0.95,1.015,t));
			vec2 sample_uv=UV-across*(gap+wide+5.0)/1254.0;
			vec4 paper=texture(plates,sample_uv);
			plate.rgb=mix(plate.rgb,paper.rgb,mask*paper.a);
			plate.rgb*=1.0-0.34*mask;
		}
		if(plate.a<0.42){discard;}
		color=plate.rgb*(k==6?vec3(0.94,0.80,0.66):vec3(1.04,1.00,0.95));
		color*=0.75+0.21*side+0.085*stain;
		float gilded=smoothstep(0.218,0.59,plate.r)*smoothstep(0.065,0.38,plate.g);
		lit=vec3(0.42,0.227,0.095)*(rim+0.27*edge)*gilded;
		if(k==5){
			lit+=vec3(0.23,0.112,0.076)*rim*max(0.0,plate.r-plate.g);
			rough=0.59-0.24*gilded;
		}
	}else if(k==2){
		float pages=0.77+0.15*grain+0.17*cos(p.y*1170.0+stain);
		color=mix(vec3(0.46,0.282,0.135),vec3(0.85,0.637,0.346),stain)*pages*part.y;
	}else{
		color=(k==8?vec3(0.083,0.050,0.042):vec3(0.231,0.069,0.047))*relief*mottled;
		lit=vec3(0.32,0.22,0.17)*(edge*0.39+rim*0.93);
		rough=k==8?0.22:0.56;
	}
	ALBEDO=color*0.43;
	EMISSION=color*(0.80+near_light*vec3(0.184,0.066,0.026)*flicker)+lit;
	// Red light on the faces of coins, brass and wax turned to XIII.
	float inner=max(0.0,dot(n,normalize(vec3(-p.x,1.1,-p.z))));
	EMISSION+=vec3(0.34,0.027,0.008)*omens.y*(0.13+0.87*inner)*(0.21+metal+rim);
	EMISSION*=1.0-omens.w*0.59*near_light;
	METALLIC=metal;
	ROUGHNESS=rough;
}
"""

# Camera-facing flame sits on the bent wick, with a blue root, incandescent
# inner tongue and soft outer penumbra in the same quad.
const FIRE := """
shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, cull_disabled;
varying float drift;
varying float heat;
varying float draw_in;
void vertex(){
	vec3 anchor=MODEL_MATRIX[3].xyz;
	drift=MODEL_MATRIX[0].y;
	heat=length(MODEL_MATRIX[1].xyz);
	draw_in=max(0.0,-MODEL_MATRIX[2].x);
	// Project the pull towards the centre even when seen from the side.
	vec3 pull=normalize(vec3(-anchor.x,0.0,0.20-anchor.z));
	vec3 world=anchor+INV_VIEW_MATRIX[0].xyz*VERTEX.x+
		INV_VIEW_MATRIX[1].xyz*VERTEX.y*length(MODEL_MATRIX[1].xyz);
	world+=pull*draw_in*max(0.0,VERTEX.y+0.012)*0.94;
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(world,1.0);
}
void fragment(){
	vec2 p=vec2(UV.x-0.5,0.5-UV.y)*2.0;
	float t=clamp((p.y+0.026)/0.72,0.0,1.0);
	float lean=drift*t*(1.45*t-0.45)+0.027*sin(t*6.3+drift*8.0)*t;
	float x=abs(p.x-lean);
	float feather=clamp(fwidth(p.x),0.006,0.126);
	float bulb=0.153*pow(1.0-t,0.8)*smoothstep(-0.054,0.161,p.y);
	float body=(1.0-smoothstep(bulb*0.74,bulb+0.013+feather,x))*smoothstep(-0.05,0.066,p.y)*(1.0-smoothstep(0.49,0.73,p.y));
	float core=1.0-smoothstep(0.049,0.091+feather,length(vec2(x,(p.y-0.176)*0.46)));
	float glow=exp(-4.9*length(vec2(x,p.y-0.19)))*(1.0-smoothstep(0.71,0.98,length(p)));
	float root=(1.0-smoothstep(0.024,0.089,length(vec2(x,p.y*0.78))));
	ALBEDO=vec3(1.0,0.43,0.069)*body+vec3(0.73,0.87,0.62)*core;
	ALBEDO+=vec3(0.98,0.43,0.092)*glow*heat+vec3(0.19,0.22,0.46)*root;
	ALPHA=smoothstep(0.0,0.49,heat);
}
"""
