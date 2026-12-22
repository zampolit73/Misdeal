extends Node2D
## One immutable sheet per deal. All 13 pieces share a single viewport texture.
const FONT := preload("res://scripts/ui/misdeal_typography.gd")
const STOCK := preload("res://scripts/ui/tarot_printed_face.gd")
const BACK := preload("res://assets/pixel/ui/cursed_deck_v2/card_back.webp")
const ROMAN := ["I","II","III","IV","V","VI","VII","VIII","IX","X","XI","XII","XIII"]
const CELL := Vector2(192, 280)
const GOLD := Color("efc378")
var faces: Array
var count: int

static func region(i: int) -> Rect2:
	return Rect2(Vector2(i % 4, floori(i / 4.0)) * CELL, CELL)

static func build(host: Node, art: Array, resolved: int) -> Texture2D:
	var atlas := SubViewport.new()
	atlas.name = "FatePrint"
	atlas.size = Vector2i(CELL * 4)
	atlas.transparent_bg = true
	atlas.disable_3d = true
	atlas.render_target_update_mode = SubViewport.UPDATE_ONCE
	host.add_child(atlas)
	var sheet := new()
	sheet.faces = art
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
		draw_rect(rect, Color("301913"))
		draw_texture_rect(STOCK.unruled_face() if shown else BACK, rect, false, Color("ff9074") if sealed else Color.WHITE)
		if shown and faces[i] != null:
			var art: Texture2D = faces[i]
			var sz := art.get_size()
			var crop := Vector2(minf(sz.x,sz.y*0.78),minf(sz.y,sz.x/0.78))
			draw_texture_rect_region(art,Rect2(22,24,148,190),Rect2((sz-crop)*0.5,crop))
			draw_rect(Rect2(22,24,148,190), Color("502d19"),false,3)
		var foil := GOLD if shown or sealed or i == count else Color("b5874a")
		draw_rect(rect.grow(-2),foil,false,3)
		draw_rect(rect.grow(-8),foil,false,1)
		if i == count or sealed:
			draw_rect(rect.grow(2),Color("ef6430") if sealed else Color("ffdc8d"),false,5)
		var center := Vector2(96,140)
		if sealed:
			draw_arc(center,79,0,TAU,64,Color("b24d27"),2,true)
			for j in 24:
				var radial := Vector2.RIGHT.rotated(TAU*j/24.0)
				draw_line(center+radial*62,center+radial*(78 if j%2 else 70),GOLD,2,true)
			draw_circle(center,59,Color("240b09"))
			draw_circle(center,56,Color("901e13"))
			draw_arc(center,51,0,TAU,56,GOLD,2,true)
			draw_texture_rect(STOCK.seal(),Rect2(27,126,138,25),false,GOLD)
			draw_rect(Rect2(38,211,116,46), Color("310f0bef"))
		var y := 249
		if not shown and not sealed:
			draw_rect(Rect2(38,211,116,46), Color("190f0ded"))
		draw_string(FONT.face(true), Vector2(10,y),ROMAN[mini(i,12)],HORIZONTAL_ALIGNMENT_CENTER,172,38,STOCK.INK if shown else GOLD)
	# A soft contact mark and the seal's reflected light, without a screen effect.
	for i in [14,15]:
		draw_set_transform(region(i).position + CELL*0.5,0,Vector2(1,1.46))
		for j in range(24,0,-1):
			draw_circle(Vector2.ZERO,j*3.95,Color(0.01,0,0,0.068) if i==14 else Color(1,0.19,0.025,0.065))
