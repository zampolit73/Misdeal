extends "res://scripts/dev/act2_marks_v17.gd"
## F6 only. Both sides keep V17's floor, visual lanes and captions.
var wind_enabled := true
var litter: Node2D
var chalk: ShaderMaterial
var seconds := 0.0

func _ready() -> void:
	super._ready()
	if not wind_enabled: return
	if road_card.id == PINES:
		litter = Node2D.new()
		litter.name = "PineLitter"
		battle_backdrop.add_child(litter)
		litter.draw.connect(_leaves)
	else:
		var sheet := ColorRect.new()
		sheet.name = "ChalkDrift"
		sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sheet.position = Vector2(0,552)
		sheet.size = Vector2(1280,144)
		var shader := Shader.new()
		shader.code = CHALK
		chalk = ShaderMaterial.new()
		chalk.shader = shader
		sheet.material = chalk
		battle_backdrop.add_child(sheet)

func _process(delta: float) -> void:
	super._process(delta)
	if not wind_enabled or get_tree().paused or seconds == combat_elapsed: return
	seconds = combat_elapsed
	if litter != null: litter.queue_redraw()
	if chalk != null: chalk.set_shader_parameter("seconds",seconds)

func _leaves() -> void:
	if seconds <= 0.0: return
	# Each group rolls, rises and settles. The shadow stays on the road.
	for i in 15:
		var age := fposmod(seconds - (i%5)*0.14 - floorf(i/5.0)*1.95,6.5)
		if age > 3.12: continue
		var u := age/3.12
		var a := smoothstep(0.0,0.12,u)*(1.0-smoothstep(0.76,1.0,u))
		var phase := age*(6.3+i%4)+i
		var x := 76.0+float(i*179%684)+smoothstep(0,1,u)*(325+i%3*51)+sin(phase)*11
		var y := 610.0+i*31%64-20.0*u+8.0*sin(age*3+i)
		var h := sin(u*PI)*(9.0+(25+i%4*6)*absf(sin(age*3.2+i)))
		var at := Vector2(x,y-h).round()
		var axis := Vector2(cos(phase),sin(phase)*0.57).normalized()
		var cross_axis := axis.orthogonal()
		var span := 5.0+i%4
		var width := 1.0+absf(cos(phase*1.4))*2.9
		var tint := Color("b95f28") if i%3 else Color("db9341")
		tint.a = a
		litter.draw_rect(Rect2(roundf(x)-5,roundf(y),11,2),Color(0.045,0.021,0.012,a*0.48))
		for j in range(-3,4):
			var center := at+axis*(span*j/3.0)
			var side := cross_axis*width*(1.0-absf(j)/4.0)
			litter.draw_line((center-side).round(),center.round(),tint.darkened(0.52),2.5)
			litter.draw_line(center.round(),(center+side).round(),tint,2.5)
		litter.draw_line(at,(at-axis*(span+3)).round(),Color(0.24,0.105,0.045,a),1.5)

# Sheared, layered chalk rolling over the foreground stones.
const CHALK := """
shader_type canvas_item;
uniform float seconds = 0.0;
float grain(vec2 p){
	vec3 v = fract(p.xyx * vec3(.1031,.1030,.0973));
	v += dot(v, v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float cloud(vec2 q){
	vec2 p = floor(q);
	vec2 f = smoothstep(vec2(0.),vec2(1.),fract(q));
	return mix(mix(grain(p),grain(p+vec2(1.,0.)),f.x),
		mix(grain(p+vec2(0.,1.)),grain(p+vec2(1.)),f.x),f.y);
}
void fragment(){
	vec2 p = floor(UV*vec2(640.,72.))*2.;
	float t = seconds;
	float amount = 0.;
	for(int i=0;i<3;i++){
		float k = float(i);
		float age = mod(t+2.4*k,7.2);
		float x = p.x-1540.+age*323.+k*27.;
		float y = p.y-52.-k*17.+12.*sin(x*.014+t+k);
		vec2 uv = vec2(x*.012+t*.8,y*.042+t*.43);
		float plume = cloud(uv)*.61+cloud(uv*2.7)*.28+cloud(uv*6.)*.11;
		float edge = length(vec2(x/400.,y/44.));
		amount += smoothstep(.17,.84,plume)*(1.-smoothstep(.12,1.,edge))
			*smoothstep(0.,1.,age)*(1.-smoothstep(5.3,7.2,age));
	}
	float fade = smoothstep(0.,.65,t)*smoothstep(0.,22.,p.y)*(1.-smoothstep(115.,142.,p.y));
	COLOR = vec4(.97,.89,.76,amount*fade*.55);
}
"""
