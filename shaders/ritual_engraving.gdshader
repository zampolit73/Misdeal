shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D painting : source_color, filter_linear;
uniform float age;
uniform float after;
uniform int story;
uniform int choice;
uniform bool captive;

// The original event engraving emerges from ash on the table. Preserve
// its framing and silhouettes. Only the light and the edge are animated.
float grain(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*0.1031);
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float noise(vec2 p) {
	vec2 i=floor(p);
	vec2 e=fract(p);
	e=e*e*(3.0-2.0*e);
	return mix(mix(grain(i),grain(i+vec2(1,0)),e.x),mix(grain(i+vec2(0,1)),grain(i+1.0),e.x),e.y);
}
// The front lies on the felt. Roll the far part of the apparition up
// behind the prop, in front of the robe, retaining ordinary depth tests.
void vertex() {
	float back = max(0.0,0.60-UV.y);
	VERTEX.y += 1.40*back;
	VERTEX.z += 2.64*back;
}

void fragment() {
	vec2 p=(UV-0.5)*2.0;
	float entrance = smoothstep(0.0,0.52,age);
	float done = smoothstep(0.0,0.85,after);
	float fleck = noise(UV*vec2(31.0,12.0))*0.55 + noise(UV*vec2(70.0,33.0))*0.24 + grain(floor(UV*vec2(398.0,161.0)))*0.21;
	float plume = noise(UV*vec2(13.0,4.0)+vec2(0.0,age*1.6));
	float flicker = 0.79+0.12*sin(7.6*age)+0.09*cos(16.1*age);
	float dist = length(vec2(p.x*1.21,p.y*0.94));
	vec2 st=vec2(p.x*0.61,p.y*0.38)+vec2(0.5,0.51);
	vec3 gold=vec3(0.99,0.49,0.13);
	vec3 tint=gold;
	if (story==1) {
		st+=vec2(-0.15,0.13);
		dist = length(vec2(p.x*1.53,p.y*0.93));
	} else if (story==2) {
		tint=vec3(0.95,0.08,0.015);
	} else if (story==3) {
		st+=vec2(-0.084,-0.035);
		tint=vec3(0.28,0.42,0.55);
		dist = length(vec2(p.x*1.40,p.y*0.93));
	} else {
		st+=vec2(-0.01,0.13);
	}
	float edge=dist+0.21*(fleck-0.51)+0.048*(plume-0.5);
	vec3 print_color=texture(painting,clamp(st,vec2(0.0),vec2(1.0))).rgb;
	float paper=(1.0-smoothstep(0.59,0.99,edge))*smoothstep(0.0,0.08,min(st.x,1.0-st.x));
	vec3 col=print_color;
	if (story==2) {
		float beam=exp(-abs(p.x)*11.0)*(1.0-smoothstep(-0.07,0.45,p.y));
		col+=tint*(0.16+1.07*done)*beam*(plume+0.35);
		col+=tint*0.71*max(0.0,print_color.r-0.26)*flicker;
	} else if (story==4) {
		float heat=exp(-length((p-vec2(0.083,0.227))*vec2(5.5,2.1)));
		col+=gold*heat*flicker*(0.35+1.42*plume);
		col+=gold*0.09*plume*max(0.0,-p.y);
	} else if(story==3) {
		col+=gold*max(0.0,print_color.r-0.38)*flicker;
		if (choice==0 || (!captive && choice==1)) { col+=gold*exp(-abs(after-0.25)*8.0)*0.62; }
	} else {
		col+=gold*pow(max(0.0,print_color.r-0.17),3.0)*max(0.0,sin(age*3.0-st.x*8.0));
	}
	float wash = 1.0 - smoothstep(entrance*1.34-0.25,entrance*1.34,edge);
	float border = max(0.0,1.0-abs(entrance*1.32-edge)*15.0);
	col+=border*tint;
	float darken = (story==3 && captive && choice!=0) || (story==4 && ((captive && choice==2) || (!captive && choice==3))) || (story==1 && choice==3) ? 0.68 : 0.05;
	if(story==2) { darken=0.78; }
	col*=1.0-darken*done;
	float haze=(1.0-smoothstep(0.68,1.14,dist))*0.67;
	float alpha=max(haze,paper)*wash*entrance*(1.0-smoothstep(0.81,1.0,abs(p.y)));
	vec4 result = vec4(mix(tint*0.16,col,paper),alpha);
	ALBEDO = result.rgb;
	ALPHA = result.a;
}
