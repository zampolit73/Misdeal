shader_type canvas_item;
render_mode unshaded;
// Exact authored plate; only the upper stone face moves. The plinth, axle,
// masonry, floor, and all surrounding pixels remain unchanged.
uniform float turns = 0.0;
void fragment() {
	vec4 base = texture(TEXTURE, UV);
	vec2 p = UV * vec2(1280.0,720.0);
	vec2 q = (p - vec2(976.0,414.0)) / vec2(137.0,9.0);
	float r = length(q);
	float mask = smoothstep(0.36,0.48,r) * (1.0-smoothstep(0.82,0.98,r));
	float a = turns * 1.5;
	vec2 rotated = vec2(cos(a)*q.x-sin(a)*q.y,sin(a)*q.x+cos(a)*q.y);
	vec2 source = (vec2(976.0,414.0)+rotated*vec2(137.0,9.0))/vec2(1280.0,720.0);
	// Bounded shift of the vertical stone band suggests its cylindrical rotation.
	float band = smoothstep(835.0,858.0,p.x)*(1.0-smoothstep(1094.0,1118.0,p.x))*
		smoothstep(424.0,430.0,p.y)*(1.0-smoothstep(452.0,462.0,p.y));
	// Cross-fade adjacent wrap samples. Material travels in one direction,
	// matching the near edge of the rotating stone, without moving the rim.
	float cycle = a * 137.0 / 140.0;
	float u = fract(cycle + 0.5) - 0.5;
	float v = fract(cycle) - 0.5;
	float blend = smoothstep(0.0,0.5,abs(u));
	float x = clamp(p.x,840.0,1112.0);
	float arc = max(0.0,1.0-abs(x-976.0)/136.0);
	vec2 shifted = vec2(clamp(x + u*140.0*arc,840.0,1112.0)/1280.0,UV.y);
	vec2 second = vec2(clamp(x + v*140.0*arc,840.0,1112.0)/1280.0,UV.y);
	vec4 moving = mix(texture(TEXTURE,source),mix(texture(TEXTURE,shifted),texture(TEXTURE,second),blend),band);
	float active = min(1.0,abs(turns)*8.0);
	COLOR = mix(base,moving,clamp(max(mask,band)*active,0.0,1.0));
}
