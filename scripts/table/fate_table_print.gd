extends Node2D
## One immutable sheet per deal. All 13 pieces share a single viewport texture.
const FONT := preload("res://scripts/ui/misdeal_typography.gd")
const CHAPEL := preload("res://scripts/table/chapel_face.gd")
const BACK := preload("res://assets/pixel/ui/cursed_deck_v2/card_back.webp")
const RELICS := preload("res://assets/pixel/table/fate_seal/relics.webp")
const SKULL := Rect2(150,50,343,462)
const PLATE := Rect2(746,28,386,513)
const ROMAN := ["I","II","III","IV","V","VI","VII","VIII","IX","X","XI","XII","XIII"]
const CELL := Vector2(192, 280)
const GOLD := Color("efc378")
var card_ids: Array[String]
var captions: Array[String]
var faces: Array
var count: int

static func region(i: int) -> Rect2:
	return Rect2(Vector2(i % 4, floori(i / 4.0)) * CELL, CELL)

static func build(host: Node, art: Array, resolved: int, names: Array[String], ids: Array[String]) -> Texture2D:
	var atlas := SubViewport.new()
	atlas.name = "FatePrint"
	atlas.size = Vector2i(CELL * 4)
	atlas.transparent_bg = true
	atlas.disable_3d = true
	atlas.render_target_update_mode = SubViewport.UPDATE_ONCE
	host.add_child(atlas)
	var sheet := new()
	sheet.faces = art
	sheet.card_ids = ids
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
			_chapel_face(i, rect)
			continue
		draw_texture_rect(BACK,rect,false,Color("cec1af"))
		# A smoked leather inset replaces the stock sun. These marks are
		# fixed to stations and never disclose an undrawn encounter.
		var c := Vector2(96,140)
		for k in range(12,0,-1):
			draw_circle(c,46+k*2,Color(0.095,0.077,0.072,0.24))
		_mark(i,c)
		var foil := Color("987146")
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

func _chapel_face(i: int, rect: Rect2) -> void:
	var id := card_ids[i]
	var art: Texture2D = faces[i]
	draw_texture_rect(CHAPEL.FACE, rect, false)
	if art != null:
		var box := CHAPEL.spread_art(rect)
		draw_texture_rect_region(art, box, CHAPEL.crop_region(art.get_size(), id, box.size.aspect()))
	draw_texture_rect(CHAPEL.GLASS, rect, false)
	_inscription(captions[i].to_upper(), CHAPEL.spread_title(rect))
	var mark := CHAPEL.spread_grade(get_node("/root/RunState"), id)
	draw_texture_rect(CHAPEL.SEALS[mark], CHAPEL.spread_seal(rect), false)


func _inscription(copy: String, band: Rect2) -> void:
	var face := FONT.face(true)
	var words := copy.split(" ", false)
	var lines := [copy]
	var px := 22
	var best := face.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	if best > band.size.x:
		for split in range(1, words.size()):
			var a := " ".join(words.slice(0, split))
			var b := " ".join(words.slice(split))
			var width := maxf(face.get_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x,
				face.get_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)
			if width < best:
				lines = [a, b]
				best = width
	# Measure at the actual font size too, since glyphs round to pixels.
	while best > band.size.x and px > 8:
		px -= 1
		best = 0.0
		for line in lines:
			best = maxf(best, face.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)
	var pitch := face.get_height(px) - 1.0
	var y := band.get_center().y - pitch * lines.size() * 0.5 + face.get_ascent(px)
	for line in lines:
		draw_string(face, Vector2(band.position.x, roundf(y)), line, HORIZONTAL_ALIGNMENT_CENTER, band.size.x, px, Color("ead9b9"))
		y += pitch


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
