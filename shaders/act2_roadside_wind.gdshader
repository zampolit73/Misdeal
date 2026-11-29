shader_type canvas_item;
render_mode unshaded;
uniform float elapsed = 0.0;
uniform float backdrop_offset_px = 40.0;
uniform bool muted_palette = true;
uniform float motion_strength : hint_range(0.0, 1.0) = 1.0;
const vec2 SIZE = vec2(1280.0, 720.0);

float patch(vec2 p, vec2 center, vec2 radius) {
    return 1.0 - smoothstep(0.25, 1.0, length((p - center) / radius));
}

void fragment() {
    vec2 p = UV * SIZE + vec2(0.0, backdrop_offset_px);
    float t = elapsed;
    vec2 shift = vec2(0.0);
    // Upper fabric, excluding the wooden anchors. Never touches source foreground.
    float canopy = patch(p, vec2(450.0, 105.0), vec2(144.0, 60.0))
                 + patch(p, vec2(861.0, 110.0), vec2(160.0, 59.0));
    float curtains = patch(p, vec2(48.0, 272.0), vec2(42.0, 66.0))
                   + patch(p, vec2(1233.0, 270.0), vec2(40.0, 64.0));
    shift.x += 1.7 * sin(t * 1.3 + p.x * 0.036) * (canopy + curtains);
    shift.y += 1.1 * sin(t * 1.1 + p.x * 0.021) * canopy;
    // Field patches terminate before the posts, fence and road.
    float wheat = patch(p, vec2(185.0, 320.0), vec2(63.0, 28.0))
                + patch(p, vec2(1090.0, 286.0), vec2(75.0, 18.0));
    shift.x += 1.35 * sin(t * 2.0 + p.x * 0.045 + p.y * 0.08) * wheat;
    // Local oscillation of the painted sails only, anchored at the hub.
    // Small deflection, not a fabricated full rotor or rotating the whole mill.
    vec2 hub = vec2(1039.0, 214.0);
    vec2 d = p - hub;
    float mill = 1.0 - smoothstep(32.0, 42.0, length(d));
    mill *= 1.0 - smoothstep(9.0, 18.0, d.y);
    float a = 0.035 * sin(t * 0.9) * mill;
    vec2 rotated = vec2(cos(a) * d.x - sin(a) * d.y, sin(a) * d.x + cos(a) * d.y);
    shift += rotated - d;
    vec4 original = texture(TEXTURE, clamp((p + shift * motion_strength) / SIZE, vec2(0.0), vec2(1.0)));
    // Art-direction grade on the NEW environment only. Original D281 foreground
    // has its own independent material and is never color-graded here.
    if (muted_palette) {
        float luminance = dot(original.rgb, vec3(0.2126, 0.7152, 0.0722));
        vec3 restrained = mix(vec3(luminance), original.rgb, 0.70);
        original.rgb = restrained * vec3(0.86, 0.91, 0.96);
    }
    COLOR = original;
}
