shader_type canvas_item;
render_mode unshaded;
uniform sampler2D source_matte : filter_linear, repeat_disable;
void fragment() {
    vec4 source = texture(TEXTURE, UV);
    float coverage = texture(source_matte, UV).a;
    COLOR = vec4(source.rgb, source.a * coverage);
}
