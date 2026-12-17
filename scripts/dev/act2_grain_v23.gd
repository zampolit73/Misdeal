extends "res://scripts/dev/act2_deck_battle.gd"
## Two approved V7 plates. Keep weather and threshold light below every unit.
const ROAD := "act2_sack_under_canvas"
const STOREHOUSE := "act2_sealed_granary"
var weather_enabled := true
var grain_pass: Node2D
var grain_material: ShaderMaterial
var grain_time := 0.0

static func plate(key: String) -> Texture2D:
	return load(APPROVED_ARENAS[key].plate) as Texture2D

func _ready() -> void:
	super._ready()
	assert(isolated_encounter_review and road_card.id in [ROAD,STOREHOUSE])
	assert(battle_backdrop.texture == plate(road_card.id))
	if not weather_enabled: return
	var program := Shader.new()
	program.code = WEATHER
	grain_material = ShaderMaterial.new()
	grain_material.shader = program
	grain_material.set_shader_parameter("wet",road_card.id==ROAD)
	battle_backdrop.material = grain_material
	grain_pass = Node2D.new()
	grain_pass.name = "FieldWeather"
	battle_backdrop.add_child(grain_pass)
	grain_pass.draw.connect(_weather_marks)

func _process(delta: float) -> void:
	super._process(delta)
	if not weather_enabled or get_tree().paused or combat_elapsed == grain_time: return
	grain_time = combat_elapsed
	grain_material.set_shader_parameter("elapsed_s",grain_time)
	grain_pass.queue_redraw()

func _weather_marks() -> void:
	var t := grain_time
	var weight := smoothstep(0.,0.62,t)
	if weight<=0.: return
	if road_card.id==ROAD:
		# Drops follow a common wind. Leave the upper HUD and readouts clear.
		for i in 128:
			var v := 320.+float(i*79%310)
			var y := fposmod(i*197.7+t*v,560.)+155.
			var x := fposmod(i*673.7-y*0.28-t*32.,1320.)-20.
			var opacity := weight*smoothstep(176.,232.,y)*(1.-smoothstep(635.,714.,y))
			var point := Vector2(x,y).round()
			grain_pass.draw_line(point,point+Vector2(-0.33,1.)*(7+i%9),Color(.74,.84,.94,opacity*(.13+.04*(i%4))),1.)
		for i in 26:
			var age := fposmod(t*(1.2+i%5*.15)+i*.617,1.)
			var x := 188.+i*163%625
			var y := 546.-.222*x+float(i*59%22)-11.
			var at := Vector2(x,y).round()
			var a := weight*(1.-age)
			grain_pass.draw_set_transform(at,0.,Vector2(1.,.27))
			grain_pass.draw_arc(Vector2.ZERO,2.+age*14.,.15,2.83,10,Color(.84,.78,.67,.53*a),1.5)
			grain_pass.draw_arc(Vector2.ZERO,2.+age*14.,3.54,5.92,9,Color(.69,.78,.9,.38*a),1.4)
		grain_pass.draw_set_transform(Vector2.ZERO)
	else:
		# Chaff lifts off the sill and settles in the lee of the barn.
		for i in 44:
			var age := fposmod(t*(.21+.024*(i%6))+i*.618,1.)
			var phase := i*8.42+t*4.
			var x := 264.+i*77%109+age*(242.+i*61%366)
			var y := 334.+age*(173.+i*33%160)-(41.+i%7*9.)*sin(PI*age)+sin(phase)*8.
			var a := weight*sin(age*PI)*(.44+.34*cos(phase))
			var point := Vector2(x,y).round()
			var axis := Vector2(cos(phase),.55*sin(phase))
			grain_pass.draw_line(point,point+axis*(3+i%6),Color(1.,.75,.36,a),1.6)

const WEATHER := """
shader_type canvas_item;
uniform bool wet = false;
uniform float elapsed_s = 0.;
float patch_light(vec2 q,vec2 radius){
	return 1.-smoothstep(0.,1.,length(q/radius));
}
void fragment(){
	vec2 p=floor(UV*vec2(640.,360.))*2.;
	float t=elapsed_s;
	vec3 base=COLOR.rgb;
	vec3 lit=base;
	float floor_mix=smoothstep(228.,363.,p.y)*(1.-smoothstep(560.,709.,p.y));
	if(wet){
		float bend=p.y-546.+.222*p.x;
		float stripe=1.-smoothstep(14.,122.,abs(bend));
		float sheen=smoothstep(.135,.42,base.r)*(.72+.28*sin(p.y*1.8+t*3.+sin(p.x*.08)));
		float sky=patch_light(p-vec2(922.,270.),vec2(242.,155.));
		float glint=patch_light(p-vec2(839.,349.),vec2(319.,126.));
		lit+=floor_mix*vec3(.06,.107,.167)*(.32+stripe*.43+sheen*1.8)*(.62+.38*sin(p.x*.006+t*.91));
		lit+=vec3(.38,.194,.065)*(glint*sheen*1.43+sky*(.14+base.r*.68));
	}else{
		vec2 d=p-vec2(317.,320.);
		float ember=.9+.07*sin(t*4.7)+.03*sin(t*9.2);
		float door=patch_light(d,vec2(134.,145.));
		float slit=patch_light(d-vec2(0.,3.),vec2(44.,5.));
		float run=max(0.,d.y);
		float spill=patch_light(vec2(d.x-run*.82,run),vec2(52.+run*.83,296.))*smoothstep(0.,16.,d.y);
		float beam=patch_light(vec2(p.x+1.39*(p.y-249.)-928.+42.*sin(t*.92),p.y-349.),vec2(315.,324.));
		lit+=vec3(.41,.216,.064)*ember*(door*.53+slit+spill*(.39+base.r));
		lit+=vec3(.214,.152,.079)*beam*(.37+base.r);
		lit+=floor_mix*vec3(.035,.038,.055);
	}
	float fade=smoothstep(0.,.84,t)*smoothstep(179.,236.,p.y);
	COLOR.rgb=mix(base,lit,fade);
}
"""
