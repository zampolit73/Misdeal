extends Node3D
## Visual state only. The owning deck supplies the one-based slot, including
## the pending choice during an event. No RunState, save, gameplay RNG or input.
const Pavilion := preload("res://scripts/table/road_pavilion.gd")
const Traffic := preload("res://scripts/table/road_traffic.gd")
const HORIZONS := [
	"res://assets/pixel/table/act2_roadside/harvest.webp",
	"res://assets/pixel/table/act2_roadside/ferry.webp",
	"res://assets/pixel/table/act2_roadside/fair.webp",
	"res://assets/pixel/table/act2_roadside/gate.webp",
]
const FLOOR := preload("res://assets/pixel/table/act2_roadside/oak.webp")
const GRADE := [Vector3(1,0.94,0.94),Vector3(0.89,0.94,1.05),Vector3(1,0.78,0.69),Vector3(0.58,0.64,0.88)]
const LOW_SUN := [Color("ffce89"),Color("ffcda6"),Color("ff8745"),Color("96baff")]
const CANOPY := [Color("f4e8db"),Color("d3e5f3"),Color("ffd1b2"),Color("afc1ef")]
var pavilion := Pavilion.new()
var traffic := Traffic.new()
var finish := ShaderMaterial.new()
var _sky: TextureRect
var chapter := -1
var hours := 0.0
var _stage: Node3D
var _curtain: Array[ShaderMaterial] = []


static func chapter_for(slot: int) -> int:
	return clampi(floori((slot-1)/4.0),0,3)


func install(dealer: Node3D, sky: TextureRect, silk: Texture2D) -> void:
	_stage = dealer
	name = "SouthernRoad"
	pavilion.name = "Pavilion"
	add_child(pavilion)
	pavilion.build(dealer.camera.transform,silk)
	# A separate canvas behind the 3D silhouettes keeps all scenery out of
	# the HUD, including when a hand or book crosses a roadside prop.
	_sky = sky
	traffic.name = "Travellers"
	traffic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky.add_child(traffic)
	traffic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for part in dealer.body_study.rig.get_children():
		if part is MeshInstance3D and part.name in [&"Cowl",&"Mantlet",&"SleeveL",&"SleeveR"]:
			for i in part.mesh.get_surface_count():
				var cloth := part.get_surface_override_material(i) as ShaderMaterial
				if cloth != null and cloth.get_shader_parameter("sunrise") != null:
					_curtain.append(cloth)
	finish.shader = Shader.new()
	finish.shader.code = """
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D oak : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 floor_light;
uniform int stop_id;
uniform float hours;
uniform float gust;
uniform float yaw;
uniform float cloud;
uniform sampler2D standard_map : source_color, filter_linear_mipmap;
float area(vec2 p,vec2 center,vec2 extent){
	vec2 q=(p-center)/extent;
	return 1.0-smoothstep(0.25,1.0,dot(q,q));
}
vec3 pennant(vec3 under,vec2 p,vec2 origin,vec2 size){
	vec2 t=(p-origin)/size;
	if(t.x>0.0 && t.x<1.0 && t.y>0.0 && t.y<1.0){
		// Lay the original D416 design into the existing fabric, retaining
		// the painted hem, seams and the light from the gate.
		vec2 span=1.0-abs(2.0*t-1.0);
		float cloth=smoothstep(0.0,0.25,min(span.x,span.y));
		vec2 emblem=vec2(t.x,clamp((t.y-0.47)*size.y/size.x*0.80+0.5,0.02,0.98));
		vec3 thread=textureLod(standard_map,emblem,1.0).rgb;
		vec3 reflected=vec3(0.17,0.060,0.054)+thread*vec3(0.98,1.56,1.62);
		return mix(under,reflected,cloth*0.90);
	}
	return under;
}
// Project the boards separately from the moving landscape. The sill sits
// behind the side posts but in front of the last market pedestrians.
vec3 floorboards(vec2 screen){
	float depth=screen.y-469.0;
	float perspective=207.0/(207.0+max(depth,0.0));
	vec2 uv=vec2((screen.x-640.0)/372.0,depth/168.0)*perspective+vec2(0.54,0.07);
	vec3 wood=texture(oak,uv).rgb;
	float side=min(screen.x,1280.0-screen.x);
	float rim=1.0-smoothstep(0.0,2.0,abs(depth-2.0));
	float joint=1.0-smoothstep(0.0,2.5,abs(depth-13.0));
	vec3 sill=texture(oak,vec2(depth*0.004+0.14,screen.x/720.0)).rgb;
	wood=mix(sill,wood,smoothstep(12.0,15.0,depth));
	wood=wood*(1.0-0.8*joint)+vec3(0.19,0.12,0.055)*rim;
	float shade=0.42+0.58*smoothstep(0.0,95.0,side);
	shade*=0.95-0.44*smoothstep(0.0,246.0,depth);
	float table=length((screen-vec2(640.0,541.0))/vec2(543.0,279.0));
	shade*=0.36+0.64*smoothstep(0.83,1.10,table);
	shade*=1.0-0.74*area(vec2(side,screen.y),vec2(73.0,545.0),vec2(68.0,30.0));
	return wood*floor_light*shade;
}
void fragment(){
	vec2 p=SCREEN_UV*vec2(1280.0,720.0);
	float t=hours;
	// Keep distant roofs in the openings below the valance.
	// Leave the skyline at its authored height and gradually compress
	// the near ground instead of clamping a strip at the foot of the frame.
	if(stop_id>=2){
		float top=stop_id==2?101.0:46.0;
		float scale_y=stop_id==2?0.88:0.865;
		float perspective=smoothstep(395.0,720.0,p.y);
		p.y=(p.y-top-(720.0-top-720.0*scale_y)*perspective)/scale_y;
	}
	float near_field=smoothstep(281.0,641.0,p.y);
	float air=1.0-smoothstep(119.0,206.0,p.y);
	p.x+=yaw*(1.6+6.5*near_field)+air*5.3*sin(0.093*t);
	vec2 anchor=p;
	float water=0.0;
	float glow=0.0;
	if(stop_id==0){
		float stalks=area(p,vec2(258.0,369.0),vec2(377.0,62.0))
			+area(p,vec2(1134.0,302.0),vec2(99.0,28.0));
		p.x+=stalks*(gust*2.6+1.5*sin(0.042*p.x+0.067*p.y+2.41*t));
		p.y+=0.65*stalks*cos(0.046*p.x+2.3*t);
		glow=area(p,vec2(978.0,212.0),vec2(141.0,76.0))*0.17;
	}else if(stop_id==1){
		// The foot of the sail stays on deck and the hull stays rigid.
		float sail=area(p,vec2(248.0,246.0),vec2(86.0,112.0));
		p.x+=sail*(2.65*gust+sin(0.063*p.y+1.73*t));
		water=smoothstep(385.0,426.0,p.y)*(1.0-smoothstep(443.0,540.0,p.y))
			*(1.0-smoothstep(825.0,984.0,p.x));
		p.x+=water*(1.95*sin(0.61*p.y+1.54*t)+1.08*cos(0.3*p.y-1.45*t));
		p.y+=water*1.32*sin(0.28*p.y+0.07*p.x+1.07*t);
	}else if(stop_id==2){
		float canopy=area(p,vec2(236.0,296.0),vec2(190.0,40.0));
		p.y+=canopy*gust*1.65;
		glow=(0.11+0.032*sin(4.0*t))*area(p,vec2(1017.0,218.0),vec2(93.0,104.0));
	}else{
		float fire=area(p,vec2(321.0,333.0),vec2(44.0,40.0));
		p.y+=fire*3.5*sin(11.0*t+0.115*p.x);
		glow=fire*(0.41+0.18*sin(6.3*t))+0.23*area(p,vec2(980.0,374.0),vec2(55.0,79.0));
	}
	vec3 ink=texture(TEXTURE,clamp(p/vec2(1280.0,720.0),vec2(0.001),vec2(0.999))).rgb;
	if(stop_id==3){
		ink=pennant(ink,p,vec2(824.0,211.0),vec2(22,95));
		ink=pennant(ink,p,vec2(1086.0,197.0),vec2(25,100));
	}
	if(stop_id==2){
		ink=pennant(ink,p,vec2(700.0,266.0),vec2(15,30));
		ink=pennant(ink,p,vec2(799.0,272.0),vec2(16,31));
	}
	float grey=dot(ink,vec3(0.23,0.64,0.13));
	ink=mix(ink,vec3(grey),0.22);
	float haze=area(anchor,vec2(800.0,242.0),vec2(1000,110));
	ink=mix(ink,stop_id==3?vec3(0.22,0.26,0.36):vec3(0.81,0.68,0.62),0.105*haze);
	ink*=mix(0.90,0.63,near_field)*(0.94+0.06*cloud);
	ink+=vec3(0.99,0.59,0.29)*glow;
	ink+=vec3(0.044,0.079,0.10)*water*grey*sin(p.y*0.71+t*1.85);
	vec2 screen=SCREEN_UV*vec2(1280.0,720.0);
	if(screen.y>468.0){
		ink=mix(ink,floorboards(screen),smoothstep(468.0,470.0,screen.y));
	}
	COLOR=vec4(ink,1.0);
}
"""
	finish.set_shader_parameter("standard_map",dealer._standard_texture())
	finish.set_shader_parameter("oak",FLOOR)
	# CanvasItem takes the material RID when assigned. Bind only after the
	# shader exists. Keep the current landscape even without shader support.
	sky.material = finish


func visit(slot: int) -> void:
	var next := chapter_for(slot)
	if next == chapter:
		return
	chapter = next
	_sky.texture = load(HORIZONS[chapter])
	finish.set_shader_parameter("floor_light",GRADE[chapter])
	pavilion.harvest.visible = chapter==0
	pavilion.finish.set_shader_parameter("weather",GRADE[chapter])
	pavilion.finish.set_shader_parameter("dusk",chapter/3.0)
	finish.set_shader_parameter("stop_id",chapter)
	_stage._window_key.light_color = LOW_SUN[chapter]
	_stage.get_world_3d().environment.ambient_light_color = CANOPY[chapter]
	_stage.get_node("CostumeEdge").light_color = LOW_SUN[chapter]
	advance(0.0)


func advance(delta: float) -> void:
	hours += delta
	var breeze := 0.64*sin(hours*1.36)+0.27*sin(hours*2.73)+0.19*cos(hours*0.55)
	var sunlight := 0.75+0.18*cos(hours*0.37)+0.07*sin(hours*0.93)
	var yaw: float = _stage.lean
	pavilion.advance(delta,hours,breeze)
	finish.set_shader_parameter("hours",hours)
	finish.set_shader_parameter("gust",breeze)
	finish.set_shader_parameter("cloud",sunlight)
	finish.set_shader_parameter("yaw",yaw)
	traffic.sample(chapter,hours,breeze,yaw,pavilion.lamp.rotation.z)
	_stage._window_key.light_energy = (2.12+0.66*sunlight)*(0.71 if chapter==3 else 1.0)
	var light: Vector3 = GRADE[chapter]
	var incident := Vector4(light.x,light.y,light.z,0.85+sunlight*0.15)
	_stage.set_road_light(incident,breeze)
	for surface in _curtain:
		surface.set_shader_parameter("canopy_light",incident)
		surface.set_shader_parameter("valance",breeze)
