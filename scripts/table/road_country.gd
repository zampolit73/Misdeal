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
var platform := ShaderMaterial.new()
var finish := ShaderMaterial.new()
var _folios: Node3D
var _sky: TextureRect
var chapter := -1
var hours := 0.0
var _stage: Node3D
var _rest_view: Transform3D
var _last_view := Transform3D.IDENTITY
var _curtain: Array[ShaderMaterial] = []
var _edge: OmniLight3D


static func chapter_for(slot: int) -> int:
	return clampi(floori((slot-1)/4.0),0,3)


func install(dealer: Node3D, sky: TextureRect, silk: Texture2D) -> void:
	_stage = dealer
	_folios = dealer.get_node("RoadFolios")
	_edge = dealer.get_node("CostumeEdge")
	name = "SouthernRoad"
	pavilion.name = "Pavilion"
	add_child(pavilion)
	_rest_view = dealer.camera.transform
	pavilion.build(_rest_view,silk)
	_build_platform()
	# A separate canvas behind the 3D silhouettes keeps all scenery out of
	# the HUD, including when a hand or book crosses a roadside prop.
	_sky = sky
	traffic.name = "Travellers"
	traffic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky.add_child(traffic)
	traffic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for part in dealer.body_study.rig.get_children():
		if not part is MeshInstance3D: continue
		if part.name in [&"Cowl",&"Mantlet",&"SleeveL",&"SleeveR"] or (
				dealer.body_study.mantle_cut=="B" and part.name in [&"Mantle",&"ShoulderWrap"]):
			for i in part.mesh.get_surface_count():
				var cloth := part.get_active_material(i) as ShaderMaterial
				if cloth != null and cloth.get_shader_parameter("sunrise") != null and not _curtain.has(cloth):
					_curtain.append(cloth)
	finish.shader = Shader.new()
	finish.shader.code = """
shader_type canvas_item;
render_mode unshaded;
uniform int stop_id;
uniform float hours;
uniform float gust;
uniform float passage;
uniform float visit_time;
uniform float shower;
uniform mat3 view_axes;
uniform vec3 eye;
uniform float focal;
// Camera-space distances in the original seated view. The existing rails
// and mill are at 15.2 and 21. Map the field, boat and stalls behind them.
float inverse_depth(vec2 p){
	float far_plane=1.0/105.0;
	float middle=1.0/36.0;
	float front=1.0/18.0;
	if(stop_id==0){
		// The farm remains rigid. The falling road joins the close wheat.
		float fields=smoothstep(300.0,392.0,p.y);
		float hill=mix(far_plane,middle,smoothstep(198.0,254.0,p.y));
		return mix(hill,front,fields);
	}
	if(stop_id==1){
		// Keep rigging, vessel and its reflection on a single plane.
		// Transition across open water, never across the mast or the houses.
		float boat=1.0-smoothstep(405.0,675.0,p.x);
		float wharf=smoothstep(710.0,878.0,p.x)*smoothstep(132.0,211.0,p.y);
		float water=smoothstep(376.0,484.0,p.y);
		float bank=mix(far_plane,middle,wharf);
		return mix(bank,front,max(boat,water));
	}
	if(stop_id==2){
		// World coordinates here precede the vertical fair/gate art fit.
		float left_stalls=1.0-smoothstep(398.0,610.0,p.x);
		float right_stalls=smoothstep(1000.0,1133.0,p.x);
		float awning=max(left_stalls,right_stalls)*smoothstep(135.0,196.0,p.y);
		float fort=mix(far_plane,middle,smoothstep(254.0,321.0,p.y));
		return mix(fort,front,max(awning,smoothstep(407.0,490.0,p.y)));
	}
	// The brazier and wagon stand in front of the wall. Keep both towers,
	// pennants, torches and the patrol at the same distance.
	float gate=smoothstep(620.0,771.0,p.x);
	float wagon=(1.0-smoothstep(392.0,599.0,p.x))*smoothstep(157.0,280.0,p.y);
	return mix(mix(far_plane,middle,gate),front,wagon);
}
vec2 project_road(vec2 pixel){
	// Reproject the actual camera ray onto planes parallel to the rest
	// image. Interpolate inverse distance in open areas to avoid cut seams.
	vec2 center=vec2(640.0,360.0);
	vec2 scale=vec2(focal,-focal);
	vec3 ray=view_axes*vec3((pixel-center)/scale,-1.0);
	vec2 slope=ray.xy/(-ray.z);
	vec2 sky=center+scale*slope;
	vec2 baseline=scale*(eye.xy+eye.z*slope);
	vec2 estimate=sky+baseline*inverse_depth(sky);
	return sky+baseline*inverse_depth(estimate);
}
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
// Each falling cell carries one tapered streak. Shear the trajectory in
// road space, before isolating cells, so drops never hop between columns.
float rain(vec2 p, float fall, float wind, vec2 grid){
	vec2 q=vec2(p.x+p.y*wind,p.y-fall)/grid;
	vec2 cell=floor(q);
	vec3 h=fract(cell.xyx*vec3(0.1031,0.1030,0.0973));
	h+=dot(h,h.yzx+33.33);
	vec2 seed=fract((h.xx+h.yz)*h.zy);
	vec2 d=(fract(q)-mix(vec2(0.13),vec2(0.87),seed))*grid;
	float head=1.0-smoothstep(0.0,1.15,abs(d.x));
	float tail=1.0-smoothstep(0.0,grid.y*0.13,abs(d.y));
	return head*tail*(0.3+0.7*seed.y);
}
void fragment(){
	vec2 p=project_road(SCREEN_UV*vec2(1280.0,720.0));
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
	vec2 anchor=p;
	float water=0.0;
	float glow=0.0;
	float shade=0.0;
	float reflection=0.0;
	if(stop_id==0){
		// Reframe the whole far ridge above the line of dialogue. Join
		// the road gradually across the slopes, never within the sun.
		float ridge=smoothstep(633.0,802.0,p.x)*(1.0-smoothstep(202.0,340.0,p.y));
		p+=vec2(23.0,29.0)*ridge;
		float stalks=area(p,vec2(258.0,369.0),vec2(377.0,62.0))
			+area(p,vec2(1134.0,302.0),vec2(99.0,28.0));
		// The landscape uses inverse sampling. Subtract the wind offset
		// so the ears, sail and flag travel with the 3D curtains.
		p.x+=stalks*(-gust*2.6+1.5*sin(0.042*p.x+0.067*p.y+2.41*t));
		p.y+=0.65*stalks*cos(0.046*p.x+2.3*t);
		// A gust moves across the furrows before it catches the ears.
		float wave=sin(0.069*p.x+0.131*p.y-3.04*t+0.87*gust);
		float steppe=stalks*0.5*(1.0+sin(0.017*p.x+0.045*p.y-1.75*t));
		p.x+=steppe*2.1*wave;
		p.y+=steppe*1.2*cos(0.044*p.x-2.34*t);
		float run=0.026*p.x+0.092*p.y-1.39*t+0.52*gust;
		shade=stalks*(0.05+0.045*sin(run)+0.021*sin(1.93*run));
		vec2 sun=(p-vec2(978.0,212.0))/vec2(95.0,62.0);
		glow=0.24*exp(-dot(sun,sun));
		// Wind runs down the rows before it reaches the close ears.
		float band=sin(0.013*p.x+0.038*p.y-1.12*t+0.45*gust);
		shade+=steppe*(0.077*wave-0.05)+stalks*0.12*smoothstep(-0.3,1.0,band);
		// A break in the clouds sweeps the far hill and the near crop.
		float land=area(anchor,vec2(1012,263),vec2(163,64))+stalks;
		float gap=sin(0.012*anchor.x+0.024*anchor.y-visit_time*0.84);
		float light=smoothstep(-0.25,0.64,gap);
		shade+=land*(0.17-0.22*light);
		glow+=land*0.067*light;
	}else if(stop_id==1){
		// The moored boat settles on a long swell. Keep the stone quay
		// and trees still, with the flag free to stream from its fixed halyard.
		float roll=0.012*sin(1.68*t)+0.005*sin(2.56*t+1.0);
		float heave=2.3*sin(1.68*t+0.8)+0.72*sin(3.43*t);
		float boat_mask=(1.0-smoothstep(336.0,406.0,p.x))*(1.0-smoothstep(403.0,421.0,p.y));
		vec2 offset=p-vec2(217.0,398.0);
		p+=boat_mask*(vec2(-offset.y,offset.x)*roll+vec2(1.7*sin(t*1.19),heave));
		float tip=smoothstep(252.0,337.0,p.x)*area(p,vec2(300.0,144.0),vec2(79.0,37.0));
		p.y+=tip*(7.4*sin(0.071*p.x-5.8*t)+4.3*gust);
		p.x+=tip*2.34*sin(0.137*p.x-4.2*t);
		// The foot of the sail stays on deck and the hull stays rigid.
		float sail=area(p,vec2(248.0,246.0),vec2(86.0,112.0));
		p.x+=sail*(-5.6*gust+1.9*sin(0.063*p.y+1.73*t));
		float arc=sin(0.055*p.x-2.3*t+0.011*p.y);
		shade+=sail*(0.047+0.090*arc+0.028*sin(0.133*p.x-3.1*t));
		water=smoothstep(409.0,426.0,p.y)*(1.0-smoothstep(443.0,540.0,p.y))
			*(1.0-smoothstep(825.0,984.0,p.x));
		// Windows on the quay reflect in a second stretch of water.
		float channel=area(p,vec2(1101.0,413.0),vec2(115.0,30.0));
		float ripple=sin(0.64*p.y+0.055*p.x+2.32*t)+0.7*sin(1.32*p.y-1.7*t);
		p.x+=channel*ripple*3.1;
		reflection=channel*smoothstep(0.88,1.61,ripple);
		p.x+=water*(1.95*sin(0.61*p.y+1.54*t)+1.08*cos(0.3*p.y-1.45*t));
		p.y+=water*1.32*sin(0.28*p.y+0.07*p.x+1.07*t);
		// The red sail catches the last warm light. The water stays cool.
		glow=0.11*sail*(0.7+0.3*sin(0.065*p.x+0.031*p.y+1.52*t));
		reflection+=water*area(p,vec2(193.0,427.0),vec2(60.0,42.0))
			*smoothstep(0.8,1.55,ripple);
	}else if(stop_id==2){
		float canopy=area(p,vec2(236.0,296.0),vec2(190.0,40.0));
		p.y+=canopy*gust*1.65;
		float blue=area(p,vec2(1080.0,324.0),vec2(106.0,33.0));
		p.y+=blue*(1.4*gust+0.82*sin(0.067*p.x-2.6*t));
		glow+=area(p,vec2(199.0,367.0),vec2(74.0,52.0))*(0.098+0.028*sin(3.3*t));
		glow+=(0.11+0.032*sin(4.0*t))*area(p,vec2(1017.0,218.0),vec2(93.0,104.0));
	}else{
		// The watch standard is stitched to the lintel.
		float hem=smoothstep(61.0,184.0,p.y)*area(p,vec2(1096,133),vec2(22,62));
		p.x+=hem*(-4.2*gust+2.45*sin(0.091*p.y-3.32*t));
		float fire=area(p,vec2(321.0,333.0),vec2(44.0,40.0));
		float torch=area(p,vec2(1068.0,348.0),vec2(28.0,38.0));
		p.y+=torch*2.3*sin(13.9*t+0.23*p.x);
		glow+=torch*(0.18+0.082*sin(8.7*t)+0.038*sin(13.9*t));
		p.y+=fire*3.5*sin(11.0*t+0.115*p.x);
		glow+=fire*(0.41+0.18*sin(6.3*t))+0.23*area(p,vec2(980.0,374.0),vec2(55.0,79.0));
	}
	vec3 ink=texture(TEXTURE,clamp(p/vec2(1280.0,720.0),vec2(0.001),vec2(0.999))).rgb;
	if(stop_id==3){
		// Reframe the existing moon and its cloud bank in the left opening.
		// No offsets on the cart, fire, rampart or the passing guards.
		float opening=area(p,vec2(345.0,135.0),vec2(167.0,127.0));
		vec2 sky_uv=vec2(p.x+93.0,86.0+(p.y-147.0)*0.865);
		vec3 night=texture(TEXTURE,clamp(sky_uv/vec2(1280.0,720.0),vec2(0.001),vec2(0.999))).rgb;
		// Borrow a narrow silver edge from the painted clouds on the right.
		// Only the wisp travels. Keep the moon, skyline and battlements fixed.
		if(opening>0.0 && abs(sky_uv.y-91.0)<23.0){
			float drift=mod(visit_time,24.0);
			vec2 wisp=vec2(p.x-394.0+drift*25.0,sky_uv.y-91.0-3.0*gust);
			float veil=area(wisp,vec2(71.0,0.0),vec2(85.0,19.0))*smoothstep(0.0,1.5,drift);
			vec2 source=vec2(451.0+max(0.0,wisp.x),83.0+wisp.y*1.42);
			vec3 silver=textureLod(TEXTURE,clamp(source/vec2(1280,720),vec2(0.001),vec2(0.999)),0.0).rgb;
			night=mix(night,silver,veil*smoothstep(0.27,0.55,silver.b)*0.86);
		}
		ink=mix(ink,night,opening);
		ink=pennant(ink,p,vec2(824.0,211.0),vec2(22,95));
		ink=pennant(ink,p,vec2(1086.0,197.0),vec2(25,100));
	}
	if(stop_id==2){
		ink=pennant(ink,p,vec2(700.0,266.0),vec2(15,30));
		ink=pennant(ink,p,vec2(799.0,272.0),vec2(16,31));
	}
	float grey=dot(ink,vec3(0.23,0.64,0.13));
	ink=mix(ink,vec3(grey),0.15);
	float haze=area(anchor,vec2(800.0,242.0),vec2(1000,110));
	ink=mix(ink,stop_id==3?vec3(0.22,0.26,0.36):vec3(0.81,0.68,0.62),0.105*haze);
	ink*=mix(0.90,0.63,near_field)*(0.94+0.06*cloud);
	ink*=1.0-shade;
	ink+=vec3(0.99,0.59,0.29)*(glow+reflection*grey*0.48);
	ink+=vec3(0.044,0.079,0.10)*water*grey*sin(p.y*0.71+t*1.85);
	// Keep the light in the openings, falling off below the canopy
	// and at the sill. The sky and the people stay behind the dealer.
	float side=min(anchor.x,1280.0-anchor.x);
	float reveal=smoothstep(79.0,241.0,side);
	float shelter=1.0-smoothstep(305.0,460.0,anchor.y);
	ink*=0.71+0.20*reveal+0.09*shelter;
	if(stop_id==1){
		if(shower>0.0 && side<475.0){
			float wind=0.24+0.018*gust;
			float mist=shower*(1.0-smoothstep(365.0,475.0,side));
			float drops=rain(anchor,visit_time*249.0,wind,vec2(17,59));
			drops+=1.6*rain(anchor,visit_time*421.0,wind+0.07,vec2(29,89));
			ink=mix(ink,ink*vec3(0.77,0.83,0.88)+vec3(0.054,0.066,0.083),mist);
			ink+=vec3(0.17,0.22,0.26)*drops*mist*(1.0-smoothstep(406.0,446.0,p.y));
		}
		ink+=vec3(0.024,0.064,0.094)*smoothstep(361.0,420.0,p.y);
		// The attic light follows the boat. A shadow crosses the ground floor.
		float crossing=passage;
		float arriving=smoothstep(1.25,1.82,crossing)*(1.0-smoothstep(8.5,9.7,crossing));
		float lamp=area(p,vec2(1079.0,276.0),vec2(14.0,17.0));
		float inner=area(p,vec2(1079.0,276.0),vec2(6.0,8.0));
		ink+=vec3(0.95,0.51,0.115)*arriving*(0.25*lamp+inner*0.46);
		float window_mask=area(p,vec2(1085.0,309.0),vec2(48.0,23.0));
		float walk=area(p,vec2(1013.0+crossing*17.0,309.0),vec2(6.5,17.5));
		ink*=1.0-0.56*window_mask*walk;
		float cabin=area(p,vec2(172.0,365.0),vec2(37.0,18.0));
		ink+=vec3(0.15,0.085,0.034)*cabin*(0.96+0.17*sin(t*4.72));
	}else if(stop_id==2){
		float closing=smoothstep(5.2,7.0,passage)*(1.0-smoothstep(15.0,17.8,passage));
		float stall=area(p,vec2(173,329),vec2(136,74));
		ink*=1.0-stall*closing*0.48;
		float dusk=area(p,vec2(991,200),vec2(134,34));
		float windows=smoothstep(0.49,0.86,ink.r)*smoothstep(0.14,0.51,ink.r-ink.b);
		ink+=vec3(0.39,0.21,0.06)*dusk*windows*(0.55+0.45*sin(p.x*0.048-t*1.32));
		float light=area(p,vec2(1154.0,242.0),vec2(55.0,76.0));
		ink+=vec3(0.22,0.101,0.027)*light*(0.9+0.1*sin(5.3*t));
	}else if(stop_id==3){
		ink*=vec3(0.87,0.96,1.08)+vec3(0.16,0.055,0.0)*smoothstep(0.12,0.42,ink.r-ink.b);
		vec2 moon=(p-vec2(303.0,147.0))/vec2(86.0,99.0);
		ink+=vec3(0.073,0.127,0.18)*exp(-dot(moon,moon))*(0.58+0.42*cloud);
	}
	COLOR=vec4(ink,1.0);
}
"""
	finish.set_shader_parameter("standard_map",dealer._standard_texture())
	# CanvasItem takes the material RID when assigned. Bind only after the
	# shader exists. Keep the current landscape even without shader support.
	finish.set_shader_parameter("focal",Traffic.FOCAL)
	_follow_camera(Transform3D.IDENTITY)
	sky.material = finish


func _process(_delta: float) -> void:
	# As a child we run after the dealer has applied the current card focus.
	# Leave the animation clock with RoadPresentation, including the F4 pause.
	var pose: Transform3D = _rest_view.affine_inverse() * _stage.camera.transform
	# Scale the incoming ray, not the coordinates of the painted panorama.
	# A narrower lens otherwise stretches the last texel beyond the trees.
	# The inverse transform projects the travellers through the same lens.
	var cone := Traffic.FOCAL * tan(deg_to_rad(_stage.camera.fov * 0.5)) / 360.0
	pose.basis.x *= cone
	pose.basis.y *= cone
	if not pose.is_equal_approx(_last_view):
		_follow_camera(pose)


func _follow_camera(pose: Transform3D) -> void:
	_last_view = pose
	finish.set_shader_parameter("view_axes",pose.basis)
	finish.set_shader_parameter("eye",pose.origin)
	traffic.follow(pose.affine_inverse())


# All dimensions are in the dealer's world space. The floor under the feet
# continues behind the table. The two exposed wings end at a raised sill.
func _build_platform() -> void:
	platform.shader = Shader.new()
	platform.shader.code = """
shader_type spatial;
render_mode unshaded;
uniform sampler2D oak : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 floor_light = vec3(1.0);
uniform float daylight;
uniform float wick;
uniform float draught;
uniform float wetness;
uniform float drops;
uniform float rain_time;
uniform vec3 crossing;
uniform float lamp_angle;
uniform float fair_light;
uniform float firelight;
uniform float moonlight;
uniform float mill_angle;
uniform bool harvest;
varying vec3 point;
void vertex(){
	point=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
void fragment(){
	vec2 p=point.xz;
	float x=abs(p.x);
	vec3 timber=texture(oak,p/vec2(4.64,6.8)+vec2(0.53,0.32)).rgb;
	// The turned rim is 4.082 units from the centre. Anchor the penumbra
	// and the four foot contacts to the furniture, independent of camera lean.
	float rim=length(p);
	float illumination=0.24+0.76*smoothstep(3.96,4.83,rim);
	float foot=length(abs(p)-vec2(2.725,1.744));
	illumination*=0.22+0.78*smoothstep(0.30,0.59,foot);
	// Soft falloff under the gathered velvet and the lip of the sill.
	float hem=x-0.29*p.y;
	illumination*=1.0-0.78*smoothstep(4.10,4.84,hem);
	illumination*=0.74+0.26*smoothstep(0.70,2.8,p.y);
	illumination*=0.44+0.56*smoothstep(-1.28,-0.98,p.y);
	if(point.y>0.001){
		timber=texture(oak,vec2(0.27+(point.y+p.y)*0.36,p.x/5.1)).rgb;
		float cap=smoothstep(0.125,0.132,point.y);
		float bevel=1.0-smoothstep(0.0,0.018,abs(point.y-0.113));
		timber+=vec3(0.15,0.082,0.035)*bevel;
		illumination=(0.51+0.64*cap)*(1.0-0.46*smoothstep(5.7,6.5,x));
	}
	// Raking light falls through the two openings onto the oak. Measure
	// in world space so the bands stay on the planks during a camera lean.
	float opening=x-0.62*p.y-0.053*draught;
	float shaft=smoothstep(3.13,3.56,opening)*(1.0-smoothstep(4.03,4.63,opening));
	float bars=0.60+0.40*smoothstep(0.01,0.12,abs(opening-3.86));
	float side=point.x<0.0?0.56:1.0;
	vec3 spill=mix(vec3(0.28,0.57,1.09),vec3(1.15,0.63,0.26),daylight);
	vec2 gap=p-vec2(-4.52+1.85*sin(lamp_angle),1.3);
	float pool=exp(-1.23*dot(gap,gap));
	vec3 lamp=vec3(0.91,0.42,0.12)*wick*pool*(0.65+0.84*fair_light);
	float blade=abs(sin(2.0*mill_angle+0.73*p.x-0.34*p.y));
	float cast=harvest ? 1.0-step(0.0,p.x)*(1.0-smoothstep(0.1,0.49,blade))*0.54 : 1.0;
	vec3 light=floor_light+spill*shaft*bars*side*0.73*cast+lamp;
	light+=firelight*vec3(0.78,0.23,0.025)*smoothstep(2.8,5.1,x);
	light+=moonlight*vec3(0.12,0.26,0.44)*shaft;
	// The fire passes the east sill while the guard is still outside.
	float torch=exp(-1.9*pow(abs(p.x-4.34),2.0)-1.07*pow(abs(p.y+0.48),2.0));
	light+=vec3(1.99,0.79,0.136)*torch*crossing.z;
	light*=1.0-0.51*crossing.y*exp(-3.5*pow(abs(p.x+4.18-0.34*p.y),2.0));
	float damp=wetness*smoothstep(3.3,5.2,x);
	float streak=pow(max(0.0,cos(18.0*p.y+4.0*p.x+sin(19.0*p.x)+draught*2.7)),5.0);
	light=mix(light,vec3(0.41,0.54,0.78),damp*0.72);
	vec3 oak_tone=timber*light+damp*vec3(0.036,0.082,0.138)*(0.32+streak)*bars;
	if(damp>0.001 && point.y<0.001){
		// Fragmented puddles collect along the grain, away from the cards.
		vec2 bed=vec2(x-4.49,p.y+0.21-0.56*sign(p.x));
		bed.x+=0.12*sin(7.0*p.y)+0.036*sin(26.0*p.y+x*4.3);
		float bank=length(bed*vec2(1.37,0.56))+0.03*sin(p.x*31.0+p.y*8.0);
		float line=sqrt(damp)*0.89-bank;
		float pool_mask=smoothstep(-0.016,0.014,line);
		float ripple=0.0;
		for(int i=0;i<3;i++){
			float sec=rain_time*1.14+float(i)*0.381;
			vec2 impact=vec2(4.54,0.12)+vec2(0.24,0.84)*sin(floor(sec)*vec2(83.1,6.7)+float(i)*vec2(7.6,3.7));
			float u=fract(sec);
			float d=abs(length(vec2(x,p.y)-impact)-0.40*u);
			ripple+=(1.0-smoothstep(0.0,0.009+0.9*fwidth(d),d))*(1.0-u);
		}
		float mirror=exp(-7.2*pow(abs(x-4.53+0.073*sin(26.0*p.y+rain_time*3.0)),2.0));
		vec3 sky=vec3(0.072,0.152,0.236)+vec3(0.15,0.23,0.26)*mirror;
		if(p.x<0.0) sky+=vec3(0.53,0.19,0.052)*mirror*wick;
		oak_tone=mix(oak_tone,oak_tone*0.31+sky*(0.69+0.14*streak)+vec3(0.39,0.57,0.71)*ripple*drops,pool_mask);
		oak_tone+=vec3(0.16,0.27,0.31)*(1.0-smoothstep(0.0,0.027,abs(line)))*damp;
	}
	ALBEDO=oak_tone*illumination;
}
"""
	platform.set_shader_parameter("oak",FLOOR)
	_timber("OakFloor",Vector3(0,-0.09,1.05),Vector3(16,0.18,5.2))
	_timber("RearFloor",Vector3(0,-0.09,-3.075),Vector3(8.4,0.18,3.05))
	_timber("LeftSill",Vector3(-6.1,0.067,-1.41),Vector3(3.8,0.134,0.28))
	_timber("RightSill",Vector3(6.1,0.067,-1.41),Vector3(3.8,0.134,0.28))


func _timber(label: String, center: Vector3, dimensions: Vector3) -> void:
	var board := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	board.name = label
	board.mesh = box
	board.material_override = platform
	board.position = center
	board.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(board)


func visit(slot: int) -> void:
	var next := chapter_for(slot)
	if next == chapter:
		return
	chapter = next
	pavilion.wetness = 0.0
	_sky.texture = load(HORIZONS[chapter])
	platform.set_shader_parameter("floor_light",GRADE[chapter])
	platform.set_shader_parameter("harvest",chapter==0)
	platform.set_shader_parameter("daylight",1.0 if chapter<3 else 0.0)
	pavilion.harvest.visible = chapter==0
	pavilion.finish.set_shader_parameter("weather",GRADE[chapter])
	pavilion.finish.set_shader_parameter("dusk",chapter/3.0)
	finish.set_shader_parameter("stop_id",chapter)
	_stage._window_key.light_color = LOW_SUN[chapter]
	_stage.get_world_3d().environment.ambient_light_color = CANOPY[chapter]
	advance(0.0)


func advance(delta: float) -> void:
	hours += delta
	var breeze := 0.64*sin(hours*1.36)+0.27*sin(hours*2.73)+0.19*cos(hours*0.55)
	# The sail and the pavilion receive the same squall. Its direction
	# matches the slant of the rain. Cloth retains its own inertia.
	var wind := 0.72+0.57*pow(maxf(0.0,sin(0.87*hours+0.2)),3.0)
	breeze *= wind
	traffic.sample(chapter,hours,breeze,pavilion.lamp.rotation.z)
	breeze = traffic.storm_wind(breeze)
	var sunlight := 0.75+0.18*cos(hours*0.37)+0.07*sin(hours*0.93)
	pavilion.finish.set_shader_parameter("sunlight",sunlight)
	pavilion.advance(delta,hours,breeze,traffic.shower)
	platform.set_shader_parameter("wick",0.92+0.05*sin(hours*6.8)+0.03*cos(hours*14.7))
	platform.set_shader_parameter("draught",breeze)
	finish.set_shader_parameter("hours",hours)
	finish.set_shader_parameter("gust",breeze)
	finish.set_shader_parameter("cloud",sunlight)
	finish.set_shader_parameter("passage",traffic.age)
	finish.set_shader_parameter("visit_time",traffic.visit_time)
	finish.set_shader_parameter("shower",traffic.shower)
	_openings(sunlight,breeze)


func _openings(sunlight: float, breeze: float) -> void:
	var t := traffic.visit_time
	var fair := traffic.fair_light
	var rain := traffic.shower
	# The air at the table lags the sail. Pressure reaches the free hem
	# first, then the flexible hair, the page corners and the candle wicks.
	var air := Vector3(pavilion._motion.x,hours,smoothstep(0.50,1.23,absf(pavilion._motion.x)))
	_stage.body_study.road_air = air
	_folios.paper.set_shader_parameter("air",air)
	platform.set_shader_parameter("rain_time",t)
	platform.set_shader_parameter("drops",rain)
	var crossing := traffic.crossing_light()
	platform.set_shader_parameter("crossing",crossing)
	pavilion.finish.set_shader_parameter("crossing",crossing)
	pavilion.rays.set_shader_parameter("weather",Vector4(chapter,t,air.x,rain))
	var flame := 0.0
	var moon := 0.0
	var water := 0.0
	var mill := pavilion.rotor.rotation.z if chapter==0 else 0.0
	var west := Vector3.ONE
	var east := Vector3.ONE
	var power := sunlight
	match chapter:
		0:
			var blade := smoothstep(0.06,0.48,absf(sin(2.0*mill+0.52)))
			power *= 0.38+0.62*blade
			west = Vector3(0.90,0.97,1.10)
			east = Vector3(0.85,0.76,0.68)+power*Vector3(0.79,0.42,0.17)
		1:
			water = 0.48+0.42*rain+0.10*sin(2.2*t)
			west = Vector3(1.23,0.95,0.81).lerp(Vector3(0.66,0.88,1.20),rain)
			east = Vector3(0.86,1.04,1.23)+Vector3(-0.20,-0.15,0.03)*rain
			power *= 1.0-0.65*rain
		2:
			west = Vector3(0.90,0.74,0.75)+Vector3(0.81,0.34,0.055)*fair
			east = Vector3(0.77,0.79,1.07)+Vector3(0.27,0.09,0.04)*sunlight
		3:
			# The silver cloud crosses the lunar disc during the same interval
			# as the moving sample in the landscape shader.
			var drift := fposmod(t,24.0)
			moon = 1.0-0.56*smoothstep(3.2,5.6,drift)*(1.0-smoothstep(7.6,10.2,drift))
			flame = 0.66+0.16*sin(6.3*hours)+0.11*sin(2.8*hours)+0.07*sin(11*hours)
			west = Vector3(0.46,0.58,0.82)+Vector3(0.21,0.44,0.75)*moon
			east = Vector3(0.71,0.58,0.60)+Vector3(1.27,0.39,0.07)*flame
			power = moon*0.48
			east += Vector3(0.51,0.19,0.021)*crossing.z
	pavilion.rays.set_shader_parameter("power",Vector4(power,fair,moon,crossing.z))
	west *= 1.0-0.14*crossing.y
	for i in _stage.dealer_keys.size():
		var key: OmniLight3D = _stage.dealer_keys[i]
		key.light_color = Color("e3e6eb").lerp(Color("ff9041"),fair*0.88) if i==0 else Color("ffe0b4").lerp(Color("a3c5ff"),rain)
		key.light_energy = 1.2+0.95*fair-0.71*crossing.y if i==0 else 1.0+0.74*power+1.72*crossing.z
	_stage._window_key.light_energy = (2.12+0.66*sunlight)*(0.71 if chapter==3 else 1.0)
	_edge.light_color = LOW_SUN[chapter].lerp(Color("90d4ff"),rain)
	_edge.light_energy = 1.65+2.36*power+0.48*flame
	# Keep the warm return under the tied curtain. F4 freezes both receivers.
	for mat in [platform,pavilion.finish]:
		mat.set_shader_parameter("fair_light",fair)
		mat.set_shader_parameter("firelight",flame)
		mat.set_shader_parameter("moonlight",moon)
	platform.set_shader_parameter("mill_angle",mill)
	platform.set_shader_parameter("wetness",pavilion.wetness)
	platform.set_shader_parameter("lamp_angle",pavilion.lamp.rotation.z)
	var light: Vector3 = GRADE[chapter]
	var incident := Vector4(light.x,light.y,light.z,0.85+sunlight*0.15)
	_stage.set_road_light(incident,breeze)
	for layer: ShaderMaterial in _stage.body_study.face_layers:
		layer.set_shader_parameter("road_air",air)
		layer.set_shader_parameter("road_west",west)
		layer.set_shader_parameter("road_east",east)
	for surface in _curtain:
		surface.set_shader_parameter("road_air",air)
		surface.set_shader_parameter("road_west",west)
		surface.set_shader_parameter("road_east",east)
		surface.set_shader_parameter("water_light",Vector2(water,t))
		surface.set_shader_parameter("canopy_light",incident)
		surface.set_shader_parameter("valance",breeze)
