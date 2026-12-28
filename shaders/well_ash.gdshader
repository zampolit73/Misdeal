shader_type spatial;
render_mode cull_disabled;
uniform vec3 origin;
uniform vec3 tint : source_color;
uniform float fill;
uniform sampler2D surface_map : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;
uniform vec3 pitch;
uniform float metal;
varying vec3 uvw;
varying vec3 weights;
varying vec3 point;
void vertex(){
	uvw = VERTEX*pitch;
	weights = pow(abs(NORMAL),vec3(5.0));
	point = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz-origin;
}
float grain(vec3 p) {
	p = fract(p*vec3(0.1031,0.1030,0.0973));
	p += dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
void fragment(){
	float dust = grain(floor(point*84.0));
	float torn = sin(point.x*15.0+sin(point.z*21.0))+cos(point.z*13.0-point.x*4.0);
	float delta = fill*1.86-0.25-point.y+0.049*torn+(dust-0.5)*0.18;
	if(delta<0.0) discard;
	float heat = exp(-11.0*delta);
	vec3 w = weights/max(0.0001,dot(weights,vec3(1.0)));
	vec3 grain_color = w.x*texture(surface_map,uvw.zy).rgb
		+w.y*texture(surface_map,uvw.xz).rgb+w.z*texture(surface_map,uvw.xy).rgb;
	vec3 material_color = tint*grain_color*COLOR.rgb*(0.74+0.12*dust);
	METALLIC = metal;
	ALBEDO = mix(vec3(0.041,0.026,0.021)*(0.52+dust),material_color,smoothstep(0.015,0.26,delta));
	ROUGHNESS = 0.47+0.32*dust;
	EMISSION = vec3(1.0,0.36,0.059)*heat*(0.22+1.5*dust*dust)+0.075*ALBEDO;
}