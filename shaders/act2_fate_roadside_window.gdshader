shader_type canvas_item;
render_mode unshaded;

// Approved source: only replace the distant opening of the exact Fate Spread.
// All card/hand/props/table pixels outside the alpha matte remain untouched.
uniform sampler2D window_matte : filter_linear, repeat_disable;
uniform sampler2D roadside : filter_linear, repeat_disable;
const vec2 SIZE = vec2(1280.0, 720.0);

void fragment() {
    vec4 original = texture(TEXTURE, UV);
    float coverage = texture(window_matte, UV).a;
    // Source-space crop of the SAME approved roadside plate, viewed from the
    // closer overhead Fate Spread camera. Windmill is visible above the jug.
    vec2 p = UV * SIZE;
    vec2 road_px = vec2(850.0, 115.0) + (p - vec2(950.0, 0.0)) * vec2(1.20, 1.35);
    vec3 raw = texture(roadside, clamp(road_px / SIZE, vec2(0.0), vec2(1.0))).rgb;
    // Exact approved Gateway 1.3 muted environment grade.
    float luminance = dot(raw, vec3(0.2126, 0.7152, 0.0722));
    vec3 muted = mix(vec3(luminance), raw, 0.70) * vec3(0.86, 0.91, 0.96);
    COLOR = vec4(mix(original.rgb, muted, coverage), original.a);
}
