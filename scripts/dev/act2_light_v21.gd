extends "res://scripts/dev/act2_sole_v20.gd"
## F6 only. Light the plate under the actors, particles and readouts.
var light_enabled := true
var road_light: ShaderMaterial

func _ready() -> void:
	super._ready()
	if not light_enabled: return
	var program := Shader.new()
	program.code = "shader_type canvas_item;\n"+CLEARING_FUNCTION+DAYLIGHT
	road_light = ShaderMaterial.new()
	road_light.shader = program
	road_light.set_shader_parameter("forest",road_card.id==PINES)
	battle_backdrop.material = road_light

func _process(delta: float) -> void:
	var previous := seconds
	super._process(delta)
	if road_light != null and seconds != previous:
		road_light.set_shader_parameter("clock_s",seconds)

const DAYLIGHT := """
uniform bool forest = false;
uniform float clock_s = 0.0;

float seed_value(vec2 p){
	vec3 v = fract(p.xyx * vec3(.1031,.1030,.0973));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float field(vec2 p){
	vec2 a = floor(p);
	vec2 f = smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(seed_value(a),seed_value(a+vec2(1.,0.)),f.x),
		mix(seed_value(a+vec2(0.,1.)),seed_value(a+vec2(1.)),f.x),f.y);
}
float band(float x,float c,float w){
	return 1.0-smoothstep(0.0,w,abs(x-c));
}
vec3 grove(vec3 base,vec2 p,float t){
	// Occlusion breaks into smaller shapes as the beam reaches the floor.
	float ground = smoothstep(278.,350.,p.y);
	float axis = p.x + 1.19*(p.y-230.);
	float sway = sin(t*1.36)*14.+sin(t*.82+1.1)*9.;
	float split = axis + sway + sin(axis*.017+t)*6.;
	float opening = band(split,862.,166.)+.76*band(split,1024.,89.)+.58*band(split,631.,95.);
	float slits = .54+.46*field(vec2(split*.037,t*.25));
	vec2 q = vec2((axis+sway)/112.,p.y/46.);
	float leaves = field(q+vec2(t*.12,0.))*.67 + field(q*2.9+vec2(0.,t*.21))*.33;
	float holes = smoothstep(.27,.68,leaves);
	float rays = opening*slits*(.78+.22*sin(t*1.13));
	float shafts = rays*(1.-ground)*smoothstep(.04,.25,base.r);
	float pools = ground*(.80*rays+.30*band(split,900.,480.))*(.24+holes);
	float edge = smoothstep(320.,605.,abs(p.x-642.));
	vec3 shade = base * (vec3(1.)-ground*(.12+.29*edge)*vec3(1.,.74,.35));
	return shade+vec3(.23,.168,.084)*(shafts+.92*pools)*(.52+base.r);
}
vec3 quarry(vec3 base,vec2 p,float t){
	// Wind moves right to left. The cloud breaks across the pale strata.
	vec2 q = vec2(p.x+81.*t,p.y*2.25);
	float roll = .7*field(q/295.)+.3*field(q/116.);
	float cut = p.x-1.52*(p.y-290.)+146.*sin(t*.59-1.25)+(roll-.5)*290.;
	float sun = 1.-smoothstep(144.,418.,abs(cut-397.));
	float stone = smoothstep(.14,.69,base.r);
	float edge = smoothstep(305.,642.,abs(p.x-640.));
	float shadow = (.72+.28*roll)*(1.-sun)+.19*edge;
	vec3 shade = base*(vec3(1.)-vec3(.32,.245,.134)*shadow);
	return shade+sun*stone*vec3(.092,.065,.022);
}
void fragment(){
	vec2 p = UV*vec2(1280.,720.);
	vec3 base = COLOR.rgb;
	if(forest){base = clearing(base,p);}
	float mask = smoothstep(182.,265.,p.y)*(1.-smoothstep(550.,705.,p.y));
	float amount = mask*smoothstep(0.,.85,clock_s);
	if(amount>0.){
		vec2 cell = floor(p*.5)*2.;
		vec3 lit = forest ? grove(base,cell,clock_s) : quarry(base,cell,clock_s);
		base = mix(base,lit,amount);
	}
	COLOR.rgb = base;
}
"""
