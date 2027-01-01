extends RefCounted
## Isolated plates. Retain the actual settled offer frame, edge wear, cut, font and R3 back.
const STUDY := preload("res://scripts/dev/cards93_study.gd")
const SKIN := STUDY.SKIN
const PAPER := SKIN.PRINTED
const UI := SKIN.UNIFIED
const VARIANTS := ["H","I","J"]
const CENTER := {"bone_patrol":.46,"death_wager":.5,"iron_wall":.5,"act2_grain_ledger":.532,
	"act2_closing_market":.662,"act2_gart_xiii":.362}
static var _impressions := {}
static var _press: Shader

# Engraving on a second canvas. The original print still feeds the inspection window.
# Vary ink coverage at the paper edge, keeping the grain still while the painting moves.
const WASH := """
shader_type canvas_item;
render_mode unshaded;
uniform float center;
uniform float width;
float intensity(vec3 c){return dot(c,vec3(0.26,0.61,0.13));}
float salt(vec2 v){
	vec3 d=fract(vec3(v.xyx)*vec3(.1031,.1030,.0973));
	d+=dot(d,d.yzx+33.33);
	return fract((d.x+d.y)*d.z);
}
float rough(vec2 p){
	vec2 t=fract(p),a=floor(p);t=t*t*(3.-2.*t);
	return mix(mix(salt(a),salt(a+vec2(1.,0.)),t.x),mix(salt(a+vec2(0.,1.)),salt(a+1.),t.x),t.y);
}
void fragment(){
	vec2 p=vec2(center+(UV.x-.5)*width,UV.y);
	vec2 q=UV*vec2(346.,448.);
	vec3 paint=texture(TEXTURE,p).rgb;
	float lum=intensity(paint);
	float grain=rough(q*.35);
	float fleck=salt(floor(q));
	float wash=rough(q*.037)*.53+rough(q*.102)*.29+grain*.18;
	float contour=abs(lum-intensity(texture(TEXTURE,p+TEXTURE_PIXEL_SIZE*vec2(.9,1.1)).rgb));
	float relief=smoothstep(.038,.2,contour);
	float ridge=sin(1.21*q.x+.68*q.y+wash*8.);
	float hatch=smoothstep(.58,.96,ridge)*(1.-smoothstep(.08,.53,lum));
	vec3 stain=mix(vec3(.102,.052,.031),vec3(.91,.709,.456),smoothstep(.025,.86,lum));
	vec3 color=mix(stain,paint,.43);
	color+=vec3(.048,.031,.014)*(grain+fleck-1.);
	color*=1.-relief*.32-hatch*.23;
	vec2 f=abs(UV*2.-1.);
	float edge=max(f.x*.99,f.y)-.04+pow(f.x*f.y,3.)*.16;
	float fade=smoothstep(.67,1.03,edge+(wash-.5)*.41+(fleck-.5)*.055);
	float alpha=1.-smoothstep(.03,.91,fade+lum*.14);
	alpha*=smoothstep(0.,.075,1.-max(f.x,f.y));
	COLOR=vec4(color,alpha);
}
"""

static func _wash(b: Button, art: TextureRect, area: Rect2) -> void:
	if _press==null:
		_press = Shader.new()
		_press.code = WASH
	var plate := SubViewport.new()
	plate.transparent_bg = true
	plate.disable_3d = true
	plate.gui_disable_input = true
	plate.size = Vector2i(area.size*2)
	plate.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	# Keep the compositor outside the set of layers tilted by the physical lift.
	b.get_parent().add_child(plate)
	b.tree_exiting.connect(plate.queue_free,CONNECT_ONE_SHOT)
	var brush := TextureRect.new()
	brush.texture = art.texture
	brush.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	brush.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.add_child(brush)
	UI.place(brush,Rect2(Vector2.ZERO,Vector2(plate.size)))
	var material := ShaderMaterial.new()
	material.shader = _press
	material.set_shader_parameter("center",CENTER.get(b.get_meta("card_id"),.5))
	material.set_shader_parameter("width",area.size.aspect()/art.texture.get_size().aspect())
	brush.material = material
	art.self_modulate.a = 0
	var ink := SKIN._new_art(art,"Impression",plate.get_texture(),area.size)
	ink.set_meta("ink_source",art.texture)

static func _relief(svg: String, w: int, h: int) -> Texture2D:
	# Distress pigment with the same fibre sample as the stock. No run RNG.
	var block := STUDY._plate(svg,w,h)
	var stock := PAPER.unruled_face().get_image()
	for y in block.get_height():
		for x in block.get_width():
			var c := block.get_pixel(x,y)
			if c.a>.01:
				var tooth := stock.get_pixel(31+x%330,207+y%266).g
				c.a *= clampf(1.55-tooth*1.12,.46,1.)
				block.set_pixel(x,y,c)
	return ImageTexture.create_from_image(block)

static func _grade(v: String, value: int) -> Texture2D:
	if value==0:
		return PAPER.seal()
	var id := v+str(value)
	if _impressions.has(id):
		return _impressions[id]
	var svg := ""
	var gap := 11+9*(value-1)
	if v=="H":
		# The branch dies and the little lozenge belong to the existing seal.
		var moon := PAPER._moon_seal_svg()
		var sprig := moon.split('fill="#301a0d">')[1].split('<g transform=')[0]
		for mirror in ["","translate(160 0) scale(-1 1)"]:
			svg += '<g transform="%s" fill="#301a0d"><g transform="scale(%f 1)">%s</g></g>' % [mirror,(76.0-gap)/70.0,sprig]
	elif v=="J":
		svg += '<path fill="#462816" d="M6 11L%d 10L%d 11L%d 12Z M154 11L%d 10L%d 11L%d 12Z"/>' % [74-gap,79-gap,74-gap,86+gap,81+gap,86+gap]
	for i in value:
		var x := 80+(i-(value-1)*.5)*18
		svg += '<g transform="translate(%s 11)">' % str(x)
		if v=="H":
			svg += '<path fill="#321d0f" fill-rule="evenodd" d="M0 -8L6 0L0 8L-6 0Z M0 -2.4L1.8 0L0 2.4L-1.8 0Z"/>'
		elif v=="I":
			var scar: String = ["M0 -8L4 -10L2 -4L2 -1L-5 10L-3 2L-3 -1Z","M2 -9L5 -8L1 -2L1 1L-5 9L-2 -2Z","M4 -10L4 -6L2 -4L0 3L-5 10L-3 3L-4 1Z"][i]
			svg += '<path d="%s" transform="translate(.8 1)" fill="#ffde9d"/><path d="%s" fill="#561c11"/>' % [scar,scar]
		else:
			svg += '<path fill="#3c1d0e" d="M-6 -6C4 -13 12 0 5 6C2 9 -4 9 -7 4C0 8 6 1 2 -4C0 -6 -2 -7 -6 -6Z M-4 -4L-3 -1L0 0L-3 1L-4 4L-5 1L-8 0L-5 -1Z"/>'
		svg += '</g>'
	_impressions[id] = _relief(svg,160,22)
	return _impressions[id]

static func _landscape(h: float) -> Texture2D:
	if _impressions.has(h):
		return _impressions[h]
	# A dry double rule outside the full painting. All pixels of the print stay visible.
	var rect := '<g fill="none" stroke="#3a2111"><rect x="5" y="5" width="167" height="%s" stroke-width="1.7"/><rect x="2" y="2" width="173" height="%s" stroke-width=".8"/></g>' % [str(h+2),str(h+8)]
	_impressions[h] = _relief(rect,177,roundi(h+12))
	return _impressions[h]

static func apply(b: Button, v: String, n: int) -> void:
	b.set_meta("frame_grade",n)
	b.set_meta("paper_study",v)
	if b.has_node("PhysicalCardLift") and b.has_meta("fate_seated"):
		var layers: Array = b.get_node("PhysicalCardLift").get("_layers")
		for key in ["Deckle","Fold"]:
			var edge := b.get_node_or_null(key)
			if edge!=null and not layers.has(edge):
				layers.append(edge)
	for key in ["Type","TarotTypeMark","Description","Hint","DS3Roman"]:
		b.get_node(key).hide()
	var title := b.get_node("Title") as Label
	var art := b.get_node("Art") as TextureRect
	var window := b.get_node("PrintedAperture") as TextureRect
	var well := b.get_node("DS3ArtWell") as Panel
	var rule := b.get_node("PrintedOfferRule") as TextureRect
	var seal := b.get_node("PrintedFooterSeal") as TextureRect
	var grade := _grade(v,n)
	seal.texture = grade
	seal.show()
	var height := 165./art.texture.get_size().aspect()
	var area := Rect2(10,15,165,231)
	var copy := Rect2(14,228,157,56)
	var stamp := Rect2(17,292,151,22)
	rule.hide()
	if v=="H":
		# Reuse the genuine stock arch. Adjust only its aperture and the title.
		UI.place(window,area)
	elif v=="I":
		area = Rect2(6,27,173,205)
		copy.position.y = 228
		window.hide()
		well.hide()
		if n>0:
			UI.place(seal,Rect2(17,8,151,22))
			SKIN._new_art(seal,"Moon",PAPER.seal(),Vector2(142,20)).position = Vector2(4,284)
			stamp.position.y = 8
		_wash(b,art,area)
	else:
		copy = Rect2(14,36,157,59)
		area = Rect2(10,170-height*.5,165,height)
		window.texture = _landscape(height)
		UI.place(window,area.grow(6))
		rule.show()
		UI.place(rule,Rect2(33,99,119,8))
		stamp = Rect2(17,259,151,24)
	UI.place(seal,stamp)
	UI.place(well,area)
	UI.fit_art(art,area,v!="J")
	if v=="H":
		# Anchor on the subject using the original motion surface.
		var full := art.texture.get_size()
		var w := roundf(full.y*area.size.aspect())
		var cx := float(CENTER.get(b.get_meta("card_id"),.5))*full.x
		var crop := AtlasTexture.new()
		crop.atlas = art.texture
		crop.region = Rect2(clampf(roundf(cx-w*.5),0,full.x-w),0,w,full.y)
		art.self_modulate.a = 0.0
		SKIN._new_art(art,"Portrait",crop,area.size)
	UI.style_label(title,copy,22,PAPER.INK,true)
	title.add_theme_constant_override("line_spacing",-2)
	SKIN.fit_table_copy(title,22,15,2)
