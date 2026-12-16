extends "res://scripts/dev/act2_readability_v14.gd"
## F6 only. The V13 plates share the existing backdrop clock. All motion is
## behind the actors and above the combat strip. Never consume a gameplay roll.
const TRAIL := "act2_snare_on_trail"
const FORK := "act2_broken_signpost"
const KNOT := Vector2(702, 191)
var scenery: Node2D
var forest := false
var last_draw := -1

static func plate(id: String) -> Texture2D:
	var path := "res://docs/qa/arena_scale_pass/%s/%s.webp" % [
		"v15" if id==FORK else "v14",id.trim_prefix("act2_")]
	var image := Image.new()
	if image.load_webp_from_buffer(FileAccess.get_file_as_bytes(path))!=OK or image.get_size()!=Vector2i(1280,720):
		return null
	return ImageTexture.create_from_image(image)

func _ready() -> void:
	super._ready()
	assert(isolated_encounter_review)
	var image := plate(road_card.id)
	if image==null:
		push_error("Missing QA plate for "+road_card.id)
		return
	battle_backdrop.texture = image
	if road_card.id not in [TRAIL,FORK]:
		return
	forest = road_card.id==TRAIL
	var shader := Shader.new()
	shader.code = AIR
	var light := ShaderMaterial.new()
	light.shader = shader
	light.set_shader_parameter("forest",forest)
	battle_backdrop.living_material = light
	battle_backdrop.set_living_enabled(battle_backdrop.living_enabled)
	scenery = Node2D.new()
	scenery.name = "PathWind"
	battle_backdrop.add_child(scenery)
	scenery.draw.connect(_paint)
	scenery.visible = battle_backdrop.living_enabled

func set_study_visible(enabled: bool) -> void:
	super.set_study_visible(enabled)
	if enabled and forest and trap_armed and is_instance_valid(_trap_progress):
		_trap_progress.default_color = Color("ffd08c")
	if not is_instance_valid(scenery):
		return
	if battle_backdrop.living_enabled!=enabled:
		battle_backdrop.set_living_enabled(enabled)
	scenery.visible = enabled
	var frame := floori(battle_backdrop.living_elapsed*30.0)
	if frame!=last_draw:
		last_draw = frame
		scenery.queue_redraw()

func _paint() -> void:
	var t: float = battle_backdrop.living_elapsed
	if forest:
		for i in 17:
			_leaf(i,t)
	else:
		_wheat(t)
		_streamer(t,0)
		_streamer(t,1)
		_chaff(t)

# A curled blade turns edge-on and flashes its lighter underside. The two
# banks feed different wind lanes, leaving the opening in the trail clear.
func _leaf(i: int,t: float) -> void:
	var offset := float(i)*2.39996
	var u := fposmod(t/(3.1+0.65*sin(offset))+0.61803*i,1.0)
	var phase := 2.65*t+offset
	var roll := cos(4.8*t+offset*3.4)
	var x := 80.0+fposmod(139.1*i,929.0)+133.0*u+24.0*sin(phase)+11.0*sin(phase*0.53)
	var y := 100.0+u*183.0+8.0*sin(phase*1.7)
	var gain := smoothstep(0,0.16,u)*(1.0-smoothstep(0.86,1.0,u))
	var radius := 3.4+1.25*cos(offset)+1.4*u
	var p := Vector2(x,y).round()
	var along := Vector2.from_angle(0.68+0.91*sin(phase)+0.55*roll)*radius
	var fold := along.orthogonal()*(0.17+0.31*absf(roll))
	var color := Color("e09346").lerp(Color("863519"),0.5+0.45*roll)
	color.a = 0.91*gain
	var tip := p+along
	var base := p-along
	scenery.draw_colored_polygon(PackedVector2Array([base,p-fold,tip,p+fold]),color)
	scenery.draw_line(base,tip,color.lightened(0.26),1.0)
	scenery.draw_line(base,base-0.42*along+fold*0.4,color.darkened(0.44),1.0)

# Length-constrained segments follow the tie on the sign. Tension
# propagates to the two frayed tips with different phase delays.
func _streamer(t: float,index: int) -> void:
	var wind := 0.5+0.5*sin(2.7*t+0.42*sin(t*1.7))
	var p := KNOT+Vector2(0,index*2)
	var upper := p-Vector2(0,2)
	var lower := p+Vector2(0,2)
	var base := Color("8f241b") if index==0 else Color("b43921")
	for j in range(1,15):
		var u := j/14.0
		var wave := 8.2*u-6.1*t+index*0.84
		var a := 0.64-0.37*index-0.36*wind+sin(wave)*(0.17+0.54*u)+0.12*cos(2*wave)
		var direction := Vector2.from_angle(a)
		p += direction*(3.02+0.65*index)
		var across := -direction.orthogonal()*(2.2+1.2*sin(PI*u)-1.1*u+0.55*cos(wave))
		var top := p-across
		var bottom := p+across
		var cloth := base*(0.82+0.19*sin(wave)+0.11*cos(2*wave))
		cloth.a = 1.0
		scenery.draw_colored_polygon(PackedVector2Array([upper,top,bottom,lower]),cloth)
		scenery.draw_line(upper,top,cloth.lightened(0.13),1.0)
		scenery.draw_line(lower,bottom,cloth.darkened(0.43),1.0)
		upper = top
		lower = bottom
	for end: Vector2 in [upper,lower]:
		scenery.draw_line(end,end+Vector2(4,2.4*sin(t*8.0+end.y)),base,1.0)

func _wheat(t: float) -> void:
	for i in 175:
		var x := 459.0+fposmod(i*97.81,459.0)
		if x>630 and x<764: continue
		var y := 170.0+fposmod(37.73*i,38.0)
		if y>183.0+0.32*minf(x-459.0,918.0-x): continue
		var gust := sin(0.036*x-4.7*t+0.061*y)
		var size := 3.0+0.125*(y-167.0)
		var bend := 0.49+0.40*gust+0.16*sin(i+t*6.2)
		var stalk := Vector2(sin(bend),-cos(bend))*size
		var p := Vector2(x,y)
		scenery.draw_line(p,p+stalk,Color(0.48,0.235,0.087,0.62),1.0)
		scenery.draw_line(p+stalk,p+1.55*stalk,Color(1,0.73,0.32,0.43+0.25*gust),1.4)

func _chaff(t: float) -> void:
	for i in 28:
		var u := fposmod(t*(0.24+0.061*sin(i))+i*0.618,1.0)
		var x := 213.0+fposmod(i*173.31,732.0)+172.0*u
		var y := 261.0-78.0*u+17.0*sin(t*2.95+i*1.95)
		var p := Vector2(x,y)
		var lit := Color(1.0,0.74,0.37,0.65*sin(PI*u))
		scenery.draw_line(p,p+Vector2(2.8,1.7*sin(6.6*t+i)),lit,1.25)

# No texture coordinates animate. Restrict reflected sky to the distant
# ravine and the passage of sunlight to ripe grain behind the fence.
const AIR := """
shader_type canvas_item;
uniform bool forest;
uniform float elapsed;
float hash(vec2 p){
	vec3 q=fract(p.xyx*vec3(.1031,.1030,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float cloud(vec2 p){
	vec2 i=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void fragment(){
	vec2 p=UV*vec2(1280.,720.);
	vec3 col=COLOR.rgb;
	float t=elapsed;
	if(p.y<295.0 && p.y>85.0){
		if(forest && p.x>220. && p.x<1080.){
			vec2 g=(p-vec2(686.,183.))/vec2(208.,58.);
			float soft=1.0-smoothstep(0.48,1.75,length(g));
			float body=cloud(vec2(p.x*0.012-t*0.48,p.y*0.041+t*0.14));
			float wisp=cloud(vec2(p.x*0.026-t*0.86,p.y*0.089+body));
			float veil=smoothstep(0.28,0.86,0.68*body+0.32*wisp);
			float depth=smoothstep(87.,155.,p.y)*(1.0-smoothstep(214.,273.,p.y));
			float cool=smoothstep(-0.026,0.058,col.b-col.r);
			float shaft=exp(-pow(abs((p.x+0.57*p.y-811.+9.*sin(t*0.7))/31.),2.));
			col=mix(col,vec3(.57,.69,.78),soft*depth*(.34+.66*cool)*(.27*veil+.092*shaft));
			float wet=smoothstep(.31,.64,col.b)*smoothstep(.0,.085,col.b-col.r);
			col+=vec3(.31,.36,.41)*soft*wet*(.5+.5*sin(0.23*p.x+0.59*p.y+t*4.5));
		}else if(!forest && p.y>135. && p.y<256.){
			// Replace only the painted loose tails with adjacent grain so
			// the knot has two moving ends, with no static duplicate below.
			vec2 d=p-vec2(703.,192.);
			if(d.x>2. && d.x<44. && d.y>-2. && d.y<34.){
				float tails=1.-smoothstep(3.6,6.2,abs(d.y-0.31*d.x));
				float low=1.-smoothstep(4.9,7.9,abs(d.y-1.03*d.x));
				float cut=max(tails*(1.-smoothstep(37.,43.,d.x)),low*(1.-smoothstep(30.,34.,d.y)));
				cut*=smoothstep(2.,4.4,d.x)*smoothstep(-2.,1.,d.y);
				col=mix(col,texture(TEXTURE,UV+vec2(49./1280.,0.)).rgb,cut);
			}
			float crop=smoothstep(.12,.36,col.r-col.b)*smoothstep(.21,.42,col.g);
			float band=smoothstep(138.,170.,p.y)*(1.-smoothstep(211.,246.,p.y));
			float wind=sin(0.036*p.x-4.7*t+0.061*p.y+0.65*sin(p.y*0.12));
			float sun=0.48+0.52*sin(p.x*.012-1.84*t+.31*sin(t));
			col+=crop*band*vec3(.18,.129,.054)*(wind*.52+sun-.34);
		}
	}
	COLOR.rgb=col;
}
"""
