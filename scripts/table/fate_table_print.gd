extends Node2D
## One immutable sheet per deal. All 13 pieces share a single viewport texture.
const FONT := preload("res://scripts/ui/misdeal_typography.gd")
const STOCK := preload("res://scripts/ui/tarot_printed_face.gd")
const BACK := preload("res://assets/pixel/ui/cursed_deck_v2/card_back.webp")
const RELICS := preload("res://assets/pixel/table/fate_seal/relics.webp")
const SKULL := Rect2(150,50,343,462)
const PLATE := Rect2(746,28,386,513)
const ROMAN := ["I","II","III","IV","V","VI","VII","VIII","IX","X","XI","XII","XIII"]
const CELL := Vector2(192, 280)
const GOLD := Color("efc378")
var captions: Array[String]
var faces: Array
var count: int

static func region(i: int) -> Rect2:
	return Rect2(Vector2(i % 4, floori(i / 4.0)) * CELL, CELL)

static func build(host: Node, art: Array, resolved: int, names: Array[String]) -> Texture2D:
	var atlas := SubViewport.new()
	atlas.name = "FatePrint"
	atlas.size = Vector2i(CELL * 4)
	atlas.transparent_bg = true
	atlas.disable_3d = true
	atlas.render_target_update_mode = SubViewport.UPDATE_ONCE
	host.add_child(atlas)
	var sheet := new()
	sheet.faces = art
	sheet.captions = names
	sheet.count = resolved
	atlas.add_child(sheet)
	return atlas.get_texture()

func _draw() -> void:
	for i in 14:
		draw_set_transform(region(i).position)
		var rect := Rect2(9, 9, 174, 262)
		var sealed := i == 13
		var shown := i < count or i == 12
		for j in range(4, 0, -1):
			draw_rect(rect.grow(j*1.6), Color(0.04,0.015,0.006,0.22))
		if sealed:
			draw_texture_rect_region(RELICS,rect.grow(3),PLATE)
			continue
		if shown:
			draw_texture_rect(STOCK.unruled_face(),rect,false)
			if faces[i] != null:
				var art: Texture2D = faces[i]
				var sz := art.get_size()
				var crop := Vector2(minf(sz.x,sz.y),minf(sz.y,sz.x))
				draw_texture_rect_region(art,Rect2(20,22,152,158),Rect2((sz-crop)*0.5,crop))
				draw_rect(Rect2(20,22,152,158), Color("502d19"),false,3)
			_inscription(captions[i].to_upper())
			draw_texture_rect(STOCK.seal(),Rect2(35,244,122,16),false)
		else:
			draw_texture_rect(BACK,rect,false,Color("cec1af"))
			# A smoked leather inset replaces the stock sun. These marks are
			# fixed to stations and never disclose an undrawn encounter.
			var c := Vector2(96,140)
			for k in range(12,0,-1):
				draw_circle(c,46+k*2,Color(0.095,0.077,0.072,0.24))
			_mark(i,c)
		var foil := Color("6b4528") if shown else Color("987146")
		draw_rect(rect.grow(-4),foil,false,2)
		draw_rect(rect.grow(-9),foil,false,1)
		if i == count:
			draw_rect(rect.grow(1),Color("e6b366"),false,4)
		for x in [23,169]:
			for y in [23,257]:
				draw_arc(Vector2(x,y),6,0,TAU,12,foil,2,true)
	# A soft contact mark and the seal's reflected light, without a screen effect.
	for i in [14,15]:
		draw_set_transform(region(i).position + CELL*0.5,0,Vector2(1,1.46))
		for j in range(24,0,-1):
			draw_circle(Vector2.ZERO,j*3.95,Color(0.01,0,0,0.068) if i==14 else Color(1,0.19,0.025,0.065))

func _inscription(copy: String) -> void:
	var face := FONT.face(true)
	var words := copy.split(" ",false)
	var lines := [copy]
	var best := face.get_string_size(copy,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x
	if best > 150:
		for split in range(1,words.size()):
			var a := " ".join(words.slice(0,split))
			var b := " ".join(words.slice(split))
			var width := maxf(face.get_string_size(a,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x,
				face.get_string_size(b,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x)
			if width < best:
				lines = [a,b]
				best = width
	var px := clampi(floori(22.0*150.0/maxf(1.0,best)),10,23)
	for i in lines.size():
		var y := 220 if lines.size()==1 else 207+25*i
		draw_string(face,Vector2(20,y),lines[i],HORIZONTAL_ALIGNMENT_CENTER,152,px,STOCK.INK)

func _mark(i: int, c: Vector2) -> void:
	var faded := Color("947c68")
	match i:
		1,7:
			for j in 2:
				var p := c+Vector2(-8,13)*(2*j-1)
				draw_arc(p,17,0,TAU,20,faded,7,true)
			draw_line(c-Vector2(-10,17),c+Vector2(-10,17),faded,6,true)
		3,9:
			draw_texture_rect_region(RELICS,Rect2(c-Vector2(34,43),Vector2(68,86)),SKULL,Color("b9a79b"))
		0,4,8:
			var span := 21 if i==8 else 32
			for j in (4 if i==8 else 1):
				var p := c+Vector2(23 if j%2 else -23,23 if j<2 else -23) if i==8 else c
				draw_colored_polygon(PackedVector2Array([p+Vector2.UP*span,p+Vector2.RIGHT*span,
					p+Vector2.DOWN*span,p+Vector2.LEFT*span]),faded)
		_:
			draw_string(FONT.face(true),Vector2(20,170),"?",HORIZONTAL_ALIGNMENT_CENTER,152,92,faded)
