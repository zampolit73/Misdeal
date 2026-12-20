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
		_steeple(Vector3(-9.72, 3.76, -17.0), 0.42, 1.98)
		_steeple(Vector3(-7.12, 2.51, -13.0), 0.29, 1.03)
		_house(Vector3(-7.96, 1.82, -11.6), 1.53, 0.67, 1)
		_house(Vector3(-6.09, 1.46, -10.9), 1.46, 0.72, 2)
	else:
		_steeple(Vector3(8.69, 3.22, -17.3), 0.45, 2.10)
		_steeple(Vector3(9.88, 3.62, -16.9), 0.25, 1.86)
		_house(Vector3(7.85, 1.94, -12.2), 1.22, 0.74, 2)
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
		var break_line := p+Vector3.UP*height*0.14
		_panel(p+a*1.26,p+b*1.26,break_line+b*0.79,break_line+a*0.79,SLATE,0.87*shade)
		_panel(break_line+a*0.79,break_line+b*0.79,tip+b*0.035,tip+a*0.035,SLATE,shade)
		# Little spires over the corners break the outline of the eaves.
		if i%2 == 0:
			var foot := p+a*1.01
			var peak := foot+Vector3.UP*0.33*height
			var wing := (b-a)*0.24
			_panel(foot-wing,foot+wing,peak,peak,SLATE,0.85)
			_wall(peak,0.022,0.084,CORNICE,0.80)
		# Real faces around the drum, including the shadowed side revealed on lean.
		if i in [0,1,7]:
			var bottom := p+Vector3.DOWN*radius*1.49
			var high := Vector3.UP*radius*1.39
			_panel(bottom+a*1.014,bottom+b*1.014,bottom+b*1.014+high,bottom+a*1.014+high,LIT,0.38 if i else 0.89)
			var buttress := p+a*1.055
			_panel(buttress+Vector3.DOWN*3.9,buttress+(b-a)*0.11+Vector3.DOWN*3.9,
				buttress+(b-a)*0.11,buttress,CORNICE,0.54*shade)
			if i == 0:
				var slit := bottom+Vector3.DOWN*radius*2.04
				_panel(slit+a*0.80+b*0.23,slit+a*0.23+b*0.80,
					slit+a*0.23+b*0.80+high*0.57,slit+a*0.80+b*0.23+high*0.57,LIT,0.54)
	_wall(p+Vector3.UP*(height-0.04),0.034,0.25,SLATE)
	_wall(p+Vector3.UP*(height+0.04),0.088,0.06,CORNICE)

func _house(p: Vector3, span: float, height: float, lit: int) -> void:
	var edge := Vector3.RIGHT*span*0.5
	var ridge := Vector3(0,height,-0.42)
	_wall(p+Vector3.DOWN*3.0,span,3.0,STONE,0.73)
	_panel(p-edge,p+edge,p+edge+ridge,p-edge+ridge,SLATE,0.97)
	# Solid gable ends prevent a floating triangular roof when seen on the bias.
	for end: Vector3 in [p-edge,p+edge]:
		var rear := end+Vector3.FORWARD*0.84
		_panel(end,rear,end+ridge,end+ridge,STONE,0.62)
		_panel(end+Vector3.DOWN*3.0,rear+Vector3.DOWN*3.0,rear,end,STONE,0.64)
	_wall(p+ridge,span+0.041,0.042,CORNICE,0.88)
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
	float veil=(0.10+0.21*low+0.66*bank*smoothstep(0.18,0.90,wisp))*(0.31+0.69*depth);
	// Variation follows the surfaces. Use broad values at 960 px to avoid crawling.
	vec2 stone=site.xy+vec2(site.z*0.37,0.0);
	float worn=vapor(stone*7.5);
	float fleck=vapor(stone*14.3);
	float texture_value=0.65+0.44*worn+0.32*fleck;
	vec3 lantern=vec3(0.0);
	if(kind>0.5){
		float dx=abs(UV.x-0.5);
		float dy=UV.y-0.5;
		lantern=vec3(0.105,0.033,0.008)*exp(-dx*dx*21.0-dy*dy*3.6);
	}
	vec3 ink;
	if (kind<0.5) {
		vec3 paint=texture(skyline,UV).rgb;
		ink=paint*vec3(0.55,0.66,0.78)+vec3(0.021,0.048,0.089)*(0.57+0.71*n);
	} else if (kind<1.5) {
		float ashlar=0.83+0.17*vapor(floor(stone*vec2(5.0,8.0)));
		ink=vec3(0.070,0.079,0.117)*value*texture_value*ashlar;
		ink+=vec3(0.10,0.026,0.006)*smoothstep(0.62,1.0,UV.y)*worn;
	} else if (kind<2.5) {
		vec2 tile=stone*vec2(7.2,9.5);
		tile.x+=0.5*mod(floor(tile.y),2.0);
		float slate=hash_at(floor(tile));
		float course=0.73+0.34*slate+0.21*fleck;
		float frost=smoothstep(0.68,0.99,fract(tile.y+0.19*slate))*worn;
		float rim=1.0-smoothstep(0.0,0.095,min(UV.x,1.0-UV.x));
		ink=vec3(0.068,0.099,0.155)*value*course*texture_value;
		ink+=vec3(0.053,0.079,0.127)*(frost+0.45*rim)*value;
		ink+=vec3(0.102,0.024,0.003)*smoothstep(0.72,1.0,UV.y)*worn;
	} else if (kind<3.5) {
		// Two tapering lancets share a dark central mullion.
		vec2 cell=vec2(abs(UV.x-0.5),UV.y);
		float aperture=abs(cell.x-0.19)+0.16*pow(max(1.0-cell.y,0.0),4.0);
		float glass=(1.0-smoothstep(0.086,0.161,aperture))*smoothstep(0.0,0.13,cell.y)
			*(1.0-smoothstep(0.81,0.95,cell.y));
		glass*=0.62+0.38*smoothstep(0.0,0.09,abs(UV.y-0.60));
		float pulse=0.91+0.09*sin(2.13*drift+site.x*9.0+site.z*3.0);
		ink=vec3(0.032,0.041,0.073)+value*pulse*(vec3(0.90,0.38,0.11)*glass*(0.74+0.53*fleck)
			+vec3(0.36,0.066,0.007)*exp(-6.0*dot(UV-0.5,UV-0.5))+lantern);
	} else {
		ink=vec3(0.111,0.150,0.201)*value;
	}
	// A weak amber halo in the mist surrounds each lantern. Project from
	// its fixed location so light rolls off towards the nearer roofs.
	vec3 anchor=site.x<0.0 ? vec3(-9.72,2.54,-16.65) : vec3(8.69,2.02,-16.95);
	vec2 glow=q-(anchor.xy-vec2(0.0,3.99))*(18.85/(7.85-anchor.z));
	float scatter=exp(-dot(glow,glow)*2.83)*smoothstep(0.05,0.53,depth);
	ALBEDO=mix(ink,vec3(0.208,0.313,0.461),veil)+vec3(0.17,0.041,0.008)*scatter;
}
"""
