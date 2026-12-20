shader_type spatial;
render_mode cull_disabled;

void fragment() {
	float hem = smoothstep(0.73, 0.75, UV.y);
	float border = abs(abs(UV.y - 0.87) - 0.082);
	float braid = 1.0 - smoothstep(0.005, 0.014, border);
	vec3 cloth = mix(vec3(0.043,0.023,0.039), vec3(0.23,0.022,0.029), hem);
	ALBEDO = mix(cloth,vec3(0.55,0.29,0.095),braid);
	METALLIC = 0.62 * braid;
	ROUGHNESS = 0.91 - 0.45 * braid;
}
