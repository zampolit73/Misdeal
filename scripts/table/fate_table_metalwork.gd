extends RefCounted
## Three immutable reliefs. Local +Y faces the player, +Z is the near edge.
## The two atlas regions are the existing XIII plate and skull, not new art.
enum { STOCK, SEAL, SKULL, GOLD, RECESS, GARNET }
const PRINT := preload("res://scripts/table/fate_table_print.gd")
const BACK := preload("res://assets/pixel/table/card_back_runtime.svg")
static var shapes := {}
static var shader: Shader
var vertices := PackedVector3Array()
var normals := PackedVector3Array()
var coords := PackedVector2Array()
var channel := PackedVector2Array()
var index := PackedInt32Array()

func _v(p: Vector3, n: Vector3, uv: Vector2, kind: int, value: float) -> void:
	vertices.append(p)
	normals.append(n)
	coords.append(uv)
	channel.append(Vector2(kind,value))

func _quad(w: int) -> void:
	var d := vertices.size()-1
	index.append_array(PackedInt32Array([d-w-1,d-w,d,d,d-1,d-w-1]))

# Spun and chased fittings. Profile holds radius, thickness and patina.
func _ring(at: Vector3, section: Array, sides: int, metal := GOLD, flutes := 0) -> void:
	for j in section.size():
		var v: Vector3 = section[j]
		var d: Vector3 = section[mini(j+1,section.size()-1)]-section[maxi(0,j-1)]
		for i in sides+1:
			var a := TAU*i/sides
			var r := Vector3(cos(a),0,sin(a))
			var tooth := 0.5-0.5*cos(flutes*a)
			var p := at+r*v.x*(1.0+0.096*tooth)+Vector3.UP*(v.y+tooth*0.004)
			var n := (r*d.y-Vector3.UP*d.x).normalized()
			_v(p,n,Vector2.ZERO,metal,v.z*(1.0-0.25*tooth))
			if i*j>0:
				_quad(sides+1)

func _anchor(p: Vector3) -> void:
	_ring(p,[Vector3(0.022,0.0,0.42),Vector3(0.013,0.01,0.78),Vector3(0.013,0.05,0.74),
		Vector3(0.032,0.057,1.23),Vector3(0.029,0.064,1.07),Vector3(0,0.072,0.75)],14)

func _stud(p: Vector3, s: float) -> void:
	_ring(p,[Vector3(s,0.0,0.32),Vector3(s*0.91,0.006,0.83),
		Vector3(s*0.64,s*0.48,1.25),Vector3(0,s*0.62,0.95)],12)

func _bump(a: float, b: float, u: Vector2, x: float, y: float) -> float:
	var p := (u-Vector2(a,b))/Vector2(x,y)
	return maxf(0.0,1.0-p.length_squared())

# Concave sockets, the slant of the brow, nose bridge, cheekbones and fangs
# follow the silhouette and features of the registered brass casting.
func _cast(u: Vector2) -> float:
	u.x=absf(u.x-0.5)
	var dome := _bump(0.0,0.326,u,0.508,0.372)
	var h := 0.015+0.103*sqrt(dome)
	h+=0.034*_bump(0.0,0.54,u,0.239,0.251)
	h+=0.035*_bump(0.198,0.435-0.29*u.x,u,0.25,0.099)
	h-=0.060*_bump(0.216,0.484,u,0.167,0.081)
	h+=0.039*_bump(0.315,0.567,u,0.163,0.081)
	h+=0.049*_bump(0.0,0.576,u,0.10,0.204)
	h-=0.039*_bump(0.0,0.61,u,0.066,0.082)
	h+=0.034*_bump(0.126,0.736,u,0.113,0.186)
	h+=0.026*_bump(0.0,0.803,u,0.06,0.176)
	return h

func _level(kind: int, uv: Vector2) -> float:
	if kind==SKULL:
		return _cast(uv)
	var f := uv-Vector2(0.5,0.5)
	var p := f*Vector2(1.03,1.57)
	if kind==STOCK:
		# Subtle cupping at the corners of the handled top card.
		return 0.002+0.009*pow(2.0*absf(f.y),4.0)*(0.38+f.x*f.x*2.0)+0.007*_bump(0.0,0.0,p,0.245,0.245)
	return 0.011+0.006*smoothstep(0.428,0.484,maxf(absf(f.x),absf(f.y)))

func _skin(kind: int) -> void:
	var span: Vector2 = [Vector2(1.03,1.57),Vector2(0.936,1.374),Vector2(0.377,0.508)][kind]
	var nx: int = [20,16,56][kind]
	var ny: int = [28,24,74][kind]
	var du := Vector2(0.5/nx,0)
	var dv := Vector2(0,0.5/ny)
	for y in ny+1:
		for x in nx+1:
			var uv := Vector2(float(x)/nx,float(y)/ny)
			var pos := (uv-Vector2(0.5,0.5))*span
			var dx := (_level(kind,uv-du)-_level(kind,uv+du))*nx/span.x
			var dz := (_level(kind,uv-dv)-_level(kind,uv+dv))*ny/span.y
			_v(Vector3(pos.x,_level(kind,uv),pos.y),Vector3(dx,1,dz).normalized(),uv,kind,1.0)
			if x*y>0:
				_quad(nx+1)

# Three stepped bands follow the rounded edge. The lowest return stays
# above the velvet even at the largest inspection scale.
func _bezel() -> void:
	var cuts := [Vector3(-0.012,-0.011,0.31),Vector3(-0.002,-0.004,0.71),
		Vector3(0,0.003,1.08),Vector3(-0.002,0.009,0.36),Vector3(-0.008,0.014,1.19),
		Vector3(-0.022,0.012,0.46)]
	for j in cuts.size():
		var edge: Vector3 = cuts[j]
		var d: Vector3 = cuts[mini(j+1,cuts.size()-1)]-cuts[maxi(0,j-1)]
		for i in 29:
			var arc := floori(i/7.0)
			var a := PI*0.5*(arc+(i%7)/6.0)
			var corner := Vector2.from_angle(PI*0.5*(arc+0.5)).sign()*Vector2(0.417,0.636)
			var t := Vector2.from_angle(a)
			var v := corner+t*(0.046+edge.x)
			_v(Vector3(v.x,edge.y,v.y),Vector3(t.x*d.y,-d.x,t.y*d.y).normalized(),Vector2.ZERO,GOLD,edge.z)
			if i*j>0:
				_quad(29)

func _make(kind: int) -> ArrayMesh:
	if kind==SKULL:
		# Dark bronze backing behind the three anchor points.
		_ring(Vector3.ZERO,[Vector3(0.19,-0.048,0.21),Vector3(0.204,-0.039,0.69),
			Vector3(0.203,-0.027,1.28),Vector3(0.194,-0.015,0.62),
			Vector3(0.183,-0.009,0.98),Vector3(0.15,0.0,0.25),Vector3(0,0.0,0.2)],96,GOLD,16)
		_ring(Vector3.ZERO,[Vector3(0.171,-0.01,0.56),Vector3(0.17,0.0,0.95),Vector3(0.0,0.0,0.4)],64,RECESS)
		for i in 16:
			var a := TAU*(i+0.5)/16.0
			_stud(Vector3(cos(a)*0.20,-0.012,sin(a)*0.20),0.011)
	elif kind==SEAL:
		_bezel()
		for x: float in [-1.0,1.0]:
			for z: float in [-1.0,1.0]:
				_anchor(Vector3(x*0.419,0.014,z*0.612))
			_anchor(Vector3(x*0.420,0.012,0.0))
		_ring(Vector3.ZERO,[Vector3(0.371,0.011,0.62),Vector3(0.366,0.019,0.94),
			Vector3(0.36,0.022,1.29),Vector3(0.353,0.011,0.48)],88)
	else:
		_ring(Vector3.ZERO,[Vector3(0.306,0.003,0.5),Vector3(0.299,0.009,1.24),
			Vector3(0.293,0.008,1.1),Vector3(0.285,0.003,0.48)],88)
		_ring(Vector3.ZERO,[Vector3(0.066,0.008,0.83),Vector3(0.055,0.016,1.29),
			Vector3(0.047,0.013,0.72)],32)
		_ring(Vector3.ZERO,[Vector3(0.05,0.011,0.46),Vector3(0.032,0.019,1.2),
			Vector3(0,0.023,1.12)],16,GARNET)
	_skin(kind)
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_NORMAL] = normals
	data[Mesh.ARRAY_TEX_UV] = coords
	data[Mesh.ARRAY_TEX_UV2] = channel
	data[Mesh.ARRAY_INDEX] = index
	var geometry := ArrayMesh.new()
	geometry.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	return geometry

static func make(kind: int) -> MeshInstance3D:
	if not shapes.has(kind):
		shapes[kind] = new()._make(kind)
	if shader==null:
		shader = Shader.new()
		shader.code = FINISH
	var part := MeshInstance3D.new()
	part.name = ["CompassLeaf","BloodPlate","SkullClasp"][kind]
	part.mesh = shapes[kind]
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("stock",BACK)
	material.set_shader_parameter("relics",PRINT.RELICS)
	var region: Rect2 = PRINT.PLATE if kind==SEAL else PRINT.SKULL
	var dim := Vector2(PRINT.RELICS.get_size())
	material.set_shader_parameter("crop",Vector4(region.position.x/dim.x,region.position.y/dim.y,region.size.x/dim.x,region.size.y/dim.y))
	part.material_override = material
	return part

const FINISH := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D stock : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D relics : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 crop;
uniform vec2 breath = vec2(0.0);
uniform vec3 straps = vec3(1.0);
varying vec3 world;
varying vec3 axis;
varying vec2 finish;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	axis=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	finish=UV2;
}
float cell(vec2 p){
	vec3 v=fract(p.xyx*vec3(0.11369,0.13787,0.09987));
	v+=dot(v,v.yzx+19.11);
	return fract((v.x+v.y)*v.z);
}
float grain(vec2 p){
	vec2 i=floor(p);
	vec2 u=smoothstep(vec2(0.0),vec2(1.0),fract(p));
	return mix(mix(cell(i),cell(i+vec2(1,0)),u.x),mix(cell(i+vec2(0,1)),cell(i+vec2(1)),u.x),u.y);
}
float stroke(float d,float w,float aa){
	return 1.0-smoothstep(w-aa,w+aa,abs(d));
}
void fragment(){
	int k=int(finish.x+0.5);
	vec3 eye=normalize(CAMERA_POSITION_WORLD-world);
	vec3 n=normalize(axis);
	vec3 sun=normalize(vec3(-0.57,0.76,0.48));
	float grazing=pow(1.0-clamp(abs(dot(n,eye)),0.0,1.0),2.0);
	float spec=pow(max(0.0,dot(n,normalize(eye+sun))),38.0);
	float side=0.59+0.47*max(dot(n,sun),0.0);
	float beat=breath.x;
	float snap=breath.y;
	vec3 ink=vec3(0);
	vec3 gleam=vec3(0);
	float metal=0.0;
	float rough=0.64;
	if(k==0){
		vec2 p=(UV-0.5)*vec2(1.03,1.57);
		vec2 q=abs(p);
		vec2 corner=q-vec2(0.475,0.745);
		float edge=length(max(corner,vec2(0.0)))+min(max(corner.x,corner.y),0.0)-0.04;
		if(edge>0.0){discard;}
		float r=length(p);
		float aa=clamp(fwidth(r)*0.55,0.001,0.042);
		float a=atan(p.y,p.x+0.00001);
		float pore=grain(p*137.0);
		float wear=grain(p*vec2(11.0,15.0)+pore*0.24);
		float w=0.67+0.26*wear+0.16*pore;
		vec3 original=texture(stock,UV).rgb;
		float emboss=smoothstep(0.119,0.51,original.r);
		float rules=stroke(edge+0.046,0.009,aa)+0.61*stroke(edge+0.075,0.004,aa);
		float compass=stroke(r-0.245,0.006,aa)+stroke(r-0.355,0.0045,aa);
		float tick=stroke(r-0.326,0.021,aa)*smoothstep(0.29,0.89,cos(a*48.0));
		float flare=abs(sin(a*8.0))*r;
		float rays=stroke(flare,0.032,aa*4.0)*smoothstep(0.33,0.39,r)*(1.0-smoothstep(0.40,0.464,r));
		float motif=abs(q.y-0.571)+0.58*q.x;
		float kite=stroke(motif-0.086,0.008,aa)+0.77*stroke(motif-0.05,0.007,aa);
		float tendril=stroke(length((q-vec2(0.344,0.608))*vec2(1.0,0.86))-0.094,0.008,aa);
		tendril+=stroke(length(q-vec2(0.294,0.555))-0.043,0.006,aa);
		float diamond=abs(q.x-0.391)+abs(q.y-0.658);
		float petal=1.0-smoothstep(0.022,0.032+aa,diamond);
		float needle=stroke(p.x,0.005,aa)*smoothstep(0.295,0.34,r)*(1.0-smoothstep(0.64,0.67,r));
		float dust=stroke(length(q-vec2(0.211,0.50)),0.015,aa);
		float gild=clamp(emboss+rules+compass+tick+rays+kite+tendril+petal+needle+dust,0.0,1.0);
		float scrape=smoothstep(-0.066,-0.009,edge+0.034*(wear-0.71));
		float skin=grain(p*vec2(58,74)+wear*0.57);
		vec3 leather=mix(vec3(0.037,0.034,0.046),vec3(0.171,0.079,0.046),wear*wear+0.43*scrape);
		leather*=0.69+0.21*skin+0.27*pore;
		leather+=vec3(0.113,0.054,0.015)*scrape*pore;
		float stamp=0.14*gild+0.031*skin;
		NORMAL=normalize(NORMAL+vec3(-dFdx(stamp),dFdy(stamp),0));
		vec3 foil=mix(vec3(0.49,0.206,0.079),vec3(0.984,0.73,0.352),0.43+0.45*wear)*w;
		ink=mix(leather,foil,gild);
		gleam=vec3(0.51,0.31,0.116)*gild*(0.65*spec+0.29*grazing);
		metal=0.56*gild;
		rough=0.79-0.46*gild;
	}else if(k==1||k==2){
		vec4 src=texture(relics,crop.xy+crop.zw*UV);
		if(src.a<0.44){discard;}
		vec2 st=UV-0.5;
		vec2 p=st*vec2(0.936,1.374);
		float r=length(p);
		float aa=clamp(fwidth(r)*0.54,0.001,0.026);
		float a=atan(p.y,p.x+0.0001);
		float casting=grain(UV*57.0);
		if(k==1){
			// Concentric index marks light from the hub towards the anchors.
			float line=stroke(r-0.319,0.007,aa)+stroke(r-0.259,0.004,aa);
			float stars=stroke(r-0.288,0.018,aa)*smoothstep(0.14,0.86,cos(a*32.0));
			float run=0.5+0.5*cos(4.0*a+beat*3.2);
			float sparks=stroke(r-0.238-0.095*beat,0.019,aa);
			float border=stroke(max(abs(p.x)-0.427,abs(p.y)-0.636),0.008,aa);
			float dark=1.0-smoothstep(0.189,0.288,length(p-vec2(0.007,0.025)));
			vec2 cast=p-vec2(0.017,0.022);
			vec3 gaps=abs(vec3(cast.y,cast.x+cast.y*0.684,cast.x-cast.y*0.684));
			vec3 bands=vec3(1.0)-smoothstep(vec3(0.012),vec3(0.062+aa),gaps);
			bands.x*=1.0-smoothstep(0.42,0.46,abs(cast.x));
			float shadow=dot(bands,straps)*smoothstep(0.17,0.28,r);
			ink=src.rgb*vec3(1.21,1.04,0.91)*(1.0-0.71*dark-0.51*shadow*(1.0-smoothstep(0.69,0.78,r)));
			ink+=vec3(0.49,0.253,0.116)*(line+stars+border)*(0.48+0.37*casting);
			float etch=smoothstep(0.15,0.51,src.r-src.g);
			gleam=vec3(1.0,0.144,0.023)*((0.13+beat*0.64+snap*0.52)*(line+stars+etch*0.48)+sparks*run*beat*0.64);
			metal=0.32;
			rough=0.52;
		}else{
			vec2 socket=vec2(abs(st.x)-0.206,st.y+0.012);
			socket.y+=socket.x*0.19;
			float flame=exp(-dot(socket*vec2(11,17),socket*vec2(11,17)));
			float core=exp(-dot(socket*vec2(38,43),socket*vec2(38,43)));
			float power=smoothstep(0.055,0.90,beat)+0.58*snap;
			float lip=smoothstep(0.16,0.50,src.r);
			ink=src.rgb*(0.69+0.45*side+0.17*casting);
			gleam=vec3(0.55,0.369,0.201)*lip*(0.68*spec+0.46*grazing);
			gleam+=vec3(1.0,0.101,0.007)*flame*(power+0.025)+vec3(1.0,0.695,0.332)*core*power;
			gleam+=vec3(0.397,0.066,0.011)*lip*power*(1.0-n.y*0.65);
			metal=0.62;
			rough=0.27+0.17*casting;
		}
	}else{
		float pits=grain((world.xz+world.yy*0.53)*115.0);
		ink=mix(vec3(0.39,0.175,0.072),vec3(0.872,0.563,0.239),pits)*finish.y*side;
		gleam=vec3(0.63,0.391,0.172)*(0.74*spec+0.26*grazing);
		if(k==4){ ink*=vec3(0.21,0.19,0.27); }
		if(k==5){ ink=vec3(0.61,0.047,0.024)*finish.y*side; }
		gleam+=vec3(0.48,0.113,0.024)*(0.48*beat+snap)*grazing;
		metal=0.77;
		rough=0.23+0.14*pits;
	}
	ALBEDO=ink*0.46;
	EMISSION=ink*0.85+gleam;
	METALLIC=metal;
	ROUGHNESS=rough;
}
"""
