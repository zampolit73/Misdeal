extends RefCounted
## Six-card material and layout study. No hooks into the shipping draw path.
const STOCK := preload("res://scripts/dev/cards97_stock.gd")
const PRINT := preload("res://scripts/dev/cards96_print.gd")
const SKIN := PRINT.SKIN
const UI := SKIN.UNIFIED
const LABELS := {"a":"H1","b":"H2","c":"H3","K":"K","L":"L"}
const VARIANTS := STOCK.STOCKS
const ARCH := Rect2(8,33,169,183)
const TITLE := Rect2(12,212,161,62)
const FOOT := Rect2(15,288,155,23)

static func _center(id: String) -> float:
	# Exclude the isolated hand of the crossbowman in the shorter H window.
	return .607 if id=="act2_closing_market" else float(PRINT.CENTER.get(id,.5))

static func _focus(art: TextureRect, id: String, area: Rect2) -> void:
	var live := art.texture
	var full := live.get_size()
	var w := roundf(full.y*area.size.aspect())
	var cx := float(_center(id))*full.x
	var crop := AtlasTexture.new()
	crop.atlas = live
	crop.region = Rect2(clampf(roundf(cx-w*.5),0,full.x-w),0,w,full.y)
	art.self_modulate.a = 0.0
	SKIN._new_art(art,"Portrait",crop,area.size)

static func apply(b: Button, v: String, n: int) -> void:
	var kind: String = b.get_node("Type").text
	var id: String = b.get_meta("card_id")
	b.set_meta("frame_grade",n)
	b.set_meta("paper_study",v)
	if b.has_node("PhysicalCardLift") and b.has_meta("fate_seated"):
		var layers: Array = b.get_node("PhysicalCardLift").get("_layers")
		for key in ["Deckle","Fold"]:
			var edge := b.get_node_or_null(key)
			if edge!=null and not layers.has(edge):
				layers.append(edge)
	for key in ["Type","TarotTypeMark","Description","Hint","DS3Roman","DS3ArtWell"]:
		b.get_node(key).hide()
	var frame := b.get_node("DS3CardFrame") as TextureRect
	var title := b.get_node("Title") as Label
	var art := b.get_node("Art") as TextureRect
	var arch := b.get_node("PrintedAperture") as TextureRect
	var rule := b.get_node("PrintedOfferRule") as TextureRect
	var seal := b.get_node("PrintedFooterSeal") as TextureRect
	var wear := b.get_node("PrintedWear") as TextureRect
	if v!="a":
		frame.texture = STOCK.page(v)
		frame.set_meta("open_face",frame.texture)
		wear.self_modulate.a = .36 if v in ["c","K"] else .68
	if v in ["b","c","K","L"]:
		# A matte insert keeps long descriptions readable, including on dark covers.
		b.set_meta("reading_stock",STOCK.page("L" if v=="L" else "b"))
	var area := ARCH
	var copy := TITLE
	var stamp := FOOT
	var size := 23
	rule.hide()
	if v=="K":
		var h := 167.0/art.texture.get_size().aspect()
		area = Rect2(9,157.-h*.5,167,h)
		UI.fit_art(art,area,false)
		arch.texture = STOCK.edge(h,true)
		UI.place(arch,area.grow(4))
		rule.texture = STOCK.instrument(kind)
		UI.place(rule,Rect2(8,9,169,92))
		rule.show()
		copy.position.y = 218
		stamp.position.y = 291
	elif v=="L":
		area = Rect2(9,80,167,193)
		UI.fit_art(art,area,true)
		_engrave(b,art,area)
		arch.texture = STOCK.edge(area.size.y,false)
		UI.place(arch,area.grow(4))
		copy.position.y = 11
		stamp.position.y = 290
	else:
		arch.texture = STOCK.arch(v,area)
		UI.place(arch,area)
		rule.texture = STOCK.crest(v,kind)
		UI.place(rule,Rect2(18,8,149,23))
		rule.show()
		UI.fit_art(art,area,true)
		_focus(art,id,area)
	if v=="b" or v=="L":
		var foot := SKIN._new_art(seal,"EngravedCorners",STOCK.colophon(),Vector2(169,24))
		foot.position = Vector2(-7,328-stamp.position.y-24)
	seal.texture = STOCK.footer(v,n)
	UI.place(seal,stamp)
	seal.show()
	UI.style_label(title,copy,size,Color("5e1c12") if v=="L" else Color(STOCK.COLORS[v]),true)
	title.add_theme_constant_override("line_spacing",-2)
	SKIN.fit_table_copy(title,size,15,2)

# Live two-ink woodcut. The plate is rendered under the lift material, so its
# hatching is locked to the fibres even when the camera or pointer moves.
const WOODCUT := """
shader_type canvas_item;
render_mode unshaded;
uniform float center;
uniform float span;
uniform sampler2D sheet: filter_linear, repeat_disable;
uniform float exposure;
float lum(vec3 rgb){
	return dot(rgb,vec3(.29,.58,.13));
}
float noise(vec2 q){
	vec3 d=fract(vec3(q.xyx)*vec3(.1031,.103,.0973));
	d+=dot(d,d.yzx+33.33);
	return fract((d.x+d.y)*d.z);
}
float hatch(float q,float width){
	return smoothstep(1.-width-.14,1.-width+.14,abs(fract(q)-.5)*2.);
}
void fragment(){
	vec2 p=vec2(center+(UV.x-.5)*span,UV.y);
	vec2 q=UV*vec2(334.,386.);
	vec2 texel=TEXTURE_PIXEL_SIZE;
	vec3 original=texture(TEXTURE,p).rgb;
	float l=lum(original);
	float a=lum(texture(TEXTURE,p-texel*vec2(1.,.3)).rgb);
	float b=lum(texture(TEXTURE,p+texel*vec2(1.,.3)).rgb);
	float c=lum(texture(TEXTURE,p+texel*vec2(.3,1.)).rgb);
	float d=lum(texture(TEXTURE,p-texel*vec2(.3,1.)).rgb);
	float detail=l-(a+b+c+d)*.25;
	float base=lum(texture(TEXTURE,p-texel*vec2(3.5,3.)).rgb)+lum(texture(TEXTURE,p+texel*vec2(3.5,3.)).rgb);
	float line=length(vec2(a-b,c-d));
	float tone=clamp(pow(max(0.,l*exposure),.71)+detail*1.36+.38*(l-.5*base),0.,1.);
	float dust=noise(floor(q))-.5;
	float curl=2.8*sin(q.x*.054+q.y*.023)+1.35*cos(q.y*.071)+dust*.55;
	float h1=hatch((q.x*.8+q.y*.49+curl)*.216,clamp(.91-tone*1.6,0.,1.));
	float h2=hatch((q.y*.84-q.x*.5+curl)*.193,clamp(.63-tone*1.85,0.,1.));
	float strokes=max(h1*.86,h2*.85);
	float edge=smoothstep(.09,.33,line)*(1.-smoothstep(.24,.86,tone));
	float cover=max(strokes,edge);
	cover=max(cover,1.-smoothstep(.07,.22,tone+dust*.055));
	float red=smoothstep(.03,.20,original.r-original.b)*smoothstep(.03,.15,original.r-original.g);
	vec3 pigment=mix(vec3(.103,.071,.048),vec3(.52,.108,.044),red);
	vec3 paper=texture(sheet,(vec2(9.,80.)+UV*vec2(167.,193.))/vec2(185.,338.)).rgb;
	vec3 wash=mix(pigment,paper,smoothstep(.01,.85,tone)*.81+.155);
	vec3 result=mix(wash,pigment,cover*.84);
	result+=dust*.052;
	COLOR=vec4(result,1.);
}
"""
static var woodcut: Shader

static func _engrave(b: Button, art: TextureRect, area: Rect2) -> void:
	if woodcut==null:
		woodcut = Shader.new()
		woodcut.code = WOODCUT
	var press := SubViewport.new()
	press.size = Vector2i(area.size*2)
	press.disable_3d = true
	press.gui_disable_input = true
	press.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	b.get_parent().add_child(press)
	b.tree_exiting.connect(press.queue_free,CONNECT_ONE_SHOT)
	var bed := Control.new()
	press.add_child(bed)
	var brush := SKIN._new_art(bed,"Cut",art.texture,area.size*2)
	var mat := ShaderMaterial.new()
	mat.shader = woodcut
	var id: String = b.get_meta("card_id")
	mat.set_shader_parameter("center",_center(id))
	mat.set_shader_parameter("span",area.size.aspect()/art.texture.get_size().aspect())
	mat.set_shader_parameter("sheet",STOCK.page("L"))
	mat.set_shader_parameter("exposure",1.10 if id.begins_with("act2_") else 1.79)
	brush.material = mat
	art.self_modulate.a = 0.
	var layer := SKIN._new_art(art,"Impression",press.get_texture(),area.size)
	layer.set_meta("ink_source",art.texture)
