shader_type canvas_item;
render_mode unshaded;
uniform sampler2D source_plate : filter_linear, repeat_disable;
uniform float elapsed = 0.0;
uniform float turn = 0.0;
const vec2 SIZE = vec2(1280.0, 720.0);

void fragment() {
	vec2 p = UV * SIZE;
	vec3 base = texture(source_plate, UV).rgb;
	if (p.x > 1000.0) {
		// Spin only the foreshortened spokes. The axle, fixed supports and rim stay put.
		vec2 hub = vec2(1119.4,427.0);
		vec2 radii = vec2(31.5,46.2);
		vec2 q = (p-hub)/radii;
		float r = length(q);
		float c = cos(turn);
		float s = sin(turn);
		vec2 sample_at = hub + vec2(c*q.x-s*q.y,s*q.x+c*q.y)*radii;
		float inset = smoothstep(0.18,0.32,r)*(1.0-smoothstep(0.89,1.0,r));
		base = mix(base, texture(source_plate, sample_at/SIZE).rgb, inset);
	} else {
		// A broken beam behind the actors, under the roof opening and above the stairs.
		float depth = smoothstep(81.0,285.0,p.y);
		float wave = sin(elapsed*0.78);
		float x = p.x - 588.0 - (p.y-90.0)*(0.16+wave*0.095);
		float window = smoothstep(79.0,122.0,p.y)*(1.0-smoothstep(309.0,365.0,p.y));
		float haze = 1.0 - smoothstep(0.28,1.0,abs(x)/(24.0+56.0*depth));
		float gaps = 0.44 + 0.32*smoothstep(-0.5,0.95,sin(0.23*x+1.2*wave)) + 0.18*sin(0.69*x);
		float lit = smoothstep(0.048,0.24,base.b);
		float breath = 0.62 + 0.31*sin(1.66*elapsed-0.4) - turn*0.18;
		base += vec3(0.22,0.33,0.48)*window*haze*gaps*breath*(0.23+0.77*lit);
		float moon = 1.0-smoothstep(22.0,45.0,length(p-vec2(588.0,89.0)));
		base *= 1.0 - moon*lit*0.38*smoothstep(-0.6,0.86,sin(elapsed*1.65 + p.y*0.051 + x*0.022));
	}
	COLOR = vec4(base,1.0);
}
