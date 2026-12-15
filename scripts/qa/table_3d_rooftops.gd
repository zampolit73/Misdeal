extends MeshInstance3D
## One opaque surface per opening. The D416 skyline sits behind two rows of
## roofs. World positions here are in the hall's coordinates before SEAT.
const SKY := 0
const STONE := 1
const SLATE := 2
const LIT := 3
const CORNICE := 4
var _vertex_count := 0
var _batch := SurfaceTool.new()
var _night := ShaderMaterial.new()

func build(side: float, city: Image) -> void:
	name = "WestBelfry" if side < 0.0 else "EastBelfry"
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Shift the vanishing points slightly. The sky remains fixed in the world.
	_wall(Vector3(-11.31 if side < 0 else 12.32, -2.62, -23.0), 9.50, 11.50, SKY)
	if side < 0.0:
		_steeple(Vector3(-9.74, 3.86, -17.0), 0.44, 2.28)
		_steeple(Vector3(-7.12, 2.51, -13.0), 0.29, 1.03)
		_house(Vector3(-7.96, 1.82, -11.6), 1.53, 0.67, 1)
		_house(Vector3(-6.09, 1.46, -10.9), 1.46, 0.72, 2)
	else:
		_steeple(Vector3(8.77, 3.05, -17.3), 0.51, 1.69)
		_steeple(Vector3(9.94, 2.87, -16.9), 0.26, 1.52)
		_house(Vector3(7.85, 2.18, -12.2), 1.26, 0.87, 2)
		_house(Vector3(6.65, 1.62, -11.4), 1.27, 0.46, 0)
		_house(Vector3(6.02, 1.37, -10.5), 0.93, 0.68, 1)
	mesh = _batch.commit()
	_batch.clear()
	_night.shader = Shader.new()
	_night.shader.code = NIGHT_SHADER
	_night.set_shader_parameter("skyline", ImageTexture.create_from_image(city))
	material_override = _night

func set_drift(seconds: float) -> void:
	_night.set_shader_parameter("drift", seconds)

func _panel(a: Vector3, b: Vector3, c: Vector3, d: Vector3, finish: int, value: float) -> void:
	var first := _vertex_count
	_batch.set_uv2(Vector2(finish, value))
	var points := [a,b,c,d]
	var corners := [Vector2(0,1),Vector2(1,1),Vector2(1,0),Vector2(0,0)]
	var count := 3 if c == d else 4
	for i: int in range(count):
		_batch.set_uv(corners[i])
		_batch.add_vertex(points[i])
	for offset: int in ([0,1,2] if count == 3 else [0,1,2,0,2,3]):
		_batch.add_index(first+offset)
	_vertex_count += count

func _wall(p: Vector3, w: float, h: float, finish: int, value := 1.0) -> void:
	var half_span := Vector3.RIGHT*(w*0.5)
	var rise := Vector3.UP*h
	_panel(p-half_span, p+half_span, p+half_span+rise, p-half_span+rise, finish, value)

func _steeple(p: Vector3, radius: float, height: float) -> void:
	# Faceted lantern, projecting string courses, then a slate octagonal spire.
	for i: int in range(8):
		var a := Vector3(sin((i-0.5)*PI/4),0,cos((i-0.5)*PI/4))*radius
		var b := a.rotated(Vector3.UP,PI/4)
		var shade := 0.62+0.47*absf(sin((i+0.23)*PI/4))
		_panel(p+a+Vector3.DOWN*4.6,p+b+Vector3.DOWN*4.6,p+b,p+a,STONE,shade)
		for h: float in [0.0,-radius*1.57,-radius*1.83]:
			var band := p+Vector3.UP*h
			_panel(band+a*1.09,band+b*1.09,band+b*1.09+Vector3.UP*0.06,band+a*1.09+Vector3.UP*0.06,CORNICE,shade)
		var tip := p+Vector3.UP*height
		_panel(p+a*1.21,p+b*1.21,tip+b*0.035,tip+a*0.035,SLATE,shade)
		# Real faces around the drum, including the shadowed side revealed on lean.
		if i in [0,1,7]:
			var bottom := p+Vector3.DOWN*radius*1.49
			var high := Vector3.UP*radius*1.39
			_panel(bottom+a*1.014,bottom+b*1.014,bottom+b*1.014+high,bottom+a*1.014+high,LIT,0.56 if i else 1.0)
	_wall(p+Vector3.UP*(height-0.04),0.034,0.25,SLATE)
	_wall(p+Vector3.UP*(height+0.04),0.088,0.06,CORNICE)

func _house(p: Vector3, span: float, height: float, lit: int) -> void:
	var edge := Vector3.RIGHT*span*0.5
	var ridge := Vector3(0,height,-0.42)
	_wall(p+Vector3.DOWN*3.0,span,3.0,STONE,0.73)
	_panel(p-edge,p+edge,p+edge+ridge,p-edge+ridge,SLATE,0.97)
	_panel(p+edge,p+edge+Vector3.FORWARD*0.84,p+edge+ridge,p+edge+ridge,STONE,0.72)
	_panel(p-edge,p-edge+Vector3.FORWARD*0.84,p-edge+ridge,p-edge+ridge,STONE,0.65)
	_wall(p+Vector3.BACK*0.012,span+0.046,0.043,CORNICE,0.81)
	var chimney := p+Vector3(-0.27*span,height*0.67,-0.39)
	_wall(chimney,0.139,0.48,STONE)
	_wall(chimney+Vector3(0,0.43,0.01),0.188,0.063,CORNICE)
	for i: int in range(3):
		var window := p+Vector3((i-1)*span*0.27,-0.49,0.025)
		_wall(window,0.21,0.40,LIT,0.86 if i == lit else 0.10)

const NIGHT_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D skyline : source_color, filter_linear_mipmap, repeat_disable;
uniform float drift;
varying vec3 site;
varying vec2 surface;
float hash_at(vec2 p) {
	vec3 a=fract(p.xyx*vec3(0.1031,0.1030,0.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float vapor(vec2 p) {
	vec2 i=floor(p);
	vec2 v=smoothstep(vec2(0),vec2(1),fract(p));
	return mix(mix(hash_at(i),hash_at(i+vec2(1,0)),v.x),
		mix(hash_at(i+vec2(0,1)),hash_at(i+vec2(1)),v.x),v.y);
}
void vertex() {
	site=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	surface=UV2;
}
void fragment() {
	float kind=surface.x;
	float value=surface.y;
	// Height haze and two drifting layers. Integrate only on visible opaque
	// surfaces so the hall, candles and dealer never receive a fog overlay.
	float depth=smoothstep(9.6,23.0,-site.z);
	vec2 q=(site.xy-vec2(0.0,3.99))*(18.85/(7.85-site.z));
	vec2 wind=q*vec2(1.05,3.24)-vec2(0.24,0.031)*drift;
	float n=vapor(wind*0.59+vec2(0.0,drift*0.053));
	float wisp=vapor(wind+1.72*n)*0.64+vapor(2.06*wind+vec2(n,drift*0.15))*0.36;
	float low=1.0-smoothstep(-3.2,0.35,q.y);
	float bank=exp(-pow(abs(q.y+1.81+0.52*(n-0.5)),2.0)*1.45);
	float veil=(0.08+0.19*low+0.61*bank*smoothstep(0.18,0.90,wisp))*(0.28+0.72*depth);
	vec3 ink;
	if (kind<0.5) {
		vec3 paint=texture(skyline,UV).rgb;
		ink=paint*vec3(0.55,0.66,0.78)+vec3(0.024,0.069,0.117)*(0.67+0.59*n);
	} else if (kind<1.5) {
		ink=vec3(0.047,0.060,0.100)*value;
	} else if (kind<2.5) {
		float course=0.84+0.16*cos(site.y*76.0);
		ink=vec3(0.057,0.090,0.146)*value*course;
	} else if (kind<3.5) {
		// Two tapering lancets share a dark central mullion.
		vec2 cell=vec2(abs(UV.x-0.5),UV.y);
		float aperture=abs(cell.x-0.19)+0.16*pow(max(1.0-cell.y,0.0),4.0);
		float glass=(1.0-smoothstep(0.086,0.161,aperture))*smoothstep(0.0,0.13,cell.y)
			*(1.0-smoothstep(0.81,0.95,cell.y));
		float pulse=0.91+0.09*sin(2.13*drift+site.x*9.0+site.z*3.0);
		ink=vec3(0.032,0.041,0.073)+value*pulse*(vec3(0.88,0.33,0.10)*glass
			+vec3(0.24,0.041,0.004)*exp(-8.0*dot(UV-0.5,UV-0.5)));
	} else {
		ink=vec3(0.111,0.150,0.201)*value;
	}
	ALBEDO=mix(ink,vec3(0.246,0.379,0.536),veil);
}
"""
