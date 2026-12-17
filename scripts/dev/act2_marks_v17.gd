extends "res://scripts/dev/act2_readability_v14.gd"
## Isolated F6 study. Identical V8/V6 art on both sides of the paired replay.
const PINES := "act2_pine_marks"
const DUST := "act2_white_dust"
const STAGE := preload("res://scripts/dev/act2_marks_stage_v17.gd")
const MARKS_ART := {
	PINES: "res://docs/qa/arena_scale_pass/v17/pine_marks.webp",
	DUST: "res://docs/qa/arena_scale_pass/v14/white_dust.webp",
}
var candidate := true

static func plate(key: String) -> Texture2D:
	if not MARKS_ART.has(key): return null
	var img := Image.new()
	if img.load_webp_from_buffer(FileAccess.get_file_as_bytes(MARKS_ART[key])) != OK: return null
	if img.get_size() != Vector2i(1280,720): return null
	return ImageTexture.create_from_image(img)

func _ready() -> void:
	super._ready()
	assert(isolated_encounter_review and _ritual_stage==null)
	var art := plate(road_card.id)
	assert(art!=null)
	battle_backdrop.texture = art
	if not candidate: return
	if road_card.id==PINES:
		var shade := Shader.new()
		shade.code = CLEARING
		var mat := ShaderMaterial.new()
		mat.shader = shade
		battle_backdrop.material = mat
	_ritual_stage = STAGE.new()
	_ritual_stage.mount(self)

# Extend the strip of skylight from the distant bend onto the clearing.
# No camera displacement, unit tracking, UI tint or texture resampling.
const CLEARING_FUNCTION := """
vec3 clearing(vec3 soil,vec2 p){
	if(p.y > 304.0 && p.y < 645.0){
		float falloff = smoothstep(304.0,383.0,p.y)*(1.0-smoothstep(525.0,645.0,p.y));
		float bend = p.x + (p.y-400.0)*0.72;
		float gap = 1.0 - smoothstep(1.0,310.0,abs(bend-901.0));
		float lane = 1.0-smoothstep(395.0,628.0,abs(p.x-649.0));
		float reflected = smoothstep(0.07,0.34,soil.r);
		float gleam = falloff*lane*(0.52+0.48*gap)*(0.62+0.38*reflected);
		soil += gleam * vec3(0.204,0.188,0.159);
	}
	return soil;
}
"""
const CLEARING := "shader_type canvas_item;\n"+CLEARING_FUNCTION+"""
void fragment(){
	COLOR.rgb = clearing(COLOR.rgb,UV*vec2(1280.,720.));
}
"""
