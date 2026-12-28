shader_type spatial;
render_mode cull_disabled, unshaded;
uniform int choice;
uniform float advance;
uniform float bright;

void fragment() {
	if(UV.x>advance || advance<=0.) discard;
	float trim = abs(2.*UV.y-1.);
	float wet = exp(-17.*(advance-UV.x));
	vec3 ink = choice==0 ? vec3(0.654,0.278,0.019) : vec3(0.32,0.004,0.004);
	if(choice==2) ink = vec3(0.026,0.004,0.003);
	vec3 tint = choice==0 ? vec3(1.,0.69,0.157) : vec3(1.,0.045,0.01);
	ALBEDO = ink*(1.-0.73*trim) + tint*(wet*1.68+bright*(choice==2 ? smoothstep(0.63,0.98,trim) : 0.38));
}